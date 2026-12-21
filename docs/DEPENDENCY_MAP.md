# 模块依赖图

> 基于源码 import、平台通道注册、Bridge 路由、Manifest 与上游 `docs/architecture.md` 绘制。仅表示当前基线结构，不代表已经批准的 Lite 范围。

## 图例

- **绿色（必须保留）**：Android 对话/引擎/运行时最小核心；删除或改动前必须评审。
- **蓝色（共享依赖）**：多端或多业务共用的 Dart/包/协议，改动会连锁影响。
- **红色（可独立删除候选）**：边界相对清晰、但删除前仍需确认引用。
- **橙色（连锁影响）**：位于核心链路，删除或修改会引发大范围故障。
- **灰色虚线（未确认/可选）**：云端、账号、外部素材或部署服务，需 `INVESTIGATE`。

## 1. 总体架构

```mermaid
flowchart TB
  subgraph Flutter["Flutter 共享层 app/lib"]
    UI["ui/ 页面与组件"] --> State["state/ 状态"]
    State --> Domain["companion / tavern / plugins / speech / pets / whale_island"]
    UI --> Domain
    Domain --> Pkgs["packages: dsh_client / dsh_remote / dsh_tavern / dartssh2"]
  end

  State --> Channels["dsh/* MethodChannel / EventChannel"]
  Channels --> Android["Android Kotlin 宿主 app/android"]
  Android --> Engine["Android 本机 DSH Engine (PRoot / Direct / tawcroot)"]
  Pkgs -->|"HTTP + WS"| Engine
  Engine --> Bridge["dsh-go-bridge /dsh-go/v1/*"]
  Engine --> Patches["runtime/patches 上游补丁链"]
  Bridge --> Domain
  Pkgs -->|"SSH / Relay / WebRTC / Noise"| Remote["远程 DSH Engine / Agent Host"]

  Cloud["services/share-worker / gateway-relay"] -.-> Domain
  Cloud -.-> Remote

  subgraph Optional["非 Android 平台（删除候选）"]
    OtherPlatforms["iOS / HarmonyOS / Windows / Linux"]
  end
  subgraph Extra["可独立删除的业务（待决策）"]
    Business["伙伴 / 酒馆 / 蜂巢 / 鲸屿 / 工坊 / 星标"]
  end
  UI -.-> Business
  State -.-> Business

  classDef keep fill:#d9f7be,stroke:#389e0d,color:#000
  classDef shared fill:#e6f7ff,stroke:#096dd9,color:#000
  classDef chain fill:#fff7e6,stroke:#d48806,color:#000
  classDef remove fill:#fff1f0,stroke:#cf1322,color:#000
  classDef unknown fill:#f5f5f5,stroke:#888888,color:#000,stroke-dasharray: 5 5

  class Android keep
  class Patches,Bridge,Engine chain
  class UI,State,Domain,Pkgs,Channels shared
  class OtherPlatforms,Business remove
  class Cloud,Remote unknown
```

## 2. Android 原生架构

```mermaid
flowchart TB
  Flutter["Flutter 引擎 (Dart)"] --> Entry["DshFlutterEngine.kt"]
  Entry --> Runtime["RuntimePlugin / RuntimeController / DshService"]
  Entry --> Phone["PhonePlugin / PhoneCore / PhoneTasks"]
  Entry --> Companion["Companion* / NoticeListener / Reminder / AlwaysOn"]
  Entry --> Files["Files / NativeMedia / NativeFiles / Share / WebFiles"]
  Entry --> Voice["Voice / Speech / CompanionVoice"]
  Entry --> Pet["PetOverlayService"]
  Entry --> Update["UpdatePlugin"]
  Entry --> Sys["Notify / Tile / Shortcuts / Launch / Icons"]
  Entry --> Diag["Diagnostics / Performance / Feel / Usage"]
  Entry --> Other["Media / Islands / MainActivity / RemoteBackground"]

  Runtime --> Engine["PRoot / Direct / tawcroot / root-pty"]
  Phone --> A11y["Accessibility + OCR"]
  Phone --> Priv["Shizuku / ADB 虚拟屏"]
  Phone --> Gate["SafetyGate"]
  Companion --> Background["通知监听 / 小组件 / 前台服务 / 提醒"]
  Files --> Sysfs["SAF / FileProvider / WebView / media3"]
  Pet --> Overlay["悬浮窗服务"]
  Update --> APK["APK 更新 / 签名校验"]
  Other --> RemoteBg["RemoteBackgroundService"]

  classDef keep fill:#d9f7be,stroke:#389e0d,color:#000
  classDef shared fill:#e6f7ff,stroke:#096dd9,color:#000
  classDef remove fill:#fff1f0,stroke:#cf1322,color:#000
  classDef chain fill:#fff7e6,stroke:#d48806,color:#000

  class Entry,Runtime,Engine keep
  class Phone,Gate,Files,Companion,Sys,Sysfs shared
  class Pet,Diag,Other remove
  class RemoteBg chain
```

