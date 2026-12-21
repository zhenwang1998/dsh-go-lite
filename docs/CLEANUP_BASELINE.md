# DSH Go Lite 代码瘦身基线

> 基线提交：`main` @ `bfb28aefbdc62e96c7d9c2df4e17d50af0fd21b6`（2026-12-21）
> 本阶段先建立保护边界、批次映射与验证基线，再做小步删除；不做全仓库批量删除。
> 关键保护：**F060 DSH Engine / Bridge、F038 手机操控、F044 桌宠、F062 许可证与声明**。

## 1. 基线确认

| 项 | 值 |
|---|---|
| 仓库 | <https://github.com/zhenwang1998/dsh-go-lite>（fork 自 `ccch1mneyyy/dsh-Go`） |
| 当前提交 | `bfb28aefbdc62e96c7d9c2df4e17d50af0fd21b6` |
| 远端 `main` | 与本地 `bfb28ae` 一致 |
| 工作树 | 干净（本阶段开始时） |
| 本机环境 | Android 上的 Ubuntu 24.04（aarch64/proot）；已有 Git、gh、Python、Node；**没有 Flutter/Dart/Java/Gradle/Android SDK** |
| 构建验证通道 | fork 的 GitHub Actions `CI`（ubuntu-24.04 x64）；基线 run `50755402179` |
| 验证限制 | 本机不能执行 Android Gradle/Flutter 编译；以 CI 的 Android JVM、Flutter analyze/test、Dart/runtime 测试为准，真机验收另行执行 |

## 2. 重点保护模块

| 模块 | 最终决策 | 保护边界 |
|---|---|---|
| **F060 DSH 引擎补丁链、Bridge 与兼容层** | KEEP | 不得删除或改写 `runtime/patches/`、`runtime/locks/`、`runtime/build-runtime.sh`、`runtime/bridge/dsh-go-bridge/`、`packages/dsh_client/`、`packages/dsh_remote/` 的协议与兼容语义；DSH `0.3.0-rc.2`、Node `24.22.3` 与 Bridge `/dsh-go/v1/*` 契约不得破坏。 |
| **F038 手机操控** | KEEP | 保留 `app/android/.../phone/`、`app/lib/phone/`、`app/lib/ui/phone/`、`app/lib/state/phone_state.dart` 及相关权限/审批；必须独立、按需授权、不得默认获取高权限；普通对话与 Agent 核心不依赖手机操控即可运行。 |
| **F044 桌宠** | KEEP | 保留 Android 悬浮窗桌宠、基础动画/交互、点击唤起对话、基础显示/隐藏与 Agent 基础交互；必须轻量化，不引入 Live2D、常驻重型渲染或复杂伙伴生态。 |
| **F062 许可证与声明** | KEEP | 不得删除或改写 `LICENSE`、`THIRD_PARTY_NOTICES.md`、`ASSETS.md`、各子目录 `LICENSE`、字体 OFL、第三方声明与上游署名。 |

## 3. 29 项 KEEP 保护边界

> 结论：29 项 KEEP 均已给出保护边界；其中 F060、F038、F044、F062 作为重点保护模块单独列出。完整源码与依赖见 [FEATURE_DECISIONS.md](FEATURE_DECISIONS.md) 和 [FEATURE_TREE.md](FEATURE_TREE.md)。

