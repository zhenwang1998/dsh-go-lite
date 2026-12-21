# 分享码与本地回放

职责：定义插件/配置分享码（`dshgo://share/*`、`.dshgo` 文件）与本地回放查看器的格式、脱敏边界和 Cloudflare 资源拓扑。托管对话链接客户端已随 F050 退役；服务端相关章节保留到 `services/share-worker` 删除。

## 核心入口路径

| 模块 | 路径 |
|---|---|
| 分享码编解码与导入导出 | `app/lib/share_code/`（`share_codec.dart`, `share_models.dart`, `share_link.dart`, `conversation_share.dart`, `replay_viewer.g.dart`）、`app/lib/ui/share_code/`、`app/lib/ui/share/` |
| 深链与落地页 | `app/lib/links/app_links.dart`、`app/tool/make_replay_viewer.py`、`site/share/{index.html,share.js,viewer.js}` |
| Cloudflare Worker 服务端 | `services/share-worker/src/`（`index.ts`, `routes.ts`, `api.ts`, `download-page.ts`, `stats.ts`, `github.ts`）、`services/share-worker/wrangler.jsonc` |

## 1. 分享码与 `.dshgo` 文件

| 载体 | 格式 | 用途 |
|---|---|---|
| App 深链 | `dshgo://share/<kind>?p=<code>` / `dshgo://share/profile?gist=<id>&c=<sum>` | App 间直接拉起导入（`kind`: `plugin` / `profile`） |
| 网页落地页 | `https://go.chimneys.ai/share/#p=<code>`（兼容旧 `go.dshtui.com/share/` 与 GitHub Pages） | 聊天软件转发预览并唤起 App |
| 本地文件 | `*.dshgo`（`application/vnd.dshgo+json`） | 分享面板存文件、微信等工具转发 |

- **安全不变量**：配置导出必须经 `settings_sanitizer.dart` 剥离全部 API Key / token / 凭据；对话分享导出必经脱敏器；导入覆盖本机配置前先建 `restore_point.dart` 还原点。

## 2. 托管对话链接（已退役）

App 端的端到端加密托管对话链接客户端（`app/lib/share_hosted/`、`app/lib/ui/share_hosted/`）已删除；`services/share-worker` 中的历史 API 仍待随服务删除。

## 3. Cloudflare 资源拓扑

| 资源 | 标识与职责 |
|---|---|
| Worker & 域名 | `dshgo-share` → `go.chimneys.ai`（公开下载桶域名 `dl.chimneys.ai`） |
| R2 桶 | `dshgo-share`（私有：托管密文、工坊状态）；`dshgo-dl`（公开读：发版产物、工坊公开包、`market/` 索引） |
| KV / Durable Object | `dshgo-share-quota`（限额）；`BetaGuard`（内测通道）；`StatsSalt`（日轮换匿名盐） |
| Analytics Engine | `dshgo_downloads`、`dshgo_checks`、`dshgo_usage`（不存 IP，统计维度见 [usage-metrics.md](usage-metrics.md) 与 [../release.md](../release.md)） |
| Secrets（仅仓库外） | `ADMIN_KEY`、`BETA_SECRET`、`USAGE_SECRET` |

## 最小验证命令

```bash
(cd app && flutter test test/share_code/ test/share/)
(cd services/share-worker && npm test)
```
