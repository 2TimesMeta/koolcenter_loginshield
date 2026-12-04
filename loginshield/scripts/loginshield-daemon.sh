#!/bin/sh
#===============================================================================
# loginshield-daemon.sh —— LoginShield 后台守护进程
#
# 由 perp 的 rc.main 以 `loginshield-daemon.sh run` 拉起：
#   * 用 tail -F 持续读取 /tmp/syslog.log（BusyBox tail 支持日志轮转重开）
#   * 解析 dropbear 与 httpd 的认证失败行，按来源 IP 累计失败次数
#   * 记录 SSH / Web 认证的成功与失败，供网页「登录记录」筛选查看
#   * 达到阈值后写入封禁表并下发 iptables/ip6tables 规则
#   * 后台 reaper 每 5 秒处理到期解封，每 30 秒校准一次防火墙链
#
# 设计约束：
#   - 目标固件是 BusyBox ash + 老版本 iptables（1.4.12），不用 bash 扩展
#   - 热路径只做字符串匹配；只有命中认证失败行才会 fork date/写状态
#   - 状态文件是唯一事实来源，daemon 被 perp 重启也不会丢封禁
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

#-------------------------------------------------------------------------------
# 日志行解析
#-------------------------------------------------------------------------------
ls_process_line() {
	local line addr ip rest meta app result reason user

	line=$1
	[ -n "$line" ] || return 0
	# 登录记录、SSH 防护、Web 防护全关时不做任何解析
	if [ "${LS_LOGINLOG:-1}" != 1 ] && [ "${LS_SSH:-0}" != 1 ] && [ "${LS_WEB:-0}" != 1 ]; then
		return 0
	fi

	# ---- dropbear：密码/公钥失败 ----
	case "$line" in
		*"dropbear["*"Bad password attempt for "*" from "*|*"dropbear["*"Bad public key attempt for "*" from "*|*"dropbear:"*"Bad password attempt for "*" from "*|*"dropbear:"*"Bad public key attempt for "*" from "*)
			addr=${line##* from }
			ip=$(ls_parse_hostport "$addr") || return 0
			user=""
			case "$line" in
				*"attempt for '"*) user=${line#*"attempt for '"}; user=${user%%"' from "*} ;;
			esac
			case "$line" in
				*"Bad public key attempt"*) reason=pubkey ;;
				*) reason=password ;;
			esac
			ls_handle_auth "$ip" ssh fail "$user" "$reason"
			return 0
			;;
	esac

	# ---- dropbear：密码/公钥认证成功 ----
	case "$line" in
		*"dropbear["*"Password auth succeeded for "*" from "*|*"dropbear:"*"Password auth succeeded for "*" from "*|*"dropbear["*"Pubkey auth succeeded for "*" from "*|*"dropbear:"*"Pubkey auth succeeded for "*" from "*)
			addr=${line##* from }
			ip=$(ls_parse_hostport "$addr") || return 0
			user=""
			case "$line" in
				*"succeeded for '"*) user=${line#*"succeeded for '"}; user=${user%%"'"*} ;;
			esac
			case "$line" in
				*"Pubkey auth succeeded"*) reason=pubkey ;;
				*) reason=password ;;
			esac
			ls_handle_auth "$ip" ssh ok "$user" "$reason"
			return 0
			;;
	esac

	# ---- dropbear：不存在的用户名没有独立 IP 日志，只能在会话退出时补记 ----
	# 已存在用户的失败已经按 Bad password 逐次计数，这里必须跳过，
	# 否则一次 3 次失败会被算成 4 次。
	case "$line" in
		*"dropbear["*"Exit before auth from <"*"Max auth tries reached"*|*"dropbear:"*"Exit before auth from <"*"Max auth tries reached"*)
			case "$line" in
				*"(user '"*) return 0 ;;
			esac
			addr=${line#*"Exit before auth from <"}
			addr=${addr%%>*}
			ip=$(ls_parse_hostport "$addr") || return 0
			user=""
			case "$line" in
				*"- user '"*) user=${line#*"- user '"}; user=${user%%"'"*} ;;
			esac
			ls_handle_auth "$ip" ssh fail "$user" maxauth
			return 0
			;;
	esac

	# ---- httpd：连续失败触发登录锁定（后续失败可能不再逐条打 fail 日志）----
	# 两种写法都兼容：带 "httpd login lock:" 前缀，以及固件直接输出的
	# "Detect abnormal logins ... in login"。
	case "$line" in
		*"httpd login lock:"*" from "*" in login"*|*"Detect abnormal logins at "*" from "*" in login"*)
			ip=${line#*" from "}
			ip=${ip%% in login*}
			[ -n "$ip" ] && ls_handle_auth "$ip" web fail "" lock
			return 0
			;;
	esac

	# ---- httpd：网页 / ASUS App 登录失败、验证码错误、登录成功 ----
	case "$line" in
		*"HTTPD:"*"[LOGIN]"*" fail ("*|*"HTTPD:"*"[LOGIN]"*" captcha error ("*|*"HTTPD:"*"[LOGIN]"*" success ("*)
			result=fail
			reason=web
			case "$line" in
				*" success ("*) result=ok ;;
				*" captcha error ("*) reason=captcha ;;
			esac
			case "$line" in
				*" success ("*) rest=${line#*" success ("} ;;
				*" captcha error ("*) rest=${line#*" captcha error ("} ;;
				*) rest=${line#*" fail ("} ;;
			esac
			ip=${rest%%)*}
			# 从 [LOGIN][<协议>][<Web|APP>] 里取应用名，作为记录的详情
			if [ "$reason" = web ]; then
				meta=${line#*"[LOGIN]["}
				case "$meta" in
					*"]["*)
						app=${meta#*"]["}
						app=${app%%"]"*}
						case "$app" in
							[Ww][Ee][Bb]) reason=web ;;
							[Aa][Pp][Pp]) reason=app ;;
						esac
						;;
				esac
			fi
			[ -n "$ip" ] && ls_handle_auth "$ip" web "$result" "" "$reason"
			return 0
			;;
	esac

	return 0
}

