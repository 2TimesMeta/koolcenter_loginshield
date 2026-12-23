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
<link rel="stylesheet" type="text/css" href="index_style.css" />
<link rel="stylesheet" type="text/css" href="form_style.css" />
<link rel="stylesheet" type="text/css" href="usp_style.css" />
<link rel="stylesheet" type="text/css" href="css/element.css" />
<link rel="stylesheet" type="text/css" href="/res/softcenter.css" />
<script type="text/javascript" src="/js/jquery.js"></script>
<script type="text/javascript" src="/state.js"></script>
<script type="text/javascript" src="/general.js"></script>
<script type="text/javascript" src="/res/softcenter.js"></script>
<script type="text/javascript" src="/help.js"></script>
<style type="text/css">
/* ==================== Theme Variables ==================== */
#app {
	--ls-radius: 8px; --ls-radius-sm: 5px; --ls-radius-pill: 999px; --ls-panel-bg: transparent;
	--ls-accent: #4cb5ff; --ls-accent-soft: rgba(37,128,232,.18); --ls-accent-border: rgba(76,181,255,.45);
	--ls-link: #86d0ff; --ls-btn-bg: #1b6f8a; --ls-btn-border: #2992b3; --ls-btn-hover: #2383a1; --ls-btn-text: #fff;
	--ls-surface: rgba(0,0,0,.22); --ls-surface-alt: rgba(0,0,0,.28); --ls-border: rgba(255,255,255,.14);
	--ls-text: #f0f4f8; --ls-muted: #c5d3da; --ls-subtext: #b7c6cf;
	--ls-input-bg: rgba(15,22,26,.68); --ls-input-border: rgba(255,255,255,.2); --ls-input-text: #f8fafc;
	--ls-ok: #77e7a9; --ls-ok-soft: rgba(34,197,94,.16); --ls-warn: #ffd38a; --ls-warn-soft: rgba(240,173,78,.15); --ls-err: #ef4444; --ls-err-soft: rgba(239,68,68,.16);
	--ls-shadow: 0 2px 10px rgba(0,0,0,.18); --ls-modal-bg: #263238; --ls-code-bg: #14191d; --ls-code-text: #d6e4ee; --ls-hero-bg: #20333f; --ls-halo: 77,189,255; --ls-switch-on: #1f8ab0;
}
#app[skin="ROG"] {
	--ls-radius: 0px; --ls-radius-sm: 2px; --ls-radius-pill: 2px; --ls-panel-bg: rgba(18,18,22,.90);
	--ls-accent: #ff3535; --ls-accent-soft: rgba(255,53,53,.12); --ls-accent-border: rgba(255,53,53,.48);
	--ls-link: #ff959f; --ls-btn-bg: #9e1b24; --ls-btn-border: #cf2a36; --ls-btn-hover: #b9202b; --ls-switch-on: #cf0a2c;
	--ls-surface: rgba(255,255,255,.06); --ls-surface-alt: rgba(0,0,0,.36); --ls-border: rgba(255,255,255,.12);
	--ls-text: #f2f2f2; --ls-muted: #c1c1c9; --ls-subtext: #a1a2ae; --ls-input-bg: rgba(12,12,15,.85); --ls-input-border: rgba(255,255,255,.18);
	--ls-ok: #52dfae; --ls-ok-soft: rgba(0,214,143,.15); --ls-shadow: 0 2px 12px rgba(0,0,0,.35);
	--ls-modal-bg: #18181c; --ls-code-bg: #111114; --ls-code-text: #ebebeb; --ls-hero-bg: #19181e; --ls-halo: 255,62,78;
}
#app[skin="TS"], #app[skin="TX"] {
	--ls-radius: 4px; --ls-radius-sm: 3px; --ls-panel-bg: rgba(11,17,20,.91);
	--ls-accent: #2ed9c3; --ls-accent-soft: rgba(46,217,195,.14); --ls-accent-border: rgba(46,217,195,.45);
	--ls-link: #62e4d5; --ls-btn-bg: #158f80; --ls-btn-border: #2ed9c3; --ls-btn-hover: #1ba897; --ls-switch-on: #2ed9c3;
	--ls-surface: rgba(0,0,0,.32); --ls-surface-alt: rgba(0,0,0,.44); --ls-border: rgba(46,217,195,.24);
	--ls-text: #eef6f7; --ls-muted: #b0c7ca; --ls-subtext: #9aafaf; --ls-input-bg: rgba(10,14,18,.82); --ls-input-border: rgba(46,217,195,.30);
	--ls-ok: #56e4b4; --ls-ok-soft: rgba(46,217,195,.16); --ls-shadow: 0 2px 12px rgba(0,0,0,.30);
	--ls-modal-bg: #131a20; --ls-code-bg: #0c1115; --ls-code-text: #e0f5f2; --ls-hero-bg: #0f2022; --ls-halo: 48,219,198;
}
#app[skin="TUF"] {
	--ls-radius: 0px; --ls-radius-sm: 2px; --ls-radius-pill: 2px; --ls-panel-bg: rgba(22,22,24,.92);
	--ls-accent: #ff9e1b; --ls-accent-soft: rgba(255,158,27,.14); --ls-accent-border: rgba(255,158,27,.50);
	--ls-link: #ffbf64; --ls-btn-bg: #a87616; --ls-btn-border: #ff9e1b; --ls-btn-hover: #be861b; --ls-switch-on: #ff9e1b;
	--ls-surface: rgba(84,86,90,.22); --ls-surface-alt: rgba(28,28,29,.86); --ls-border: rgba(255,255,255,.12);
	--ls-text: #ebebeb; --ls-muted: #c6c6cb; --ls-subtext: #aaa9ad; --ls-input-bg: rgba(18,18,20,.90); --ls-input-border: rgba(255,255,255,.18);
	--ls-ok: #6edfc2; --ls-ok-soft: rgba(0,213,255,.14); --ls-shadow: 0 2px 12px rgba(0,0,0,.36);
	--ls-modal-bg: #1c1c1d; --ls-code-bg: #141416; --ls-code-text: #ebebeb; --ls-hero-bg: #1a1918; --ls-halo: 255,165,58;
}
#app.ls-ui-light {
	--ls-accent: #006ce1; --ls-accent-soft: rgba(0,108,225,.10); --ls-accent-border: rgba(0,108,225,.36);
	--ls-link: #0757a6; --ls-btn-bg: #006ce1; --ls-btn-border: #0058b8; --ls-btn-hover: #0058b8; --ls-switch-on: #006ce1;
	--ls-surface: rgba(255,255,255,.96); --ls-surface-alt: #f5f7fa; --ls-border: #dcdcdc;
	--ls-text: #1e293b; --ls-muted: #526273; --ls-subtext: #526273; --ls-input-bg: #fff; --ls-input-border: #cbd5e1; --ls-input-text: #0f172a;
	--ls-ok: #137344; --ls-ok-soft: rgba(22,163,74,.12); --ls-shadow: 0 2px 10px rgba(15,23,42,.06);
	--ls-modal-bg: #fff; --ls-code-bg: #f8fafc; --ls-code-text: #0f172a; --ls-hero-bg: #fbfdff; --ls-halo: 0,108,225;
}
#app[skin="ROG"] { background-color: #0b070e; }
#app[skin="TUF"] { background-color: #0e0e10; }
#app[skin="TS"], #app[skin="TX"] { background-color: #060c10; }
#app[skin="ROG"] #FormTitle > tbody > tr > td, #app[skin="ROG"] #FormTitle > tr > td { background: var(--ls-panel-bg) !important; border: 1px solid rgba(255,255,255,.08); }
#app[skin="TUF"] #FormTitle > tbody > tr > td, #app[skin="TUF"] #FormTitle > tr > td { background: var(--ls-panel-bg) !important; border: 1px solid rgba(255,158,27,.22); }
#app[skin="TS"] #FormTitle > tbody > tr > td, #app[skin="TS"] #FormTitle > tr > td, #app[skin="TX"] #FormTitle > tbody > tr > td, #app[skin="TX"] #FormTitle > tr > td { background: var(--ls-panel-bg) !important; border: 1px solid rgba(46,217,195,.24); }

