# DSH 核心保护清单

> 目的：在功能取舍时保护 Android 端仍需要的 DSH 对话、会话、引擎、工具与桥接链路。**本阶段默认全部不删、不改协议。**
>
> 保护不等于永远不能改造：后续如果 `REBUILD` 某项能力，应先建立替代实现与回归验证，再替换。

## 1. 版本与基线

| 组件 | 当前值 | 位置 |
|---|---|---|
| 上游 DSH | `0.3.0-rc.2` | `runtime/build-runtime.sh`（`DSH_VERSION`） |
| Node | `24.22.3` | `runtime/build-runtime.sh`（`NODE_VERSION`） |
| 运行时修订 | `r17` | `runtime/build-runtime.sh`（`RUNTIME_REVISION`） |
| Ubuntu rootfs | Ubuntu 24.04 arm64/amd64 锁定包 | `runtime/locks/ubuntu-noble-arm64.json`、`ubuntu-noble-amd64.json` |
| DSH 补丁 | 151 个 `.diff`；`series` 154 行；双哈希锁 | `runtime/patches/` |
| Bridge | `dsh-go-bridge` 0.5.0（MIT） | `runtime/bridge/dsh-go-bridge/` |
| DshClient | 0.1.0（纯 Dart） | `packages/dsh_client/` |
| DshRemote | 0.1.0（纯 Dart） | `packages/dsh_remote/` |
| DshTavern | 0.1.0（纯 Dart） | `packages/dsh_tavern/` |
| DartSSH2 | 4.1.0 + 本地补丁（MIT） | `packages/dartssh2/` |
| Agent Host | 0.1.0（AGPL-3.0） | `runtime/agent-host/` |
| 媒体插件 | `@ccch1mneyyy/dsh-media` 0.4.0（MIT） | `runtime/media/dsh-media/` |
| 插件 SDK | `@dsh-go/plugin-kit` 0.1.0（MIT） | `sdk/plugin-kit/` |

## 2. 必须保护的核心模块

| 组件 | 路径 | 为什么关键 | 破坏后的连锁影响 | 保护级别 |
|---|---|---|---|---|
| DSH 引擎与锁 | `runtime/build-runtime.sh`、`runtime/locks/` | 对话、工具、会话全靠它运行 | Android 本机模式无法启动/升级/对齐上游 | **MUST KEEP** |
| 上游补丁链 | `runtime/patches/series`、`pins.json`、`*.diff` | 会议/工具/会话/插件/手机操控大量依赖补丁；顺序和 `targetSets` 影响多端 | 补丁失效、引擎起不来、API 语义变化 | **MUST KEEP** |
| 本机引擎启动层 | `runtime/boot/`、`runtime/direct/`、`runtime/tawcroot/`、`runtime/lib/` | Android PRoot/Direct/tawcroot 启动、环境变量、URL/preload | 本机引擎无法启动或安全模式失效 | **MUST KEEP** |
| DSH Bridge | `runtime/bridge/dsh-go-bridge/` | 原生插件、手机操控、伙伴、语音、外部 Agent、用量等通过 `/dsh-go/v1/*` 接入 | 插件/手机操控/伙伴/语音/统计等大面积失效 | **MUST KEEP** |
| Bridge 契约 | `docs/design/bridge-contract.md`、`runtime/bridge/dsh-go-bridge/lib/index.js`、`CAPABILITIES` | 客户端/引擎/多端约定 | 旧/新主机兼容失败、错误语义混乱 | **MUST KEEP** |
| DshClient | `packages/dsh_client/` | RPC、Mux、Transcript 与各域 API；`app/lib` 442 处 import | 对话、会话、模型、MCP、插件、远程全部连锁 | **MUST KEEP** |
| DshRemote | `packages/dsh_remote/` | DSH Remote 的 Relay/WebRTC/Noise/SSH 之外隧道、备份、远程 WebUI | 远程连接/备份/配对失效 | **MUST KEEP**（保留远程模式时） |
| DartSSH2 | `packages/dartssh2/` | SSH 连接远程主机和 Agent Host | SSH 远程功能失效 | **MUST KEEP**（保留 SSH 时） |
| Android 原生引擎层 | `app/android/.../runtime/`、`app/android/.../DshFlutterEngine.kt`、`DshService` | 启动/停止/安装/升级引擎、插件注册、生命周期 | 本机模式不可用；后台/重启恢复异常 | **MUST KEEP** |
| 会话数据模型 | `app/lib/state/chat_state.dart`、`sessions_state.dart`、`packages/dsh_client/lib/src/mux.dart`、`transcript.dart` | 流式对话、事件 seq、审批/结果、会话列表 | 对话核心不可用 | **MUST KEEP** |
| 协议与安全语义 | `runtime/patches/dsh-plan-mode.diff`、`dsh-session-persistence-jsonl.diff`、`runtime/session-deletion/`、Bridge 路由守卫 | 审批、回执去重、会话删除、权限/凭据边界 | 破坏安全语义或数据损坏 | **MUST KEEP** |
| 许可与来源 | `LICENSE`、`THIRD_PARTY_NOTICES.md`、`ASSETS.md`、各子目录 `LICENSE` | AGPL/MIT/第三方许可义务 | 法律合规风险 | **MUST KEEP** |

