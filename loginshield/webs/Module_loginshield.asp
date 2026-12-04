<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="X-UA-Compatible" content="IE=Edge" />
<meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
<meta http-equiv="Pragma" content="no-cache" />
<meta http-equiv="Expires" content="-1" />
<link rel="shortcut icon" href="/res/icon-loginshield.png" />
<link rel="icon" href="/res/icon-loginshield.png" />
<title>软件中心 - LoginShield</title>
<link rel="stylesheet" type="text/css" href="index_style.css">
<link rel="stylesheet" type="text/css" href="form_style.css">
<link rel="stylesheet" type="text/css" href="usp_style.css">
<link rel="stylesheet" type="text/css" href="css/element.css">
<link rel="stylesheet" type="text/css" href="/res/softcenter.css">
<script language="JavaScript" type="text/javascript" src="/js/jquery.js"></script>
<script language="JavaScript" type="text/javascript" src="/state.js"></script>
<script language="JavaScript" type="text/javascript" src="/general.js"></script>
<script language="JavaScript" type="text/javascript" src="/res/softcenter.js"></script>
<script language="JavaScript" type="text/javascript" src="/help.js"></script>
<style>
a:focus {
	outline: none;
}
.SimpleNote {
	padding: 5px 5px;
}
i {
	color: #FC0;
	font-style: normal;
}
.loadingBarBlock {
	width: 740px;
}
.popup_bar_bg_ks {
	position: fixed;
	margin: auto;
	top: 0;
	left: 0;
	width: 100%;
	height: 100%;
	z-index: 99;
	filter: alpha(opacity=90);
	background-repeat: repeat;
	visibility: hidden;
	overflow: hidden;
	background: rgba(68, 79, 83, 0.85) none repeat scroll 0 0 !important;
	background-position: 0 0;
	background-size: cover;
	opacity: .94;
}
.FormTitle em {
	color: #00ffe4;
	font-style: normal;
}
.FormTable th {
	width: 30%;
}
.formfonttitle {
	font-family: Roboto-Light, "Microsoft JhengHei";
	font-size: 18px;
	margin-left: 5px;
}
.FormTitle, .FormTable, .FormTable th, .FormTable td, .FormTable thead td, .FormTable_table, .FormTable_table th, .FormTable_table td, .FormTable_table thead td {
	font-size: 14px;
	font-family: Roboto-Light, "Microsoft JhengHei";
}
.ls_state_ok {
	color: #5ED15E;
	font-weight: bold;
}
.ls_state_warn {
	color: #FC0;
	font-weight: bold;
}
.ls_state_bad {
	color: #FF6B6B;
	font-weight: bold;
}
.ls_list_table td, .ls_list_table th {
	padding: 4px 6px;
}
.ls_list_table th {
	font-weight: normal;
	color: #C8D6DA;
}
.ls_list_table a {
	color: #6BD5FF;
	text-decoration: none;
}
.ls_list_table a:hover {
	text-decoration: underline;
}
.ls_note {
	color: #B8C4C8;
	line-height: 1.7;
}
.ls_hint {
	color: #FC0;
}
.ls_ban_scroll {
	max-height: 260px;
	overflow-y: auto;
	overflow-x: hidden;
}
/* 白名单输入框：固定 10 行高度 */
#loginshield_whitelist {
	height: 168px;
	min-height: 168px;
	resize: vertical;
}
/* 数值项后面的单位，与输入框同一行、不换行 */
.ls_unit {
	margin-left: 6px;
	color: #B8C4C8;
	white-space: nowrap;
}
/* 列表操作栏（封禁 / 登录记录共用）：输入框 + 按钮一行排开，超出时换行 */
.ls_list_bar {
	display: flex;
	flex-wrap: wrap;
	align-items: center;
	gap: 8px;
	margin-top: 8px;
}
.ls_list_bar .ls_list_input {
	flex: 0 1 190px;
	width: 190px;
	margin-left: 0;
}
.ls_list_bar .ls_list_btn {
	flex: 0 0 auto;
	width: auto;
	min-width: 76px;
	padding: 0 14px;
	white-space: nowrap;
}
/* 封禁列表 / 登录记录：共用同一套列表样式（边框、行高、省略号、列宽规则），
   内容字号比页面正文（14px）小 1px，与主字体区分开。
   固件 form_style.css 给 .FormTable thead th / td 写了 border: 1px solid #222，
   只把 table 的 border 属性改成 0 还不够，必须把这些单元格边框一并压掉。 */
