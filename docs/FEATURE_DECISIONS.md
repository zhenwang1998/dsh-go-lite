# 功能决策表

> 2026-12-21 最终功能决策已记录：F038 手机操控、F044 桌宠为 `KEEP`；其余功能按上一轮建议执行（见下表）。
> 当前仍处于**文档决策阶段**：尚未删除、简化或重做任何业务代码；品牌清理决策仍未定。
> 功能说明、完整源码路径和依赖细节见 [FEATURE_TREE.md](FEATURE_TREE.md)。

## 决策统计

| 决策 | 数量 | 说明 |
|---|---:|---|
| `KEEP` | 29 | 保留功能与现有实现 |
| `SIMPLIFY` | 11 | 保留能力但缩小范围或降低复杂度 |
| `REMOVE` | 22 | 删除该功能及其专属代码/依赖 |
| `DEFER` | 0 | 本阶段无暂缓项 |
| `PENDING` | 0 | 功能决策已全部填写 |

## 决策类型

| 值 | 含义 |
|---|---|
| `KEEP` | 保留，按现状维护 |
| `REMOVE` | 删除该功能及其专属代码/依赖 |
| `SIMPLIFY` | 保留能力，但缩小范围或降低复杂度 |
| `REBUILD` | 重新设计或实现 |
| `DEFER` | 暂缓，本阶段不动 |
| `INVESTIGATE` | 继续调查后再决定 |

## 决策表