| ID | 功能 | 保护边界 |
|---|---|---|
| F001 | 启动、初始化与三模式外壳 | 保留 `main.dart`/`app.dart`/`RootGate`/模式切换/启动测试；删除 F045、F049 后同步移除伙伴/酒馆模式入口，但不得破坏工作模式、本机引擎与远程入口。 |
| F003 | 深链、快捷方式与启动入口 | 保留 `app/lib/links/`、启动/快捷方式/图标通道；品牌 scheme、名称和更新地址替换属于后续品牌清理，不在此处直接删除通道。 |
| F004 | 多语言与内置用户指南 | 保留 l10n 生成链、`guide_sync`、内置指南技能；删除功能时同步删除对应文案/指南段落，不能手改生成物。 |
| F007 | 性能、刷新率与后台保活 | 保留本机引擎 `DshService`、刷新率策略和必要前后台切换；远程后台保活可随远程简化再评估，但不得让本机引擎退化为无保活实现。 |
| F008 | 诊断、日志与安全模式 | 保留诊断通道、脱敏、日志导出、安全模式/救援启动；不得随平台清理删除 Android 诊断入口。 |
| F009 | Android 应用内更新 | 保留更新通道、签名校验与安装流程；稳定更新走 dl+GitHub，匿名可用。发布器已迁到 `tooling/release/`，Share Worker 已删除。 |
| F010 | 对话与流式渲染 | 保留 `ChatState`、`ChatList`、`ChatRows`、`ChatRowsCache`、`chat_screen.dart` 与 `DshClient`/`Mux`/`Transcript` 链路；不得为了删其他功能破坏流式事件与缓存语义。 |
| F011 | 消息输入、引导、排队与语音入口 | 保留输入、steer/queue、草稿、`@`/斜杠命令与语音入口；F040 可简化语音实现，但不得删除基础输入链路。 |
| F012 | 会话列表、搜索与安全删除 | 保留会话抽屉、搜索、删除接缝与 Host 语义；不得绕过 `/sessions/deletion` 的 `supported` 检查。 |
| F014 | 会话详情、时间线、产物与恢复 | 保留会话详情、时间线、产物、压缩、自动恢复；PR 面板已去掉 GitHub 登录/账号依赖，改为匿名读取公开 PR。 |
| F015 | 模型、供应商、API Key 与余额 | 保留供应商/模型/Key 安全存储与余额入口；保留 `dsh_client` 的 provider/engine settings API。 |
| F016 | 权限审批、计划模式与风险确认 | 保留 `SafetyGate` 之外的 DSH 审批链、`$events/result`、`requestId` 去重与计划模式补丁；手机操控审批需与 DSH 审批统一保护。 |
| F017 | 工具调用与执行链路 | 保留 DSH AgentLoop 工具调用、MCP 工具、工具注册表、权限门；Android 手机工具与 F038 联动，不能误删手机调用入口。 |
| F019 | 技能、斜杠命令与 Agent 预设 | 保留技能目录、命令面板、预设编辑与技能变更通知；保持 `sdk/plugin-kit` 与技能同步链。 |
| F020 | 子代理团队与 Agent Team | 保留 Agent Team API、任务板、子代理会话控制；与 F024 Agent Hive 不是同一功能，不得一起误删。 |
| F021 | 工作区、文件与附件 | 保留工作区/文件/附件 API 与 Android SAF/文件通道；删除其他功能时不得删除通用附件链路。 |
| F022 | 终端与后台作业 | 保留终端、作业跟随/取消、Bridge 终端路由与 PTY 支持；删除 Root 门控不影响普通终端与作业。 |
| F023 | Bot 与定时自动化 | 保留 DS Bot、定时任务、调度编辑与引擎补丁；删除社区/伙伴时不得删除调度核心。 |
| F026 | Cordis 与官方 Web UI | 保留官方 Web UI 兜底与 Cordis 入口；可以清理指向已删平台的 UI 分支，但不得删除 WebView/官方 Web UI 入口。 |
| F030 | 插件 SDK 与示例 | 保留 `sdk/plugin-kit`、示例插件与内置插件技能；本地插件协议保留时，不随插件市场一起删除 SDK。 |
| F031 | Android 本地 DSH Engine 运行时 | 保留 `runtime/build-runtime.sh`、`runtime/locks/`、`runtime/boot/`、`runtime/direct/`、`runtime/tawcroot/`、Android `runtime/` 包与 `DshService`；不得删除引擎安装/升级/启动隔离逻辑。 |
| F032 | 引擎设置、模型发现与插件管理 | 保留引擎设置、provider discovery、插件管理器与设置补丁；不得破坏本机 profile 准备和插件安装链。 |
| F038 | 手机操控（Android） | 保留无障碍/OCR、Shizuku/ADB、基础操作、Agent 工具调用与审批、操作记录/权限管理；独立模块、按需授权、不得影响普通对话。 |
| F044 | 桌宠与悬浮窗 | 保留 Android 悬浮窗桌宠、基础动画/交互、点击唤起对话、基础显示/隐藏；轻量实现，不引入 Live2D 或伙伴生态。`app/lib/pets/pet_library.dart`、`app/lib/themes/theme_library.dart` 目前依赖 `app/lib/workshop/` 的包校验/receipt；删除 F029 前先抽到中性模块，保留本地宠物/主题包导入与校验。 |
| F054 | Android 构建、打包与发布 | 保留 `tooling/build-apk.sh`、Gradle、签名/版本/发布流程；删除非 Android 平台时保留 Android 构建入口。 |
| F055 | 测试、验证与质量门禁 | 保留 Android/Flutter/Dart/Node 测试与必要门禁；清理平台测试后仍要保留 Android 关键回归。 |
| F060 | DSH 引擎补丁链、Bridge 与兼容层 | 保留 151 个补丁的 `series`/`pins.json`/`targetSets`、Bridge 契约、DshClient/DshRemote 协议；任何删除必须先确认无 Android 依赖。 |
| F061 | 文档、架构说明与用户指南 | 保留核心文档与上游来源说明；清理平台/社区章节时可改写，但不得删除许可证、署名和用户指南生成链。 |
| F062 | 许可证、版权与第三方声明 | **原样保留**；不得为了品牌独立删除许可证、第三方声明、版权和上游来源信息。 |

