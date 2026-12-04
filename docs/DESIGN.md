# LoginShield 设计说明

本文记录实现取舍、数据格式和容易出错的边界，便于后续维护。

## 1. 目标与非目标

**目标**

- 在 koolshare 官改 Asuswrt（BusyBox ash + iptables 1.4.x）上提供 fail2ban 的核心能力：
  监听认证失败 → 阈值判定 → 防火墙封禁 → 到期解封。
- 针对华硕固件实际使用的 **dropbear** 与 **httpd** 日志格式，而不是 OpenSSH / nginx。
- 不引入 Python、Entware 或额外二进制；插件安装后只靠固件自带工具运行。
- 与软件中心、perp、init.d（S99 / N99）、dbus 设置、网页 `_api` 约定保持一致。

**非目标**

- 不保护端口转发到内网设备的 `FORWARD` 流量。
- 不做邮件 / webhook 通知（可扩展 `ls_notice()`）。
- 不做 WAF、不解析 HTTP 请求内容。
- 不替代华硕自带的登录锁定 / 验证码；两者互补。

## 2. 组件

```text
syslog (/tmp/syslog.log)
        │  每秒轮询 inode/size，读新增字节
        ▼
loginshield-daemon.sh ── 解析 ──► ls_handle_failure(ip, jail)
        │                              │
        │                              ├─ 白名单？放过
        │                              ├─ 已封禁？只计统计
        │                              └─ fail.db 计数 → 达阈值 → 封禁
        ├─ 每个认证事件 ──► ls_handle_auth() → logins.db（成功 / 失败都记）
        │
        └─ reaper（后台子进程）每 5s：到期解封；每 30s：核对防火墙规则

loginshield_config.sh ── 网页 httpdb / init.d / CLI
        ├─ 校验并写 dbus 设置
        ├─ 建 / 删 perp 服务（rc.main）
        ├─ start_nat 补防火墙规则
        └─ status / banlist / diag 汇总

loginshield-core.sh ── 被上面两个脚本 source 的公共库
        ├─ IP / IPv6 规范化、CIDR 匹配
        ├─ 封禁表 / 历史表 / 失败表 / 统计
        ├─ iptables / ip6tables 链操作
        └─ 锁、日志、事件
```

守护进程和网页后端**不共享内存**，只通过 `/var/run/loginshield` 下的文件和
`flock` 协调。这样 daemon 被 perp 重启、网页并发操作都不会丢状态。

## 3. 关键取舍

### 3.1 为什么不用 `tail -F`

本固件 BusyBox 1.24 **没有 `mkfifo`**，而 `tail -F | while read` 会把处理循环放进
子 shell：

- 主 shell 的 TERM trap 要等前台管道结束才执行，停止 / 重启会卡住；
- 管道里的 `tail` 容易变成孤儿，继续占用 fd。

改为在主 shell 里轮询：

```sh
off = 当前文件大小          # 启动时从末尾开始，不回放历史
loop:
    inode/大小变化？重置 off
    有新数据？tail -c +off | head -c (size-off) → 逐行处理
    sleep 1
```

空闲时每秒 2~3 次 fork（`ls -i`、`wc -c`），可忽略。日志轮转（inode 变化）和截断
（size 变小）都能自动处理。若没有 syslog 文件，改用 `logread -f` 落临时文件。

### 3.2 为什么用 iptables 规则而不是 ipset

- fail2ban 的经典动作就是 iptables 规则；`iptables -S` / `-L` 直观可查，排障成本低。
- 不依赖 `xt_set` 内核模块，hnd / mtk / qca 都能用。
- 封禁上限默认 1000 条，链式匹配在路由器流量下没有性能问题。
- 规则被防火墙重启清掉时，按 DB 重建即可（数量对比 + 全量重放）。

### 3.3 为什么 IPv4 不用 32 位整数

BusyBox ash 的算术是 **32 位有符号**：`$((1<<31))` 会变成负数，`255<<24` 溢出。
因此 CIDR 匹配按**八位组 + 掩码除数**比较，不做 IP→整数转换：

```sh
full = bits / 8        # 完整字节数，逐字节比较
rem  = bits % 8        # 余下位数
div  = 1 << (8-rem)    # 用整除比较高位
```

IPv6 则把地址展开成 8 组 4 位十六进制（32 个 hex 字符），按字符前缀 + 半字节掩码比较。

### 3.4 时间与时钟

- 运行期全部用 `date +%s` 绝对时间；到期判断在 reaper 中完成。
- 开机早期系统时间可能是 1970。`ls_ban_restore` 在 `now < 1600000000` 时**跳过恢复**，
  避免把持久化封禁带到未来；daemon 仍正常运行，等下一次封禁重新计时。