| 编号 | 功能 | 源码位置 | 依赖关系 | 删除风险 | 我的决定 |
|---|---|---|---|---|---|
| F001 | 启动、初始化与三模式外壳 | `app/lib/main.dart`、`app/lib/app.dart`、`app/lib/ui/shell/root_gate.dart`、`app/lib/ui/modes/mode_switch.dart` | 全部页面、本地引擎、远程连接、酒馆模式 | 高 | KEEP |
| F002 | 精简模式与功能目录 | `app/lib/ui/features/feature_catalog.dart`、`app/lib/state/slim_mode_state.dart` | 功能入口、l10n、设置 | 低 | SIMPLIFY |
| F003 | 深链、快捷方式与启动入口 | `app/lib/links/`、`app/lib/ui/launch/`、Android `launch/`、`shortcuts/`、`icons/` | 平台通道 `dsh/links`、`dsh/launch`、`dsh/shortcuts`、`dsh/launcher_icon` | 中 | KEEP |
| F004 | 多语言与内置用户指南 | `app/lib/l10n/`、`app/assets/skills/dsh-go-guide/`、`docs/guide/` | ARB 生成链、指南同步、设置页 | 中 | KEEP |
| F005 | 主题、图标、字体、壁纸与动效 | `app/lib/ui/theme/`、`app/lib/themes/`、`app/lib/ui/fx/`、Android `theme/`、`icons/` | 动态取色、shader、SharedPreferences、启动图标 | 中 | SIMPLIFY |
| F006 | 通知、提醒与系统事件 | `app/lib/notify/`、`app/lib/ui/notify/`、Android `notify/`、`companion/` | 通知权限、AlarmManager、`dsh/notify`、伙伴提醒 | 中 | SIMPLIFY |
| F007 | 性能、刷新率与后台保活 | `app/lib/performance/`、`app/lib/state/android_features.dart`、Android `runtime/DshService`、`remote/RemoteBackgroundService` | Android 前台服务、通知、电池优化、刷新率 | 中 | KEEP |
| F008 | 诊断、日志与安全模式 | `app/lib/diagnostics/`、`app/lib/ui/safe_mode/`、Android `diagnostics/`、`runtime/boot/` | 诊断通道、日志、引擎救援启动 | 中 | KEEP |
| F009 | Android 应用内更新 | `app/lib/update/`、`app/lib/ui/update/`、Android `update/`、`tooling/build-apk.sh` | 更新通道、签名、GitHub Releases/镜像 | 低 | KEEP |
| F010 | 对话与流式渲染 | `app/lib/ui/chat/`、`app/lib/state/chat_state.dart`、`packages/dsh_client/` | DshClient、DSH Engine、`$events`、Mux/Transcript | 高 | KEEP |
| F011 | 消息输入、引导、排队与语音入口 | `app/lib/ui/chat/`、`app/lib/state/compose_inbox.dart`、`commands_state.dart` | DshClient prompt、会话控制、语音通道 | 高 | KEEP |
| F012 | 会话列表、搜索与安全删除 | `app/lib/ui/shell/sessions_drawer.dart`、`app/lib/state/sessions_state.dart`、`runtime/bridge/.../session-deletion.js` | DSH 会话存储、Bridge、删除接缝 | 高 | KEEP |
| F013 | 会话导入、导出与回放 | `app/lib/state/deepseek_import_state.dart`、`session_export.dart`、`app/lib/ui/replay/`、`site/share/` | DSH 导入/导出接口、回放页 | 中 | SIMPLIFY |
| F014 | 会话详情、时间线、产物与恢复 | `app/lib/ui/session/`、`app/lib/state/timeline_state.dart`、`auto_resume_state.dart`、`chat_compaction.dart` | 会话投影、`session/control`、时间线 API | 中 | KEEP |
| F015 | 模型、供应商、API Key 与余额 | `app/lib/ui/providers/`、`app/lib/ui/engine_settings/`、`app/lib/state/providers_state.dart`、`provider_keys.dart`、`models_state.dart` | DSH 设置/供应商 API、安全存储、上游模型服务 | 高 | KEEP |
| F016 | 权限审批、计划模式与风险确认 | `app/lib/ui/features/permission_page.dart`、`app/lib/state/session_control_stream.dart`、`runtime/patches/dsh-plan-mode.diff` | DSH 审批事件、`$events/result`、策略 | 高 | KEEP |
| F017 | 工具调用与执行链路 | `runtime/patches/dsh-tools.diff`、`dsh-mcp-client.diff`、`app/lib/ui/chat/`、Android `phone/` | DSH AgentLoop、MCP、工具注册表、权限门 | 高 | KEEP |
| F018 | MCP 服务器与官方连接器 | `app/lib/ui/plugins/mcp/`、`app/lib/state/custom_mcp_state.dart`、`mcp_host_servers_state.dart` | DSH MCP、Bridge、凭据库、外部服务 | 中 | SIMPLIFY |
| F019 | 技能、斜杠命令与 Agent 预设 | `app/lib/ui/features/skills_page.dart`、`app/lib/state/features_state.dart`、`commands_state.dart`、`preset_editor_state.dart` | DSH 技能/命令/预设、技能文件系统补丁 | 中 | KEEP |
| F020 | 子代理团队与 Agent Team | `app/lib/ui/agents/team_page.dart`、`app/lib/state/agents_state.dart`、`packages/dsh_client/lib/src/agent_team_api.dart` | DSH Agent Team API、会话控制 | 中 | KEEP |
| F021 | 工作区、文件与附件 | `app/lib/ui/workspace/`、`app/lib/ui/files/`、`app/lib/state/workspaces_state.dart`、`attachments.dart` | DSH workspace/files API、Android SAF/文件通道 | 中 | KEEP |
| F022 | 终端与后台作业 | `app/lib/ui/terminal/`、`app/lib/ui/features/jobs_page.dart`、`runtime/bridge/.../terminals/` | DSH 终端/作业 API、PTY、Bridge | 中 | KEEP |
| F023 | Bot 与定时自动化 | `app/lib/ui/bots/`、`app/lib/ui/features/schedules_page.dart`、`app/lib/state/bots_state.dart`、`schedule_editor_state.dart` | DSH 调度/Bot 接口、RRULE、时区 | 中 | KEEP |
| F024 | Agent Hive 多 Agent 协作 | `app/lib/ui/hive/`、`app/lib/state/hive_state.dart`、`runtime/bridge/.../hive/`、`runtime/agent-host/lib/` | Bridge/Host WS、peer 发现、外部 Agent | 中 | REMOVE |
| F025 | 原生插件协议、座位、面板与社区目录（官方在线市场已移除） | `app/lib/ui/plugins/`、`app/lib/plugins/`、`runtime/bridge/.../native/`、`sdk/plugin-kit/` | Bridge `/dsh-go/v1/*`、SDK、插件包、社区目录源 | 中 | SIMPLIFY |
| F026 | Cordis 与官方 Web UI | `app/lib/ui/cordis/`、`app/lib/ui/web/`、`runtime/patches/cordis*.diff` | DSH Web UI、Cordis 插件、WebView | 中 | KEEP |
| F027 | 外部 Agent 后端 | `app/lib/ui/remote/agents_page.dart`、`app/lib/state/agent_backend_state.dart`、`runtime/bridge/.../agents/`、`runtime/agent-host/lib/agents/` | Bridge/Agent Host、外部 CLI/SDK、凭据库 | 中 | REMOVE |
| F028 | 独立 Agent Host | `runtime/agent-host/`、`app/lib/remote/ssh/agent_host_package.dart`、`app/lib/state/agent_host_state.dart` | SSH、Node ≥22、远程主机 | 中 | REMOVE |
| F029 | 创意工坊（已移除） | 保留本地 `workshop_models.dart`、`workshop_export.dart`、`workshop_receipt.dart`；在线 UI/状态、OAuth Device Flow、登录 sheet/文本均已删除 | share-worker 已随 F036 删除；本地 pack 格式保留 | 中 | REMOVE |
| F030 | 插件 SDK 与示例 | `sdk/plugin-kit/`、`examples/plugins/`、`app/assets/skills/dsh-go-plugin/` | Node/npm、JSON Schema、SDK 生成链 | 低 | KEEP |
| F031 | Android 本地 DSH Engine 运行时 | `runtime/build-runtime.sh`、`runtime/boot/`、`runtime/direct/`、`runtime/tawcroot/`、`app/android/.../runtime/` | Node 24.22.3、DSH 0.3.0-rc.2、Ubuntu rootfs、PRoot、前台服务 | 高 | KEEP |
| F032 | 引擎设置、模型发现与插件管理 | `app/lib/ui/engine_settings/`、`runtime/provider-discovery/`、`runtime/patches/dsh-plugin-manager.diff` | DSH 设置/插件管理器、Bridge、npm 源 | 中 | KEEP |
| F033 | 多主机、SSH、DSH Remote 与中继连接 | `app/lib/ui/remote/`、`app/lib/state/hosts_state.dart`、`connection_state.dart`、`packages/dsh_remote/`、`packages/dartssh2/` | SSH、Relay、WebRTC、Noise、Android 后台服务 | 高 | SIMPLIFY |
| F034 | 远程备份、远程 WebUI 与配对 | `app/lib/ui/remote/session_backup_page.dart`、`remote_web/`、`app/lib/state/session_backup_state.dart` | 远程隧道、账号/配对、DSH 备份 API | 中 | REMOVE |
| F035 | 设备管理、账号与多主机同步 | `app/lib/state/account_state.dart`、`device_hub_state.dart`、`hosts_state.dart`、`packages/dsh_client/lib/src/device_hub_api.dart` | 账号服务、设备中心、Relay、凭据签发者 | 中 | REMOVE |
| F036 | share-worker 云端服务（已移除） | `services/share-worker/` 已删除 | Cloudflare Worker、存储/数据库、分享/市场/伙伴/鲸屿/统计；客户端已移除 | 中 | REMOVE |
| F037 | gateway-relay 零知识网关中继 | `services/gateway-relay/` | Node 22/Docker、Cloudflare Workers、STUN/TURN | 中 | REMOVE |
| F038 | 手机操控（Android） | `app/android/.../phone/`、`app/lib/ui/phone/`、`app/lib/state/phone_state.dart`、`app/lib/phone/` | Accessibility、Shizuku/ADB、ML Kit OCR、SafetyGate、MCP | 中 | KEEP |
| F039 | Root 门控终端（Android） | `app/android/.../root/`、`app/lib/root/`、`app/lib/state/root_state.dart`、`runtime/root-pty/` | Root 权限、RootPlugin、RootAccessGate、PTY | 中 | REMOVE |
| F040 | 语音输入、实时通话与 TTS/ASR | `app/lib/speech/`、`app/lib/voice/`、`app/lib/ui/speech/`、Android `speech/`、`voice/`、`runtime/bridge/.../speech.js` | 音频焦点、麦克风权限、Sherpa ONNX、Bridge | 中 | SIMPLIFY |
| F041 | 媒体生成（图片/视频） | `app/lib/media/`、`app/lib/state/media_generation.dart`、`runtime/media/dsh-media/`、Android `media/` | dsh-media 插件、DSH 引擎、模型供应商 | 中 | REMOVE |
| F042 | 原生文件、媒体预览与分享 | Android `files/`、`nativemedia/`、`nativefiles/`、`share/`、`web/`、`islands/`、`app/lib/ui/files/` | 平台通道 `dsh/files`、`dsh/media`、`dsh/native-*`、SAF/WebView | 中 | SIMPLIFY |
| F043 | 系统集成：通知监听、系统助手、小组件、快捷方式 | Android `notify/`、`tile/`、`shortcuts/`、`launch/`、`icons/`、`companion/` | Android 系统服务、通知监听、小组件、快捷方式 | 中 | SIMPLIFY |
| F044 | 桌宠与悬浮窗 | `app/lib/pets/`、`app/lib/ui/pets/`、`app/assets/pets/`、Android `pet/` | Android 悬浮窗权限、前台服务、精灵包格式 | 低 | KEEP |
| F045 | 伙伴小屋（Live2D） | `app/lib/ui/companion/`、`app/lib/companion/`、`runtime/bridge/.../companion/`、Android `companion/` | Bridge、Live2D 素材包（仓库外）、Android 服务 | 中 | REMOVE |
| F046 | 伙伴记忆、向量、提醒、常驻与屏幕观察 | `app/lib/companion/`、`app/lib/state/companion_*.dart`、Android `companion/` | ONNX Runtime、通知/屏幕捕获、Bridge、本地存储 | 中 | REMOVE |
| F047 | 伙伴门廊社交 | `app/lib/ui/companion/social/`、`app/lib/companion/social/`、`services/share-worker/src/blind-mailbox.ts` | share-worker、端到端加密、邀请码 | 中 | REMOVE |
| F048 | 鲸屿 3D 盒庭 | `app/lib/ui/whale_island/`、`app/lib/whale_island/`、`tooling/whale-island/` | share-worker 认领、3D/WebView 资源、字体 | 中 | REMOVE |
| F049 | 酒馆 Tavern | `app/lib/ui/tavern/`、`app/lib/tavern/`、`packages/dsh_tavern/` | 纯 Dart 酒馆引擎；可选 DSH 宿主 | 中 | REMOVE |
| F050 | 分享、分享码与本地回放 | `app/lib/ui/share/`、`share_code/`、`app/lib/share_code/` | 本地分享码、回放查看器；托管链接已移除 | 中 | SIMPLIFY |
| F051 | 论坛与社区 | `app/lib/ui/forum/`、`app/lib/ui/community/`、`app/lib/forum/`、`infra/forum/` | Discourse、原社区、RSA 登录 | 低 | REMOVE |
| F052 | 本地用量查询（匿名上报已移除） | `app/lib/state/usage_state.dart`、`app/lib/ui/chat/usage_sheet.dart` | 本地用量数据；匿名统计已移除 | 低 | REMOVE |
| F053 | 星标提示、纪念与彩蛋 | `app/lib/ui/star/`、`app/lib/state/star_prompt.dart`、`app/assets/star/` | GitHub API、原品牌素材、本地偏好 | 低 | REMOVE |
| F054 | Android 构建、打包与发布 | `tooling/build-apk.sh`、`tooling/apk_delta.py`、`app/android/app/build.gradle.kts`、`.github/workflows/release-apk.yml` | Android SDK/NDK、Flutter、GitHub Actions、签名密钥 | 中 | KEEP |
| F055 | 测试、验证与质量门禁 | `app/test/`、`packages/*/test/`、`runtime/tests/`、`.github/workflows/ci.yml` | Dart/Flutter/Node/Python、测试夹具、CI | 中 | KEEP |
| F056 | iOS 原生与专属模块 | `app/ios/`、`tooling/ios/`、`runtime/ios/`、`.github/workflows/ios-*.yml` | Xcode/macOS、Swift、NodeMobile、iOS 权限 | 低（Android 直接功能） | REMOVE |
| F057 | HarmonyOS 原生与专属模块 | `app/ohos/`、`runtime/ohos/`、`tooling/ohos/`、`.github/workflows/ohos-*.yml` | OpenHarmony SDK、ArkTS、Node、HMS | 低（Android 直接功能） | REMOVE |
| F058 | Windows/Linux 桌面端 | `app/windows/`、`app/linux/`、`app/lib/desktop/`、`tooling/desktop/` | GTK3、Win32、窗口/托盘插件、桌面网关 | 中 | REMOVE |
| F059 | 官网、插件市场与论坛部署 | `site/`、`market/`、`infra/forum/`、`docs/forum/` | Cloudflare Pages/Worker、npm、Discourse、部署凭据 | 低 | REMOVE |
| F060 | DSH 引擎补丁链、Bridge 与兼容层 | `runtime/patches/`、`runtime/bridge/dsh-go-bridge/`、`packages/dsh_client/`、`packages/dsh_remote/` | DSH 0.3.0-rc.2、Node 24.22.3、上游补丁前后像 | 高 | KEEP |
| F061 | 文档、架构说明与用户指南 | `docs/architecture.md`、`docs/guide/`、`docs/design/`、`README*.md` | 文档生成/同步、用户指南技能 | 中 | KEEP |
| F062 | 许可证、版权与第三方声明 | `LICENSE`、`THIRD_PARTY_NOTICES.md`、`ASSETS.md`、各子目录 LICENSE | 法律义务、上游版权、第三方许可 | 高（法律） | KEEP |

