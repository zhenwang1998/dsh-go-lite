# DSH Go Lite 3.0.0

DSH Go Lite is an Android Native AI Agent Client: a Flutter/Android-native front end around the DSH Engine, Bridge, and a local Linux runtime.

## 3.0.0 — rebrand and new Android package

This is a major identity release for DSH Go Lite.

- **New Android package:** the application ID and namespace are now `io.github.zhenwang1998.dsh_app`. Because the package ID changed, 3.0.0 is a fresh install and cannot be installed over a 2.2.x build; uninstall the old app before installing this one.
- **Author and repository identity:** the app now presents **Zhen Wang** (`zhenwang1998`) as the author, with links to `https://github.com/zhenwang1998/dsh-go-lite` and the author's GitHub profile.
- **Brand artwork replaced:** upstream brand glyphs, launcher icons, pet artwork and whale-tail sprites that are not covered by the AGPL-3.0 grant were removed and replaced with simple geometric placeholders generated for this release. The app name remains **DSH Go Lite**.
- **License and attribution preserved:** the project remains AGPL-3.0. The upstream source attribution and modification notice are in `NOTICE`, the license is unchanged in `LICENSE`, and third-party notices remain in `THIRD_PARTY_NOTICES.md`.
- **Version:** 3.0.0. The release APK is `dsh-go-lite-3.0.0-arm64.apk`.

All previously available Android features (local DSH Engine, chat, tools, MCP, skills, sub-agents, workspaces, terminal, phone control, speech, local plugins, local sharing, SSH, and anonymous GitHub Releases updates) remain available.

## 安装

下载 `dsh-go-lite-3.0.0-arm64.apk`。由于包名从 `io.github.ccch1mneyyy.dsh_app` 改为 `io.github.zhenwang1998.dsh_app`，这是独立安装，**不能覆盖安装 2.2.x**；请先卸载旧版本。新版本继续使用同一套生产签名密钥，后续 3.x 版本可正常覆盖升级。`SHA256SUMS` 提供 APK 校验值。

## 变更

- **新的 Android 包名**：`io.github.zhenwang1998.dsh_app`（应用 ID 与 namespace 同步修改），代码目录、Manifest、测试和发版校验全部更新。
- **作者与仓库信息**：应用内关于页、首次启动官方渠道页、分享链接、更新源、Issue 模板、开发技能与文档改为 Zhen Wang / `zhenwang1998`。
- **品牌素材替换**：原上游品牌标识、启动图标、桌宠（Deepy 小鲸鱼、小粉鱼、鲸娘）与鲸鱼尾巴图集不在 AGPL-3.0 授权范围内，已从仓库和 APK 移除，替换为简单几何占位图；保留 **DSH Go Lite** 名称。
- **许可证与归属**：继续使用 AGPL-3.0，新增 [NOTICE](https://github.com/zhenwang1998/dsh-go-lite/blob/main/NOTICE) 说明上游来源与修改内容；`LICENSE`、`THIRD_PARTY_NOTICES.md` 及必要的第三方署名保持不变。
- **版本**：3.0.0；APK 文件名 `dsh-go-lite-3.0.0-arm64.apk`。

## 验证状态

- APK 由发布工作流使用生产签名密钥构建，并校验包名、版本、标签、ABI、签名方案与证书指纹。
- 尚未在实体设备上完成安装与运行验证。
- 尚未完成真实 16 KB Android 运行时验证；静态 ELF/ZIP 对齐检查不等同于运行时验证。
- ABI：`arm64-v8a`；包名：`io.github.zhenwang1998.dsh_app`。

无需 GitHub 账号、token 或云端产品账号即可检查和下载更新。

[![](https://img.shields.io/badge/powered_by-dsh-4D6BFE?style=flat-square&logo=deepseek&logoColor=white)](https://github.com/deepseek-ai/deepseek-harness)
