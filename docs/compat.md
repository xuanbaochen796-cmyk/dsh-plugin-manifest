# 版本兼容性审查 · 20 个核心插件 × DSH 宿主

> **历史基线**：本页写于 2026-12-06，当时核心清单是 **20 包／32 挂载 id**（`dsh-boot-suite` 还在核心）。
> 2026-12-07 起核心为 **19 包／31 id**，boot-suite 改为低风险可选件（源码未审计）；该口径沿用至 2026-12-15。本页 0.2.x 数字按当时实测保留，不改写；2026-12-16 的更新见下。
>
> **2026-12-16 追加**：在独立测试 profile `0.3.0-rc.2` 上，先按当时清单默认安装 19 包（含 `@copylee/dsh-computer-use`）／31 id，BootProbe OK；再加 `dsh-boot-suite`、`dsh-purge-community` 两个可选件后全量 21 包／37 id，`-IncludeOptional -BootProbe` 仍 OK。之后 `@copylee/dsh-computer-use` 移入可选件，**当时**归类为核心 18 包／30 id、可选 3 条／7 id，已验证的是同一组 21 包；归类后未单独重装或重跑纯核心 18 包。`0.3.0-rc.3` 同日实测不兼容并已回退，见下表。下方 0.2.x 矩阵按当时实测保留。
>
> **2026-12-22 追加（现行实测，现有安装集合的孪生验收）**：本机已运行 DSH 桌面版 `0.3.0-rc.4`。当前核心清单 **19 包／31 id（29 启用＋2 停用）**：新增 `dsh-skydive@0.3.0`（`cua-flow`），`dsh-ops` 已升 `0.5.11`，`dsh-purge-community` 已升 `1.8.21`。桌面 profile 已装 21 个第三方包：核心 19＋可选 `dsh-boot-suite@2.16.20`、`dsh-purge-community@1.8.21`；可选 `@copylee/dsh-computer-use` 未装。同日真实运行 `verify.ps1 -Profile desktop -TwinProfile -BootProbe -OptionalName @('dsh-boot-suite','dsh-purge-community')`：**`RESULT: OK`**，manifest 21 包／37 id，missing／extra／drift 均 0，挂载检查通过，boot `ready`、存活与 HTTP 通过，activation 0、import failures 0、unresolved bundles 0；另有 6 条非阻断 patch 警告。此结果来自现有 desktop 的孪生 profile（复制配置，`node_modules` junction 复用已装包，`finally` 已清理），**不是全新安装或干净环境复现**，也不是安全审计；`host-compat.ps1` 已列 rc.4 verified，[`configs/install-snapshot.baseline.json`](../configs/install-snapshot.baseline.json) 已更新为这 21 个精确版本，历史 rc.2 组件归档至 [`install-snapshot.baseline-2026-12-16.json`](../configs/install-snapshot.baseline-2026-12-16.json)。

> 审查日期 **2026-12-06**｜对象＝[`plugin-manifest/plugins.json`](../plugin-manifest/plugins.json) 里的 20 个核心包｜可选件 `dsh-purge-community` 不在本次审查范围（见 [`optional/purge/README.md`](../optional/purge/README.md)）。
> 依据＝两次真机实测（0.2.2-rc.5 与 0.2.3-alpha.4）＋ 各包 manifest 的 `engines.dsh` ＋ 宿主 npm 包 `exports` 键对比。

---

## 0 · 结论速览

