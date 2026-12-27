# Phase 4B — Android Release & Update Integrity

Date: 2026-12-22 (Asia/Shanghai)  
Repository: `zhenwang1998/dsh-go-lite`  
Branch: `fix/phase4b-release-integrity`  
Audit baseline: `main` @ `32da2303ddfc80964a0ddddccea17542b16e643f`  
Phase 4A report commit: `c047c713295c1ebf7ca599bd3765bc2f2db8aff6`  
Actual branch base: `c047c7132` (Phase 4B is stacked on the unmerged audit branch)

This report records both what was changed and what could not be verified. No production signing key, credential, secret, or device data was created or accessed.

## 1. Actual Git baseline and branch

- `main` and `origin/main`: `32da2303ddfc80964a0ddddccea17542b16e643f`.
- `audit/phase4-android-stability` was pushed but **not merged**; its report commit is `c047c7132`.
- `fix/phase4b-release-integrity` was created from `c047c7132`, so it contains the Phase 4A report as its base. No merge to `main` was performed.
- No unrelated working-tree changes were present before this work.
- The Lite repository `zhenwang1998/dsh-go-lite` exists publicly (`gh repo view` confirmed `isPrivate: false`, default branch `main`). `gh release list` returned `[]` at audit time: **no Lite release or verified Lite update feed exists yet**.

## 2. B-01 / D-01 — Release signing fails closed

### Implemented

- `app/android/app/build.gradle.kts` now creates the `release` signing config only when `hasWholeReleaseKey` is true. That requires a nonblank `storeFile` and `keyAlias`, nonempty `storePassword` and `keyPassword`, and an existing keystore file.
- The release build type no longer has the old `signingConfigs.getByName(if (keyProps.isEmpty) "debug" else "release")` fallback.
- `gradle.taskGraph.whenReady` throws a clear `GradleException` when a release task is requested without a complete key:
  - `Release signing is not configured. Create app/android/key.properties with storeFile, storePassword, keyAlias, and keyPassword (all required). Release builds never fall back to the debug signing key.`
- Debug builds retain the normal debug signing behavior. They use the release key only when it is complete, so a half-filled key does not break local debug work.
- `app/android/key.properties.example` documents the required local fields without containing secrets. The real `key.properties` remains ignored and must never be committed.
- README (English and Chinese) documents the fail-closed rule and local signing setup. The release workflow already materializes secrets under `RUNNER_TEMP` with `umask 077` and removes them in an `always()` cleanup step; no secret values are printed.

### Tests and limits

- `tooling/test_release_signing.py` checks the policy contract: all required fields, release config only when complete, no debug fallback, task-graph failure, and debug independence.
- `tooling/check_release_signing_gradle.sh` exercises the real Gradle guard in CI for missing `key.properties`, missing keystore, missing password, and missing alias. It creates only a temporary empty test file, never a production key.
- **Blocked locally:** no `gradle`, `java`, or Android SDK is installed. The actual Gradle guard and CI step were not executed in this environment. The static tests passed; real Gradle/CI verification remains required.
- Release signing must be tested with the production key on the release runner before publishing. Signing compatibility with any older release has not been proven.

## 3. B-02 — Reproducible release APK procedure

### Pinned toolchain

`tooling/release-toolchain.json` records:

| Component | Version |
|---|---|
| Flutter | `3.47.7` |
| Dart constraint | `^3.13.4` |
| JDK | `17` |
| Gradle | `9.3.1` |
| Android Gradle Plugin | `9.1.0` |
| Kotlin | `2.4.0` |
| Android SDK Platform | `36` |
| Android Build-Tools | `36.0.0` |
| NDK | `28.2.13676358` |
| CMake | `3.22.1` |
| minSdk / targetSdk | `26` / `28` |
| Node.js | `24.22.3` |
| Application ID | `io.github.zhenwang1998.dsh_app` (unchanged) |