/* ==================== Base / Header ==================== */
.ls-wrap, .ls-wrap * { box-sizing: border-box; }
.ls-wrap { padding: 14px 16px 18px; color: var(--ls-text); font-family: -apple-system,BlinkMacSystemFont,"Segoe UI","PingFang SC","Microsoft YaHei",sans-serif; font-size: 13px; line-height: 1.5; text-align: left; }
.ls-wrap a { color: var(--ls-link); text-decoration: none; }
.ls-wrap a:hover { text-decoration: underline; }
.ls-wrap a.ls-btn:hover { text-decoration: none; }
.ls-wrap code { color: var(--ls-accent); font: 12px Consolas,monospace; }
.ls-wrap em { color: var(--ls-accent); font-style: normal; }
.ls-hidden { display: none !important; }
.ls-header { display: flex; align-items: center; justify-content: space-between; gap: 12px; padding-bottom: 12px; }
.ls-title-group { display: flex; flex-direction: column; align-items: flex-start; gap: 7px; }
.ls-title { font-size: 19px; font-weight: 700; letter-spacing: .2px; line-height: 1.2; color: var(--ls-text); }
.ls-meta-row { display: flex; align-items: center; flex-wrap: wrap; gap: 0; }
.ls-badge { display: inline-flex; align-items: center; padding: 2px 8px; border-radius: var(--ls-radius-pill); font-size: 11px; font-weight: 600; border: 1px solid var(--ls-accent-border); background: var(--ls-accent-soft) !important; color: var(--ls-accent) !important; white-space: nowrap; }
.ls-meta-row .ls-badge { background: transparent !important; color: var(--ls-subtext) !important; border: none; border-radius: 0; padding: 0; font-size: 11.5px; font-weight: 500; line-height: 14px; }
.ls-meta-row .ls-badge + .ls-badge { margin-left: 9px; padding-left: 9px; border-left: 1px solid var(--ls-border); }
.ls-badge-neutral { border-color: var(--ls-border); background: var(--ls-surface-alt) !important; color: var(--ls-muted) !important; }
.ls-meta-row .ls-badge-link { color: var(--ls-link) !important; }
.ls-badge-link:hover { text-decoration: underline; }

