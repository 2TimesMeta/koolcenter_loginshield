#!/bin/sh
#===============================================================================
# loginshield_config.sh —— LoginShield 主控脚本
#
# 调用约定（koolshare 软件中心插件通用写法）：
#   软件中心 httpdb :  loginshield_config.sh <请求id> <命令> [参数]
#                      命令 = web_submit | status | banlist | restart | disable
#                             ban <ip> | unban <ip> | flush | log | version
#   init.d 钩子     :  loginshield_config.sh start | stop | restart | start_nat
#   命令行          :  loginshield_config.sh status | ban <ip> | unban <ip> |
#                      flush | diag | version
#
# 守护进程由 perp 托管：本脚本负责建/删 perp 服务、下发一次性防火墙动作、
# 汇总网页需要的状态；真正的日志监听与封禁逻辑在 loginshield-daemon.sh。
#===============================================================================

BASE=/koolshare/scripts/base.sh
CORE=${LS_CORE:-/koolshare/scripts/loginshield-core.sh}

[ -f "$BASE" ] && . "$BASE"
if [ ! -f "$CORE" ]; then
	echo "loginshield: missing $CORE" >&2
	exit 1
fi
. "$CORE"
umask 077

PERP_HOME=${PERP_HOME:-/koolshare/perp}
PERP_DIR=${PERP_DIR:-${PERP_HOME}/${LS_MODULE}}
PERPCTL=${PERPCTL:-/koolshare/bin/perpctl}
PLUGIN_VER=$LS_VERSION

#-------------------------------------------------------------------------------
# 网页日志（软件中心弹窗读取 /tmp/upload/loginshield_log.txt）
#-------------------------------------------------------------------------------
ui_reset() {
	mkdir -p /tmp/upload 2>/dev/null
	: > "$LS_UI_LOG" 2>/dev/null
}

ui_line() {
	printf '【%s】: %s\n' "$(ls_date)" "$*" >> "$LS_UI_LOG" 2>/dev/null
}

ui_header() {
	ui_line "======================================================================"
	ui_line " LoginShield v${PLUGIN_VER}"
	ui_line "======================================================================"
}

ui_end() {
	printf '%s\n' "$LS_TERM" >> "$LS_UI_LOG" 2>/dev/null
}

#-------------------------------------------------------------------------------
# 服务状态
#-------------------------------------------------------------------------------
ls_daemon_alive() {
	ls_is_daemon_pid "$(cat "$LS_PID" 2>/dev/null)"
}

ls_daemon_pid() {
	cat "$LS_PID" 2>/dev/null
}

ls_perp_installed() {
	[ -f "${PERP_DIR}/rc.main" ]
}

#-------------------------------------------------------------------------------
# perp 服务
#-------------------------------------------------------------------------------
make_perp() {
	rm -rf "$PERP_DIR" 2>/dev/null
	mkdir -p "$PERP_DIR" 2>/dev/null
	cat > "${PERP_DIR}/rc.main" <<-'EOF'
	#!/bin/sh
	. /koolshare/scripts/base.sh
	if [ "$1" = "start" ]; then
		umask 077
		mkdir -p /var/run/loginshield || exit 1
		exec >>/var/run/loginshield/daemon.out 2>&1
		exec /bin/sh /koolshare/scripts/loginshield-daemon.sh run
	fi
	exit 0
	EOF
	chmod +x "${PERP_DIR}/rc.main" 2>/dev/null
	chmod +t "$PERP_DIR" 2>/dev/null
	sync
	return 0
}

perp_cmd() {
	local cmd=$1
	if [ -x "$PERPCTL" ]; then
		PERP_BASE=$PERP_HOME "$PERPCTL" -b "$PERP_HOME" "$cmd" "$LS_MODULE" >/dev/null 2>&1
	else
		return 1
	fi
}

# 结束所有残留 daemon（含 reaper）。perp 停止后偶发旧实例还没退干净，
# 用 cmdline 匹配兜底，避免新旧实例抢同一个 pidfile / 重复封禁。
perp_status_text() {
	local out
	if [ -x /koolshare/bin/perpls ]; then
		out=$(PERP_BASE=$PERP_HOME /koolshare/bin/perpls 2>/dev/null |
			grep "[[:space:]]${LS_MODULE}[[:space:]]" | head -n 1)
		[ -n "$out" ] && { echo "$out"; return 0; }
	fi
	ls_perp_installed && echo "已注册" || echo "未注册"
}