.ls_list_table {
	table-layout: fixed;
	border: 0 none;
	border-collapse: collapse;
}
.ls_list_table th,
.ls_list_table td,
.ls_list_table thead th,
.ls_list_table thead td,
.ls_list_table tbody td {
	border: 0 none !important;
}
.ls_list_table tbody td {
	font-size: 13px;
	white-space: nowrap;
	overflow: hidden;
	text-overflow: ellipsis;
}
.ls_list_table tr.ls_list_cols th {
	font-size: 13px;
}
.ls_list_table tbody td.ls_ip {
	word-break: break-all;
	white-space: normal;
}
.ls_list_empty {
	color: #B8C4C8;
}
/* 封禁表列宽 */
.ls_list_table col.c_ip { width: 30%; }
.ls_list_table col.c_jail { width: 12%; }
.ls_list_table col.c_fails { width: 12%; }
.ls_list_table col.c_left { width: 18%; }
.ls_list_table col.c_since { width: 16%; }
.ls_list_table col.c_op { width: 12%; }
/* 登录记录列宽 */
.ls_list_table col.l_time { width: 16%; }
.ls_list_table col.l_jail { width: 9%; }
.ls_list_table col.l_result { width: 9%; }
.ls_list_table col.l_ip { width: 26%; }
.ls_list_table col.l_user { width: 15%; }
.ls_list_table col.l_reason { width: 25%; }
.ls_login_ok {
	color: #5ED15E;
}
.ls_login_fail {
	color: #FF6B6B;
}
</style>
<script type="text/javascript">
var dbus = {};
var count_down;
var refresh_flag = 0;
var log_timer = null;
var ban_timer = null;
var login_timer = null;
var status_timer = null;
var TERM_STR = "LOGINSHIELD_LOG_END_9F3C";

var params_check = ['loginshield_ssh', 'loginshield_web', 'loginshield_loginlog', 'loginshield_ignore_lan', 'loginshield_increment', 'loginshield_persist'];
var params_input = ['loginshield_maxretry', 'loginshield_findtime', 'loginshield_bantime', 'loginshield_maxbantime', 'loginshield_maxbans'];
var params_default = {
	'loginshield_ssh': '1',
	'loginshield_web': '1',
	'loginshield_loginlog': '1',
	'loginshield_ignore_lan': '1',
	'loginshield_increment': '1',
	'loginshield_persist': '1'
};
var input_default = {
	'loginshield_maxretry': '5',
	'loginshield_findtime': '600',
	'loginshield_bantime': '600',
	'loginshield_maxbantime': '86400',
	'loginshield_maxbans': '1000'
};

// 设置项说明：沿用固件 helpcontent + openHint 点击弹窗，与 iptvproxy / iptvbridge 插件一致
helpcontent[99] = new Array("",
	"监控 SSH 登录的密码 / 公钥失败。",
	"监控 Web 页面与 App 的登录失败。",
	"在「统计窗口」内同一来源失败达到这个次数就封禁。",
	"失败次数的统计窗口，单位秒。窗口内计数，过期自动清零。",
	"单次封禁时长，单位秒。到期后由后台 reaper 自动解封。",
	"累进封禁：同一个 IP 反复触发时，第二次封禁时长翻倍，直到「最长封禁」。",
	"累进封禁的上限，单位秒。封禁时长最多翻倍到这个值。",
	"自动放行内网、本机、链路本地和 CGNAT（含 Tailscale）来源，避免把自己关在门外。关闭后内网来源也会被封禁。",
	"白名单里的 IP / CIDR 永不封禁，支持 IPv4 与 IPv6 CIDR，空格、逗号或换行分隔。",
	"封禁表最多保留多少条，超过后自动淘汰最早的一条。",
	"路由或插件重启后仍保持封禁生效。",
	"手动封禁为永久封禁，直到在页面上解封或清空；请谨慎操作。",
	"「本次运行丢弃包数」来自 iptables 规则计数器，规则重建后会从 0 重新计数。",
	"「运行中」表示守护进程和防火墙链都正常；「异常」表示进程没有起来，请点「诊断日志」。",
	"封禁列表最多保留「封禁上限」条，按封禁时间倒序显示；永久封禁不会自动过期。",
	"记录 SSH / Web 登录的成功与失败（用户名、来源 IP、结果、时间）。只记录插件运行期间、且能从系统日志解析到的认证事件；部分固件的 Web 登录不写系统日志，只会在触发登录锁定时留下记录。",
	"登录记录来自系统日志：SSH 来自 dropbear，Web 来自 httpd。记录只保存在内存（/var/run），重启路由器后清空；最多保留最近 2000 条，可按来源、结果与关键字筛选。"
);

String.prototype.myReplace = function(f, e) {
	var reg = new RegExp(f, "g");
	return this.replace(reg, e);
}

function init() {
	show_menu(menu_hook);
	build_hint_links();
	register_event();
	get_dbus_data();
	check_status();
	refresh_bans();
	refresh_logins();
}

function menu_hook(title, tab) {
	tabtitle[tabtitle.length - 1] = new Array("", "LoginShield");
	tablink[tablink.length - 1] = new Array("", "Module_loginshield.asp");
}

