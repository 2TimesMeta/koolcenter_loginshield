# LoginShield —— koolshare 软件中心插件

类 fail2ban 的路由器登录防爆破插件：持续读取系统日志，识别 **dropbear（SSH）** 与
**httpd（Web / ASUS App）** 的认证失败，达到阈值后用 `iptables` / `ip6tables` 封禁来源 IP，
到期自动解封。全程只依赖 BusyBox ash 与固件自带工具，不引入 Python、不需要 Entware。

- 适用平台：koolshare 官改 Asuswrt（hnd / mtk / qca / ipq32 / ipq64），已在 **GT-AC5300 + 386_51529_koolcenter** 真机验证
- 模块名：`loginshield`
- 版本：`0.2.0`

![icon](loginshield/res/icon-loginshield.png)

## 功能

- **SSH 防护**：解析 dropbear 的 `Bad password attempt ... from IP:PORT`、
  `Bad public key attempt`、`Max auth tries reached`，按来源 IP 累计失败。
- **Web 防护**：解析 httpd 的 `HTTPD: [LOGIN][http|https][Web|APP] fail (IP)`、
  验证码错误，以及 `httpd login lock` 锁定日志。
- **自动封禁**：滑动窗口内失败达到阈值（默认 5 次 / 10 分钟）后立即写入专用
  iptables 链 `LOGINSHIELD`，并插到 `INPUT` 最前面；Web 与 SSH 共用同一个封禁表。
- **自动解封**：默认封禁 10 分钟；后台 reaper 每 5 秒检查一次。
- **累进封禁**：同一 IP 反复触发时第二次翻倍，直到「最长封禁」（默认 24 小时）。
- **白名单**：IPv4 / IPv6 CIDR，空格、逗号、换行分隔；默认放行内网、本机、链路本地和
  CGNAT（含 Tailscale），避免把管理员关在门外。
- **持久化**：封禁表写入 `/koolshare`，路由器重启或插件重启后自动恢复。
- **防火墙自愈**：防火墙 / NAT 重启后由 `N99` 钩子补回规则；运行中每 30 秒校准一次，
  规则被别的脚本清掉也能自动恢复。
- **实时列表**：网页显示当前封禁、来源、失败次数、剩余时间、封禁时间，可单条解封、
  手动永久封禁、一键清空。
- **登录记录**：记录 SSH / Web 登录的**成功与失败**（时间、来源、结果、IP、用户名、
  详情），网页可按来源 / 结果 / 关键字筛选，支持清空。
- **诊断报告**：一键收集运行状态、策略、白名单、防火墙规则、最近事件、最近认证失败日志。

## 安装

### 软件中心离线安装

1. 用 `build.py` 打包（或直接使用仓库里的 `loginshield.tar.gz`）：

   ```sh
   python3 build.py
   ```

2. 打开路由器软件中心 → 离线安装 → 选择 `loginshield.tar.gz`。
3. 安装完成后进入 **软件中心 → LoginShield**，按需勾选 SSH / Web 防护，
   点「开启」。

> 默认是关闭状态，安装不会改动现有防火墙；点「开启」后才创建链和守护进程。

### 从源码安装（调试用）

把 `loginshield/` 整个目录拷到路由器 `/tmp/loginshield`，执行：

```sh
sh /tmp/loginshield/install.sh
```

升级安装会保留原有设置与持久化封禁表；旧守护进程会先停止。

## 设置项

