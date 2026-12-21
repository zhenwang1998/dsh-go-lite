# 源码导入与审计报告

> 执行日期：2026-12-21（Asia/Shanghai）。
> 本阶段只做环境检查、仓库导入和新增审计文档；**没有修改或删除任何业务代码、依赖、构建配置或品牌素材**。

## 1. 目标仓库

| 项 | 值 |
|---|---|
| 仓库 | <https://github.com/zhenwang1998/dsh-go-lite> |
| GitHub 账号 | `zhenwang1998`（`gh api user` 确认） |
| 可见性 | Public |
| 描述 | `A lightweight Android client for DeepSeek Harness.` |
| 类型 | GitHub **fork**（fork 自 `ccch1mneyyy/dsh-Go`） |
| 默认分支 | `main` |
| 上游远程 | `upstream` → `https://github.com/ccch1mneyyy/dsh-Go.git` |
| 本地远程 | `origin` → `https://github.com/zhenwang1998/dsh-go-lite.git` |
| 创建过程 | 先创建空仓库；因完整历史从手机上传过慢，按用户要求删除空仓库后改为 fork 上游 |

## 2. 源仓库与基线

| 项 | 值 |
|---|---|
| 源仓库 | <https://github.com/ccch1mneyyy/dsh-Go> |
| 可见性 | Public |
| 默认分支 | `main` |
| 基线提交 | `9e3c1e2ef990824d5272cf49e04a2ae84faefa9b` |
| 基线提交时间 | 2026-12-21 14:08:10 +08:00 |
| 许可证 | AGPL-3.0（根目录） |
| 文件数 | 12,733（基线） |
| 提交数 | 5,123（`main`） |
| 标签数 | 52 |
| 远端分支数 | 2,781（fork 全部保留） |
| 仓库大小 | 约 1.2 GB（fork 后 `diskUsage` 约 1,215,206 KB） |
| Git LFS | 无 |
| 子模块 | 无 |

导入前已确认：GitHub CLI 已登录、源仓库可访问、本地没有同名项目目录；原项目仓库未被修改。

## 3. 导入方式与范围

最终采用 **GitHub 服务器端 fork**，不再从手机上传完整 Git 历史：

1. 环境检查后，创建空仓库 `zhenwang1998/dsh-go-lite`（Public，不自动生成 README/LICENSE/.gitignore）。
2. 将上游完整克隆到 `/root/workspace/dsh-go-lite` 进行审计；此时 `origin` 指向新空仓库，`upstream` 指向原仓库。
3. 第一次尝试用 `git push` 上传 `main` 历史与标签，因手机上传 1.2 GB 过慢（实测约 0.2～1.5 MB/s，传到约 708 MB 时被中断）而放弃该路径。
4. 按用户要求改为 fork：
   - 确认目标空仓库 `isEmpty=true`、`diskUsage=0`；
   - 通过设备码授权补充 `delete_repo` 权限；
   - 删除刚创建的空仓库（无提交、无代码）；
   - 执行 `gh repo fork ccch1mneyyy/dsh-Go --fork-name dsh-go-lite`，由 GitHub 服务端完成完整 fork；
   - 设置仓库描述为 `A lightweight Android client for DeepSeek Harness.`。
5. fork 结果验证：Public、默认分支 `main`、`main` SHA 为 `9e3c1e2`、52 个标签、2,781 个分支、`isFork=true`、父仓库为 `ccch1mneyyy/dsh-Go`。
6. 在 fork 的 `main` 之上提交本阶段审计文档（`docs/` 下 10 个文件）。
7. 未修改业务目录，未创建 PR，未强制推送，未改写历史。

> 说明：fork 会把上游的 2,781 个分支和 52 个标签一起保留，这比原计划的“仅 main + 标签”范围更广；本轮未清理分支。fork 关系在 GitHub 上不能解除；如果以后需要完全独立的仓库，仍需把完整历史导入一个新仓库（会再次遇到上传耗时问题）。

## 4. 原始 Git 历史保留情况

- `main` 的上游 5,123 个提交完整保留：提交 SHA、提交时间、作者信息均未改写。
- 52 个标签保留，指向上游原对象。
- 2,781 个上游分支随 fork 保留。
- 本阶段审计文档在 `main` 末端追加一个新提交；不会改变上游历史。
- 本地和远端均保留 `upstream` 引用，便于后续比对上游。
- 原仓库 `ccch1mneyyy/dsh-Go` 未被修改，仅作为 `upstream` 读取来源。
- GitHub 的 fork 关系、`forked from` 标识和 fork network 属于仓库元数据，不通过改写 Git 历史产生。

## 5. 敏感信息扫描

工具：gitleaks 8.30.1（arm64 二进制，来自官方 release，未写入仓库）。

| 范围 | 命中数 | 结论 |
|---|---:|---|
| 当前工作树（`gitleaks dir`） | 131 | 全部为测试夹具、密钥脱敏测试、SHA-256 常量、变量/导入误报；未发现真实密钥 |
| 完整 Git 历史（`gitleaks git`；本地克隆包含所有远端分支引用，扫描 13,502 个提交对象） | 222 | 其中 38 个非测试命中均为哈希常量/标识符/`createPrivateKey` 导入等误报；其余为测试夹具/脱敏测试；未发现真实凭据 |

人工核对要点：