## 3. DSH Engine、Bridge、DshClient 与事件流

```mermaid
flowchart LR
  UI["Chat UI"] --> State["ChatState / Session State"]
  State --> Client["DshClient"]
  Client --> Carrier["DshCarrier: Local HTTP / SSH / RemoteTunnel"]
  Carrier -->|"POST /api/session/prompt 等"| RPC["DSH RPC"]
  Carrier -->|"WS /api/remote.mux $events"| Mux["DshMux"]
  Mux --> Transcript["ChatTranscript"]
  Transcript --> State
  RPC --> Engine["DSH Engine 0.3.0-rc.2"]
  Mux --> Engine
  Engine --> Store["SessionData / JSONL / projection cache"]
  Engine --> Tools["Tools / MCP / Skills / Schedule / Subagents"]
  Engine --> Bridge["dsh-go-bridge /dsh-go/v1/*"]
  Engine --> Patches["runtime/patches 151 diffs"]
  Bridge --> Native["Android 原生通道"]
  Bridge --> Plugin["原生插件 / 外部 Agent / 伙伴 / 手机操控"]

  classDef keep fill:#d9f7be,stroke:#389e0d,color:#000
  classDef shared fill:#e6f7ff,stroke:#096dd9,color:#000
  classDef chain fill:#fff7e6,stroke:#d48806,color:#000
  classDef remove fill:#fff1f0,stroke:#cf1322,color:#000

  class Engine,Bridge,Patches keep
  class UI,State,Client,Carrier,Mux,Transcript,Store,Tools shared
  class Plugin remove
```

## 4. 工具执行链路（Android 手机操控示例）

```mermaid
flowchart LR
  U["用户输入"] --> Chat["ChatState / DshClient"]
  Chat --> Loop["DSH AgentLoop"]
  Loop --> Tool["工具调用：内置工具 / MCP / 手机工具"]
  Tool --> PhoneMCP["Phone MCP → PhoneGuest.kt 挂载"]
  PhoneMCP --> Core["PhoneCore / PhoneTasks"]
  Core --> Gate["SafetyGate（最终审批门）"]
  Gate --> A11y["无障碍 + OCR"]
  Gate --> Priv["Shizuku / ADB 虚拟屏"]
  Gate --> Shell["shell / 系统操作"]
  Core --> Result["工具结果 / 审批回执"]
  Result --> Loop
  Tool --> Bridge["dsh-go-bridge（exec hosts / native plugin）"]
  Bridge --> OtherTools["终端 / 文件 / 插件工具"]
  OtherTools --> Result

  classDef keep fill:#d9f7be,stroke:#389e0d,color:#000
  classDef shared fill:#e6f7ff,stroke:#096dd9,color:#000
  classDef chain fill:#fff7e6,stroke:#d48806,color:#000
  classDef remove fill:#fff1f0,stroke:#cf1322,color:#000

  class Loop,Gate,Result keep
  class Chat,Tool,Core,A11y,Priv,Shell,Bridge,OtherTools shared
  class PhoneMCP chain
```

## 5. 会话数据链路

```mermaid
sequenceDiagram
  participant U as 用户
  participant UI as Chat UI
  participant S as ChatState
  participant C as DshClient
  participant E as DSH Engine
  participant M as DshMux
  participant T as ChatTranscript
  participant B as dsh-go-bridge

  U->>UI: 输入、审批、停止、排队
  UI->>S: 更新状态 / 触发控制
  S->>C: POST /api/session/prompt 等
  C->>E: RPC（Local / SSH / Remote）
  E->>B: 需要时调用 /dsh-go/v1/*
  E->>E: SessionData / JSONL / projection
  E-->>M: WS $events（seq 严格连续）
  M-->>T: 应用事件
  T-->>S: 新会话投影
  S-->>UI: 渲染消息流
  E-->>S: control / approval / session 状态
```

## 6. 业务模块依赖