// 把设置项的标签变成可点击的说明链接（openHint 弹窗），
// 与 iptvproxy / iptvbridge 插件的写法完全一致。
function build_hint_links() {
	var hint_map = [
		["loginshield_ssh", 1],
		["loginshield_web", 2],
		["loginshield_maxretry", 3],
		["loginshield_findtime", 4],
		["loginshield_bantime", 5],
		["loginshield_increment", 6],
		["loginshield_maxbantime", 7],
		["loginshield_ignore_lan", 8],
		["loginshield_whitelist", 9],
		["loginshield_maxbans", 10],
		["loginshield_persist", 11],
		["ls_ban_ip", 12],
		["th_drops", 13],
		["th_state", 14],
		["loginshield_loginlog", 16],
		["th_login_time", 17]
	];
	for (var i = 0; i < hint_map.length; i++) {
		var el = E(hint_map[i][0]);
		if (!el) { continue; }
		var th = null;
		if (el.tagName == "TH") {
			th = el;
		} else {
			var node = el.parentNode;
			while (node && !th) {
				if (node.tagName == "TR" && node.getElementsByTagName) {
					var ths = node.getElementsByTagName("th");
					if (ths.length > 0) { th = ths[0]; }
				}
				node = node.parentNode;
			}
		}
		if (!th) { continue; }
		th.innerHTML = '<a class="hintstyle" href="javascript:void(0);" onClick="openHint(99,' + hint_map[i][1] + ');">' + th.innerHTML + '</a>';
	}
}

function esc(s) {
	s = String(s == null ? "" : s);
	return s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
}

function safe_ip(s) {
	return String(s == null ? "" : s).replace(/[^0-9a-fA-F:.]/g, "");
}

function get_dbus_data() {
	$.ajax({
		type: "GET",
		url: "/_api/loginshield_",
		dataType: "json",
		async: false,
		success: function(data) {
			try {
				dbus = data.result[0] || {};
			} catch (e) {
				dbus = {};
			}
			conf2obj();
		},
		error: function() {
			dbus = {};
			conf2obj();
		}
	});
}

function conf2obj() {
	for (var i = 0; i < params_check.length; i++) {
		var k = params_check[i];
		if (E(k)) {
			var v = dbus[k];
			if (typeof v == "undefined" || v == null || v == "") {
				v = params_default[k];
			}
			E(k).checked = (v != "0");
		}
	}
	for (var i = 0; i < params_input.length; i++) {
		var k = params_input[i];
		if (E(k)) {
			var v = dbus[k];
			if (typeof v == "undefined" || v == null || v == "") {
				v = input_default[k];
			}
			E(k).value = v;
		}
	}
	if (E("loginshield_whitelist")) {
		E("loginshield_whitelist").value = dbus["loginshield_whitelist"] || "";
	}
	if (E("loginshield_enable")) {
		E("loginshield_enable").value = dbus["loginshield_enable"] || "0";
	}
	show_hide_element();
}

// 按钮显示规则与 IPTV Proxy 插件保持一致：
//   未开启 → 只显示「开启」；已开启 → 显示「重启」与「关闭」。
// 运行态以 dbus 的 loginshield_enable 为准。
function show_hide_element(){
	if(dbus["loginshield_enable"] == "1"){
		E("loginshield_apply_1").style.display = "none";
		E("loginshield_apply_2").style.display = "";
		E("loginshield_apply_0").style.display = "";
	}else{
		E("loginshield_apply_1").style.display = "";
		E("loginshield_apply_2").style.display = "none";
		E("loginshield_apply_0").style.display = "none";
	}
	if (E("loginshield_enable")) {
		E("loginshield_enable").value = dbus["loginshield_enable"] || "0";
	}
}

function register_event() {
	$(window).resize(function() {
		var page_h = window.innerHeight || document.documentElement.clientHeight || document.body.clientHeight;
		var page_w = window.innerWidth || document.documentElement.clientWidth || document.body.clientWidth;
		if ($('.popup_bar_bg_ks').css("visibility") == "visible") {
			document.scrollingElement.scrollTop = 0;
			var log_h = E("loadingBarBlock").clientHeight;
			var log_w = E("loadingBarBlock").clientWidth;
			$('#loadingBarBlock').offset({top: (page_h - log_h) / 2, left: (page_w - log_w) / 2 + 90});
		}
	});
}

//----------------------------------------------------------------- 状态 / 封禁表
function set_state_text(id, text, cls) {
	var el = E(id);
	if (!el) { return; }
	el.innerHTML = esc(text);
	el.className = cls || "";
}

function check_status() {
	var id = parseInt(Math.random() * 100000000);
	var postData = {"id": id, "method": "loginshield_config.sh", "params": ["status"], "fields": ""};
	$.ajax({
		type: "POST",
		url: "/_api/",
		data: JSON.stringify(postData),
		dataType: "json",
		success: function(response) {
			if (typeof response.result == "undefined" || String(response.result) == "-403") {
				set_state_text("ls_state", "登录状态已失效，请重新登录", "ls_state_bad");
				if (status_timer) { clearTimeout(status_timer); }
				status_timer = setTimeout(function() { check_status(); }, 10000);
				return;
			}
			var parts = String(response.result).split("|");
			var state = parts[0] || "未知";
			var cls = "ls_state_warn";
			if (state.indexOf("运行中") == 0) { cls = "ls_state_ok"; }
			if (state.indexOf("异常") == 0 || state.indexOf("未启用") == 0) { cls = "ls_state_bad"; }
			set_state_text("ls_state", state, cls);
			set_state_text("ls_daemon", parts[1] || "未知");
			set_state_text("ls_bans", parts[2] || "0");
			set_state_text("ls_fails", parts[3] || "0");
			set_state_text("ls_bantotal", parts[4] || "0");
			set_state_text("ls_chain", parts[5] || "未知");
			set_state_text("ls_drops", parts[6] || "0");
			if (E("ls_version")) { E("ls_version").innerHTML = parts[7] ? (" v" + parts[7]) : ""; }

			// 启用状态以后端实测为准，按钮随之切换（与 IPTV Proxy 插件一致）
			var en = (typeof parts[8] != "undefined" && parts[8] != "") ? parts[8] : ((state == "未启用") ? "0" : "1");
			dbus["loginshield_enable"] = en;
			show_hide_element();
		},
		error: function() {
			set_state_text("ls_state", "查询失败", "ls_state_bad");
		}
	});
	if (status_timer) { clearTimeout(status_timer); }
	status_timer = setTimeout(function() { check_status(); }, 10000);
}