## 3. 关键协议与不变量

来自 `docs/architecture.md` 与 `docs/design/bridge-contract.md` 的要点：

1. **流式事件**：`DshMux` 首帧必须为 `ready`；durable 事件 `seq` 严格连续。
2. **RPC 语义**：业务错误走 HTTP 200 + `result.ok:false`；管道错误与业务错误分开（`DshRemoteException` / `DshCarrierRefusedException`）。
3. **审批/提问**：经 `$events/result` 应答，按 `eventId` 去重；结果未知重发必须复用 `requestId`。
4. **会话删除**：必须先读 `/sessions/deletion`，`supported:true` 才执行；各包删除接缝与 `runtime/session-deletion/core.mjs` 一起安装。
5. **Bridge 错误**：统一 `{error:{code,message}}`；未知路由 `route-not-found` 作为旧桥降级判据；能力数组按可用性追加。
6. **手机操控**：失败结果不自动跨路线重放；已接纳工具调用不重放；必须经过 `SafetyGate`/任务授权。
7. **原生插件**：`/dsh-go/v1/*` 路由变更必须同步 `sdk/plugin-kit`、`market/vendor/native-schema`、`app/assets/skills/dsh-go-plugin` 与应用内视图解析。
8. **更新/安装**：Android 引擎分层升级由 `RuntimeInstaller.kt`/`EngineUpgrade.kt` 事务替换，保留用户 `/root`；`ENGINE_PATHS` 必须与 `runtime/lib/rtbuild.py` 一致。
9. **生成物**：不能手改 `app/lib/l10n/gen/`、`app/assets/skills/`、`sdk/plugin-kit/types/`、`sdk/plugin-kit/lib/bridge/`、`replay_viewer.g.dart` 等，必须走生成器。
10. **数据兼容**：`runtime_` profile、`~/.dsh-go`、`/opt/dsh-app` 等路径与旧安装兼容性相关，改动需迁移设计。

## 4. 改动这些模块前的验证要求

在具备 Flutter/Dart/Android/Node 的开发机或 CI 上：

```bash
# Flutter
(cd app && flutter analyze && flutter test)

# Dart 包
(cd packages/dsh_client && dart analyze && dart test)
(cd packages/dsh_remote && dart analyze && dart test)
(cd packages/dsh_tavern && dart analyze && dart test)

# 运行时/补丁
node --test runtime/tests/*.test.mjs
python3 -I runtime/tests/test_patch_dsh.py

# 插件 SDK / 文档卫生
(cd sdk/plugin-kit && npm test)
python3 tooling/check_docs_hygiene.py
node sdk/plugin-kit/scripts/sync-skill.mjs --check

# Android 构建（需 Android SDK/NDK/Flutter）
bash tooling/build-apk.sh -f arm64 --no-companion
```

**真机验证不可替代**：手机操控、PRoot/Direct/tawcroot、APK 自更新、后台保活、通知监听、屏幕投影、Root 门控、语音/通话等必须真机验收。

## 5. 需要 `INVESTIGATE` 的保护项

- `runtime/patches` 中有 20 个 companion 补丁、32 个 ohos 补丁。若删除伙伴/OHOS 功能，需确认 `pins.json` 的 `targetSets` 与 `series` 是否仍一致，不能只删目录。
- Bridge 的 `/agent-backends`、`/companion`、`/speech`、`/exec-hosts` 等路由是否被 Android 核心对话间接依赖（尤其会话 prompt / 工具审批）。
- `runtime/agent-host` 同时包含 `agents/`、`gateway/`、`remote/`，与 Bridge 有大量逐字节同份文件；删除/更新需同步两边，避免版本漂移。
- `packages/dsh_remote` 与 `packages/dsh_client` 被 Android/iOS/OHOS 共享；删除平台分支前需确认 Android 仍可使用全部传输路径。
- 上游在较新版本中可能变更 DSH 协议；升级 DSH 版本时需重新对齐补丁与锁文件，不在本阶段执行。

## 6. 与功能取舍的关系

- 可删除的业务模块（如伙伴、酒馆、鲸屿、论坛、星标等）应优先从 **UI 入口 + 状态 + 专属服务 + 专属素材** 分层移除，避免误伤 `DshClient`、Bridge、DshEngine。
- **任何情况下都不要在本阶段直接删除**：`packages/dsh_client/`、`packages/dsh_remote/`、`runtime/patches/`、`runtime/bridge/`、`runtime/locks/`、`app/android/.../runtime/`、`app/android/.../DshFlutterEngine.kt`、`app/lib/main.dart`、`app/lib/state/chat_state.dart`。
- 若最终决定 `REBUILD` 引擎或 Bridge，应先在该清单下方新增替代方案、迁移步骤与回滚计划。