| 宿主版本 | 安装 | 挂载 id | 运行期加载 | 结论 |
|---|---|---|---|---|
| **0.2.2-rc.5** | 20 / 20 一次过 | 32 / 32 | `activation : 0` | 当时基线（2026-12-06），全部可用 |
| **0.2.3-alpha.4** | 19 装上 ＋ 1 被门禁（`dsh-ops`） | 32 / 32（豁免后） | `activation : 1`（`dsh-better-sidebar`） | 单点破坏：一个要豁免、一个运行期崩 |
| **0.3.0-rc.2** | 先默认 19 / 19（当时核心含 copylee），加 2 个可选件后全量 21 / 21（现行归类：核心 18 + 可选 3） | 先 31 / 31，全量 37 / 37（现行归类：核心 30 + 可选 7） | 通过（2026-12-16 实测；BootProbe ready，全量 5 条旧 redteam-* patch 警告不阻断） | 已列为 verified；未单独重跑纯核心 18 包 |
| **0.3.0-rc.4** | 现有 desktop 已装 21 包（核心 19＋已装可选 2）；本仓未重跑安装器，但已通过 `-TwinProfile -BootProbe` 对已装集合验收（复用 `node_modules`，不是全新安装） | manifest 21 包／37 id，核心 31 id 清单已更新；missing／extra／drift 均 0，挂载检查通过 | 真实启动 `ready`／stable／alive／HTTP OK，activation 0、import failures 0、unresolved bundles 0；6 条非阻断 patch 警告（5 条 redteam-*／1 条未装 copylee） | **已列为 verified（desktop 已装集合的孪生验收）**；未证明干净 profile 的全新安装可复现，安全结论不因此上调 |
| **0.3.0-rc.3** | 门禁会拦：`dsh-ops@0.5.8` 的 `engines.dsh` 不含 rc.3 | — | 运行 rc.3 时 profile hoist `schemastery@3.18.5`，低于 better-sidebar@0.35.1／univer-office@0.8.0／rewind-plugin@0.28.0 的 `>=3.20` 要求 | **不兼容，2026-12-16 已回退 rc.2**；等上游适配，勿用 `-AllowIncompatibleHost` 硬升 |
| 除上列外的 0.3.x、0.2.1 及更早 | — | — | — | 未测，勿假设可用 |

一句话：**0.2.3-alpha.4 相对 0.2.2-rc.5 只删了五处 host subpath export（`dsh-session/surface`、`dsh-session/fork`、`dsh-session/locale/*.json`、`dsh-llm/brand`、`dsh-tools/presentation`）**，20 个包里只有 `dsh-better-sidebar` 真踩中；`dsh-ops` 是被版本门禁拦下，不是崩溃。

---

## 1 · 两次实测（带日期）

两次都用本仓同一套脚本：`plugin-manifest/install.ps1`（装 20 包）与 `plugin-manifest/verify.ps1`（验 id；`-BootProbe` 才验运行期）。

### 1.1 · 2026-12-06 21:51 · 宿主 0.2.3-alpha.4（启动器安装版）