## 4. F 编号到源码目录、模块与依赖的清理映射

完整逐项映射以 [FEATURE_DECISIONS.md](FEATURE_DECISIONS.md) 为准（每项包含源码位置、依赖、风险、决定）。本清理阶段新增的批次映射：

| 批次 | F 编号 | 主要源码/目录 | 说明 |
|---|---|---|---|
| 第一批 | F056 iOS | `app/ios/`、`tooling/ios/`、`runtime/ios/`、`.github/workflows/ios-*.yml`、iOS 专属 Dart 状态/分支 | 平台原生宿主与 iOS 专属运行时；共享 Dart 需先查引用 |
| 第一批 | F057 HarmonyOS | `app/ohos/`、`runtime/ohos/`、`tooling/ohos/`、`.github/workflows/ohos-*.yml`、OHOS 专属 Dart 状态/分支 | 非 Android 平台 |
| 第一批 | F058 Windows/Linux 桌面 | `app/windows/`、`app/linux/`、`tooling/desktop/`、桌面工作流、桌面专属依赖 | **`app/lib/desktop` 被移动端共享，不能整目录删除** |
| 第二批（Share Worker 依赖闭包） | F029、F047、F048、F052、F053、F050（SIMPLIFY）、F025 市场在线部分 | `app/lib/workshop/`、`app/lib/companion/social/`、`app/lib/whale_island/`、`app/lib/usage/`、`app/lib/ui/star/`、`app/lib/share_hosted/`、`app/lib/ui/plugins/{market_tab,engagement_widgets,plugin_detail_sheet}.dart`、`market/` | 这些客户端功能直接调用 `services/share-worker/`；不一起删除/禁用会留下 404 入口。F050 保留本地分享码/离线回放；F025 保留本地插件协议/SDK |
| 第二批（Share Worker 服务） | F036 | `services/share-worker/`、`site/home` 的 Worker 部署脚本、`docs/design/{sharing,workshop,companion-social,whale-island}.md` 相关章节 | 必须先完成客户端拆除、发版工具迁移与前置解耦，再删服务目录 |
| 第二批（独立服务，不与 F033 混同） | F037 | `services/gateway-relay/`、`docs/design/gateway-relay.md` | 只删仓库内自建 Relay 服务；**不要**删除 `packages/dsh_remote/lib/src/transport/relay_transport.dart` 或 `app/lib/remote/relay/`（后者是 DSH Remote，不是 gateway-relay） |
| 第三批 | F045/F046/F049/F051/F053/F059 等 | 伙伴、酒馆、论坛、市场/站点部署等 | 按原批次，但要与第二批的云端依赖闭包协调 |
| 第四批 | F024/F027/F028 | Agent Hive、外部 Agent、Agent Host | 非 DSH 核心生态 |
| 第五批 | F018/F025 连接器/账号 | MCP 官方连接器、插件市场、账号体系 | F025 的本地插件协议保留 |
| 第六批 | B001–B029 品牌相关 | 品牌素材、社区入口、安装包名称、依赖清理 | 许可证与第三方声明除外；B 项仍待决定 |