#-------------------------------------------------------------------------------
# 维护循环（reaper）
#-------------------------------------------------------------------------------
ls_reaper_loop() {
	local tick
	LS_IS_REAPER=1
	tick=0
	while kill -0 "$LS_MAIN_PID" 2>/dev/null; do
		sleep 5
		ls_lock || continue
		ls_ban_expire
		tick=$((tick + 1))
		# 防火墙被别的服务重启后，最多 30 秒内自动补回
		[ $((tick % 6)) -eq 0 ] && ls_fw_ensure_bans
		ls_unlock
	done
}

#-------------------------------------------------------------------------------
# 生命周期
#-------------------------------------------------------------------------------
ls_daemon_cleanup() {
	trap - TERM INT EXIT
	if [ -n "${LS_LOGREAD_PID:-}" ]; then
		kill "$LS_LOGREAD_PID" 2>/dev/null
		wait "$LS_LOGREAD_PID" 2>/dev/null
	fi
	if [ -n "${LS_REAPER_PID:-}" ]; then
		kill "$LS_REAPER_PID" 2>/dev/null
		wait "$LS_REAPER_PID" 2>/dev/null
	fi
	# 只删除属于自己的 pidfile：旧实例退出时不能把新实例的 pidfile 抹掉
	if [ "${LS_IS_REAPER:-0}" != 1 ]; then
		_p=$(cat "$LS_PID" 2>/dev/null)
		[ "$_p" = "$$" ] && rm -f "$LS_PID" 2>/dev/null
	fi
	return 0
}

ls_daemon_term() {
	ls_log "收到停止信号，daemon 退出"
	ls_daemon_cleanup
	exit 0
}