/* ==================== Cards / Hero ==================== */
.ls-card { background: var(--ls-surface); border: 1px solid var(--ls-border); border-radius: var(--ls-radius); padding: 14px 16px; margin-bottom: 12px; box-shadow: var(--ls-shadow); }
#app[skin="ROG"] .ls-card { border-color: rgba(255,53,53,.20); }
#app[skin="TUF"] .ls-card { border-color: rgba(255,158,27,.24); }
#app[skin="TS"] .ls-card-hero, #app[skin="TX"] .ls-card-hero { border-color: rgba(46,217,195,.42); box-shadow: inset 0 2px 0 0 #2ed9c3,var(--ls-shadow); }
.ls-card-head { display: flex; align-items: center; border-bottom: 1px solid var(--ls-border); margin: -4px 0 11px; }
.ls-card-title { display: inline-flex; align-items: center; gap: 7px; padding: 6px 5px 11px; margin: 0 0 -1px; border-bottom: 2px solid var(--ls-accent); color: var(--ls-text); font-size: 14px; font-weight: 700; line-height: 20px; }
.ls-card-title .ls-icon { width: 16px; height: 16px; color: var(--ls-link); }
.ls-tab-head { gap: 2px; }
.ls-tab { display: inline-flex; align-items: center; justify-content: center; gap: 7px; padding: 6px 12px 11px; margin: 0 0 -1px; border: 0; border-bottom: 2px solid transparent; background: transparent; color: var(--ls-subtext); font-family: inherit; font-size: 14px; font-weight: 700; line-height: 20px; cursor: pointer; transition: color .15s ease,border-color .15s ease; }
.ls-tab:hover { color: var(--ls-text); border-bottom-color: var(--ls-accent-border); }
.ls-tab[aria-selected="true"] { color: var(--ls-text); border-bottom-color: var(--ls-accent); }
.ls-tab .ls-icon { width: 16px; height: 16px; color: var(--ls-link); }
.ls-tab-panel { min-width: 0; }
.ls-card-hero { position: relative; isolation: isolate; padding: 17px 18px 14px; }
.ls-card-hero:before { content: ""; position: absolute; inset: 1px; z-index: -1; border-radius: inherit; pointer-events: none; background: radial-gradient(ellipse at 29% -14%,rgba(var(--ls-halo),.14),transparent 65%),linear-gradient(115deg,rgba(var(--ls-halo),.035),transparent 70%),var(--ls-hero-bg); }
.ls-icon { width: 14px; height: 14px; flex: none; vertical-align: middle; pointer-events: none; }
.ls-status-top { display: flex; align-items: center; justify-content: space-between; gap: 12px; flex-wrap: wrap; }
.ls-status-pill { display: inline-flex; align-items: center; gap: 6px; line-height: 1.4; padding: 3px 9px; border-radius: 999px; background: var(--ls-surface-alt); border: 1px solid var(--ls-border); font-size: 12px; font-weight: 600; color: var(--ls-muted); white-space: nowrap; cursor: help; }
.ls-status-pill.is-running { background: var(--ls-ok-soft); border-color: rgba(34,197,94,.24); color: var(--ls-ok); }
.ls-status-pill.is-warn { background: var(--ls-warn-soft); border-color: rgba(245,158,11,.28); color: var(--ls-warn); }
.ls-status-pill.is-error { background: var(--ls-err-soft); border-color: rgba(239,68,68,.28); color: var(--ls-err); }
.ls-status-pill.is-pending { color: var(--ls-link); }
.ls-dot { width: 7px; height: 7px; border-radius: 50%; background: #64748b !important; flex-shrink: 0; }
.ls-dot.running { background: var(--ls-ok) !important; } .ls-dot.warn { background: var(--ls-warn) !important; } .ls-dot.error { background: var(--ls-err) !important; } .ls-dot.pending { background: var(--ls-link) !important; }
#ls_state { color: inherit !important; font-weight: 600; }
.ls-quick-actions { display: flex; align-items: center; gap: 9px; flex-wrap: wrap; }

/* LoginShield shield animation */
.ls-shield-anim { display: none; position: absolute; z-index: -1; top: 1px; left: 45%; width: 33%; height: 91px; pointer-events: none; color: var(--ls-accent); opacity: .85; }
.ls-shield-halo { opacity: .10; transform-origin: 125px 48px; }
.ls-shield-ring { transform-origin: 125px 48px; }
.ls-shield-path { stroke-dasharray: 3 5; }
.ls-shield-source { opacity: .65; }
.ls-shield-packet { opacity: 0; }
@media (min-width: 760px) { .ls-card-hero.is-running .ls-shield-anim { display: block; } }
@media (min-width: 760px) and (prefers-reduced-motion: no-preference) {
	.ls-shield-halo { animation: ls-shield-halo 3.4s ease-in-out infinite; }
	.ls-shield-ring { animation: ls-shield-spin 18s linear infinite; }
	.ls-shield-path { animation: ls-shield-flow 3s linear infinite; }
	.ls-shield-source.ssh { animation: ls-shield-source 4.8s ease-in-out infinite; }
	.ls-shield-source.web { animation: ls-shield-source 4.8s ease-in-out infinite; animation-delay: -2.4s; }
	.ls-shield-packet.ssh { animation: ls-shield-ssh 4.8s ease-in-out infinite; }
	.ls-shield-packet.web { animation: ls-shield-web 4.8s ease-in-out infinite; animation-delay: -2.4s; }
	.ls-shield-packet.safe { animation: ls-shield-safe 4.8s ease-in-out infinite; animation-delay: -1.2s; }
}
@keyframes ls-shield-halo { 0%,100% { opacity:.07; transform:scale(.88); } 50% { opacity:.22; transform:scale(1.14); } }
@keyframes ls-shield-spin { to { transform:rotate(360deg); } }
@keyframes ls-shield-flow { to { stroke-dashoffset:-32; } }
@keyframes ls-shield-source { 0%,100% { opacity:.45; } 40%,60% { opacity:1; } }
@keyframes ls-shield-ssh { 0% { opacity:0; transform:translate(59px,35px); } 12% { opacity:1; } 65% { opacity:1; transform:translate(101px,44px); } 82% { opacity:1; transform:translate(107px,45px); } 100% { opacity:0; transform:translate(100px,43px); } }
@keyframes ls-shield-web { 0% { opacity:0; transform:translate(59px,65px); } 12% { opacity:1; } 65% { opacity:1; transform:translate(101px,54px); } 82% { opacity:1; transform:translate(107px,53px); } 100% { opacity:0; transform:translate(100px,55px); } }
@keyframes ls-shield-safe { 0%,30% { opacity:0; transform:translate(148px,48px); } 45% { opacity:1; } 85% { opacity:1; } 100% { opacity:0; transform:translate(184px,48px); } }

/* ==================== Buttons / Switches ==================== */
.ls-btn { display: inline-flex; align-items: center; justify-content: center; gap: 5px; padding: 6px 12px; border-radius: var(--ls-radius-sm); border: 1px solid var(--ls-border); background: rgba(255,255,255,.07); color: var(--ls-text) !important; font-family: inherit; font-size: 12px; font-weight: 500; cursor: pointer; text-decoration: none; transition: all .18s ease; line-height: 1.3; white-space: nowrap; height: auto; }
#app.ls-ui-light .ls-btn { background: rgba(15,23,42,.05); }
.ls-btn:hover { border-color: var(--ls-accent-border); background: var(--ls-accent-soft); color: var(--ls-link) !important; text-decoration: none; }
.ls-btn:disabled { opacity: .48; cursor: not-allowed; transform: none !important; }
.ls-btn-primary { border: 1px solid var(--ls-btn-border); background: var(--ls-btn-bg); color: var(--ls-btn-text) !important; font-weight: 600; padding: 6px 14px; font-size: 12.5px; }
.ls-btn-primary:hover { border-color: var(--ls-accent); background: var(--ls-btn-hover); color: var(--ls-btn-text) !important; }
.ls-btn-back { height: 32px; padding: 3px 8px; gap: 7px; background: transparent; color: var(--ls-muted) !important; }
.ls-back-icon { width: 16px; height: 16px; color: var(--ls-link); flex-shrink: 0; transition: transform .18s ease; }
.ls-btn-back:hover .ls-back-icon { transform: translateX(-2px); }
.ls-btn-sm { padding: 4px 10px; font-size: 12px; min-height: 29px; }
.ls-quick-actions .ls-btn-tool { gap: 8px; min-height: 36px; padding: 7px 15px; font-size: 13px; font-weight: 600; line-height: 18px; border-color: rgba(var(--ls-halo),.56); background: rgba(var(--ls-halo),.10); }
.ls-btn-tool .ls-icon { width: 17px; height: 17px; color: var(--ls-link); }
.ls-btn-quiet { border-color: transparent; background: transparent; min-height: 30px; padding: 4px 6px; color: var(--ls-muted) !important; }
.ls-btn-quiet:hover { background: var(--ls-accent-soft); border-color: var(--ls-border); color: var(--ls-text) !important; }
.ls-master-switch { display: inline-flex; align-items: center; gap: 10px; padding: 5px 0 5px 8px; cursor: pointer; user-select: none; }
.ls-master-switch-label { font-size: 13px; font-weight: 600; color: var(--ls-text); }
.ls-switch { position: relative; display: inline-block; width: 42px; height: 22px; flex-shrink: 0; }
.ls-switch input { opacity: 0; width: 0; height: 0; position: absolute; }
.ls-slider { position: absolute; cursor: pointer; inset: 0; background: rgba(148,163,184,.38) !important; border: 1px solid rgba(148,163,184,.45); border-radius: 999px; transition: .2s ease; }
.ls-slider:before { position: absolute; content: ""; height: 16px; width: 16px; left: 2px; bottom: 2px; background: #fff; border-radius: 50%; transition: .2s ease; box-shadow: 0 1px 3px rgba(0,0,0,.35); }
.ls-switch input:checked + .ls-slider { background: var(--ls-switch-on) !important; border-color: var(--ls-accent); }
.ls-switch input:checked + .ls-slider:before { transform: translateX(20px); }
.ls-switch-sm { width: 36px; height: 20px; }
.ls-switch-sm .ls-slider:before { width: 14px; height: 14px; }
.ls-switch-sm input:checked + .ls-slider:before { transform: translateX(16px); }
.ls-wrap button:focus-visible, .ls-wrap a:focus-visible, .ls-switch input:focus-visible + .ls-slider { outline: 2px solid var(--ls-link); outline-offset: 3px; }

/* ==================== Metrics / Lists / Settings ==================== */
.ls-metrics { width: 100%; margin-top: 12px; border-collapse: collapse; }
.ls-metrics th, .ls-metrics td { padding: 6px 10px 6px 0; border: 0; background: transparent; font-size: 12px; text-align: left; }
.ls-metrics th { width: 15%; color: var(--ls-subtext); font-weight: 500; white-space: nowrap; }
.ls-metrics td { width: 35%; color: var(--ls-accent); font-weight: 600; }
.ls-metrics a { color: var(--ls-subtext) !important; }
.ls-metrics a:hover { color: var(--ls-link) !important; }
.ls_list_table { display: table; width: 100%; table-layout: fixed !important; border: 0; border-collapse: collapse; background: transparent; }
.ls_list_table thead { display: table-header-group; }
.ls_list_table tbody { display: table-row-group; }
.ls_list_table tr { display: table-row; }
.ls_list_table th, .ls_list_table td, .ls_list_table thead th, .ls_list_table thead td, .ls_list_table tbody td { display: table-cell; box-sizing: border-box; border: 0 !important; padding: 7px 6px; background: transparent; text-align: left !important; vertical-align: middle; }
.ls_list_table thead td { color: var(--ls-text); font-size: 13px; font-weight: 700; border-bottom: 1px solid var(--ls-border) !important; }
.ls_list_table tr.ls_list_cols th { color: var(--ls-subtext); font-size: 12px; font-weight: 600; background: var(--ls-surface-alt); }
.ls_list_table tbody td { color: var(--ls-muted); font-size: 12px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; border-bottom: 1px solid var(--ls-border) !important; }
.ls_list_table tbody td.ls_ip { word-break: break-all; white-space: normal; }
.ls_list_empty { color: var(--ls-subtext) !important; }
.ls_list_table col.c_ip { width: 30%; } .ls_list_table col.c_jail { width: 12%; } .ls_list_table col.c_fails { width: 12%; } .ls_list_table col.c_left { width: 18%; } .ls_list_table col.c_since { width: 16%; } .ls_list_table col.c_op { width: 12%; }
.ls_list_table col.l_time { width: 16%; } .ls_list_table col.l_jail { width: 9%; } .ls_list_table col.l_result { width: 9%; } .ls_list_table col.l_ip { width: 26%; } .ls_list_table col.l_user { width: 15%; } .ls_list_table col.l_reason { width: 25%; }
.ls_login_ok { color: var(--ls-ok); } .ls_login_fail { color: var(--ls-err); } .ls_hint { color: var(--ls-warn); }
.ls_list_bar { display: flex; flex-wrap: wrap; align-items: center; gap: 8px; margin-top: 10px; }
.ls_list_input, .ls_list_bar select, .ls-settings-table input[type="number"], .ls-settings-table textarea { min-height: 32px; padding: 5px 9px; border: 1px solid var(--ls-input-border) !important; border-radius: var(--ls-radius-sm); background: var(--ls-input-bg) !important; color: var(--ls-input-text) !important; font-family: Consolas,"Microsoft YaHei",monospace; font-size: 12px; outline: none; }
.ls_list_input { flex: 0 1 190px; width: 190px; }
.ls_list_bar select { color-scheme: dark; }
#app.ls-ui-light .ls_list_bar select { color-scheme: light; }
.ls-settings-table { width: 100%; border: 0; border-collapse: collapse; display: block; }
.ls-settings-table tbody { display: block; }
.ls-settings-table tr { display: flex; align-items: center; justify-content: space-between; gap: 16px; min-height: 54px; padding: 7px 0; border-bottom: 1px solid var(--ls-border); }
.ls-settings-table tr:last-child { border-bottom: 0; }
.ls-settings-table th { flex: 1; width: auto; padding: 0; border: 0; background: transparent; color: var(--ls-text); font-size: 14px; font-weight: 600; text-align: left; }
.ls-settings-table th a { color: var(--ls-text); }
.ls-settings-table td { display: flex; align-items: center; justify-content: flex-end; gap: 8px; flex-shrink: 0; padding: 0; border: 0; background: transparent; }
.ls-settings-table input[type="number"] { width: 100px; text-align: right; -moz-appearance: textfield; appearance: textfield; }
.ls-settings-table input[type="number"]::-webkit-inner-spin-button,
.ls-settings-table input[type="number"]::-webkit-outer-spin-button { -webkit-appearance: none; appearance: none; margin: 0; }
.ls-settings-table td.ls-wide-control { width: 62%; }
#loginshield_whitelist { width: 100%; height: 168px; min-height: 168px; resize: vertical; line-height: 1.5; }
.ls_unit { color: var(--ls-muted); font-size: 12px; white-space: nowrap; }
.ls_note { padding: 10px 14px; border-radius: var(--ls-radius-sm); background: var(--ls-accent-soft); border: 1px solid var(--ls-accent-border); color: var(--ls-muted); font-size: 12px; line-height: 1.7; }

/* ==================== Log Modal ==================== */
.ls-modal-mask { position: fixed; inset: 0; z-index: 9999; background: rgba(5,10,14,.72); display: flex; align-items: center; justify-content: center; padding: 16px; }
.ls-modal, .ls-modal * { box-sizing: border-box; }
.ls-modal { width: 720px; max-width: 96vw; max-height: 88vh; display: flex; flex-direction: column; background: var(--ls-modal-bg); border: 1px solid var(--ls-accent-border); border-radius: var(--ls-radius); box-shadow: 0 18px 48px rgba(0,0,0,.55); color: var(--ls-text); font-family: -apple-system,BlinkMacSystemFont,"Segoe UI","PingFang SC","Microsoft YaHei",sans-serif; overflow: hidden; }
#app[skin="ROG"] .ls-modal { border-image: linear-gradient(88.88deg,#0a5edb 20%,#db0a2c 86%) 1; }
#app[skin="TUF"] .ls-modal { border-color: #ff9e1b; }
#app[skin="TS"] .ls-modal, #app[skin="TX"] .ls-modal { border-color: #2ed9c3; }
.ls-modal-head { display: flex; align-items: center; justify-content: space-between; gap: 10px; padding: 12px 16px; border-bottom: 1px solid var(--ls-border); background: var(--ls-surface-alt); }
.ls-modal-title { font-size: 14px; font-weight: 700; display: flex; align-items: center; gap: 8px; }
.ls-modal-close { width: 28px; height: 28px; border-radius: 6px; border: 1px solid var(--ls-border); background: transparent; color: var(--ls-muted); font-size: 16px; line-height: 1; cursor: pointer; }
.ls-modal-close:hover { color: var(--ls-text); border-color: var(--ls-accent-border); }
.ls-modal-body { padding: 14px 16px; display: flex; flex-direction: column; gap: 8px; flex: 1; min-height: 0; }
.ls-modal-note { font-size: 12px; color: var(--ls-muted); }
.ls-modal-textarea { width: 100%; height: 360px; max-height: 58vh; padding: 10px 12px; border-radius: var(--ls-radius-sm); border: 1px solid var(--ls-input-border); background: var(--ls-code-bg); color: var(--ls-code-text); font-family: "JetBrains Mono",Consolas,"Lucida Console",monospace; font-size: 11.5px; line-height: 1.5; resize: none; outline: none; white-space: pre-wrap; word-break: break-word; overflow: auto; }
.ls-modal-foot { display: flex; align-items: center; justify-content: flex-end; gap: 8px; padding: 10px 16px; border-top: 1px solid var(--ls-border); background: var(--ls-surface-alt); flex-wrap: wrap; }
.FormTitle em { color: var(--ls-accent); font-style: normal; }
@media (max-width: 780px) {
	.ls-card { padding: 12px; } .ls-header { flex-direction: column; align-items: flex-start; }
	.ls-metrics th { width: 22%; } .ls-metrics td { width: 28%; }
	.ls-settings-table tr { align-items: flex-start; }
	.ls-settings-table td.ls-wide-control { width: 60%; }
}
</style>
<script type="text/javascript">
var dbus = {};
var count_down = -1;
var refresh_flag = 0;
var log_timer = null;
var ban_timer = null;
var login_timer = null;
var status_timer = null;
var TERM_STR = "LOGINSHIELD_LOG_END_9F3C";
var params_check = ['loginshield_ssh', 'loginshield_web', 'loginshield_loginlog', 'loginshield_ignore_lan', 'loginshield_increment', 'loginshield_persist'];
var params_input = ['loginshield_maxretry', 'loginshield_findtime', 'loginshield_bantime', 'loginshield_maxbantime', 'loginshield_maxbans'];
var params_default = {'loginshield_ssh':'1','loginshield_web':'1','loginshield_loginlog':'1','loginshield_ignore_lan':'1','loginshield_increment':'1','loginshield_persist':'1'};
var input_default = {'loginshield_maxretry':'5','loginshield_findtime':'600','loginshield_bantime':'600','loginshield_maxbantime':'86400','loginshield_maxbans':'1000'};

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
};

function init() {
	show_menu(menu_hook);
	build_hint_links();
	register_event();
	get_dbus_data();
	check_status();
	refresh_bans();
	refresh_logins();
	setTimeout(applyThemeContrast, 60);
}
function menu_hook(title, tab) {
	tabtitle[tabtitle.length - 1] = new Array("", "LoginShield");
	tablink[tablink.length - 1] = new Array("", "Module_loginshield.asp");
}
function build_hint_links() {
	var hint_map = [["loginshield_ssh",1],["loginshield_web",2],["loginshield_maxretry",3],["loginshield_findtime",4],["loginshield_bantime",5],["loginshield_increment",6],["loginshield_maxbantime",7],["loginshield_ignore_lan",8],["loginshield_whitelist",9],["loginshield_maxbans",10],["loginshield_persist",11],["th_drops",13],["loginshield_loginlog",16],["th_login_time",17]];
	for (var i = 0; i < hint_map.length; i++) {
		var el = E(hint_map[i][0]);
		if (!el) continue;
		var th = null;
		if (el.tagName == "TH") th = el;
		else {
			var node = el.parentNode;
			while (node && !th) {
				if (node.tagName == "TR" && node.getElementsByTagName) {
					var ths = node.getElementsByTagName("th");
					if (ths.length > 0) th = ths[0];
				}
				node = node.parentNode;
			}
		}
		if (!th) continue;
		th.innerHTML = '<a class="hintstyle" href="javascript:void(0);" onClick="openHint(99,' + hint_map[i][1] + ');">' + th.innerHTML + '</a>';
	}
}
function esc(s) {
	return String(s == null ? "" : s).replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;");
}
function safe_ip(s) { return String(s == null ? "" : s).replace(/[^0-9a-fA-F:.]/g, ""); }

function parseRgb(str) {
	if (!str) return null;
	var m = str.match(/rgba?\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)(?:\s*,\s*([\d.]+))?\s*\)/i);
	if (!m) return null;
	var a = typeof m[4] === "undefined" ? 1 : parseFloat(m[4]);
	if (a === 0) return null;
	return [parseInt(m[1],10),parseInt(m[2],10),parseInt(m[3],10)];
}
function applyThemeContrast() {
	try {
		var app = document.getElementById("app");
		if (!app) return;
		if (window.parent && window.parent.webWrapper) { app.classList.add("ls-ui-light"); return; }
		var target = document.querySelector("#FormTitle td") || document.body;
		var rgb = parseRgb(window.getComputedStyle(target).backgroundColor) || parseRgb(window.getComputedStyle(document.body).backgroundColor);
		if (rgb) {
			var lum = .299*rgb[0]+.587*rgb[1]+.114*rgb[2];
			if (lum > 155) app.classList.add("ls-ui-light"); else app.classList.remove("ls-ui-light");
		}
	} catch (e) {}
}
function updateStatusVisual(state) {
	var pill = E("ls_status_pill");
	var dot = E("ls_status_dot");
	pill.classList.remove("is-running","is-warn","is-error","is-pending");
	dot.classList.remove("running","warn","error","pending");
	if (state.indexOf("运行中") == 0) {
		pill.classList.add("is-running"); dot.classList.add("running"); E("ls_hero").classList.add("is-running");
	} else if (state.indexOf("异常") == 0 || state.indexOf("查询失败") == 0 || state.indexOf("登录状态") == 0) {
		pill.classList.add("is-error"); dot.classList.add("error"); E("ls_hero").classList.remove("is-running");
	} else if (state.indexOf("未启用") == 0) {
		pill.classList.add("is-warn"); dot.classList.add("warn"); E("ls_hero").classList.remove("is-running");
	} else {
		pill.classList.add("is-pending"); dot.classList.add("pending"); E("ls_hero").classList.remove("is-running");
	}
}

