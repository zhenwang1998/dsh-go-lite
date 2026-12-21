# DSH Go Lite

[English](README.md) | **简体中文**

**Android 原生 AI Agent 客户端**

DSH Go Lite 是围绕 DSH Engine 构建的 Android 原生 AI Agent 客户端，把对话、工具调用、MCP、技能、子代理、工作区、终端、调度、本地插件、Android 手机操控和轻量桌宠整合到原生 Android 体验中。

项目坚持 **Android-first、Local-first、Core-first**：Android 是唯一受支持的客户端平台，核心 Agent 工作应尽可能在本地运行，DSH Engine、Bridge 与兼容层是最高优先级保护范围。

> **当前仓库状态：** 默认分支为 `main`，最新报告提交为 `32da2303d`。第二批与第三阶段清理分支均已整合进 `main`。项目**尚未达到发布就绪状态**；见[项目状态](#13-项目状态)。

## 1. 概览

DSH Go Lite 解决的问题是：在 Android 手机上直接运行和操作一个完整的 Agent 工作环境，而不是只提供一个聊天窗口。客户端把 DSH Engine、工具调用、工作区、终端、MCP 和本地插件串到原生移动界面中；需要时，SSH 主机可以提供额外的远程能力。

| 标识 | 值 |
|---|---|
| 产品名称 | **DSH Go Lite** |
| 仓库 | `dsh-go-lite` |
| Android `applicationId` | `io.github.ccch1mneyyy.dsh_app` |
| 上游项目 | `ccch1mneyyy/dsh-Go` |
| 默认分支 | `main` |
| 最新报告的 main | `49599c69b` |

## 2. 原则

### Android-first

Android 是唯一受支持的客户端目标。iOS、HarmonyOS、Windows 和 Linux 桌面客户端代码及专属宿主工作流已在跨平台清理中删除。共享 Dart 中残留的平台分支仍需逐项审计。

### Local-first

核心 Agent 能力应尽可能在本地运行。本地模型配置、工具、工作区、终端、插件和手机操控不依赖 GitHub 登录或产品云端账号。模型请求仍会发往用户配置的模型提供商，因此项目不承诺绝对离线运行。

### Core-first

DSH Engine、Bridge 与兼容层（F060）是最高优先级保护范围。手机操控（F038）、桌宠与悬浮窗（F044）、许可证与声明（F062）同样受保护。外围生态清理不得破坏 Android 核心运行链路。

### 最小依赖

项目不恢复 GitHub OAuth、产品账号体系、Gateway Relay、share-worker、托管分享、云端账号或设备中心、云端同步或远程 WebUI。已删除的在线与社交外围功能不属于当前产品范围。

### 安全优先

- 工具调用遵循 DSH 的权限与审批规则。
- 手机操控仅在需要时申请无障碍、Shizuku/ADB、OCR 和系统能力；不默认授予高权限。
- 敏感步骤和人工审批边界不得绕过。
- 本地凭据存放在设备安全存储中；日志脱敏逻辑保留。

## 3. 范围与非目标

以下内容明确不在当前范围内，且不得作为本项目的一部分恢复：

- GitHub OAuth、GitHub 登录、GitHub 账号绑定、Token 存储，以及 PR 私有仓库登录。
- Gist Token 输入与 Gist 上传。既有 Gist 分享链接仍可匿名读取。
- Gateway Relay、share-worker、托管分享，以及已移除的云端分享客户端。
- 产品账号中心、设备中心、云端同步与远程 WebUI。
- 已移除的在线社交和外围生态，包括旧 Live2D 伙伴与酒馆体验。

部分遗留模块和本地化字符串仍然存在，列在[剩余工作与下一阶段](#剩余工作与下一阶段)中。它们不得被视为已完成的清理。

## 4. 核心功能

| 功能 | 当前状态 | 说明 |
|---|---|---|
| Android 原生客户端 | 已实现 | Flutter UI 与 Android Kotlin 能力；`applicationId` 保持 `io.github.ccch1mneyyy.dsh_app` |
| DSH Engine 与 Bridge | 已实现 | DSH `0.3.0-rc.2` 运行时与 Node.js `24.22.3`；F060 保护范围 |
| 对话与会话管理 | 已实现 | 会话列表、消息流、历史、恢复、分支与重命名 |
| 模型配置 | 已实现 | 模型提供商、API Key/凭据、模型与思考深度 |
| Agent 工具调用 | 已实现 | DSH Agent 工具、工具结果、后台任务与子代理 |
| 人工审批与权限 | 已实现 | 工具审批、权限模式、计划模式与风险确认 |
| MCP | 已实现 | 自定义 MCP 服务器与主机侧 MCP 配置；可用连接器以当前 UI 为准 |
| 技能系统 | 已实现 | 技能目录、斜杠命令与 Agent 预设 |
| 子代理 | 已实现 | 子代理与团队页面及任务板；已移除外围功能不在范围内 |
| 工作区 | 已实现 | 工作区、文件浏览、附件与会话文件引用 |
| 终端 | 已实现 | 会话终端与后台作业；本机 PTY 支持取决于 Android 运行时 |
| 调度与自动化 | 按配置实现 | 定时任务与调度编辑；已移除的 DS Bot 等外围功能不作承诺 |
| Android 手机操控（F038） | 已实现，按需授权 | 无障碍、Shizuku/ADB、OCR、基础屏幕操作、Agent 工具、安全门与审批 |
| Android 桌宠（F044） | 已实现 | 悬浮窗桌宠、基础动画、显示/隐藏与点击唤起对话 |
| 本地插件 | 已实现 | 原生插件 SDK、本地插件安装与配置；可选公开插件索引 |
| SSH 远程连接 | 已实现 | 通过 SSH 连接远程主机；这是当前范围内受支持的远程连接方式 |
| 文件附件 | 已实现 | 选择与上传文件作为对话附件 |
| 语音输入与朗读 | 已实现 | 语音输入、朗读及相关权限按需申请 |
| 本地分享 | 保留 | 本地分享码、文件、回放与本地 pack |
| GitHub Releases 匿名更新 | 保留 | 公开版本信息和 APK 更新不要求 GitHub 登录或 Token |
| 匿名公开 PR 查询 | 保留 | 公开 PR 元数据与检查以匿名方式查询，受 GitHub 限流约束 |
| 访问/对话天数（F053 子集） | 保留 | 访问/对话天数子集继续保留在范围内 |
| 许可证与声明（F062） | 保留 | 许可证、上游署名与第三方声明必须保持完整 |

## 5. 架构

```text
Android Flutter App
  ├─ Native UI: sessions, workspaces, terminal, settings, phone control, pet
  ├─ Riverpod state and local data
  └─ Android Kotlin native layer (runtime, accessibility/Shizuku/ADB, floating window, updates)
            │
            ▼
      Bridge (HTTP/WS, /dsh-go/v1/*)
            │
            ├─ Local DSH Engine (Node.js 24.22.3 + DSH 0.3.0-rc.2)
            │    └─ DSH patch chain, tools, MCP, skills, sub-agents, scheduling
            ├─ SSH remote hosts (the supported remote connection)
            └─ Native plugins / local packs / attachments and terminal
```

- **Android 客户端**：`app/lib/`（Flutter/Dart）与 `app/android/`（Kotlin、Manifest、Gradle、原生服务）。
- **DSH Engine**：`runtime/` 下的运行时构建、rootfs、启动与补丁链；核心版本由 `runtime/build-runtime.sh` 和锁文件决定。
- **Bridge**：`runtime/bridge/dsh-go-bridge/`；App 通过 Bridge 访问 Agent、工具、文件、终端与手机操控能力。
- **Agent 链路**：DSH Engine 的 AgentLoop、工具注册表、审批/权限与会话事件经 Bridge 投影到 App。
- **工具调用链路**：模型 → DSH 工具/审批 → Bridge → 本机能力或 Android 原生工具 → 结果返回会话。
- **本地插件**：`sdk/plugin-kit/` 定义原生插件协议；App 侧实现位于 `app/lib/plugins/` 与 `runtime/bridge/dsh-go-bridge/lib/native/`。
- **MCP**：DSH/MCP 客户端与 App 的 MCP 配置页；实际服务器由用户配置。
- **手机操控**：`app/android/.../phone/`（无障碍、Shizuku/ADB、OCR、安全门）与 `app/lib/phone/`。
- **桌宠**：`app/lib/ui/pets/` 与 Android 悬浮窗原生层。

架构细节与保护边界见 [docs/architecture.md](docs/architecture.md) 与 [docs/DSH_CORE_PROTECTION.md](docs/DSH_CORE_PROTECTION.md)。

## 6. 安装与构建

### 环境要求

- Linux x86_64 构建主机（推荐）；JDK 17、Flutter `3.47.7`、Gradle `9.3.1`、Android SDK Platform 36 / Build-Tools `36.0.0`、NDK `28.2.13676358`、CMake `3.22.1` 与 Node.js `24.22.3`。
- 设备：Android 8.0+；真机选择 `arm64`，模拟器选择 `x64`。
- 运行时依赖由 `tooling/setup-toolchain.sh` 与 `runtime/build-runtime.sh` 准备；普通 App 开发不需要维护者签名密钥或生产凭据。

### 从源码构建 Android

```bash
git clone https://github.com/zhenwang1998/dsh-go-lite.git
cd dsh-go-lite
bash tooling/setup-toolchain.sh && source tooling/env.sh
bash runtime/build-runtime.sh arm64-v8a
bash tooling/build-apk.sh -f arm64
```

- 模拟器可将 `arm64-v8a`/`arm64` 替换为 `x86_64`/`x64`。
- 产物：`app/build/app/outputs/flutter-apk/app-arm64-release.apk`（release 构建必须提供 release 签名配置）。
- 安装：`adb install -r app/build/app/outputs/flutter-apk/app-arm64-release.apk`。
- release 构建必须提供完整的 `app/android/key.properties` 签名配置；缺少密钥材料会直接构建失败，不会回退到 debug 密钥。
- 本地 release 签名请将 `app/android/key.properties.example` 复制为 `app/android/key.properties`，填写 keystore 路径、密码和别名；真实文件与密钥不得提交。debug 构建不需要该文件，继续使用 debug 密钥。
- 其他构建选项：`bash tooling/build-apk.sh --help`。

这些是文档中列出的构建命令。当前 main 状态下的实际 APK 构建尚未验证；见[尚未验证](#尚未验证)。

### 首次启动

首次启动可以使用本机运行时、远程 SSH 主机或其他受支持模式。手机操控、桌宠、通知及相关权限仅在用户实际进入对应功能时申请。拒绝权限不会阻塞普通对话或本地 Agent。

## 7. Android 手机操控（F038）

手机操控是 Android 专属的可选工具能力：

- **无障碍**：读取当前界面并执行基础操作。
- **Shizuku/ADB**：用户授权或连接 ADB 后提供更强操作支持。
- **OCR**：本机文字识别，按需初始化；SDK 与数据说明见用户指南。
- **基础屏幕操作**：点击、滑动与输入通过工具执行，并受安全门约束。
- **Agent 工具调用**：手机操控以 DSH 工具形式暴露，可由模型调用。
- **审批**：敏感操作、登录、支付等步骤按安全策略拦截或要求确认。
- **权限边界**：不默认授予高权限。关闭手机操控不影响普通对话、本地 Agent 或 SSH。

权限细节、Shizuku/ADB 配置与限制见用户指南及 `docs/design/phone-control.md`。

## 8. 桌宠与悬浮窗（F044）

桌宠是 Android 轻量交互，不是完整桌面宠物平台：

- Android 悬浮窗显示。
- 基础动画与状态切换。
- 显示与隐藏。
- 点击唤起 DSH 对话。
- 悬浮窗及相关 Android 权限按需申请。

**不包含 Live2D 伙伴生态。** F044 不依赖 Live2D 模型、素材市场或伙伴社交功能。旧 Live2D 伙伴模块不在当前功能承诺内；其遗留清理记录在清理基线及[剩余工作与下一阶段](#剩余工作与下一阶段)中。

## 9. DSH Engine 与 Bridge（F060）

DSH Engine 与 Bridge 是核心运行时链路，也是最高优先级保护范围：

- **DSH Engine**：本地 Agent 运行时，由 `runtime/` 构建，使用 Node.js `24.22.3` 与 DSH `0.3.0-rc.2`；确切版本由运行时构建和锁文件控制。
- **Bridge**：`runtime/bridge/dsh-go-bridge/` 提供 App 使用的 HTTP/WS 契约，包括 `/dsh-go/v1/*`。
- **补丁链**：DSH 补丁与兼容层保留；工具调用、MCP、技能、子代理、调度与 Android 原生能力都通过该链路访问。
- **保护规则**：外围或云端功能清理不得删除、替换或绕过 Engine、Bridge 或兼容层。

Runtime/Bridge/Memory Replay 测试存在已知历史失败；见[已知历史失败](#已知历史失败)。这是尚未解决的测试套件问题，不是放弃受保护运行时链路的理由。

## 10. 远程连接

当前范围内受支持的远程连接方式是 **SSH**：连接远程主机后，在远程工作区执行 Agent、文件操作、终端及相关工作。认证方式在主机编辑页配置。

Gateway Relay、share-worker、产品账号/设备中心、云端同步、托管分享与远程 WebUI 不属于当前产品范围，不得恢复。DSH Remote 及类似遗留模块不在本阶段功能承诺内；如未来重新评估，需要单独决策。

## 11. 隐私与安全

- **本地数据**：对话、设置、工作区、插件与本地 pack 主要存储在设备或本地主机；具体清理与备份行为以 App 内说明为准。
- **网络请求**：模型请求发送到用户配置的模型提供商；MCP/连接器按其配置访问外部服务；匿名 GitHub 公开 API 请求（更新与公开 PR 查询）可能受到 GitHub 限流。
- **GitHub 登录**：GitHub OAuth/Device Flow、GitHub 账号缓存、Token 输入与账号绑定已移除。核心功能不需要 GitHub 登录。
- **GitHub 公开资源**：保留 GitHub Releases 匿名稳定更新、公开版本信息与公开 PR/仓库查询。用户不需要提供 GitHub Token。
- **不存在产品云端账号体系**：App 不要求产品云端账号，也不收集匿名使用统计。旧 share-worker 客户端已移除。
- **权限边界**：工具、手机操控、文件、通知与悬浮窗按需授权；手机操控的敏感操作需要审批或安全门。
- **不承诺绝对离线**：本地 Agent 核心可以在本地运行，但模型推理和用户配置的外部服务可能需要网络访问。

## 12. 项目结构

```text
app/                 Android Flutter client and Kotlin native layer
runtime/             Local DSH Engine, rootfs, startup, patches, and Bridge
packages/            Dart communication and SSH packages retained by the current code
sdk/plugin-kit/      Native plugin author SDK and schema
tooling/             Build, packaging, release, documentation checks, and phone evaluation tools
docs/                Architecture, design, user guides, cleanup baseline, and license index
site/share/          Static share landing-page resources
```

主要入口：`app/lib/main.dart`、`app/lib/app.dart`、`app/android/`、`runtime/build-runtime.sh`、`tooling/build-apk.sh`。

## 13. 项目状态

### 当前状态

- 默认分支：`main`。
- 最新报告的 main：`49599c69b`。
- 第二批与第三阶段清理分支已整合进 `main`，并作为历史分支保留。
- 项目**尚未达到发布就绪状态**。下面的剩余工作仍未完成，不得描述为已完成。

### 已完成里程碑

1. **跨平台清理**：删除 iOS、HarmonyOS、Windows 与 Linux 桌面客户端代码及专属工作流。
2. **云端基础设施与外围生态清理**：删除 `services/gateway-relay/` 与 `services/share-worker/`，以及托管分享、匿名统计、旧在线内容/社交/品牌彩蛋及其客户端。同时移除 F025 互动统计/点赞客户端。保留本地分享码、回放、本地 pack、GitHub Releases 匿名更新与可选公开插件索引。
3. **GitHub 登录移除**：移除 GitHub OAuth Device Flow、账号状态与 Token 缓存、登录页、PR 私有仓库登录与 Gist Token 上传。PR 面板改为匿名公开访问。
4. **README 与项目文档更新**：更新项目文档、用户指南、清理基线、功能决策与这份英文优先的双语 README。F060、F038、F044、F062 等保护项保留；根目录 `LICENSE`、`THIRD_PARTY_NOTICES.md` 与 `ASSETS.md` 未被删除或篡改。
5. **品牌与外围生态清理（第三批）**：移除原官网、市场与论坛部署，遗留论坛/社区模块，酒馆引擎与界面，Live2D 伙伴及素材，旧品牌展示图片，以及已退役的 Worker/KV 发布辅助脚本。Android 桌宠、手机操控、语音/TTS、本地 pack、本地分享、GitHub Releases 匿名更新与 F060 引擎补丁链保留。

### 保留能力

- DSH Engine 与 Bridge（F060）。
- Android 手机操控（F038）。
- Android 桌宠与悬浮窗（F044）。
- Agent 工具与审批工作流。
- MCP 与本地插件。
- 技能、子代理、工作区、终端与必要的 SSH。
- 本地分享。
- GitHub Releases 匿名稳定更新。
- 匿名公开 PR 查询。
- 许可证与第三方声明（F062）。
- 访问/对话天数功能（F053 子集）。

### 剩余工作与下一阶段

以下事项仍然**未完成**：

- 在受支持的 Flutter 环境中移除 41 个未使用的 GitHub 登录/Gist 本地化键。
- 调查历史 Runtime/Bridge/Memory Replay 测试失败。
- 完成实际 APK 构建。
- 完成 Android 真机回归。
- 运行 Dart 格式化检查和 Go 测试。
- 完成剩余的应用命名与历史链接清理（更新/发布路径已切到 Lite 仓库；历史 changelog 链接仍保留）。
- 准备稳定版发布就绪。

部分清理事项尚未完成。遗留品牌与部署工作仍不在当前已完成范围内。

### CI 与测试状态

已通过：

- Flutter analyze。
- 生成文件、工具链、SDK 与 Web 检查。
- Android JVM。
- Dart packages（按情况重试后通过）。
- Android startup policy。
- Flutter 测试分片（按情况重试后通过）。
- 文档卫生检查。
- 指南同步：40 个文件。
- 本地化合并检查：112 个 parts，11,810 个键。
- APK 运行时工具测试：20 项。
- Release 资源测试：23 项。

最新 main CI run `50824398845`（`49599c69b`）：上述检查通过，其中 `Dart packages` 与 `Flutter 9` 在重跑后通过。整体工作流**并非全绿**，因为历史 Runtime/Bridge/Memory Replay 失败仍然存在。这不代表项目已经发布就绪。

### 已知历史失败

- **Runtime、Bridge 与 Memory Replay 测试套件**（CI 中为 `Runtime, bridge and memory replay`）。
- 该失败在最近合并之前就已存在。
- 仍未解决。

### 尚未验证

- 实际 APK 构建。
- Android 真机回归。
- Dart 格式化检查。
- Go 测试。
- 真机 F038 与 F044 端到端测试。
- SSH 回归。

## 14. Git 整合记录

| 记录 | 标识 |
|---|---|
| 原始 main | `024f1357a` |
| 第二批合并 | `46f965b02` |
| 第三阶段合并 | `c6374d16d` |
| 文档状态更新 | `b39517399` |
| PR 限流文案修复 | `b314a4b06` |
| 最终生成文件注释同步 | `49599c69b` |
| 最新报告的 main | `49599c69b` |
| 远端 | `origin/main` |

## 15. 许可证、上游署名与第三方声明

- **上游作者/来源**：`ccch1mneyyy`，上游项目 <https://github.com/ccch1mneyyy/dsh-Go>。
- **本仓库**：<https://github.com/zhenwang1998/dsh-go-lite>。
- **许可证**：根目录代码按 **AGPL-3.0** 保留；`sdk/plugin-kit` 与 `examples/plugins/*` 保留各自目录许可证。第三方组件、字体和图标受 `THIRD_PARTY_NOTICES.md`、`ASSETS.md` 及各子目录 `LICENSE` 约束。
- 上游名称、Logo 等品牌素材受 `ASSETS.md` 约束。清理过程中不得删除或篡改版权声明、第三方声明和许可证文件。
- 产品标识保持 **DSH Go Lite**；仓库名 `dsh-go-lite` 与 Android `applicationId` `io.github.ccch1mneyyy.dsh_app` 未修改。

---

**DSH Go Lite** · Android 原生 AI Agent 客户端 · Android-first · Local-first · Core-first