| 项 | 值 |
|---|---|
| 实例目录 | `%USERPROFILE%\.dsh-win\versions\0.2.3-alpha.4\`（CLI＝同目录 `dsh.cmd`，280 B，指向 `node_modules\@deepseek-ai\dsh\lib\bin.js`） |
| profile | `%USERPROFILE%\.dsh\profiles\0.2.3-alpha.4`（安装前为空，只有 `dsh-base` + `dsh-web-app` 两个 bundle） |
| 回退点 | `%USERPROFILE%\.dsh\profiles\.backup-0.2.3-alpha.4-20261206-215136\`（4 文件 / 565 B） |

**① 安装：19 装 1 拦**

```powershell
plugin-manifest/install.ps1 -Profile 0.2.3-alpha.4 -DshCli %USERPROFILE%\.dsh-win\versions\0.2.3-alpha.4\dsh.cmd
# requested : 20 / failed : 1
# Plugin dsh-ops@0.5.7 is incompatible with dsh 0.2.3-alpha.4:
#   requirements {"engines.dsh":">=0.2.2-rc.1 <0.2.3-0 || 0.2.3-alpha.2"}
```

`dsh-ops` 0.5.7 的声明只到 `0.2.3-alpha.2`，alpha.4 不在范围内；npm 上无更新版（0.5.1–0.5.7 范围相同或更窄）。按宿主提示做精确豁免后装入：

```powershell
dsh plugin --profile 0.2.3-alpha.4 allow-version dsh-ops@0.5.7 --dsh-version 0.2.3-alpha.4 --accept-risk
# allowed dsh-ops@0.5.7 for DSH 0.2.3-alpha.4
```

**② 静态验收：假绿**

```powershell
plugin-manifest/verify.ps1 -Profile 0.2.3-alpha.4 -DshCli <同一 dsh.cmd>
# ids          : 32  (each exactly 1)
# packages listed : 20 (expected 20)
# incompatible : 0
# RESULT: OK        # ← 但运行期其实有一个包 import 失败
```

因为 `dsh --dump-config` 只列 id、**不 import 插件**，`exports` 收窄这类问题在这里永远看不见。

**③ 启动探针：捕获真实故障**

```powershell
plugin-manifest/verify.ps1 -Profile 0.2.3-alpha.4 -DshCli <同一 dsh.cmd> -BootProbe
# boot probe : ready
# activation : 1  (expected 0)
# dsh: warning: 1 entry did not activate
# better-sidebar (dsh-better-sidebar): failed to import:
#   Error [ERR_PACKAGE_PATH_NOT_EXPORTED]: Package subpath './surface' is not defined by "exports" in
#   ...\@deepseek-ai\dsh-session\package.json
#   imported from ...\dsh-better-sidebar\lib\index.js
# RESULT: FAIL
```

**④ 网页端表现**：宿主能起、`dsh web` 正常，首屏是 `dsh-boot-suite` 的第 4 幕「需要访问许可」五步授权动画（右上角 `SKIP` 可跳过，本仓把它当插件行为，不是故障）；跳过后侧边栏、工作区列表、cost-meter、鲸鱼挂件都正常，**只是少了 better-sidebar 的折叠侧栏**。

**⑤ 收尾**：2026-12-06 **22:14** 清理该实例（`versions\0.2.3-alpha.4` 共 32,238 文件 / 510,397,646 B；`.backup-…-215136` 4 文件 / 565 B）。backup 进了回收站，实例目录被系统静默永久删除——细节见工作区 `log/2026-12/12-06.md`。

### 1.2 · 2026-12-06 22:42 · 宿主 0.2.2-rc.5（启动器安装版，当时基线）

| 项 | 值 |
|---|---|
| 实例目录 | `%USERPROFILE%\.dsh-win\versions\0.2.2-rc.5\`（`dsh.cmd` 280 B） |
| profile | `%USERPROFILE%\.dsh\profiles\0.2.2-rc.5`（安装前 `dependencies: {}`） |
| 回退点 | `%USERPROFILE%\.dsh\profiles\.backup-0.2.2-rc.5-20261206-224207\` |

```powershell
plugin-manifest/install.ps1 -Profile 0.2.2-rc.5 -DshCli %USERPROFILE%\.dsh-win\versions\0.2.2-rc.5\dsh.cmd
# requested : 20 / failed : none / RC=0        ← 一次过，dsh-ops 无需豁免

plugin-manifest/verify.ps1 -Profile 0.2.2-rc.5 -DshCli <同一 dsh.cmd> -BootProbe
# ids          : 32  (each exactly 1)
# packages listed : 20 (expected 20)
# incompatible : 0
# ids off-spec : 0
# boot probe   : ready
# activation   : 0  (expected 0)
# RESULT: OK / RC=0
```

实际装上的关键版本：`dsh-better-sidebar ^0.33.0`、`dsh-context ^0.90.1`、`dsh-cost-meter ^1.9.104`、`dsh-free-search ^0.9.99`、`dsh-status-rotator ^0.38.0`、`dsh-mnemon ^0.5.60`、`dsh-ops ^0.5.7`、`dshmarket ^1.86.1`（见 profile `package.json`，共 20 条依赖）。

起服务复核：`--host 127.0.0.1 --port 14950 --no-open` 日志打出 `dsh web: http://127.0.0.1:14950/?token=…`、`[dsh-cost-meter] 已加载`、`[chat-wallpaper] host ready`；用 `curl` 直接访问根路径或带 `?token=` 都返回 **401** `dsh web authentication required; reopen the URL printed by dsh web`——这是 web 端把 token 绑在浏览器 cookie 上的行为，不是安装问题。进程结束后残留进程 0。

---

## 2 · 兼容性矩阵（20 包）

`engines.dsh` 取自各包 npm manifest；「实测」两列来自 §1 的两次真机运行（不是推断）。

