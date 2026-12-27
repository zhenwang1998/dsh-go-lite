# 品牌清理评估表

> 2026-12-28 更新：3.0.0 已完成 B002（包名）、B003（品牌图形/启动图标）、B006–B009（桌宠与鲸鱼素材）等替换，原品牌美术已从仓库和 APK 移除并换成占位图，详见 [ASSETS.md](../ASSETS.md) 与 [NOTICE](../NOTICE)。许可证与必要的第三方署名保持不变。


> 目标：让 DSH Go Lite 拥有独立名称、Logo、视觉、文案和社区入口，同时完整保留 AGPL-3.0、MIT 及第三方许可要求的版权、许可证和署名。
>
> **本阶段只评估，不清理、不删除任何品牌素材或文案。** 品牌清理与代码许可证清理不是一回事，详见文末「法律边界」。

## 法律边界（先读）

依据上游 [ASSETS.md](../ASSETS.md) 与 [README.md](../README.md)：

- 源码核心按 **AGPL-3.0** 发布；`sdk/plugin-kit` 与各示例插件为 **MIT**；第三方组件/字体/图标见 [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md)。
- **名称、Logo、吉祥物（Deepy / 小粉鱼 / 鲸娘）、品牌图形、宣传素材**不在 AGPL 授权范围内，版权归原作者所有；上游要求修改版/衍生作品再发布时换成自己的名称和素材。
- 鲸鱼尾巴图形中含 DeepSeek 官方图标，归 DeepSeek 所有，仅用于表明连接 DeepSeek 服务；其余为二创。
- 必须保留：根 `LICENSE`、`THIRD_PARTY_NOTICES.md`、`ASSETS.md`、各子目录 `LICENSE`、字体 OFL 文本、上游来源及修改说明、依法或依许可证要求的署名。
- 不得：删除许可证义务、把上游贡献说成自己的原创、使用原品牌素材作为 Lite 独立品牌、把不可公开分发的素材带入新仓库。

## 品牌清理评估表

> 状态全部为 `PENDING` 或 `INVESTIGATE`，等待项目所有者决定。

