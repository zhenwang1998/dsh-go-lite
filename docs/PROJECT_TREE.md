# 项目目录树

> 基线：上游 `ccch1mneyyy/dsh-Go` `main` @ `9e3c1e2`，2026-12-21。
> 基线共 12,733 个受版本控制的文件、5,123 个提交。以下为目录级结构，文件级完整列表可用 `git ls-files` 查看；本阶段仅新增 `docs/` 下审计文档。

## 1. 顶层结构

```text
dsh-go-lite/
├── app/                     Flutter 应用与多平台宿主（7,720 文件）
│   ├── lib/                 共享 Flutter 代码（1,633 个 .dart）
│   ├── android/             Android Kotlin 宿主（main 470 个 .kt）
│   ├── ios/                 iOS Swift 宿主（146 文件，73 个 .swift）
│   ├── ohos/                HarmonyOS ArkTS 宿主（181 文件）
│   ├── windows/             Windows 桌面宿主（33 文件）
│   ├── linux/               Linux 桌面宿主（11 文件）
│   ├── assets/              品牌、宠物、字体、技能、语音模型、许可文本
│   ├── shaders/             Flutter 着色器
│   ├── test/                应用单测与 golden
│   ├── integration_test/    集成测试
│   ├── tool/                代码生成与素材工具
│   └── pubspec.yaml         Flutter 依赖与版本（2.2.0+1）
├── packages/                纯 Dart 包（1,306 文件，1,084 个 .dart）
│   ├── dsh_client/          DSH Web API 客户端：RPC、Mux、Transcript、各域 API
│   ├── dsh_remote/          远程传输：SSH 之外的中继/WebRTC/Noise/备份/远程 WebUI
│   ├── dsh_tavern/          SillyTavern 兼容酒馆引擎
│   └── dartssh2/            vendored SSH 客户端（含压缩补丁）
├── runtime/                 DSH 引擎与宿主运行时（2,293 文件）
│   ├── build-runtime.sh     构建 Ubuntu 24.04 rootfs + Node + DSH 引擎
│   ├── locks/               DSH、pnpm、Ubuntu 包版本锁定
│   ├── patches/             151 个上游 DSH 补丁（series + pins.json）
│   ├── boot/                本机启动/安全模式预加载
│   ├── direct/              Android Direct 引擎 provider
│   ├── tawcroot/            PRoot 兼容补丁与构建
│   ├── root-pty/            Root 终端 PTY 原生代码
│   ├── bridge/dsh-go-bridge/ App ↔ 引擎 Bridge（/dsh-go/v1/*）
│   ├── agent-host/          独立外部 Agent Host（Node）
│   ├── media/dsh-media/     图片/视频生成 Cordis 插件
│   ├── provider-discovery/  模型供应商发现补丁生成
│   ├── session-deletion/    会话安全删除接缝
│   ├── ios/                 iOS 专属运行时
│   ├── ohos/                HarmonyOS 专属运行时
│   └── tests/               559 个运行时测试文件
├── tooling/                 构建、发布、检查与评测工具（504 文件）
│   ├── build-apk.sh         Android APK 构建
│   ├── build-desktop*       Windows / Linux 桌面构建
│   ├── ios/                 iOS 构建、通道覆盖、手机操控运行器
│   ├── ohos/                HarmonyOS 构建与门禁
│   ├── desktop/             桌面安装包脚本与资源
│   ├── whale-island/        鲸屿 3D 资源构建
│   ├── phone_task_benchmark/手机操控评测
│   └── check_*.py / test_*.py 文档卫生、运行时包、APK 检查与测试
├── services/                云端服务（200 文件）
│   ├── share-worker/        Cloudflare Worker：分享、市场、工坊、盲信箱、鲸屿认领、统计
│   └── gateway-relay/       零知识网关盲中继（Node/Docker 与 Cloudflare Workers）
├── sdk/plugin-kit/          原生插件作者 SDK（MIT，96 文件）
├── examples/plugins/        原生插件示例（MIT，94 文件）
├── market/                  插件市场目录源码、Schema 与索引（152 文件）
├── site/                    官网与托管分享页静态站（36 文件）
├── infra/forum/             Discourse 论坛部署配置（18 文件）
├── docs/                    架构、设计、指南、插件、宠物、Live2D 等文档（260 文件）
├── .github/workflows/       CI、三端构建、APK 发布与 PR 门禁（25 文件）
├── .agents/skills/          上游内部流程技能（11 文件）
├── LICENSE                  AGPL-3.0
├── THIRD_PARTY_NOTICES.md   第三方组件/字体/素材声明
├── ASSETS.md                原项目品牌与吉祥物使用条件
├── README*.md               多语言项目介绍
├── CONTRIBUTING*.md / SECURITY*.md
└── AGENTS.md / CLAUDE.md    上游开发约束
```