- README lists these requirements explicitly.
- `.github/workflows/ci.yml` verifies Flutter/JDK/Gradle with `python3 tooling/check_release_toolchain.py --skip-android-sdk` before Android JVM tests.
- `.github/workflows/release-apk.yml` now sets up JDK 17, Flutter 3.47.7, and Gradle 9.3.1 explicitly, then verifies Flutter/JDK/Gradle/Android SDK components with `tooling/check_release_toolchain.py`. The self-hosted runner must still provide Android SDK Platform 36, Build-Tools 36.0.0, NDK 28.2.13676358, and CMake 3.22.1; the workflow fails clearly if they are absent.
- Release APK output naming and paths are unchanged (`app/build/app/outputs/flutter-apk/app-arm64-release.apk`, renamed to `dsh-go-<version>-arm64.apk` by the workflow). The application ID and local data paths were not changed.
- `tooling/check_native_alignment.py` is integrated into `tooling/release_assets.py` and into the release workflow after the APK is built. The workflow uses Android `zipalign -P 16 -c` when available and requires it for the release check.
- Existing runtime bundle and APK validation remain: `tooling/check_runtime_bundle.py`, `tooling/check_apk_jni.py`, `check_abis`, package/version checks, and `tooling/release_assets.py` checks.

### Procedure (intended)

```bash
bash tooling/setup-toolchain.sh && source tooling/env.sh
bash runtime/build-runtime.sh arm64-v8a
# Configure app/android/key.properties from key.properties.example (never commit it).
bash tooling/build-apk.sh -f arm64
python3 tooling/check_native_alignment.py --zipalign --require-zipalign \
  app/build/app/outputs/flutter-apk/app-arm64-release.apk
python3 tooling/release_assets.py --notes <notes.md> --delta-from 0
```

### Not achieved

- No actual APK was built. The local environment lacks Flutter, Dart, Java, Gradle, Android SDK, NDK, `readelf`, `zipalign`, and ADB.
- `app/android/gradlew`/`gradle-wrapper.jar` remain untracked by design: Flutter 3.47.7's `GradleUtils.getExecutable` injects the wrapper from its SDK cache before a `flutter build`; the CI Android JVM job bypasses Flutter and uses the explicitly installed system Gradle. `app/android/gradle/wrapper/gradle-wrapper.properties` now pins Gradle 9.3.1 plus the official distribution SHA-256 (`17f277...c6e43`). A fresh clone still cannot run `./gradlew` before Flutter injects it; that is a remaining direct-Gradle limitation, not a release-workflow failure.
- The release workflow was not executed. The pinned Android SDK/NDK/CMake components still depend on the self-hosted runner and are only checked, not installed, by the workflow.
- Therefore this report does **not** claim a reproducible APK build. It claims that the required versions and checks are explicit and fail visibly when missing.

## 4. B-06 — Independent DSH Go Lite update and release identity

### Single source of truth

- `tooling/lite_release.json` is the canonical Lite identity:
  - owner `zhenwang1998`
  - repo `dsh-go-lite`
  - product name `DSH Go Lite`
  - stable channel `latest`
  - `downloadOrigin` and `feedUrl` empty (no invented Lite feed)
- `tooling/lite_release.py` validates the config, prints the repository for shell scripts, and generates `app/lib/update/lite_release.g.dart`. `--check` fails if the generated Dart file is stale.
- `app/lib/update/update_config.dart` imports the generated constants. `updateRepo` is now `zhenwang1998/dsh-go-lite`; API, release page, latest-asset, and tagged-asset URLs derive from it.
- `app/lib/state/app_info.dart` uses the same `updateRepo`, so the official GitHub link points at Lite.
- `tooling/release_assets.py` imports the same `REPO` and product name. Manifest page URLs and release titles use Lite identity.
- `tooling/release/scripts/publish-release.sh` reads `REPO` through `python3 -I ../lite_release.py --repo`; GitHub publish calls and download-base URLs use Lite.
- Tests were updated from upstream to Lite: `tooling/test_release_assets.py`, `tooling/release/test/publish-fakes/gh`, update Dart fixtures/tests, onboarding official-channel expectations, and the new Lite identity tests.
- `site/share/index.html` and `site/share/viewer.js` link to Lite releases; the generated `app/lib/share_code/replay_viewer.g.dart` was regenerated.

### Repository and release availability

- The repository is public and exists.
- No GitHub Release was listed (`gh release list` returned an empty list). The app therefore has no Lite release to offer yet; this is honest no-release behavior, not a silently redirected upstream feed.
- No Lite update feed or download origin was invented. The default update sources now consist of the Lite GitHub manifest/API and the existing public GitHub accelerators.

