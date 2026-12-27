# Android 原生功能清单

> 审计基线：`app/android/`、`runtime/` 与 `app/lib/` 的平台通道。Android 是 DSH Go Lite 的目标平台；以下清单用于判断保留、简化或删除 Android 原生模块。
> 最终功能决策：F038 手机操控、F044 桌宠为 `KEEP`；其余 Android 原生模块按 [FEATURE_DECISIONS.md](FEATURE_DECISIONS.md) 的 `REMOVE` / `SIMPLIFY` 执行，当前尚未修改代码。

## 1. 构建与身份

| 项 | 当前值 | 位置 |
|---|---|---|
| applicationId / namespace | `io.github.zhenwang1998.dsh_app` | `app/android/app/build.gradle.kts` |
| App 显示名 | `DSH Go Lite`（测试构建为 `DSH Go Lite 测试`，Run 构建为 `DSH Run`） | `app/android/app/build.gradle.kts` 的 `manifestPlaceholders["appLabel"]` |
| minSdk | 26（Android 8.0） | `app/android/app/build.gradle.kts` |
| targetSdk | 28（为允许 rootfs 内二进制执行而保留） | `app/android/app/build.gradle.kts` |
| compileSdk | 跟随 Flutter | `app/android/app/build.gradle.kts` |
| ABI flavor | `arm64`（arm64-v8a）、`x64`（x86_64） | `productFlavors` |
| 版本 | `3.0.1+1`（版本码由构建脚本按分钟生成） | `app/pubspec.yaml`、`tooling/build-apk.sh` |
| Kotlin 源文件 | main 470、test 507、androidTest 11 | `app/android/app/src/` |
| 核心原生依赖 | ONNX Runtime 1.27.0、ML Kit 中文 OCR 16.0.1、xz 1.10、Shizuku API/Provider 13.1.5、libadb-android 3.1.1、Conscrypt 2.8.0、BouncyCastle 1.81、AndroidX WebKit 1.15.0、Media3 ExoPlayer 1.8.0 | `app/android/app/build.gradle.kts` |

## 2. Flutter 引擎与插件注册

入口：`app/android/app/src/main/kotlin/io/github/zhenwang1998/dsh_app/DshFlutterEngine.kt`

`DshFlutterEngine` 是单例缓存引擎，注册了 34 个 Flutter 插件（另有 `io.github.zhenwang1998.dsh_app/remote_background` MethodChannel）：

- 核心：`RuntimePlugin`、`PhonePlugin`、`RootPlugin`、`NotifyPlugin`、`FilesPlugin`、`LinksPlugin`、`UpdatePlugin`、`VoicePlugin`、`SharePlugin`、`ShortcutsPlugin`
- 系统/媒体：`DiagnosticsPlugin`、`MediaPlugin`、`MediaVideoPlugin`、`LauncherIconPlugin`、`DynamicColorPlugin`、`FeelPlugin`、`PerformancePlugin`、`PetOverlayPlugin`、`IslandsPlugin`、`NativeMediaPlugin`、`NativeFilesPlugin`、`WebFilesPlugin`、`UsagePlugin`
- 启动/快捷：`LaunchPlugin`、`LaunchClipPlugin`、`PictureShortcutPlugin`
- 伙伴/语音：`CompanionVoicePlugin`、`SpeechPlugin`、`CompanionWidgetPlugin`、`CompanionReminderPlugin`、`CompanionMapPlugin`、`CompanionEmbeddingPlugin`、`CompanionNoticesPlugin`、`CompanionAlwaysOnPlugin`

`MainActivity.kt` 负责 Activity 与 Flutter 引擎挂接；`DshService` 承担本机引擎前台服务。

## 3. Kotlin 包清单

