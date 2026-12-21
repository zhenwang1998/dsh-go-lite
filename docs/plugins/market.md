# 发布与上架

写好的插件要走三层：npm 包 → 市场索引 → App 里能装。三层互相独立，逐层确认。

## 1. 发布 npm 包

基础是 npm 包，构建与发布流程见[从零到市场](from-zero.md)第 6 节。要点：

- 包名自己拥有；`cordis.patch.yml` 的 `name` 与包名完全一致；带 scope 的包名在 YAML 里加引号。
- `engines.dsh` 与 peer 写实际验证过的版本范围。
- `repository` 指向真实的公开仓库；`keywords` 加 `dsh-plugin`、`dsh-bundle`。
- 选择 OSI 认可的许可并提供 LICENSE，元数据与实际内容一致。
- 发布：仅适用于没有 `prepare`/`prepublishOnly` 等构建脚本的插件，可用 `npm publish --access public --ignore-scripts`；依赖这些脚本的插件，先按[从零到市场](from-zero.md)第 6 节完成构建与测试再发布。用 `npm view <包名> name version repository dist.integrity --json` 核对。

## 2. 进入第三方社区目录（DSH Market Pro 与 dshfind）

App 的插件市场展示第三方社区目录：默认接入 **DSH Market Pro**，并保留 **dshfind** 供用户在页内一键切换。两者均由第三方独立维护，**非 DeepSeek 或 DSH Go 官方，收录不代表安全审查**。

- **DSH Market Pro（默认社区源）**：
  - format-1 索引：`https://dsh-market-pro.com/index.json`（App 内置 Fastly / jsDelivr 镜像兜底与本地 ETag 文件缓存）。
  - 由 Bruce Van 以 MIT 协议开源维护（[awesome-dsh-plugin-pro](https://github.com/bruc3van/awesome-dsh-plugin-pro)）。
  - 特点：分类清晰、附带国内可达镜像，同时收录 npm 包与 Git 仓库源（Git 源插件在安装时需要目标主机可访问 GitHub）。
- **dshfind（可一键切换的备选社区源）**：
  - format-1 索引：`https://api.dshfind.com/market/dsh-index.json`（同样支持本地 ETag 文件缓存）。
  - 特点：覆盖全量 npm 插件包（均为 npm 源），但国内直连可能受阻。
  - 进入条件（2026-10）：先给公开仓库加 `dsh-plugin` topic，核对 npm 的 `repository` 回链，发现任务会在刷新时处理（不承诺固定时间到账）；需满足识别为插件、未被标记风险、带 bundle、已发布到 npm、回链匹配、包名与版本有效；`@deepseek-ai/*` 不收录。版本兼容性由安装端另外检查，风险标记由市场给出、作者不能自设。

## 3. 上游官方市场（Lite App 不接入）

Lite App 已移除官方在线市场，不再读取官方索引或 sidecar，也不再显示固定版本、风险标记和自动检查结果。仓库的 `market/` 目录仍保留上游目录数据供后续清理；下面保留上游投稿规则备查，但投稿后不会出现在 Lite App 的插件市场。

### 投稿步骤

1. 到 [dsh-go-market](https://github.com/ccch1mneyyy/dsh-go-market) 仓库，按「提交插件」的说明在 `plugins/` 新增一个 JSON 条目（非 scoped 包用 `<包名>.json`，scoped 包用 `@scope__name.json`）。
2. 条目只写作者字段：`name`、`version`、`title`、`summary`、`category`（必填），以及可选的 `tags`、`keywords`、`screenshots`、`homepage`；`tier`、`risk`、`integrity` 与鸿蒙静态扫描结果由该仓库的构建生成，作者不能自设。
3. 提 PR 前在市场仓库根目录运行单文件本地预检，只检查你新增或修改的那一条：
   ```sh
   node scripts/check.mjs plugins/<文件名>.json
   ```
4. 预检通过后提交 PR。审核与自动合并按该仓库的规则执行。**规则以仓库为准**，本文只描述上游数据格式；Lite App 不再读取这些数据。

### 分类、标签与搜索词

- **一级分类（`category`，单选必填）**：从以下 10 个固定分类中选 1 个：

  | `category` | 中文 | English |
  |---|---|---|
  | `usage` | 用量与费用 | Usage & Cost |
  | `memory` | 记忆与上下文 | Memory & Context |
  | `models` | 模型与渠道 | Models & Providers |
  | `media` | 媒体与语音 | Media & Voice |
  | `search` | 搜索与知识 | Search & Knowledge |
  | `productivity` | 效率与写作 | Productivity & Writing |
  | `communication` | 消息与互联 | Messaging & Bridges |
  | `tools` | 系统与开发工具 | Dev & System Tools |
  | `fun` | 游戏与趣味 | Games & Fun |
  | `other` | 其他 | Other |

- **二级标签（`tags`，可选，建议填 1–4 个，导出到 format-1 `metadata.labels`）**：从以下 18 个受控标签中选择：
  - `quota`（余额与额度）、`context`（上下文管理）、`long-memory`（长期记忆）、`provider`（模型渠道）、`web-search`（联网搜索）、`image`（图像与视觉）、`video`（视频）、`voice`（语音）、`mcp`（MCP）、`preset`（预设与提示词）、`import`（导入与迁移）、`im`（即时通讯）、`remote`（远程与跨端）、`android`（手机增强）、`desktop`（桌面端）、`dev`（开发与调试）、`research`（科研与文档）、`game`（游戏与二游）。
- **搜索关键词（`keywords`，可选）**：最多 8 个短词，导出到 format-1 `metadata.keywords`，用于补充中英文别名检索。

### 要点与生效时间

- 每个条目钉一个**精确版本**，且与 npm 上的版本一致。
- 截图只用 HTTPS，最多 4 张。
- 许可必须是 OSI 认可；包体积有上限（50 MiB 量级，以仓库规则为准）。
- **官方身份只来自该仓库的 `policy.json`**，作者无法自行声明「官方」。
- 上游市场的风险标记描述包具备的能力，**不代表安全保证**；Lite App 已不再展示这些标记或据此确认安装。
- **合并后生效时间**：PR 自动合并后，需等待 GitHub Pages 定时发布（约 10 分钟）以及 CDN / Worker 刷新（约 10 分钟）才会进入上游索引；Lite App 不再读取该索引。

## 4. 四个独立状态

网站有页面、npm 已发布、市场索引有条目、App 能安装——这是四件事，逐一核对：

| 状态 | 怎么确认 |
|---|---|
| npm 已发布 | `npm view … --json` |
| 社区目录索引有条目 | 用精确包名查 DSH Market Pro 索引 `https://dsh-market-pro.com/index.json`（默认）或 dshfind 索引 `https://api.dshfind.com/market/dsh-index.json`（见 from-zero 示例）；它决定 App 的「社区目录」 |
| App 市场能看到 | App 里搜包名，核对社区数据源、分类与标签筛选及版本号；刚上架可先下拉刷新 |
| 能安装并运行 | 装到目标主机，做一次真实工具调用 |

## 常见问题

| 现象 | 先核对 |
|---|---|
| 网站能搜到，App 没有 | 索引结果、社区数据源、分类/标签筛选、精确版本、npm 回链；也可点「切换数据源」换一个社区目录 |

发布层的通用规则见 [DSH 官方 bundle 发布说明](https://github.com/deepseek-ai/deepseek-harness/blob/master/docs/user/develop/basic/publish.md)。