function get_dbus_data() {
	$.ajax({type:"GET",url:"/_api/loginshield_",dataType:"json",async:false,success:function(data){
		try { dbus = data.result[0] || {}; } catch(e) { dbus = {}; }
		conf2obj();
	},error:function(){ dbus = {}; conf2obj(); }});
}
function conf2obj() {
	for (var i=0;i<params_check.length;i++) {
		var k=params_check[i]; if (!E(k)) continue;
		var v=dbus[k]; if (typeof v=="undefined"||v==null||v=="") v=params_default[k]; E(k).checked=(v!="0");
	}
	for (var j=0;j<params_input.length;j++) {
		var key=params_input[j]; if (!E(key)) continue;
		var val=dbus[key]; if (typeof val=="undefined"||val==null||val=="") val=input_default[key]; E(key).value=val;
	}
	if (E("loginshield_whitelist")) E("loginshield_whitelist").value=dbus["loginshield_whitelist"]||"";
	if (E("loginshield_enable")) E("loginshield_enable").value=dbus["loginshield_enable"]||"0";
	show_hide_element();
}
function show_hide_element(){
	var enabled=dbus["loginshield_enable"]=="1";
	E("loginshield_master_enable").checked=enabled;
	E("loginshield_apply_2").style.display=enabled?"":"none";
	if (E("loginshield_enable")) E("loginshield_enable").value=enabled?"1":"0";
}
function register_event() {
	$(document).on("change","#loginshield_master_enable",function(){ submit(this.checked?"1":"0"); });
	$(document).on("click",".ls-tab",function(){ switch_tab($(this).attr("data-tab")); });
	$("#LoadingBar").on("click",function(e){ if(e.target===this) count_down=-1; });
}
function switch_tab(name) {
	var names=["settings","bans","logins"];
	for(var i=0;i<names.length;i++){
		var active=names[i]==name;
		E("ls_tab_"+names[i]).setAttribute("aria-selected",active?"true":"false");
		if(active) E("ls_panel_"+names[i]).classList.remove("ls-hidden");
		else E("ls_panel_"+names[i]).classList.add("ls-hidden");
	}
}

