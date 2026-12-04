# loginshield 开发文档

LoginShield：类 fail2ban 的路由器登录防爆破插件。持续读取系统日志，识别
**dropbear（SSH）** 与 **httpd（Web / ASUS App）** 认证失败，达到阈值后用
`iptables` / `ip6tables` 封禁来源 IP，到期自动解封。

- 模块名：`loginshield`
- 当前版本：`0.2.0`
- 适用平台：`.valid` 声明 `hnd` / `mtk` / `qca` / `ipq32` / `ipq64`
- 规范条文见 [SPEC.md](SPEC.md)，实现取舍见 [DESIGN.md](DESIGN.md)

## 1. 文件与职责

| 文件 | 职责 |
| --- | --- |
| `loginshield/install.sh` | 环境检查、停旧版、落文件、装 S99+N99、写默认设置 |
| `loginshield/uninstall.sh` | 停服务、撤链、删文件、清 dbus |
| `loginshield/scripts/loginshield-core.sh` | 公共库：IP/CIDR、封禁表、iptables、锁、日志 |
| `loginshield/scripts/loginshield-daemon.sh` | 日志轮询、正则解析、封禁判定、reaper |
| `loginshield/scripts/loginshield_config.sh` | 网页后端、perp 服务生成、CLI、诊断 |
| `loginshield/webs/Module_loginshield.asp` | 页面 |
| `loginshield/version` `.` `loginshield/.valid` | 版本号 / 平台白名单 |

## 2. 调用约定

### 2.1 init.d 钩子

```sh
/koolshare/init.d/S99loginshield.sh -> /koolshare/scripts/loginshield_config.sh   # start / boot_up
/koolshare/init.d/N99loginshield.sh -> /koolshare/scripts/loginshield_config.sh   # start_nat
```

| 参数 | 触发 | 行为 |
| --- | --- | --- |
| `start` / `boot_up` | wan-start（开机 / 重拨） | 守护进程已在跑则跳过，否则启动 |
| `start_nat` | nat-start（防火墙重启） | 重建链 + 按 DB 补规则；daemon 不在则拉起 |
| `stop` | wan-start stop | `stop_service 0`（保留封禁表） |
| `restart` | 手动 | 停止后重新启动 |

### 2.2 网页后端

入口按第一参数分流：纯数字 → 软件中心 httpdb 请求；否则按 CLI 处理。

```text
POST /_api/  {"id":<n>, "method":"loginshield_config.sh", "params":[<cmd>]}
GET  /_api/loginshield_          → 读全部 loginshield_* dbus 键
GET  /_temp/loginshield_log.txt  → 日志弹窗内容（以 LOGINSHIELD_LOG_END_9F3C 结束）
```

| 命令 | 说明 |
| --- | --- |
| `status` | `状态|守护|封禁数|失败数|累计封禁|链|丢包|版本|enable` |
| `banlist` | 当前封禁列表 |
| `loginlog` | 登录记录；单个参数 `jail,result,关键字,条数`（逗号分隔，空关键字用连续逗号） |
| `clear_logins` | 清空登录记录（走日志弹窗流程） |
| `web_submit` | 保存设置并重启守护进程 |
| `restart` | 重启服务并回显过程 |
| `disable` | 关闭防护并撤链 |
| `ban` / `unban` / `flush` | 手动封禁 / 解封 / 清空 |
| `log` / `diag` | 生成诊断报告（过滤掉结束标记本身的行） |
| `version` | `v<版本>`，取自 dbus `loginshield_version` |

## 3. dbus 键