function refresh_bans() {
	var id = parseInt(Math.random() * 100000000);
	var postData = {"id": id, "method": "loginshield_config.sh", "params": ["banlist"], "fields": ""};
	$.ajax({
		type: "POST",
		url: "/_api/",
		data: JSON.stringify(postData),
		dataType: "json",
		success: function(response) {
			render_bans(String(response.result == null ? "" : response.result));
		},
		error: function() {
			render_bans("");
		}
	});
	if (ban_timer) { clearTimeout(ban_timer); }
	ban_timer = setTimeout(function() { refresh_bans(); }, 10000);
}

function render_bans(text) {
	var body = E("ls_ban_body");
	if (!body) { return; }
	var lines = text.split(";");
	var html = "";
	var n = 0;
	for (var i = 0; i < lines.length; i++) {
		var line = lines[i].replace(/^\s+|\s+$/g, "");
		if (line == "") { continue; }
		var p = line.split("|");
		if (p.length < 5) { continue; }
		var ip = safe_ip(p[0]);
		if (ip == "") { continue; }
		var jail = esc(p[1] || "");
		var fails = esc(p[2] || "0");
		var left = esc(p[3] || "");
		var manual = p[4] == "1";
		var since = esc(p[5] || "-");
		html += "<tr>";
		html += "<td class='ls_ip'>" + esc(ip) + (manual ? " <span class='ls_hint'>永久</span>" : "") + "</td>";
		html += "<td title='" + jail + "'>" + jail + "</td>";
		html += "<td>" + fails + "</td>";
		html += "<td>" + left + "</td>";
		html += "<td>" + since + "</td>";
		html += "<td><a href=\"javascript:void(0);\" onclick=\"unban_ip('" + ip + "')\">解封</a></td>";
		html += "</tr>";
		n++;
	}
	if (n == 0) {
		html = "<tr><td colspan='6' class='ls_list_empty'>当前没有封禁记录</td></tr>";
	}
	body.innerHTML = html;
}

//----------------------------------------------------------------- 登录记录
var LS_JAIL_LABEL = {'ssh': 'SSH', 'web': 'Web'};
var LS_REASON_LABEL = {
	'password': '密码认证',
	'pubkey': '公钥认证',
	'maxauth': '认证超限',
	'captcha': '验证码错误',
	'lock': '登录锁定',
	'web': 'Web 登录',
	'app': 'App 登录'
};

// 每 10 秒自动刷新；筛选条件变化时立即重新拉取并重置计时器。
function refresh_logins() {
	if (login_timer) { clearTimeout(login_timer); login_timer = null; }
	var jail = E("ls_login_jail") ? E("ls_login_jail").value : "all";
	var result = E("ls_login_result") ? E("ls_login_result").value : "all";
	var kw = E("ls_login_kw") ? String(E("ls_login_kw").value).replace(/[^0-9A-Za-z.:_@-]/g, "").substring(0, 40) : "";
	var limit = E("ls_login_limit") ? E("ls_login_limit").value : "50";
	var id = parseInt(Math.random() * 100000000);
	// 用一个逗号分隔串传参：httpdb 把 params 拼进 shell 命令行，空参数会被吞掉。
	var spec = jail + "," + result + "," + kw + "," + limit;
	var postData = {"id": id, "method": "loginshield_config.sh", "params": ["loginlog", spec], "fields": ""};
	$.ajax({
		type: "POST",
		url: "/_api/",
		data: JSON.stringify(postData),
		dataType: "json",
		success: function(response) {
			render_logins(String(response.result == null ? "" : response.result), jail, result, kw);
		},
		error: function() {
			render_logins("", jail, result, kw);
		}
	});
	login_timer = setTimeout(function() { refresh_logins(); }, 10000);
}