| # | 包 | 实测版本 | `engines.dsh` 声明 | rc.5 | alpha.4 | 备注 |
|---|---|---|---|---|---|---|
| 1 | `dsh-whale-widget` | 0.4.2 | 无 engines | ✅ | ✅ | 纯前端挂件 |
| 2 | `dshmarket` | 1.86.1 | 无 `engines.dsh`；peer `@deepseek-ai/dsh-settings` 上限 `^0.2.2-rc.1` | ✅ | ✅ | peer 上限早于 alpha.4，实测未被拦 |
| 3 | `dsh-better-sidebar` | 0.33.0（alpha.4 试 0.34.0-alpha.3） | `>=0.2.2-rc.3 <0.3.0` | ✅ | ❌ | 声明允许，但运行期 import 崩，见 §3 |
| 4 | `dsh-context` | 0.90.1 | `>=0.2.0-rc.2 \|\| >=0.2.1-rc.2 \|\| >=0.2.2-rc.1 \|\| >=0.2.3-alpha.3` | ✅ | ✅ | `compatibility.dshReleases` 明列 alpha.3+ 兼容 |
| 5 | `dsh-prompt-enhance` | 0.3.5 | `>=0.1.1-rc.2 <0.3.0` | ✅ | ✅ | 区间最宽 |
| 6 | `billion-context` | 0.1.218 | 无 `engines.dsh`（node >=20） | ✅ | ✅ | 上下文压缩 |
| 7 | `@michengai/dsh-archive-manager` | 1.5.2 | `>=0.2.2-rc.1 <0.3.0-0` | ✅ | ✅ | |
| 8 | `dsh-free-search` | 0.9.99 | `>=0.2.1-rc.2 <0.4.0-0`；`compatibility` 只列到 0.2.2-rc.3 | ✅ | ✅ | 声明保守，实测可用 |
| 9 | `dsh-univer-office` | 0.6.2 | 无 `engines.dsh`；peers `^0.2.0-rc.1 \|\| ^0.2.1-rc.3 \|\| ^0.2.2-rc.1` | ✅ | ✅ | |
| 10 | `dsh-status-rotator` | 0.38.0 | manifest 无 `engines` 字段 | ✅ | ✅ | |
| 11 | `dsh-cost-meter` | 1.9.104 | `>=0.2.0-rc.1 <0.3.0-0`；`compatibility` 列到 0.2.3-alpha.3 | ✅ | ✅ | |
| 12 | `dsh-mnemon` | 0.5.60 | `>=0.2.0-rc.2 <0.2.1-0 \|\| >=0.2.1-rc.1 <0.3.0-0` | ✅ | ✅ | |
| 13 | `@michengai/dsh-btw` | 1.4.4 | `>=0.2.2-rc.1 <0.3.0-0` | ✅ | ✅ | |
| 14 | `dsh-ops` | 0.5.7 | `>=0.2.2-rc.1 <0.2.3-0 \|\| 0.2.3-alpha.2` | ✅ | ⚠️ | alpha.4 被门禁拦，需 `allow-version`；**不是崩溃** |
| 15 | `dsh-rewind-plugin` | 0.26.0 | `>=0.2.2-rc.1 <0.3.0-0` | ✅ | ✅ | |
| 16 | `dsh-boot-suite` | 2.16.18 | 无 `engines.dsh`（node >=20） | ✅ | ✅ | 首屏五步授权动画是它自己的行为 |
| 17 | `@changfenhuang/dsh-genui` | 0.17.0 | `^0.2.0-rc.1 \|\| ^0.2.1-rc.1 \|\| ^0.2.2-alpha.2`（19 个 peer 全 optional） | ✅ | ✅ | semver 上 `0.2.3-alpha.4` 不在任一段内，宿主实测仍放行 |
| 18 | `@michengai/dsh-skills-manager` | 1.5.7 | `>=0.2.2-rc.1 <0.3.0-0` | ✅ | ✅ | |
| 19 | `@copylee/dsh-computer-use` | 1.2.5 | `>=0.2.0-rc.2`（无上界） | ✅ | ✅ | |
| 20 | `dsh-unlag` | 1.17.15 | `>=0.2.0-rc.1`（无上界） | ✅ | ✅ | |

读法：`engines.dsh` 只决定**安装期门禁**；它能装不等于能跑（第 3 行就是反例），必须配 `-BootProbe`。

---

## 3 · 宿主 `exports` 变更（为什么 alpha.4 会崩）

方法：对 20 个包的 `lib/`、`dist/`、`src/` grep `@deepseek-ai/<包>/<子路径>`，得到 34 个被引用的宿主包、约 40 个子路径；再把两代宿主的 `package.json` `exports` 键逐个对比。