#-------------------------------------------------------------------------------
# 启动 / 停止
#-------------------------------------------------------------------------------
start_service() {
	local i pid
	ls_load_config
	if [ "$LS_ENABLE" != 1 ]; then
		ui_line "插件处于关闭状态，不启动服务"
		return 0
	fi
	if ! ls_fw_has_iptables; then
		ui_line "❌ 找不到 iptables，无法启动"
		ls_log "启动失败：iptables 不可用"
		return 1
	fi
	if [ "$LS_SSH" != 1 ] && [ "$LS_WEB" != 1 ]; then
		ui_line "⚠️ SSH 与 Web 防护都未勾选，插件不会拦截任何登录失败"
	fi

	ls_log "启动服务（enable=1 ssh=${LS_SSH} web=${LS_WEB}）"
	mkdir -p "$LS_RUNDIR" "$LS_CONFIG_DIR" /tmp/upload 2>/dev/null
	# 先建空链，让页面状态立即正确；daemon 随后恢复封禁
	ls_fw_init
	if ! ls_fw_chain_exists 4; then
		ui_line "❌ 无法创建 iptables 链 ${LS_CHAIN}，请确认以 root 运行"
		ls_log "启动失败：无法创建链 ${LS_CHAIN}"
		return 1
	fi

	# 重建 perp 服务目录（rc.main 必须指向当前安装路径）
	perp_cmd d
	i=0
	while [ $i -lt 3 ] && ls_daemon_alive; do
		sleep 1
		i=$((i + 1))
	done
	ls_stop_daemons
	rm -rf "$PERP_DIR" 2>/dev/null
	make_perp
	if [ -x "$PERPCTL" ]; then
		perp_cmd A
		perp_cmd u
	else
		# 没有 perp 时的兜底：daemon 自己会写 pidfile，stop 时按 pid 结束
		ui_line "⚠️ 找不到 perpctl，改用后台进程方式启动（不会自动拉起）"
		( /bin/sh /koolshare/scripts/loginshield-daemon.sh run >>"${LS_RUNDIR}/daemon.out" 2>&1 & )
	fi

	i=0
	while [ $i -lt 20 ]; do
		if ls_daemon_alive; then
			pid=$(ls_daemon_pid)
			ui_line "✅ 服务已启动（pid ${pid}）"
			ls_log "服务已启动 pid=${pid}"
			return 0
		fi
		sleep 1
		i=$((i + 1))
	done

	ui_line "❌ 服务没有在 20 秒内启动"
	ui_line "   perp 状态：$(perp_status_text)"
	ui_line "   请点「诊断日志」查看 ${LS_LOG} 与 daemon.out"
	ls_log "启动超时：perp 状态 $(perp_status_text)"
	return 1
}

stop_service() {
	local keepdb pid i
	keepdb=${1:-0}
	ls_load_config
	ls_log "停止服务（keepdb=${keepdb}）"
	perp_cmd d
	i=0
	while [ $i -lt 5 ] && ls_daemon_alive; do
		sleep 1
		i=$((i + 1))
	done
	if ls_daemon_alive; then
		pid=$(ls_daemon_pid)
		ls_is_daemon_pid "$pid" && kill "$pid" 2>/dev/null
		sleep 1
		ls_is_daemon_pid "$pid" && kill -9 "$pid" 2>/dev/null
	fi
	ls_stop_daemons
	rm -rf "$PERP_DIR" 2>/dev/null

	# 防火墙规则必须干净地撤掉，否则关掉插件后仍会拦人
	if ls_lock; then
		ls_fw_flush
		if [ "$keepdb" != 1 ]; then
			: > "$LS_BAN_DB" 2>/dev/null
			ls_persist_save
		fi
		ls_unlock
	else
		ui_line "⚠️ 状态锁等待超时，防火墙规则可能未完全撤除"
	fi
	rm -f "$LS_PID" 2>/dev/null
	ui_line "⏹ 服务已停止"
	ls_log "服务已停止"
	return 0
}

restart_service() {
	ls_load_config
	if [ "$LS_ENABLE" != 1 ]; then
		ui_line "插件处于关闭状态，无法重启"
		return 0
	fi
	ui_line "🔁 正在重启服务 ..."
	stop_service 1
	start_service
	return $?
}

