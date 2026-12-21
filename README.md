# DSH Go Lite

**English** | [简体中文](README.zh-CN.md)

**Android Native AI Agent Client**

DSH Go Lite is an Android-native AI Agent client built around DSH Engine. It brings chat, tool calling, MCP, skills, sub-agents, workspaces, terminals, scheduling, local plugins, Android phone control, and a lightweight desktop pet into a native Android experience.

The project follows **Android-first, Local-first, Core-first**. Android is the only supported client platform, core agent work should run locally whenever possible, and the DSH Engine, Bridge, and compatibility layer are the highest-priority protection area.

> **Current repository state:** the default branch is `main`, at the latest reported commit `32da2303d`. The Batch 2 and Phase 3 cleanup branches are integrated into `main`. The project is **not release-ready**; see [Project status](#13-project-status).

## 1. Overview

DSH Go Lite solves a specific problem: running and operating a complete agent workspace directly on an Android phone instead of offering only a chat window. The client connects DSH Engine, tool calls, workspaces, terminals, MCP, and local plugins to a native mobile interface. When needed, an SSH host can provide additional remote capacity.

| Identity | Value |
|---|---|
| Product name | **DSH Go Lite** |
| Repository | `dsh-go-lite` |
| Android `applicationId` | `io.github.ccch1mneyyy.dsh_app` |
| Upstream project | `ccch1mneyyy/dsh-Go` |
| Default branch | `main` |
| Latest reported main | `49599c69b` |

## 2. Principles

### Android-first

Android is the only supported client target. iOS, HarmonyOS, Windows, and Linux desktop client code and dedicated host workflows were removed in the cross-platform cleanup. Remaining shared Dart platform branches still need case-by-case auditing.

### Local-first

Core agent capabilities should run locally whenever possible. Local model configuration, tools, workspaces, terminals, plugins, and phone control do not require a GitHub login or a product cloud account. Model requests still go to the model providers configured by the user, so the project does not promise absolute offline operation.

### Core-first

The DSH Engine, Bridge, and compatibility layer (F060) are the highest-priority protection area. Phone control (F038), the desktop pet and floating window (F044), and licensing and notices (F062) are also protected. Peripheral ecosystem cleanup must not break the core Android runtime path.

### Minimal dependencies

The project does not restore GitHub OAuth, product account systems, Gateway Relay, share-worker, hosted sharing, cloud account or device centers, cloud sync, or remote WebUI. Peripheral online and social features that were removed are not part of the current product scope.

### Security-first

- Tool calls follow DSH permission and approval rules.
- Phone control requests accessibility, Shizuku/ADB, OCR, and system capabilities only when needed; high privileges are never granted by default.
- Sensitive steps and human approval boundaries must not be bypassed.
- Local credentials are kept in device secure storage; log redaction remains in place.

## 3. Scope and non-goals

The following are explicitly outside the current scope and must not be restored as part of this project:

- GitHub OAuth, GitHub sign-in, GitHub account binding, token storage, and PR private-repository sign-in.
- Gist token input and Gist upload. Existing Gist share links remain readable anonymously.
- Gateway Relay, share-worker, hosted sharing, and the removed cloud sharing client.
- Product account center, device center, cloud sync, and remote WebUI.
- The removed online social and peripheral ecosystem, including the old Live2D companion and Tavern experiences.

Some legacy modules and localization strings remain and are listed under [Remaining work](#remaining-work-and-next-phases). They must not be treated as completed cleanup.

## 4. Core features

| Feature | Current state | Notes |
|---|---|---|
| Android native client | Implemented | Flutter UI plus Android Kotlin capabilities; `applicationId` remains `io.github.ccch1mneyyy.dsh_app` |
| DSH Engine and Bridge | Implemented | DSH `0.3.0-rc.2` runtime with Node.js `24.22.3`; protected under F060 |
| Conversation and session management | Implemented | Session list, message flow, history, restore, branching, and renaming |
| Model configuration | Implemented | Model providers, API keys/credentials, models, and reasoning depth |
| Agent tool calls | Implemented | DSH agent tools, tool results, background jobs, and sub-agents |
| Human approval and permissions | Implemented | Tool approvals, permission modes, plan mode, and risk confirmation |
| MCP | Implemented | Custom MCP servers and host-side MCP configuration; available connectors depend on the current UI |
| Skills | Implemented | Skill catalog, slash commands, and agent presets |
| Sub-agents | Implemented | Sub-agent and team pages plus the task board; removed peripheral features are out of scope |
| Workspaces | Implemented | Workspaces, file browsing, attachments, and session file references |
| Terminal | Implemented | Session terminal and background jobs; local PTY support depends on the Android runtime |
| Scheduling and automation | Implemented where configured | Scheduled tasks and schedule editing; removed DS Bot and other peripheral features are not promised |
| Android phone control (F038) | Implemented, opt-in | Accessibility, Shizuku/ADB, OCR, basic screen actions, agent tools, safety gates, and approval |
| Android desktop pet (F044) | Implemented | Floating-window pet, basic animation, show/hide, and tap-to-open chat |
| Local plugins | Implemented | Native plugin SDK, local plugin installation and configuration; optional public plugin index |
| SSH remote connection | Implemented | Remote hosts over SSH; this is the supported remote connection path in the current scope |
| File attachments | Implemented | File selection and upload for conversation attachments |
| Voice input and read-aloud | Implemented | Voice input, read-aloud, and related permissions requested on demand |
| Local sharing | Retained | Local share codes, files, replay, and local packs |
| Anonymous GitHub Releases updates | Retained | Public version metadata and APK updates do not require a GitHub login or token |
| Anonymous public PR queries | Retained | Public pull-request metadata and checks are queried anonymously, subject to GitHub rate limits |
| Access/conversation days (F053 subset) | Retained | The access/conversation-day subset remains in scope |
| Licensing and notices (F062) | Retained | Licenses, upstream attribution, and third-party notices must remain intact |

## 5. Architecture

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

- **Android client**: `app/lib/` (Flutter/Dart) and `app/android/` (Kotlin, Manifest, Gradle, native services).
- **DSH Engine**: runtime builds, rootfs, startup, and patch chain under `runtime/`; the core version is determined by `runtime/build-runtime.sh` and the lock files.
- **Bridge**: `runtime/bridge/dsh-go-bridge/`; the app reaches agents, tools, files, terminals, and phone control through the Bridge.
- **Agent path**: the DSH Engine AgentLoop, tool registry, approvals/permissions, and session events are projected into the app through the Bridge.
- **Tool-call path**: model → DSH tool/approval → Bridge → local capability or Android native tool → result returned to the session.
- **Local plugins**: `sdk/plugin-kit/` defines the native plugin protocol; app-side implementation lives in `app/lib/plugins/` and `runtime/bridge/dsh-go-bridge/lib/native/`.
- **MCP**: the DSH/MCP client and the app's MCP configuration page; the actual servers are configured by the user.
- **Phone control**: `app/android/.../phone/` (accessibility, Shizuku/ADB, OCR, safety gates) and `app/lib/phone/`.
- **Desktop pet**: `app/lib/ui/pets/` and the Android floating-window native layer.

Architecture details and protection boundaries: [docs/architecture.md](docs/architecture.md) and [docs/DSH_CORE_PROTECTION.md](docs/DSH_CORE_PROTECTION.md).

## 6. Installation and build

### Requirements

- A Linux x86_64 build host (recommended); JDK 17, Flutter `3.47.7`, Gradle `9.3.1`, Android SDK Platform 36 / Build-Tools `36.0.0`, NDK `28.2.13676358`, CMake `3.22.1`, and Node.js `24.22.3`.
- Device: Android 8.0+; choose `arm64` for physical devices or `x64` for emulators.
- Runtime dependencies are prepared by `tooling/setup-toolchain.sh` and `runtime/build-runtime.sh`; ordinary app development does not require maintainer signing keys or production credentials.

### Build Android from source

```bash
git clone https://github.com/zhenwang1998/dsh-go-lite.git
cd dsh-go-lite
bash tooling/setup-toolchain.sh && source tooling/env.sh
bash runtime/build-runtime.sh arm64-v8a
bash tooling/build-apk.sh -f arm64
```

- For emulators, replace `arm64-v8a`/`arm64` with `x86_64`/`x64`.
- Artifact: `app/build/app/outputs/flutter-apk/app-arm64-release.apk` (release builds require the release signing configuration).
- Install: `adb install -r app/build/app/outputs/flutter-apk/app-arm64-release.apk`.
- Release builds require `app/android/key.properties` with a complete signing key; missing key material fails the build instead of using the debug key.
- For local release signing, copy `app/android/key.properties.example` to `app/android/key.properties` and fill in the keystore path, passwords, and alias. Never commit the real file or secrets; debug builds still use the debug key and work without it.
- Other build options: `bash tooling/build-apk.sh --help`.

These are the documented build commands. An actual APK build has not yet been verified for the current main state; see [Not yet verified](#not-yet-verified).

### First launch

On first launch, the app can use the local runtime, a remote SSH host, or another supported mode. Phone control, desktop pet, notification, and related permissions are requested only when the user enters the corresponding feature. Denying a permission does not block ordinary chat or local agent work.

## 7. Android phone control (F038)

Phone control is an optional Android-specific tool capability:

- **Accessibility**: read the current screen and perform basic actions.
- **Shizuku/ADB**: stronger operation support after the user grants access or connects ADB.
- **OCR**: on-device text recognition, initialized on demand; SDK and data details are in the user guide.
- **Basic screen actions**: tap, swipe, and input are executed through tools and guarded by safety gates.
- **Agent tool calls**: phone control is exposed as DSH tools and can be invoked by the model.
- **Approvals**: sensitive actions, sign-in, payment, and similar steps are blocked or require confirmation according to the safety policy.
- **Permission boundaries**: high privileges are not granted by default. Disabling phone control does not affect ordinary chat, local agents, or SSH.

Permission details, Shizuku/ADB setup, and limitations are covered in the user guide and `docs/design/phone-control.md`.

## 8. Desktop pet and floating window (F044)

The desktop pet is a lightweight Android interaction, not a complete desktop-pet platform:

- Android floating-window display.
- Basic animation and state changes.
- Show and hide.
- Tap to open a DSH conversation.
- Floating-window and related Android permissions are requested on demand.

**The Live2D companion ecosystem is not included.** F044 does not depend on Live2D models, an asset marketplace, or companion social features. Legacy Live2D companion modules are not part of the current feature promise; their remaining cleanup is tracked in the cleanup baseline and in [Remaining work](#remaining-work-and-next-phases).

## 9. DSH Engine and Bridge (F060)

DSH Engine and Bridge are the core runtime path and the highest-priority protected area:

- **DSH Engine**: the local agent runtime, built from the `runtime/` tree with Node.js `24.22.3` and DSH `0.3.0-rc.2`; the exact version is controlled by the runtime build and lock files.
- **Bridge**: `runtime/bridge/dsh-go-bridge/` provides the HTTP/WS contract used by the app, including `/dsh-go/v1/*`.
- **Patch chain**: DSH patches and compatibility layers are retained; tool calls, MCP, skills, sub-agents, scheduling, and Android-native capabilities are reached through this path.
- **Protection rule**: cleanup of peripheral or cloud features must not remove, replace, or bypass the Engine, Bridge, or compatibility layer.

Runtime/Bridge/Memory Replay tests have a known historical failure; see [Known historical failure](#known-historical-failure). This is an unresolved test-suite issue, not a reason to drop the protected runtime path.

## 10. Remote connections

The supported remote connection path in the current scope is **SSH**: connect to a remote host, then run agents, file operations, terminals, and related work in the remote workspace. Authentication is configured on the host edit page.

Gateway Relay, share-worker, product account/device centers, cloud sync, hosted sharing, and remote WebUI are not part of the current product scope and must not be restored. DSH Remote and similar legacy modules are outside this stage's feature promise and require separate evaluation if they are ever revisited.

## 11. Privacy and security

- **Local data**: conversations, settings, workspaces, plugins, and local packs are primarily stored on the device or local host; exact cleanup and backup behavior is described in the app.
- **Network requests**: model requests go to the user-configured model provider; MCP/connectors access external services according to their configuration; anonymous GitHub public API calls (updates and public PR queries) may be rate-limited by GitHub.
- **GitHub login**: GitHub OAuth/Device Flow, GitHub account caches, token input, and account binding have been removed. Core features do not require a GitHub login.
- **GitHub public resources**: anonymous stable GitHub Releases updates, public version metadata, and public PR/repository queries are retained. Users do not need to provide a GitHub token.
- **No product cloud account system**: the app does not require a product cloud account and does not collect anonymous usage statistics. The old share-worker client has been removed.
- **Permission boundaries**: tools, phone control, files, notifications, and the floating window are authorized on demand; sensitive phone-control actions require approval or safety gates.
- **No absolute offline promise**: the local agent core can run locally, but model inference and user-configured external services can require network access.

## 12. Project structure

```text
app/                 Android Flutter client and Kotlin native layer
runtime/             Local DSH Engine, rootfs, startup, patches, and Bridge
packages/            Dart communication and SSH packages retained by the current code
sdk/plugin-kit/      Native plugin author SDK and schema
tooling/             Build, packaging, release, documentation checks, and phone evaluation tools
docs/                Architecture, design, user guides, cleanup baseline, and license index
site/share/          Static share landing-page resources
```

Main entry points: `app/lib/main.dart`, `app/lib/app.dart`, `app/android/`, `runtime/build-runtime.sh`, and `tooling/build-apk.sh`.

## 13. Project status

### Current state

- Default branch: `main`.
- Latest reported main: `49599c69b`.
- The Batch 2 and Phase 3 cleanup branches are integrated into `main` and retained as historical branches.
- The project is **not release-ready**. The remaining work below is open and must not be described as completed.

### Completed milestones

1. **Cross-platform cleanup**: removed iOS, HarmonyOS, Windows, and Linux desktop client code and dedicated workflows.
2. **Cloud infrastructure and peripheral ecosystem cleanup**: removed `services/gateway-relay/` and `services/share-worker/`, plus hosted sharing, anonymous statistics, old online content/social/brand extras, and their clients. The F025 interaction-statistics/like client was also removed. Local share codes, replay, local packs, anonymous GitHub Releases updates, and the optional public plugin index were retained.
3. **GitHub authentication removal**: removed GitHub OAuth Device Flow, account state and token caches, the sign-in page, PR private-repository login, and Gist token upload. The PR panel now uses anonymous public access.
4. **README and project documentation updates**: project documentation, guides, cleanup baseline, feature decisions, and this English-first bilingual README were updated. The protected items F060, F038, F044, and F062 were retained; root `LICENSE`, `THIRD_PARTY_NOTICES.md`, and `ASSETS.md` were not deleted or altered.
5. **Brand and peripheral ecosystem cleanup (Batch 3)**: removed the original website, market and forum deployments, legacy forum/community modules, Tavern engine and UI, Live2D companion and assets, old brand promotion images, and the retired Worker/KV release helper. Android pet, phone control, voice/TTS, local packs, local sharing, anonymous GitHub Releases updates, and the F060 engine patch chain were preserved.

### Preserved capabilities

- DSH Engine and Bridge (F060).
- Android phone control (F038).
- Android desktop pet and floating window (F044).
- Agent tools and approval workflows.
- MCP and local plugins.
- Skills, sub-agents, workspace, terminal, and necessary SSH.
- Local sharing.
- Anonymous GitHub Releases stable updates.
- Anonymous public PR queries.
- Licensing and third-party notices (F062).
- Access/conversation day functionality (F053 subset).

### Remaining work and next phases

The following items are **open**:

- Remove the 41 unused GitHub login/Gist localization keys in a supported Flutter environment.
- Investigate the historical Runtime/Bridge/Memory Replay test failures.
- Complete an actual APK build.
- Complete physical Android device regression.
- Run Dart formatting and Go tests.
- Complete the remaining app-naming and historical-link cleanup (update/release paths now use the Lite repository; historical changelog links remain).
- Prepare stable release readiness.

Some cleanup items remain. Legacy branding/deployment work is outside the current completed scope.

### CI and testing status

Passed:

- Flutter analyze.
- Generated files, tooling, SDK, and web checks.
- Android JVM.
- Dart packages, after retries where applicable.
- Android startup policy.
- Flutter test shards, after retries where applicable.
- Documentation hygiene.
- Guide synchronization: 40 files.
- Localization merge check: 112 parts, 11,810 keys.
- APK runtime tooling tests: 20 tests.
- Release asset tests: 23 tests.

Latest main CI run `50824398845` on `49599c69b`: the above checks passed, with `Dart packages` and `Flutter 9` passing after reruns. The overall workflow is **not green**, because the historical Runtime/Bridge/Memory Replay failure remains. This does not mean the project is release-ready.

### Known historical failure

- **Runtime, Bridge, and Memory Replay test suite** (`Runtime, bridge and memory replay` in CI).
- The failure existed before the recent merges.
- It remains unresolved.

### Not yet verified

- Actual APK build.
- Physical-device regression.
- Dart formatting check.
- Go tests.
- Real-device F038 and F044 end-to-end tests.
- SSH regression.

## 14. Git integration record

| Record | Identifier |
|---|---|
| Original main | `024f1357a` |
| Batch 2 merge | `46f965b02` |
| Phase 3 merge | `c6374d16d` |
| Documentation status update | `b39517399` |
| PR rate-limit wording fix | `b314a4b06` |
| Final generated-file comment synchronization | `49599c69b` |
| Latest reported main | `49599c69b` |
| Remote | `origin/main` |

## 15. Licensing, upstream attribution, and third-party notices

- **Upstream author/source**: `ccch1mneyyy`, upstream project <https://github.com/ccch1mneyyy/dsh-Go>.
- **This repository**: <https://github.com/zhenwang1998/dsh-go-lite>.
- **License**: root code remains under **AGPL-3.0**; `sdk/plugin-kit` and `examples/plugins/*` retain their own directory licenses. Third-party components, fonts, and icons are covered by `THIRD_PARTY_NOTICES.md`, `ASSETS.md`, and the `LICENSE` files in individual subdirectories.
- Brand assets such as upstream names and logos are governed by `ASSETS.md`. Copyright notices, third-party notices, and license files must not be deleted or altered as part of cleanup.
- Product identity remains **DSH Go Lite**; the repository name `dsh-go-lite` and Android `applicationId` `io.github.ccch1mneyyy.dsh_app` are unchanged.

---

**DSH Go Lite** · Android Native AI Agent Client · Android-first · Local-first · Core-first