### Legacy feed disposition

- `https://dl.chimneys.ai` is no longer a default in `app/lib/update/update_config.dart`; `updateDownloadOrigin` is empty.
- `tooling/release/wrangler.jsonc` no longer sets `DL_BASE_URL` to the legacy domain. The publisher accepts `--github`; dl upload is disabled by default unless a future `DL_BASE_URL` and Cloudflare credentials are explicitly supplied.
- `DSH_UPDATE_MIRROR` / `DSH_UPDATE_FEED` remain available as explicit build-time hooks for a future verified Lite feed. The `run` preview channel has no update source unless such a feed is explicitly supplied.
- `docs/release.md`, `docs/FEATURE_TREE.md`, and README were updated to stop describing the legacy feed as the default.

### Update replacement safety

- Automatic update replacement was **not** enabled. No signing compatibility between upstream DSH Go and Lite was assumed.
- The update installer's existing signature validation and package identity checks were not weakened. The application ID remains `io.github.zhenwang1998.dsh_app`.
- Until a Lite release is published and its signing certificate is verified compatible with an installed release, update replacement must remain disabled/unproven. Existing installed data must not be replaced by an unverified upstream APK.
- Update checks may still report “no release” while the Lite repository has no releases. This is expected and safer than falling back upstream.

## 5. Release tooling changes

- Added `tooling/lite_release.json`, `tooling/lite_release.py`, and generated `app/lib/update/lite_release.g.dart`.
- Added `tooling/release-toolchain.json`, `tooling/check_release_toolchain.py`, and toolchain verification steps in CI and the release workflow.
- Added `tooling/check_native_alignment.py`; release assets validation rejects APKs with 16 KB ELF or ZIP alignment failures; the release workflow also runs the Android `zipalign -P 16` check.
- Added `tooling/check_release_signing_gradle.sh` and a CI step that verifies the real Gradle fail-closed behavior for missing key, keystore, password, and alias.
- Updated release asset manifests/titles and publisher repository identity to Lite; tests and fake `gh` now enforce Lite.
- Retired the legacy dl default and documented the future Lite feed path.

## 6. Invalid `--no-companion` instruction

- Removed `--no-companion` from `README.md`, `README.zh-CN.md`, `docs/CLEANUP_BASELINE.md`, `docs/IOS_REMOVAL_CANDIDATES.md`, and `docs/DSH_CORE_PROTECTION.md`.
- The flag is obsolete: the old Live2D companion bundle is no longer part of the build, and `tooling/build-apk.sh` never accepted the option.
- Fixed `tooling/build-apk.sh --help`, which previously printed `set -euo pipefail` because its line range extended past the comment block.
- Added `tooling/test_release_docs.py` to fail if the removed flag returns or if help prints shell code.
- Historical evidence in `docs/PHASE4_ANDROID_AUDIT.md` is retained as audit history and is marked resolved in the Phase 4B status section.

## 7. B-07 — Android 16 KB page-size compatibility

### Native inventory (static; no APK was available)

The checked-in build scripts identify these native surfaces. This is an expected inventory, not an extracted APK file list:

- JNI libraries from `runtime/build-runtime.sh`: `libproot.so`, `libproot-loader.so`, `libtalloc.so`, `libandroid-shmem.so`.
- JNI helpers: `libdsh-pty.so` (`runtime/root-pty/build.py`) and `libtawcroot.so` (`runtime/tawcroot/build.py`).
- Flutter/Android JNI: `libapp.so`, Flutter engine/plugin libraries, and native libraries contributed by Android dependencies such as ONNX Runtime and any Sherpa JNI packaging.
- Runtime archives (`assets/runtime/rootfs-*.tar.*`, `base-*.tar.*`, `engine-*.tar.*`): Node executable (`opt/node/bin/node`), engine JavaScript, native Node addons, and Linux `.so` files such as Sherpa/ONNX Runtime components under `opt/dsh/node_modules/sherpa-onnx-linux-*`.
- `runtime/build-runtime.sh` and `runtime/lib/rtbuild.py` remain the source for the actual build-time file set.

### Implemented checks

- `tooling/check_native_alignment.py` parses ELF headers/program headers directly (ELF32/ELF64, both endiannesses) and checks every `PT_LOAD` segment:
  - `p_align >= 16384`;
  - `p_align` is a power of two;
  - file and virtual offsets agree modulo `p_align`.