## 2. Flutter 层 `app/lib/`

| 目录 | 文件数 | 职责 |
|---|---:|---|
| `ui/` | 962 | 所有页面与组件，按功能域分子目录 |
| `state/` | 199 | Riverpod 状态与业务控制器 |
| `l10n/` | 687 | 6 语言 ARB 与生成代码 |
| `companion/` | 93 | 伙伴、记忆、门廊社交 |
| `tavern/` | 52 | 酒馆客户端逻辑 |
| `desktop/` | 32 | 桌面端宿主 UI/窗口/配对；其中 `dsh_presence.dart` 被移动端功能目录引用 |
| `phone/` | 29 | 手机操控 Dart 协议与状态辅助 |
| `remote/` | 22 | 远程主机、备份、远程 WebUI、SSH Agent Host 安装 |
| `plugins/` | 21 | 原生插件适配、seam、市场状态 |
| `pets/` | 20 | 桌宠包与悬浮窗 |
| `runtime/` | 17 | 本地引擎状态镜像与路径 |
| `diagnostics/` | 14 | 诊断采集与脱敏 |
| `speech/` | 14 | 语音输入/通话/TTS/ASR |
| `voice/` | 12 | 语音模型与音频控制 |
| `ui_config/` | 13 | `ui.json` 解析与 schema |
| `links/` | 10 | 深链与分享导入 |
| `themes/` | 10 | 主题包与强调色 |
| `update/` | 10 | 应用更新 |
| `forum/` | 10 | 论坛（Discourse）客户端 |
| `share_code/` / `share_hosted/` | 19 / 5 | 分享码脱敏导出、端到端加密托管链接 |
| `launch/` / `notify/` / `wallpaper/` | 8 / 6 / 7 | 启动入口、通知、壁纸 |
| `whale_island/` | 4 | 鲸屿 3D 盒庭 |
| `workshop/` | 8 | 创意工坊 |
| `usage/` | 4 | 匿名使用统计 |
| `feel/` / `performance/` / `media/` / `secrets/` / `clipboard/` | 2 / 3 / 4 / 1 / 3 | 触感、性能、媒体、安全存储、剪贴板 |
| `root/` | 2 | Root 门控终端 Dart 层 |
| 顶层文件 | — | `main.dart`、`app.dart` |

### `app/lib/ui/` 页面域

`access/`、`account/`、`agents/`、`bots/`、`chat/`（202 文件）、`common/`、`community/`、`companion/`、`cordis/`、`engine/`、`engine_settings/`、`features/`、`files/`、`forum/`、`fx/`、`hive/`、`launch/`、`modes/`、`notify/`、`onboarding/`、`pets/`、`phone/`、`plugins/`（79 文件）、`providers/`、`remote/`（44 文件）、`replay/`、`root/`、`safe_mode/`、`session/`、`settings/`（52 文件）、`share/`、`share_code/`、`share_hosted/`、`shell/`、`speech/`、`star/`、`tavern/`（67 文件）、`terminal/`、`theme/`、`update/`、`wallpaper/`、`web/`、`whale_island/`、`workshop/`、`workspace/`。

## 3. Android 原生层 `app/android/`

- 包名/命名空间：`io.github.ccch1mneyyy.dsh_app`
- `minSdk = 26`（Android 8.0）、`targetSdk = 28`（为允许 rootfs 内二进制执行而保留）、`compileSdk` 跟随 Flutter
- ABI flavor：`arm64`（arm64-v8a）、`x64`（x86_64）
- 版本名：`2.2.0`（版本码由构建脚本按分钟生成）

`app/android/app/src/main/kotlin/io/github/ccch1mneyyy/dsh_app/` 下共 470 个 `.kt`（另有 507 个单测、11 个 androidTest）：