| 包 | 文件数 | 主要职责 | Android 专属 |
|---|---:|---|---|
| `phone/` | 241 | 手机操控：无障碍服务、OCR、浮层、Shizuku/ADB、任务、授权、安全门、屏幕投影、自检 | 是 |
| `runtime/` | 45 | 本机引擎安装/启动/停止/升级、PRoot/Direct/tawcroot、PTY、DshService | 是 |
| `files/` | 26 | SAF 文件访问、DocumentProvider、文件选择 | 是 |
| `companion/` | 26 | 通知监听、伙伴助手服务、提醒、常驻、小组件、嵌入/地图 | 是（伙伴功能） |
| `pet/` | 24 | 桌宠悬浮窗、渲染、动画、服务 | 是（iOS 也有 PiP 子集） |
| `update/` | 15 | APK 自更新、增量包、签名校验、安装 | 是 |
| `nativemedia/` | 15 | 原生媒体预览/播放 | 是 |
| `root/` | 10 | Root 门控、审批策略、UID 0 PTY | 是 |
| `notify/` | 7 | 通知通道、动作、计时器 | 是 |
| `diagnostics/` | 6 | 诊断采集/导出 | 部分 |
| `voice/` | 5 | 实时语音通话 | 部分 |
| `shortcuts/` | 5 | 桌面快捷方式 | 是 |
| `performance/` | 5 | 刷新率/性能 | 是 |
| `speech/` | 4 | 语音识别/朗读 | 部分 |
| `share/` | 4 | 分享接收/发送 | 部分 |
| `launch/` | 4 | 启动入口/启动画面 | 部分 |
| `icons/` | 4 | 启动图标切换、图片快捷方式 | 是 |
| `media/` | 3 | 媒体插件/视频 | 部分 |
| `links/` | 3 | 深链处理 | 部分 |
| `islands/` | 3 | Web 岛屿宿主 | 部分 |
| `web/` | 2 | Web 文件 | 部分 |
| `nativefiles/` | 2 | 原生文件通道 | 是 |
| `mlkit/` | 2 | OCR | 是 |
| `usage/` | 1 | 用量/统计 | 部分 |
| `tile/` | 1 | 快捷设置磁贴 | 是 |
| `theme/` | 1 | 动态取色 | 是 |
| `text/` | 1 | 文本处理 | 部分 |
| `remote/` | 1 | 远程后台服务 | 部分 |
| `i18n/` | 1 | 原生国际化 | 部分 |
| `feel/` | 1 | 触感反馈 | 部分 |
| 顶层 | 2 | `DshFlutterEngine.kt`、`MainActivity.kt` | — |

## 4. 平台通道（Kotlin 实际注册）

以下为 Kotlin 侧 `MethodChannel` / `EventChannel` 实际使用的 `dsh/*` 名称（Dart 侧共声明 59 个 `dsh/*` 通道，含 iOS/OHOS/桌面专属；Android 侧见下）：

**核心/共享：** `dsh/app`、`dsh/runtime`、`dsh/runtime/events`、`dsh/files`、`dsh/media`、`dsh/media_video`、`dsh/native-files`、`dsh/native-media`、`dsh/native-media/events`、`dsh/web-files`、`dsh/notify`、`dsh/notify/actions`、`dsh/notify/taps`、`dsh/links`、`dsh/share`、`dsh/shortcuts`、`dsh/launch`、`dsh/launch_clip`、`dsh/launcher_icon`、`dsh/picture_shortcut`、`dsh/islands`、`dsh/performance`、`dsh/performance/events`、`dsh/diagnostics`、`dsh/usage`、`dsh/voice`、`dsh/voice/events`、`dsh/speech`、`dsh/feel`

**Android 专有/特权：** `dsh/phone`、`dsh/phone/events`、`dsh/phone/preview`、`dsh/phone/operator`、`dsh/phone/trace`、`dsh/phone/settings_observing`、`dsh/update`、`dsh/root`、`dsh/root/events`、`dsh/pet_overlay`、`dsh/dynamic_color`、`dsh/companion`、`dsh/companion/always_on`、`dsh/companion_embeddings`、`dsh/companion_maps`、`dsh/companion_reminders`、`dsh/companion_screen/state`、`dsh/companion_widget`、`dsh/companion_voice`、`io.github.zhenwang1998.dsh_app/remote_background`