function render_logins(text, jailFilter, resultFilter, kw) {
	var body = E("ls_login_body");
	if (!body) { return; }
	var raw = String(text);
	if (raw == "-403") {
		body.innerHTML = "<tr><td colspan='6' class='ls_login_fail'>登录状态已失效，请重新登录</td></tr>";
		return;
	}
	if (/^-\d+$/.test(raw)) {
		body.innerHTML = "<tr><td colspan='6' class='ls_login_fail'>查询失败（返回码 " + esc(raw) + "），请稍后重试</td></tr>";
		return;
	}
	var lines = String(text).split(";");
	var html = "";
	var n = 0;
	for (var i = 0; i < lines.length; i++) {
		var line = lines[i].replace(/^\s+|\s+$/g, "");
		if (line == "") { continue; }
		var p = line.split("|");
		if (p.length < 6) { continue; }
		var time = esc(p[0]);
		var jail = LS_JAIL_LABEL[p[1]] || esc(p[1]);
		var ok = (p[2] == "ok");
		var ip = safe_ip(p[3]);
		var user = esc(p[4]);
		var reason = LS_REASON_LABEL[p[5]] || esc(p[5]);
		html += "<tr>";
		html += "<td>" + time + "</td>";
		html += "<td>" + jail + "</td>";
		html += "<td><span class='" + (ok ? "ls_login_ok" : "ls_login_fail") + "'>" + (ok ? "成功" : "失败") + "</span></td>";
		html += "<td class='ls_ip'>" + esc(ip) + "</td>";
		html += "<td title='" + user + "'>" + (user == "" ? "-" : user) + "</td>";
		html += "<td>" + reason + "</td>";
		html += "</tr>";
		n++;
	}
	if (n == 0) {
		var msg = "暂无登录记录（需在插件运行期间产生认证事件）";
		if ((jailFilter && jailFilter != "all") || (resultFilter && resultFilter != "all") || (kw && kw != "")) {
			msg = "没有符合筛选条件的登录记录";
		}
		html = "<tr><td colspan='6' class='ls_list_empty'>" + msg + "</td></tr>";
	}
	body.innerHTML = html;
	if (E("ls_login_head")) {
		E("ls_login_head").innerHTML = "登录记录（显示 " + n + " 条）";
	}
}

function clear_logins() {
	if (!confirm("确定要清空全部登录记录吗？")) { return; }
	do_cmd("clear_logins");
}

//----------------------------------------------------------------- 动作
// 提交并启停，参数与 IPTV Proxy 插件一致：1=开启，2=重启，其它=关闭。
// 开启与重启都会把当前设置一并提交，所以不再需要单独的「保存设置」按钮。
function submit(enable) {
	var db_ls = {};
	db_ls["loginshield_enable"] = (enable == "1") ? "1" : "0";
	for (var i = 0; i < params_check.length; i++) {
		var k = params_check[i];
		db_ls[k] = E(k) && E(k).checked ? "1" : "0";
	}
	for (var i = 0; i < params_input.length; i++) {
		var k = params_input[i];
		if (E(k)) { db_ls[k] = String(E(k).value).replace(/[^0-9]/g, ""); }
	}
	if (E("loginshield_whitelist")) {
		db_ls["loginshield_whitelist"] = String(E("loginshield_whitelist").value).replace(/[\r\n]+/g, " ");
	}

	var mr = parseInt(db_ls["loginshield_maxretry"], 10);
	var ft = parseInt(db_ls["loginshield_findtime"], 10);
	var bt = parseInt(db_ls["loginshield_bantime"], 10);
	var mb = parseInt(db_ls["loginshield_maxbantime"], 10);
	var mn = parseInt(db_ls["loginshield_maxbans"], 10);
	if (isNaN(mr) || mr < 1 || mr > 100) { alert("失败阈值必须是 1-100 之间的数字"); return; }
	if (isNaN(ft) || ft < 30 || ft > 86400) { alert("统计窗口必须是 30-86400 秒"); return; }
	if (isNaN(bt) || bt < 30 || bt > 2592000) { alert("封禁时长必须是 30-2592000 秒"); return; }
	if (isNaN(mb) || mb < 60 || mb > 31536000) { alert("最长封禁必须是 60-31536000 秒"); return; }
	if (isNaN(mn) || mn < 1 || mn > 5000) { alert("封禁上限必须是 1-5000 条"); return; }

	var id = parseInt(Math.random() * 100000000);
	var postData = {"id": id, "method": "loginshield_config.sh", "params": ["web_submit"], "fields": db_ls};
	$.ajax({
		type: "POST",
		url: "/_api/",
		data: JSON.stringify(postData),
		dataType: "json",
		success: function(response) {
			if(response.result == id){
				dbus["loginshield_enable"] = db_ls["loginshield_enable"];
				show_hide_element();
				get_log(2);
			}
		},
		error: function() {
			alert("提交失败，请刷新页面后重试");
		}
	});
}

function do_cmd(cmd, arg) {
	var id = parseInt(Math.random() * 100000000);
	var params = arg ? [cmd, arg] : [cmd];
	var postData = {"id": id, "method": "loginshield_config.sh", "params": params, "fields": ""};
	$.ajax({
		type: "POST",
		url: "/_api/",
		data: JSON.stringify(postData),
		dataType: "json",
		success: function() {
			get_log(0);
		},
		error: function() {
			get_log(0);
		}
	});
}

function unban_ip(ip) {
	ip = safe_ip(ip);
	if (ip == "") { return; }
	do_cmd("unban", ip);
}

function manual_ban() {
	var ip = safe_ip(E("ls_ban_ip") ? E("ls_ban_ip").value : "");
	if (ip == "") {
		alert("请输入要封禁的 IP 地址");
		return;
	}
	if (!confirm("确定要永久封禁 " + ip + " 吗？\n手动封禁不会自动过期，需要手动解封。")) {
		return;
	}
	do_cmd("ban", ip);
	if (E("ls_ban_ip")) { E("ls_ban_ip").value = ""; }
}