| 包 | 文件数 | 职责 |
|---|---:|---|
| `phone/` | 241 | 手机操控：无障碍、Shizuku/ADB、OCR、浮层、安全门、任务、屏幕投影 |
| `runtime/` | 45 | 本地引擎启动/停止/安装/升级、PRoot/Direct/tawcroot、PTY、服务 |
| `files/` | 26 | SAF/文件访问、DocumentProvider |
| `companion/` | 26 | 伙伴通知监听、提醒、常驻、助手服务、小组件 |
| `pet/` | 24 | 桌宠悬浮窗与渲染 |
| `update/` | 15 | APK 自更新、增量包、签名校验 |
| `nativemedia/` | 15 | 原生媒体预览/播放 |
| `root/` | 10 | Root 门控、UID 0 PTY |
| `notify/` | 7 | 通知通道、动作、定时器 |
| `diagnostics/` | 6 | 诊断通道 |
| `voice/` / `speech/` | 5 / 4 | 语音通话与语音识别 |
| `shortcuts/` / `performance/` | 5 / 5 | 快捷方式、刷新率/性能 |
| `share/` / `launch/` / `icons/` | 4 / 4 / 4 | 分享、启动、启动图标/图片快捷方式 |
| `media/` / `links/` / `islands/` | 3 / 3 / 3 | 媒体、深链、Web 岛屿 |
| `web/` / `nativefiles/` / `mlkit/` | 2 / 2 / 2 | Web 文件、原生文件、OCR |
| `usage/` / `tile/` / `theme/` / `text/` / `remote/` / `i18n/` / `feel/` | 各 1 | 统计、快捷设置磁贴、动态取色、文本、远程后台、国际化、触感 |
| 顶层 | — | `DshFlutterEngine.kt`、`MainActivity.kt` |

## 4. 运行时 `runtime/`

- 引擎：DSH `0.3.0-rc.2`、Node `24.22.3`、Ubuntu 24.04 rootfs（arm64/amd64 锁文件）
- 补丁：`runtime/patches/` 共 151 个 `.diff`（含 20 个 companion 补丁、32 个 ohos 补丁）；`series` 154 行，`pins.json` 记录前后像与 `targetSets`
- Bridge：`runtime/bridge/dsh-go-bridge`（MIT），HTTP/WS `/dsh-go/v1/*`，同时被 Android/iOS/OHOS 使用
- Agent Host：`runtime/agent-host`（AGPL-3.0），独立 Node 进程，供远程电脑安装
- 媒体插件：`runtime/media/dsh-media`（MIT）
- 平台专属：`runtime/ios/`、`runtime/ohos/`；Android 使用 `runtime/boot/`、`runtime/direct/`、`runtime/tawcroot/`、`runtime/root-pty/`
- 测试：`runtime/tests/` 559 个文件

## 5. 多平台文件量对照

| 平台 | 目录 | 文件数 | 说明 |
|---|---|---:|---|
| Android | `app/android/` | 1,258 | 本次目标平台 |
| iOS | `app/ios/`、`runtime/ios/`、`tooling/ios/` | 146 + 78 + 153 | 删除候选，先审计共享引用 |
| HarmonyOS | `app/ohos/`、`runtime/ohos/`、`tooling/ohos/` | 181 + 331 + 248 | 非 Android 候选 |
| Windows/Linux | `app/windows/`、`app/linux/`、`tooling/desktop/`、`app/lib/desktop/` | 33 + 11 + 32 + 32 | 非 Android 候选；`app/lib/desktop` 有共享引用 |

## 6. 文档与工作流

- `docs/architecture.md`：上游架构地图与功能垂线矩阵（最重要的入口文档）
- `docs/design/`：桥契约、原生插件、手机操控、伙伴、酒馆、分享、工坊、鲸屿等设计
- `docs/guide/`：用户指南（中/英/鸿蒙），会同步到 `app/assets/skills/dsh-go-guide`
- `docs/plugins/`、`docs/pets/`、`docs/live2d/`：生态作者指南
- `.github/workflows/`：`ci.yml`、`release-apk.yml`、`runtime.yml`、`tawcroot-compat.yml`、`ios-*.yml`、`ohos-*.yml`、`desktop-linux.yml`、`pr-gate.yml` 等

> 未修改任何目录；仅新增本目录下的审计文档。完整文件清单请以 `git ls-files` 为准。