- It checks every uncompressed APK ZIP entry's data offset against 16 KB.
- It opens runtime `.tar.xz`/`.tar.gz` members inside the APK and checks ELF files inside them as well.
- Optional Android SDK `zipalign -P 16 -c -v 4` is invoked by the release workflow; the pure-Python checks do not depend on it.
- Diagnostics name the APK entry, tar member, ELF `PT_LOAD` index, and bad alignment value.
- Synthetic tests cover a valid 16 KB ELF, a 4 KB ELF failure, a stored native library that fails both checks, and a compressed native library.
- `tooling/release_assets.py` fails packaging when the checker reports an issue.

### Actual results

- **ELF alignment: NOT EXECUTED for shipped binaries.** There is no APK, `runtime/out` bundle, `readelf`, or `zipalign` in this environment. Only synthetic fixtures were tested.
- **APK ZIP alignment: NOT EXECUTED for a real APK.** Only synthetic fixtures and the checker implementation were tested.
- **16 KB compatibility is therefore unverified.** A successful Flutter compile would not prove it, and checking ZIP alignment alone would not prove ELF segment compatibility.
- No native binary was silently replaced or patched. If a bundled third-party binary is found misaligned, its origin/version and upstream fix must be investigated and the APK must not be released until resolved.

### Required Android 15+ validation procedure

1. Build the arm64 release APK with the pinned toolchain and a real release key on the release runner.
2. Run `python3 tooling/check_native_alignment.py --zipalign --require-zipalign <apk>` and `tooling/release_assets.py` validation.
3. On a 16 KB-page Android 15+ emulator/device, confirm `adb shell getconf PAGE_SIZE` returns `16384` (or the emulator is explicitly configured for 16 KB pages).
4. Install the APK, launch the app, start the local runtime, and exercise proot, Node/engine startup, ONNX Runtime, Sherpa, `libdsh-pty.so`, and `libtawcroot.so`.
5. Capture startup logs and native failures; verify `adb install` still works and that no 16 KB-only device fails at dynamic linking.
6. Repeat on a 4 KB-page device to confirm no regression.

## 8. Tests executed

### Passed locally

| Check | Result |
|---|---|
| `python3 -m unittest discover -s tooling -p 'test_*.py'` | 191 passed, 1 skipped |
| `cd tooling/release && npm test` | 16 passed |
| `python3 tooling/lite_release.py --check` | passed |
| `python3 tooling/test_lite_release.py` | 6 passed |
| `python3 tooling/test_release_signing.py` | 6 passed |
| `python3 tooling/test_native_alignment.py` | 4 passed |
| `python3 tooling/test_release_docs.py` | 3 passed |
| `python3 tooling/test_release_toolchain.py` | 4 passed |
| `python3 tooling/test_release_dry_run.py` | 1 passed |
| `python3 tooling/check_docs_hygiene.py` | passed |
| `python3 app/tool/guide_sync.py --check` | passed (36 files) |
| `python3 app/tool/l10n_merge.py --check` | passed |
| `python3 app/tool/make_replay_viewer.py --check` | passed |
| `node --test site/share/test/viewer_test.mjs site/share/test/share_test.mjs` | 32 passed |

The Python suite includes release-assets, build-apk runtime, bridge dependency, release assets, and the new alignment/signing/identity tests.

### Failed or blocked locally

| Check | Result |
|---|---|
| `python3 tooling/check_release_toolchain.py` | **Failed as expected (blocked):** flutter, java, gradle, and Android SDK path absent |
| `python3 tooling/check_release_toolchain.py --skip-android-sdk` | **Failed as expected (blocked):** flutter, java, gradle absent |
| `tooling/check_release_signing_gradle.sh` | **Not executed:** Gradle/Java unavailable; added to Android CI |
| Flutter analyze / Flutter tests | **Not executed:** Flutter/Dart unavailable |
| Gradle JVM / debug compile | **Not executed:** Gradle/Java/Android SDK unavailable |
| APK build / release workflow | **Not executed:** no toolchain/APK |
| Real ELF and APK alignment | **Not executed:** no APK/runtime output, `readelf`/`zipalign` absent |
| Real-device tests | **Not executed:** no Android device/emulator |