> **关键依赖提示**：`app/lib/desktop` 的 `dsh_presence.dart`、`platform.dart`、`devices_page.dart`、`local_computer.dart` 等被手机端和远程/设备 UI 广泛引用；目前不能整目录删除。先删除 Windows/Linux 原生宿主与构建工具，再单独做共享模块提取/重命名。
>
> **关键依赖提示**：`services/share-worker` 同时承载托管分享、市场/工坊统计、伙伴门廊、鲸屿、星标/彩蛋和匿名统计。第二批若删除该服务，必须把 F029、F047、F048、F052、F053、F050（SIMPLIFY）、F025 的市场在线部分一并纳入依赖闭包；先做发版工具迁移与 F014/F044/F005 的解耦，否则会伤害 KEEP 功能。该调整超出原“第三/第五批”范围，实施前需在批次记录中明确。
>
> **F033/F034/F035 的依赖纠正**：经源码核对，这三项使用 `dsh.r2049.cn` 的外部 DSH Remote Relay/账号服务，并不依赖本仓库的 `services/share-worker` 或 `services/gateway-relay`；因此不随第二批服务删除自动处理，仍按原决策与独立评审推进。

## 4.1 第一批前置解耦（必须先行）

删除平台目录前先处理以下共享依赖，否则 Android 发布或测试会被误伤：

1. **Android 发布阻断**：`tooling/companion_pack.py` 动态导入 `tooling/ohos/bundle-companion-pack.py` 的 `credited()`，而 `tooling/build-apk.sh` 的 Android 发布路径会调用它。必须先迁到 `tooling/companion_pack.py`（或 `tooling/companion/`）再删除 `tooling/ohos/`。
2. **Bridge 单测阻断**：`runtime/tests/test_bridge_dependencies.py` 加载 `runtime/ohos/package/compose-runtime.py`；删除 `runtime/ohos/` 前移除该 import 与 OHOS composer 测试，保留 `runtime/lib/bridge_dependencies.py` 的测试。
3. **Runtime 单测**：`runtime/tests/input-recovery.test.mjs` 的 `dsh.go.ohos.sim` 分支会动态导入 `runtime/ohos/lifecycle/...`，需同步清理。
4. **CI 接线**：`.github/workflows/ci.yml` 需移除 `ios_runtime` 输出/筛选、`ios-runtime` job、`ci-ok` 的依赖，以及 `app/ohos/**`/`tooling/ohos/**` 路径筛选、OHOS gate runner 步骤和 OHOS C++/Node 测试。
5. **发布脚本测试**：`tooling/test_build_number.py` 直接执行 `tooling/build-desktop.ps1`，删除桌面构建脚本前需移除这些用例；`tooling/release_assets.py` 的 `--desktop-setup` 也要同步处理。
6. **文档门禁**：`tooling/check_docs_hygiene.py` 的 `CORE_ENTRY_FILES`（含 `app/ios/README.md`、`app/ohos/README.md`）、`HASH_LOCKED_DOCS`、skip 名单和源码注释路径需随删除同步更新。
7. **指南与 l10n**：删除 `docs/guide/harmony/` 后运行 `python3 app/tool/guide_sync.py` 重新生成指南清单；`app/lib/l10n/parts` 的 `ios_*`、`harmony_*`、`linux_*`、`desktop_*` 只能在其 Dart 引用清完后删除，然后运行 `python3 app/tool/l10n_merge.py`，禁止手改 `l10n/gen`。
8. **桌面共享代码**：`app/lib/desktop` 暂不整目录删除；`platform.dart`、`dsh_presence.dart`、`this_computer.dart`、`desktop_layout_state.dart`、`desktop_bits.dart`、`channels.dart`、`window.dart` 等被 Android UI/状态/测试引用，需单独提取或改为移动端 stub。`app/lib/ui/remote/devices_page.dart` 是 Android/remote 共用，不能与 `app/lib/desktop/ui/devices_page.dart` 混淆。
9. **保留 F060 目标**：`runtime/patches/`（含 `runtime/patches/ohos/` 32 个补丁）及 `pins.json` 的 `targetSets` 不在本批删除；`test_patch_dsh.py` 仍断言 ohos 目标。删除 OHOS 补丁必须在独立批次并同步改测试。

