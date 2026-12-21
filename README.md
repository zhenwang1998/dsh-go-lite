# DSH Go Lite

**Android Native AI Agent Client**

DSH Go Lite 是一个面向 Android 的原生 AI Agent 客户端，以 DSH Engine 为核心，提供对话、工具调用、MCP、技能、子代理、工作区、终端和自动化任务等能力，同时提供 Android 手机操控和轻量桌宠交互。

项目坚持 **Android-first、Local-first、Core-first**：只以 Android 为正式客户端目标平台，核心 Agent 能力优先在本地运行，优先保障 DSH Engine、Bridge 和 Agent 核心链路，减少非必要平台、云端服务和外围生态。

> 当前仓库工作分支为 `cleanup/remove-github-auth-readme`。本文描述该分支上的状态；第二批云端清理和本阶段 GitHub 登录移除尚未合并到 `main` 前，不应把工作分支能力当作 `main` 已交付能力。

## 1. 项目介绍

DSH Go Lite 解决的问题是：在 Android 手机上直接运行和操作一个完整的 Agent 工作环境，而不是只提供一个聊天窗口。客户端把 DSH Engine、工具调用、工作区、终端、MCP 和本地插件串到原生移动界面中；需要时再通过 SSH 使用远程主机。

设计原则：

- **Android-first**：Android 是唯一正式客户端目标；iOS、HarmonyOS、Windows/Linux 桌面端已从本仓库清理。
- **Local-first**：本地对话、工具、工作区、插件和 Agent 运行优先在手机端完成；不要求登录云端账号。
- **Core-first**：F060 的 DSH Engine、Bridge 和兼容层是最高优先级保护范围。
- **Minimal dependencies**：不重新引入云端账号中心、Gateway Relay 或已移除的共享服务。
- **Security-first**：工具调用按权限和审批执行；手机操控按需授权，不默认授予高权限。

## 2. 核心功能

| 功能 | 当前状态 | 说明 |
|---|---|---|
| Android 原生客户端 | 已实现 | Flutter UI + Android Kotlin 原生能力，applicationId 保持 `io.github.ccch1mneyyy.dsh_app` |
| DSH Engine | 已集成 | 内置 DSH `0.3.0-rc.2` 运行时，Android Node.js `24.22.3`；核心保护范围 F060 |
| Bridge 与兼容层 | 已集成 | App ↔ 本机/远程主机的 HTTP/WS 桥接与协议兼容层；不绕过 Bridge |
| 对话与会话管理 | 已实现 | 会话列表、消息流、历史、恢复、分支/重命名等 |
| 模型配置 | 已实现 | 模型提供商、API Key/凭据、模型与思考深度等配置 |
| Agent 工具调用 | 已实现 | DSH Agent 工具、工具结果、后台任务与子代理 |
| 人工审批与权限 | 已实现 | 工具审批、权限模式、计划模式和风险确认 |
| MCP | 已实现 | 自定义 MCP 服务器与主机侧 MCP 配置；具体连接器能力以当前 UI 为准 |
| 技能系统 | 已实现 | 技能目录、斜杠命令、Agent 预设 |
| 子代理 | 已实现 | 子代理/团队页面与任务板；旧社区生态不在本文范围 |
| 工作区 | 已实现 | 工作区、文件浏览、附件与会话文件引用 |
| 终端 | 已实现 | 会话终端、后台作业；本机 PTY 依赖 Android 运行时 |
| 任务调度/自动化 | 已实现（按配置） | 定时任务与调度编辑；DS Bot 等旧外围能力不在本阶段承诺 |
| Android 手机操控 F038 | 已实现，按需授权 | 无障碍、Shizuku/ADB、OCR、基础屏幕操作、Agent 工具与安全审批 |
| Android 桌宠 F044 | 已实现 | 悬浮窗状态宠物、基础动画、显示/隐藏、点击唤起对话 |
| 本地插件 | 已实现 | 原生插件 SDK、本地插件安装/配置；社区目录为可选来源 |
| SSH 远程连接 | 已实现 | 通过 SSH 连接远程主机；仅此远程连接方式在本文承诺 |
| 文件附件 | 已实现 | 选择/上传文件与对话附件 |
| 语音输入与朗读 | 已实现 | 语音输入、朗读与相关权限按需申请 |
| GitHub Releases 匿名更新 | 保留 | 公开版本信息和 APK 更新不要求 GitHub 登录或 Token |