## F038 手机操控保留范围与工程约束

**保留范围：**

- Android 无障碍服务。
- Shizuku / ADB 操控支持。
- OCR 与屏幕元素识别。
- 点击、滑动、输入等基础操作。
- Agent 工具调用及操作审批。
- 操作记录和权限管理。

**工程约束：**

- 手机操控必须作为独立模块维护，不得把逻辑散落进普通对话与 Agent 核心。
- 按需授权，不得默认获取高权限；无障碍、Shizuku/ADB、屏幕捕获等权限均需单独由用户开启。
- 高权限操作必须经过现有 `SafetyGate` 和操作审批；未授权或授权失效时不得执行。
- 手机操控模块不可用、被关闭或出错时，普通对话与 Agent 核心必须继续正常运行。

## F044 桌宠保留范围与工程约束

**保留范围：**

- Android 悬浮窗桌宠。
- 基础动画和交互。
- 点击唤起 DSH 对话。
- 与 Agent 进行基础交互。
- 基础显示与隐藏控制。

**工程约束：**

- 桌宠必须轻量化，不得引入 Live2D、常驻重型渲染或复杂伙伴生态。
- 不因保留 F044 恢复 F045–F049 的伙伴小屋、伙伴记忆、鲸屿、酒馆等功能。
- 桌宠悬浮窗权限按需申请，可随时关闭；未开启悬浮窗权限时不得阻塞普通对话。
- 桌宠不可用或关闭时，不得影响 DSH Engine、Agent 对话与手机操控模块。

## 产品定位

**DSH Go Lite = Android 原生 AI Agent + 手机操控 + 桌宠交互。**

- 核心仍然是 DSH Engine，而不是桌宠或手机自动化。
- 手机操控、桌宠是可选 Android 增强模块，不得影响普通对话和 Agent 核心运行。
- F045–F049、F051–F053 维持 `REMOVE`；不因保留 F044 恢复伙伴、门廊、鲸屿、酒馆、社区等生态。

## 实施风险参考

- **高风险（删除/改动前必须单独评审）**：F001、F010、F011、F012、F015、F016、F017、F031、F033、F060、F062。
- **中风险**：F003、F004、F005、F006、F007、F008、F013、F014、F018、F019、F020、F021、F022、F023、F024、F025、F026、F027、F028、F029、F032、F034、F035、F036、F037、F038、F039、F040、F041、F042、F043、F045、F046、F047、F048、F049、F050、F054、F055、F058、F061。
- **低风险**：F002、F009、F030、F044、F051、F052、F053、F056、F057、F059。

> 品牌项目的评估与建议见 [BRAND_CLEANUP.md](BRAND_CLEANUP.md)，不要在功能决策表中混用品牌决策。