| 键 | 默认 | 范围 / 说明 |
| --- | --- | --- |
| `loginshield_enable` | `0` | 总开关 |
| `loginshield_ssh` | `1` | 监控 SSH 登录失败 |
| `loginshield_web` | `1` | 监控 Web / App 登录失败 |
| `loginshield_loginlog` | `1` | 记录 SSH / Web 认证成功与失败（登录记录） |
| `loginshield_maxretry` | `5` | 1–100 |
| `loginshield_findtime` | `600` | 30–86400 秒 |
| `loginshield_bantime` | `600` | 30–2592000 秒 |
| `loginshield_increment` | `1` | 累进封禁开关 |
| `loginshield_maxbantime` | `86400` | 60–31536000 秒 |
| `loginshield_ignore_lan` | `1` | 放行内网 / 本机 / CGNAT |
| `loginshield_whitelist` | 空 | 额外白名单，空格 / 逗号 / 换行分隔 |
| `loginshield_maxbans` | `1000` | 封禁表上限 |
| `loginshield_persist` | `1` | 固化封禁：路由或插件重启后仍生效 |
| `loginshield_version` | 版本 | 由 install.sh 写入 |

所有数字字段在 `apply_web_fields` 里限幅，布尔字段归一化为 `0/1`。

## 4. 状态文件

| 路径 | 作用 |
| --- | --- |
| `/koolshare/configs/loginshield/bans.db` | 持久化封禁表 |
| `/koolshare/configs/loginshield/history.db` | 每 IP 历史封禁次数 |
| `/var/run/loginshield/bans.db` | 运行态权威封禁表 |
| `/var/run/loginshield/fail.db` | 滑动窗口失败计数 |
| `/var/run/loginshield/logins.db` | 登录记录（成功 / 失败，最近 2000 条） |
| `/var/run/loginshield/events.log` | 最近封禁 / 解封事件 |
| `/var/run/loginshield/loginshield.log` | 运行日志（>256KB 轮转） |
| `/var/run/loginshield/daemon.pid` | 守护进程 pid |
| `/tmp/upload/loginshield_log.txt` | 网页弹窗 / 诊断报告 |

## 5. 日志解析

集中改 `loginshield-daemon.sh` 的 `ls_process_line`：

| 来源 | 日志样例 | 处理 |
| --- | --- | --- |
| dropbear 密码失败 | `Bad password attempt for 'root' from 1.2.3.4:50000` | +1 |
| dropbear 公钥失败 | `Bad public key attempt ... from 1.2.3.4:50000` | +1 |
| dropbear 用户不存在 | `Exit before auth from <1.2.3.4:50000>: Max auth tries reached` | 每会话 +1 |
| dropbear 登录成功 | `Pubkey auth succeeded for 'jiajia' with key ... from 1.2.3.4:50000` | 记入登录记录 |
| httpd 登录失败 | `HTTPD: [LOGIN][http][Web] fail (1.2.3.4)` | +1 |
| httpd 验证码错误 | `HTTPD: [LOGIN][https][Web] captcha error (1.2.3.4)` | +1 |
| httpd 登录成功 | `HTTPD: [LOGIN][https][Web] success (1.2.3.4)` | 记入登录记录 |
| httpd 登录锁定 | `httpd login lock: Detect abnormal logins ... from 1.2.3.4` | +1（只计统计） |

> 华硕官改固件的 SSH 是 **dropbear**，日志格式与 OpenSSH / `/var/log/auth.log` 完全不同。
> 解析层只负责「提取地址 / 用户名 / 结果 + 调用
> `ls_handle_auth <ip> <jail> <result> <user> <reason>`」，不要在解析层写状态。

`ls_handle_auth` 内部：

1. 规范化地址（`ls_ip_norm`），非法地址直接丢弃；
2. `ls_record_login` 写 `/var/run/loginshield/logins.db`（受 `loginshield_loginlog` 控制）；
3. 只有 `fail` 且对应 ssh/web 防护开启时才调用 `ls_handle_failure` 进入阈值判定。

因此「记录」与「防护」解耦：只开 SSH 防护时，关闭的 Web 防护不会吞掉 Web 登录记录
（前提是固件确实写了对应 syslog 行）。

## 6. 防火墙

```text
INPUT（第 1 条）
  └─ -j LOGINSHIELD
        ├─ -s 203.0.113.10 -j DROP
        └─ -s 2001:db8::10 -j DROP      (ip6tables 独立链)
```

- 跳转必须插在 `INPUT` 最前面，先于 `ESTABLISHED` 放行；
- 白名单在用户态判断，**不**在链里加 `ACCEPT`（会绕过后续规则）；
- 运行中每 30 秒比对 DB 条数与链内规则数，不一致则全量重建（自愈）；
- `N99` → `start_nat` 负责防火墙重启后的补规则。