未在本文列出的旧 Live2D 伙伴、Tavern、论坛/社区、在线创意工坊、云端账号/设备中心等生态，不属于当前阶段的功能承诺；部分遗留模块仍待后续清理，见“当前状态”。

## 3. 产品设计原则

### Android-first

只维护 Android 正式客户端。其他平台的源码、构建工作流和专属宿主已在第一批清理中删除；共享 Dart 中残留的平台分支仍需逐项审计。

### Local-first

核心 Agent 能力优先在本机运行；本地模型配置、工具、工作区、终端、插件和手机操控不依赖 GitHub 登录或项目云端账号。模型请求本身会发往用户配置的模型提供商，不能承诺绝对离线。

### Minimal dependencies

第二批已删除 `services/gateway-relay/`、`services/share-worker/` 及其依赖客户端；不重新引入 OAuth、云端账号中心、Gateway Relay、托管分享或在线统计。

### Security-first

- 工具调用遵循 DSH 的权限/审批机制。
- 手机操控的无障碍、Shizuku/ADB、OCR 和系统操作按需授权，不默认授予高权限。
- 敏感步骤和人工确认边界不得绕过。
- 本地凭据存放在设备安全存储中；日志脱敏逻辑保留。

### Core-first

F060（DSH Engine、Bridge 与兼容层）、F038（手机操控）、F044（桌宠）、F062（许可证与声明）为保护范围。外围生态清理不得破坏 Android 核心运行链路。

## 4. 架构说明

```text
Android Flutter App
  ├─ 原生界面、会话/工作区/终端/设置/手机操控/桌宠 UI
  ├─ Riverpod 状态与本地数据
  └─ Android Kotlin 原生层（运行时、无障碍/Shizuku/ADB、悬浮窗、更新）
            │
            ▼
      Bridge（HTTP/WS，/dsh-go/v1/*）
            │
            ├─ 本机 DSH Engine（Node.js 24.22.3 + DSH 0.3.0-rc.2）
            │    └─ DSH 补丁链、工具、MCP、技能、子代理、调度
            ├─ SSH 远程主机（保留的远程连接）
            └─ 原生插件 / 本地 pack / 附件与终端
```

- **Android 客户端**：`app/lib/`（Flutter/Dart）与 `app/android/`（Kotlin、Manifest、Gradle、原生服务）。
- **DSH Engine**：`runtime/` 下的运行时构建、rootfs、启动与补丁链；核心版本由 `runtime/build-runtime.sh` 和 lock 决定。
- **Bridge**：`runtime/bridge/dsh-go-bridge/`；App 通过 Bridge 访问 Agent、工具、文件、终端和手机操控能力。
- **Agent 运行链路**：DSH Engine 的 AgentLoop、工具注册表、审批/权限、会话事件，经 Bridge 投影到 App。
- **工具调用链路**：模型 → DSH 工具/审批 → Bridge → 本机能力或 Android 原生工具 → 结果回到会话。
- **本地插件**：`sdk/plugin-kit/` 定义原生插件协议；App 侧实现位于 `app/lib/plugins/` 与 `runtime/bridge/dsh-go-bridge/lib/native/`。
- **MCP**：DSH/MCP 客户端与 App 的 MCP 配置页；具体服务器由用户配置。
- **手机操控**：`app/android/.../phone/`（无障碍、Shizuku/ADB、OCR、安全门）与 `app/lib/phone/`。
- **桌宠**：`app/lib/ui/pets/` 与 Android 悬浮窗原生层。

架构细节与保护边界见 [docs/architecture.md](docs/architecture.md)、[docs/DSH_CORE_PROTECTION.md](docs/DSH_CORE_PROTECTION.md)。