function set_state_text(id,text,cls) {
	var el=E(id); if(!el) return;
	el.innerHTML=esc(text); el.className=cls||"";
}
function check_status() {
	var id=parseInt(Math.random()*100000000);
	var postData={"id":id,"method":"loginshield_config.sh","params":["status"],"fields":""};
	$.ajax({type:"POST",url:"/_api/",data:JSON.stringify(postData),dataType:"json",success:function(response){
		if(typeof response.result=="undefined"||String(response.result)=="-403"){
			set_state_text("ls_state","登录状态已失效，请重新登录","ls_state_bad"); updateStatusVisual("登录状态已失效");
			if(status_timer) clearTimeout(status_timer); status_timer=setTimeout(function(){check_status();},10000); return;
		}
		var parts=String(response.result).split("|");
		var rawState=parts[0]||"未知";
		var state=rawState;
		var daemonText=parts[1]||"未知";
		if(daemonText && daemonText!="未知"){
			if(state=="运行中" && /^运行中[（(]pid\s+\d+[）)]/i.test(daemonText)) state=daemonText;
			else if(state.indexOf(daemonText)==-1) state=state+" · "+daemonText;
		}
		var cls="ls_state_warn"; if(state.indexOf("运行中")==0) cls="ls_state_ok"; if(state.indexOf("异常")==0) cls="ls_state_bad";
		set_state_text("ls_state",state,cls); updateStatusVisual(state);
		set_state_text("ls_bans",parts[2]||"0"); set_state_text("ls_fails",parts[3]||"0");
		set_state_text("ls_bantotal",parts[4]||"0"); set_state_text("ls_chain",parts[5]||"未知"); set_state_text("ls_drops",parts[6]||"0");
		if(E("ls_version")) E("ls_version").innerHTML=parts[7]?("&nbsp;v"+esc(parts[7])):"";
		var en=(typeof parts[8]!="undefined"&&parts[8]!="")?parts[8]:((rawState=="未启用")?"0":"1");
		dbus["loginshield_enable"]=en; show_hide_element();
	},error:function(){ set_state_text("ls_state","查询失败","ls_state_bad"); updateStatusVisual("查询失败"); }});
	if(status_timer) clearTimeout(status_timer); status_timer=setTimeout(function(){check_status();},10000);
}

function refresh_bans() {
	var id=parseInt(Math.random()*100000000);
	var postData={"id":id,"method":"loginshield_config.sh","params":["banlist"],"fields":""};
	$.ajax({type:"POST",url:"/_api/",data:JSON.stringify(postData),dataType:"json",success:function(response){render_bans(String(response.result==null?"":response.result));},error:function(){render_bans("");}});
	if(ban_timer) clearTimeout(ban_timer); ban_timer=setTimeout(function(){refresh_bans();},10000);
}
function render_bans(text) {
	var body=E("ls_ban_body"); if(!body) return;
	var lines=text.split(";"),html="",n=0;
	for(var i=0;i<lines.length;i++){
		var line=lines[i].replace(/^\s+|\s+$/g,""); if(line=="") continue;
		var p=line.split("|"); if(p.length<5) continue;
		var ip=safe_ip(p[0]); if(ip=="") continue;
		var jail=esc(p[1]||""),fails=esc(p[2]||"0"),left=esc(p[3]||""),manual=p[4]=="1",since=esc(p[5]||"-");
		html+="<tr><td class='ls_ip'>"+esc(ip)+(manual?" <span class='ls_hint'>永久</span>":"")+"</td><td title='"+jail+"'>"+jail+"</td><td>"+fails+"</td><td>"+left+"</td><td>"+since+"</td><td><a href=\"javascript:void(0);\" onclick=\"unban_ip('"+ip+"')\">解封</a></td></tr>"; n++;
	}
	if(n==0) html="<tr><td colspan='6' class='ls_list_empty'>当前没有封禁记录</td></tr>";
	body.innerHTML=html;
}