### Not claimed

- No APK build or release readiness claim.
- No 16 KB compatibility claim.
- No real Gradle signing fail-closed result claim (only static tests and a CI script).
- No production signing compatibility claim.
- No claim that the four historical Runtime test failures were fixed.

## 9. Remaining risks and blockers

1. **No actual APK build.** Release signing, packaging, R8, ABI contents, manifest merge, and output paths remain unverified in this environment.
2. **Gradle wrapper still absent.** Clean-checkout builds depend on an externally installed Gradle; the release workflow now installs it explicitly, but the wrapper remains a future reproducibility improvement.
3. **Self-hosted runner SDK/NDK.** The release workflow checks SDK Platform 36, Build-Tools 36.0.0, NDK 28.2.13676358, and CMake 3.22.1 but does not install them. The runner must be provisioned or the workflow will fail.
4. **No Lite release/feed.** The repository exists but has no releases. Update checks show no release; no update replacement is possible or enabled. A verified Lite release and signing-compatibility decision are required before enabling update replacement.
5. **16 KB compatibility unproven.** Actual ELF/APK checks and Android 15+ device validation are required.
6. **App label remains `DSH Go`.** Application ID and data compatibility were intentionally preserved. Product naming/identity migration is still open (audit B-05).
7. **Legacy optional dl support remains.** A future verified Lite feed can use `DL_BASE_URL`; until then it is disabled by default. Do not point it back at upstream.
8. **Protected features were not changed.** F038/F040/F044/F060/F062/F053 remain as audited; P-01 (calendar permission), P-02 (companion-session bypass), and dead companion cleanup remain for Phase 4C/4D.
9. **F060 companion patches are live.** F038 phone-skill drafting uses `prepareCompanionAuxiliaryCall` from the retained companion patch chain; do not remove those patches without replacing the API and regenerating pins.

## 10. Recommended Phase 4C work

1. Run the Android CI job and release workflow on a provisioned runner; verify the real Gradle fail-closed script and produce the first reproducible arm64 APK.
2. Verify signing continuity against any installed Lite build before enabling update replacement; publish the first Lite release and confirm all URLs point to Lite.
3. Add a verified Lite feed only if an explicit deployment/feed owner and download bucket are approved; do not restore `dl.chimneys.ai` by default.
4. Run 16 KB ELF/APK checks on the actual APK and test on Android 15+ 16 KB pages.
5. Implement F038 calendar permission acquisition and remove the residual companion-session bypass and dead sampler; then address F040/F044 dead branches and lifecycle tests.

No application permission, F060 patch, F062 notice, or F053 behavior was modified by Phase 4B.

## 11. Phase 4B-V verification and integration (2026-12-22)

### 11.1 Actual Git and branch state