## 5. 安装与运行

### 环境要求

- Linux x86_64 构建主机（推荐）；JDK 17、Flutter `3.47.7`、Android SDK/NDK、Node.js `24.22.3`。
- 运行设备：Android 8.0+，APK 按 ABI 选择 `arm64`（真机）或 `x64`（模拟器）。
- 运行时依赖由 `tooling/setup-toolchain.sh` 和 `runtime/build-runtime.sh` 准备；普通 App 开发不需要维护者签名密钥或生产凭据。

### 从源码构建 Android

```bash
git clone https://github.com/zhenwang1998/dsh-go-lite.git
cd dsh-go-lite
bash tooling/setup-toolchain.sh && source tooling/env.sh
bash runtime/build-runtime.sh arm64-v8a
bash tooling/build-apk.sh -f arm64 --no-companion
```

- 模拟器可将 `arm64-v8a`/`arm64` 替换为 `x86_64`/`x64`。
- 产物：`app/build/app/outputs/flutter-apk/app-arm64-release.apk`（没有签名配置时使用调试签名）。
- 安装：`adb install -r app/build/app/outputs/flutter-apk/app-arm64-release.apk`。
- `--no-companion` 构建不打包旧 Live2D 伙伴素材包；核心 Agent 功能不依赖该素材包。
- 其他构建选项见 `bash tooling/build-apk.sh --help`。

### 首次启动

首次启动可选择本机运行、远程 SSH 主机或其他受支持模式。手机操控、桌宠、通知等权限均在用户实际进入对应功能时按需申请；拒绝权限不会阻塞普通对话和本地 Agent。

## 6. 手机操控（F038）

手机操控是 Android 专属的可选工具能力：

- **无障碍**：读取当前界面并执行基础操作。
- **Shizuku/ADB**：在用户主动授权或连接 ADB 后提供更强操作能力。
- **OCR**：本机文字识别（按需初始化，具体 SDK 与数据说明见用户指南）。
- **基础屏幕操作**：点击、滑动、输入等由工具执行，受安全门约束。
- **Agent 工具调用**：手机操控以 DSH 工具形式接入，可由模型调用。
- **操作审批**：敏感操作、登录/支付等步骤按安全策略拦截或要求确认。
- **权限边界**：不默认授予高权限；关闭手机操控后不影响普通对话、本地 Agent 和 SSH。

具体权限、Shizuku/ADB 配置和限制见用户指南与 `docs/design/phone-control.md`。

## 7. 桌宠（F044）

桌宠是 Android 轻量交互，不是完整桌面宠物平台：

- Android 悬浮窗显示。
- 基础动画与状态切换。
- 显示和隐藏。
- 点击唤起 DSH 对话。
- 按需申请悬浮窗等 Android 权限。

**不包含 Live2D 伙伴生态**：F044 的桌宠能力不依赖 Live2D 模型、素材市场或伙伴社交；旧 Live2D 伙伴/工坊模块不在本文功能承诺内，相关遗留清理见清理基线。

## 8. 远程连接

本阶段保留并验证的远程连接方式是 **SSH**：连接远程主机后，在远程工作区执行 Agent、文件、终端等操作；认证方式以主机编辑页为准。

不再宣传或依赖已删除的 Gateway Relay、WebRTC 路径、云端账号/设备中心或共享服务。DSH Remote/账号设备等旧模块不在本阶段功能承诺内，后续如需处理会单独评估。

## 9. 隐私与安全

