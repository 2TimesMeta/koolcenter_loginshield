#!/bin/sh
#===============================================================================
# LoginShield —— 卸载脚本
#===============================================================================

source /koolshare/scripts/base.sh

MODULE=loginshield
PLUVER=$(dbus get softcenter_module_${MODULE}_version)

echo_date "========================================================================"
echo_date "                    LoginShield 卸载"
echo_date "========================================================================"

#-------------------------- 1. 停止服务 ---------------------------------------
echo_date "🛑 停止服务并撤除防火墙规则 ..."
if [ -f /koolshare/scripts/${MODULE}_config.sh ]; then
	/koolshare/scripts/${MODULE}_config.sh stop >/dev/null 2>&1
fi

_PID=$(cat /tmp/${MODULE}-run/daemon.pid 2>/dev/null)
[ -n "${_PID}" ] && kill "${_PID}" >/dev/null 2>&1
sleep 1
[ -n "${_PID}" ] && kill -9 "${_PID}" >/dev/null 2>&1
for _p in $(ps 2>/dev/null | grep "[l]oginshield-daemon" | awk '{print $1}'); do
	kill -9 "${_p}" >/dev/null 2>&1
done

[ -x /koolshare/bin/perpctl ] && perpctl -b /koolshare/perp d ${MODULE} >/dev/null 2>&1
rm -rf /koolshare/perp/${MODULE}

# 双保险：无论 config 是否还在，都清掉链
for _b in iptables ip6tables; do
	which ${_b} >/dev/null 2>&1 || continue
	_i=0
	while [ ${_i} -lt 5 ]; do
		${_b} -C INPUT -j LOGINSHIELD >/dev/null 2>&1 || break
		${_b} -D INPUT -j LOGINSHIELD >/dev/null 2>&1
		_i=$((_i + 1))
	done
	${_b} -F LOGINSHIELD >/dev/null 2>&1
	${_b} -X LOGINSHIELD >/dev/null 2>&1
done

#-------------------------- 2. 删除文件 ---------------------------------------
echo_date "🗑  删除插件文件 ..."
rm -f /koolshare/init.d/S99${MODULE}.sh
rm -f /koolshare/init.d/N99${MODULE}.sh
rm -f /koolshare/scripts/${MODULE}_config.sh
rm -f /koolshare/scripts/${MODULE}-core.sh
rm -f /koolshare/scripts/${MODULE}-daemon.sh
rm -f /koolshare/scripts/uninstall_${MODULE}.sh
rm -f /koolshare/webs/Module_${MODULE}.asp
rm -f /koolshare/res/icon-${MODULE}.png
rm -rf /koolshare/configs/${MODULE}
rm -rf /tmp/${MODULE} /tmp/${MODULE}.tar.gz /tmp/${MODULE}-run
rm -f /tmp/upload/${MODULE}_log.txt
rm -f /var/lock/${MODULE}.lock

#-------------------------- 3. 清理设置 ---------------------------------------
echo_date "🧹 清理设置记录 ..."
for K in enable ssh web ignore_lan increment persist maxretry findtime bantime \
         maxbantime maxbans whitelist version; do
	dbus remove ${MODULE}_${K} >/dev/null 2>&1
done
for K in install version name title description md5; do
	dbus remove softcenter_module_${MODULE}_${K} >/dev/null 2>&1
done

sync
echo_date "✅ LoginShield（v${PLUVER:-?}）已完全卸载！"
echo_date "========================================================================"
exit 0
