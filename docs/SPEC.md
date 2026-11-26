# koolcenter 软件中心插件规范（本仓库遵循版）

本文是本仓库三个插件（`iptvbridge` / `loginshield` / `iptvproxy`）共同遵守的
**打包与目录规范**。规范条文来自软件中心安装器自身的硬性校验，而不是约定俗成：

- 离线安装器：固件内 `/koolshare/scripts/ks_tar_install.sh`
- 在线安装器：固件内 `/koolshare/scripts/ks_app_install.sh`
- 上游参考实现：<https://github.com/koolshare/rogsoft>（`softcenter/build_base.sh`、
  `softcenter/gen_install.py`、各插件目录）

凡是下面标注「**强制**」的条目，违反后软件中心会直接拒绝安装或让插件从列表中消失。

## 1. 仓库目录结构（强制）

```text
koolcenter_<module>/
├── config.json.js          # 软件中心索引描述（强制）
├── version                 # 第 1 行版本号、第 2 行 md5（强制，上游 build_base.sh 产物）
├── build.py                # 打包脚本，生成 <module>.tar.gz 并回写 md5
├── Changelog.txt
├── README.md
├── LICENSE
├── docs/                   # 开发文档（本目录）
└── <module>/               # 插件本体，安装时整体落到 /koolshare
    ├── install.sh          # 强制，离线安装器按文件名定位插件
    ├── uninstall.sh        # 强制，软件中心卸载时调用
    ├── version             # 强制，插件内版本号（与 config.json.js 一致）
    ├── .valid              # 强制，平台白名单
    ├── scripts/            # 强制，离线安装器校验该目录存在
    ├── webs/
    │   └── Module_<module>.asp   # 强制，离线安装器校验该文件存在
    └── res/
        └── icon-<module>.png     # 强制，软件中心列表图标
```

> 注意：插件本体目录名 **必须** 等于 `config.json.js` 的 `module` 字段，也等于
> `<module>.tar.gz` 去掉后缀的名字。离线安装器先按压缩包名前缀找 `install.sh`，
> 找不到才退化为「`find /tmp -name install.sh`」，一旦包里出现第二个
> `install.sh` 就会判定安装包异常。

## 2. config.json.js（强制字段）

上游 `build_base.sh` 生成的字段集合，软件中心索引（`gen_install.py`）逐项读取：

| 字段 | 说明 | 校验方式 |
| --- | --- | --- |
| `version` | 插件版本号 | 与 `<module>/version` 必须一致 |
| `md5` | `<module>.tar.gz` 的 md5 | 在线安装前比对下载文件 |
| `home_url` | 插件页面入口 | 必须是 `Module_<module>.asp` |
| `title` | 软件中心显示名 | 显示用 |
| `description` | 列表描述 | 显示用 |
| `tags` | 分类标签 | **空格分隔**，见下 |
| `author` | 作者 | 显示用 |
| `link` | 项目地址 | 显示用 |
| `changelog` | 本次更新摘要 | 显示用 |
| `build_date` | 构建时间 | 显示用 |

`module` 字段是本仓库额外保留的：`build.py` 靠它定位插件目录。

### 2.1 tags 必须用空格分隔

软件中心前端的拆分函数是：

```js
function Dg(e){ return e ? String(e).split(" ").map(n => n.trim()).filter(Boolean) : [] }
```

用逗号（`安全,SSH`）会得到一个名为 `安全,SSH` 的单一标签，分类页里找不到对应栏目。
正确写法是 `"安全 SSH 防火墙"`。

## 3. version 文件（强制）

两个位置都要有：

- `<module>/version`：打包进插件，`install.sh` 从这里读版本号写入 dbus；
- 仓库根 `version`：第 1 行版本号、第 2 行 md5，供软件中心索引读取。

**结尾必须有换行**。`install.sh` 不允许再写「读不到就用硬编码兜底」的逻辑：
版本号只有一个来源（`config.json.js` → `<module>/version`），读不到说明安装包
不完整，应当直接 `exit 1`。

