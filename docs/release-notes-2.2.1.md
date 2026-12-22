# DSH Go Lite 2.2.1

DSH Go Lite is an Android Native AI Agent Client: a Flutter/Android-native front end around the DSH Engine, Bridge, and a local Linux runtime. It is Android-first, local-first, and core-first.

This is the first official DSH Go Lite release signed with the project's production Android signing identity. The existing `v2.2.0` tag predates the Lite production release and was not overwritten or moved; this release therefore uses the next version, `2.2.1`.

## Included capabilities

- Android-native chat, sessions, history, restore, branching, and conversation management.
- Local DSH Engine and Bridge with the pinned DSH `0.3.0-rc.2` runtime and Node.js `24.22.3`.
- Model/provider configuration, reasoning depth, tool calls, approvals, permissions, skills, sub-agents, MCP configuration, workspaces, file attachments, and a local terminal.
- Android phone control (F038): optional Accessibility and Shizuku/ADB access, OCR, screen actions, safety gates, and approvals.
- Speech input and read-aloud (F040), desktop pet and floating overlay (F044), and access/conversation-day features (F053).
- Local plugins, local sharing, and SSH remote connections.
- Anonymous GitHub Releases update checks from `zhenwang1998/dsh-go-lite`; no product account or GitHub login is required.

## Installation

Download `dsh-go-lite-2.2.1-arm64.apk` from the release assets. The APK is signed for upgrade compatibility with future DSH Go Lite releases using the same production signing identity. `SHA256SUMS` contains the APK SHA-256 checksum.

## Validation status

- Production signing certificate verification and APK signature verification were completed before publication and are recorded by the release workflow.
- Physical-device validation has **not** been completed for this release.
- Real 16 KB Android runtime validation has **not** been completed; static ELF/ZIP alignment checks are not a runtime test.
- ABI: `arm64-v8a`. Package: `io.github.ccch1mneyyy.dsh_app`.

No GitHub account, token, or cloud product account is required to check for or download this release.

[![](https://img.shields.io/badge/powered_by-dsh-4D6BFE?style=flat-square&logo=deepseek&logoColor=white)](https://github.com/deepseek-ai/deepseek-harness)
