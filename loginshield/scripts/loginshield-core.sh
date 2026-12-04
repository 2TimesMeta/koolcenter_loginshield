#!/bin/sh
#===============================================================================
# loginshield-core.sh —— LoginShield 公共函数库
#
# 只定义常量与函数，source 时不产生副作用，供以下脚本复用：
#   loginshield-daemon.sh   持续读取 syslog、解析失败、维护封禁
#   loginshield_config.sh   软件中心网页后端 / init.d / 命令行
#
# 兼容 BusyBox ash（华硕官改固件 /koolshare 环境），不依赖 bash、python。
#
# 数据布局：
#   /var/run/loginshield/bans.db                当前封禁表（tmpfs，运行态权威数据）
#   /koolshare/configs/loginshield/bans.db      持久化封禁表（重启后恢复）
#   /koolshare/configs/loginshield/history.db   每个 IP 的历史封禁次数（累进封禁）
#   /var/run/loginshield/fail.db                滑动窗口内的失败计数（tmpfs）
#   /var/run/loginshield/{stats,events.log,...} 运行态数据
#
# 所有写操作由调用方先 ls_lock，避免 daemon、reaper、网页后端互相踩踏。
#===============================================================================

: "${LS_MODULE:=loginshield}"
LS_KSROOT=${LS_KSROOT:-/koolshare}
LS_CONFIG_DIR=${LS_CONFIG_DIR:-${LS_KSROOT}/configs/${LS_MODULE}}
LS_RUNDIR=${LS_RUNDIR:-/var/run/${LS_MODULE}}
# 优先 /tmp（内存日志，当前固件在用）；某些固件把 syslog 持久化到 /jffs
if [ -z "${LS_SYSLOG:-}" ]; then
	if [ -f /tmp/syslog.log ]; then
		LS_SYSLOG=/tmp/syslog.log
	elif [ -f /jffs/syslog.log ]; then
		LS_SYSLOG=/jffs/syslog.log
	else
		LS_SYSLOG=/tmp/syslog.log
	fi
fi
LS_CHAIN=${LS_CHAIN:-LOGINSHIELD}

LS_BAN_DB=${LS_BAN_DB:-${LS_RUNDIR}/bans.db}
LS_PERSIST_DB=${LS_PERSIST_DB:-${LS_CONFIG_DIR}/bans.db}
LS_HIST_DB=${LS_HIST_DB:-${LS_CONFIG_DIR}/history.db}
LS_FAIL_DB=${LS_FAIL_DB:-${LS_RUNDIR}/fail.db}
LS_LOGIN_DB=${LS_LOGIN_DB:-${LS_RUNDIR}/logins.db}
LS_STATS=${LS_STATS:-${LS_RUNDIR}/stats}
LS_EVENTS=${LS_EVENTS:-${LS_RUNDIR}/events.log}
LS_LOG=${LS_LOG:-${LS_RUNDIR}/${LS_MODULE}.log}
LS_LOCK=${LS_LOCK:-${LS_RUNDIR}/lock}
LS_PID=${LS_PID:-${LS_RUNDIR}/daemon.pid}
LS_UI_LOG=${LS_UI_LOG:-/tmp/upload/${LS_MODULE}_log.txt}

# 版本号以 dbus 为准（install.sh 从打包进插件的 version 文件读取后写入），
# 脚本里不再硬编码，避免升级时忘记同步。
if [ -z "${LS_VERSION:-}" ]; then
	LS_VERSION=$(dbus get ${LS_MODULE}_version 2>/dev/null)
fi
[ -n "${LS_VERSION:-}" ] || LS_VERSION="unknown"
LS_TERM=${LS_TERM:-LOGINSHIELD_LOG_END_9F3C}

# 默认白名单：内网 / 本机 / 链路本地 / CGNAT（Tailscale 等）/ IPv6 本地地址。
# 这些网段默认不封禁，避免管理员在内网或 VPN 里把自己关在门外；
# 页面上的「内网来源也纳入防护」关掉后，这些默认项不再生效。
LS_LAN_DEFAULT="127.0.0.0/8 10.0.0.0/8 172.16.0.0/12 192.168.0.0/16 169.254.0.0/16 100.64.0.0/10 0.0.0.0/8 224.0.0.0/4 240.0.0.0/4 ::1/128 fe80::/10 fc00::/7"

LS_MAX_WHITELIST=64
LS_MAX_FAILS=4096
LS_MAX_EVENTS=800
LS_MAX_LOGINS=2000

#-------------------------------------------------------------------------------
# 基础工具
#-------------------------------------------------------------------------------
ls_now() {
	date +%s 2>/dev/null || echo 0
}

ls_date() {
	TZ=UTC-8 date +'%Y-%m-%d %H:%M:%S' 2>/dev/null
}

# 这个固件的 BusyBox ash 没有 `command` 内建，统一用 which + 常见路径兜底。
# 只用于 "某个程序是否可用" 的判断，不读取程序输出。
ls_have() {
	local c p
	which "$1" >/dev/null 2>&1 && return 0
	for p in /usr/sbin /usr/bin /sbin /bin /koolshare/bin; do
		[ -x "${p}/$1" ] && return 0
	done
	return 1
}

# pidfile 可能残留或被系统复用，发送信号前核对完整脚本参数。
ls_is_daemon_pid() {
	local pid="$1"
	case "$pid" in ''|0|1|*[!0-9]*) return 1 ;; esac
	[ -r "/proc/$pid/cmdline" ] || return 1
	tr '\0' '\n' < "/proc/$pid/cmdline" 2>/dev/null | awk '
		NR == 1 { shell = ($0 ~ /(^|\/)(a?sh)$/) }
		NR == 2 { script = ($0 == "/koolshare/scripts/loginshield-daemon.sh") }
		NR == 3 { run = ($0 == "run") }
		END { exit !(shell && script && run && NR == 3) }'
}

ls_stop_daemons() {
	local sig pid
	for sig in TERM KILL; do
		for pid in $(ps | awk '/[l]oginshield-daemon/ {print $1}'); do
			ls_is_daemon_pid "$pid" && kill -"$sig" "$pid" 2>/dev/null
		done
		[ "$sig" != TERM ] || sleep 1
	done
	return 0
}