| 宿主包 | 0.2.2-rc.5 有、alpha.4 删了 | alpha.4 新增 | 被插件引用？ |
|---|---|---|---|
| `@deepseek-ai/dsh-session` | `./surface`、`./fork`、`./locale/*.json` | — | **`./surface` 被 `dsh-better-sidebar` 引用 → 必崩**；`./types` 安全 |
| `@deepseek-ai/dsh-llm` | `./brand` | — | 仅 `dsh-better-sidebar` 的 `src/sidechat-routes.ts` 作 `import type`（编译后擦除），运行期不影响 |
| `@deepseek-ai/dsh-tools` | `./presentation` | — | 无插件引用 |
| `@deepseek-ai/dsh-plugin-manager` | — | `./catalog`、`./grammar` | 新增不破坏旧引用 |
| `@deepseek-ai/dsh-api-session-controller` | — | `./client/directories` | 同上 |
| 其余 29 个（`dsh-client-ui-*`、`dsh-client-connection`、`dsh-settings`、`dsh-base`、`dsh`…） | 完全相同 | — | 全部安全 |

崩溃点原文（`dsh-better-sidebar/lib/index.js:16`）：

```js
import { foldSurface, isSurfaceEligibleType } from "@deepseek-ai/dsh-session/surface";
```

宿主把 `surface` 从 `dsh-session` 里拿掉了，插件无论 `0.33.0` 还是 `0.34.0-alpha.3` 都还是这一行 ⇒ **上游未适配，不是装漏**。

注：插件里还出现 `@deepseek-ai/dsh-llm/adapter-failure`、`/attribution`、`/error`、`/retry-policy`、`@deepseek-ai/dsh-typert-protocol/remote-methods` 等串，两代宿主都没有对应 export，但它们是类型层/字符串引用，不会在运行期 import 报错——审查时别按字面当成缺口。

---

## 4 · 判定规则（怎么读一次审查）

**四条同时为真才算通过**：

1. `ids : 32 (each exactly 1)` —— 每个挂载 id 在 `--dump-config` 里恰好 1 行（正则 `^\s*- id: <id>\s*$`，不能用宽匹配，否则 `xxx-src` 会误计）。
2. `packages listed : 20` —— profile 里依赖条数与 `plugins.json` 的 `counts.packages` 一致。
3. `incompatible : 0` —— 安装记录里没有 `incompatible with` 行。
4. `activation : 0`（仅在 `-BootProbe` 时出现）—— 真实启动一次，`did not activate` 计数为 0。

**两道门必须分开看**：

| 门 | 何时触发 | 依据 | 表现 | 怎么修 |
|---|---|---|---|---|
| 安装期门禁 | `dsh plugin add` | 插件 manifest 的 `engines.dsh` | `incompatible with … requirements {…}`，包不装 | 换插件版本；或确认后 `allow-version … --accept-risk` |
| 运行期加载 | 宿主启动、import entry | 宿主包的 `exports` 键 | `did not activate` / `failed to import: … ERR_PACKAGE_PATH_NOT_EXPORTED` | 等上游适配；或回退宿主版本；临时 `dsh plugin remove <包>` |

`--dump-config` 只序列化配置里的 id，不 import 任何 entry，所以第 2 类问题在静态验收里永远是绿的——这就是本仓给 `verify.ps1` 加 `-BootProbe` 的原因（探针会真起一次宿主、真写一次插件数据目录，约 10–30 秒，`taskkill /T` 收尾）。

---

## 5 · 升级宿主 checklist（八步）

