<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/zhenwang1998/dsh-go-lite/main/app/assets/brand/glyph-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/zhenwang1998/dsh-go-lite/main/app/assets/brand/glyph-light.svg">
    <img src="https://raw.githubusercontent.com/zhenwang1998/dsh-go-lite/main/app/assets/brand/glyph-light.svg" width="116" alt="DSH Go Lite">
  </picture>
</p>

<h1 align="center">DSH Go Lite</h1>

<p align="center"><b>Android Native AI Agent Client</b><br>
Android-first · Local-first · Core-first</p>

<p align="center">
  <a href="https://github.com/zhenwang1998/dsh-go-lite/releases/latest"><img alt="Release" src="https://img.shields.io/github/v/release/zhenwang1998/dsh-go-lite?style=for-the-badge&label=release&color=4D6BFE"></a>
  <a href="https://github.com/zhenwang1998/dsh-go-lite/releases/latest"><img alt="Download APK" src="https://img.shields.io/badge/download-APK-4D6BFE?style=for-the-badge&logo=android&logoColor=white"></a>
  <img alt="Android 8.0+" src="https://img.shields.io/badge/Android-8.0%2B-3DDC84?style=for-the-badge&logo=android&logoColor=white">
  <img alt="Production signed" src="https://img.shields.io/badge/signing-production%20verified-16a34a?style=for-the-badge">
</p>

<p align="center">
  <a href="https://github.com/zhenwang1998/dsh-go-lite/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/zhenwang1998/dsh-go-lite/actions/workflows/ci.yml/badge.svg?branch=main"></a>
  <img alt="DSH Engine" src="https://img.shields.io/badge/DSH%20Engine-0.3.0--rc.2-4D6BFE?style=for-the-badge">
  <img alt="No account required" src="https://img.shields.io/badge/account-not%20required-16a34a?style=for-the-badge">
  <a href="LICENSE"><img alt="License AGPL-3.0" src="https://img.shields.io/badge/license-AGPL--3.0-4D6BFE?style=for-the-badge"></a>
</p>

**English** | [简体中文](README.zh-CN.md)

---

> **One APK. A real agent workspace. No mandatory account.**  
> DSH Go Lite puts the DSH Engine, tool calling, MCP, skills, sub-agents, workspaces, terminal, Android phone control, and a pixel pet into a native Android client.

