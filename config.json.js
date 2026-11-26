{
    "author": "2TimesMeta",
    "build_date": "2026-11-03_22:05:29",
    "changelog": "- feat 类 fail2ban 的登录防爆破：监控 SSH（dropbear）与 Web（httpd / ASUS App）登录失败 - feat 滑动窗口失败计数，同一来源达到阈值后用专用 iptables 链 LOGINSHIELD 立即封禁 - feat 到期自动解封；同一 IP 反复触发时累进封禁，可配置最长封禁时长 - feat IPv4 / IPv6 双栈支持，IPv6 地址全展开规范化 - feat 白名单支持 IPv4 / IPv6 CIDR；默认放行内网、本机、链路本地与 CGNAT（含 Tailscale） - feat 固化封禁：封禁表写入 /koolshare/configs/loginshield/bans.db，路由或插件重启后仍生效 - feat 防火墙自愈：N99 nat-start 钩子补回规则，运行中每 30 秒核对一次规则数量 - feat perp 托管守护进程，异常退出自动拉起；轮询 syslog 并处理日志轮转 - feat 无 syslog 文件时回退 logread -f（共享内存日志固件） - feat 网页：运行状态、当前封禁列表",
    "description": "LoginShield：类 fail2ban 的 SSH（dropbear）/ Web 登录防爆破插件，失败次数达到阈值后自动用 iptables 封禁来源 IP，支持白名单、累进封禁、持久化与实时封禁列表。",
    "home_url": "Module_loginshield.asp",
    "link": "https://github.com/2TimesMeta/koolcenter_loginshield",
    "md5": "69121ce68e3fc24d038f3c475912395a",
    "module": "loginshield",
    "tags": "安全 SSH 防火墙",
    "title": "LoginShield",
    "version": "0.0.1"
}