var LS_JAIL_LABEL={'ssh':'SSH','web':'Web'};
var LS_REASON_LABEL={'password':'密码认证','pubkey':'公钥认证','maxauth':'认证超限','captcha':'验证码错误','lock':'登录锁定','web':'Web 登录','app':'App 登录'};
function refresh_logins() {
	if(login_timer){clearTimeout(login_timer);login_timer=null;}
	var jail=E("ls_login_jail")?E("ls_login_jail").value:"all";
	var result=E("ls_login_result")?E("ls_login_result").value:"all";
	var kw=E("ls_login_kw")?String(E("ls_login_kw").value).replace(/[^0-9A-Za-z.:_@-]/g,"").substring(0,40):"";
	var limit=E("ls_login_limit")?E("ls_login_limit").value:"50";
	var id=parseInt(Math.random()*100000000),spec=jail+","+result+","+kw+","+limit;
	var postData={"id":id,"method":"loginshield_config.sh","params":["loginlog",spec],"fields":""};
	$.ajax({type:"POST",url:"/_api/",data:JSON.stringify(postData),dataType:"json",success:function(response){render_logins(String(response.result==null?"":response.result),jail,result,kw);},error:function(){render_logins("",jail,result,kw);}});
	login_timer=setTimeout(function(){refresh_logins();},10000);
}
function render_logins(text,jailFilter,resultFilter,kw) {
	var body=E("ls_login_body"); if(!body) return;
	var raw=String(text);
	if(raw=="-403"){body.innerHTML="<tr><td colspan='6' class='ls_login_fail'>登录状态已失效，请重新登录</td></tr>";return;}
	if(/^-\d+$/.test(raw)){body.innerHTML="<tr><td colspan='6' class='ls_login_fail'>查询失败（返回码 "+esc(raw)+"），请稍后重试</td></tr>";return;}
	var lines=raw.split(";"),html="",n=0;
	for(var i=0;i<lines.length;i++){
		var line=lines[i].replace(/^\s+|\s+$/g,""); if(line=="") continue;
		var p=line.split("|"); if(p.length<6) continue;
		var time=esc(p[0]),jail=LS_JAIL_LABEL[p[1]]||esc(p[1]),ok=p[2]=="ok",ip=safe_ip(p[3]),user=esc(p[4]),reason=LS_REASON_LABEL[p[5]]||esc(p[5]);
		html+="<tr><td>"+time+"</td><td>"+jail+"</td><td><span class='"+(ok?"ls_login_ok":"ls_login_fail")+"'>"+(ok?"成功":"失败")+"</span></td><td class='ls_ip'>"+esc(ip)+"</td><td title='"+user+"'>"+(user==""?"-":user)+"</td><td>"+reason+"</td></tr>"; n++;
	}
	if(n==0){var msg="暂无登录记录（需在插件运行期间产生认证事件）";if((jailFilter&&jailFilter!="all")||(resultFilter&&resultFilter!="all")||(kw&&kw!="")) msg="没有符合筛选条件的登录记录";html="<tr><td colspan='6' class='ls_list_empty'>"+msg+"</td></tr>";}
	body.innerHTML=html;
	if(E("ls_login_head")) E("ls_login_head").innerHTML="登录记录（显示 "+n+" 条）";
}
function clear_logins(){if(confirm("确定要清空全部登录记录吗？")) do_cmd("clear_logins");}

function submit(enable) {
	var db_ls={};
	db_ls["loginshield_enable"]=String(enable);
	for(var i=0;i<params_check.length;i++){var k=params_check[i];db_ls[k]=E(k)&&E(k).checked?"1":"0";}
	for(var j=0;j<params_input.length;j++){var key=params_input[j];if(E(key)) db_ls[key]=String(E(key).value).replace(/[^0-9]/g,"");}
	if(E("loginshield_whitelist")) db_ls["loginshield_whitelist"]=String(E("loginshield_whitelist").value).replace(/[\r\n]+/g," ");
	var mr=parseInt(db_ls["loginshield_maxretry"],10),ft=parseInt(db_ls["loginshield_findtime"],10),bt=parseInt(db_ls["loginshield_bantime"],10),mb=parseInt(db_ls["loginshield_maxbantime"],10),mn=parseInt(db_ls["loginshield_maxbans"],10);
	if(isNaN(mr)||mr<1||mr>100){alert("失败阈值必须是 1-100 之间的数字");return;}
	if(isNaN(ft)||ft<30||ft>86400){alert("统计窗口必须是 30-86400 秒");return;}
	if(isNaN(bt)||bt<30||bt>2592000){alert("封禁时长必须是 30-2592000 秒");return;}
	if(isNaN(mb)||mb<60||mb>31536000){alert("最长封禁必须是 60-31536000 秒");return;}
	if(isNaN(mn)||mn<1||mn>5000){alert("封禁上限必须是 1-5000 条");return;}
	var id=parseInt(Math.random()*100000000);
	var postData={"id":id,"method":"loginshield_config.sh","params":["web_submit"],"fields":db_ls};
	$.ajax({type:"POST",url:"/_api/",data:JSON.stringify(postData),dataType:"json",success:function(response){if(response.result==id){dbus["loginshield_enable"]=enable=="0"?"0":"1";show_hide_element();get_log(2);}},error:function(){alert("提交失败，请刷新页面后重试");}});
}
function do_cmd(cmd,arg) {
	var id=parseInt(Math.random()*100000000),params=arg?[cmd,arg]:[cmd];
	var postData={"id":id,"method":"loginshield_config.sh","params":params,"fields":""};
	$.ajax({type:"POST",url:"/_api/",data:JSON.stringify(postData),dataType:"json",success:function(){get_log(0);},error:function(){get_log(0);}});
}
function unban_ip(ip){ip=safe_ip(ip);if(ip!="") do_cmd("unban",ip);}
function manual_ban(){
	var ip=safe_ip(E("ls_ban_ip")?E("ls_ban_ip").value:""); if(ip==""){alert("请输入要封禁的 IP 地址");return;}
	if(!confirm("确定要永久封禁 "+ip+" 吗？\n手动封禁不会自动过期，需要手动解封。")) return;
	do_cmd("ban",ip); if(E("ls_ban_ip")) E("ls_ban_ip").value="";
}
function flush_bans(){if(confirm("确定要解除全部封禁吗？")) do_cmd("flush");}
function do_log(){
	var id=parseInt(Math.random()*100000000);
	var postData={"id":id,"method":"loginshield_config.sh","params":["log"],"fields":""};
	$.ajax({type:"POST",url:"/_api/",data:JSON.stringify(postData),dataType:"json",success:function(){get_log(1);},error:function(){get_log(1);}});
}