```mermaid
flowchart TB
  Companion["伙伴/Live2D"] --> DshClient["dsh_client"]
  Companion --> Bridge["dsh-go-bridge"]
  Companion --> AndroidCompanion["Android companion/*"]

  Tavern["酒馆"] --> TavernPkg["dsh_tavern"]
  Hive["Agent Hive"] --> Bridge
  Hive --> AgentHost["runtime/agent-host"]
  Plugins["原生插件"] --> Bridge
  Plugins --> SDK["sdk/plugin-kit"]
  Remote["远程主机"] --> DshRemote["dsh_remote"]
  Remote --> DshClient
  Phone["手机操控"] --> AndroidPhone["Android phone/*"]
  Phone --> Bridge

  Workshop["创意工坊"] --> ShareWorker["services/share-worker"]
  Share["分享/托管"] --> ShareWorker
  Usage["匿名统计"] --> ShareWorker
  Forum["论坛/社区"] --> Discourse["Discourse 外部服务"]
  WhaleIsland["鲸屿"] --> ShareWorker
  Star["星标/纪念"] --> OriginalAssets["原品牌素材（待清理）"]
  Pets["桌宠"] --> AndroidPet["Android pet/*"]
  PetAssets["assets/pets（原吉祥物）"] --> Pets

  classDef shared fill:#e6f7ff,stroke:#096dd9,color:#000
  classDef remove fill:#fff1f0,stroke:#cf1322,color:#000
  classDef unknown fill:#f5f5f5,stroke:#888888,color:#000,stroke-dasharray: 5 5
  classDef keep fill:#d9f7be,stroke:#389e0d,color:#000

  class DshClient,Bridge,DshRemote,TavernPkg,SDK shared
  class Companion,Tavern,Hive,Plugins,Phone,Workshop,Share,Usage,Forum,WhaleIsland,Star,Pets remove
  class ShareWorker,Discourse,OriginalAssets,PetAssets,AndroidCompanion,AndroidPhone,AndroidPet,AgentHost unknown
```

## 7. 依赖与删除连锁清单

### Android 必须保留的最小核心（初步）

1. `app/lib/main.dart`、`app/lib/app.dart`、`app/lib/ui/shell/root_gate.dart`、`app/lib/ui/modes/mode_switch.dart`
2. `app/lib/state/chat_state.dart`、`app/lib/state/sessions_state.dart`、`app/lib/state/connection_state.dart`、`app/lib/state/hosts_state.dart`
3. `packages/dsh_client/`（RPC、Mux、Transcript、各域 API）
4. `runtime/patches/`、`runtime/locks/`、`runtime/build-runtime.sh`、`runtime/boot/`、`runtime/direct/`、`runtime/tawcroot/`、`runtime/lib/`
5. `runtime/bridge/dsh-go-bridge/`（若保留本机 DSH 桥接/原生插件/手机操控）
6. `app/android/app/src/main/kotlin/.../DshFlutterEngine.kt`、`runtime/`、`files/`、`MainActivity.kt`
7. `app/android/app/src/main/AndroidManifest.xml`、`app/android/app/build.gradle.kts`
8. `packages/dsh_remote/`（只有保留远程模式时必须）
9. `packages/dartssh2/`（只有保留 SSH 时必须）

### 可独立删除候选（需先确认引用）

- 伙伴与 Live2D（F045/F046）、门廊社交（F047）、鲸屿（F048）、酒馆（F049）、桌宠（F044）
- Agent Hive（F024）、创意工坊（F029）、论坛/社区（F051）、星标/彩蛋（F053）
- iOS（F056）、HarmonyOS（F057）、Windows/Linux 桌面（F058）
- 外部分享服务与社区部署（F036/F037/F050/F059）——需先确认哪些是 Android 核心功能依赖

### 共享依赖（改动需全链路检查）

- `app/lib/state/`：`ui/` 有 1,224 处相对引用；删一个状态文件可能连锁多个页面。
- `packages/dsh_client`：`app/lib` 有 442 处 package import。
- `packages/dsh_tavern`：76 处；`packages/dsh_remote`：29 处。
- `runtime/bridge/dsh-go-bridge`：Android/iOS/OHOS 与外部 Agent Host 共用协议。
- `runtime/patches`：151 个补丁按 `series` 顺序应用，不能单独删一个而不检查 `pins.json`/`targetSets`。

### 未确认 / 需要 INVESTIGATE

- Live2D 素材包的授权与可下载性（不在仓库内）。
- `services/share-worker`、`gateway-relay`、`market`、`site`、`infra/forum` 的实际部署归属与凭据。
- `app/lib/state/app_info.dart` 中的账号/设备/更新外部服务（`dsh.r2049.cn`、`chimneys.ai` 等）。
- iOS/OHOS/桌面删除对共享 Dart 与通道契约的影响；共享 Dart 中 125 个文件含平台判断。
- Root 门控、手机操控、屏幕捕获、语音模型在不同 Android 版本的可用性，需真机验证。
- 原品牌素材与第三方字体/图标的逐文件权属。