function flush_bans() {
	if (!confirm("确定要解除全部封禁吗？")) { return; }
	do_cmd("flush");
}

function do_log() {
	var id = parseInt(Math.random() * 100000000);
	var postData = {"id": id, "method": "loginshield_config.sh", "params": ["log"], "fields": ""};
	$.ajax({
		type: "POST",
		url: "/_api/",
		data: JSON.stringify(postData),
		dataType: "json",
		success: function() { get_log(1); },
		error: function() { get_log(1); }
	});
}

//----------------------------------------------------------------- 日志弹窗
// 弹窗一出现就显示「读取日志中...」，内容取到（出现结束标记）后再替换成正文。
// 不能一上来就清空 textarea：清空后到第一份内容到达之间的空窗里，用户看到的是
// 一个空白框，不知道程序到底在干活还是卡住了。
function get_log(flag) {
	E("ok_button").style.visibility = "hidden";
	var retArea = E("log_content");
	if (retArea) { retArea.value = "读取日志中..."; }
	showALLoadingBar();
	$.ajax({
		url: '/_temp/loginshield_log.txt',
		type: 'GET',
		cache: false,
		dataType: 'text',
		success: function(response) {
			var retArea = E("log_content");
			var text = "" + response;
			if (text.search(TERM_STR) != -1) {
				retArea.value = text.myReplace(TERM_STR, " ");
				E("ok_button").style.visibility = "visible";
				retArea.scrollTop = retArea.scrollHeight;
				if (flag == 1) {
					count_down = -1;
					refresh_flag = 0;
				} else {
					count_down = 6;
					refresh_flag = 1;
				}
				count_down_close();
				return false;
			}
			// 还没结束：有内容就先显示已到达的部分，没有就继续显示「读取日志中...」
			var partial = text.myReplace(TERM_STR, " ");
			retArea.value = partial.replace(/^\s+|\s+$/g, "") == "" ? "读取日志中..." : partial;
			retArea.scrollTop = retArea.scrollHeight;
			setTimeout(function() { get_log(flag); }, 500);
		},
		error: function() {
			E("loading_block_title").innerHTML = "暂无日志信息 ...";
			E("log_content").value = "日志文件为空，请关闭本窗口！";
			E("ok_button").style.visibility = "visible";
			refresh_flag = 0;
			count_down = -1;
			count_down_close();
			return false;
		}
	});
}

function showALLoadingBar() {
	document.scrollingElement.scrollTop = 0;
	E("loading_block_title").innerHTML = "LoginShield 日志信息";
	E("LoadingBar").style.visibility = "visible";
	var page_h = window.innerHeight || document.documentElement.clientHeight || document.body.clientHeight;
	var page_w = window.innerWidth || document.documentElement.clientWidth || document.body.clientWidth;
	var log_h = E("loadingBarBlock").clientHeight;
	var log_w = E("loadingBarBlock").clientWidth;
	$('#loadingBarBlock').offset({top: (page_h - log_h) / 2, left: (page_w - log_w) / 2 + 90});
}

function hideALLoadingBar() {
	E("LoadingBar").style.visibility = "hidden";
	E("ok_button").style.visibility = "hidden";
	if (refresh_flag == "1") {
		check_status();
		refresh_bans();
		refresh_logins();
	}
}