## 5. 构建与测试基线

- 基线触发：`gh workflow run ci.yml -R zhenwang1998/dsh-go-lite --ref main`。
- 基线 run：`50755402179`，`main@bfb28ae`。
- CI 作业包括：`changes`、`Flutter analyze`、`Generated files, tooling, SDK, web`、`Android JVM`、`Dart packages`、`Runtime, bridge and memory replay`、`Android startup policy`、多个 `Flutter` 分片、`iOS runtime regression`（fork 上被跳过）。
- 本机没有 Flutter/Android SDK，**基线构建以该 CI 结果为准**；每个批次提交后仍需触发同样的 CI，并优先检查 `Android JVM`、`Flutter analyze`、`Dart packages`、`Runtime` 和 `Flutter` 分片。
- 本机可执行的静态检查：`python3 tooling/check_docs_hygiene.py`、路径/引用检查、grep 依赖审计、`git diff` 检查；不能替代 CI 编译。

### 基线 CI 结果（截至本次记录）

| 作业 | 状态 | 备注 |
|---|---|---|
| `changes` | success | |
| `Flutter analyze` | success | |
| `Generated files, tooling, SDK, web` | success | |
| `Android JVM` | success | Gradle Android 单元测试通过 |
| `Android startup policy` | success | |
| `Dart packages` | success | |
| `Flutter` 分片 | 除 `Flutter 9` 外均 success | `Flutter 9` 为 `app/test/remote/gateway_p2p_test.dart` 的 relay→p2p handover 用例失败 |
| `Runtime, bridge and memory replay` | failure | `Unit tests` 4 个失败：SDK install pnpm/npm、公共 registry 下载镜像回退（2 个）、Direct 原生 PTY argv/cwd；`Replay fifteen fixtures` 的 execution/acceptance 为 FAIL（离线 15 例 PASS，但保留 1 个 BLOCKED_SCOPE 的 unresolved requirement） |
| `iOS runtime regression` | skipped | fork 上跳过 |

结论：**Android JVM、Flutter analyze、生成的 checks 与 Dart packages 基线通过**；完整 CI 在 fork 上并非全绿。已定位的基线失败为 `Runtime` 的 4 个单测/replay 失败和 `Flutter 9` 的 1 个 gateway P2P 用例失败；同 SHA 上游 main CI 为 success。后续每批验证需逐项对比这些基线失败，不能把新增失败混入基线，也不能在未定位差异前宣称全量 CI 绿。

## 6. 第一批与第二批的验证清单

每批提交后必须检查：

- [ ] Android JVM / Gradle 编译与单测通过。
- [ ] 普通对话、会话列表、模型/供应商、工具、MCP、技能、子代理入口可用。
- [ ] F038 手机操控：权限按需授予、审批/权限管理、操作记录、普通对话不强依赖。
- [ ] F044 桌宠：显示、隐藏、点击唤起对话、基础交互、未授权不阻塞对话。
- [ ] F060：Engine 启动、DSH 版本/Bridge `/dsh-go/v1/*`、补丁链、DshClient/DshRemote 协议无退化。
- [ ] F062：LICENSE、THIRD_PARTY_NOTICES、ASSETS、子目录许可、字体 OFL 未丢失。
- [ ] 已删除功能不再残留 import、依赖、权限、Manifest 组件、后台服务与 CI 工作流。
- [ ] 文档中的源码路径/平台说明同步更新；不手改生成物。