#-------------------------------------------------------------------------------
# 配置清洗
#-------------------------------------------------------------------------------
sanitize_whitelist() {
	local raw e base bits out n safe glob
	raw=$(printf '%s' "$1" | tr ',;' '  ' | tr '\n\r\t' '   ')
	out=""
	n=0
	case $- in
		*f*) glob=0 ;;
		*) set -f; glob=1 ;;
	esac
	for e in $raw; do
		[ -n "$e" ] || continue
		[ $n -ge "$LS_MAX_WHITELIST" ] && break
		base=$e
		bits=""
		case "$e" in
			*/*)
				bits=${e##*/}
				base=${e%/*}
				case "$bits" in ''|*[!0-9]*) ui_line "忽略无效白名单项：${e}"; continue ;; esac
				bits=$(ls_uint "$bits")
				;;
		esac
		if ls_ip4_norm "$base" >/dev/null 2>&1; then
			if [ -n "$bits" ]; then
				[ "$bits" -le 32 ] || { ui_line "忽略无效白名单项：${e}"; continue; }
				e="${base}/${bits}"
			else
				e=$base
			fi
		elif ls_ip6_norm "$base" >/dev/null 2>&1; then
			if [ -n "$bits" ]; then
				[ "$bits" -le 128 ] || { ui_line "忽略无效白名单项：${e}"; continue; }
				e="${base}/${bits}"
			else
				e=$base
			fi
		else
			safe=$(printf '%s' "$e" | tr -cd 'A-Za-z0-9.:/_%')
			ui_line "忽略无效白名单项：${safe:-?}"
			continue
		fi
		case " ${out} " in
			*" ${e} "*) continue ;;
		esac
		out="${out} ${e}"
		n=$((n + 1))
	done
	[ "${glob:-0}" = 1 ] && set +f
	printf '%s\n' "${out# }"
}

set_int() {
	# key value min max default
	local key val
	key=$1
	val=$(ls_clamp_int "$2" "$3" "$4" "$5")
	dbus set "loginshield_${key}=${val}" 2>/dev/null
	echo "$val"
}

set_bool() {
	# key value default
	local key val
	key=$1
	if ls_is_on "$2"; then val=1; else val=0; fi
	dbus set "loginshield_${key}=${val}" 2>/dev/null
	echo "$val"
}

apply_web_fields() {
	local wl
	loginshield_enable=$(set_bool enable "${loginshield_enable:-0}")
	loginshield_ssh=$(set_bool ssh "${loginshield_ssh:-1}")
	loginshield_web=$(set_bool web "${loginshield_web:-1}")
	loginshield_loginlog=$(set_bool loginlog "${loginshield_loginlog:-1}")
	loginshield_ignore_lan=$(set_bool ignore_lan "${loginshield_ignore_lan:-1}")
	loginshield_increment=$(set_bool increment "${loginshield_increment:-1}")
	loginshield_persist=$(set_bool persist "${loginshield_persist:-1}")
	loginshield_maxretry=$(set_int maxretry "${loginshield_maxretry:-5}" 1 100 5)
	loginshield_findtime=$(set_int findtime "${loginshield_findtime:-600}" 30 86400 600)
	loginshield_bantime=$(set_int bantime "${loginshield_bantime:-600}" 30 2592000 600)
	loginshield_maxbantime=$(set_int maxbantime "${loginshield_maxbantime:-86400}" 60 31536000 86400)
	loginshield_maxbans=$(set_int maxbans "${loginshield_maxbans:-1000}" 1 5000 1000)
	wl=$(sanitize_whitelist "${loginshield_whitelist:-}")
	dbus set "loginshield_whitelist=${wl}" 2>/dev/null
	loginshield_whitelist=$wl
	ls_load_config
}

#-------------------------------------------------------------------------------
# 状态 / 封禁列表
#-------------------------------------------------------------------------------
jail_label() {
	case "$1" in
		ssh) echo "SSH" ;;
		web) echo "Web" ;;
		manual|"") echo "手动" ;;
		*) echo "$1" ;;
	esac
}

human_left() {
	local left
	left=$1
	if [ "$left" -le 0 ]; then
		echo "即将解封"
	elif [ "$left" -lt 60 ]; then
		echo "${left}秒"
	elif [ "$left" -lt 3600 ]; then
		echo "$((left / 60))分$((left % 60))秒"
	elif [ "$left" -lt 86400 ]; then
		echo "$((left / 3600))时$((left % 3600 / 60))分"
	else
		echo "$((left / 86400))天$((left % 86400 / 3600))时"
	fi
}

do_status() {
	local state daemon chain bans fails bantotal drops
	ls_load_config
	ls_stats_read
	bans=$(ls_ban_count)
	fails=$LS_STAT_FAILS
	bantotal=$LS_STAT_BANS

	if [ "$LS_ENABLE" != 1 ]; then
		state="未启用"
	elif ls_daemon_alive; then
		if ls_fw_chain_exists 4 && ls_fw_jump_exists 4; then
			state="运行中"
		else
			state="运行中（防火墙规则未就绪）"
		fi
	elif ls_perp_installed; then
		state="异常：守护进程未运行"
	else
		state="已启用，未启动"
	fi

	if ls_daemon_alive; then
		daemon="运行中（pid $(ls_daemon_pid)）"
	elif ls_perp_installed; then
		daemon="perp 已注册，进程未运行"
	else
		daemon="未运行"
	fi

	if ls_fw_chain_exists 4 && ls_fw_jump_exists 4; then
		chain="就绪（$(ls_fw_rule_count 4) 条规则）"
	else
		chain="未就绪"
	fi

	drops=0
	ls_fw_chain_exists 4 && drops=$(ls_fw_drop_pkts)

	printf '%s|%s|%s|%s|%s|%s|%s|%s|%s' \
		"$state" "$daemon" "$bans" "$fails" "$bantotal" "$chain" "$drops" "$PLUGIN_VER" "$LS_ENABLE"
}

do_banlist() {
	local now tmp ip jail at until fails manual left label manualflag
	now=$(ls_now)
	tmp="${LS_RUNDIR}/banlist.$$"
	[ -f "$LS_BAN_DB" ] || { echo ""; return 0; }
	# 最多展示最近 200 条，新的在前
	tail -n 200 "$LS_BAN_DB" > "$tmp" 2>/dev/null
	awk '{ a[NR] = $0 } END { for (i = NR; i > 0; i--) print a[i] }' "$tmp" 2>/dev/null |
	while IFS='|' read -r ip jail at until fails manual; do
		[ -n "$ip" ] || continue
		until=$(ls_uint "$until")
		fails=$(ls_uint "$fails")
		manual=$(ls_uint "$manual")
		label=$(jail_label "$jail")
		if [ "$manual" = 1 ] || [ "$until" = 0 ]; then
			left="永久"
			manualflag=1
		else
			left=$(human_left $((until - now)))
			manualflag=0
		fi
		# 用 ; 分隔记录、| 分隔字段：整体是一条单行响应，
		# 不依赖 httpdb 对多行 POST body 的处理。
		printf '%s|%s|%s|%s|%s|%s;' "$ip" "$label" "$fails" "$left" "$manualflag" "$(ls_date_from_epoch "$at")"
	done
	rm -f "$tmp" 2>/dev/null
}

ls_date_from_epoch() {
	local e
	e=$(ls_uint "$1")
	[ "$e" -gt 0 ] || { echo "-"; return 0; }
	TZ=UTC-8 date -d "@${e}" +'%m-%d %H:%M' 2>/dev/null || TZ=UTC-8 date -r "$e" +'%m-%d %H:%M' 2>/dev/null || echo "-"
}

ls_dt_from_epoch() {
	local e
	e=$(ls_uint "$1")
	[ "$e" -gt 0 ] || { echo "-"; return 0; }
	TZ=UTC-8 date -d "@${e}" +'%m-%d %H:%M:%S' 2>/dev/null || TZ=UTC-8 date -r "$e" +'%m-%d %H:%M:%S' 2>/dev/null || echo "-"
}

# 登录记录查询（网页 / 命令行共用）
# 参数：jail(all|ssh|web) result(all|ok|fail) 关键字(IP 或用户名) 条数
# 返回单行：time|jail|result|ip|user|reason;  （新的在前，字段均已限字符）
do_loginlog() {
	local jail result kw limit ts j r ip user reason n last_ts last_time
	jail=${1:-all}
	result=${2:-all}
	kw=${3:-}
	limit=${4:-}
	case "$jail" in ssh|web) ;; *) jail=all ;; esac
	case "$result" in ok|fail) ;; *) result=all ;; esac
	[ -n "$limit" ] || limit=50
	limit=$(ls_clamp_int "$limit" 1 300 50)
	kw=$(printf '%s' "$kw" | tr -cd 'A-Za-z0-9.:_@%-')
	[ ${#kw} -gt 40 ] && kw=$(printf '%s' "$kw" | cut -c1-40)
	[ -f "$LS_LOGIN_DB" ] || return 0
	n=0
	last_ts=""
	last_time=""
	awk '{ a[NR] = $0 } END { for (i = NR; i > 0; i--) print a[i] }' "$LS_LOGIN_DB" 2>/dev/null |
	while IFS='|' read -r ts j r ip user reason; do
		[ -n "$ts" ] || continue
		[ "$jail" = all ] || [ "$j" = "$jail" ] || continue
		[ "$result" = all ] || [ "$r" = "$result" ] || continue
		if [ -n "$kw" ]; then
			case "$ip" in
				*"$kw"*) ;;
				*) case "$user" in *"$kw"*) ;; *) continue ;; esac ;;
			esac
		fi
		# 同一秒的多条记录（暴力破解时很常见）只 fork 一次 date
		if [ "$ts" != "$last_ts" ]; then
			last_time=$(ls_dt_from_epoch "$ts")
			last_ts=$ts
		fi
		printf '%s|%s|%s|%s|%s|%s;' "$last_time" "$j" "$r" "$ip" "$user" "$reason"
		n=$((n + 1))
		[ "$n" -ge "$limit" ] && break
	done
}

# 网页参数用单个逗号分隔串传递（jail,result,关键字,条数）：
# httpdb 会把 params 拼进 shell 命令行，空字符串参数会被 shell 吞掉导致后续参数
# 错位，因此网页侧不传空参数；关键字本身已去掉逗号与 shell 元字符。
do_loginlog_spec() {
	local spec lj lres lkw llim
	spec=$1
	case "$spec" in
		*,*,*,*)
			lj=${spec%%,*}
			spec=${spec#*,}
			lres=${spec%%,*}
			spec=${spec#*,}
			lkw=${spec%%,*}
			llim=${spec#*,}
			;;
		*)
			lj=$spec
			lres=all
			lkw=""
			llim=50
			;;
	esac
	do_loginlog "$lj" "$lres" "$lkw" "$llim"
}

#-------------------------------------------------------------------------------
# 诊断报告
#-------------------------------------------------------------------------------
build_diag() {
	local now bans fails bantotal pid _total _ok _fail
	ls_load_config
	ls_build_whitelist
	now=$(ls_now)
	ls_stats_read
	bans=$(ls_ban_count)
	fails=$LS_STAT_FAILS
	bantotal=$LS_STAT_BANS
	pid=$(ls_daemon_pid)

	echo "===================================================================================="
	echo "  LoginShield 诊断报告"
	echo "  生成时间   : $(ls_date)"
	echo "  插件版本   : v${PLUGIN_VER}"
	echo "  系统时间   : ${now}"
	echo "===================================================================================="
	echo ""
	echo "[1/8] 运行状态"
	echo "------------------------------------------------------------------------------------"
	printf '  启用开关   : %s\n' "$([ "$LS_ENABLE" = 1 ] && echo 开 || echo 关)"
	printf '  SSH 防护   : %s\n' "$([ "$LS_SSH" = 1 ] && echo 开 || echo 关)"
	printf '  Web 防护   : %s\n' "$([ "$LS_WEB" = 1 ] && echo 开 || echo 关)"
	printf '  登录记录   : %s\n' "$([ "$LS_LOGINLOG" = 1 ] && echo 开 || echo 关)"
	if ls_daemon_alive; then
		printf '  守护进程   : 运行中（pid %s）\n' "$pid"
	else
		printf '  守护进程   : 未运行\n'
	fi
	printf '  perp 服务  : %s\n' "$(perp_status_text)"
	printf '  运行时长   : %s 秒\n' "$(ls_uint "$(cut -d. -f1 /proc/uptime 2>/dev/null)")"
	echo ""
	echo "[2/8] 策略设置"
	echo "------------------------------------------------------------------------------------"
	printf '  失败阈值   : %s 次 / %s 秒\n' "$LS_MAXRETRY" "$LS_FINDTIME"
	printf '  封禁时长   : %s 秒\n' "$LS_BANTIME"
	printf '  累进封禁   : %s（上限 %s 秒）\n' "$([ "$LS_INCREMENT" = 1 ] && echo 开 || echo 关)" "$LS_MAXBANTIME"
	printf '  内网放行   : %s\n' "$([ "$LS_IGNORE_LAN" = 1 ] && echo 开 || echo 关)"
	printf '  持久化     : %s\n' "$([ "$LS_PERSIST" = 1 ] && echo 开 || echo 关)"
	printf '  封禁上限   : %s 条\n' "$LS_MAXBANS"
	printf '  白名单条数 : %s\n' "$(printf '%s\n' "$LS_WL" | wc -w | tr -d ' ')"
	echo ""
	echo "[3/8] 防火墙"
	echo "------------------------------------------------------------------------------------"
	printf '  链 LOGINSHIELD : %s\n' "$(ls_fw_chain_exists 4 && echo 存在 || echo 不存在)"
	printf '  INPUT 跳转     : %s\n' "$(ls_fw_jump_exists 4 && echo 存在 || echo 不存在)"
	printf '  IPv4 规则数    : %s\n' "$(ls_fw_rule_count 4)"
	printf '  IPv6 可用      : %s\n' "$(ls_fw_has_ip6tables && echo 是 || echo 否)"
	printf '  IPv6 规则数    : %s\n' "$(ls_fw_has_ip6tables && ls_fw_rule_count 6 || echo 0)"
	printf '  累计丢弃包数   : %s\n' "$(ls_fw_drop_pkts)"
	echo ""
	echo "  iptables -S ${LS_CHAIN}："
	iptables -S "$LS_CHAIN" 2>/dev/null | sed 's/^/    /'
	echo ""
	echo "[4/8] 封禁与统计"
	echo "------------------------------------------------------------------------------------"
	printf '  当前封禁   : %s 条\n' "$bans"
	printf '  累计失败   : %s 次\n' "$fails"
	printf '  累计封禁   : %s 次\n' "$bantotal"
	echo ""
	if [ "$bans" -gt 0 ]; then
		echo "  IP                                 来源   失败  剩余"
		while IFS='|' read -r ip jail at until fails manual; do
			[ -n "$ip" ] || continue
			until=$(ls_uint "$until")
			manual=$(ls_uint "$manual")
			if [ "$manual" = 1 ] || [ "$until" = 0 ]; then
				left="永久"
			else
				left=$(human_left $((until - now)))
			fi
			printf '  %-34s %-5s %-4s %s\n' "$ip" "$(jail_label "$jail")" "$(ls_uint "$fails")" "$left"
		done < "$LS_BAN_DB"
	else
		echo "  （当前没有封禁记录）"
	fi
	echo ""
	echo "[5/8] 白名单"
	echo "------------------------------------------------------------------------------------"
	if [ "${LS_IGNORE_LAN:-1}" = 1 ]; then
		echo "  内网 / 本机 / 链路本地 / CGNAT 默认放行：是"
		for e in $LS_LAN_DEFAULT; do
			printf '    %s\n' "$e"
		done
	else
		echo "  内网 / 本机 / 链路本地 / CGNAT 默认放行：否"
	fi
	if [ -n "$LS_WHITELIST_RAW" ]; then
		echo "  用户白名单："
		for e in $LS_WHITELIST_RAW; do
			printf '    %s\n' "$e"
		done
	else
		echo "  用户白名单：（空）"
	fi
	echo ""
	echo "[6/8] 最近事件"
	echo "------------------------------------------------------------------------------------"
	if [ -s "$LS_EVENTS" ]; then
		tail -n 20 "$LS_EVENTS" | while IFS='|' read -r ts action ip jail detail; do
			[ -n "$ts" ] || continue
			printf '    %s  %-6s %-38s %s %s\n' "$(ls_date_from_epoch "$ts")" "$action" "$ip" "$jail" "$detail"
		done
	else
		echo "  （暂无事件）"
	fi
	echo ""
	echo "[7/8] 登录记录"
	echo "------------------------------------------------------------------------------------"
	if [ -s "$LS_LOGIN_DB" ]; then
		_total=$(wc -l < "$LS_LOGIN_DB" 2>/dev/null)
		_ok=$(grep -c '|ok|' "$LS_LOGIN_DB" 2>/dev/null)
		_fail=$(grep -c '|fail|' "$LS_LOGIN_DB" 2>/dev/null)
		printf '  记录条数   : %s（成功 %s / 失败 %s）\n' "${_total:-0}" "${_ok:-0}" "${_fail:-0}"
		echo ""
		echo "  时间               来源  结果  IP                                     用户"
		awk -F'|' '{ a[NR] = $0 } END { for (i = NR; i > 0; i--) print a[i] }' "$LS_LOGIN_DB" 2>/dev/null |
			head -n 12 | while IFS='|' read -r ts jail res ip user reason; do
				[ -n "$ts" ] || continue
				printf '  %s  %-4s %-4s %-38s %s\n' "$(ls_dt_from_epoch "$ts")" "$(jail_label "$jail")" \
					"$([ "$res" = ok ] && echo 成功 || echo 失败)" "$ip" "${user:--}"
			done
	else
		echo "  （暂无登录记录）"
	fi
	echo ""
	echo "[8/8] 系统与工具"
	echo "------------------------------------------------------------------------------------"
	printf '  主机型号   : %s\n' "$(nvram get productid 2>/dev/null)"
	printf '  固件版本   : %s %s\n' "$(nvram get buildno 2>/dev/null)" "$(nvram get extendno 2>/dev/null)"
	printf '  内核       : %s\n' "$(uname -r 2>/dev/null)"
	printf '  syslog     : %s（%s 字节）\n' "$LS_SYSLOG" "$(wc -c < "$LS_SYSLOG" 2>/dev/null)"
	printf '  dropbear   : %s\n' "$(which dropbear 2>/dev/null)"
	printf '  iptables   : %s\n' "$(iptables -V 2>/dev/null)"
	printf '  ip6tables  : %s\n' "$(ip6tables -V 2>/dev/null)"
	printf '  flock      : %s\n' "$(which flock 2>/dev/null)"
	printf '  运行日志   : %s（%s 字节）\n' "$LS_LOG" "$(wc -c < "$LS_LOG" 2>/dev/null)"
	echo ""
	echo "  最近认证失败日志："
	grep -aE 'dropbear\[[0-9]+\]: (Bad password|Bad public key|Max auth tries)|HTTPD: \[LOGIN\].* (fail|captcha error)' "$LS_SYSLOG" 2>/dev/null |
		tail -n 12 | cut -c1-112 | sed 's/^/    /'
	echo ""
	echo "===================================================================================="
	echo "  报告结束"
	echo "===================================================================================="
}

#-------------------------------------------------------------------------------
# 网页命令
#-------------------------------------------------------------------------------
web_main() {
	local id cmd arg
	id=$1
	cmd=$2
	arg=$3
	ls_read_settings

	case "$cmd" in
		status)
			http_response "$(do_status)"
			;;
		banlist)
			http_response "$(do_banlist)"
			;;
		loginlog)
			http_response "$(do_loginlog_spec "$arg")"
			;;
		version)
			http_response "v${PLUGIN_VER}"
			;;
		# 网页动作统一顺序（与 IPTV Proxy 插件一致）：
		#   ui_reset（清空日志文件）→ http_response（立刻回执）→ 干活 → ui_end（写结束标记）
		#
		# 回执必须在干活之前：http_response 把请求 id 立刻回给 httpdb，页面收到后
		# 马上开始轮询日志文件并弹出窗口；真正的启停/封禁可能要好几个秒，放在回执
		# 之后执行。若反过来先干活再回执，按钮点下去要等整个操作跑完才弹窗，
		# 看起来就像「点了没反应」。
		#
		# ui_reset 也必须在回执之前：否则页面轮询时可能读到上一次残留的日志内容，
		# 里面已经带着结束标记，弹窗会立刻被判定为「已完成」并自动关闭。
		web_submit)
			ui_reset
			http_response "$id"
			do_web_submit
			;;
		restart)
			ui_reset
			http_response "$id"
			ui_header
			apply_web_fields
			restart_service
			ui_end
			;;
		disable)
			ui_reset
			http_response "$id"
			ui_header
			dbus set "loginshield_enable=0" 2>/dev/null
			loginshield_enable=0
			stop_service 0
			ui_end
			;;
		ban)
			ui_reset
			http_response "$id"
			ui_header
			do_web_ban "$arg"
			ui_end
			;;
		unban)
			ui_reset
			http_response "$id"
			ui_header
			do_web_unban "$arg"
			ui_end
			;;
		flush)
			ui_reset
			http_response "$id"
			ui_header
			do_web_flush
			ui_end
			;;
		clear_logins)
			ui_reset
			http_response "$id"
			ui_header
			do_web_clear_logins
			ui_end
			;;
		log|diag)
			# 与 web_submit 同一顺序：先清空、再回执、最后生成报告。
			# build_diag 要跑几十条 iptables/ps/perpls 查询，放在回执之前会让
			# 「诊断日志」按钮点下去等一两秒才弹窗。
			ui_reset
			http_response "$id"
			# 过滤掉与结束标记相同的行，避免日志内容把弹窗提前截断
			build_diag 2>/dev/null | grep -v "$LS_TERM" >> "$LS_UI_LOG"
			ui_end
			;;
		*)
			http_response "未知命令: ${cmd}"
			;;
	esac
}

do_web_submit() {
	# 与 IPTV Proxy 插件同一套按钮语义：
	#   enable=1 开启   enable=2 重启   enable=0 关闭
	# 开启/重启都会先把当前表单写进 dbus，所以不再有单独的「保存设置」动作。
	local act
	# 必须先把原始值取下来：apply_web_fields 里的 set_bool 只认 1/on/yes/true，
	# 2（重启）会被判成「关」，归一化之后就丢了。
	act=${loginshield_enable:-0}
	# 先把 enable 归一化成 0/1 再交给 apply_web_fields：1 与 2 都表示「要运行」，
	# 具体是首次启动还是重启由下面的 case 决定。
	case ${act} in
		1|2) loginshield_enable=1 ;;
		*)    loginshield_enable=0 ;;
	esac
	ui_reset
	ui_header
	apply_web_fields
	ui_line "设置已保存：阈值 ${LS_MAXRETRY}/${LS_FINDTIME}s，封禁 ${LS_BANTIME}s，内网放行 $([ "$LS_IGNORE_LAN" = 1 ] && echo 开 || echo 关)"
	ui_line "SSH 防护 $([ "$LS_SSH" = 1 ] && echo 开 || echo 关)，Web 防护 $([ "$LS_WEB" = 1 ] && echo 开 || echo 关)，白名单 $(printf '%s' "$LS_WL" | wc -w | tr -d ' ') 条"
	case ${act} in
		1)
			ui_line "▶ 开启 LoginShield ..."
			dbus set loginshield_enable=1 2>/dev/null
			LS_ENABLE=1
			start_service
			;;
		2)
			ui_line "🔁 重启 LoginShield ..."
			dbus set loginshield_enable=1 2>/dev/null
			LS_ENABLE=1
			restart_service
			;;
		*)
			ui_line "⏹ 关闭 LoginShield，停止服务并撤除防火墙规则 ..."
			dbus set loginshield_enable=0 2>/dev/null
			LS_ENABLE=0
			stop_service 0
			;;
	esac
	ui_end
}

do_web_ban() {
	local ip norm rc
	norm=$(ls_ip_norm "$1") || { ui_line "❌ 无效的 IP 地址：${1:-空}"; return 1; }
	ip=${norm#*|}
	ls_load_config
	ls_build_whitelist
	ls_manual_ban "$ip"
	rc=$?
	case $rc in
		0) ui_line "✅ 已永久封禁 ${ip}" ;;
		2) ui_line "⚠️ ${ip} 在白名单内，未封禁" ;;
		*) ui_line "❌ 封禁 ${ip} 失败（返回码 ${rc}）" ;;
	esac
}

do_web_unban() {
	local ip norm
	norm=$(ls_ip_norm "$1") || { ui_line "❌ 无效的 IP 地址：${1:-空}"; return 1; }
	ip=${norm#*|}
	ls_load_config
	if ! ls_ban_exists "$ip"; then
		ui_line "ℹ️ ${ip} 不在封禁列表中"
		return 0
	fi
	ls_manual_unban "$ip"
	ui_line "✅ 已解除 ${ip} 的封禁"
}

do_web_flush() {
	local n
	ls_load_config
	n=$(ls_ban_count)
	ls_flush_all
	ui_line "✅ 已清空全部封禁（${n} 条）"
}

do_web_clear_logins() {
	ls_load_config
	ls_login_clear
	ui_line "✅ 已清空全部登录记录"
}

#-------------------------------------------------------------------------------
# 命令行 / init.d
#-------------------------------------------------------------------------------
cmd_status() {
	local s
	s=$(do_status)
	echo "$s" | awk -F'|' '{
		printf "状态       : %s\n", $1;
		printf "守护进程   : %s\n", $2;
		printf "当前封禁   : %s\n", $3;
		printf "累计失败   : %s\n", $4;
		printf "累计封禁   : %s\n", $5;
		printf "防火墙链   : %s\n", $6;
		printf "丢弃包数   : %s\n", $7;
		printf "版本       : v%s\n", $8;
	}'
}

cli_main() {
	local cmd arg rc norm ip
	cmd=$1
	arg=$2
	ls_read_settings
	ls_load_config
	ls_build_whitelist

	case "$cmd" in
		start|boot_up)
			if ls_daemon_alive; then
				ls_log "收到 ${cmd}，守护进程已在运行，跳过"
			else
				start_service
			fi
			;;
		stop)
			stop_service 0
			;;
		restart)
			restart_service
			;;
		start_nat)
			[ "$LS_ENABLE" = 1 ] || exit 0
			ls_log "NAT 重启：补回防火墙规则"
			if ls_lock; then
				ls_fw_init
				ls_fw_ensure_bans
				ls_unlock
			fi
			if ! ls_daemon_alive; then
				ls_log "NAT 重启时发现守护进程未运行，重新启动"
				start_service
			fi
			;;
		status)
			cmd_status
			;;
		banlist)
			do_banlist
			echo
			;;
		loginlog)
			do_loginlog "${arg:-all}" "${3:-all}" "${4:-}" "${5:-50}"
			echo
			;;
		ban)
			norm=$(ls_ip_norm "${arg:-}") || { echo "无效 IP：${arg:-空}"; exit 1; }
			ip=${norm#*|}
			ls_manual_ban "$ip"
			rc=$?
			case $rc in
				0) echo "已封禁 ${ip}" ;;
				2) echo "${ip} 在白名单内，未封禁" ;;
				*) echo "封禁失败（返回码 ${rc}）" ;;
			esac
			;;
		unban)
			norm=$(ls_ip_norm "${arg:-}") || { echo "无效 IP：${arg:-空}"; exit 1; }
			ip=${norm#*|}
			ls_manual_unban "$ip"
			echo "已解除 ${ip}"
			;;
		flush)
			ls_flush_all
			echo "已清空全部封禁"
			;;
		diag|log)
			build_diag
			;;
		version)
			echo "v${PLUGIN_VER}"
			;;
		*)
			echo "usage: $0 {start|stop|restart|start_nat|status|banlist|loginlog [ssh|web] [ok|fail] [关键字] [条数]|ban <ip>|unban <ip>|flush|diag|version}" >&2
			exit 2
			;;
	esac
}

#-------------------------------------------------------------------------------
# 入口：纯数字第一参数 = 软件中心 httpdb 请求，否则按命令行处理
#-------------------------------------------------------------------------------
ls_private_dirs || { echo "LoginShield 状态目录不可用" >&2; exit 1; }
case "$1" in
	'')
		cli_main
		;;
	*[!0-9]*)
		cli_main "$@"
		;;
	*)
		web_main "$@"
		;;
esac