| 设置 | 默认 | 说明 |
| --- | --- | --- |
| SSH 防护 | 开 | 监控 SSH 登录的密码 / 公钥失败 |
| Web 防护 | 开 | 监控 Web 页面与 App 的登录失败 |
| 记录登录历史 | 开 | 记录 SSH / Web 认证成功与失败，供网页「登录记录」筛选查看；关闭后不写入记录 |
| 失败阈值 | 5 | 统计窗口内同一 IP 失败多少次后封禁，1–100 |
| 统计窗口 | 600 秒 | 失败计数滑动窗口，30–86400 |
| 封禁时长 | 600 秒 | 单次封禁时长，30–2592000 |
| 累进封禁 | 开 | 反复触发时封禁时长翻倍 |
| 最长封禁 | 86400 秒 | 累进封禁的上限，60–31536000 |
| 放行内网 / 本机 | 开 | 放行 RFC1918、127/8、169.254/16、100.64/10、`::1`、`fe80::/10`、`fc00::/7` |
| 白名单 | 空 | 永不封禁的 IP / CIDR，支持 IPv4 与 IPv6 |
| 封禁上限 | 1000 | 超过后自动淘汰最早的一条 |
| 固化封禁 | 开 | 路由或插件重启后仍保持封禁生效（表存于 `/koolshare/configs/loginshield/bans.db`） |

修改设置后点「保存设置」会重启守护进程使配置立即生效；「开启 / 关闭」会立即创建或
撤除防火墙链。

## 工作原理

### 日志来源

| 来源 | 日志样例 | 处理 |
| --- | --- | --- |
| dropbear 密码失败 | `dropbear[1234]: Bad password attempt for 'root' from 1.2.3.4:50000` | 每次 +1 |
| dropbear 公钥失败 | `dropbear[1234]: Bad public key attempt for 'root' from 1.2.3.4:50000` | 每次 +1（若固件有该日志） |
| dropbear 不存在的用户 | `dropbear[1234]: Exit before auth from <1.2.3.4:50000>: Max auth tries reached - user 'is invalid'` | 每个会话 +1 |
| dropbear 登录成功 | `dropbear[1234]: Pubkey auth succeeded for 'jiajia' with key ... from 1.2.3.4:50000` | 记入登录记录，不计数 |
| httpd 登录失败 | `HTTPD: [LOGIN][http][Web] fail (1.2.3.4)` | 每次 +1 |
| httpd 验证码错误 | `HTTPD: [LOGIN][https][Web] captcha error (1.2.3.4)` | 每次 +1 |
| httpd 登录成功 | `HTTPD: [LOGIN][https][Web] success (1.2.3.4)` | 记入登录记录，不计数 |
| httpd 登录锁定 | `httpd login lock: Detect abnormal logins ... from 1.2.3.4 in login.` | +1（通常已封禁，只计入统计） |

> 华硕官改固件的 SSH 服务是 **dropbear**，不是 OpenSSH；日志格式与
> `/var/log/auth.log` 完全不同。本插件针对 dropbear 与 asuswrt httpd 的格式编写。
>
> dropbear 对「不存在的用户名」只在会话退出时打印带 IP 的日志，因此按会话补记 1 次；
> 已存在用户的每次失败仍按 `Bad password attempt` 逐次计数，不会重复计算。
>
> 「登录记录」只解析固件真正写进 syslog 的认证事件：SSH 来自 dropbear，Web 来自 httpd。
> 部分固件（包括本插件验证用的 GT-AC5300 386 官改）的 httpd **不逐次打印** Web 登录
> 成功 / 失败日志，只在触发登录锁定时打印带 IP 的 `Detect abnormal logins` 行；这类固件
> 上 Web 侧能看到的记录主要是「登录锁定」事件，SSH 记录不受影响。

### 封禁动作

- 链：`LOGINSHIELD`，跳转 `INPUT -j LOGINSHIELD` 插在最前面（先于 `ESTABLISHED` 放行）。
- 规则：`-A LOGINSHIELD -s <IP> -j DROP`，IPv6 走 `ip6tables`。
- 到期 / 解封时删除对应规则；关闭插件时删除整条链和跳转。
- 白名单在用户态匹配；被封 IP 若后来加入白名单，保存设置时会被解封。

### 守护进程

- 由 **perp** 托管：`/koolshare/perp/loginshield/rc.main` 执行
  `loginshield-daemon.sh run`，异常退出自动拉起。