| 编号 | 项目 | 位置 / 范围 | 问题 | 许可 / 版权 | 风险 | 建议 | 状态 |
|---|---|---|---|---|---|---|---|
| B001 | 产品名称「DSH Go」 | `app/android/app/build.gradle.kts`（`appLabel`）、`app/lib/state/app_info.dart`（`name`/`wordmark`）、`app/lib/l10n/`、`README*.md`、`docs/` | 独立产品不应继续使用「DSH Go」作为品牌名 | `ASSETS.md` 明确名称不在 AGPL 范围 | 高 | 改为 DSH Go Lite 或项目所有者确定的新名称；保留必要上游来源说明 | PENDING |
| B002 | Android 包名 / namespace | `app/android/app/build.gradle.kts`、`AndroidManifest.xml`、`io.github.zhenwang1998.dsh_app`（约 1,006 个文件引用） | 含原 GitHub 用户名；影响安装身份、升级、数据迁移与大量引用 | 代码为 AGPL；包名属于技术标识，不是可自由沿用的品牌 | 高 | **INVESTIGATE**：改名影响面大，建议功能确定后单独做迁移方案 | INVESTIGATE |
| B003 | 启动图标与品牌图形 | `app/assets/brand/glyph-*.svg`、`tile.svg`、`app/lib/ui/shell/brand_glyph.g.dart`、`app/android/.../res/mipmap-*/ic_launcher*`、`drawable/ic_launcher_*`、OHOS 图标 | 原品牌鱼尾/气泡标识 | 不在 AGPL 范围，版权归原作者 | 高 | REPLACE：设计独立图标与品牌图形；延迟到 UI/品牌阶段 | PENDING |
| B004 | 启动页 / 启动画面 | `app/android/.../res/drawable/launch_background.xml`、`drawable-v21/launch_background.xml`、`launch_icon_none.xml`、`app/lib/ui/launch/whale_painter.dart`、`app/lib/ui/shell/brand_mark.dart` | 启动页与鲸鱼绘制使用原品牌视觉 | 品牌图形不在 AGPL；代码本身 AGPL | 中 | REPLACE：改用 Lite 独立启动视觉；保留上游代码许可 | PENDING |
| B005 | README / 宣传展示素材 | `README*.md`、`docs/assets/hero-*.webp`、`f-*.webp`、`pet-*.gif`、`social-preview.png`、`qr-*.webp` | 原品牌首图、功能图、桌宠动图、社交预览、社群二维码 | `ASSETS.md`：仅可随仓库查看/转载介绍，不得用于自己发布的产品 | 高 | REMOVE/REPLACE：Lite 文档与商店素材使用独立图文；不要复制 | PENDING |
| B006 | 桌宠 Deepy 小鲸鱼 | `app/tool/pet_src/deepy-whale/`、`app/assets/pets/deepy-whale/`、`docs/pets/` | DSH-TUI 吉祥物 | 不在 AGPL，版权归原作者 | 高 | REMOVE/REPLACE：如保留桌宠，使用独立精灵或获得授权 | PENDING |
| B007 | 桌宠小粉鱼 | `app/tool/pet_src/pink-fish/`、`app/assets/pets/pink-fish/` | 原作者 AI 生成的原创形象 | 不在 AGPL，版权归原作者 | 高 | REMOVE/REPLACE：独立素材 | PENDING |
| B008 | 桌宠鲸娘 | `app/tool/pet_src/whale-girl/`、`app/assets/pets/whale-girl/`、`app/assets/star/star_*.webp`、`dshtui.com` 原页面 | DSH-TUI 吉祥物与表情 | 不在 AGPL；原页面来源需核对 | 高 | REMOVE/REPLACE：独立素材；注意 `star` 贴纸连带清理 | PENDING |
| B009 | 鲸鱼尾巴 / DeepSeek 图标二创 | `app/assets/whale/`、`app/tool/whale_src/` | 含 DeepSeek 官方图标与二创 | DeepSeek 商标/版权；不在 AGPL | 高 | REMOVE/REPLACE：不得作为 Lite 品牌；保留「基于 DeepSeek Harness」的文字说明即可 | PENDING |
| B010 | 求 Star 弹窗与纪念贴纸 | `app/lib/ui/star/`、`app/lib/state/star_prompt.dart`、`app/assets/star/`、`tooling/star-prompt-on.json`、`app/lib/state/github_stars_state.dart` | 原社区推广与纪念内容 | 代码 AGPL；贴纸不在 AGPL | 中 | REMOVE/SIMPLIFY：品牌清理时一并处理，避免 Lite 引导给原项目 Star | PENDING |
| B011 | 原项目社区入口（论坛 / QQ / 微信） | `README*.md`、`docs/guide/`、`app/lib/l10n/`、`app/lib/forum/forum_config.dart`、`app/lib/links/app_links.dart`、`app/lib/state/app_info.dart` | `forum.chimneys.ai`、QQ 群 `1132118290`、微信群二维码等 | 社区链接本身不是代码许可问题；二维码图片受 `ASSETS.md` 约束 | 中 | REMOVE/REPLACE：Lite 不使用原团队社区入口；论坛功能另行评估 | PENDING |
| B012 | 原项目官网 / 下载 / 演示链接 | `go.chimneys.ai`、`dshtui.com`、`tui.chimneys.ai`、`forum.chimneys.ai`、Trendshift、GitHub Releases 链接 | 出现在 README、App 更新源、关于页、社交邀请码、分享链接等 | 链接可替换；链接指向的素材/资源受各自许可约束 | 中 | REPLACE：Lite 使用自己的仓库/发布页/说明；不要导向原产品下载 | PENDING |
| B013 | 原作者与上游署名 | `README*.md`、`THIRD_PARTY_NOTICES.md`、`LICENSE`、各来源说明 | 需保留上游来源、AGPL 版权、第三方作者署名 | **法律义务**；不得删除或掩盖 | 高（法律） | **KEEP**：只改写产品介绍，不动必需版权/来源/修改说明 | PENDING |
| B014 | 品牌色与默认主题 | `app/lib/themes/accent.dart`（`#4B67B4`）、`app/lib/themes/theme_pack.dart`、`app/lib/share_code/replay_viewer.g.dart`、`app/android/.../entry_colors.xml`、README 徽章 | 原品牌识别色「雾蓝」与默认视觉 | 颜色本身通常不单独构成版权，但应与整体品牌识别一起评估 | 中 | INVESTIGATE/REPLACE：视觉独立时可换主色；不是最高优先级 | PENDING |
| B015 | 产品介绍 / 标语 / 欢迎文案 | `app/lib/state/app_info.dart`（`slogan`、`wordmark`、`officialWebsite`）、`app/lib/l10n/app_*.arb`、`app/lib/ui/onboarding/`、`README*.md` | 原产品定位与宣传文案 | 代码 AGPL，文案作为源码可保留许可义务；但品牌文案不宜照抄为独立产品介绍 | 中 | REWRITE：Lite 独立定位与文案；不冒用原产品身份 | PENDING |
| B016 | 多语言 README 与营销页 | `site/home/`（原多语言 README 已删除，`README.md` 已重写为 DSH Go Lite 独立说明） | 原产品宣传内容、截图和社区信息 | 文档 AGPL（部分素材不在）；`site/home` 来源与条件见 `THIRD_PARTY_NOTICES.md` | 中 | REWRITE/REMOVE：README 已完成；`site/home` 后续处理 | PARTIAL |
| B017 | 内置技能包名称与内容 | `app/assets/skills/dsh-go-guide/`、`dsh-go-plugin/`、`dsh-go-ui/`、`dsh-go-support/`、`dsh-go-visual/`、`pet-theme/`、`companion-adapt/` | 技能名和内容大量出现原产品名、原社区链接、品牌说明 | 代码/技能内容 AGPL；品牌名称/图片不在 AGPL | 中 | RENAME/REWRITE：技能名与文案适配 Lite；功能保留需逐项决定 | PENDING |
| B018 | 插件 SDK / 包名 / 市场标识 | `@dsh-go/plugin-kit`、`dsh-go-bridge`、`@ccch1mneyyy/dsh-media`、`dsh-go-agent-host`、`dsh-go-example-*`、`market/` | npm 包名、插件 ID、市场条目标识含原产品/作者名 | 代码 AGPL/MIT 按各包许可；包名属于项目标识 | 中 | INVESTIGATE：改名会影响插件兼容、安装与示例，建议功能范围确定后统一处理 | PENDING |
| B019 | 数据目录、文件路径与内部标识 | `~/.dsh-go`、`/opt/dsh-app`、`Downloads/DSH-Go`、SharedPreferences key、`dshgo://`、`dshgo://` 等 | 品牌名进入用户数据路径/深链，直接改名可能造成数据迁移与兼容问题 | 代码 AGPL；路径标识可作为兼容层处理 | 中 | INVESTIGATE：设计迁移方案或保留兼容别名；不要直接全局替换 | INVESTIGATE |
| B020 | 深链 scheme、域名与路由 | `AndroidManifest.xml`（`dshgo` scheme）、`app/lib/links/app_links.dart`、`app/lib/forum/forum_config.dart`、`site/share/`、`go.dshtui.com` | `dshgo://` 与旧分享域名绑定原品牌 | 代码 AGPL；域名/服务归属需确认 | 中 | REPLACE/INVESTIGATE：新 scheme 与 Lite 域名；旧链接是否兼容由所有者决定 | PENDING |
| B021 | 官网与社区部署源码 | `site/home/`、`site/share/`、`infra/forum/` | 原官网首页由社区开发者制作，论坛是原社区部署 | 见 `THIRD_PARTY_NOTICES.md`；部署账号/域名不在仓库 | 中 | REMOVE/INVESTIGATE：与 Lite 无关的部署内容可删除；保留 AGPL 来源说明 | PENDING |
| B022 | 伙伴 Live2D 素材与模型 | 仓库外素材包；`docs/live2d/`、`docs/design/companion.md`、`app/lib/companion/` | 仓库本身不含模型；素材包有独立作者/许可，App 需展示作者与授权 | 模型/Cubism 许可独立于 AGPL；需逐个核对 | 高 | **INVESTIGATE**：没有素材包许可前不要打包/发布 | INVESTIGATE |
| B023 | DeepSeek / 第三方商标与“非官方”声明 | `README*.md`、`app/lib/state/app_info.dart`（`disclaimer`）、l10n、商店/官网文案 | 必须说明基于 DeepSeek Harness 且非官方；不得暗示官方合作 | 商标与声明要求；第三方商标归各自权利人 | 中 | **KEEP/SIMPLIFY**：保留准确来源说明与非官方声明，不冒用 DeepSeek 官方身份 | PENDING |
| B024 | 关于页 / 许可页 / 官方入口 | `app/lib/ui/settings/about_page.dart`、`app/lib/state/app_info.dart`、l10n、`app/lib/ui/settings/` | 展示原作者社交链接、官网、下载渠道、许可信息 | 许可信息必须保留；社交/官网入口可替换 | 中 | REWRITE：关于页面向 Lite，保留许可证与上游署名入口 | PENDING |
| B025 | GitHub Star / 反馈 / Issue 入口 | `app/lib/state/github_stars_state.dart`、`app/lib/state/stargazer_verify_state.dart`、`app/lib/ui/star/`、`app/lib/links/` | 指向原仓库的 Star、Issue、发布页 | 原仓库链接可替换；贴纸素材不在 AGPL | 低 | REPLACE：指向 Lite 仓库/反馈渠道 | PENDING |
| B026 | 贡献指南 / 安全策略 / 工作流的项目身份 | `.github/`、`CONTRIBUTING*.md`、`SECURITY*.md`、`AGENTS.md` | 原名、原社区、原 PR 门禁规则（禁外部 PR）不适合直接沿用 | 项目流程文档可改；许可证/署名义务不能删 | 中 | REWRITE：Lite 自己的贡献/安全/CI 流程；保留上游来源说明 | PENDING |
| B027 | 许可证、第三方声明、ASSETS 文件 | `LICENSE`、`THIRD_PARTY_NOTICES.md`、`ASSETS.md`、`sdk/plugin-kit/LICENSE`、`examples/plugins/*/LICENSE`、`packages/dartssh2/LICENSE`、`runtime/agent-host/LICENSE`、`runtime/media/dsh-media/LICENSE`、`app/assets/licenses/`、`app/assets/fonts/OFL.txt` | 这些不是“品牌清理对象”，而是法律义务 | AGPL-3.0 / MIT / 第三方许可 / OFL | 高（法律） | **KEEP**：不得删除、不得改写许可文本；如改名，补充修改说明与来源即可 | PENDING |
| B028 | 字体与图标许可 | `app/assets/fonts/`、`app/tool/icons/phosphor/`、`app/lib/ui/theme/dsh_glyphs.dart`、`app/lib/ui/common/third_party_licenses.dart`、`app/lib/ui/settings/font_licenses.dart` | 字体/图标有各自许可；`DshIcons` 由图标字体生成 | JetBrains Mono / Noto Serif SC / Cormorant Garamond 为 OFL；Phosphor 为 MIT；Material Icons 为 Apache-2.0 | 中 | **KEEP 许可文本与署名**；可替换视觉素材但不能删许可 | PENDING |
| B029 | 来源不明的图片 / 字体 / 表情 / 展示素材 | `docs/assets/`、`app/assets/`、`site/`、`market/`、`THIRD_PARTY_NOTICES.md` 未逐项列出的文件 | 需逐文件确认权属；尤其截图、表情、社区二维码、宣传图 | 未确认 | 高 | **INVESTIGATE**：建立逐文件清单，确认后可替代/删除；不要直接发布到 Lite 产品 | INVESTIGATE |