## 4. .valid（强制）

每行一个平台串，合法值只有：

```text
hnd     # 博通 HND/axhnd 系列，如 GT-AC5300 / RT-AX88U
mtk     # 联发科，如 TX-AX6000 / TUF-AX4200Q
qca     # 高通，如 RT-AX89X
ipq32   # 如 ZenWiFi_BD4
ipq64   # 如 TUF_6500
```

离线安装器按机型映射出平台串，再 `grep -E <平台串> .valid`：

```sh
local PLATFORM=$(grep -E $VALID_STRING ${SCRIPT_AB_DIR}/.valid)
if [ -f "${SCRIPT_AB_DIR}/.valid" -a -n "${PLATFORM}" ]; then
    continue
else
    echo_date "你上传的离线安装包不是ASUS ${VALID_STRING}平台的离线包！！！"
    exit_tar_install 1
fi
```

文件结尾缺少换行时，最后一行仍能被 `grep` 匹配，但会让 `grep -c` 计数、
以及后续脚本里的 `while read` 丢行，因此统一保留结尾换行。

## 5. install.sh（强制）

```sh
#!/bin/sh
source /koolshare/scripts/base.sh      # 强制：提供 echo_date / dbus 环境
```

必须做到：

1. **落文件**：`scripts/*.sh` → `/koolshare/scripts/`，`webs/Module_<module>.asp` →
   `/koolshare/webs/`，`res/icon-<module>.png` → `/koolshare/res/`，
   `uninstall.sh` → `/koolshare/scripts/uninstall_<module>.sh`；
2. **写 dbus 元数据**（软件中心列表靠这 5 个键渲染）：

   ```sh
   dbus set softcenter_module_<module>_install=1
   dbus set softcenter_module_<module>_name=<module>
   dbus set softcenter_module_<module>_title=<显示名>
   dbus set softcenter_module_<module>_version=<版本号>
   dbus set softcenter_module_<module>_description=<描述>
   dbus set <module>_version=<版本号>
   ```

3. **装 init.d 钩子**：`S99<module>.sh`（wan-start）与 `N99<module>.sh`（nat-start），
   通行为 `ln -sf /koolshare/scripts/<module>_config.sh /koolshare/init.d/S99<module>.sh`；
4. **升级保留旧设置**：默认值只在键不存在时写入（`[ -z "$(dbus get k)" ] && dbus set ...`）；
5. **以 `exit 0` 结束**，非 0 会被安装器判定安装失败并回滚插件记录。

**禁止**在 `install.sh` 里出现 `detect_package` / `ks_tar_install` 字样：离线安装器会
把它们当作「篡改软件中心脚本」的恶意特征直接拒绝安装。

## 6. uninstall.sh（强制）

- 先停服务（调用插件自己的 `config.sh stop`），再删文件；
- 必须清理 **两类** dbus 键，否则重装后页面读到残留配置：

  ```sh
  dbus remove <module>_<每个设置项>
  dbus remove softcenter_module_<module>_{install,version,name,title,description,md5}
  ```

- 必须清理 `/koolshare/init.d/{S99,N99}<module>.sh`、`/koolshare/webs/Module_<module>.asp`、
  `/koolshare/res/icon-<module>.png`、运行态目录与日志；
- 退出码 0 表示卸载成功。

## 7. 页面按钮语义（三个插件统一）

三个插件的「开启 / 重启 / 关闭」使用**同一套**实现（以 IPTV Proxy 为基准）：

```text
未开启 → 只显示「开启」
已开启 → 显示「重启」与「关闭」
```

```html
<input type="hidden" id="<module>_enable" value="">
<input class="button_gen" id="<module>_apply_1" type="button" style="display:none;" onClick="save(1)" value="开启">
<input class="button_gen" id="<module>_apply_2" type="button" style="display:none;" onClick="save(2)" value="重启">
<input class="button_gen" id="<module>_apply_0" type="button" style="display:none;" onClick="save(0)" value="关闭">
```