| Item | Observed value |
|---|---|
| `main` at verification start | `32da2303ddfc80964a0ddddccea17542b16e643f` |
| Audit PR | [#3](https://github.com/zhenwang1998/dsh-go-lite/pull/3), merged; merge commit `4f1d2fa67` |
| Phase 4B PR | [#4](https://github.com/zhenwang1998/dsh-go-lite/pull/4), merged after verification |
| Phase 4B branch base | `c047c7132` (contained the audit report before PR #3 merge) |
| Phase 4B verification HEAD | `4bdfc8c6b` (share-card goldens for Lite links) plus the report commit |
| `origin/main` after audit merge | `4f1d2fa67` |
| Working tree | clean before this report update |

PR #3 merged the audit report without rewriting history. PR #4 is stacked on the audit history and will rebase its diff on the merged audit report. No force-push was used.

### 11.2 Runner environment and exact versions

- No self-hosted GitHub Actions runner is registered (`repos/zhenwang1998/dsh-go-lite/actions/runners`: `total_count: 0`). The `Release APK` workflow requires `[self-hosted, dsh-go-release]`; it therefore cannot be dispatched successfully.
- No repository release secrets are present (`gh secret list` returned no names). No production keystore or signing password exists in this environment.
- Hosted CI ran on `ubuntu-24.04` (runner image `ubuntu-24.04`).
- Observed tool versions: JDK `17.0.21` (Temurin), Flutter `3.47.7`, Gradle `9.3.1`.
- The hosted Android job contains Platform 36 and Build-Tools 36.0.0, but the pinned Android job checker reported **missing** `ndk/28.2.13676358` and `cmake/3.22.1`. These are the exact remaining hosted-runner blockers for a release APK build.
- The CI Android job's `Verify pinned build toolchain --skip-android-sdk` step passed after the SDK-skip fix.

### 11.3 Gradle wrapper disposition

- Flutter 3.47.7's `GradleUtils.getExecutable` injects `gradlew`/`gradle-wrapper.jar` from its SDK cache before `flutter build`. This repository intentionally does not track those generated files (`app/android/.gitignore`).
- The CI Android JVM job deliberately uses the explicitly installed system Gradle because it bypasses Flutter's build task.
- `app/android/gradle/wrapper/gradle-wrapper.properties` pins Gradle `9.3.1` and now includes the official distribution SHA-256 `17f277867f6914d61b1aa02efab1ba7bb439ad652ca485cd8ca6842fccec6e43`. No arbitrary Gradle distribution was downloaded or substituted.
- A direct `./gradlew` command on a fresh clone still requires Flutter to inject the wrapper first. This is a direct-Gradle limitation, not a release-workflow dependency; the documented build uses Flutter.

### 11.4 Release signing validation — actual hosted CI result

The Android JVM job ran `tooling/check_release_signing_gradle.sh` after the toolchain check. The first successful signing run produced:

```text
release signing check: missing key.properties failed closed
release signing check: missing keystore failed closed
release signing check: missing password failed closed
release signing check: missing alias failed closed
release signing check: complete test configuration validated (validateSigningArm64Release)
```

- **Missing key/keystore/password/alias:** all four failed with the expected fail-closed guard and no release fallback.
- **Complete signing configuration:** validated with a disposable PKCS12 test keystore under `app/android/key.properties`; the keystore was generated only for the test and removed by the script trap. This is **not** production signing verification.
- **Debug build without release credentials:** the debug Android JVM task compiled and ran without `key.properties` in the successful PR Android JVM run. A separate debug JVM attempt failed a flaky `RootHostBridgeTest` timing assertion; it was not a signing failure and a subsequent Android JVM job passed.
- **No release task used debug signing:** the old fallback is gone; static tests plus the real Gradle release-task failure cases passed.
- **Secrets:** no production key or password was printed; the script only uses the literal disposable test values and suppresses `keytool`/Gradle output except on failure.

**Not verified:** production signing with the real release certificate, and signing continuity with an already-installed release.

### 11.5 APK build result

**Not executed — blocked.** The release APK workflow requires a self-hosted `dsh-go-release` runner and repository release secrets, neither of which exists. The hosted Android runner additionally lacks the pinned NDK and CMake. No `aapt2`/APK metadata, package ID, assets, runtime bundles, signed artifact, or stale-artifact check could be performed.

No APK artifact was produced, uploaded, released, or claimed reproducible.

### 11.6 Lite identity scan

A full tracked-tree `git grep` found no active production configuration that targets the upstream repository or legacy default:

- **Active production configuration:** none. `app/lib/update/update_config.dart` derives `updateRepo` from generated `lite_release.g.dart`; `app/lib/state/app_info.dart`, `tooling/release_assets.py`, `publish-release.sh`, and generated manifests use Lite.
- **Explicit security/migration guard:** `tooling/lite_release.py` rejects `ccch1mneyyy/dsh-go` and `dl.chimneys.ai`; tests assert their absence from active configuration.
- **Test fixtures:** `app/test/share/fixtures/` and QR tests use old URLs as historical/generic QR inputs; `app/test/update/update_delta_test.dart` and desktop/update fixtures use legacy feed URLs as explicit test inputs, not defaults. `app/test/state/session_titles_test.dart` has a historical issue comment.
- **Historical documentation:** `docs/changelog.md` contains historical upstream links; `docs/PHASE4_ANDROID_AUDIT.md` records the original findings as audit evidence; `docs/release.md`, `docs/FEATURE_TREE.md`, workflow/publisher comments describe the retired feed as retired.
- **Remaining direct use of `dl.chimneys.ai`:** explicit legacy fixture inputs and comments/migration guards only. No app default or release upload target uses it.

The local `publish-release.sh` dry run (`--github --dry-run --no-dl --no-latest --skip-verify`) printed `GitHub zhenwang1998/dsh-go-lite`, `--repo zhenwang1998/dsh-go-lite`, `routes: github`, and `dry run: nothing is uploaded`; it exited `0`. No public release or asset upload was performed.

Automatic update replacement remains disabled/unproven: no Lite release exists, no signing continuity has been established, and the application ID remains `io.github.zhenwang1998.dsh_app`.

### 11.7 16 KB native alignment — actual result

**Blocked; no actual APK or runtime output exists.**

- The checker (`tooling/check_native_alignment.py`) is implemented and tested against synthetic ELF/APK fixtures.
- No APK was built, so there is no actual ELF inventory, no `PT_LOAD` result, no `zipalign -P 16` result, and no Android 15+ 16 KB device/emulator validation.
- Synthetic fixture success is checker evidence only; it is not evidence of shipped-binary compatibility.

### 11.8 CI results observed

| Run | Head | Result |
|---|---|---|
| Audit manual CI `50887898607` | `c047c7132` | **Failure:** `Runtime and bridge` failed the four historical tests plus the flaky `title-projection-refresh` test; `CI OK` failed. Android JVM, Flutter analyze, Dart packages, generated checks, and all Flutter shards passed. |
| Phase 4B PR CI `50894927202` | `32f82c059` | **Failure:** `Runtime and bridge` failed the same four historical tests; `Flutter 8` failed 13 share-card goldens because the Lite repository URL changes the rendered link/QR; `CI OK` failed. **Android JVM passed**, including the signing validation and debug JVM tests. |
| Phase 4B PR CI `50897387255` | `4bdfc8c6b` | **Failure:** only `Runtime and bridge` failed the four historical tests and `CI OK` followed it. `Android JVM` (signing validation + debug JVM), `Flutter 8` (after the 13 golden updates), `Flutter 0`, Flutter analyze, Dart packages, and generated checks passed. |
| Historical `main` CI `50865396500` | `32da2303d` | Four historical Runtime failures and the known `Flutter 0` gateway P2P flake; other jobs passed. |
| Main post-merge audit CI | `4f1d2fa67` | Post-merge run was canceled while queued; the audit validation evidence is the manual run above. |

The four historical Runtime failures remain `agent-host-claude-install.test.mjs` (three cases) and `direct-runtime-pty.test.mjs` (`Direct=true`). `Flutter 0` / `Flutter 8` failures observed on some runs are known intermittent gateway/golden-sensitive tests; the share-card golden diff was caused by the intentional Lite URL change and was fixed by `4bdfc8c6b` (golden workflow `50896899369` succeeded and produced 13 updated PNGs). No new product failure was observed in Android JVM or signing validation after the test-script fixes.

### 11.9 Branch integration status

- Audit PR **#3 was merged** (`4f1d2fa67`), preserving the Phase 4A report.
- Phase 4B PR **#4 was merged** after reviewing the final PR run. It includes the implementation, verification commits, refreshed goldens, and this report. The merge was not treated as release approval: actual APK, production signing, and 16 KB verification remain blocked and CI still contains the four historical Runtime failures.
- Branch protections: no branch protection and no rulesets were configured on `main`; required checks were absent. The merge was performed after reviewing the explicit CI results, not on mergeability alone.
- Phase 4C implementation was not started. Phase 4C should not be treated as release-approved until the remaining release blockers are addressed; code-level Phase 4C work can begin only after the integration decision for PR #4.

### 11.10 Remaining release blockers

1. No self-hosted `dsh-go-release` runner and no Android release signing secrets.
2. No pinned NDK `28.2.13676358` or CMake `3.22.1` on the hosted runner; no release APK built.
3. No production signing continuity check and no actual APK metadata/signature verification.
4. No actual ELF/APK 16 KB result or Android 15+ 16 KB-page device validation.
5. Four historical Runtime failures and intermittent Flutter gateway/golden tests keep `CI OK` red.
6. No Lite GitHub Release or verified Lite download feed exists; automatic update replacement stays disabled.
7. App label remains `DSH Go`; B-05 identity migration is still open.
8. F038 `calendar_list` permission flow and the residual companion-session bypass remain for Phase 4C; F060 companion patches must remain.
