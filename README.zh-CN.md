<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/zhenwang1998/dsh-go-lite/main/app/assets/brand/glyph-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/zhenwang1998/dsh-go-lite/main/app/assets/brand/glyph-light.svg">
    <img src="https://raw.githubusercontent.com/zhenwang1998/dsh-go-lite/main/app/assets/brand/glyph-light.svg" width="116" alt="DSH Go Lite">
  </picture>
</p>

<h1 align="center">DSH Go Lite</h1>

<p align="center"><b>Android 原生 AI Agent 客户端</b><br>
Android-first · Local-first · Core-first</p>

<p align="center">
  <a href="https://github.com/zhenwang1998/dsh-go-lite/releases/latest"><img alt="Release" src="https://img.shields.io/github/v/release/zhenwang1998/dsh-go-lite?style=for-the-badge&label=release&color=4D6BFE"></a>
  <a href="https://github.com/zhenwang1998/dsh-go-lite/releases/latest"><img alt="下载 APK" src="https://img.shields.io/badge/download-APK-4D6BFE?style=for-the-badge&logo=android&logoColor=white"></a>
  <img alt="Android 8.0+" src="https://img.shields.io/badge/Android-8.0%2B-3DDC84?style=for-the-badge&logo=android&logoColor=white">
  <img alt="生产签名" src="https://img.shields.io/badge/signing-production%20verified-16a34a?style=for-the-badge">
</p>

<p align="center">
  <a href="https://github.com/zhenwang1998/dsh-go-lite/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/zhenwang1998/dsh-go-lite/actions/workflows/ci.yml/badge.svg?branch=main"></a>
  <img alt="DSH Engine" src="https://img.shields.io/badge/DSH%20Engine-0.3.0--rc.2-4D6BFE?style=for-the-badge">
  <img alt="无需账号" src="https://img.shields.io/badge/account-not%20required-16a34a?style=for-the-badge">
  <a href="LICENSE"><img alt="许可证 AGPL-3.0" src="https://img.shields.io/badge/license-AGPL--3.0-4D6BFE?style=for-the-badge"></a>
</p>

[English](README.md) | **简体中文**

---

> **一个 APK，一个本地 Agent 工作区。**<br>
> DSH Go Lite 基于 DSH Engine，以 Android 原生和本地优先为核心；账号、云端托管和非 Android 平台已删除。

**交流 QQ 群：`1121760678`**

