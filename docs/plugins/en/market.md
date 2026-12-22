# Publishing and listing

A plugin goes through three layers: an npm package → a market index → installable in the app. They are independent; confirm each one.

## 1. Publish the npm package

The package is the base. Build and publish steps are in [From zero to market](from-zero.md) §6. Key points:

- You own the package name; `cordis.patch.yml`'s `name` must match it exactly; quote scoped names in YAML.
- Set `engines.dsh` and peers to a version range you actually tested.
- `repository` points at the real public repo; add `dsh-plugin` and `dsh-bundle` to `keywords`.
- Choose an OSI-approved licence and ship a LICENSE; keep metadata truthful.
- Publish with `npm publish --access public --ignore-scripts` only if the plugin has no build scripts such as `prepare` or `prepublishOnly`; if it depends on them, finish the build and tests first as in [From zero to market](from-zero.md) §6. Then check with `npm view <name> name version repository dist.integrity --json`.

## 2. Enter third-party community catalogs (DSH Market Pro & dshfind)

The app's plugin market shows third-party community catalogs. It reads **DSH Market Pro** by default and keeps **dshfind** available for one-tap switching. Both are independently maintained third-party format-1 indexes — **not affiliated with DeepSeek or DSH Go Lite, and listing does not imply a security audit**.

- **DSH Market Pro (default community source)**:
  - Format-1 index: `https://dsh-market-pro.com/index.json` (the app adds Fastly/jsDelivr mirror fallbacks and local ETag file caching).
  - Maintained open-source under the MIT License by Bruce Van ([awesome-dsh-plugin-pro](https://github.com/bruc3van/awesome-dsh-plugin-pro)).
  - Characteristics: clear bilingual categories, China-accessible CDN mirrors, and both npm packages and Git repository sources (Git-sourced plugins require GitHub access on the target host during installation).
- **dshfind (switchable alternative source)**:
  - Format-1 index: `https://api.dshfind.com/market/dsh-index.json` (also cached locally with ETag revalidation).
  - Characteristics: covers the broad npm plugin ecosystem (npm sources only), though direct connections from mainland China may be blocked.
  - Listing conditions (2026-10): add the `dsh-plugin` topic to the public repo and verify npm's `repository` back-link; discovery picks it up on a refresh (no fixed deadline promised). Requirements: recognised as a plugin, no risk flag, ships a bundle, published to npm, matching back-link, valid name and version; `@deepseek-ai/*` is excluded. Version compatibility is checked by the installer; risk flags are set by the market, not by authors.

## 3. Three independent states

A web page, an npm release, a market index entry and an installable app are four separate things:

| State | How to confirm |
|---|---|
| Published on npm | `npm view … --json` |
| In a community catalog index | query DSH Market Pro's format-1 index `https://dsh-market-pro.com/index.json` (default) or dshfind's `https://api.dshfind.com/market/dsh-index.json` by exact name (see the from-zero example); it feeds the app's community directory |
| Visible in the app | search the app, check the community source, category/tag filters, and version; pull to refresh if newly merged |
| Installs and runs | install on the target host and make one real tool call |

## Troubleshooting

| Symptom | Check first |
|---|---|
| On the site but not in the app | index result, community source, category/tag filters, exact version, npm back-link; try **Switch source** for another community catalog |

General publishing rules are in the [official DSH bundle publishing guide](https://github.com/deepseek-ai/deepseek-harness/blob/master/docs/user/develop/basic/publish.md).