# 固件可能使用 umask 000。运行状态和持久化封禁表只供插件后端读写。
ls_private_dirs() {
	local dir file mode
	for dir in "$LS_RUNDIR" "$LS_CONFIG_DIR"; do
		[ ! -L "$dir" ] || return 1
		(umask 077; mkdir -p "$dir") || return 1
		mode=$(ls -ldn "$dir" | awk '$3 == 0 {print $1}')
		[ -n "$mode" ] || return 1
		[ "$mode" = drwx------ ] || chmod 700 "$dir" || return 1
	done
	# 旧包留下的两个数据库可能仍是 0666。仅处理 root 拥有的普通单链接文件。
	for file in "$LS_PERSIST_DB" "$LS_HIST_DB"; do
		[ ! -L "$file" ] || return 1
		[ -e "$file" ] || continue
		[ -f "$file" ] || return 1
		mode=$(ls -ln "$file" | awk '$2 == 1 && $3 == 0 {print $1}')
		[ -n "$mode" ] || return 1
		[ "$mode" = -rw------- ] || chmod 600 "$file" || return 1
	done
}
ls_read_settings() {
	local key
	for key in enable ssh web loginlog ignore_lan increment persist maxretry findtime bantime maxbantime maxbans whitelist; do
		export "loginshield_${key}=$(dbus get "loginshield_$key" 2>/dev/null)"
	done
}

ls_is_on() {
	case "$1" in
		1|on|yes|true) return 0 ;;
		*) return 1 ;;
	esac
}

# 非负整数清洗（去掉前导 0，避免 ash 把 08 当八进制）
ls_uint() {
	local v=$1
	case "$v" in ''|*[!0-9]*) echo 0; return 0 ;; esac
	while [ ${#v} -gt 1 ] && [ "${v#0}" != "$v" ]; do v=${v#0}; done
	echo "$v"
}

# 整数限幅：value min max default -> 输出合法值
ls_clamp_int() {
	local v min max def
	v=$(ls_uint "$1")
	min=$2
	max=$3
	def=$4
	[ "$v" -lt "$min" ] && { echo "$min"; return 0; }
	[ "$v" -gt "$max" ] && { echo "$max"; return 0; }
	echo "$v"
}

ls_log_rotate() {
	local size
	[ -f "$LS_LOG" ] || return 0
	size=$(wc -c < "$LS_LOG" 2>/dev/null)
	[ "${size:-0}" -gt 262144 ] && mv -f "$LS_LOG" "${LS_LOG}.1" 2>/dev/null
	return 0
}

ls_log() {
	mkdir -p "$LS_RUNDIR" 2>/dev/null
	printf '%s [%s] %s\n' "$(ls_date)" "$$" "$*" >> "$LS_LOG" 2>/dev/null
	ls_log_rotate
	return 0
}

# 需要用户/系统管理员看到的事件：写运行日志，同时投递到 syslog。
# 只在封禁/解封/启停等低频事件调用，避免日志洪水。
ls_notice() {
	ls_log "$*"
	ls_have logger && logger -t "$LS_MODULE" "$*" 2>/dev/null
	return 0
}

ls_event() {
	# action ip jail detail
	mkdir -p "$LS_RUNDIR" 2>/dev/null
	printf '%s|%s|%s|%s|%s\n' "$(ls_now)" "$1" "$2" "$3" "$4" >> "$LS_EVENTS" 2>/dev/null
	local n
	n=$(wc -l < "$LS_EVENTS" 2>/dev/null)
	if [ "${n:-0}" -gt "$LS_MAX_EVENTS" ]; then
		tail -n $((LS_MAX_EVENTS / 2)) "$LS_EVENTS" > "${LS_EVENTS}.tmp" 2>/dev/null &&
			mv -f "${LS_EVENTS}.tmp" "$LS_EVENTS" 2>/dev/null
	fi
	return 0
}

#-------------------------------------------------------------------------------
# 登录记录（SSH / Web 认证成功与失败）
#-------------------------------------------------------------------------------
# 只保留安全字符：用户名与原因来自系统日志，可能被攻击者控制（例如伪造用户名），
# 写入前先限字符集与长度，既不会破坏 "|" / ";" 行格式，也不会在网页上注入内容。
ls_token_safe() {
	printf '%s' "$1" | tr -cd 'A-Za-z0-9._@:-' | cut -c1-"${2:-32}"
}

# 记录一次认证事件：jail(ssh|web) result(ok|fail) ip user reason
# 只有 daemon 写这个文件，不做锁；忙路径只追加一行，超限时保留最近一半。
ls_record_login() {
	local jail result ip user reason
	[ "${LS_LOGINLOG:-1}" = 1 ] || return 0
	jail=$1
	result=$2
	ip=$3
	user=$4
	reason=$5
	printf '%s|%s|%s|%s|%s|%s\n' \
		"$(ls_now)" "$jail" "$result" "$ip" \
		"$(ls_token_safe "$user" 32)" "$(ls_token_safe "$reason" 16)" >> "$LS_LOGIN_DB" 2>/dev/null
	case "${LS_LOGIN_ROWS:-0}" in ''|*[!0-9]*) LS_LOGIN_ROWS=0 ;; esac
	LS_LOGIN_ROWS=$((LS_LOGIN_ROWS + 1))
	if [ "$LS_LOGIN_ROWS" -gt "$LS_MAX_LOGINS" ]; then
		tail -n $((LS_MAX_LOGINS / 2)) "$LS_LOGIN_DB" > "${LS_LOGIN_DB}.tmp" 2>/dev/null &&
			mv -f "${LS_LOGIN_DB}.tmp" "$LS_LOGIN_DB" 2>/dev/null
		LS_LOGIN_ROWS=$((LS_MAX_LOGINS / 2))
	fi
	return 0
}

# daemon 启动时把已有行数读进 LS_LOGIN_ROWS，避免每条记录都 wc -l
ls_login_rows_init() {
	local n
	[ -f "$LS_LOGIN_DB" ] || { LS_LOGIN_ROWS=0; return 0; }
	n=$(wc -l < "$LS_LOGIN_DB" 2>/dev/null)
	LS_LOGIN_ROWS=$(ls_uint "${n:-0}")
	return 0
}

ls_login_clear() {
	: > "$LS_LOGIN_DB" 2>/dev/null
	LS_LOGIN_ROWS=0
	return 0
}

#-------------------------------------------------------------------------------
# 配置
#-------------------------------------------------------------------------------
ls_load_config() {
	LS_ENABLE=$(ls_is_on "${loginshield_enable:-0}" && echo 1 || echo 0)
	LS_SSH=$(ls_is_on "${loginshield_ssh:-1}" && echo 1 || echo 0)
	LS_WEB=$(ls_is_on "${loginshield_web:-1}" && echo 1 || echo 0)
	LS_LOGINLOG=$(ls_is_on "${loginshield_loginlog:-1}" && echo 1 || echo 0)
	LS_IGNORE_LAN=$(ls_is_on "${loginshield_ignore_lan:-1}" && echo 1 || echo 0)
	LS_INCREMENT=$(ls_is_on "${loginshield_increment:-1}" && echo 1 || echo 0)
	LS_PERSIST=$(ls_is_on "${loginshield_persist:-1}" && echo 1 || echo 0)
	LS_MAXRETRY=$(ls_clamp_int "${loginshield_maxretry:-5}" 1 100 5)
	LS_FINDTIME=$(ls_clamp_int "${loginshield_findtime:-600}" 30 86400 600)
	LS_BANTIME=$(ls_clamp_int "${loginshield_bantime:-600}" 30 2592000 600)
	LS_MAXBANTIME=$(ls_clamp_int "${loginshield_maxbantime:-86400}" 60 31536000 86400)
	LS_MAXBANS=$(ls_clamp_int "${loginshield_maxbans:-1000}" 1 5000 1000)
	[ "$LS_MAXBANTIME" -lt "$LS_BANTIME" ] && LS_MAXBANTIME=$LS_BANTIME
	LS_WHITELIST_RAW=${loginshield_whitelist:-}
	return 0
}

