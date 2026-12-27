# Phase 4E — Product Identity and Release Readiness

Date: 2026-12-22 (Asia/Shanghai)  
Repository: `zhenwang1998/dsh-go-lite`  
Branch: `feat/phase4e-product-identity-release-readiness`  
Base: `main` @ `2743a22551dd289bb8426a0ee1a9442d3236aa7b`  
Pull request: [#7](https://github.com/zhenwang1998/dsh-go-lite/pull/7)

## 1. Phase 4D merge

Phase 4D PR [#6](https://github.com/zhenwang1998/dsh-go-lite/pull/6) was verified and squash-merged:

- PR head: `d8d8148d802a22af0325394eac4d08667d1fff75`
- Merge commit: `2743a22551dd289bb8426a0ee1a9442d3236aa7b`
- Final `origin/main`: `2743a22551dd289bb8426a0ee1a9442d3236aa7b`
- CI run `50915748499` for the PR head: success; Runtime/bridge and Dart packages skipped by path filter.
- The merged tree contains `ScreenGrid`, the Phase 4D cleanup, its tests, and `docs/PHASE4_ANDROID_DEVICE_VALIDATION.md`.

## 2. Phase 4E base and branch

- Base SHA: `2743a22551dd289bb8426a0ee1a9442d3236aa7b`
- Branch: `feat/phase4e-product-identity-release-readiness`
- PR: [#7](https://github.com/zhenwang1998/dsh-go-lite/pull/7)
- Implementation head before this document: `7fbe5ba4d1542a4121c4f5941938a989eaedadfc`

## 3. Canonical product identity

| Field | Value |
|---|---|
| Product name | **DSH Go Lite** |
| Description | Android Native AI Agent Client |
| Application ID | `io.github.zhenwang1998.dsh_app` (unchanged) |
| Repository | `zhenwang1998/dsh-go-lite` |
| Update repository | `zhenwang1998/dsh-go-lite` |
| Stable channel | `latest` |

The product is DSH Go Lite. The `DSH` wordmark glyph is retained as the engine/brand mark, while the full product name is used for the Android label, app metadata, splash, notifications, guides and About surfaces.

## 4. Android branding changes

- `manifestPlaceholders["appLabel"]` is now `DSH Go Lite` for release/debug and `DSH Go Lite 测试` for the side build. `DSH Run` remains the explicit Run preview label.
- `AppStrings.APP_NAME` is `DSH Go Lite`.
- `AppInfo.name` is `DSH Go Lite`; `AppInfo.wordmark` remains the `DSH` glyph mark.
- `app/pubspec.yaml` description is `DSH Go Lite — Android Native AI Agent Client`.
- Android resources, native prompts, notification titles, diagnostics, share cards, guides and tests were updated from the old active product name.
- The existing adaptive launcher icon was reused: background, foreground, monochrome, round and density variants were already complete and valid. No placeholder icon was substituted.
- The splash/launch screen uses `AppInfo.name`; launch goldens were regenerated and show `DSH Go Lite`.
- About/settings, access/onboarding and phone-control goldens were regenerated where the product name is visible.
- Application ID, namespace, signing configuration, deep links and internal package names were not changed.

## 5. Old identity references

### Replaced in active surfaces

- Android app label and all active Android resource strings.
- Native `APP_NAME`, notification and overlay labels.
- Flutter `AppInfo.name`, diagnostics, share titles, desktop window title and tests.
- All six localization source parts and generated localization files.
- User guides, skills documentation, package metadata and the active release/update comments.
- Test expectations and affected golden images.

### Retained deliberately

| Reference | Reason |
|---|---|
| `DSH` wordmark glyph | Engine/brand mark, not the old full product name. |
| `DSH-Go` filesystem paths (`Download/DSH-Go`, `Pictures/DSH-Go`, legacy download paths) | Existing user file locations; changing them would require a data migration. The path is legacy storage identity, not a new product label. |
| “The original DSH Go author” comment in `AppInfo` | Historical attribution; changing it would misstate authorship. |
| `runtime/agent-host`, `runtime/bridge` and `runtime/media` internal references | Protected runtime/bridge inputs and upstream component identity; not modified. The media license/notice is preserved. |
| Historical audit/cleanup documents and changelog | Historical records; not rewritten. |

## 6. GitHub Releases architecture

- `tooling/lite_release.json` is the single source of truth: owner `zhenwang1998`, repo `dsh-go-lite`, product name `DSH Go Lite`, stable channel `latest`.
- `tooling/lite_release.py` generates `app/lib/update/lite_release.g.dart` and rejects the retired upstream deployment.
- `app/lib/update/update_config.dart` derives the latest API, release page, and asset URLs from `liteReleaseSlug`; it uses unauthenticated GitHub REST/public release URLs.
- `tooling/release_assets.py` uses the same product/repository identity, deterministic `dsh-go` asset prefixes, SHA-256 digests, `SHA256SUMS`, `update.json` and delta patch metadata.
- `tooling/release/scripts/publish-release.sh` reads `REPO` from `lite_release.py --repo`; no default upstream repository remains.
- The app update client does not require GitHub OAuth, Device Flow, a personal access token, user account, login session, Gist token or authenticated release access.
- SHA-256 verification and native APK signature checks remain enabled. The app does not automatically install updates; only update checks are automatic. Automatic installation remains disabled because signing continuity is not established.

## 7. Anonymous update verification

- Update metadata and downloads target public GitHub Releases at `zhenwang1998/dsh-go-lite`.
- The stable feed uses `releases/latest` and the release asset URLs; public accelerators are fallbacks and are still hash/signature checked.
- Malformed or missing metadata is handled by the existing update client failure paths; network failure does not write a partial APK into installed state.
- No authentication header or token is used by the update client.
- The retired `dl.chimneys.ai` default is not active; only an explicitly configured and verified Lite feed can be added.

## 8. Release signing configuration

- Release signing remains fail-closed: `hasWholeReleaseKey` requires all of `storeFile`, `storePassword`, `keyAlias`, and `keyPassword`; a release task graph without a complete key throws `Release signing is not configured`.
- No release build can fall back to the debug signing key. Debug builds remain usable without production credentials.
- `tooling/check_release_signing_gradle.sh` covers missing key file, missing password, missing alias and a disposable test keystore. The real Gradle fail-closed path is exercised in the Android CI job.
- No `app/android/key.properties` exists locally; GitHub Actions exposes no signing secrets; no production keystore is present. No secret values were printed or committed.
- Production signing is **not available** in this environment.

## 9. Signing continuity

- `gh release list` returned no public releases for the repository, although historical tags exist.
- There is no published APK/signing certificate to compare against a new Phase 4E package.
- Application ID remains `io.github.zhenwang1998.dsh_app`; no package-manager upgrade path can be verified without a prior signed package and a matching signing identity.
- Automatic update installation remains disabled; production signing and signing continuity are blocked.
- No application ID change was made to force compatibility.

## 10. Toolchain

Pinned values remain unchanged from Phase 4B:

| Component | Version |
|---|---|
| Flutter | `3.47.7` |
| JDK | `17` |
| Gradle | `9.3.1` |
| Android SDK Platform | `36` |
| Build Tools | `36.0.0` |
| NDK | `28.2.13676358` |
| CMake | `3.22.1` |

Environment observation:

- Flutter 3.47.7 x64 SDK was downloaded for inspection, but the host is `aarch64`; the Flutter tool is not natively runnable (x64 under QEMU segfaults). A native arm64 Dart 3.13.5 SDK was used only to format generated localization files.
- No Java, Gradle, Android SDK Platform, Build Tools, NDK, CMake, ADB or emulator is installed.
- The APK build was therefore not attempted. Exact release build commands remain documented by `tooling/build-apk.sh` and `docs/release.md`.

## 11. APK build results

**BLOCKED.** No APK was built, installed or uploaded. The environment lacks the Java/Gradle/Android SDK toolchain; no production signing credentials exist. No public release was created.

## 12. Native library inventory

No APK exists to inspect. The following native inputs are declared by the build configuration and are **unverified in a packaged APK**:

| Native library | ABI(s) | Source |
|---|---|---|
| `libproot.so`, `libproot-loader.so`, `libtalloc.so`, `libandroid-shmem.so` | arm64-v8a / x86_64 | Termux/proot runtime build |
| `libtawcroot.so` | arm64-v8a / x86_64 | `runtime/tawcroot` |
| `libdsh-pty.so` | arm64-v8a / x86_64 | `runtime/root-pty` |
| `libonnxruntime.so` | packaged ABI | `onnxruntime-android:1.27.0` / sherpa-onnx 1.13.4 |
| Sherpa ONNX JNI/native libraries | packaged ABI | `sherpa_onnx_android_*:1.13.4` |
| ML Kit text-recognition native libraries | packaged ABI | `com.google.mlkit:text-recognition-chinese:16.0.1` |
| Conscrypt JNI (if packaged) | packaged ABI | `org.conscrypt:conscrypt-android:2.8.0` |

The exact packaged library list, ELF `p_align` values and ZIP offsets cannot be established without an APK. No native dependency was removed.

## 13. 16 KB static verification

- `tooling/check_native_alignment.py` remains the checker for ELF PT_LOAD alignment, ZIP data offsets and optional `zipalign -P 16 -c`.
- `tooling/test_native_alignment.py` synthetic tests passed.
- No APK or standalone `.so` from a Phase 4E build exists, so real APK/ELF alignment is **BLOCKED**.
- Synthetic tests are not evidence of device compatibility.

## 14. 16 KB runtime verification

**BLOCKED.** No Phase 4E APK and no 16 KB Android environment for installation were available. No runtime claim is made.

## 15. Core feature smoke tests

**NOT RUN** for a Phase 4E build: no APK and no device installation. Automated checks cover compilation, unit tests, JVM tests and goldens where CI runs them. F038 phone control, F040 speech, F044 overlay and F053 access behavior were not changed by this phase beyond identity strings.

## 16. CI results

Local checks:

- Python tooling suite: **205 passed, 1 skipped**.
- Phase 4E identity guards: **6 passed**.
- F060 patch integrity: **40 passed, 1 skipped**.
- Bridge package: **1 passed**.
- Documentation hygiene: passed.
- `l10n_merge.py --check`: 112 parts, 11810 keys.
- Guide sync: 36 files checked.
- Phase 4E static identity tests passed.

Final PR CI for head `4431595282cb7b7f3dbda86929f653474bdc52ea` was run **50930810227** and completed **successfully**:

- **PASSED:** Android JVM; Flutter analyze; all Flutter shards; Android startup policy; generated files/tooling/SDK/web; Dart packages; `CI OK`.
- **SKIPPED by path filter, not passed:** `Runtime and bridge` (no runtime inputs were changed).
- **FAILED:** none.

The four historical Runtime failures remain baseline failures (`agent-host-claude-install.test.mjs` three cases and `direct-runtime-pty.test.mjs` `Direct=true`); they were not exercised by the path-filtered PR run and are not Phase 4E regressions.

## 17. Remaining blockers

- No production signing credentials, keystore, GitHub Actions signing secrets or signing continuity.
- No APK, no production signing, no installed Phase 4E package and no 16 KB runtime validation.
- No physical-device F038/F040/F044/F053 validation.
- No released package to verify upgrade compatibility from an earlier Lite release.
- The four historical Runtime failures remain.
- Legacy `DSH-Go` filesystem paths and historical runtime/media references remain intentionally.

## 18. Recommendations

- **Code PR recommendation:** READY TO MERGE for the code-level identity and release-readiness scope, based on successful CI run `50930810227`.
- **Public release recommendation:** BLOCKED. Production signing, signing continuity, APK validation and real 16 KB/device testing remain required.