## 7. 风险与待确认

1. `app/lib/desktop` 是共享 Dart 模块，不能随 Windows/Linux 原生目录整块删除；需要单独规划提取/改名。
2. 共享 Dart 中有大量 `TargetPlatform.iOS` / `Platform.isIOS` / `operatingSystemProvider == 'ohos'` 判断；删除平台目录后需清理条件分支，但要避免破坏 Android 编译与测试。
3. Share Worker 的客户端依赖跨越原本第三批/第五批的功能；第二批必须处理 F029/F047/F048/F052/F053/F050/F025 市场在线部分以及 F009/F054 发版工具迁移、F014/F044/F005 解耦，不能只删服务目录。
4. `gateway-relay` 与 `dsh_remote` 的 DSH Remote Relay 是两套东西；删除 `services/gateway-relay` 时不要误删 `packages/dsh_remote` 的 relay transport 和 `app/lib/remote/relay/`。
5. F009 更新源、F013 回放、F025 插件市场、F061 文档/指南中还有原品牌/原云端链接；替换属于后续品牌与发布清理，本轮不删除 F009/F061 的核心能力。
6. 品牌清理项目 B001–B029 仍未最终决定；不得以代码瘦身为由删除许可证、版权、第三方声明和上游署名。

## 8. 批次验证记录

### 第一批：iOS / HarmonyOS / Windows / Linux

- 分支 `cleanup/batch1-platforms` 的 CI run `50766974345`：`Android JVM`、`Flutter analyze`、`Dart packages`、`Generated files, tooling, SDK, web`、`checks` 与其余 Flutter 分片通过；`Runtime` 与基线相同，仍是 4 个单测与 replay 失败。
- `Flutter 2` 首轮出现 `companion_stream_state_test.dart` 的 1 秒等待时序失败，重跑通过；属于需留意的偶发用例，不是编译错误。
- 期间修复了 `attachments.dart` / `live_activity_state.dart` 的共享 import 与 provider、HarmonyOS 指南/视觉技能/设置导航测试，以及 `README*.md` 的已删除平台条目。
- 已 fast-forward 合并到 `main` 的 `024f1357a`；main push CI run `50771042751` 当时仍在排队。

### 第二批：gateway-relay

- 分支 `cleanup/batch2-cloud` 提交 `84d15d646` 删除 `services/gateway-relay/` 与 `docs/design/gateway-relay.md`。
- 保留 `packages/dsh_remote` 的 DSH Remote Relay 传输、`app/lib/remote/relay/` 与客户端自建 `dsh-go-relay/1` 协议；未删客户端 relay card。
- 用户已确认：退役 beta、保留 dl+GitHub 稳定更新、发布器迁到 `tooling/release/`；移除官方在线市场；第二批只删除 Share Worker 依赖客户端，伙伴核心留到第三批。

### 第二批：Share Worker 依赖客户端与服务