#-------------------------------------------------------------------------------
# IP 地址校验 / 规范化
#-------------------------------------------------------------------------------
# IPv4 -> 规范化点分十进制；非法返回 1
ls_ip4_norm() {
	local in o a b c d oldifs i
	in=$1
	case "$in" in
		''|*[!0-9.]*|.*|*.|*..*) return 1 ;;
	esac
	oldifs=$IFS
	IFS=.
	set -- $in
	IFS=$oldifs
	[ $# -eq 4 ] || return 1
	a=$1; b=$2; c=$3; d=$4
	i=1
	for o in "$a" "$b" "$c" "$d"; do
		case "$o" in ''|*[!0-9]*) return 1 ;; esac
		[ ${#o} -le 3 ] || return 1
		while [ ${#o} -gt 1 ] && [ "${o#0}" != "$o" ]; do o=${o#0}; done
		[ "$o" -le 255 ] || return 1
		case $i in
			1) a=$o ;;
			2) b=$o ;;
			3) c=$o ;;
			4) d=$o ;;
		esac
		i=$((i + 1))
	done
	printf '%s.%s.%s.%s\n' "$a" "$b" "$c" "$d"
}

# 把一段用 : 分隔的 IPv6 片段补零后追加到 LS_IP6_OUT / LS_IP6_CNT
ls_ip6_append() {
	local s g oldifs
	s=$1
	[ -n "$s" ] || return 0
	oldifs=$IFS
	IFS=:
	set -- $s
	IFS=$oldifs
	for g in "$@"; do
		case "$g" in ''|*[!0-9a-f]*) return 1 ;; esac
		[ ${#g} -le 4 ] || return 1
		while [ ${#g} -lt 4 ]; do g="0$g"; done
		if [ -z "$LS_IP6_OUT" ]; then
			LS_IP6_OUT=$g
		else
			LS_IP6_OUT="${LS_IP6_OUT}:${g}"
		fi
		LS_IP6_CNT=$((LS_IP6_CNT + 1))
	done
	return 0
}

# IPv6 -> 8 组 4 位小写十六进制（全展开）；非法返回 1
# 支持 :: 缩写、内嵌 IPv4（::ffff:1.2.3.4）与 %zone
ls_ip6_norm() {
	local in pre v4 a b c d h1 h2 left right ln rn hasdc miss i oldifs n
	in=$(printf '%s' "$1" | tr 'A-F' 'a-f')
	in=${in%%\%*}
	case "$in" in ''|*[!0-9a-f:.]*) return 1 ;; esac
	case "$in" in *:*) : ;; *) return 1 ;; esac

	case "$in" in
		*.*)
			v4=${in##*:}
			pre=${in%:*}
			oldifs=$IFS
			IFS=.
			set -- $v4
			IFS=$oldifs
			[ $# -eq 4 ] || return 1
			a=$1; b=$2; c=$3; d=$4
			n=1
			for h1 in "$a" "$b" "$c" "$d"; do
				case "$h1" in ''|*[!0-9]*) return 1 ;; esac
				[ ${#h1} -le 3 ] || return 1
				while [ ${#h1} -gt 1 ] && [ "${h1#0}" != "$h1" ]; do h1=${h1#0}; done
				[ "$h1" -le 255 ] || return 1
				case $n in
					1) a=$h1 ;;
					2) b=$h1 ;;
					3) c=$h1 ;;
					4) d=$h1 ;;
				esac
				n=$((n + 1))
			done
			h1=$(printf '%02x%02x' "$a" "$b")
			h2=$(printf '%02x%02x' "$c" "$d")
			in="${pre}:${h1}:${h2}"
			;;
	esac

	hasdc=0
	case "$in" in
		*::*)
			hasdc=1
			left=${in%%::*}
			right=${in#*::}
			case "$right" in *::*) return 1 ;; esac
			;;
		*)
			left=$in
			right=""
			;;
	esac

	ln=0
	if [ -n "$left" ]; then
		oldifs=$IFS
		IFS=:
		set -- $left
		ln=$#
		IFS=$oldifs
	fi
	rn=0
	if [ -n "$right" ]; then
		oldifs=$IFS
		IFS=:
		set -- $right
		rn=$#
		IFS=$oldifs
	fi

	LS_IP6_OUT=""
	LS_IP6_CNT=0
	ls_ip6_append "$left" || return 1
	if [ "$hasdc" = 1 ]; then
		miss=$((8 - ln - rn))
		[ $miss -ge 1 ] || return 1
		i=0
		while [ $i -lt $miss ]; do
			if [ -z "$LS_IP6_OUT" ]; then
				LS_IP6_OUT=0000
			else
				LS_IP6_OUT="${LS_IP6_OUT}:0000"
			fi
			LS_IP6_CNT=$((LS_IP6_CNT + 1))
			i=$((i + 1))
		done
		ls_ip6_append "$right" || return 1
	else
		[ $ln -eq 8 ] || return 1
	fi
	[ $LS_IP6_CNT -eq 8 ] || return 1
	printf '%s\n' "$LS_IP6_OUT"
}

# 输出 "4|规范化地址" 或 "6|全展开地址"；非法返回 1
ls_ip_norm() {
	local ip n
	ip=$1
	ip=${ip#[}
	ip=${ip%]}
	ip=${ip%%\%*}
	case "$ip" in ''|*[!0-9A-Fa-f:.]*) return 1 ;; esac
	if n=$(ls_ip4_norm "$ip"); then
		printf '4|%s\n' "$n"
		return 0
	fi
	if n=$(ls_ip6_norm "$ip"); then
		printf '6|%s\n' "$n"
		return 0
	fi
	return 1
}