> 仅 iOS/OHOS/桌面使用、Android 未注册的 Dart 通道包括 `dsh/guest`、`dsh/guest/events`、`dsh/phone_link`、`dsh/phone_link/events`、`dsh/startup`、`dsh/attachment-files`、`dsh/authorized-workspaces`、`dsh/paste`、`dsh/secrets`、`dsh/streaming_asr`、`dsh/windows` 等。删除非 Android 平台时需同步清理这些 Dart 通道与条件分支。

## 5. AndroidManifest 组件

### Activity（8 个）

| 组件 | 导出 | 说明 |
|---|---|---|
| `.MainActivity` | 是 | 主界面 |
| `.links.LinkTrampolineActivity` | 是 | 深链跳板 |
| `.share.ShareActivity` | 是 | 分享接收 |
| `.shortcuts.EntryActivity` | 否 | 快捷方式入口 |
| `.companion.CompanionAssistantUnlockActivity` | 否 | 系统助手解锁 |
| `.phone.background.BackgroundProbeActivity` | 是（需 `INJECT_EVENTS` 权限） | 后台探测 |
| `.phone.selfcheck.PhoneSelfCheckTargetActivity` | 否 | 手机操控自检 |
| `.phone.CompanionScreenProjectionActivity` | 否 | 屏幕投影 |

另有 5 个 launcher activity-alias（`LauncherMist`、`LauncherMistAlt`、`LauncherNight`、`LauncherFrost`、`LauncherInk`），用于四套图标样式切换。

### Service（14 个）

`CompanionAssistantService`、`CompanionAssistantSessionService`、`CompanionAssistantRecognitionService`、`NoticeListener`、`CompanionAlwaysOnService`、`CompanionScreenProjectionService`、`NewChatTileService`、`DshService`、`RemoteBackgroundService`、`PetOverlayService`、`VoiceCallService`、`PhoneA11yService`、`CompanionReminderJob`、`PrivilegedKeepJob`。

其中 `DshService`（本机引擎）、`RemoteBackgroundService`（远程会话）、`PetOverlayService`（桌宠）、`VoiceCallService`（语音通话）、`PhoneA11yService`（无障碍）、`CompanionAlwaysOnService`（伙伴常驻）等为前台/系统绑定服务。

### Receiver（9 个）与 Provider（4 个）

- Receiver：`CompanionScreenPauseReceiver`、`AdbPairingNotification$Receiver`、`CompanionWidgetProvider`、`NotifyActionReceiver`、`TimerAlarm$Receiver`、`CompanionReminderReceiver`、`CompanionReminderJob$Receiver`、`A11yKeeper$Receiver`、`PrivilegedKeepJob$Receiver`
- Provider：`rikka.shizuku.ShizukuProvider`、`DshDocumentsProvider`、`androidx.core.content.FileProvider`、`MlKitInitProvider`

## 6. 权限清单

Manifest 中声明的权限（合并前）：