- 持久化表存绝对 `until`；系统时间被 NTP 向前校正时，封禁可能提前结束（安全方向）。

## 4. 数据格式

### 4.1 失败表 `fail.db`（tmpfs）

```text
ip|jail|count|first_ts|last_ts
203.0.113.10|ssh|3|1793036400|1793036450
```

- 每次失败重写整个文件（原子 `mv`），同时把 `last_ts < now - findtime` 的条目清掉。
- 条目上限 4096，超出时保留最近的部分，防止伪造来源撑爆 tmpfs。

### 4.2 封禁表 `bans.db`

```text
ip|jail|banned_at|until|fails|manual
203.0.113.10|ssh|1793036400|1793037000|5|0
2001:db8::10|web|1793036500|0|0|1
```

- `until=0` 或 `manual=1` 表示永久（手动封禁）。
- IPv6 统一存全展开形式，避免同一地址多种写法导致重复封禁。
- 运行态在 `/var/run/loginshield/bans.db`；持久化副本在
  `/koolshare/configs/loginshield/bans.db`。web/daemon 只把运行态当真，持久化只用于重启恢复。

### 4.3 历史表 `history.db`（JFFS）

```text
ip|bans|last_ban_ts
```

用于累进封禁：`duration = bantime * 2^(bans-1)`，上限 `maxbantime`；30 天没再犯则丢弃，
表最多 1000 条。

### 4.4 统计 `stats`

```text
fails|bans
```

本次运行（/tmp 生命周期）累计失败次数与封禁次数；网页「累计失败 / 累计封禁」显示的是
这两个值，重启路由器后清零。

### 4.5 登录记录 `logins.db`（tmpfs）

```text
ts|jail|result|ip|user|reason
1796387360|ssh|ok|100.110.167.71|jiajia|pubkey
1796387361|web|fail|198.51.100.9||captcha
```

- `jail` 为 `ssh` / `web`；`result` 为 `ok` / `fail`；`reason` 为
  `password` / `pubkey` / `maxauth` / `captcha` / `lock` / `web` / `app`。
- 只有 daemon 写这个文件，不做锁：忙路径只追加一行，不重新读写整表。
- 条目上限 2000，超出后保留最近 1000 条（`tail` 重写 + 原子 `mv`），防止暴力破解
  刷日志占满 tmpfs。
- 用户名与原因在写入前经 `ls_token_safe` 限字符集（`A-Za-z0-9._@:-`）与长度，
  即使日志里的用户名被攻击者控制，也不会破坏 `|` / `;` 行格式或注入网页。
- 记录只在插件运行期间产生；重启路由器（tmpfs 清空）后归零。

## 5. 封禁生命周期

```text
          失败 >= maxretry
  (无) ──────────────────────► 已封禁（until = now + duration）
    ▲                                │
    │                                ├─ until 到期（reaper）──► 解封
    │                                ├─ 手动解封 / flush ─────► 解封
    │                                └─ 关闭插件 ─────────────► 解封 + 删链
    └────────── 再次失败（重新计数）
```

- 封禁期间该 IP 的新失败只增加统计，不延长封禁（避免攻击者把封禁时间无限拉长）。
- 解封后失败表已清空，重新从 1 开始计数。
- 同一 IP 如果是手动永久封禁，自动逻辑不会覆盖；手动解封后才恢复自动判定。

## 6. 防火墙

```text
INPUT (第 1 条)
  └─ -j LOGINSHIELD
        ├─ -s 203.0.113.10 -j DROP
        └─ -s 2001:db8::10 -j DROP   (ip6tables 独立链)
```

- 跳转必须插在 `INPUT` 最前面，先于 `-m state --state ESTABLISHED -j ACCEPT`，
  这样攻击者已建立的连接也会被切断。
- 白名单**不**在链里加 `ACCEPT`（会绕过后续防火墙规则），而是在用户态判断；
  不在白名单的才下发 `DROP`。
- `start_service` 调 `ls_fw_init` 建链；`stop_service` 调 `ls_fw_flush` 删链。
- `N99`（nat-start）→ `start_nat`：重建链 + 按 DB 补规则，不重启 daemon。
- 运行中每 30 秒比较 DB 条数与链内 `-A` 条数，不一致则全量重建（自愈）。
- 新建封禁时只在链/跳转缺失时才 `ls_fw_init`，避免每条封禁都把跳转删了又插。

## 7. 并发与锁

- 文件锁：`/var/run/loginshield/lock`，优先 `flock -n 9`（BusyBox flock），
  没有 flock 时退回 `mkdir lock.d` 自旋 10 秒。