# 从 "1.2.3.4:5678" / "<2001:db8::1:5678>" / "[::1]:22" 中取出地址
ls_parse_hostport() {
	local a ip port
	a=$1
	a=${a#<}
	a=${a%>}
	case "$a" in
		\[*\]:*)
			ip=${a#\[}
			ip=${ip%%\]*}
			printf '%s\n' "$ip"
			return 0
			;;
	esac
	case "$a" in
		*:*:*)
			port=${a##*:}
			case "$port" in ''|*[!0-9]*) return 1 ;; esac
			[ ${#port} -le 5 ] || return 1
			ip=${a%:*}
			;;
		*:*)
			port=${a##*:}
			case "$port" in ''|*[!0-9]*) return 1 ;; esac
			[ ${#port} -le 5 ] || return 1
			ip=${a%:*}
			;;
		*)
			return 1
			;;
	esac
	case "$ip" in ''|*[!0-9A-Fa-f:.]*) return 1 ;; esac
	printf '%s\n' "$ip"
}

#-------------------------------------------------------------------------------
# 白名单（IPv4 / IPv6 CIDR）
#-------------------------------------------------------------------------------
ls_ip4_in_net() {
	local ip net bits a b c d n1 n2 n3 n4 full rem x y div oldifs
	ip=$1; net=$2; bits=$3
	[ "$bits" -ge 0 ] && [ "$bits" -le 32 ] || return 1
	oldifs=$IFS
	IFS=.
	set -- $ip
	a=$1; b=$2; c=$3; d=$4
	set -- $net
	n1=$1; n2=$2; n3=$3; n4=$4
	IFS=$oldifs
	full=$((bits / 8))
	rem=$((bits % 8))
	[ $full -ge 1 ] && [ "$a" != "$n1" ] && return 1
	[ $full -ge 2 ] && [ "$b" != "$n2" ] && return 1
	[ $full -ge 3 ] && [ "$c" != "$n3" ] && return 1
	[ $full -ge 4 ] && [ "$d" != "$n4" ] && return 1
	[ $rem -eq 0 ] && return 0
	case $full in
		0) x=$a; y=$n1 ;;
		1) x=$b; y=$n2 ;;
		2) x=$c; y=$n3 ;;
		3) x=$d; y=$n4 ;;
	esac
	div=$((1 << (8 - rem)))
	[ $((x / div)) -eq $((y / div)) ]
}