## 7. 并发与锁

- 文件锁 `/var/run/loginshield/lock`，优先 `flock -n`，没有 flock 时退回 `mkdir` 锁；
- 失败处理、手动封禁/解封、清空、到期解封、`start_nat`、停止撤链都要先拿锁；
- `status` / `banlist` / `diag` 只读，不加锁；
- **禁止嵌套加锁**：库函数内部不再调用 `ls_lock`。

## 8. 命令行

```sh
sh /koolshare/scripts/loginshield_config.sh status
sh /koolshare/scripts/loginshield_config.sh banlist
sh /koolshare/scripts/loginshield_config.sh ban 203.0.113.10
sh /koolshare/scripts/loginshield_config.sh unban 203.0.113.10
sh /koolshare/scripts/loginshield_config.sh flush
sh /koolshare/scripts/loginshield_config.sh diag
sh /koolshare/scripts/loginshield_config.sh start | stop | restart
```

## 9. 真机验证要点

```sh
# 注入一条假失败日志，观察封禁
logger -t dropbear "Bad password attempt for 'root' from 203.0.113.10:50000"
sleep 2
iptables -S LOGINSHIELD

# 防火墙自愈
iptables -F LOGINSHIELD
sleep 35
iptables -S LOGINSHIELD

# 卸载后应全部清理
ls /koolshare/init.d | grep loginshield
dbus list loginshield_ | head
```

已验证（GT-AC5300 / hnd / 386_51529_koolcenter）：53 项核心断言通过；离线安装、
启停、perp 自动拉起、防火墙重启补规则、冷启动从持久化表恢复、卸载清理均通过。

## 10. 维护提示

- 新增日志源：只加 `ls_process_line` 的 case；
- 新增设置项：`ls_load_config`、`apply_web_fields`、ASP 表单、`install.sh` 默认值、
  `uninstall.sh` 清理列表同步；
- 改防火墙动作：集中在 `ls_fw_*`，不要散落到调用方。

## 按钮语义

页面上的「开启 / 重启 / 关闭」与 IPTV Proxy 插件使用同一套实现（规范见
[SPEC.md](SPEC.md) 第 7 节）：

- 未开启只显示「开启」；已开启显示「重启」与「关闭」；不再有单独的「保存设置」按钮，
  因为开启与重启都会把当前表单一起提交；
- `submit(flag)`：`1` 开启、`2` 重启、`0` 关闭；
- 后端 `do_web_submit` 必须先把原始 `loginshield_enable` 存进局部变量再归一化，
  否则 `set_bool` 会把 `2` 判成「关」，重启分支不会执行；
- 状态轮询（`check_status`）用后端返回的实测 enable 校正按钮。
   182
(shown up to 2000 lines; use startLine/endLine to page)

## 网页动作的响应顺序（重要）

所有会改动运行状态的命令（`web_submit` / `restart` / `disable` / `ban` / `unban` / `flush`）
都必须按下面的顺序执行，否则页面会出现「点了按钮没反应」或「弹窗一闪就关」：

```text
ui_reset      清空 /tmp/upload/loginshield_log.txt
http_response 立刻把请求 id 回给 httpdb —— 页面收到后马上弹出日志窗口
...           真正干活（启停可能要好几秒）
ui_end        写结束标记 LOGINSHIELD_LOG_END_9F3C —— 页面据此收尾并自动关闭
```

两条反例（历史上都出现过）：

- **先干活再回执**：按钮点下去，页面要等整个启停跑完才收到响应，弹窗迟迟不出现，
  看起来像点了没反应。
- **先回执、后清空**：页面可能在清空之前就轮询到上一次残留的日志内容，里面已经带着
  结束标记，弹窗会立刻被判定为「已完成」并自动关闭。

`status` / `banlist` / `version` / `log` 这类只读或直接生成内容的命令不受此约束，
但 `log` 同样要「先清空、再回执」。
   206
(shown up to 2000 lines; use startLine/endLine to page)