最新正式**生产签名**版本是 **v3.0.1** — [立即下载](https://github.com/zhenwang1998/dsh-go-lite/releases/latest) · [发布说明](docs/release-notes-3.0.1.md)。

## 🧹 去其糟粕，取其精华

### 我们删了什么

- **非 Android 客户端**：iOS、Windows、Linux、鸿蒙。
- **账号与云端**：产品账号、GitHub OAuth、Gist token、云端配对与云同步；Gateway Relay、share-worker、托管分享、设备中心、远程 WebUI、外部 Agent 后端。
- **社区与内容生态**：在线社交、Live2D 伙伴市场与酒馆。
- **上游品牌素材**：上游品牌图形（鱼尾与气泡）、启动图标、桌宠（Deepy 小鲸鱼 / 小粉鱼 / 鲸娘）和鲸鱼尾巴图集。这些素材不在 AGPL-3.0 授权范围内，已从仓库和 APK 移除；来源与许可说明保留在 [NOTICE](NOTICE)、[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) 和 [ASSETS.md](ASSETS.md)。
- **旧更新源**：已退役的 `dl.chimneys.ai` 默认更新源。

### 我们改了什么

- **安装身份**：Android 包名与 namespace 改为 `io.github.zhenwang1998.dsh_app`；3.0.0 起为独立安装，3.0.1 可直接覆盖 3.0.0。
- **作者与仓库**：改为 Zhen Wang（`zhenwang1998`）；应用内关于页、分享链接、更新源、Issue 模板与文档同步更新。
- **品牌外观**：删除的上游品牌素材换成简单几何占位图；保留 **DSH Go Lite** 名称。占位品牌图形、启动图标、桌宠与鲸鱼素材以 CC0-1.0 提供。
- **更新**：使用本项目 GitHub Releases，匿名可用；提供 `SHA256SUMS` 与 `update.json`。
- **社区**：交流 QQ 群 `1121760678`。
- **许可证与归属**：继续使用 AGPL-3.0；[NOTICE](NOTICE) 记录上游来源与修改内容；`LICENSE`、`THIRD_PARTY_NOTICES.md` 及必要的第三方署名保留。
- **3.0.1 修复**：SDK/CLI 安装不再扫描调用方 PATH 之外的系统目录；Direct 模式 PTY 不再使用宿主 systemd scope。

### 我们保留了什么

- DSH Engine `0.3.0-rc.2` + Bridge + 本地 Node.js `24.22.3`，真正的 Agent 工具调用。
- 会话、历史、恢复、分支、MCP、技能、子代理、工作区、附件、终端与调度。
- Android 原生：手机操控（无障碍 / Shizuku / ADB、OCR、屏幕操作与审批）、语音输入与 TTS、像素宠物与悬浮窗、本地插件、本地分享、SSH 远程主机。
- 本地优先：DSH Engine 与 Agent 工作区在设备本地运行；模型密钥留在本机；只有你配置的模型服务请求会离开设备。
- 隐私与权限：敏感工具调用需要审批；手机操控、麦克风、通知、悬浮窗权限只在进入对应功能时申请。
- 无强制账号：不需要产品账号、GitHub 登录、云端配对；检查更新也不需要登录。

## 📦 版本 v3.0.1

| | |
|---|---|
| Release | [**DSH Go Lite 3.0.1**](https://github.com/zhenwang1998/dsh-go-lite/releases/tag/v3.0.1) |
| APK | `dsh-go-lite-3.0.1-arm64.apk` |
| ABI / 包名 | `arm64-v8a` · `io.github.zhenwang1998.dsh_app` |
| 版本 | `3.0.1`（`12280258`） |
| 大小 | `273,173,650` bytes |
| SHA-256 | `0bb88b859b3eb30c89dde54f91087cc940a46c04e28354ab596733f6d1a180e5` |
| 签名 | **生产签名**，v1/v2/v3，单签名者 |
| 证书 SHA-256 | `7D:DF:CE:EA:A1:FE:B1:DC:ED:E0:20:C8:FF:FA:B5:EB:F6:7A:D4:A9:45:D7:8C:C4:D4:00:26:62:0F:C1:82:53` |

> [!IMPORTANT]
> 3.0.1 沿用 3.0.0 的包名与生产签名，可直接覆盖安装 3.0.0。仍在使用 2.2.x 的用户需要先卸载旧版，因为包名已改变。安装前请核对上面的证书指纹。物理设备验证和真实 16 KB Android 运行时验证仍**待完成**；静态 ELF/ZIP 对齐检查已通过。

Release 资产：APK、`SHA256SUMS`、`update.json`。APK 为生产签名，用于与后续同证书版本保持升级连续性。

## 🛠 从源码构建

环境：Linux x86_64 构建主机、JDK 17、Flutter `3.47.7`、Gradle `9.3.1`、Android SDK Platform 36、Build Tools `36.0.0`、NDK `28.2.13676358`、CMake `3.22.1`、Node.js `24.22.3`。

```bash
git clone https://github.com/zhenwang1998/dsh-go-lite.git
cd dsh-go-lite
bash tooling/setup-toolchain.sh && source tooling/env.sh
bash runtime/build-runtime.sh arm64-v8a
bash tooling/build-apk.sh -f arm64
```

- `arm64` 是正式设备构建；`x64` 用于模拟器。
- Debug 构建不需要生产签名；Release 构建缺少完整签名密钥时会 fail closed，不会回退 debug key；本地签名通过 `app/android/key.properties` 提供，且绝不能提交该文件。
- 签名与发版流程见 [CONTRIBUTING.md](CONTRIBUTING.md) 和 [docs/release.md](docs/release.md)。

## 🔐 信任与边界

- 工具调用遵守 DSH 权限与审批规则；高风险操作需要确认。
- 手机操控默认关闭，按需授权，并遵守共享授权边界。
- 不需要产品账号、GitHub OAuth、Gist token，也没有隐藏的云端配对。
- 更新源公开；App 会校验 APK 签名和 SHA-256。
- 模型请求会发送到你配置的模型服务；“本地优先”不等于所有模型调用都在线离线完成。

## 📚 文档

- [使用说明](docs/guide/README.md)
- [架构](docs/architecture.md)
- [Android 平台说明](docs/ANDROID_NATIVE.md)
- [发版流程](docs/release.md)
- [贡献指南](CONTRIBUTING.md) · [安全](SECURITY.md)
- [第三方声明](THIRD_PARTY_NOTICES.md) · [品牌素材](ASSETS.md)
- [更新记录](docs/changelog.md)

## 📜 许可证与归属

根目录代码使用 **AGPL-3.0**。本版本基于 `ccch1mneyyy/dsh-Go` 修改，上游版权与来源声明保留在 [NOTICE](NOTICE)，修改内容也在其中注明。品牌与美术素材说明见 [ASSETS.md](ASSETS.md)；第三方组件与声明见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。DSH Go Lite 是独立项目，不是 DeepSeek 官方产品。

<p align="center"><a href="https://github.com/deepseek-ai/deepseek-harness"><img alt="Powered by DSH" src="https://img.shields.io/badge/powered_by-dsh-4D6BFE?style=flat-square&logo=deepseek&logoColor=white"></a></p>

<p align="center"><sub><b>DSH Go Lite</b> · Android 原生 AI Agent 客户端 · Android-first · Local-first · Core-first</sub></p>