- 网络/连接：`INTERNET`、`ACCESS_NETWORK_STATE`、`BLUETOOTH`
- 存储/文件：`READ_EXTERNAL_STORAGE`、`WRITE_EXTERNAL_STORAGE`、`MANAGE_EXTERNAL_STORAGE`、`MANAGE_DOCUMENTS`
- 通知/后台：`POST_NOTIFICATIONS`、`POST_PROMOTED_NOTIFICATIONS`、`FOREGROUND_SERVICE`、`FOREGROUND_SERVICE_LOCATION`、`FOREGROUND_SERVICE_MEDIA_PROJECTION`、`FOREGROUND_SERVICE_MICROPHONE`、`FOREGROUND_SERVICE_SPECIAL_USE`、`RECEIVE_BOOT_COMPLETED`、`WAKE_LOCK`、`REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`
- 麦克风/相机/音频：`RECORD_AUDIO`、`CAMERA`、`MODIFY_AUDIO_SETTINGS`
- 位置：`ACCESS_COARSE_LOCATION`、`ACCESS_BACKGROUND_LOCATION`
- 系统/特殊权限：`SYSTEM_ALERT_WINDOW`、`PACKAGE_USAGE_STATS`、`READ_PHONE_STATE`、`READ_CALENDAR`、`REQUEST_INSTALL_PACKAGES`、`VIBRATE`
- 无障碍/系统服务：`BIND_ACCESSIBILITY_SERVICE`、`BIND_NOTIFICATION_LISTENER_SERVICE`、`BIND_QUICK_SETTINGS_TILE`、`BIND_VOICE_INTERACTION`、`BIND_JOB_SERVICE`
- Root/特权（高风险，需真机/授权）：`INJECT_EVENTS`、`INTERACT_ACROSS_USERS_FULL`、`WRITE_SECURE_SETTINGS`

> 权限风险：无障碍、通知监听、悬浮窗、屏幕投影、MANAGE_EXTERNAL_STORAGE、INJECT_EVENTS、WRITE_SECURE_SETTINGS 都属于敏感能力。删除对应功能时应同步移除权限与组件，但不要在本阶段改动 Manifest。

## 7. Android 专属能力分类

| 能力 | 主要入口 | 删除风险 | 备注 |
|---|---|---|---|
| 本机 DSH Engine（PRoot/Direct/tawcroot） | `runtime/`、`runtime/` Kotlin 包 | 高 | Lite 的核心卖点；不可先删 |
| 手机操控 | `phone/` 241 文件 | 中 | 含 Shizuku/ADB、无障碍、OCR、SafetyGate |
| Root 门控终端 | `root/`、`runtime/root-pty` | 中 | 非 Root 用户不受影响 |
| 桌宠悬浮窗 | `pet/`、`dsh/pet_overlay` | 低 | 与品牌吉祥物强关联 |
| 应用内更新 | `update/` | 低 | 仅更新功能 |
| 通知监听/系统助手 | `companion/`、`notify/` | 中 | 系统权限多 |
| 前台保活/后台服务 | `runtime/DshService`、`remote/RemoteBackgroundService` | 中高 | 本机引擎/远程会话运行依赖 |
| 语音/通话 | `speech/`、`voice/`、`speech` 通道 | 中 | 需麦克风与音频焦点 |
| 文件/媒体/分享 | `files/`、`nativemedia/`、`nativefiles/`、`share/` | 中 | 对话附件与预览依赖 |
| 启动图标/快捷方式/小组件 | `icons/`、`shortcuts/`、`tile/`、`launch/` | 低至中 | 系统集成体验 |
| 伙伴系统服务 | `companion/` | 中 | 与 F045/F046 一起决策 |
| 诊断/性能/触感 | `diagnostics/`、`performance/`、`feel/` | 低至中 | 可保留基础诊断 |

## 8. 待调查（INVESTIGATE）

1. `targetSdk = 28` 的长期兼容性与 Android 14/15/16 上的前台服务、通知、悬浮窗限制。
2. Shizuku/ADB、无障碍、屏幕投影、Root 在不同厂商系统与 Android 版本上的可用性（上游要求真机验证）。
3. `INJECT_EVENTS`、`WRITE_SECURE_SETTINGS` 等权限的实际使用路径与合规风险。
4. 34 个插件是否全部需要保留；某些系统集成插件在 Lite 简化版中可能可以合并/移除。
5. `DshFlutterEngine` 单例缓存、Activity/服务共享引擎的生命周期与后台回收行为。
6. 语音模型资产（Sherpa ONNX、Silero VAD、smart-turn）的许可与包体大小（详见 `ASSETS.md`）。