## 页面交互约定

### 说明文字用点击式弹窗（与其它插件统一）

设置项说明沿用固件原生的 `helpcontent[99]` + `openHint()` 点击弹窗，
与 `iptvbridge` / `iptvproxy` 两个插件的呈现方式**完全一致**：

- 表头统一写「<插件名> - 设置（点击标签文字查看该项说明）」；
- `build_hint_links()` 把每个标签包成 `<a class="hintstyle" onClick="openHint(99,n)">`；
- 不要改成悬停气泡：三个插件这一块必须一致。

标签旁边只保留必要的数量单位（`次` / `秒` / `条`），解释性文字全部放进 `helpcontent`。

### 顶部说明条

保持固件标准的 `.SimpleNote` 结构（说明文字 + `<span><a class="ks_btn">` 按钮），
不改成弹性布局。文案要短，长文案会把「诊断日志」按钮挤到下一行：

> LoginShield：监控 SSH / Web 登录，自动封禁攻击

### 日志弹窗的「读取日志中...」

`get_log()` 在弹窗一出现时就把 textarea 置为 `读取日志中...`，之后每 500ms 轮询
`/_temp/loginshield_log.txt`：

- 有内容但还没看到结束标记 → 显示已到达的部分；
- 完全没内容 → 继续显示 `读取日志中...`；
- 看到 `LOGINSHIELD_LOG_END_9F3C` → 显示全文并弹出自动关闭按钮。

不能一上来就清空 textarea：清空到首份内容到达之间的空窗里用户只看到空白框，
分不清是在读取还是卡死了。

### 封禁列表

- **自动轮询**：`refresh_bans()` 每 10 秒拉一次 `banlist`，页面上不提供「刷新」按钮；
  弹窗关闭（`hideALLoadingBar`）后也会立即刷一次，所以手动封禁/解封的结果能马上看到；
- **高度由内容行数决定**，不设固定高度、不做内部滚动；
- **统一列表样式**：封禁列表与登录记录共用 `.ls_list_table`（边框、行高、省略号、
  列宽规则一致），内容与列标题字号为 `13px`，比页面正文（`14px`）小 1px；
- **不加边框**：表格 `border="0"` 还不够，固件 `form_style.css` 给
  `.FormTable thead th / td` 写了 `border: 1px solid #222`，必须用
  `.ls_list_table th, .ls_list_table td { border: 0 none !important; }` 压掉；
- `colgroup` 按比例固定六列宽度，长文本 `text-overflow: ellipsis` 省略；
- IP 列允许 `word-break: break-all`，IPv6 长地址不会撑破单元格。

### 登录记录列表

- 与封禁列表同样每 10 秒轮询 `loginlog`，筛选条件变化时立即重新拉取并重置计时器；
- 筛选栏：来源（全部 / SSH / Web）、结果（全部 / 仅成功 / 仅失败）、关键字
  （IP 或用户名，回车或「筛选」生效）、条数（50 / 100 / 200）；
- 后端 `do_loginlog` 输出单行 `时间|来源|结果|IP|用户名|详情;`，前端按 `;` / `|` 拆分并用
  `esc()` 输出；关键字在前后端都限制为 `[0-9A-Za-z.:_@-]`；
- 网页把筛选条件打包成**一个** `params` 串 `jail,result,关键字,条数` 传给后端：
  httpdb 把 params 拼进 shell 命令行，空字符串参数会被吞掉并导致后续参数错位；
- 结果列用颜色区分（成功绿 / 失败红），详情把 `password` / `pubkey` / `maxauth` /
  `captcha` / `lock` / `web` / `app` 映射成中文；
- 「清空记录」走 `clear_logins`（与封禁动作相同的「先回执、再清空、最后写结束标记」流程），
  弹窗关闭后自动刷新列表。

### 白名单输入框

固定 `10` 行高度（`height: 168px`），保留 `resize: vertical` 让用户可以手动拉大。

### 持久化路径

封禁表落在 `/koolshare/configs/loginshield/bans.db`（**不是** `/koolshare` 根目录），
历史表在同目录的 `history.db`。
