# iOS 删除候选清单（以及其它非 Android 平台）

> 项目原则：**只支持 Android，不开发 iOS**。最终功能决策已记录：F056（iOS）、F057（HarmonyOS）、F058（Windows/Linux 桌面）均为 `REMOVE`；但本阶段尚未删除任何代码，实施前仍需按本文核对共享引用并验证 Android 构建。
>
> 结论先行：iOS 原生代码（`app/ios/`、`tooling/ios/`、`runtime/ios/`、iOS 工作流）边界清晰；主要风险在**共享 Dart 代码里的 iOS 条件分支、通道声明、文档/技能和全套跨端测试**，不能整目录删除后直接构建 Android。

## 1. iOS 专属范围

| 范围 | 文件数 | 内容 | 与 Android 的关系 |
|---|---:|---|---|
| `app/ios/` | 146（73 个 `.swift`，约 2.8 MB） | Runner、AppDelegate、DshPlugin、EngineChannel、IOSPhone*、Guest/iSH、CompanionWidget、LiveActivity、ShareExtension、PhoneRunner、PetOverlay、Xcode 工程 | 不参与 Android 构建；对应 Dart 层可能有 iOS 条件分支 |
| `tooling/ios/` | 153 | iOS 引擎准备、NodeMobile 特化、通道覆盖检查、手机操控/自运行器、iSH、UI tour、测试 | 不参与 Android 构建；`test-channel-contract.py` 反映共享通道契约 |
| `runtime/ios/` | 78 | iOS 宿主、NodeHost、手机/浏览器/系统工具、可选 iSH guest、ImageIO 等 | 不参与 Android 运行时；但 `runtime/` 构建脚本与测试可能引用 |
| `.github/workflows/ios-*.yml` | 3 | `ios-compile.yml`、`ios-guest.yml`、`ios-ui-tour.yml` | 不参与 Android CI；删除不影响 Android 构建，但会减少跨端契约检查 |
| `app/ios/README.md`、iOS 设计/指南条目 | 若干 | iOS 构建、通道覆盖、手机操控契约 | 文档清理，保留上游来源说明 |

### `app/ios/` 主要模块

- `Runner/`：`AppDelegate.swift`、`DshPlugin.swift`、`EngineChannel.swift`、`EngineRuntime.swift`、`IOSPhone*.swift`、`Guest*.swift`、`IOSCompanion*.swift`、`IOSLiveActivity.swift`、`SiriIntents.swift`、`VoiceChannel.swift`、`DiagnosticsChannel.swift` 等
- `RunnerTests/`：iOS 手机操控、授权、音频、伙伴语音等单测
- `PhoneRunner/`：独立 XCTest 手机操控运行器
- `CompanionWidget/`：WidgetKit 小组件与 Live Activity
- `ShareExtension/`：iOS 分享扩展
- `PetOverlay/`：iOS 桌宠 PiP/悬浮子集
- `Assets.xcassets`、`Flutter/`、`Runner.xcodeproj/`、`Info.plist` 等工程文件

### iOS 专属 Dart 状态/入口（仓库内）

| 文件 | 说明 | 是否能直接删 |
|---|---|---|
| `app/lib/state/ios_guest_state.dart` | iOS iSH guest 状态 | 需先移除引用/条件分支 |
| `app/lib/state/ios_phone_link_state.dart` | iOS 手机联动状态 | 需先移除引用 |
| `app/lib/state/live_activity_state.dart` | iOS Live Activity 状态（含 Android 判断） | 需确认 Android 是否引用 |
| `app/lib/runtime/ios_guest.dart` | iOS guest 运行时入口 | 需先移除引用 |
| `app/lib/runtime/continued_run.dart` | iOS 后台持续运行逻辑 | 需先移除引用 |
| `app/lib/launch/startup_trace.dart` | iOS 启动追踪分支 | 保留/清理条件分支即可 |

> 共享 Dart 共 125 个文件包含 `Platform.isIOS`、`TargetPlatform.iOS`、`operatingSystemProvider` 等平台判断；其中约 60 处直接出现 iOS 判断。它们不是“iOS 目录”，不能整文件删除，只能按分支清理。

## 2. 删除 iOS 前必须核对的共享风险

1. **Dart 条件编译/运行时分支**：`Platform.isIOS`、`TargetPlatform.iOS`、`defaultTargetPlatform == TargetPlatform.iOS`、`operatingSystemProvider == 'ios'`、`wordsForIos` 等。
2. **通道契约**：Dart 侧共声明 59 个 `dsh/*` 通道，其中 `dsh/guest`、`dsh/phone_link`、`dsh/startup` 等为 iOS 专属；删除 iOS 实现时，若 Android 侧也有同名 Dart 封装，需确认 Android 未注册时能安全降级。
3. **公共包/协议**：`packages/dsh_client`、`packages/dsh_remote`、`runtime/bridge`、`runtime/patches`、`packages/dsh_tavern` 是 Android 使用的共享层，不能因“看起来支持 iOS”而删除。
4. **生成链与文档**：iOS 通道覆盖检查、用户指南中 iOS 章节、README 的多平台徽章、`docs/architecture.md` 的三端对照表。
5. **CI**：Android 工作流是否调用 iOS 脚本/共享生成脚本（如 `tooling/check_docs_hygiene.py`、`test-channel-contract.py`）。
6. **应用/伙伴/语音的原生桥**：Dart 侧 `dsh/voice`、`dsh/speech`、`dsh/companion_voice` 等由 Android 与 iOS 共同实现；删除 iOS 文件不改变 Dart 接口，但需清理 iOS 专属分支。