- 分支 `cleanup/batch2-cloud` 的完成提交链（2026-12-21）：`84d15d646` gateway-relay；`130511e4f` 退役 beta；`3bab72016`/`9b1494010` 移除 F050 托管分享；`c52304a4b`/`63f97ae7a`/`42f91fd58` 移除 F052 匿名用量统计；`fd3e286ad`/`b3a3d7e1a` 移除 F047 社交、F048 鲸屿、F053 星标/求 Star/彩蛋（访问/对话天数暂留）；`9c3d61ca9`/`7b1d16a43` 移除 F025 官方在线市场；`30cd9cb75`/`da6049f5c` 移除 F029 创意工坊在线客户端；`b8b651221` 删除 `services/share-worker/` 并同步 CI、发布配置与文档。
- 保留：F044/F005 的本地 pack 模型/导出/receipt、F038 手机操控、F060 引擎/桥、F062 许可证与第三方声明；本地分享码/回放与主题/宠物导入导出保留。F014 PR 面板的 GitHub 登录已在第三阶段移除，PR 改为匿名公开读取。
- 分享码网页落地页已从 Worker 切到 GitHub Pages，并保留旧 `go.chimneys.ai`/`go.dshtui.com` 链接解析。
- 本机验证：`check_docs_hygiene`、`guide_sync --check`、`l10n_merge --check`、`test_build_apk_runtime.py`（20）、`test_release_assets.py`（23）、`tooling/release` `npm test`（16）通过。
- 已知基线失败仍为 Runtime 4 个单测/replay BLOCKED_SCOPE 与 gateway P2P 偶发；golden 更新后需以最新 CI 为准。
- 后续追加：`4d9d06296`/`5a373099d` 删除 F025 互动统计客户端（`market_stats.dart`、`engagement_widgets.dart`、统计/点赞 UI 与测试），保留本地排序与社区目录。F053 访问/对话天数按既定决定暂留，F059 站点/市场目录部署清理留待后续。
- 最终验证 CI run `50797923352`（`1678f0ef8`）：`Flutter analyze`、`Generated files, tooling, SDK, web`、`Android JVM`、`Dart packages`、`Android startup policy`、除 `Flutter 3` 外全部 Flutter 分片通过；仅余已知基线 `Runtime` 4 个单测/replay BLOCKED_SCOPE 与 `Flutter 3` 的 gateway P2P relay→p2p 偶发用例。
- Golden 更新：经 `goldens.yml` 分两轮生成并提交 36 张图（settings/shell/pets/landscape/onboarding/share_code/icons），均已包含在 `1678f0ef8`。
- 最终验证 CI run `50801465025`（`5a373099d`）：`Flutter analyze`、`Generated files, tooling, SDK, web`、`Android JVM`、`Dart packages`、`Android startup policy` 与除 `Flutter 2` 外全部 Flutter 分片通过；仅剩已知基线 `Runtime` 与 `Flutter 2` 的 gateway P2P 偶发。F053 访问/对话天数暂留，F059 站点/市场目录部署清理留待后续。

### 第三阶段：GitHub 登录移除与 README 独立化

- 工作分支：`cleanup/remove-github-auth-readme`，基于包含第二批修改的 `cleanup/batch2-cloud`；已按顺序合并 `main`：第二批合并提交 `46f965b02`，本阶段合并提交 `c6374d16d`。
- 提交：`91b2540b2` 移除 GitHub 认证；`470218d96` 重写 README；`4272c4075` 同步文档；后续 `b0225fbd2`、`007deb004`、`532e30903` 修复未使用导入/分享测试与 README 旧品牌词。
- 移除：`app/lib/workshop/github_device_flow.dart`、`app/lib/state/workshop_account_state.dart`、`app/lib/state/workshop_dependencies.dart`、`app/lib/workshop/workshop_http.dart`、`app/lib/ui/workshop/{workshop_sign_in,workshop_text}.dart`、`GistTokenController`/`gistTokenProvider`、PR 私有仓库登录/Token、Gist Token 上传、相关测试。
- 保留：GitHub Releases 匿名稳定更新、公开版本/公开 PR 查询、公开仓库链接；PR 面板匿名读取公开 PR、私有仓库仅提示无访问；Gist 既有分享链接仍可匿名读取；本地分享码/文件分享、F038/F044/F060/F062。
- README：原项目多语言 README 已删除；当前根 README 为英文默认 `README.md` 与完整简体中文 `README.zh-CN.md`，顶部互相链接；构建命令以 `tooling/setup-toolchain.sh`、`runtime/build-runtime.sh`、`tooling/build-apk.sh -f arm64 --no-companion` 为准。
- 验证：`check_docs_hygiene`、`guide_sync --check`、`l10n_merge --check` 通过；`tooling/test_build_apk_runtime.py` 20 项、`tooling/test_release_assets.py` 23 项通过。
- 分支 CI run `50816925114`（`ec13df32a`）：`Flutter analyze`、`Generated files, tooling, SDK, web`、`Android JVM`、`Dart packages`、`Android startup policy` 与除 `Flutter 2` 外全部 Flutter 分片通过；`Flutter 2` 仅剩既有 gateway P2P relay→p2p 偶发失败，`Runtime` 为既有基线失败。
- 合并后 main CI run `50820666692`（`c6374d16d`）：`Flutter analyze`、`Generated files, tooling, SDK, web`、`Android JVM`、`Dart packages`、`Android startup policy`、全部 Flutter 分片通过；仅 `Runtime, bridge and memory replay` 历史基线失败。