## 建议的清理顺序（仅在收到决定后执行）

1. **先做法律保护**：确认 `LICENSE`、`THIRD_PARTY_NOTICES.md`、`ASSETS.md`、各子目录许可、字体 OFL 与上游来源说明完整。
2. **再做产品身份**：确定 Lite 名称、包名、Logo、图标、启动页、主题色、关于页文案。
3. **再做用户可见入口**：README、官网、下载/更新源、社区/论坛链接、Star 弹窗、桌宠与吉祥物。
4. **最后做内部标识**：npm 包名、插件 ID、数据目录、深链 scheme、内部 `dsh-go` 字符串；这部分影响兼容性，优先 `INVESTIGATE`。
5. **每个阶段**：只改明确路径，不同时删除业务功能；每步跑对应验证（见 [DSH_CORE_PROTECTION.md](DSH_CORE_PROTECTION.md)）。

## 需要项目所有者确认的品牌问题

1. Lite 的正式名称、英文名与缩写是否就是「DSH Go Lite / dsh-go-lite」？
2. 是否保留「DeepSeek Harness」作为技术来源说明？建议保留（准确、非官方声明）。
3. 桌宠、伙伴、鲸屿、酒馆等是否属于 Lite 的产品范围？这决定 B006–B009、B022 是一次删除还是替换素材。
4. 是否继续使用任何原项目社区/域名/下载源？建议全部替换为 Lite 自己的入口。
5. 包名、数据目录、深链 scheme 是否允许迁移？这是技术上影响最大的品牌项。