function count_down_close() {
	if (count_down == "0") {
		hideALLoadingBar();
	}
	if (count_down < 0) {
		E("ok_button1").value = "手动关闭";
		return false;
	}
	E("ok_button1").value = "自动关闭（" + count_down + "）";
	--count_down;
	setTimeout(function() { count_down_close(); }, 1000);
}
</script>
</head>
<body id="app" skin='<% nvram_get("sc_skin"); %>' onload="init();">
	<div id="TopBanner"></div>
	<div id="Loading" class="popup_bg"></div>
	<div id="LoadingBar" class="popup_bar_bg_ks" style="z-index: 201;">
		<table cellpadding="5" cellspacing="0" id="loadingBarBlock" class="loadingBarBlock" align="center">
			<tr>
				<td height="100">
					<div id="loading_block_title" style="margin:10px auto;margin-left:10px;width:85%; font-size:12pt;"></div>
					<div id="loading_block_spilt" style="margin:10px 0 10px 5px;" class="loading_block_spilt">
						<li><font color="#ffcc00">请等待日志显示完毕，并出现自动关闭按钮！</font></li>
						<li><font color="#ffcc00">在此期间请不要刷新本页面，不然可能导致问题！</font></li>
					</div>
					<div style="margin-left:15px;margin-right:15px;margin-top:10px;outline: 1px solid #3c3c3c;overflow:hidden">
						<textarea cols="50" rows="25" wrap="off" readonly="readonly" id="log_content" autocomplete="off" autocorrect="off" autocapitalize="off" spellcheck="false" style="border:1px solid #000;width:99%; font-family:'Lucida Console'; font-size:11px;background:transparent;color:#FFFFFF;outline: none;padding-left:5px;padding-right:22px;overflow-x:hidden"></textarea>
					</div>
					<div id="ok_button" class="apply_gen" style="background:#000;visibility:hidden;">
						<input id="ok_button1" class="button_gen" type="button" onclick="hideALLoadingBar()" value="确定">
					</div>
				</td>
			</tr>
		</table>
	</div>
	<table class="content" align="center" cellpadding="0" cellspacing="0">
		<tr>
			<td width="17">&nbsp;</td>
			<td valign="top" width="202">
				<div id="mainMenu"></div>
				<div id="subMenu"></div>
			</td>
			<td valign="top">
				<div id="tabMenu" class="submenuBlock"></div>
				<table width="98%" border="0" align="left" cellpadding="0" cellspacing="0">
					<tr>
						<td align="left" valign="top">
							<table width="760px" border="0" cellpadding="5" cellspacing="0" bordercolor="#6b8fa3" class="FormTitle" id="FormTitle">
								<tr>
									<td bgcolor="#4D595D" colspan="3" valign="top">
										<div>&nbsp;</div>
										<div class="formfonttitle">LoginShield<label id="ls_version"></label></div>
										<div style="float: right; width: 15px; height: 25px; margin-top: -20px">
											<img id="return_btn" alt="" onclick="reload_Soft_Center();" align="right" style="cursor: pointer; position: absolute; margin-left: -30px; margin-top: -25px;" title="返回软件中心" src="/images/backprev.png" onmouseover="this.src='/images/backprevclick.png'" onmouseout="this.src='/images/backprev.png'" />
										</div>
										<div style="margin: 10px 0 10px 5px;" class="splitLine"></div>
										<div class="SimpleNote">
											LoginShield：监控 SSH / Web 登录，自动封禁攻击
											<span><a type="button" class="ks_btn" href="javascript:void(0);" onclick="do_log()" style="margin-left:5px;">诊断日志</a></span>
										</div>

										<!-- 状态 -->
										<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable">
											<thead>
												<tr>
													<td colspan="2">LoginShield - 状态</td>
												</tr>
											</thead>
											<tr>
												<th id="th_state">运行状态</th>
												<td><span style="margin-left:4px" id="ls_state">查询中...</span></td>
											</tr>
											<tr>
												<th>进程守护</th>
												<td><span style="margin-left:4px" id="ls_daemon">查询中...</span></td>
											</tr>
											<tr>
												<th>当前封禁</th>
												<td><span style="margin-left:4px" id="ls_bans">0</span> 条</td>
											</tr>
											<tr>
												<th>累计失败 / 累计封禁</th>
												<td>
													<span style="margin-left:4px" id="ls_fails">0</span> 次 /
													<span id="ls_bantotal">0</span> 次
												</td>
											</tr>
											<tr>
												<th>防火墙链</th>
												<td><span style="margin-left:4px" id="ls_chain">查询中...</span></td>
											</tr>
											<tr>
												<th id="th_drops">本次运行丢弃包数</th>
												<td><span style="margin-left:4px" id="ls_drops">0</span> 个</td>
											</tr>
										</table>

										<!-- 封禁列表 -->
										<div style="margin-top:10px">
											<table width="100%" border="0" align="center" cellpadding="4" cellspacing="0" class="FormTable ls_list_table">
											<colgroup>
												<col class="c_ip" />
												<col class="c_jail" />
												<col class="c_fails" />
												<col class="c_left" />
												<col class="c_since" />
												<col class="c_op" />
											</colgroup>
												<thead>
													<tr>
														<td colspan="6" id="ls_ban_head">当前封禁列表</td>
													</tr>
													<tr class="ls_list_cols">
														<th>IP 地址</th>
														<th>来源</th>
														<th>失败次数</th>
														<th>剩余时间</th>
														<th>封禁时间</th>
														<th>操作</th>
													</tr>
												</thead>
												<tbody id="ls_ban_body">
													<tr><td colspan="6" class="ls_list_empty">加载中...</td></tr>
												</tbody>
											</table>
											<div class="ls_list_bar">
												<input type="text" id="ls_ban_ip" class="input_15_table ls_list_input" placeholder="手动封禁 IP（永久）" />
												<input type="button" class="button_gen ls_list_btn" value="封禁" onclick="manual_ban()" />
												<input type="button" class="button_gen ls_list_btn" value="解除全部" onclick="flush_bans()" />
											</div>
										</div>

										<!-- 登录记录 -->
										<div style="margin-top:10px">
											<table width="100%" border="0" align="center" cellpadding="4" cellspacing="0" class="FormTable ls_list_table">
											<colgroup>
												<col class="l_time" />
												<col class="l_jail" />
												<col class="l_result" />
												<col class="l_ip" />
												<col class="l_user" />
												<col class="l_reason" />
											</colgroup>
												<thead>
													<tr>
														<td colspan="6" id="ls_login_head">登录记录</td>
													</tr>
													<tr class="ls_list_cols">
														<th id="th_login_time">时间</th>
														<th>来源</th>
														<th>结果</th>
														<th>IP 地址</th>
														<th>用户名</th>
														<th>详情</th>
													</tr>
												</thead>
												<tbody id="ls_login_body">
													<tr><td colspan="6" class="ls_list_empty">加载中...</td></tr>
												</tbody>
											</table>
											<div class="ls_list_bar">
												<select id="ls_login_jail" class="input_option" onchange="refresh_logins()">
													<option value="all">全部来源</option>
													<option value="ssh">SSH</option>
													<option value="web">Web</option>
												</select>
												<select id="ls_login_result" class="input_option" onchange="refresh_logins()">
													<option value="all">全部结果</option>
													<option value="ok">仅成功</option>
													<option value="fail">仅失败</option>
												</select>
												<input type="text" id="ls_login_kw" class="input_15_table ls_list_input" placeholder="IP / 用户名关键字" onkeydown="if(event.keyCode==13){refresh_logins();}" />
												<select id="ls_login_limit" class="input_option" onchange="refresh_logins()">
													<option value="50">50 条</option>
													<option value="100">100 条</option>
													<option value="200">200 条</option>
												</select>
												<input type="button" class="button_gen ls_list_btn" value="筛选" onclick="refresh_logins()" />
												<input type="button" class="button_gen ls_list_btn" value="清空记录" onclick="clear_logins()" />
											</div>
										</div>

										<!-- 设置 -->
										<div style="margin-top:10px">
											<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable">
												<thead>
													<tr>
														<td colspan="2">LoginShield - 设置</td>
													</tr>
												</thead>
												<tr>
													<th>SSH 防护</th>
													<td><input type="checkbox" id="loginshield_ssh" style="vertical-align:middle;"></td>
												</tr>
												<tr>
													<th>Web 防护</th>
													<td><input type="checkbox" id="loginshield_web" style="vertical-align:middle;"></td>
												</tr>
												<tr>
													<th>记录登录历史</th>
													<td><input type="checkbox" id="loginshield_loginlog" style="vertical-align:middle;"></td>
												</tr>
												<tr>
													<th>失败阈值</th>
													<td>
														<input type="number" id="loginshield_maxretry" class="input_6_table" min="1" max="100" style="width:90px;margin-left:4px" />
														<span class="ls_unit">次</span>
													</td>
												</tr>
												<tr>
													<th>统计窗口</th>
													<td>
														<input type="number" id="loginshield_findtime" class="input_6_table" min="30" max="86400" style="width:100px;margin-left:4px" />
														<span class="ls_unit">秒</span>
													</td>
												</tr>
												<tr>
													<th>封禁时长</th>
													<td>
														<input type="number" id="loginshield_bantime" class="input_6_table" min="30" max="2592000" style="width:100px;margin-left:4px" />
														<span class="ls_unit">秒</span>
													</td>
												</tr>
												<tr>
													<th>累进封禁</th>
													<td>
														<input type="checkbox" id="loginshield_increment" style="vertical-align:middle;">
														<span class="ls_unit">最长</span>
														<input type="number" id="loginshield_maxbantime" class="input_6_table" min="60" max="31536000" style="width:100px;margin-left:4px" />
														<span class="ls_unit">秒</span>
													</td>
												</tr>
												<tr>
													<th>放行内网 / 本机来源</th>
													<td>
														<input type="checkbox" id="loginshield_ignore_lan" style="vertical-align:middle;">
														
													</td>
												</tr>
												<tr>
													<th>白名单</th>
													<td>
														<textarea id="loginshield_whitelist" rows="10" class="input_32_table" style="width:96%;margin-left:4px;height:168px;font-family:'Lucida Console';font-size:12px;resize:vertical" placeholder="IP 或 CIDR，空格/逗号/换行分隔，例如：&#10;192.168.50.10&#10;198.51.100.0/24&#10;2001:db8::1"></textarea>
															</td>
												</tr>
												<tr>
													<th>封禁上限</th>
													<td>
														<input type="number" id="loginshield_maxbans" class="input_6_table" min="1" max="5000" style="width:90px;margin-left:4px" />
														<span class="ls_unit">条</span>
													</td>
												</tr>
												<tr>
													<th>固化封禁</th>
													<td>
														<input type="checkbox" id="loginshield_persist" style="vertical-align:middle;">
														
													</td>
												</tr>
											</table>
										</div>

										<div style="margin:10px 0 10px 0; text-align:center;">
											<input type="hidden" id="loginshield_enable" value="">
											<input class="button_gen" id="loginshield_apply_1" type="button" style="display:none;margin-left:5px;" onClick="submit('1')" value="开启">
											<input class="button_gen" id="loginshield_apply_2" type="button" style="display:none;margin-left:5px;" onClick="submit('2')" value="重启">
											<input class="button_gen" id="loginshield_apply_0" type="button" style="display:none;margin-left:5px;" onClick="submit('0')" value="关闭">
										</div>
										<div class="ls_note" style="margin:4px 0 10px 5px;">
											提示：内网来源默认放行。如果通过公网访问管理页面，请先把你的固定 IP 加入白名单，避免连续输错密码后被封禁。
										</div>
									</td>
								</tr>
							</table>
						</td>
					</tr>
				</table>
			</td>
		</tr>
	</table>
	<div id="footer"></div>
</body>
</html>
