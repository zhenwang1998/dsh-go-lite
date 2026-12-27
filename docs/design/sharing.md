# 分享码与本地回放

职责：定义插件/配置分享码（`dshgo://share/*`、`.dshgo` 文件）与本地回放查看器的格式、脱敏边界。托管对话链接客户端已随 F050 退役，`services/share-worker` 云端 Worker 已随 F036 删除。

## 核心入口路径

| 模块 | 路径 |
|---|---|
| 分享码编解码与导入导出 | `app/lib/share_code/`（`share_codec.dart`, `share_models.dart`, `share_link.dart`, `conversation_share.dart`, `replay_viewer.g.dart`）、`app/lib/ui/share_code/`、`app/lib/ui/share/` |
| 深链与落地页 | `app/lib/links/app_links.dart`、`app/tool/make_replay_viewer.py`、`site/share/{index.html,share.js,viewer.js}` |

## 1. 分享码与 `.dshgo` 文件

| 载体 | 格式 | 用途 |
|---|---|---|
| App 深链 | `dshgo://share/<kind>?p=<code>` / `dshgo://share/profile?gist=<id>&c=<sum>` | App 间直接拉起导入（`kind`: `plugin` / `profile`） |
| 网页落地页 | `https://zhenwang1998.github.io/dsh-go-lite/share/#p=<code>`（兼容旧 `go.chimneys.ai/share/`、`go.dshtui.com/share/`） | 聊天软件转发预览并唤起 App |
| 本地文件 | `*.dshgo`（`application/vnd.dshgo+json`） | 分享面板存文件、微信等工具转发 |

- **安全不变量**：配置导出必须经 `settings_sanitizer.dart` 剥离全部 API Key / token / 凭据；对话分享导出必经脱敏器；导入覆盖本机配置前先建 `restore_point.dart` 还原点。

## 2. 托管对话链接（已退役）

App 端的端到端加密托管对话链接客户端（`app/lib/share_hosted/`、`app/lib/ui/share_hosted/`）已删除；`services/share-worker` 中的历史 API 已随服务删除。

## 最小验证命令

```bash
(cd app && flutter test test/share_code/ test/share/)
```
