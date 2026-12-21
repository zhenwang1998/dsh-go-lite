# DSH Go Lite 审计文档索引

> 当前阶段：**第三批品牌独立化与外围生态清理（原官网/市场/论坛、论坛社区、酒馆、Live2D 伙伴、旧品牌素材）已实现并完成代码验证；根 README 为英文默认 `README.md` 与完整简体中文 `README.zh-CN.md`，顶部提供语言切换**。
> 第一批、第二批与 GitHub 登录移除阶段已整合进 main；第三批在 `cleanup/batch3-brand-ecosystem` 分支验证。
> F060（Engine/Bridge）、F038（手机操控）、F044（桌宠）、F062（许可证与声明）保持保护。

## 文档列表

| 文档 | 内容 |
|---|---|
| [IMPORT_REPORT.md](IMPORT_REPORT.md) | 仓库创建、源码导入、Git 历史、许可证与敏感信息扫描结果 |
| [PROJECT_TREE.md](PROJECT_TREE.md) | 项目目录结构与关键入口 |
| [FEATURE_TREE.md](FEATURE_TREE.md) | 完整功能树、功能与源码映射、删除影响 |
| [FEATURE_DECISIONS.md](FEATURE_DECISIONS.md) | 功能决策表（F001–F062 最终决策已填写） |
| [CLEANUP_BASELINE.md](CLEANUP_BASELINE.md) | 代码瘦身基线、29 项 KEEP 保护边界、批次映射与验证基线 |
| [DEPENDENCY_MAP.md](DEPENDENCY_MAP.md) | Flutter / Android / DSH Engine / Bridge / 业务模块依赖图 |
| [ANDROID_NATIVE.md](ANDROID_NATIVE.md) | Android Kotlin 原生模块、平台通道、Manifest 与权限清单 |
| [IOS_REMOVAL_CANDIDATES.md](IOS_REMOVAL_CANDIDATES.md) | iOS 删除候选，以及其他非 Android 平台候选 |
| [BRAND_CLEANUP.md](BRAND_CLEANUP.md) | 原项目品牌、素材、社区入口与法律边界评估 |
| [DSH_CORE_PROTECTION.md](DSH_CORE_PROTECTION.md) | DSH 核心模块、协议和运行时保护清单 |

## 决策方式

- 功能编号为 `F001`–`F062`，品牌项目编号为 `B001`–`B029`。
- 决策类型：`KEEP`（保留）、`REMOVE`（删除）、`SIMPLIFY`（简化）、`REBUILD`（重做）、`DEFER`（暂缓）、`INVESTIGATE`（进一步调查）。
- 2026-12-21 已记录最终功能决策：`KEEP` 29 项、`SIMPLIFY` 11 项、`REMOVE` 22 项、`DEFER` 0 项、`PENDING` 0 项；其中 F038 手机操控与 F044 桌宠为 `KEEP`。
- 品牌项目仍未最终决定，`BRAND_CLEANUP.md` 中 B001–B029 继续为 `PENDING` 或 `INVESTIGATE`。
- 开始删除/简化前，先按功能决策做依赖核查与分批实施；不得删除许可证、版权、第三方声明和上游署名，也不得破坏 DSH Engine / Bridge / DshClient 协议。

## 来源与许可

- 上游源码：<https://github.com/ccch1mneyyy/dsh-Go>，基线提交 `9e3c1e2ef990824d5272cf49e04a2ae84faefa9b`（`main`，2026-12-21）。
- 本项目仓库：<https://github.com/zhenwang1998/dsh-go-lite>，当前为 GitHub fork（`forked from ccch1mneyyy/dsh-Go`），保留上游全部分支、标签与提交历史；fork 关系无法在 GitHub 上直接解除。
- 因 1.2 GB 完整历史从手机上传过慢，本次按项目所有者决定改用服务器端 fork，而不是本地推送完整历史。
- 根目录代码按 **AGPL-3.0** 保留；`sdk/plugin-kit` 与 `examples/plugins/*` 为 MIT；第三方组件、字体和素材的声明见根目录 `THIRD_PARTY_NOTICES.md`、`ASSETS.md` 及各子目录 `LICENSE`。
- 上游名称、Logo、吉祥物等品牌素材不在 AGPL 授权范围内，详见 `ASSETS.md` 与 [BRAND_CLEANUP.md](BRAND_CLEANUP.md)。
