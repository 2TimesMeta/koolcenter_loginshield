#!/bin/sh
#===============================================================================
# LoginShield —— koolshare 软件中心安装脚本
#
# 目标环境：koolshare 官改 Asuswrt（hnd / mtk / qca / ipq32 / ipq64），BusyBox ash。
# 依赖：iptables（必需）、ip6tables（可选）、flock（可选）、perp（可选）、
#       dropbear 与 /tmp/syslog.log（SSH 防护需要）。
#
# 本脚本只做文件落位、初始化设置和启停钩子；封禁逻辑在 scripts/ 下。
#===============================================================================

. /koolshare/scripts/base.sh

MODULE=loginshield
DIR=$(cd "$(dirname "$0")" && pwd)
# 版本号只认打包进插件的 version 文件（由 build.py 从 config.json.js 生成），
# 缺失说明安装包不完整，直接终止，避免软件中心记录一个错误的版本号。
PLUVER=$(cat "${DIR}/version" 2>/dev/null)
if [ -z "${PLUVER}" ]; then
	echo_date "❌ 安装包缺少 version 文件，安装终止！"
	exit 1
fi

echo_date "========================================================================"
echo_date "                    LoginShield 安装"
echo_date "========================================================================"

#-------------------------- 1. 环境检查 ----------------------------------------
echo_date "🔍 检查运行环境 ..."

if [ ! -x /usr/sbin/iptables ] && [ ! -x /sbin/iptables ] && ! which iptables >/dev/null 2>&1; then
	echo_date "❌ 找不到 iptables，本插件无法工作，安装终止！"
	exit 1
fi
echo_date "✅ iptables: $(iptables -V 2>/dev/null)"

if which ip6tables >/dev/null 2>&1; then
	echo_date "✅ ip6tables: $(ip6tables -V 2>/dev/null)"
else
	echo_date "⚠️ 没有 ip6tables，IPv6 来源将无法封禁"
fi

if [ -x /usr/sbin/dropbear ] || which dropbear >/dev/null 2>&1; then
	echo_date "✅ dropbear: $(dropbear -h 2>&1 | head -n 1)"
else
	echo_date "⚠️ 没找到 dropbear，SSH 防护可能无法工作（Web 防护不受影响）"
fi

if [ -f /tmp/syslog.log ]; then
	echo_date "✅ syslog: /tmp/syslog.log"
elif [ -f /jffs/syslog.log ]; then
	echo_date "✅ syslog: /jffs/syslog.log"
elif which logread >/dev/null 2>&1; then
	echo_date "⚠️ 没有 syslog 文件，将使用 logread -f 读取内存日志"
else
	echo_date "❌ 既没有 syslog 文件也没有 logread，无法读取登录日志！"
	exit 1
fi

if which flock >/dev/null 2>&1; then
	echo_date "✅ flock: $(which flock 2>/dev/null)"
else
	echo_date "⚠️ 没有 flock，将使用 mkdir 锁（仍可工作）"
fi

if [ -x /koolshare/bin/perpctl ]; then
	echo_date "✅ perp: 进程守护可用"
else
	echo_date "⚠️ 没有 perpctl，服务将以后台进程方式启动（不会自动拉起）"
fi

#-------------------------- 2. 停止旧版本 -------------------------------------
if [ -f /koolshare/scripts/${MODULE}_config.sh ]; then
	echo_date "🔄 检测到已安装版本，先停止旧服务（保留设置与封禁表）..."
	. "${DIR}/scripts/loginshield-core.sh" || exit 1
	[ -x /koolshare/bin/perpctl ] && perpctl -b /koolshare/perp d ${MODULE} >/dev/null 2>&1
	ls_stop_daemons
	if [ "$(dbus get loginshield_version)" = 0.0.1 ]; then
		# 封禁的持久化副本在 configs；旧 tmpfs 副本和 PID 已失效。
		rm -rf /tmp/loginshield-run
	fi
	rm -rf /koolshare/perp/${MODULE}

	# 撤掉旧链，避免新旧规则混在一起；封禁表留在 configs 里，稍后恢复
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
fi

#-------------------------- 3. 复制文件 ---------------------------------------
echo_date "📦 复制插件文件到 /koolshare ..."
set -e
mkdir -p /koolshare/scripts /koolshare/webs /koolshare/res /koolshare/init.d
mkdir -p /tmp/upload
. "${DIR}/scripts/loginshield-core.sh"
ls_private_dirs || { echo_date "LoginShield 状态目录权限异常，安装终止"; exit 1; }

for _f in loginshield-core.sh loginshield-daemon.sh loginshield_config.sh; do
	if [ ! -f "${DIR}/scripts/${_f}" ]; then
		echo_date "❌ 安装包不完整，缺少 scripts/${_f}！"
		exit 1
	fi
	cp -f "${DIR}/scripts/${_f}" "/koolshare/scripts/${_f}"
	chmod 755 "/koolshare/scripts/${_f}"