- **本地数据**：会话、设置、工作区、插件和本地 pack 主要保存在设备/本地主机；具体清理和备份行为以 App 内说明为准。
- **网络请求**：模型请求发送到用户配置的模型提供商；MCP/连接器会按其配置访问外部服务；GitHub 公开 API（更新、公开 PR 查询）会访问 GitHub，匿名请求可能受到 GitHub 限流。
- **GitHub 登录**：本版本已移除 GitHub OAuth/Device Flow、GitHub 账号缓存、Token 输入和账号绑定；不需要 GitHub 登录即可使用核心功能。
- **GitHub 公开资源**：保留 GitHub Releases 稳定版匿名更新、公开版本信息和公开 PR/仓库查询；不要求用户提供 GitHub Token。
- **不存在项目云端账号体系**：不收集匿名使用统计，不要求云端账号；旧 share-worker 相关客户端已移除。
- **权限边界**：工具、手机操控、文件、通知和悬浮窗均按需授权；手机操控敏感操作需要审批/安全门。
- **不能承诺绝对离线**：本地 Agent 核心可以本地运行，但模型推理和用户配置的外部服务可能产生网络请求。

## 10. 项目结构

```text
app/                 Android Flutter 客户端与 Kotlin 原生层
runtime/             本机 DSH Engine、rootfs、启动、补丁与 Bridge
packages/            Dart 通信/SSH/酒馆等包（按当前代码保留）
sdk/plugin-kit/      原生插件作者 SDK 与 schema
tooling/             构建、打包、发布、文档检查与手机评测工具
docs/                架构、设计、用户指南、清理基线与许可证索引
market/              上游市场目录/协议资料（非 App 在线市场）
site/                网站与分享落地页静态资源（非本阶段重点）
infra/               论坛等部署资料（非 App 账号体系）
```

主要源码入口：`app/lib/main.dart`、`app/lib/app.dart`、`app/android/`、`runtime/build-runtime.sh`、`tooling/build-apk.sh`。

## 11. 当前状态

### 已完成

- 第一批：删除 iOS、HarmonyOS、Windows/Linux 桌面平台代码及专属工作流。
- 第二批：删除 `services/gateway-relay/`、`services/share-worker/`；移除云端托管分享、匿名统计、在线创意工坊、社交/鲸屿/品牌彩蛋及其客户端。
- 第二批客户端收尾：移除 F025 互动统计/点赞客户端；保留本地分享码、回放、本地 pack、GitHub Releases 稳定更新和社区目录。
- 本阶段：移除 GitHub 登录/账号认证体系（OAuth Device Flow、账号缓存、登录页、PR 私有仓库登录、Gist Token 上传），PR 面板改为匿名公开访问。
- 保护项：F060、F038、F044、F062 保留；根目录 `LICENSE`、`THIRD_PARTY_NOTICES.md`、`ASSETS.md` 未删除或篡改。

### 已知问题

- 完整 CI 仍存在历史基线失败：`Runtime` 的 4 个单测/replay 失败，以及 gateway P2P relay→p2p 偶发用例；其余 Flutter/Android 构建与测试分片以最新 CI 结果为准。
- 本机环境没有 Flutter/Android SDK；本阶段验证依赖 GitHub Actions 与静态检查，真机回归仍需在设备上补做。
- 本阶段工作分支及第二批清理尚未合并 `main`；合并前需按仓库流程评审并复验。

### 尚未完成/暂缓

- 旧 Live2D 伙伴/蜂巢、Tavern、论坛/社区、市场目录与站点部署等外围生态的后续清理。
- F053 访问/对话天数按既定决定暂留。
- 旧多语言 README 已不再作为当前产品说明；本文是唯一主 README。
- 应用内部分未使用 l10n 文案仍保留生成键，后续统一清理。

## 12. 上游与许可证

- **上游作者/来源**：`ccch1mneyyy`，上游项目 <https://github.com/ccch1mneyyy/dsh-Go>。
- **本仓库**：<https://github.com/zhenwang1998/dsh-go-lite>。
- **许可证**：根目录代码按 **AGPL-3.0** 保留；`sdk/plugin-kit` 与 `examples/plugins/*` 按各自目录许可证保留；第三方组件、字体和图标许可见 `THIRD_PARTY_NOTICES.md`、`ASSETS.md` 与各子目录 `LICENSE`。
- 上游名称、Logo、吉祥物等品牌素材的授权边界见 `ASSETS.md`；不得因本清理删除或篡改版权、第三方声明和许可证文件。

---

**DSH Go Lite** · Android Native AI Agent Client · Android-first · Local-first · Core-first
