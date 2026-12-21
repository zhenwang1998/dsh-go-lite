# 发布与上架

写好的插件要走三层：npm 包 → 社区目录 → App 里能装。三层互相独立，逐层确认。

## 1. 发布 npm 包

基础是 npm 包，构建与发布流程见[从零到市场](from-zero.md)第 6 节。要点：

- 包名自己拥有；`cordis.patch.yml` 的 `name` 与包名完全一致；带 scope 的包名在 YAML 里加引号。
- `engines.dsh` 与 peer 写实际验证过的版本范围。
- `repository` 指向真实的公开仓库；`keywords` 加 `dsh-plugin`、`dsh-bundle`。
- 选择 OSI 认可的许可并提供 LICENSE，元数据与实际内容一致。
- 发布：仅适用于没有 `prepare`/`prepublishOnly` 等构建脚本的插件，可用 `npm publish --access public --ignore-scripts`；依赖这些脚本的插件，先按[从零到市场](from-zero.md)第 6 节完成构建与测试再发布。用 `npm view <包名> name version repository dist.integrity --json` 核对。

## 2. 进入第三方社区目录（DSH Market Pro 与 dshfind）

App 的插件市场展示第三方社区目录：默认接入 **DSH Market Pro**，并保留 **dshfind** 供用户在页内一键切换。两者均由第三方独立维护，**非 DeepSeek 或 DSH Go Lite 官方，收录不代表安全审查**。

- **DSH Market Pro（默认社区源）**：
  - format-1 索引：`https://dsh-market-pro.com/index.json`（App 内置 Fastly / jsDelivr 镜像兜底与本地 ETag 文件缓存）。
  - 由 Bruce Van 以 MIT 协议开源维护（[awesome-dsh-plugin-pro](https://github.com/bruc3van/awesome-dsh-plugin-pro)）。
  - 特点：分类清晰、附带国内可达镜像，同时收录 npm 包与 Git 仓库源（Git 源插件在安装时需要目标主机可访问 GitHub）。
- **dshfind（可一键切换的备选社区源）**：
  - format-1 索引：`https://api.dshfind.com/market/dsh-index.json`（同样支持本地 ETag 文件缓存）。
  - 特点：覆盖全量 npm 插件包（均为 npm 源），但国内直连可能受阻。
  - 进入条件（2026-10）：先给公开仓库加 `dsh-plugin` topic，核对 npm 的 `repository` 回链，发现任务会在刷新时处理（不承诺固定时间到账）；需满足识别为插件、未被标记风险、带 bundle、已发布到 npm、回链匹配、包名与版本有效；`@deepseek-ai/*` 不收录。版本兼容性由安装端另外检查，风险标记由市场给出、作者不能自设。

## 3. 三个独立状态

网站有页面、npm 已发布、市场索引有条目、App 能安装——这是四件事，逐一核对：

| 状态 | 怎么确认 |
|---|---|
| npm 已发布 | `npm view … --json` |
| 社区目录索引有条目 | 用精确包名查 DSH Market Pro 索引 `https://dsh-market-pro.com/index.json`（默认）或 dshfind 索引 `https://api.dshfind.com/market/dsh-index.json`（见 from-zero 示例）；它决定 App 的「社区目录」 |
| App 社区目录能看到 | App 里搜包名，核对社区数据源、分类与标签筛选及版本号；刚上架可先下拉刷新 |
| 能安装并运行 | 装到目标主机，做一次真实工具调用 |

## 常见问题

| 现象 | 先核对 |
|---|---|
| 网站能搜到，App 没有 | 索引结果、社区数据源、分类/标签筛选、精确版本、npm 回链；也可点「切换数据源」换一个社区目录 |

发布层的通用规则见 [DSH 官方 bundle 发布说明](https://github.com/deepseek-ai/deepseek-harness/blob/master/docs/user/develop/basic/publish.md)。