## 3. 建议的 iOS 删除顺序（仅在收到决定后执行）

1. 先冻结 Android 基线，跑一遍 Android 相关测试/构建（上游 CI 或真机）。
2. 删除 `.github/workflows/ios-*.yml`、`app/ios/`、`tooling/ios/`、`runtime/ios/`。
3. 删除 iOS 专属 Dart 文件，清理 `app/lib` 中的 iOS 条件分支与通道声明。
4. 清理 README/指南/架构文档中的 iOS 平台说明；保留上游来源与许可证。
5. 清理 `pubspec.yaml` 中仅 iOS 或桌面使用的依赖（例如 iOS 专属插件、桌面窗口插件），但需先做依赖引用扫描，不能批量删除。
6. 重新跑 Android 构建、Dart/Node 测试与文档检查；确认真机功能未受影响。

## 4. 其它非 Android 平台（同样属于 Lite 范围之外）

### HarmonyOS

| 范围 | 文件数 | 说明 |
|---|---:|---|
| `app/ohos/` | 181 | ArkTS 宿主、N-API 宿主、系统操作、Form 卡片 |
| `runtime/ohos/` | 331 | Node 宿主、虚拟进程、TinyEMU、OHOS 运行时 |
| `tooling/ohos/` | 248 | 构建、门禁、ArkTS 检查、资源拼接 |
| `.github/workflows/ohos-*.yml` | 3 | OHOS 构建与发布 |
| `app/lib/state/ohos_linux_state.dart`、`app/lib/state/streaming_asr_state.dart` | 2 | OHOS Linux/流式 ASR 状态 |

### Windows / Linux 桌面

| 范围 | 文件数 | 说明 |
|---|---:|---|
| `app/windows/` | 33 | Win32 宿主、托盘、安装器桥、防火墙 |
| `app/linux/` | 11 | GTK3 宿主、窗口、图标 |
| `app/lib/desktop/` | 32 | 桌面 UI/窗口/配对；被 52 个 Dart 文件引用（含共享 `dsh_presence.dart`、设备页） |
| `tooling/desktop/`、`tooling/build-desktop*` | — | Windows 安装器、Linux AppImage/桌面文件 |
| `.github/workflows/desktop-linux.yml` | 1 | Linux 桌面构建 |
| `pubspec.yaml` 依赖 | — | `window_manager`、`tray_manager`、`screen_retriever`、`ffi` 等，注释明确部分仅桌面使用 |
| `docs/design/desktop.md`、`docs/design/gateway-relay.md` | — | 桌面架构与网关中继设计 |

> 结论：非 Android 平台目录在 Android 构建中通常不参与；但 `app/lib/desktop` 和共享 Dart 中的平台分支必须先做引用清理，否则可能破坏 Android 编译或设备配对功能。不能在未审计情况下整体删除 `app/lib/desktop`。

## 5. 删除前检查命令（建议）

```bash
# 查看 iOS/OHOS/桌面引用
grep -rnE "TargetPlatform\.iOS|Platform\.isIOS|== 'ios'" app/lib --include='*.dart'
grep -rnE "TargetPlatform\.isAndroid|Platform\.isAndroid|== 'android'" app/lib --include='*.dart'
grep -rnE "package:dsh_app/desktop|/desktop/" app/lib --include='*.dart'

# 上游已有验证（在具备 Flutter/Android/Node 的环境）
(cd app && flutter analyze && flutter test)
(cd packages/dsh_client && dart analyze && dart test)
(cd packages/dsh_remote && dart analyze && dart test)
(cd packages/dsh_tavern && dart analyze && dart test)
node --test runtime/tests/*.test.mjs
python3 -I runtime/tests/test_patch_dsh.py
python3 tooling/check_docs_hygiene.py
bash tooling/build-apk.sh -f arm64 --no-companion
```

> 本机审计环境未安装 Flutter/Dart/Java/Android SDK，因此以上构建/测试未在本机执行；结果需在 CI 或开发机确认。

## 6. 明确不建议删除的东西

- `LICENSE`、`THIRD_PARTY_NOTICES.md`、`ASSETS.md`、各子目录许可与字体 OFL。
- `packages/dsh_client`、`packages/dsh_remote`、`packages/dartssh2`、`runtime/bridge`、`runtime/patches`、`runtime/locks` 等 Android 也在使用的共享层。
- Dart 通道接口中 Android 实际使用的 `dsh/runtime`、`dsh/files`、`dsh/media`、`dsh/notify`、`dsh/voice`、`dsh/speech`、`dsh/phone` 等。
- 仅因文件含有 iOS 注释/条件分支就删除整个共享文件。