ls_ip6_in_net() {
	local hip hnet full rem x y mask
	[ "$3" -ge 0 ] && [ "$3" -le 128 ] || return 1
	hip=$(printf '%s' "$1" | tr -d ':')
	hnet=$(printf '%s' "$2" | tr -d ':')
	[ ${#hip} -eq 32 ] && [ ${#hnet} -eq 32 ] || return 1
	full=$(( $3 / 4 ))
	rem=$(( $3 % 4 ))
	[ "${hip:0:$full}" = "${hnet:0:$full}" ] || return 1
	[ $rem -eq 0 ] && return 0
	x=$((0x${hip:$full:1}))
	y=$((0x${hnet:$full:1}))
	mask=$(( (0xF << (4 - rem)) & 0xF ))
	[ $((x & mask)) -eq $((y & mask)) ]
}

# 构建 LS_WL（"家族|规范化网段|前缀" 空格分隔）；无效项跳过并记日志
ls_build_whitelist() {
	local raw e bits fam norm entry safe n
	LS_WL=""
	raw=$LS_WHITELIST_RAW
	[ "$LS_IGNORE_LAN" = 1 ] && raw="$raw $LS_LAN_DEFAULT"
	raw=$(printf '%s' "$raw" | tr ',;' '  ')
	# 白名单来自用户输入，先关掉通配符展开，避免 "*" 之类被当成文件名
	case $- in
		*f*) _ls_glob=0 ;;
		*) set -f; _ls_glob=1 ;;
	esac
	n=0
	for e in $raw; do
		[ -n "$e" ] || continue
		[ $n -ge $LS_MAX_WHITELIST ] && break
		bits=""
		case "$e" in
			*/*)
				bits=${e##*/}
				e=${e%/*}
				case "$bits" in ''|*[!0-9]*) continue ;; esac
				bits=$(ls_uint "$bits")
				;;
		esac
		e=${e#[}
		e=${e%]}
		e=${e%%\%*}
		if norm=$(ls_ip4_norm "$e"); then
			fam=4
			[ -n "$bits" ] || bits=32
			[ "$bits" -le 32 ] || continue
		elif norm=$(ls_ip6_norm "$e"); then
			fam=6
			[ -n "$bits" ] || bits=128
			[ "$bits" -le 128 ] || continue
		else
			safe=$(printf '%s' "$e" | tr -cd 'A-Za-z0-9.:/_%')
			ls_log "忽略无效白名单项: ${safe:-?}"
			continue
		fi
		entry="${fam}|${norm}|${bits}"
		case " $LS_WL " in
			*" $entry "*) continue ;;
		esac
		LS_WL="${LS_WL} ${entry}"
		n=$((n + 1))
	done
	[ "${_ls_glob:-0}" = 1 ] && set +f
	LS_WL=${LS_WL# }
	return 0
}

# 判断规范化 IP 是否命中白名单
ls_whitelisted() {
	local ip fam e ef rest net bits
	ip=$1
	fam=$2
	for e in $LS_WL; do
		ef=${e%%|*}
		[ "$ef" = "$fam" ] || continue
		rest=${e#*|}
		net=${rest%|*}
		bits=${rest##*|}
		if [ "$fam" = 4 ]; then
			ls_ip4_in_net "$ip" "$net" "$bits" && return 0
		else
			ls_ip6_in_net "$ip" "$net" "$bits" && return 0
		fi
	done
	return 1
}

#-------------------------------------------------------------------------------
# 锁（flock 优先，没有 flock 时退回 mkdir 自旋）
#-------------------------------------------------------------------------------
ls_lock() {
	local i=0
	mkdir -p "$LS_RUNDIR" 2>/dev/null
	if ls_have flock; then
		exec 9>>"$LS_LOCK" || return 1
		while ! flock -n 9 2>/dev/null; do
			i=$((i + 1))
			[ $i -ge 10 ] && { exec 9>&-; return 1; }
			sleep 1
		done
		LS_LOCK_MODE=flock
	else
		while ! mkdir "${LS_LOCK}.d" 2>/dev/null; do
			i=$((i + 1))
			[ $i -ge 10 ] && return 1
			sleep 1
		done
		LS_LOCK_MODE=mkdir
	fi
	LS_LOCKED=1
	return 0
}

ls_unlock() {
	[ "${LS_LOCKED:-0}" = 1 ] || return 0
	case "${LS_LOCK_MODE:-}" in
		flock)
			flock -u 9 2>/dev/null
			exec 9>&-
			;;
		mkdir)
			rmdir "${LS_LOCK}.d" 2>/dev/null
			;;
	esac
	LS_LOCKED=0
	LS_LOCK_MODE=""
	return 0
}

#-------------------------------------------------------------------------------
# 运行态初始化 / 统计
#-------------------------------------------------------------------------------
ls_state_init() {
	mkdir -p "$LS_RUNDIR" "$LS_CONFIG_DIR" 2>/dev/null
	mkdir -p /tmp/upload 2>/dev/null
	[ -f "$LS_FAIL_DB" ] || : > "$LS_FAIL_DB"
	[ -f "$LS_BAN_DB" ] || : > "$LS_BAN_DB"
	[ -f "$LS_LOGIN_DB" ] || : > "$LS_LOGIN_DB"
	[ -f "$LS_EVENTS" ] || : > "$LS_EVENTS"
	[ -f "$LS_STATS" ] || printf '0|0\n' > "$LS_STATS"
	return 0
}

ls_stats_read() {
	LS_STAT_FAILS=0
	LS_STAT_BANS=0
	[ -f "$LS_STATS" ] || return 0
	IFS='|' read -r LS_STAT_FAILS LS_STAT_BANS < "$LS_STATS" 2>/dev/null
	LS_STAT_FAILS=$(ls_uint "${LS_STAT_FAILS:-0}")
	LS_STAT_BANS=$(ls_uint "${LS_STAT_BANS:-0}")
	return 0
}

ls_stats_write() {
	printf '%s|%s\n' "${LS_STAT_FAILS:-0}" "${LS_STAT_BANS:-0}" > "${LS_STATS}.tmp" 2>/dev/null &&
		mv -f "${LS_STATS}.tmp" "$LS_STATS" 2>/dev/null
	return 0
}

ls_stat_bump() {
	ls_stats_read
	case "$1" in
		fails) LS_STAT_FAILS=$((LS_STAT_FAILS + 1)) ;;
		bans) LS_STAT_BANS=$((LS_STAT_BANS + 1)) ;;
	esac
	ls_stats_write
}

#-------------------------------------------------------------------------------
# 失败计数（滑动窗口）
#-------------------------------------------------------------------------------
# 结果放在 LS_FAIL_COUNT；调用方必须已持有锁
ls_fail_inc() {
	local ip jail now cutoff tmp fip fjail fcnt ffirst flast found lines
	ip=$1
	jail=$2
	now=$3
	cutoff=$((now - LS_FINDTIME))
	tmp="${LS_FAIL_DB}.$$"
	found=0
	LS_FAIL_COUNT=0
	lines=0
	: > "$tmp"
	while IFS='|' read -r fip fjail fcnt ffirst flast; do
		[ -n "$fip" ] || continue
		case "$flast" in ''|*[!0-9]*) flast=0 ;; esac
		[ "$flast" -lt "$cutoff" ] && continue
		case "$fcnt" in ''|*[!0-9]*) fcnt=0 ;; esac
		if [ "$fip" = "$ip" ] && [ "$fjail" = "$jail" ]; then
			fcnt=$((fcnt + 1))
			flast=$now
			found=1
			LS_FAIL_COUNT=$fcnt
		fi
		printf '%s|%s|%s|%s|%s\n' "$fip" "$fjail" "$fcnt" "$ffirst" "$flast" >> "$tmp"
		lines=$((lines + 1))
	done < "$LS_FAIL_DB"
	if [ $found -eq 0 ]; then
		LS_FAIL_COUNT=1
		printf '%s|%s|1|%s|%s\n' "$ip" "$jail" "$now" "$now" >> "$tmp"
		lines=$((lines + 1))
	fi
	# 防止大量伪造来源撑爆 tmpfs：超限时只保留最近的记录
	if [ $lines -gt "$LS_MAX_FAILS" ]; then
		tail -n "$LS_MAX_FAILS" "$tmp" > "${tmp}.2" 2>/dev/null &&
			mv -f "${tmp}.2" "$tmp" 2>/dev/null
	fi
	mv -f "$tmp" "$LS_FAIL_DB" 2>/dev/null
	return 0
}

ls_fail_clear() {
	local ip jail tmp fip fjail fcnt ffirst flast
	ip=$1
	jail=$2
	tmp="${LS_FAIL_DB}.$$"
	: > "$tmp"
	[ -f "$LS_FAIL_DB" ] || { mv -f "$tmp" "$LS_FAIL_DB"; return 0; }
	while IFS='|' read -r fip fjail fcnt ffirst flast; do
		[ -n "$fip" ] || continue
		[ "$fip" = "$ip" ] && [ "$fjail" = "$jail" ] && continue
		printf '%s|%s|%s|%s|%s\n' "$fip" "$fjail" "$fcnt" "$ffirst" "$flast" >> "$tmp"
	done < "$LS_FAIL_DB"
	mv -f "$tmp" "$LS_FAIL_DB" 2>/dev/null
	return 0
}

#-------------------------------------------------------------------------------
# 封禁表 / 历史
#-------------------------------------------------------------------------------
ls_ban_count() {
	local n
	[ -f "$LS_BAN_DB" ] || { echo 0; return 0; }
	n=$(wc -l < "$LS_BAN_DB" 2>/dev/null)
	echo "$(ls_uint "${n:-0}")"
}

ls_ban_exists() {
	local ip bip bjail bat buntil bfails bmanual
	[ -f "$LS_BAN_DB" ] || return 1
	while IFS='|' read -r bip bjail bat buntil bfails bmanual; do
		[ "$bip" = "$1" ] && return 0
	done < "$LS_BAN_DB"
	return 1
}

ls_ban_get() {
	local ip bip bjail bat buntil bfails bmanual
	[ -f "$LS_BAN_DB" ] || return 1
	while IFS='|' read -r bip bjail bat buntil bfails bmanual; do
		if [ "$bip" = "$1" ]; then
			LS_BAN_JAIL=$bjail
			LS_BAN_AT=$bat
			LS_BAN_UNTIL=$buntil
			LS_BAN_FAILS=$bfails
			LS_BAN_MANUAL=$bmanual
			return 0
		fi
	done < "$LS_BAN_DB"
	return 1
}

ls_hist_get() {
	local ip hip hb hl
	LS_HIST_BANS=0
	LS_HIST_LAST=0
	[ -f "$LS_HIST_DB" ] || return 0
	while IFS='|' read -r hip hb hl; do
		if [ "$hip" = "$1" ]; then
			LS_HIST_BANS=$(ls_uint "${hb:-0}")
			LS_HIST_LAST=$(ls_uint "${hl:-0}")
			return 0
		fi
	done < "$LS_HIST_DB"
	return 0
}

ls_hist_set() {
	local ip bans now tmp hip hb hl lines
	ip=$1
	bans=$2
	now=$3
	tmp="${LS_HIST_DB}.$$"
	lines=0
	: > "$tmp"
	if [ -f "$LS_HIST_DB" ]; then
		while IFS='|' read -r hip hb hl; do
			[ -n "$hip" ] || continue
			[ "$hip" = "$ip" ] && continue
			# 30 天没再犯就丢弃，避免历史表无限增长
			case "$hl" in ''|*[!0-9]*) hl=0 ;; esac
			[ "$hl" -gt 0 ] && [ $((now - hl)) -gt 2592000 ] && continue
			printf '%s|%s|%s\n' "$hip" "$hb" "$hl" >> "$tmp"
			lines=$((lines + 1))
		done < "$LS_HIST_DB"
	fi
	printf '%s|%s|%s\n' "$ip" "$bans" "$now" >> "$tmp"
	lines=$((lines + 1))
	if [ $lines -gt 1000 ]; then
		tail -n 1000 "$tmp" > "${tmp}.2" 2>/dev/null && mv -f "${tmp}.2" "$tmp" 2>/dev/null
	fi
	mv -f "$tmp" "$LS_HIST_DB" 2>/dev/null
	return 0
}

ls_persist_save() {
	mkdir -p "$LS_CONFIG_DIR" 2>/dev/null
	if [ "${LS_PERSIST:-1}" = 1 ]; then
		cp -f "$LS_BAN_DB" "${LS_PERSIST_DB}.tmp" 2>/dev/null &&
			mv -f "${LS_PERSIST_DB}.tmp" "$LS_PERSIST_DB" 2>/dev/null
	else
		: > "$LS_PERSIST_DB" 2>/dev/null
	fi
	return 0
}

ls_ban_family() {
	case "$1" in
		*:*) echo 6 ;;
		*) echo 4 ;;
	esac
}

#-------------------------------------------------------------------------------
# 防火墙（iptables / ip6tables 专用链）
#-------------------------------------------------------------------------------
ls_fw_has_iptables() {
	ls_have iptables
}

ls_fw_has_ip6tables() {
	ls_have ip6tables && ip6tables -n -L INPUT >/dev/null 2>&1
}

ls_fw_chain_exists() {
	case "$1" in
		6) ip6tables -S "$LS_CHAIN" >/dev/null 2>&1 ;;
		*) iptables -S "$LS_CHAIN" >/dev/null 2>&1 ;;
	esac
}

ls_fw_init_one() {
	local fam i
	fam=$1
	for i in 1 2 3 4 5; do
		if [ "$fam" = 6 ]; then
			ip6tables -C INPUT -j "$LS_CHAIN" >/dev/null 2>&1 || break
			ip6tables -D INPUT -j "$LS_CHAIN" >/dev/null 2>&1
		else
			iptables -C INPUT -j "$LS_CHAIN" >/dev/null 2>&1 || break
			iptables -D INPUT -j "$LS_CHAIN" >/dev/null 2>&1
		fi
	done
	if [ "$fam" = 6 ]; then
		ip6tables -S "$LS_CHAIN" >/dev/null 2>&1 || ip6tables -N "$LS_CHAIN" >/dev/null 2>&1
		ip6tables -I INPUT 1 -j "$LS_CHAIN" >/dev/null 2>&1
	else
		iptables -S "$LS_CHAIN" >/dev/null 2>&1 || iptables -N "$LS_CHAIN" >/dev/null 2>&1
		iptables -I INPUT 1 -j "$LS_CHAIN" >/dev/null 2>&1
	fi
	return 0
}

ls_fw_init() {
	ls_fw_has_iptables && ls_fw_init_one 4
	ls_fw_has_ip6tables && ls_fw_init_one 6
	return 0
}

ls_fw_rule_exists() {
	local ip fam
	ip=$1
	fam=$2
	case "$fam" in
		6) ip6tables -C "$LS_CHAIN" -s "$ip" -j DROP >/dev/null 2>&1 ;;
		*) iptables -C "$LS_CHAIN" -s "$ip" -j DROP >/dev/null 2>&1 ;;
	esac
}

ls_fw_ban() {
	local ip fam
	ip=$1
	fam=$2
	ls_fw_rule_exists "$ip" "$fam" && return 0
	case "$fam" in
		6)
			ip6tables -A "$LS_CHAIN" -s "$ip" -j DROP >/dev/null 2>&1
			;;
		*)
			iptables -A "$LS_CHAIN" -s "$ip" -j DROP >/dev/null 2>&1
			;;
	esac
	return $?
}

ls_fw_unban() {
	local ip fam i
	ip=$1
	fam=$2
	i=0
	while [ $i -lt 5 ] && ls_fw_rule_exists "$ip" "$fam"; do
		if [ "$fam" = 6 ]; then
			ip6tables -D "$LS_CHAIN" -s "$ip" -j DROP >/dev/null 2>&1
		else
			iptables -D "$LS_CHAIN" -s "$ip" -j DROP >/dev/null 2>&1
		fi
		i=$((i + 1))
	done
	return 0
}

ls_fw_flush_one() {
	local fam i
	fam=$1
	i=0
	while [ $i -lt 5 ]; do
		if [ "$fam" = 6 ]; then
			ip6tables -C INPUT -j "$LS_CHAIN" >/dev/null 2>&1 || break
			ip6tables -D INPUT -j "$LS_CHAIN" >/dev/null 2>&1
		else
			iptables -C INPUT -j "$LS_CHAIN" >/dev/null 2>&1 || break
			iptables -D INPUT -j "$LS_CHAIN" >/dev/null 2>&1
		fi
		i=$((i + 1))
	done
	if [ "$fam" = 6 ]; then
		ip6tables -F "$LS_CHAIN" >/dev/null 2>&1
		ip6tables -X "$LS_CHAIN" >/dev/null 2>&1
	else
		iptables -F "$LS_CHAIN" >/dev/null 2>&1
		iptables -X "$LS_CHAIN" >/dev/null 2>&1
	fi
	return 0
}

ls_fw_flush() {
	ls_fw_has_iptables && ls_fw_flush_one 4
	ls_fw_has_ip6tables && ls_fw_flush_one 6
	return 0
}

# 只清空规则，保留链和 INPUT 跳转（插件仍在运行时用）
ls_fw_clear_rules() {
	ls_fw_has_iptables && iptables -F "$LS_CHAIN" >/dev/null 2>&1
	ls_fw_has_ip6tables && ip6tables -F "$LS_CHAIN" >/dev/null 2>&1
	return 0
}

ls_fw_rule_count() {
	local fam
	fam=$1
	if [ "$fam" = 6 ]; then
		ip6tables -S "$LS_CHAIN" 2>/dev/null | grep -c '^-A' 2>/dev/null
	else
		iptables -S "$LS_CHAIN" 2>/dev/null | grep -c '^-A' 2>/dev/null
	fi
	return 0
}

ls_fw_drop_pkts() {
	local a b
	a=$(iptables -L "$LS_CHAIN" -n -v -x 2>/dev/null | awk 'NR > 2 { s += $1 } END { print s + 0 }')
	b=$(ip6tables -L "$LS_CHAIN" -n -v -x 2>/dev/null | awk 'NR > 2 { s += $1 } END { print s + 0 }')
	echo $(( $(ls_uint "${a:-0}") + $(ls_uint "${b:-0}") ))
}

ls_fw_jump_exists() {
	case "$1" in
		6) ip6tables -C INPUT -j "$LS_CHAIN" >/dev/null 2>&1 ;;
		*) iptables -C INPUT -j "$LS_CHAIN" >/dev/null 2>&1 ;;
	esac
}

# 把 DB 里的封禁重新灌进防火墙；链/跳转丢失或规则数量不一致时重建。
# 正常情况下只做两次计数对比，不会对每条封禁都 fork 一次 iptables。
ls_fw_ensure_bans() {
	local db4 db6 r4 r6 ip jail at until fails manual need_init
	[ -f "$LS_BAN_DB" ] || return 1
	ls_fw_has_iptables || return 1

	db4=0
	db6=0
	while IFS='|' read -r ip jail at until fails manual; do
		[ -n "$ip" ] || continue
		case "$ip" in *:*) db6=$((db6 + 1)) ;; *) db4=$((db4 + 1)) ;; esac
	done < "$LS_BAN_DB"

	need_init=0
	ls_fw_chain_exists 4 || need_init=1
	ls_fw_jump_exists 4 || need_init=1
	if [ "$db6" -gt 0 ] || ls_fw_has_ip6tables; then
		ls_fw_has_ip6tables || { ls_log "有 IPv6 封禁但 ip6tables 不可用"; }
		ls_fw_has_ip6tables && { ls_fw_chain_exists 6 || need_init=1; }
		ls_fw_has_ip6tables && { ls_fw_jump_exists 6 || need_init=1; }
	fi
	if [ $need_init -eq 1 ]; then
		ls_fw_init
	fi

	r4=$(ls_uint "$(ls_fw_rule_count 4)")
	r6=0
	ls_fw_has_ip6tables && r6=$(ls_uint "$(ls_fw_rule_count 6)")

	if [ "$db4" = "$r4" ] && [ "$db6" = "$r6" ]; then
		return 0
	fi

	ls_log "防火墙规则与封禁表不一致（v4 ${r4}/${db4}，v6 ${r6}/${db6}），重建规则"
	if ls_fw_has_iptables; then
		iptables -F "$LS_CHAIN" >/dev/null 2>&1
	fi
	if ls_fw_has_ip6tables; then
		ip6tables -F "$LS_CHAIN" >/dev/null 2>&1
	fi
	while IFS='|' read -r ip jail at until fails manual; do
		[ -n "$ip" ] || continue
		case "$ip" in
			*:*) ls_fw_ban "$ip" 6 ;;
			*) ls_fw_ban "$ip" 4 ;;
		esac
	done < "$LS_BAN_DB"
	return 0
}

#-------------------------------------------------------------------------------
# 封禁 / 解封 / 过期（调用方持有锁）
#-------------------------------------------------------------------------------
ls_ban_duration() {
	# $1 = 历史封禁次数（本次封禁之前） -> 输出本次时长
	local hb dur i
	hb=$1
	dur=$LS_BANTIME
	if [ "$LS_INCREMENT" = 1 ] && [ "$hb" -gt 0 ]; then
		i=0
		while [ $i -lt "$hb" ] && [ "$dur" -lt "$LS_MAXBANTIME" ]; do
			dur=$((dur * 2))
			i=$((i + 1))
		done
		[ "$dur" -gt "$LS_MAXBANTIME" ] && dur=$LS_MAXBANTIME
	fi
	echo "$dur"
}

ls_ban_evict_oldest() {
	local ip bip bjail bat buntil bfails bmanual best bestat
	best=""
	bestat=0
	[ -f "$LS_BAN_DB" ] || return 1
	while IFS='|' read -r bip bjail bat buntil bfails bmanual; do
		[ -n "$bip" ] || continue
		[ "$bmanual" = 1 ] && continue
		bat=$(ls_uint "$bat")
		if [ -z "$best" ] || [ "$bat" -lt "$bestat" ]; then
			best=$bip
			bestat=$bat
		fi
	done < "$LS_BAN_DB"
	[ -n "$best" ] || return 1
	ls_log "封禁表已满（${LS_MAXBANS}），清理最早的一条：${best}"
	ls_ban_del "$best" 1
	return 0
}

ls_ban_add() {
	local ip jail fails manual fam now until dur hb cnt
	ip=$1
	jail=$2
	fails=$3
	manual=$4
	ls_ban_exists "$ip" && return 0

	fam=$(ls_ban_family "$ip")
	if [ "$fam" = 6 ]; then
		ls_fw_has_ip6tables || { ls_log "没有 ip6tables，无法封禁 ${ip}"; return 1; }
	else
		ls_fw_has_iptables || { ls_log "没有 iptables，无法封禁 ${ip}"; return 1; }
	fi

	cnt=$(ls_ban_count)
	if [ "$cnt" -ge "$LS_MAXBANS" ]; then
		ls_ban_evict_oldest || true
	fi

	now=$(ls_now)
	hb=0
	until=0
	dur=0
	if [ "$manual" = 1 ]; then
		until=0
	else
		ls_hist_get "$ip"
		hb=$LS_HIST_BANS
		[ "$LS_HIST_LAST" -gt 0 ] && [ $((now - LS_HIST_LAST)) -gt 604800 ] && hb=0
		dur=$(ls_ban_duration "$hb")
		until=$((now + dur))
	fi

	if ! ls_fw_chain_exists "$fam" || ! ls_fw_jump_exists "$fam"; then
		ls_fw_init
	fi
	if ! ls_fw_ban "$ip" "$fam"; then
		ls_log "封禁失败（iptables 返回错误）：${ip}"
		return 1
	fi
	printf '%s|%s|%s|%s|%s|%s\n' "$ip" "$jail" "$now" "$until" "$fails" "$manual" >> "$LS_BAN_DB"
	if [ "$manual" != 1 ]; then
		ls_hist_set "$ip" $((hb + 1)) "$now"
	fi
	ls_persist_save
	ls_stat_bump bans
	ls_event ban "$ip" "$jail" "$fails"
	if [ "$manual" = 1 ]; then
		ls_notice "手动封禁 ${ip}（永久，${jail}）"
	else
		ls_notice "封禁 ${ip} ${dur}s（${jail}，失败 ${fails} 次）"
	fi
	return 0
}

ls_ban_del() {
	local ip keepdb tmp bip bjail bat buntil bfails bmanual found fam
	ip=$1
	keepdb=$2
	found=0
	fam=$(ls_ban_family "$ip")
	ls_fw_unban "$ip" "$fam"

	tmp="${LS_BAN_DB}.$$"
	: > "$tmp"
	if [ -f "$LS_BAN_DB" ]; then
		while IFS='|' read -r bip bjail bat buntil bfails bmanual; do
			[ -n "$bip" ] || continue
			if [ "$bip" = "$ip" ]; then
				found=1
				continue
			fi
			printf '%s|%s|%s|%s|%s|%s\n' "$bip" "$bjail" "$bat" "$buntil" "$bfails" "$bmanual" >> "$tmp"
		done < "$LS_BAN_DB"
	fi
	mv -f "$tmp" "$LS_BAN_DB" 2>/dev/null
	[ "$keepdb" = 1 ] || ls_persist_save
	if [ $found -eq 1 ]; then
		ls_event unban "$ip" "" ""
		ls_notice "解除封禁 ${ip}"
	fi
	return 0
}

ls_ban_expire() {
	local now tmp ip jail at until fails manual changed
	now=$(ls_now)
	tmp="${LS_BAN_DB}.$$"
	changed=0
	: > "$tmp"
	[ -f "$LS_BAN_DB" ] || { mv -f "$tmp" "$LS_BAN_DB"; return 0; }
	while IFS='|' read -r ip jail at until fails manual; do
		[ -n "$ip" ] || continue
		until=$(ls_uint "$until")
		if [ "$until" -gt 0 ] && [ "$until" -le "$now" ]; then
			ls_fw_unban "$ip" "$(ls_ban_family "$ip")"
			ls_event unban "$ip" "$jail" "expired"
			ls_log "封禁到期，解封 ${ip}（${jail}）"
			changed=1
			continue
		fi
		printf '%s|%s|%s|%s|%s|%s\n' "$ip" "$jail" "$at" "$until" "$fails" "$manual" >> "$tmp"
	done < "$LS_BAN_DB"
	mv -f "$tmp" "$LS_BAN_DB" 2>/dev/null
	[ $changed -eq 1 ] && ls_persist_save
	return 0
}

# 从持久化表恢复封禁（daemon 启动时调用）
ls_ban_restore() {
	local pfile ip jail at until fails manual n ipn fam now
	: > "$LS_BAN_DB"
	# 先清空旧规则：即使没有持久化表 / 时钟异常，也不能让上一次运行的规则残留
	ls_fw_init
	ls_fw_clear_rules
	[ "${LS_PERSIST:-1}" = 1 ] || { ls_persist_save; return 0; }
	pfile="$LS_PERSIST_DB"
	[ -f "$pfile" ] || return 0
	now=$(ls_now)
	# 开机早期系统时间可能还没校准（1970），这时持久化的绝对时间不可信。
	if [ "$now" -lt 1600000000 ]; then
		ls_log "系统时间未校准（${now}），跳过封禁恢复"
		return 0
	fi
	n=0
	while IFS='|' read -r ip jail at until fails manual; do
		[ -n "$ip" ] || continue
		ipn=$(ls_ip_norm "$ip") || continue
		ip=${ipn#*|}
		fam=${ipn%%|*}
		ls_whitelisted "$ip" "$fam" && { ls_log "恢复时跳过白名单地址 ${ip}"; continue; }
		until=$(ls_uint "$until")
		manual=$(ls_uint "$manual")
		if [ "$manual" != 1 ] && [ "$until" -gt 0 ] && [ "$until" -le "$now" ]; then
			continue
		fi
		ls_fw_ban "$ip" "$fam" || continue
		printf '%s|%s|%s|%s|%s|%s\n' "$ip" "${jail:-manual}" "$(ls_uint "$at")" "$until" "$(ls_uint "$fails")" "$manual" >> "$LS_BAN_DB"
		n=$((n + 1))
	done < "$pfile"
	[ $n -gt 0 ] && ls_log "已从持久化表恢复 ${n} 条封禁"
	ls_persist_save
	return 0
}

#-------------------------------------------------------------------------------
# 事件入口
#-------------------------------------------------------------------------------
# 处理一次认证事件（成功或失败）：先写登录记录，再看是否需要进入封禁判定。
# 记录不受 ssh/web 防护开关影响（由 loginshield_loginlog 单独控制），
# 这样只开一项防护时另一项的登录记录仍然完整。调用方不持锁。
ls_handle_auth() {
	local raw jail result user reason norm ip
	raw=$1
	jail=$2
	result=$3
	user=$4
	reason=$5
	[ -n "$raw" ] || return 0
	norm=$(ls_ip_norm "$raw") || return 0
	ip=${norm#*|}
	ls_record_login "$jail" "$result" "$ip" "$user" "$reason"
	[ "$result" = fail ] || return 0
	case "$jail" in
		ssh) [ "${LS_SSH:-0}" = 1 ] || return 0 ;;
		web) [ "${LS_WEB:-0}" = 1 ] || return 0 ;;
		*) return 0 ;;
	esac
	ls_handle_failure "$ip" "$jail"
	return 0
}

# 处理一次认证失败：地址先规范化，白名单直接放过，达到阈值立即封禁。
# 调用方不持锁；内部按需加锁。
ls_handle_failure() {
	local raw jail norm fam ip now cnt
	raw=$1
	jail=$2
	norm=$(ls_ip_norm "$raw") || return 0
	fam=${norm%%|*}
	ip=${norm#*|}
	ls_whitelisted "$ip" "$fam" && return 0

	ls_lock || { ls_log "锁等待超时，丢弃事件 ${ip}"; return 0; }
	if ls_ban_exists "$ip"; then
		ls_stat_bump fails
		ls_unlock
		return 0
	fi
	now=$(ls_now)
	ls_fail_inc "$ip" "$jail" "$now"
	cnt=$LS_FAIL_COUNT
	ls_stat_bump fails
	if [ "$cnt" -ge "$LS_MAXRETRY" ]; then
		ls_fail_clear "$ip" "$jail"
		ls_ban_add "$ip" "$jail" "$cnt" 0
	fi
	ls_unlock
	return 0
}

# 手动封禁（永久）：网页/命令行共用
ls_manual_ban() {
	local norm fam ip
	norm=$(ls_ip_norm "$1") || return 1
	fam=${norm%%|*}
	ip=${norm#*|}
	ls_whitelisted "$ip" "$fam" && return 2
	ls_lock || return 3
	ls_ban_add "$ip" manual 0 1
	ls_unlock
	return 0
}

ls_manual_unban() {
	local norm ip
	norm=$(ls_ip_norm "$1") || return 1
	ip=${norm#*|}
	ls_lock || return 3
	ls_ban_del "$ip" 0
	ls_unlock
	return 0
}

ls_flush_all() {
	ls_lock || return 1
	: > "$LS_BAN_DB"
	ls_fw_clear_rules
	ls_persist_save
	ls_event flush "" "" ""
	ls_notice "已清空全部封禁"
	ls_unlock
	return 0
}