后端 `web_submit` 的 `enable` 语义统一为：

| 值 | 含义 | 后端行为 |
| --- | --- | --- |
| `1` | 开启 | 保存设置 → 启动服务 |
| `2` | 重启 | 保存设置 → 停掉再启动 |
| `0` | 关闭 | 保存设置 → 停止服务并回收资源 |

两条必须遵守的细节：

1. **前端先归一化**：`save(flag)` 里 `flag` 为 0 时写成 `"0"`，其余写成 `String(flag)`；
   提交成功后用返回的 `id` 判断（`response.result == id`）再回显日志。
2. **后端先取原始值**：不少插件会把布尔项归一化成 `0/1`（如 loginshield 的 `set_bool`），
   `2` 会被判成「关」。必须先把原始 `enable` 存到局部变量，再决定走开启 / 重启 / 关闭。
3. **先回执、再干活**：`web_submit` 里必须
   `ui_reset`（清空日志文件）→ `http_response`（立刻回执）→ 执行启停 → 写结束标记。
   页面拿到回执就打开日志弹窗，再轮询到结束标记才收尾。
   - 若先干活再回执，按钮点下去要等整个启停跑完才弹窗，看起来像「点了没反应」；
   - 若 `ui_reset` 放在回执之后，页面可能读到上一次残留的日志，里面已带结束标记，
     弹窗会立刻被判定完成并自动关闭。

状态轮询（`check_status`）里若后端实测状态与页面记住的开关不一致，应以实测为准同步按钮，
避免出现「按钮显示关闭但服务其实还在」。

## 8. webs/Module_<module>.asp（强制）

页面是软件中心的 iframe 目标，必须：

```html
<title>软件中心 - <插件显示名></title>
<link rel="shortcut icon" href="/res/icon-<module>.png" />
<link rel="icon" href="/res/icon-<module>.png" />
...
<body id="app" skin='<% nvram_get("sc_skin"); %>' onload="init();">
```

- `skin=` 属性决定安装器走「新皮肤」还是「老皮肤 sed 替换」分支；
- `menu_hook` 负责把页面挂到软件中心左侧菜单；
- 数据接口统一用 `/_api/<module>_*`（读 dbus）与 `/_api/` + `{"method":"<module>_config.sh"}`
  （调用后端），日志回传走 `/_temp/<module>_log.txt`。

## 9. build.py（强制产物）

打包必须满足：

1. `<module>/version` 写入当前版本号并带换行；
2. `tar -zcf <module>.tar.gz <module>`，**顶层目录只能是 `<module>/`**；
3. 计算 tar.gz 的 md5 回写 `config.json.js`；
4. 生成仓库根 `version`（版本号 + md5 两行）。

打包必须排除 `.git`、`.DS_Store`、`__pycache__`、`*.pyc`、`*~` 等垃圾文件。

本仓库三个插件的 `build.py` 是同一份实现，仅从各自 `config.json.js` 读参数。

## 10. 自检清单

提交前逐条核对：

```text
[ ] config.json.js 字段齐全，tags 用空格分隔，home_url = Module_<module>.asp
[ ] <module>/version 与 config.json.js 版本一致，且带换行
[ ] 仓库根 version 存在（两行：版本号 / md5）
[ ] .valid 只含合法平台串，hnd 在列，带结尾换行
[ ] install.sh：source base.sh、写 5 个 dbus 元数据、装 S99+N99、exit 0
[ ] uninstall.sh：停服务、删文件、清 <module>_* 与 softcenter_module_<module>_*
[ ] webs/Module_<module>.asp：title、icon、skin=、menu_hook
[ ] tar 顶层目录只有 <module>/，无构建垃圾
[ ] config.json.js 的 md5 与 <module>.tar.gz 实际 md5 一致
```

真机验证（GT-AC5300 / hnd / 386_51529_koolcenter）：

```sh
# 离线安装：把包放到 /tmp/upload，再触发安装器
dbus set soft_name=<module>.tar.gz
sh /koolshare/scripts/ks_tar_install.sh
```