1. **别原地升级**：新宿主建新 profile（`dsh --profile <new> …`），旧 profile 留着当回退。
2. 记下旧 profile 的 `package.json` 全部直接依赖范围（包括当时已装的可选件）——这是可回放的直接依赖快照（间接依赖不锁），`plugins.json` 本身故意不锁版本。
3. `plugin-manifest/install.ps1 -Profile <new> -DshCli <新 dsh.cmd>` —— 看 `failed` 是 0 还是 N。
4. 有 `incompatible with` 的：先查 npm 有没有新版；没有再判断能否 `allow-version`（§6），并在 log 里写明豁免理由。
5. `verify.ps1 -Profile <new> -DshCli <新 dsh.cmd>` —— 静态四条。
6. `verify.ps1 … -BootProbe` —— **这一步才算真验**；`activation > 0` 就把 `failed to import` 原文抄进 issue/log。
7. 浏览器过一遍：`dsh --profile <new> --host 127.0.0.1 --port <空闲> --no-open`，用日志里带 `?token=` 的 URL 打开（直接 curl 会 401，见 §1.2）。
8. 回退：把 `.backup-<profile>-<ts>` 里的 `package.json`、`pnpm-lock.yaml`、`pnpm-workspace.yaml`、`cordis.yml`、`cordis.patch.yml` 贴回 profile 即可（脚本每次都建这个目录）。

---

## 6 · 历史复现命令（0.2.x 时代，保留原文）

> 以下命令及 20 包／32 id 判据是当时快照，不直接作为 2026-12-22 的现行步骤。当前安装/验收以 [`../plugin-manifest/README.md`](../plugin-manifest/README.md) 为准（核心已为 19 包／31 id）；rc.4 已对现有已装集合完成真实孪生 BootProbe，但未做全新安装，范围见顶部。

```powershell
# 0) 依赖体检（pwsh 7 / Python / pypdf）
toolchain/check-toolchain.ps1

# 1) 装 20 个核心包（-Profile 用新宿主版本号，-DshCli 指向该版实例的 dsh.cmd）
plugin-manifest/install.ps1 -Profile <profile> -DshCli '<...>\versions\<ver>\dsh.cmd'

# 2) 静态验收
plugin-manifest/verify.ps1 -Profile <profile> -DshCli '<...>\dsh.cmd' -TwinProfile

# 3) 真启动验收（关键）
plugin-manifest/verify.ps1 -Profile <profile> -DshCli '<...>\dsh.cmd' -BootProbe

# 4) 只在确认风险后：给单个包做版本豁免
dsh plugin --profile <profile> allow-version dsh-ops@0.5.7 --dsh-version <宿主版本> --accept-risk

# 5) 装了可选件才需要
plugin-manifest/verify.ps1 -Profile <profile> -DshCli '<...>\dsh.cmd' -BootProbe -IncludeOptional
```

---

## 7 · 已知缺口

- 0.2.x 矩阵只测了 **0.2.2-rc.5 与 0.2.3-alpha.4**；2026-12-16 追加了 0.3.0-rc.2 两阶段安装的 BootProbe 实测，并记录 0.3.0-rc.3 不兼容（见顶部与矩阵）。2026-12-22 追加 rc.4 对现有 desktop 已装集合的真实孪生 BootProbe：新增 skydive、核心 19 包、全量 21 包／37 id 通过；未做全新安装，也未对全部新版本的权限或兼容性做完整复审。其余 0.3.x、0.2.1 及更早未测。
- `dsh-better-sidebar` 在 alpha.4 上确定不可用（0.33.0 与 0.34.0-alpha.3 均同）；等上游适配 `dsh-session` 新 API。
-（历史 0.2.x 审查）`dsh-ops` 的 `engines.dsh` 上限曾写死到 `0.2.3-alpha.2`，之后每个 0.2.3 预发布版都需要 `allow-version`。当前 `0.5.11` 已改为跨平台并声明兼容到 0.3.x；2026-12-22 它随 21 包集合在 rc.4 的真实孪生 BootProbe 中加载通过，但不追溯修改旧版本的结论，也不替代逐个版本的 API 兼容审查。
- 审查只覆盖 **subpath import 与 engines 声明**；未覆盖运行期 API 行为差异（返回值结构、事件名、注册流程变化）——这类只能靠真机点验。
- 可选件 `dsh-purge-community` 未纳入本次审查（它直接改宿主指令层，版本耦合更紧，见 `optional/purge/README.md`）；`@copylee/dsh-computer-use` 于 2026-12-16 移入可选件，见 `optional/computer-use/README.md` 与安全审查记录。

---

历史快照：0.2.3-alpha.4 首次踩坑的逐条记录见 [`compat-0.2.3-alpha.4.md`](compat-0.2.3-alpha.4.md)；常见故障处置见 [`troubleshooting.md`](troubleshooting.md)。