- `app/test/chat/secret_mask_test.dart`、`secret_mask_golden_test.dart` 等使用伪造的 token/私钥样本，用于验证界面脱敏，不是真实凭据。
- `packages/dartssh2/test/fixtures/ssh-*` 中的私钥是上游公开测试夹具；`packages/dartssh2/VENDORED.md` 明确说明“测试目录中的固定私钥均为上游公开测试夹具，不是用户凭据”。
- 其余命中如 `runtime/ohos/native/loader/source-pins.json`、`runtime/ohos/host/napi_isolation.py`、`napi_rename` 脚本中的 SHA-256 字符串，以及 `_personaKey`、`KEY_ALPHABET` 等常量，均为误报。
- 当前工作树不存在 `app/android/local.properties`、`app/android/key.properties`、`.env` 等本地私密配置；`git status --ignored` 为空（克隆完成后）。
- 仓库没有 LFS 对象，无需额外检查 LFS 凭据。

结论：**未发现需要暂停导入的真实密钥或不可公开分发内容；fork 内容与上游公开仓库一致。**

## 6. 许可证与版权

| 范围 | 许可证 | 处理 |
|---|---|---|
| 根目录代码 | AGPL-3.0（`LICENSE`） | 原样保留 |
| `sdk/plugin-kit` | MIT（`sdk/plugin-kit/LICENSE`） | 原样保留 |
| `examples/plugins/*` | MIT（各示例目录 `LICENSE`） | 原样保留 |
| `runtime/agent-host` | AGPL-3.0-only（`runtime/agent-host/LICENSE`） | 原样保留 |
| `runtime/media/dsh-media` | MIT（`runtime/media/dsh-media/LICENSE`） | 原样保留 |
| `runtime/bridge/dsh-go-bridge` | MIT（`package.json`） | 原样保留 |
| `packages/dartssh2` | MIT + 上游补丁说明（`packages/dartssh2/LICENSE`、`VENDORED.md`） | 原样保留 |
| 第三方组件/字体/图标 | 见 `THIRD_PARTY_NOTICES.md`、`app/assets/licenses/`、`app/assets/fonts/OFL.txt` | 原样保留 |
| 品牌名称、Logo、吉祥物、宣传素材 | 不在 AGPL 范围，见 `ASSETS.md` | 不删除，待品牌决策后替换；不得用于 Lite 独立品牌 |

许可证文件、第三方声明、上游来源与修改说明均未删除或改写。

## 7. 本阶段新增文件

```text
docs/README.md                   审计文档索引
docs/IMPORT_REPORT.md            本文件
docs/PROJECT_TREE.md             项目目录树
docs/FEATURE_TREE.md             完整功能树与源码映射
docs/FEATURE_DECISIONS.md        功能决策表（F001–F062，最终决策已记录）
docs/DEPENDENCY_MAP.md           模块依赖图（Mermaid）
docs/ANDROID_NATIVE.md           Android 原生功能清单
docs/IOS_REMOVAL_CANDIDATES.md   iOS / 其它非 Android 平台删除候选
docs/BRAND_CLEANUP.md            品牌清理评估表（B001–B029）
docs/DSH_CORE_PROTECTION.md      DSH 核心保护清单
```

未修改：`app/`、`packages/`、`runtime/`、`tooling/`、`services/`、`sdk/`、`examples/`、`market/`、`site/`、`infra/`、根目录 README/LICENSE/依赖清单。

## 8. 审计环境与限制

- 环境：Android 上的 Ubuntu 24.04（proot，aarch64）；Git 2.43.0；GitHub CLI 2.45.0；Python 3.12。
- 本机**未安装** Flutter、Dart、Java、Gradle、Android SDK/NDK，因此本阶段没有执行 Android 构建、Flutter/Dart 测试或真机验证。
- 审计依据：完整源码树、`docs/architecture.md`、`docs/design/`、`app/lib` 与 `app/android` 源码、Manifest、Gradle、运行时目录、上游测试与许可证/声明文件。
- 已真正执行：环境检查、完整克隆、gitleaks 工作树与历史扫描、文件与目录统计、通道/权限/组件解析、品牌与社区引用扫描、文档路径存在性检查、空仓库删除、GitHub 服务端 fork、审计文档提交。
- 后续若进入开发阶段，应在具备 Flutter/Android 工具链的环境或 CI 中执行构建与测试；手机操控、引擎、Root、更新等必须真机验证。

## 9. 本阶段结论

- 独立 GitHub fork 仓库已创建：`zhenwang1998/dsh-go-lite`（fork 自 `ccch1mneyyy/dsh-Go`），完整保留 `main` 历史、52 个标签与 2,781 个分支。
- 无真实密钥泄露；许可证与版权声明完整保留。
- 功能决策已记录：[FEATURE_DECISIONS.md](FEATURE_DECISIONS.md) 中 F001–F062 最终决策为 `KEEP` 29 项、`SIMPLIFY` 11 项、`REMOVE` 22 项、`DEFER` 0 项；F038 手机操控、F044 桌宠为 `KEEP`。
- 品牌清理尚未执行：[BRAND_CLEANUP.md](BRAND_CLEANUP.md) 中 B001–B029 均为 `PENDING` 或 `INVESTIGATE`。
- DSH 核心保护清单见 [DSH_CORE_PROTECTION.md](DSH_CORE_PROTECTION.md)。
- 本阶段到此暂停；下一步按最终功能决策分批实施删除/简化，并在具备 Flutter/Android 工具链的环境验证。当前尚未删除或修改业务代码。