- 不依赖 `tail -F` / `mkfifo`（本固件 BusyBox 没有 `mkfifo`）：
  每秒按 inode + 文件大小轮询 `/tmp/syslog.log`，处理完新行后推进偏移；
  日志轮转（inode 变化）或截断（size 变小）时自动从头读。
- 若固件没有 syslog 文件而使用共享内存日志，则回退到 `logread -f`。
- 后台 reaper 每 5 秒处理到期解封，每 30 秒核对一次防火墙规则数量。
- 所有状态写入都加 `flock`（没有 flock 时退回 `mkdir` 锁），避免 daemon、reaper、
  网页后端互相踩踏。

### 状态文件

| 路径 | 作用 |
| --- | --- |
| `/koolshare/configs/loginshield/bans.db` | 持久化封禁表（重启恢复） |
| `/koolshare/configs/loginshield/history.db` | 每个 IP 历史封禁次数（累进封禁） |
| `/var/run/loginshield/bans.db` | 当前封禁表（运行态权威数据） |
| `/var/run/loginshield/fail.db` | 滑动窗口失败计数 |
| `/var/run/loginshield/logins.db` | 登录记录（成功 / 失败，最近 2000 条，tmpfs） |
| `/var/run/loginshield/events.log` | 最近封禁 / 解封事件 |
| `/var/run/loginshield/loginshield.log` | 运行日志（>256KB 轮转） |
| `/tmp/upload/loginshield_log.txt` | 网页弹窗日志 / 诊断报告 |

## 命令行（应急 / 排障）

```sh
# 状态
sh /koolshare/scripts/loginshield_config.sh status
# 当前封禁列表
sh /koolshare/scripts/loginshield_config.sh banlist
# 登录记录：全部 / 仅 SSH / 仅 Web；全部 / 仅成功 / 仅失败；关键字（IP 或用户名）；条数
sh /koolshare/scripts/loginshield_config.sh loginlog
sh /koolshare/scripts/loginshield_config.sh loginlog ssh fail 203.0.113.10 20
# 手动永久封禁 / 解封
sh /koolshare/scripts/loginshield_config.sh ban 203.0.113.10
sh /koolshare/scripts/loginshield_config.sh unban 203.0.113.10
# 清空全部
sh /koolshare/scripts/loginshield_config.sh flush
# 诊断报告
sh /koolshare/scripts/loginshield_config.sh diag
# 启停
sh /koolshare/scripts/loginshield_config.sh start
sh /koolshare/scripts/loginshield_config.sh stop
```

> 如果在外网把管理 IP 封了：从内网 / Tailscale（默认白名单）访问网页，或登录路由器
> 执行 `unban` / `flush`。手动封禁是永久的，只有解封或清空才会消失。

## 防锁死建议

1. **保持「放行内网 / 本机」开启**（默认）。内网、loopback、CGNAT（Tailscale）不会封。
2. 如果通过 **公网 IP** 管理路由器，请先把该固定 IP 加入白名单。
3. 不要在「手动封禁」里填自己的管理地址。

## 目录结构

```text
.
├── config.json.js                 # 软件中心插件描述（module = loginshield）
├── build.py                       # 打包 + 回写 md5 / changelog / build_date
├── Changelog.txt
├── LICENSE
├── README.md
├── loginshield/                   # 插件本体，打包后整体拷到 /koolshare
│   ├── install.sh
│   ├── uninstall.sh
│   ├── version
│   ├── .valid                     # hnd / mtk / qca / ipq32 / ipq64
│   ├── res/icon-loginshield.png
│   ├── scripts/
│   │   ├── loginshield-core.sh    # IP/CIDR、状态、防火墙、封禁引擎
│   │   ├── loginshield-daemon.sh  # 日志轮询、解析、reaper
│   │   └── loginshield_config.sh  # 网页后端、perp、诊断、CLI
│   └── webs/Module_loginshield.asp
├── docs/
│   ├── SPEC.md                    # 软件中心插件规范（打包/目录/钩子）
│   ├── DEVELOPMENT.md             # 开发文档：架构、调用约定、dbus、页面约定
│   ├── DESIGN.md                  # 设计说明：取舍、数据格式、边界
│   ├── ICON.md                    # 图标几何与配色
│   ├── icons/                     # 12 套配色预览图
│   └── archive/                   # 历史记录归档（1.0.0 ~ 1.0.10）
├── version                        # 仓库根版本文件（版本号 + md5，两行）
└── loginshield.tar.gz             # 构建产物
```