The latest **production-signed** release is **v3.0.1** — [download it](https://github.com/zhenwang1998/dsh-go-lite/releases/latest) · [release notes](docs/release-notes-3.0.1.md).

## ✨ The essence

DSH Go Lite is not a chat wrapper. It is a **local agent workspace** that lives on your phone:

| | What it means |
|---|---|
| **Android-first** | Native Flutter UI + Android Kotlin capabilities; phone control and overlay are first-class, not browser features. |
| **Local-first** | The DSH Engine and agent workspace run on-device. Model keys stay local; only the model provider requests you configure leave the device. |
| **Core-first** | DSH Engine, Bridge, tools, sessions and protected runtime behavior are the highest priority. Everything else exists to make that core usable. |
| **No lock-in** | No product account, no GitHub login, no cloud pairing, no mandatory login to check for updates. |

## 🧠 Inside the app

| | |
|---|---|
| **Agent core** | DSH Engine `0.3.0-rc.2` + local Node.js `24.22.3`; sessions, history, restores, branching, tool calls, approvals, MCP, skills, sub-agents, workspaces, attachments, terminal and scheduling. |
| **Android-native** | Phone control with Accessibility / Shizuku / ADB, OCR, screen actions and approvals; speech input and TTS; pixel pet and floating overlay; local plugins; local sharing; SSH remote hosts. |
| **Local runtime** | DSH Bridge (`/dsh-go/v1/*`), local Linux userland via proot, local files, local workspaces. No remote WebUI or cloud sync is required. |
| **Privacy** | Sensitive tool calls ask for approval. Phone control, microphone, notifications and overlay permissions are requested only when the feature is used. |
| **Updates** | Anonymous GitHub Releases, with `SHA256SUMS` and `update.json`; no account or token. |

### Architecture

```mermaid
flowchart LR
    U[You] --> APP[DSH Go Lite<br/>Native Android UI]
    APP --> BRIDGE[DSH Bridge<br/>HTTP / WebSocket]
    BRIDGE --> ENGINE[DSH Engine<br/>Local Node runtime]
    ENGINE --> AGENT[Tools · MCP · Skills · Sub-agents]
    ENGINE --> WORK[Workspace · Files · Terminal]
    APP --> PHONE[Phone Control<br/>Accessibility / Shizuku / ADB]
    APP --> PET[Pixel Pet · Overlay]
    APP --> SPEECH[Speech · TTS]
    ENGINE <--> SSH[SSH Remote Host]
```

## 🧹 Sharpened, not bloated

**Kept — the essence**

- DSH Engine, Bridge and real Agent tool calling.
- MCP, skills, sub-agents, workspaces, terminal and scheduling.
- Android phone control, speech, pixel pet and overlay.
- Local plugins, local sharing, SSH and anonymous updates.
- Conversation-day/access features and local settings.

**Cut — the distractions**

- Product accounts, GitHub OAuth, Gist tokens and cloud pairing.
- Gateway Relay, share-worker, hosted sharing and cloud sync.
- Device center, remote WebUI and external Agent backends.
- The online social ecosystem, Live2D companion marketplace and Tavern.
- iOS, Windows, Linux and HarmonyOS client targets.
- The retired `dl.chimneys.ai` default update feed.

## 📦 Release v3.0.1

| | |
|---|---|
| Release | [**DSH Go Lite 3.0.1**](https://github.com/zhenwang1998/dsh-go-lite/releases/tag/v3.0.1) |
| APK | `dsh-go-lite-3.0.1-arm64.apk` |
| ABI / package | `arm64-v8a` · `io.github.zhenwang1998.dsh_app` |
| Version | `3.0.1` (`12280258`) |
| Size | `273,173,650` bytes |
| SHA-256 | `0bb88b859b3eb30c89dde54f91087cc940a46c04e28354ab596733f6d1a180e5` |
| Signing | **Production-signed**, v1/v2/v3, one signer |
| Certificate SHA-256 | `7D:DF:CE:EA:A1:FE:B1:DC:ED:E0:20:C8:FF:FA:B5:EB:F6:7A:D4:A9:45:D7:8C:C4:D4:00:26:62:0F:C1:82:53` |

> [!IMPORTANT]
> Version 3.0.1 keeps the package and production signing introduced in 3.0.0, so it installs over 3.0.0. Users still on a 2.2.x build must uninstall the old app first because the package ID changed. Verify the certificate fingerprint above before installing. Physical-device validation and real 16 KB Android runtime validation are still **pending**; static ELF/ZIP alignment checks passed.

Release assets: APK, `SHA256SUMS`, `update.json`. The APK is production-signed and intended for upgrade continuity with later releases using the same certificate.

## 🛠 Build from source

Requirements: Linux x86_64 build host, JDK 17, Flutter `3.47.7`, Gradle `9.3.1`, Android SDK Platform 36, Build Tools `36.0.0`, NDK `28.2.13676358`, CMake `3.22.1`, and Node.js `24.22.3`.

```bash
git clone https://github.com/zhenwang1998/dsh-go-lite.git
cd dsh-go-lite
bash tooling/setup-toolchain.sh && source tooling/env.sh
bash runtime/build-runtime.sh arm64-v8a
bash tooling/build-apk.sh -f arm64
```

- `arm64` is the official device build; `x64` is for emulators.
- Debug builds work without production signing. Release builds require a complete signing key and fail closed without one; provide it through `app/android/key.properties` and never commit that file.
- See [CONTRIBUTING.md](CONTRIBUTING.md) and [docs/release.md](docs/release.md) for signing and release procedures.

## 🔐 Trust & boundaries

- Tool calls follow DSH permission and approval rules; high-risk actions require confirmation.
- Phone control is opt-in and respects the shared authorization boundary.
- No product-account requirement, no GitHub OAuth, no Gist token and no hidden cloud pairing.
- Updates are public; APK signatures and SHA-256 hashes are checked by the app.
- Model requests go to the model providers you configure. “Local-first” does not mean every model call stays offline.

## 📚 Docs

- [User guide](docs/guide/README.md)
- [Architecture](docs/architecture.md)
- [Android platform notes](docs/ANDROID_NATIVE.md)
- [Release process](docs/release.md)
- [Contributing](CONTRIBUTING.md) · [Security](SECURITY.md)
- [Third-party notices](THIRD_PARTY_NOTICES.md) · [Brand assets](ASSETS.md)
- [Changelog](docs/changelog.md)

## 📜 License & attribution

Root code is licensed under **AGPL-3.0**. This release is a modified version of `ccch1mneyyy/dsh-Go`; the upstream copyright and source attribution are retained in [NOTICE](NOTICE), and the modifications are marked there. Brand assets are described in [ASSETS.md](ASSETS.md); third-party components and notices are in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). DSH Go Lite is an independent project, not an official DeepSeek product.

<p align="center"><a href="https://github.com/deepseek-ai/deepseek-harness"><img alt="Powered by DSH" src="https://img.shields.io/badge/powered_by-dsh-4D6BFE?style=flat-square&logo=deepseek&logoColor=white"></a></p>

<p align="center"><sub><b>DSH Go Lite</b> · Android Native AI Agent Client · Android-first · Local-first · Core-first</sub></p>