done

if [ ! -f "${DIR}/webs/Module_${MODULE}.asp" ]; then
	echo_date "❌ 安装包不完整，缺少网页文件！"
	exit 1
fi
cp -f "${DIR}/webs/Module_${MODULE}.asp" "/koolshare/webs/Module_${MODULE}.asp"
chmod 644 "/koolshare/webs/Module_${MODULE}.asp"

if [ -f "${DIR}/res/icon-${MODULE}.png" ]; then
	cp -f "${DIR}/res/icon-${MODULE}.png" "/koolshare/res/icon-${MODULE}.png"
	chmod 644 "/koolshare/res/icon-${MODULE}.png"
else
	echo_date "⚠️ 安装包缺少图标，软件中心可能显示默认图标"
fi

cp -f "${DIR}/uninstall.sh" "/koolshare/scripts/uninstall_${MODULE}.sh"
chmod 755 "/koolshare/scripts/uninstall_${MODULE}.sh"

#-------------------------- 4. 开机 / 防火墙钩子 -------------------------------
echo_date "🔗 安装 init.d 钩子 S99 / N99 ..."
rm -f /koolshare/init.d/S99${MODULE}.sh /koolshare/init.d/N99${MODULE}.sh
ln -sf /koolshare/scripts/${MODULE}_config.sh /koolshare/init.d/S99${MODULE}.sh
ln -sf /koolshare/scripts/${MODULE}_config.sh /koolshare/init.d/N99${MODULE}.sh
chmod 755 /koolshare/scripts/${MODULE}_config.sh

#-------------------------- 5. 默认设置（升级时保留旧值） ---------------------
echo_date "⚙️  写入默认设置（已有设置不会被覆盖）..."

[ -z "$(dbus get ${MODULE}_enable)" ]     && dbus set ${MODULE}_enable=0
[ -z "$(dbus get ${MODULE}_ssh)" ]        && dbus set ${MODULE}_ssh=1
[ -z "$(dbus get ${MODULE}_web)" ]        && dbus set ${MODULE}_web=1
[ -z "$(dbus get ${MODULE}_loginlog)" ]   && dbus set ${MODULE}_loginlog=1
[ -z "$(dbus get ${MODULE}_ignore_lan)" ] && dbus set ${MODULE}_ignore_lan=1
[ -z "$(dbus get ${MODULE}_increment)" ]  && dbus set ${MODULE}_increment=1
[ -z "$(dbus get ${MODULE}_persist)" ]    && dbus set ${MODULE}_persist=1
[ -z "$(dbus get ${MODULE}_maxretry)" ]   && dbus set ${MODULE}_maxretry=5
[ -z "$(dbus get ${MODULE}_findtime)" ]   && dbus set ${MODULE}_findtime=600
[ -z "$(dbus get ${MODULE}_bantime)" ]    && dbus set ${MODULE}_bantime=600
[ -z "$(dbus get ${MODULE}_maxbantime)" ] && dbus set ${MODULE}_maxbantime=86400
[ -z "$(dbus get ${MODULE}_maxbans)" ]    && dbus set ${MODULE}_maxbans=1000
[ -z "$(dbus get ${MODULE}_whitelist)" ]  && dbus set ${MODULE}_whitelist=""

dbus set softcenter_module_${MODULE}_install=1
dbus set softcenter_module_${MODULE}_name="${MODULE}"
dbus set softcenter_module_${MODULE}_title="LoginShield"
dbus set softcenter_module_${MODULE}_version="${PLUVER}"
dbus set softcenter_module_${MODULE}_description="类 fail2ban 的 SSH（dropbear）/ Web 登录防爆破插件"
dbus set ${MODULE}_version="${PLUVER}"

# perp 目录由 config 脚本按需重建；这里只清理可能残留的旧目录
rm -rf /koolshare/perp/${MODULE}
: > /tmp/upload/${MODULE}_log.txt
chmod 644 /tmp/upload/${MODULE}_log.txt

#-------------------------- 6. 升级后恢复运行 ---------------------------------
_ENABLE_NOW=$(dbus get ${MODULE}_enable 2>/dev/null)
if [ "${_ENABLE_NOW}" = "1" ]; then
	echo_date "🔄 插件原本处于开启状态，启动服务 ..."
	if /koolshare/scripts/${MODULE}_config.sh start >/dev/null 2>&1; then
		echo_date "✅ 服务已启动"
	else
		echo_date "⚠️ 服务启动失败，请到插件页面点「诊断日志」查看原因"
	fi
fi

sync
echo_date "✅ LoginShield 安装完成！版本 v${PLUVER}"
echo_date "   打开 软件中心 → LoginShield，勾选 SSH / Web 防护后点「开启」。"
echo_date "========================================================================"
exit 0