- 以下入口先拿锁：失败处理、手动封禁/解封、清空、到期解封、`start_nat` 补规则、
  停止时撤链。
- `status` / `banlist` / `diag` 只读，不加锁；文件写入使用临时文件 + `mv`，读到的
  要么是旧版本要么是新版本。
- 禁止嵌套加锁：库函数内部不再调用 `ls_lock`，由入口负责。

## 8. pidfile 与多实例

- daemon 写 `/var/run/loginshield/daemon.pid`。
- `ls_daemon_alive` 校验 pid 存活 + `/proc/pid/cmdline` 包含 `loginshield-daemon`。
- 清理时**只有 pidfile 内容等于自己 pid 才删除**，防止旧实例退出时抹掉新实例的 pidfile。
- `start_service` / `stop_service` 额外用 `ps | grep loginshield-daemon` 兜底清理残留
  （perp 重启、kill -9 后的 reaper 等）。

## 9. 启动与自启

| 钩子 | 触发 | 行为 |
| --- | --- | --- |
| `S99loginshield.sh start` | wan-start（开机 / 重拨） | 已运行则跳过；否则启动 |
| `N99loginshield.sh start_nat` | nat-start（防火墙 / NAT 重启） | 补链 + 补规则；daemon 不在则启动 |
| perp `rc.main start` | perpd 启动 | 执行 daemon |
| 网页「开启 / 保存」 | httpdb | 建 perp 服务并启动 / 重启 |

关闭插件会 `perpctl d` 并删除 perp 服务目录，因此重启后不会被 perp 拉起；S99 / N99
也会因为 `enable=0` 而直接返回。

## 10. 日志解析边界

| 场景 | 处理 |
| --- | --- |
| dropbear 密码失败 | 每次 +1 |
| dropbear 公钥失败 | 每次 +1（若固件输出） |
| dropbear 不存在的用户 | 该会话退出时 +1（日志没有逐次 IP） |
| dropbear 已存在用户的 Max auth 退出行 | 跳过（逐次 `Bad password` 已计数，避免一次算 4 次） |
| dropbear 成功登录 / `Early exit` | 忽略 |
| dropbear 密码 / 公钥成功 | 写入登录记录（`ok`），不计数、不封禁 |
| HTTPD fail / captcha error | 每次 +1 |
| HTTPD success | 写入登录记录（`ok`），不计数、不封禁；无该日志的固件上无记录 |
| `httpd login lock` | +1（通常已封禁，仅补统计） |
| 其他 dnsmasq / kernel 日志 | 不匹配，零开销 |

- 地址解析支持 `1.2.3.4:port`、`<1.2.3.4:port>`、`[::1]:port`、`2001:db8::1:port`。
- 提取出的地址还会再次经过 `ls_ip_norm` 校验，非法内容不会进入状态或 iptables。
- 解析层只调用 `ls_handle_auth <ip> <jail> <result> <user> <reason>`：写记录与
  「是否进入封禁判定」都在这个入口里决定（`loginlog` 开关与 ssh/web 防护开关相互独立）。

## 11. 测试策略

1. **纯函数测试**：IPv4/IPv6 规范化、CIDR、地址解析（真机 BusyBox ash + 独立链）。
2. **状态机测试**：失败累计、窗口过期、阈值封禁、手动解封、到期、防火墙自愈。
3. **解析测试**：真实日志样例 + 合成行；成功登录 / 白名单 / 无关日志不计数。
4. **真机集成**：
   - 软件中心离线安装（`ks_tar_install.sh` 真实流程）
   - 开启 / 停止 / 重启 / perp 自动拉起（kill -9）
   - 真实 `/tmp/syslog.log` + `logger` 注入失败 → iptables 规则
   - 防火墙 `iptables -F` → 30 秒内自愈
   - 删除 `/var/run/loginshield` 模拟重启 → 从持久化表恢复
   - 卸载 → 文件 / dbus / 链 / perp / 进程全部清理

## 12. 维护提示

- 新增日志源：在 `loginshield-daemon.sh` 的 `ls_process_line` 里加 case，
  只提取地址 / 用户名 / 结果并调用
  `ls_handle_auth <ip> <jail> <ok|fail> <user> <reason>`，不要在解析层写状态或改计数。
- 新增设置项：`config.json` 不需要；改 `ls_load_config`、`apply_web_fields`、
  ASP 表单、`dbus` 默认值、卸载清理列表。
- 修改防火墙动作：集中在 `ls_fw_*`，不要散落到调用方。
- 任何新写操作都要先确认调用方是否已持有锁，避免嵌套 `flock` 死锁。