ls_daemon_run() {
	local _syslogd _has_o
	ls_private_dirs || exit 1
	ls_state_init
	ls_login_rows_init
	ls_read_settings
	ls_load_config
	if [ "$LS_ENABLE" != 1 ]; then
		ls_log "插件未启用，daemon 不启动"
		exit 0
	fi
	if ! ls_fw_has_iptables; then
		ls_log "找不到 iptables，无法运行"
		exit 1
	fi
	ls_build_whitelist
	ls_log "daemon 启动 v${LS_VERSION}（ssh=${LS_SSH} web=${LS_WEB} 阈值=${LS_MAXRETRY}/${LS_FINDTIME}s 封禁=${LS_BANTIME}s pid=$$）"

	LS_MAIN_PID=$$
	printf '%s\n' "$$" > "$LS_PID"
	trap 'ls_daemon_term' TERM INT
	trap 'ls_daemon_cleanup' EXIT

	ls_fw_init
	# 大量封禁恢复可能超过网页启动等待时间，pidfile 先写好
	ls_ban_restore

	ls_reaper_loop &
	LS_REAPER_PID=$!

	# 轮询 syslog：不依赖 tail -F / mkfifo（本固件 BusyBox 没有 mkfifo），
	# 主循环始终在主 shell 里，TERM 能及时打断，perp 停止不会留下孤儿进程。
	# 判断 syslogd 是否被配置为写文件（-O）。若写文件，只是开机早期文件还没出现，
	# 应继续等文件，而不是错误地切到 logread（logread 对 -O 模式读不到东西）。
	_syslogd=$(ps 2>/dev/null | grep "[s]yslogd")
	case "$_syslogd" in
		*"-O "*) _has_o=1 ;;
		*) _has_o=0 ;;
	esac
	if [ ! -f "$LS_SYSLOG" ] && [ "$_has_o" = 1 ]; then
		i=0
		while [ $i -lt 10 ] && [ ! -f "$LS_SYSLOG" ]; do
			sleep 1
			i=$((i + 1))
		done
	fi
	if [ ! -f "$LS_SYSLOG" ] && [ "$_has_o" = 0 ] && ls_have logread; then
		# 共享内存 syslog（syslogd -C）没有日志文件，改用 logread -f 落到临时文件
		: > "${LS_RUNDIR}/logread.out"
		logread -f > "${LS_RUNDIR}/logread.out" 2>/dev/null &
		LS_LOGREAD_PID=$!
		ls_follow_syslog "${LS_RUNDIR}/logread.out"
	else
		ls_follow_syslog "$LS_SYSLOG"
	fi

	ls_log "syslog 读取结束，daemon 退出（将由 perp 拉起）"
	exit 1
}

# 从上次偏移继续读 syslog；处理轮转（inode 变化）与截断（size 变小）。
# 每秒最多 3 次 fork（ls -i / wc -c / sleep 内建），空闲开销可忽略。
ls_follow_syslog() {
	local file off ino cur_ino cur_size chunk line read_len
	local LC_ALL=C
	file=$1
	chunk="${LS_RUNDIR}/syslog.chunk"
	off=0
	ino=""
	if [ -f "$file" ]; then
		off=$(ls_uint "$(wc -c < "$file" 2>/dev/null)")
		ino=$(ls -iL "$file" 2>/dev/null | awk '{print $1}')
	fi
	while kill -0 "$LS_MAIN_PID" 2>/dev/null; do
		if [ ! -f "$file" ]; then
			sleep 1
			continue
		fi
		cur_ino=$(ls -iL "$file" 2>/dev/null | awk '{print $1}')
		cur_size=$(ls_uint "$(wc -c < "$file" 2>/dev/null)")
		if [ "$cur_ino" != "$ino" ] || [ "$cur_size" -lt "$off" ]; then
			off=0
			ino=$cur_ino
		fi
		if [ "$cur_size" -gt "$off" ]; then
			tail -c +$((off + 1)) "$file" 2>/dev/null |
				head -c $((cur_size - off)) > "$chunk"
			# 轮转或截断可能发生在读取期间，下一轮从新文件头开始。
			[ "$(ls -iL "$file" 2>/dev/null | awk '{print $1}')" = "$cur_ino" ] || { ino=""; continue; }
			read_len=0
			while IFS= read -r line; do
				ls_process_line "$line"
				read_len=$((read_len + ${#line} + 1))
			done < "$chunk"
			# 最后一行尚未写完时保留其起点，等到换行后再计数。
			off=$((off + read_len))
		fi
		sleep 1
	done
	rm -f "$chunk" 2>/dev/null
}
# 单元测试可以只 source 本文件拿解析函数，不启动主循环
if [ "${LS_SOURCE_ONLY:-0}" = "1" ]; then
	return 0 2>/dev/null || exit 0
fi

case "$1" in
	run) ls_daemon_run ;;
	*)
		echo "usage: $0 run" >&2
		exit 2
		;;
esac