### 第三批：品牌独立化与外围生态清理

- 工作分支：`cleanup/batch3-brand-ecosystem`，基线 `main` @ `6174ed1a0`；伙伴清理分支 `cleanup/batch3-companion` 通过合并提交 `a9fabcfa8` 合入本分支。
- 删除：`site/home/`、`market/`、`infra/forum/`、`docs/forum/`；`app/lib/forum/`、`app/lib/ui/forum/`、`app/lib/ui/community/`、`app/lib/state/community_state.dart`；`app/lib/tavern/`、`app/lib/ui/tavern/`、`packages/dsh_tavern/`、`app/assets/tavern/`；`app/lib/companion/`、`app/lib/ui/companion/`、`app/lib/state/companion_*.dart`、Android `companion/` 与伙伴桥、`runtime/bridge/dsh-go-bridge/lib/companion/`、`packages/dsh_client` 伙伴 API/store/测试、伙伴相关测试/fixtures/工具、`docs/live2d/`、`docs/design/companion.md`、指南 19-companion 页；旧品牌展示图片 `docs/assets/`、`voxel_badge.dart`、`make_whale_island_fonts.py`、`mode_tavern.wav`、`tooling/companion/` 等。
- 迁移/保留：F040 语音从伙伴目录迁出到 `app/lib/speech/speech_voice*.dart`、`app/lib/ui/speech/speech_voice_page.dart` 与 Android `speech/SpeechVoicePlugin.kt`；Bridge 通用请求准入迁到 `lib/request-admission.js`；F044 像素桌宠、`PetTuck`、悬浮窗与基础显示/隐藏保留；F038 手机操控与 `READ_CALENDAR` 日历读取保留；F053 访问/对话天数保留；F062 许可证、第三方声明与上游署名未改。
- F060 保护：`runtime/patches/companion/` 的 20 个补丁、`series`、`pins.json`、`targetSets` 与 `runtime/locks` 保留；伙伴应用/桥/Android 入口删除，但不改写 DSH 引擎补丁链与哈希锁。Bridge 的 PDF 依赖也保留在 F060 构建链中。
- 依赖/权限：移除 `dsh_tavern`、`html`、`pointycastle`、`sqlite3` 及相应 lock 条目；Android 移除伙伴专用的 `FOREGROUND_SERVICE_MEDIA_PROJECTION`、`PACKAGE_USAGE_STATS`；保留 F038/F040/F044 所需权限与服务。
- 旧发布辅助：移除 `tooling/release/scripts/wrangler-config.mjs` 与 Cloudflare Worker/KV 读取；保留 `publish-release.sh`、R2/GitHub Releases 发布器、`site/share` 与本地分享。
- 验证：`python3 tooling/check_docs_hygiene.py`、`python3 app/tool/guide_sync.py --check`（36 files）、`python3 app/tool/l10n_merge.py --check`（112 parts / 11810 keys）、`tooling/test_check_docs_hygiene.py`、`tooling/test_build_apk_runtime.py`、`tooling/test_release_assets.py`、`tooling/release` npm tests、`site/share` tests、`sdk/plugin-kit` tests 通过。
- 分支 CI run `50861807586`（`03f7e8098`）：`Flutter analyze`、`Generated files, tooling, SDK, web`、`Dart packages`、`Android JVM`、`Android startup policy` 与其余 Flutter 分片通过；仅剩 `Runtime and bridge` 的 4 个既有基线环境/网络用例（`agent-host-claude-install` 3 个与 `direct-runtime-pty` 1 个，与 main `50834246991` 一致）以及 `Flutter 0` 的既有 `gateway_p2p_test` 偶发失败。