## 测试

真机测试脚本使用独立链 `LSTEST` 和 `/tmp/lstest-*`，不影响正式链（脚本不随插件包发布，
仓库中保留源码用于回归）：

```sh
LS_CORE=/tmp/ls-src/loginshield/scripts/loginshield-core.sh \
LS_DAEMON=/tmp/ls-src/loginshield/scripts/loginshield-daemon.sh \
sh /tmp/ls-src/tests/test-core.sh
```

覆盖：

- IPv4 / IPv6 校验、规范化、CIDR 匹配（含 `/0`、`/8`、`/12`、`/16`、`/24`、`/32`、`/128`）
- 白名单（内网、loopback、CGNAT、IPv6 本地地址、公网不匹配）
- 失败累计、窗口过期、阈值触发、手动封禁、手动解封、到期解封
- 防火墙链创建、规则下发、被清空后的自愈、IPv6 规则
- dropbear / HTTPD / 验证码 / 登录锁定日志解析、成功登录不计数、白名单来源不计数
- 非法输入拒绝、dropbear `IP:PORT` 与 IPv6 `host:port` 解析

真机验证记录：53 项断言全部通过；离线安装、启停、perp 自动拉起、防火墙重启补规则、
冷启动从持久化表恢复、卸载清理均已在 GT-AC5300 上验证。

## 已知限制

- 只保护**进入路由器本机**的 `INPUT` 流量；如果 SSH / Web 被端口转发到内网设备，
  攻击流量走 `FORWARD`，本插件不会封禁。
- 解析依赖固件日志格式；更换固件或大版本升级后若日志格式变化，需要同步更新正则
  （集中改 `loginshield-daemon.sh` 的 `ls_process_line`）。
- 手动封禁为永久；自动封禁按设置到期。
- 登录记录保存在 tmpfs（`/var/run/loginshield/logins.db`），重启路由器后清空；最多保留
  最近 2000 条。Web 登录记录依赖固件把 `HTTPD: [LOGIN]...` 写进 syslog，否则只能记录到
  「登录锁定」事件。
- 持久化使用绝对时间；开机早期系统时钟未校准（早于 2020 年）时会跳过恢复，避免
  把「1970 年的封禁」带到未来。
- 默认白名单包含 `100.64.0.0/10`（CGNAT / Tailscale）；若你的 WAN 来源落在 CGNAT，
  需要关闭「放行内网 / 本机」或调整白名单。
- 没有邮件 / 推送通知；需要通知可自行在 `ls_notice()` 里接 webhook。

## 安全设计

- 所有来自日志的 IP 都先经过严格校验 / 规范化，再作为独立参数传给 `iptables`；
  不使用 `eval` 拼接日志内容。
- 白名单输入逐项校验，非法项丢弃并记录；关闭路径通配符展开，避免 `*` 被当成文件名。
- 网页提交的数字字段限幅，布尔字段归一化为 0/1。
- 网页日志的结束标记会被过滤，避免日志内容（例如恶意用户名）提前截断弹窗。
- 封禁表 / 历史表只由 root 可写的 `/koolshare` 与 `/tmp` 文件承载；网页接口由
  路由器 httpd 自身的登录鉴权保护。

## 卸载

软件中心 → LoginShield → 卸载，或：

```sh
sh /koolshare/scripts/uninstall_loginshield.sh
```

卸载会停止守护进程、删除 `LOGINSHIELD` 链与跳转、清理 init.d / perp / 网页 / 图标 /
dbus 设置 / 持久化封禁表。

## License

MIT，见 [LICENSE](LICENSE)。