function get_log(flag) {
	var retArea=E("log_content"); if(retArea) retArea.value="读取日志中...";
	showALLoadingBar();
	$.ajax({url:"/_temp/loginshield_log.txt",type:"GET",cache:false,dataType:"text",success:function(response){
		var text=""+response;
		if(text.search(TERM_STR)!=-1){
			retArea.value=text.myReplace(TERM_STR," "); retArea.scrollTop=retArea.scrollHeight;
			if(flag==1){count_down=-1;refresh_flag=0;}else{count_down=6;refresh_flag=1;} count_down_close(); return false;
		}
		var partial=text.myReplace(TERM_STR," "); retArea.value=partial.replace(/^\s+|\s+$/g,"")==""?"读取日志中...":partial; retArea.scrollTop=retArea.scrollHeight;
		setTimeout(function(){get_log(flag);},500);
	},error:function(){E("loading_block_title").innerHTML="暂无日志信息 ...";E("log_content").value="日志文件为空，请关闭本窗口！";refresh_flag=0;count_down=-1;count_down_close();return false;}});
}
function showALLoadingBar(){document.scrollingElement.scrollTop=0;E("loading_block_title").innerHTML="LoginShield 日志信息";E("LoadingBar").classList.remove("ls-hidden");}
function hideALLoadingBar(){E("LoadingBar").classList.add("ls-hidden");if(refresh_flag=="1"){check_status();refresh_bans();refresh_logins();}}
function copyTextarea(id){var el=document.getElementById(id);if(!el)return;if(navigator.clipboard&&navigator.clipboard.writeText)navigator.clipboard.writeText(el.value);else{el.select();document.execCommand("copy");}}
function count_down_close(){if(count_down=="0"){hideALLoadingBar();return;}if(count_down<0){E("ok_button1").innerHTML="关闭";return false;}E("ok_button1").innerHTML="自动关闭（"+count_down+"）";--count_down;setTimeout(function(){count_down_close();},1000);}
</script>
</head>
<body id="app" skin='<% nvram_get("sc_skin"); %>' onload="init();">
	<div id="TopBanner"></div>
	<div id="Loading" class="popup_bg"></div>
	<div id="LoadingBar" class="ls-modal-mask ls-hidden">
		<div class="ls-modal" role="dialog" aria-modal="true" aria-labelledby="loading_block_title">
			<div class="ls-modal-head"><div class="ls-modal-title"><span id="loading_block_title">LoginShield 日志信息</span><span class="ls-badge ls-badge-neutral">查看中</span></div><button type="button" class="ls-modal-close" onclick="hideALLoadingBar();" title="关闭">&times;</button></div>
			<div class="ls-modal-body"><div class="ls-modal-note">请等待日志显示完毕，在此期间请不要刷新本页面。</div><textarea id="log_content" class="ls-modal-textarea" readonly="readonly" autocomplete="off" autocorrect="off" autocapitalize="off" spellcheck="false"></textarea></div>
			<div class="ls-modal-foot"><button type="button" class="ls-btn ls-btn-sm" onclick="do_log();">刷新日志</button><button type="button" class="ls-btn ls-btn-sm" onclick="copyTextarea('log_content');">复制日志</button><button type="button" id="ok_button1" class="ls-btn ls-btn-primary ls-btn-sm" onclick="hideALLoadingBar();">关闭</button></div>
		</div>
	</div>
	<table class="content" align="center" cellpadding="0" cellspacing="0">
		<tr><td width="17">&nbsp;</td><td valign="top" width="202"><div id="mainMenu"></div><div id="subMenu"></div></td>
			<td valign="top"><div id="tabMenu" class="submenuBlock"></div>
				<table width="98%" border="0" align="left" cellpadding="0" cellspacing="0"><tr><td align="left" valign="top">
					<table width="760px" border="0" cellpadding="0" cellspacing="0" bordercolor="#6b8fa3" class="FormTitle" id="FormTitle"><tr><td bgcolor="#4D595D" colspan="3" valign="top">
						<div class="ls-wrap">
							<div class="ls-header">
								<div class="ls-title-group"><span class="ls-title">LoginShield</span><div class="ls-meta-row"><span class="ls-badge">插件版本<span id="ls_version"></span></span><a class="ls-badge ls-badge-link" href="https://github.com/2TimesMeta/koolcenter_loginshield/blob/main/Changelog.txt" target="_blank" rel="noopener noreferrer">更新日志 ↗</a></div><div class="ls-meta-row"><span class="ls-badge ls-badge-neutral">SSH / Web 登录监控 / 自动封禁 / 登录审计</span></div></div>
								<button type="button" id="return_btn" class="ls-btn ls-btn-back" onclick="reload_Soft_Center();"><svg class="ls-back-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="9 14 4 9 9 4"></polyline><path d="M20 20v-7a4 4 0 0 0-4-4H4"></path></svg><span>返回软件中心</span></button>
							</div>

							<div id="ls_hero" class="ls-card ls-card-hero">
								<svg class="ls-shield-anim" viewBox="0 0 250 96" fill="none" aria-hidden="true" focusable="false">
									<circle class="ls-shield-halo" cx="125" cy="48" r="33" fill="currentColor"/>
									<g stroke="currentColor" stroke-width="1.1" stroke-linecap="round" stroke-linejoin="round">
										<g class="ls-shield-source ssh"><rect x="15" y="23" width="44" height="24" rx="5" fill="var(--ls-hero-bg)" fill-opacity=".88"/><circle cx="24" cy="32" r="3"/><path d="M19 42c1-5 9-5 10 0"/></g>
										<g class="ls-shield-source web"><rect x="15" y="53" width="44" height="24" rx="5" fill="var(--ls-hero-bg)" fill-opacity=".88"/><circle cx="24" cy="62" r="3"/><path d="M19 72c1-5 9-5 10 0"/></g>
										<path class="ls-shield-path" d="M59 35l42 9M59 65l42-11M148 48h36" stroke-opacity=".42"/>
										<circle class="ls-shield-ring" cx="125" cy="48" r="31" stroke-dasharray="3 5" stroke-opacity=".55"/>
										<path d="M125 22l20 8v17c0 15-9 24-20 29-11-5-20-14-20-29V30z" fill="var(--ls-hero-bg)" fill-opacity=".92"/>
										<path d="M115 48l7 7 14-15" stroke-width="2"/>
										<rect x="188" y="28" width="40" height="41" rx="5" fill="var(--ls-hero-bg)" fill-opacity=".85"/>
										<path d="M195 40h26M195 47h26M195 54h18M195 61h7"/>
									</g>
									<g class="ls-shield-packet ssh" fill="var(--ls-warn)"><circle r="5" opacity=".18"/><circle r="2.2"/></g>
									<g class="ls-shield-packet web" fill="var(--ls-warn)"><circle r="5" opacity=".18"/><circle r="2.2"/></g>
									<g class="ls-shield-packet safe" fill="var(--ls-ok)"><circle r="5" opacity=".16"/><circle r="2.2"/></g>
									<g fill="currentColor" font-family="inherit" text-anchor="middle"><text x="44" y="39" font-size="8" font-weight="600">SSH</text><text x="44" y="69" font-size="8" font-weight="600">Web</text><text x="208" y="84" font-size="8" opacity=".55">已防护</text></g>
								</svg>
								<div class="ls-status-top"><span id="ls_status_pill" class="ls-status-pill is-pending" role="status" aria-live="polite" onclick="openHint(99,14);" title="点击查看状态说明"><span id="ls_status_dot" class="ls-dot pending"></span><span id="ls_state">查询中...</span></span><label class="ls-master-switch" for="loginshield_master_enable"><span class="ls-master-switch-label">启用 LoginShield</span><span class="ls-switch"><input id="loginshield_master_enable" type="checkbox" aria-label="启用 LoginShield 插件总开关"/><span class="ls-slider"></span></span></label></div>
								<table class="ls-metrics"><tbody>
									<tr><th>当前封禁</th><td><span id="ls_bans">0</span> 条</td><th>累计失败 / 封禁</th><td><span id="ls_fails">0</span> 次 / <span id="ls_bantotal">0</span> 次</td></tr>
									<tr><th id="th_drops">本次运行丢弃包数</th><td><span id="ls_drops">0</span> 个</td><th>防火墙链</th><td id="ls_chain">查询中...</td></tr>
								</tbody></table>
								<div class="ls-status-top" style="margin-top:10px;padding-top:10px;border-top:1px solid var(--ls-border);"><div class="ls-quick-actions"><button type="button" class="ls-btn ls-btn-sm" onclick="do_log();"><span>诊断日志</span></button><a class="ls-btn ls-btn-sm ls-btn-quiet" href="https://github.com/2TimesMeta/koolcenter_loginshield" target="_blank" rel="noopener noreferrer">项目地址 ↗</a></div><div class="ls-quick-actions"><button type="button" id="loginshield_apply_2" class="ls-btn ls-btn-sm ls-btn-tool ls-btn-primary" style="display:none;" onclick="submit('2');"><svg class="ls-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20 6v5h-5M4 18v-5h5M6.1 9a7 7 0 0 1 11.5-2.6L20 9M4 15l2.4 2.6A7 7 0 0 0 17.9 15"/></svg><span>重启</span></button></div></div>
							</div>

							<div class="ls-card">
								<div class="ls-card-head ls-tab-head" role="tablist" aria-label="LoginShield 配置与记录">
									<button type="button" id="ls_tab_settings" class="ls-tab" data-tab="settings" role="tab" aria-selected="true" aria-controls="ls_panel_settings"><svg class="ls-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M3 6h3m5 0h10M3 18h10m5 0h3M3 12h8m5 0h5"/><circle cx="8.5" cy="6" r="2.5"/><circle cx="13.5" cy="12" r="2.5"/><circle cx="15.5" cy="18" r="2.5"/></svg><span>防护设置</span></button>
									<button type="button" id="ls_tab_bans" class="ls-tab" data-tab="bans" role="tab" aria-selected="false" aria-controls="ls_panel_bans"><svg class="ls-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true"><circle cx="7" cy="12" r="4"/><path d="M4.5 9.5l5 5M14 7h7M14 12h7M14 17h7"/></svg><span>当前封禁列表</span></button>
									<button type="button" id="ls_tab_logins" class="ls-tab" data-tab="logins" role="tab" aria-selected="false" aria-controls="ls_panel_logins"><svg class="ls-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 12a9 9 0 1 0 3-6.7M3 5v5h5"/><path d="M12 7v5l3 2"/></svg><span id="ls_login_head">登录记录（显示 0 条）</span></button>
								</div>

								<div id="ls_panel_settings" class="ls-tab-panel" role="tabpanel" aria-labelledby="ls_tab_settings">
									<table class="ls-settings-table"><tbody>
										<tr><th>SSH 防护</th><td><label class="ls-switch ls-switch-sm" for="loginshield_ssh"><input id="loginshield_ssh" type="checkbox"/><span class="ls-slider"></span></label></td></tr>
										<tr><th>Web 防护</th><td><label class="ls-switch ls-switch-sm" for="loginshield_web"><input id="loginshield_web" type="checkbox"/><span class="ls-slider"></span></label></td></tr>
										<tr><th>记录登录历史</th><td><label class="ls-switch ls-switch-sm" for="loginshield_loginlog"><input id="loginshield_loginlog" type="checkbox"/><span class="ls-slider"></span></label></td></tr>
										<tr><th>失败阈值</th><td><input type="number" id="loginshield_maxretry" min="1" max="100"/><span class="ls_unit">次</span></td></tr>
										<tr><th>统计窗口</th><td><input type="number" id="loginshield_findtime" min="30" max="86400"/><span class="ls_unit">秒</span></td></tr>
										<tr><th>封禁时长</th><td><input type="number" id="loginshield_bantime" min="30" max="2592000"/><span class="ls_unit">秒</span></td></tr>
										<tr><th>累进封禁</th><td><label class="ls-switch ls-switch-sm" for="loginshield_increment"><input id="loginshield_increment" type="checkbox"/><span class="ls-slider"></span></label></td></tr>
										<tr><th>最长封禁</th><td><input type="number" id="loginshield_maxbantime" min="60" max="31536000"/><span class="ls_unit">秒</span></td></tr>
										<tr><th>放行内网 / 本机来源</th><td><label class="ls-switch ls-switch-sm" for="loginshield_ignore_lan"><input id="loginshield_ignore_lan" type="checkbox"/><span class="ls-slider"></span></label></td></tr>
										<tr><th>白名单</th><td class="ls-wide-control"><textarea id="loginshield_whitelist" rows="10" placeholder="IP 或 CIDR，空格/逗号/换行分隔，例如：&#10;192.168.50.10&#10;198.51.100.0/24&#10;2001:db8::1"></textarea></td></tr>
										<tr><th>封禁上限</th><td><input type="number" id="loginshield_maxbans" min="1" max="5000"/><span class="ls_unit">条</span></td></tr>
										<tr><th>固化封禁</th><td><label class="ls-switch ls-switch-sm" for="loginshield_persist"><input id="loginshield_persist" type="checkbox"/><span class="ls-slider"></span></label></td></tr>
									</tbody></table>
								</div>

								<div id="ls_panel_bans" class="ls-tab-panel ls-hidden" role="tabpanel" aria-labelledby="ls_tab_bans">
									<table class="ls_list_table"><colgroup><col class="c_ip"/><col class="c_jail"/><col class="c_fails"/><col class="c_left"/><col class="c_since"/><col class="c_op"/></colgroup><thead><tr class="ls_list_cols"><th>IP 地址</th><th>来源</th><th>失败次数</th><th>剩余时间</th><th>封禁时间</th><th>操作</th></tr></thead><tbody id="ls_ban_body"><tr><td colspan="6" class="ls_list_empty">加载中...</td></tr></tbody></table>
									<div class="ls_list_bar"><input type="text" id="ls_ban_ip" class="ls_list_input" placeholder="手动封禁 IP（永久）" title="手动封禁为永久封禁，直到在页面上解封或清空"/><button type="button" class="ls-btn ls-btn-sm" onclick="manual_ban();">封禁</button><button type="button" class="ls-btn ls-btn-sm" onclick="flush_bans();">解除全部</button></div>
								</div>

								<div id="ls_panel_logins" class="ls-tab-panel ls-hidden" role="tabpanel" aria-labelledby="ls_tab_logins">
									<table class="ls_list_table"><colgroup><col class="l_time"/><col class="l_jail"/><col class="l_result"/><col class="l_ip"/><col class="l_user"/><col class="l_reason"/></colgroup><thead><tr class="ls_list_cols"><th id="th_login_time">时间</th><th>来源</th><th>结果</th><th>IP 地址</th><th>用户名</th><th>详情</th></tr></thead><tbody id="ls_login_body"><tr><td colspan="6" class="ls_list_empty">加载中...</td></tr></tbody></table>
									<div class="ls_list_bar"><select id="ls_login_jail" onchange="refresh_logins()"><option value="all">全部来源</option><option value="ssh">SSH</option><option value="web">Web</option></select><select id="ls_login_result" onchange="refresh_logins()"><option value="all">全部结果</option><option value="ok">仅成功</option><option value="fail">仅失败</option></select><input type="text" id="ls_login_kw" class="ls_list_input" placeholder="IP / 用户名关键字" onkeydown="if(event.keyCode==13){refresh_logins();}"/><select id="ls_login_limit" onchange="refresh_logins()"><option value="50">50 条</option><option value="100">100 条</option><option value="200">200 条</option></select><button type="button" class="ls-btn ls-btn-sm" onclick="refresh_logins();">筛选</button><button type="button" class="ls-btn ls-btn-sm" onclick="clear_logins();">清空记录</button></div>
								</div>
							</div>
							<input type="hidden" id="loginshield_enable" value="" />
							<div class="ls_note">提示：内网来源默认放行。如果通过公网访问管理页面，请先把固定 IP 加入白名单，避免连续输错密码后被封禁。</div>
						</div>
					</td></tr></table>
				</td></tr></table>
			</td>
		</tr>
	</table>
	<div id="footer"></div>
</body>
</html>
