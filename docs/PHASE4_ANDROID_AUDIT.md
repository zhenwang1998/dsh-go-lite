# Phase 4A — Android Stability & Functional Integrity Audit

Audit date: 2026-12-22 (Asia/Shanghai)  
Repository: `zhenwang1998/dsh-go-lite`  
Audit branch: `audit/phase4-android-stability`  
Audit baseline: `main` / `origin/main` @ `32da2303ddfc80964a0ddddccea17542b16e643f`

This is an audit-only change. No application source, Android permission, dependency, runtime patch, pin, lock, signing credential, or release configuration was modified.

## 1. Actual Git baseline and repository status

| Item | Observed value |
|---|---|
| Working directory | `/root/workspace/dsh-go-lite` |
| Branch before audit | `main` |
| `main` | `32da2303ddfc80964a0ddddccea17542b16e643f` |
| `origin/main` | `32da2303ddfc80964a0ddddccea17542b16e643f` |
| Audit branch | `audit/phase4-android-stability` |
| Base commit of audit branch | `32da2303ddfc80964a0ddddccea17542b16e643f` |
| Working tree before report | clean |
| Recent main merge | PR #2, `cleanup/batch3-brand-ecosystem` → `main`, merge commit `32da2303d` |

The audit branch was created directly from the actual current `main`; the earlier reported baseline `6174ed1a0` is historical. The only intended committed change on this branch is this report.

Protected files `LICENSE`, `THIRD_PARTY_NOTICES.md`, and `ASSETS.md` are present. No protected file was changed by this audit. F053's access/conversation-day files `app/lib/state/talk_days_state.dart` and `app/lib/state/visit_days_state.dart` are present and are listened to from `app/lib/app.dart:252-253`; no companion dependency was found in those files. F053 was not device-tested.

## 2. Android build-system assessment

### Configuration observed

- Flutter toolchain declared by the repository: `3.47.7` (`tooling/setup-toolchain.sh`, CI environment).
- Dart SDK constraint: `^3.13.4` (`app/pubspec.yaml`).
- Android Gradle Plugin: `9.1.0`; Kotlin Android plugin: `2.4.0` (`app/android/settings.gradle.kts`).
- Gradle wrapper URL: `gradle-9.3.1-all.zip` (`app/android/gradle/wrapper/gradle-wrapper.properties`); the wrapper scripts and JAR are intentionally not tracked (`app/android/.gitignore:1-6`).
- JDK/Java level: 17 (`app/android/app/build.gradle.kts:112-115`, Kotlin `jvmTarget` 17).
- Namespace and application ID: `io.github.zhenwang1998.dsh_app` (`app/android/app/build.gradle.kts:104,122`).
- `minSdk = 26`, `targetSdk = 28` (`app/android/app/build.gradle.kts:129-133`).
- `compileSdk` and `ndkVersion` are derived from the Flutter SDK (`app/android/app/build.gradle.kts:105,110`), not pinned in this repository.
- Flavors: `arm64` and `x64`; release build script defaults to `arm64` (`app/android/app/build.gradle.kts:138-150`, `tooling/build-apk.sh`).
- Release signing: reads `app/android/key.properties`; if that file is absent, the **release** build falls back to the debug signing config (`app/android/app/build.gradle.kts:220-222`).
- CI Android JVM job installs Gradle with `gradle/actions/setup-gradle` and runs the system `gradle` directly because `gradlew` is not tracked (`.github/workflows/ci.yml:539-546`).
- Release APK workflow runs on `[self-hosted, dsh-go-release]` and does not install Flutter, Java, Gradle, or the Android SDK in the workflow (`.github/workflows/release-apk.yml:45-122`).
- The release workflow does materialize the signing key with restricted permissions and removes it in an `always()` cleanup step; no secrets are printed by the audit.

### Findings

#### B-01 — P1 — Release build silently falls back to debug signing

- **Evidence:** `app/android/app/build.gradle.kts:220-222`; `README.md:139` explicitly documents the fallback.
- **Impact:** A release APK built without `key.properties` is debug-signed. It cannot upgrade over a correctly signed release and is unsuitable for distribution. A missing production signing configuration should not silently produce a "release" artifact.
- **Recommended action:** In Phase 4B, make `release` fail closed when the complete release key is absent; keep the debug-key fallback only for `debug` builds. Add a build-script test that checks both fail-closed release and local debug behavior.
- **Regression risk:** Medium for local release workflows; low for debug/CI if the release key path is tested.

#### B-02 — P1 — Release APK workflow is not clean-room reproducible from this checkout

- **Evidence:** `.github/workflows/release-apk.yml:45` selects a self-hosted runner and has no `setup-java`, `setup-gradle`, Flutter setup, or Android SDK setup step. `.github/workflows/ci.yml:539-546` explicitly supplies Gradle because `app/android/gradlew` is ignored. `tooling/build-apk.sh:103` invokes `flutter build apk`; no wrapper is tracked.
- **Impact:** The release workflow depends on undocumented runner state. A clean checkout or a replacement runner may fail before producing an APK. The repository can compile/test with the CI-installed system Gradle, but the actual release path has not been reproduced from a clean environment.
- **Recommended action:** In Phase 4B, either track a Gradle wrapper or add explicit Flutter/JDK/Gradle/Android SDK setup to the release workflow, pin the versions, and add a non-publishing release dry-run/smoke job. Document the required runner image.
- **Regression risk:** Medium; changes the release toolchain, so keep the existing signing cleanup and manual dispatch behavior intact.

#### B-03 — P2 — Documented `--no-companion` build command is invalid

- **Evidence:** `README.md:135,141` and `README.zh-CN.md:135,141` instruct `tooling/build-apk.sh -f arm64 --no-companion`. The script has no such option; a safe dry-run produced:
  - `build-apk: unknown option: --no-companion`
  - exit code `1`
- **Impact:** New contributors and release operators following the documented build command fail immediately. This is a documentation/build-system defect, not a runtime issue.
- **Recommended action:** In Phase 4B, remove the obsolete flag from both READMEs and update the accompanying Live2D explanation; keep the documented command aligned with `tooling/build-apk.sh --help`.
- **Regression risk:** Low.

#### B-04 — P2 — Android SDK/NDK versions are not pinned in the repository

- **Evidence:** `app/android/app/build.gradle.kts:105,110` uses `flutter.compileSdkVersion` and `flutter.ndkVersion`; `tooling/setup-toolchain.sh` discovers these values from the installed Flutter SDK. The release workflow has no explicit toolchain setup.
- **Impact:** Build output and NDK requirements can vary with the Flutter SDK or runner image. This is especially relevant to the F060 native runtime and bundled `.so` files.
- **Recommended action:** Document the exact Flutter/SDK/NDK/JDK/Gradle versions used for releases and assert them in CI; pinning is preferable to relying on runner defaults.
- **Regression risk:** Low/medium; version pinning must be coordinated with runtime bundles and F060.

#### B-05 — P2 — Product identity still uses "DSH Go" and the legacy application ID

- **Evidence:** `app/android/app/build.gradle.kts:122-127` uses `io.github.zhenwang1998.dsh_app` and the release label `DSH Go`; `app/lib/state/app_info.dart:20` also says `DSH Go`.
- **Impact:** Not an Android crash, but the Phase 4 product name is "DSH Go Lite". Changing application ID or label affects upgrades, side-by-side installs, signing, deep links, and user data. It must not be done as part of this audit.
- **Recommended action:** Treat product naming/identity migration as a separate, explicitly approved release task with a migration plan; do not change it in Phase 4B cleanup.
- **Regression risk:** High for identity changes; low for leaving it unchanged in Phase 4A.


#### B-06 — P1 — In-app updates and release tooling still target the upstream DSH Go repository

- **Evidence:** `app/lib/update/update_config.dart:19` hardcodes `updateRepo = 'ccch1mneyyy/dsh-go'`; the API, release page, and asset URLs at `:23-34` derive from it. `app/lib/state/app_info.dart:33-36` exposes the same repository as the official repository. `tooling/release_assets.py:47,152,456` and `tooling/release/scripts/publish-release.sh:75-76,379,401` hardcode the upstream repository for release downloads, manifests, and GitHub publishing. Tests encode the upstream value (`tooling/test_release_assets.py:45`, `tooling/release/test/publish-fakes/gh:17,23`). The legacy download origin `dl.chimneys.ai` is also still configured (`update_config.dart:39`; `tooling/release/wrangler.jsonc:14`).
- **Impact:** A Lite build checks the upstream release feed and links to upstream APK assets. If the upstream asset is signed with the same key, an in-app update can replace Lite with upstream; if keys differ, updates fail at install. Release tooling would publish to or query the upstream repository instead of `zhenwang1998/dsh-go-lite`. This directly conflicts with the product's release/update identity and must not be changed in Phase 4A.
- **Recommended action:** In Phase 4B, introduce one configurable Lite release identity/feed source (for example `GITHUB_REPOSITORY` or an explicit Lite repository/feed configuration), update update checks, release scripts, manifests, tests, and README, and add a dry-run/CI assertion that all generated URLs point at the Lite repository/feed. Verify signing continuity before enabling update replacement.
- **Regression risk:** High for update and release behavior; requires dry-run and non-production feed testing, plus a release signing decision.


#### B-07 — P2 — 16 KB page-size native alignment is not checked

- **Evidence:** The audit found no `readelf`/`zipalign` 16 KB alignment check in `tooling/` or `runtime/lib/`; `tooling/check_runtime_bundle.py` checks manifest hashes and sizes only. Bundled native executables/libraries include proot, Node/engine assets, ONNX Runtime, Sherpa, tawcroot, and dsh-pty.
- **Impact:** On Android 15+ devices configured for 16 KB memory pages, a misaligned ELF/APK native segment can prevent native startup even when the APK installs. This is an unverified compatibility risk, not a confirmed current failure.
- **Recommended action:** In Phase 4B/4D, add a build-time check for ELF segment alignment and APK 16 KB alignment, then test on a 16 KB-page Android 15 device/emulator. Do not alter the bundled native binaries without that verification.
- **Regression risk:** Medium; packaging changes affect all native startup paths.

### Build assessment

The Android JVM job passes in the current main CI, which confirms the checked-in Kotlin/Gradle configuration compiles under the CI toolchain. No actual APK, release build, or signed release artifact was produced or verified in this audit. No local Flutter/Dart/Java/Gradle/Android SDK/ADB is installed in the audit environment.

## 3. Startup and lifecycle assessment

### Startup path observed

1. `MainActivity.onCreate` calls `LaunchStart.onActivityCreate` before `super.onCreate` (`app/android/app/src/main/kotlin/io/github/zhenwang1998/dsh_app/MainActivity.kt:56-58`).
2. `LaunchStart` starts a background device probe, then on the main thread checks auto-start policy and starts `DshService` if the local runtime is installed (`LaunchStart.kt:61-89`).
3. `DshFlutterEngine.getOrCreate` creates one cached Flutter engine, registers the native plugins, starts the Dart entry point, and stores the engine (`DshFlutterEngine.kt:23-88`).
4. Registered native plugins include `PhonePlugin`, `PetOverlayPlugin`, `SpeechPlugin`, `SpeechVoicePlugin`, `RuntimePlugin`, `VoicePlugin`, `NotifyPlugin`, and the other Android plugins (`DshFlutterEngine.kt:29-56`).
5. `MainActivity.provideFlutterEngine` returns the cached engine; `shouldDestroyEngineWithHost()` is false (`MainActivity.kt:39-46`).
6. `app/lib/main.dart` preloads language, launch state, local paths, and agent backend before `runApp`; `app.dart` then watches phone/root/remote/notification providers and installs the root gate.
7. `DshService` starts the local engine and foreground notification; `RemoteBackgroundService` and `PetOverlayService` are separate lifecycle owners for remote and remote-only-pet cases (`DshService.kt`, `RemoteBackgroundService.kt`, `PetOverlayService.kt`).

### Findings

#### S-01 — P2 — Native auto-start can start the local engine before Flutter settings and host selection are available

- **Evidence:** `MainActivity.kt:56-58`; `LaunchStart.kt:61-89`; `PerformancePolicy.kt:14-18`; `RuntimeController.shouldAutoStart` (`RuntimeController.kt:181-186`). `auto_start_local` defaults to true when unset (`settings_state.dart:18-19`), and `PerformancePolicy` falls back to the device-tier policy when the preference is absent.
- **Impact:** On a cold start, the local engine can begin before Flutter has finished onboarding/loading the selected host. On remote-only or low-end devices this can consume resources or start a service the user did not intend. The code catches service-start failures and `RootGate` can retry, so this is a startup-order/resource risk rather than a confirmed crash.
- **Recommended action:** In Phase 4B/4D, add a device-timing test for first launch, remote-only host, and cold start after onboarding. Consider gating native auto-start on an explicit persisted "onboarding complete + local host selected" signal, or keep the native fast path only when that signal exists.
- **Regression risk:** Medium; changes startup timing and may affect cold-start performance tests.

#### S-02 — P2 — Foreground-service and background-start behavior is device/OS dependent and unverified

- **Evidence:** `DshService.kt:148,169-178` uses `START_STICKY` only under conditions and starts `specialUse`/`location` foreground types. `PetOverlayService.kt:27-46,72-76` uses `START_NOT_STICKY` and catches background start refusals. `RemoteBackgroundService` is another foreground service. The manifest declares `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SPECIAL_USE`, `FOREGROUND_SERVICE_LOCATION`, and `FOREGROUND_SERVICE_MICROPHONE`.
- **Impact:** Android 12+ background start restrictions, Android 14/15 foreground-service-type rules, OEM battery policy, and targetSdk 28 behavior can prevent the remote-only pet or background runtime from staying alive. Some paths intentionally degrade rather than crash, but the actual behavior on real devices is unknown.
- **Recommended action:** Test the foreground-service matrix on Android 8/10/12/14/15 with: cold start, remote-only host, screen off, recents swipe, notification stop, and battery-optimization enabled. Do not change the service types or manifest permissions without those results.
- **Regression risk:** High if changed blindly; current code is at least fail-soft for the pet service.

### Startup assessment

No missing plugin registration was found for F038, F040, F044, or the runtime bridge: `PhonePlugin`, `PetOverlayPlugin`, `SpeechPlugin`, `SpeechVoicePlugin`, and `RuntimePlugin` are all registered in `DshFlutterEngine.kt`. The Flutter analyzer and Android JVM compile pass in CI. The main open risks are startup ordering (S-01) and device-dependent service lifecycle (S-02); neither was verified on a physical device.

## 4. F038 Android phone-control assessment

### Path traced

- Dart/UI and channel: `app/lib/phone/`, `app/lib/ui/phone/`, `app/lib/phone/android_shell_channel.dart`, method channel `dsh/phone` (`PhonePlugin.kt:36-39`).
- Native permission/entry methods: accessibility settings, Shizuku permission, ADB pairing/connect, secure-settings grant, self-check, and app-details entries (`PhonePlugin.kt:395-535`).
- Accessibility path: `PhoneA11yService`, `MainScreenDriver`, `ControlOverlay`, OCR (`MlKitLocalOcr`, `LocalOcr`), and coordinate dispatch.
- Shizuku/ADB path: `phone/background/ShizukuStarter.kt`, `phone/shell/Shizuku*`, `phone/background/Adb*`, `PhoneAndroidShell.kt`; dependencies `dev.rikka.shizuku:*` and `libadb-android`.
- Agent/tool and approval path: `PhoneBridge`, `McpServer`, `PhoneCore`, `PhoneToolCatalog`, `SafetyGate`, `PhonePrompt`/`PhonePromptUi`, `PhoneTasks`, `PhoneTaskSessions`.
- Tests: 75 Dart tests under `app/test/phone/` and numerous JVM tests under `app/android/app/src/test/.../phone/` and `phone/a11y/`.

### Findings

#### P-01 — P1 — `calendar_list` has no in-app runtime permission request, and its error message points to a removed UI

- **Evidence:** `CalendarRead.kt:14-16` returns a permission error when `READ_CALENDAR` is not granted. The error string at `CalendarRead.kt:74-75` tells the user to use `小屋 → 系统数字助理 → 允许读取日历`; that companion UI was removed in Phase 3. The tool is still advertised in `PhoneToolCatalog.kt` and asserted by `PhoneToolSchemaTest.kt:74`. A search of Dart and Kotlin for a calendar permission request found no replacement path (only the check in `CalendarRead`).
- **Impact:** On a fresh install, `calendar_list` fails and the user is directed to a screen that no longer exists. Granting the permission manually in Android app settings may work, but there is no discoverable in-app flow. This is a partial F038 feature, not a crash.
- **Recommended action:** In Phase 4C, add an explicit phone-control permission entry/request for `READ_CALENDAR` and update the error message; or remove `calendar_list` from the advertised tool set until a path exists. Add a Dart/JVM test for denied → granted → success and a stale-message assertion.
- **Regression risk:** Low/medium; permission-flow changes must not weaken existing accessibility/Shizuku/approval gates.

#### P-02 — P1 — Residual companion-session channel can whitelist sessions and bypass the phone-control master switch

- **Evidence:** `PhonePlugin.kt:403` exposes `setCompanionSessions`; `PhoneControl.kt:757-758` writes the IDs into `CompanionEngineSessions`; `PhoneControl.kt:379-386` treats those session IDs as `companion()` and makes `enabled()`/the trace gate true even when the normal master switch is off. `CompanionEngineSessions.kt:9-22` stores the IDs. `PhoneTaskSessions.kt:52` and related `CompanionDomain` state support the same path. There is no current Dart caller of `setCompanionSessions` (grep of `app/lib` and tests found none), and `companionPhoneCall`/`companionAdmission` have no current caller.
- **Impact:** The current app does not use this path, so this is a latent authorization bypass rather than an active exploit. Any future Dart/native caller of the channel, or a retained plugin, can make arbitrary session IDs operate the phone with the master switch off. It contradicts the F038 safety-gate design and keeps a sensitive dead path alive.
- **Recommended action:** In Phase 4C, remove `setCompanionSessions`, `CompanionEngineSessions`, `CompanionDomain`-only paths, and the `companion()` bypass, or place the entire path behind an explicit, audited product decision. First add a test proving a normal session still requires `isEnabled()` and user approval after removal.
- **Regression risk:** High if the removal touches normal task admission; keep the normal `SafetyGate`/`PhonePrompt` behavior covered by `PhonePlanApprovalTest`, `PhoneCallWorkTest`, and phone Dart tests.

#### P-03 — P2 — Dead companion screen sampler is instantiated on every accessibility connection

- **Evidence:** `PhoneA11yService.kt:55` holds `companionScreens`; `PhoneA11yService.kt:114` constructs `CompanionScreenSampler(this, o)` unconditionally when the accessibility service connects. The sampler constructs `MlKitLocalOcr.get(...)`, `ScreenShooter`, and `CompanionScreenChange` (`CompanionScreenSampler.kt:15-18`). Its methods (`PhoneA11yService.kt:59-69`) have no current callers outside that service.
- **Impact:** Every accessibility connection allocates companion-only OCR/screenshot state even though the companion UI is removed. This is unnecessary startup/memory overhead and a dead-code maintenance risk for F038.
- **Recommended action:** In Phase 4C, remove the sampler and its call sites after confirming no F038 path uses `companionScreen*`; keep `ScreenShooter`/OCR for the normal phone-control path. Add an accessibility connection regression test if practical.
- **Regression risk:** Medium; the sampler shares `ScreenShooter`/OCR classes with normal F038 code, so remove only the companion wrapper and unused `frameWanted` hook.

#### P-04 — P2 — Real-device F038 behavior remains unverified

- **Evidence:** The accessibility path, Shizuku path, self-ADB path, ML Kit OCR, and approval/task flows are covered by JVM and Dart tests, but the audit environment has no Android device, Shizuku manager, ADB pairing, or accessibility service.
- **Impact:** JVM tests cannot prove overlay geometry, accessibility events, Shizuku binder availability, vendor background restrictions, or approval UI behavior on real ROMs.
- **Recommended action:** Treat the device matrix as required acceptance for Phase 4C; do not claim F038 device functionality from this audit.
- **Regression risk:** N/A (verification gap).

### F038 assessment

The protected accessibility, Shizuku/ADB, OCR, basic action, tool, approval, and task-record code paths remain present. The calendar permission gap and the latent companion-session bypass are the two highest-priority F038 findings. No real-device verification was possible.

## 5. F040 speech/TTS assessment

### Path traced

- Dart: `app/lib/speech/speech_voice.dart` opens method channel `dsh/speech_voice` (`speech_voice.dart:44`) and handles `event` callbacks; `speech_voice_source.dart` and `ui/speech/speech_voice_page.dart` provide voice settings and previews.
- Native TTS: `SpeechVoicePlugin` handles `ready`, `speak`, `play`, `stop`, and `event` callbacks, with Android `TextToSpeech` and audio focus (`SpeechVoicePlugin.kt:1-235`).
- Registration: `DshFlutterEngine` registers both `SpeechPlugin` and `SpeechVoicePlugin` (`DshFlutterEngine.kt:55-56`).
- Speech input/voice call: `VoicePlugin`, `NativeMediaPlugin` (`RECORD_AUDIO`), `VoiceCallService` (`FOREGROUND_SERVICE_MICROPHONE`), and the speech tests under `app/test/speech/` and `app/test/voice/`.
- Removed-companion dependency check: no Dart import of `lib/companion` remains in `app/lib/speech`; `SpeechVoicePlugin` has only a stale comment reference to the deleted `lib/companion/companion_voice_source.dart`.

### Findings

#### T-01 — P3 — Stale companion path in `SpeechVoicePlugin` documentation

- **Evidence:** `SpeechVoicePlugin.kt:26-27` says `play` uses `lib/companion/companion_voice_source.dart`; that file no longer exists. The implementation does not import it.
- **Impact:** Documentation only; no runtime dependency. It misleads future F040 maintenance.
- **Recommended action:** Update the comment to `lib/speech/speech_voice_source.dart` in a later cleanup commit.
- **Regression risk:** None.

#### T-02 — P3 — No dedicated JVM test for `SpeechVoicePlugin` TTS lifecycle/audio focus

- **Evidence:** Native speech tests include `SpeechGateTest`, `OrtSpeechModelsTest`, `VoiceCallServiceStateTest`, and `StreamingPcmTest`; no `SpeechVoicePlugin` test was found. Dart speech tests cover the Dart side and voice-call flows, not Android `TextToSpeech`/audio-focus callbacks.
- **Impact:** TTS engine init failure, audio-focus loss, queue/flush, and detach/shutdown behavior are only verifiable on a device or emulator. No evidence of a current failure.
- **Recommended action:** In Phase 4D, add focused JVM tests for the pure state/queue parts and a device test for real TTS engines and audio focus.
- **Regression risk:** Low.

#### T-03 — P3 — Speech-recognition package visibility TODO becomes relevant if targetSdk is raised

- **Evidence:** `AndroidManifest.xml:33-35` has a TODO to add an `android.speech.RecognitionService` `<queries>` entry when targetSdk reaches 30. TTS query is already declared at `AndroidManifest.xml:393-397`. Current targetSdk is 28.
- **Impact:** No current targetSdk 28 issue; future targetSdk 30+ work may hide recognition services.
- **Recommended action:** Add the query when targetSdk is raised; do not change targetSdk in Phase 4A.
- **Regression risk:** Low.

### F040 assessment

F040 speech/TTS no longer depends on deleted companion Dart code. The plugin is registered, channel names match, and the Android JVM/Flutter CI jobs pass. Real TTS engine availability, audio focus, and speech recognition still require device testing.

## 6. F044 pixel desktop-pet assessment

### Path traced

- Dart: `app/lib/pets/overlay_channel.dart` owns channel `dsh/pet_overlay`; `pet_overlay_bridge.dart` pushes `PetState`; `ui/pets/overlay_settings_tile.dart` owns the user settings; `pet_prefs.dart`/`pet_state.dart` own preferences and state.
- Native: `PetOverlayPlugin` handles `push`, `reloadPack`, `setEnabled`, `setAlwaysShow`, `unsnooze`, `status`, `permissionStatus`, `requestPermission`, and `openAppDetails` (`PetOverlayPlugin.kt:99-121`).
- Overlay lifecycle: `PetOverlay`, `PetOverlayService`, `PetView`, `OverlayViews`, `AskBar`, `PetMenuView`; `PetTuck` is preserved and used by `PetOverlay` (`PetTuck.kt`; `PetOverlay.kt:192`).
- Registration: `DshFlutterEngine.kt:47` registers `PetOverlayPlugin`.
- No Dart companion imports remain in `app/lib/pets`; `shareWorkshopKinds` is `{'pet', 'theme'}` (`share_models.dart:295`).

### Findings

#### U-01 — P2 — Dead companion branches remain in the pixel-pet menu and bubble views

- **Evidence:** `AskBarView` has a `companion` parameter defaulting to false (`AskBar.kt:133-139`), with companion-only text and layout branches (`AskBar.kt:167,194,253,258,265`). `PetOverlay` constructs `AskBarView` without that argument (`PetOverlay.kt:1837`), and no Dart producer emits `kind: "companion"` (`OverlayViews.kt:230`). `OverlayViews` still has `showsCompanionLine` and companion styling (`OverlayViews.kt:193-235`).
- **Impact:** Dead code and maintenance risk, not a current runtime defect. The branches can only be reached if a native `PetBubble` with `kind == "companion"` is produced or `AskBarView(companion: true)` is added again.
- **Recommended action:** In Phase 4D, remove the companion-only branches after adding/keeping F044 tests for normal ask bubbles and pixel rendering. Do not reintroduce Live2D.
- **Regression risk:** Low/medium; `AskBarView` is shared with normal tap-to-chat.

#### U-02 — P2 — Remote-only pet process retention is best-effort and needs device testing

- **Evidence:** `PetOverlayService.kt:27-46` starts a `specialUse` foreground service and returns `START_NOT_STICKY`; `PetOverlayService.kt:72-76` catches background-start refusals. It is not sticky after process death.
- **Impact:** When only remote hosts are active, the pet can remain visible while the process lives but may disappear after process death or a vendor background refusal. The service catches failures and the pet still renders while the process lives, so this is a graceful degradation, not a crash.
- **Recommended action:** Test remote-only mode, screen off, recents swipe, and battery restriction on Android 8/10/12/14/15; document the expected process-death behavior. Do not add a sticky service without an explicit product decision.
- **Regression risk:** Medium; service lifecycle changes affect battery and F044.

#### U-03 — P3 — Dead companion pet strings remain

- **Evidence:** `app/android/app/src/main/res/values-zh/i18n_strings.xml:143,149` still contains `pet_companion_room` and `pet_wheel_room`; these are only used by the dead companion menu/ask paths.
- **Impact:** Minor resource/l10n noise; no current UI path.
- **Recommended action:** Remove with the dead branches in Phase 4D after checking resource references.
- **Regression risk:** Low.

### F044 assessment

The lightweight pixel pet, overlay permission, floating window, visibility controls, tap-to-open chat, and `PetTuck` behavior remain present. No Live2D/companion dependency is active in Dart. The residual companion branches are dead but should be removed only with F044 regression tests.

## 7. F060 Engine/Bridge integrity assessment

### Integrity evidence

- `runtime/patches/` contains **151** `.diff` files; `runtime/patches/series` has **151** entries, including **20** `companion/` patches. `pins.json` has 151 patch keys and target sets: `android` 119, `ohos` 151.
- `git diff 6174ed1a0..HEAD -- runtime/patches runtime/locks` is empty: the patch series, pins, target sets, and runtime locks are unchanged from the pre-Phase-4 baseline.
- The 20 `runtime/patches/companion/` patches are retained intentionally. Their directory name is not evidence that they are obsolete; they are part of the F060 patch chain and must not be removed in Phase 4A or blindly in Phase 4B.
- Bridge admission was moved to `runtime/bridge/dsh-go-bridge/lib/request-admission.js`; `lib/index.js:26` imports it and `package.json:13-14` includes it in `files`. The package test passed locally.
- `cordis.patch.yml` retains the `# --- shared rows ---` marker and the `dsh-go-bridge` row; the companion presets were removed.
- `runtime/bridge/dsh-go-bridge/package.json:30-31,47` still packages `PDF-DEPENDENCY.md`, `lib/vendor/receipt-sheet`, and `pdfjs-dist`. No bridge source import of `pdfjs` was found; `runtime/lib/bridge_dependencies.py` still stages it. This is F060 build-chain material and was not changed.
- Current main CI `Runtime and bridge` job reaches the test suite and fails only the same four historical tests as the pre-Phase-4 main baseline (see §10); no new patch hash mismatch is present in the current run.

### Findings

#### V-01 — P2 — Companion runtime patches are intentionally retained and need an explicit future scope decision

- **Evidence:** `runtime/patches/companion/` (20 files), `runtime/patches/series` (20 entries), `runtime/patches/pins.json` (20 patch keys and target sets); no diff versus baseline.
- **Impact:** They may apply companion-related changes to the DSH engine even though the companion UI/Bridge endpoints are gone. Removing them requires a separate F060 patch-chain and runtime-build review; keeping them preserves the tested chain.
- **Recommended action:** Do not modify in Phase 4B unless an explicit F060 scope decision is made. If later removal is desired, regenerate pins/target sets through the supported runtime tooling and verify hash locks; never hand-delete only diffs.
- **Regression risk:** High for runtime build and hash verification.

#### V-02 — P3 — Bridge still packages an unused-by-source PDF dependency

- **Evidence:** `runtime/bridge/dsh-go-bridge/package.json:30-31,47`; `runtime/lib/bridge_dependencies.py`; `runtime/tests/test_bridge_dependencies.py`. No `pdfjs` import was found in `runtime/bridge/dsh-go-bridge/lib`.
- **Impact:** Extra package size/complexity and a possible stale dependency, but it is part of the current runtime bridge packaging and dependency-staging tests.
- **Recommended action:** Defer to a separate F060 dependency review; do not remove it in Phase 4B without updating locks, staging, tests, and runtime build verification.
- **Regression risk:** Medium/high.

### F060 assessment

No F060 patch, pin, series, target-set, or runtime-lock changes were introduced by this audit. Bridge admission packaging is present and tested. The historical Runtime failures are environmental/network baseline failures, not a new patch-integrity failure.

## 8. Android permissions and dependency assessment

### Permission classification

The manifest declares the following active permissions (`AndroidManifest.xml:4-60`). `READ_PHONE_STATE`, `BLUETOOTH`, and `MODIFY_AUDIO_SETTINGS` are explicitly removed with `tools:node="remove"` and are not active grants.

| Permission | Classification | Evidence / reason |
|---|---|---|
| `INTERNET`, `ACCESS_NETWORK_STATE` | Required | DSH engine, model/network, remote hosts, bridge. |
| `RECEIVE_BOOT_COMPLETED` | Required | Privileged-keep / accessibility-keeper receivers. |
| `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SPECIAL_USE` | Required | `DshService`, `RemoteBackgroundService`, `PetOverlayService` foreground types. |
| `FOREGROUND_SERVICE_LOCATION`, `ACCESS_COARSE_LOCATION`, `ACCESS_BACKGROUND_LOCATION` | Possibly required | Optional background protection / remote location; code checks/gates them (`AndroidBackgroundResources.kt:70-72`, `RuntimePlugin.kt:423-440`). |
| `FOREGROUND_SERVICE_MICROPHONE`, `RECORD_AUDIO` | Required | Voice call/voice input; runtime permission flow exists (`NativeMediaPlugin.kt:242-265`). |
| `POST_NOTIFICATIONS`, `POST_PROMOTED_NOTIFICATIONS` | Required | Notifications/live activity. No explicit Android runtime request was found; with targetSdk 28 the system may auto-prompt on first notification channel, but Android 13+ behavior is unverified. |
| `WAKE_LOCK`, `VIBRATE` | Required | Runtime keepalive and feel/haptics. |
| `WRITE_SECURE_SETTINGS` | Required for privileged accessibility keeper | Only usable when granted via Shizuku/ADB; `A11yKeeper.kt`. |
| `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` | Required for background protection | `RuntimePlugin.kt:341`. |
| `READ_CALENDAR` | Required by F038 tool, but permission acquisition is missing | `CalendarRead.kt:15-16`; see P-01. |
| `CAMERA` | Required for optional scanner | `mobile_scanner`; photo/paste paths work without it. |
| `SET_ALARM` | Required for phone-control `intent` alarm/timer | `SystemActions.kt`/`SystemApi.kt`. |
| `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE`, `MANAGE_EXTERNAL_STORAGE` | Required for current file/media paths; broad | `FilesPlugin.kt`, `MediaPlugin.kt`, `PhoneStorage.kt`; `targetSdk 28`/legacy storage. Could be scoped later, but not confirmed unused. |
| `SYSTEM_ALERT_WINDOW` | Required | Pixel pet overlay and phone-control overlay. |
| `REQUEST_INSTALL_PACKAGES` | Required | In-app APK installer (`ApkInstaller.kt`). |
| `moe.shizuku.manager.permission.API_V23` | Required for Shizuku path | Shizuku integration. |
| `READ_PHONE_STATE`, `BLUETOOTH`, `MODIFY_AUDIO_SETTINGS` | Confirmed unused / removed | Explicit `tools:node="remove"` at `AndroidManifest.xml:56-60`. |

### Dependency and resource findings

#### N-01 — P3 — Stale platform/license and l10n resources remain

- **Evidence:** `app/ios/Runner/UnicodeData-LICENSE.txt` remains although iOS platform code was removed; `app/lib/l10n/parts/` still contains 12 `companion_*.arb` files and multiple `tavern_*.arb` files. Some companion keys are still used by F040 (`companionVoice*`) and Hive (`companionToolHive*`); they cannot be bulk-deleted.
- **Impact:** Repository/APK localization noise and maintenance confusion, not an Android runtime failure.
- **Recommended action:** In Phase 4E, build a usage inventory and remove only unused l10n parts/keys; keep the F040/Hive keys. Remove the orphan iOS license only after confirming no legal-notice requirement.
- **Regression risk:** Low for unused resources; medium if l10n keys are deleted without a generated-l10n check.

#### N-02 — P3 — Stale documentation and comments still describe removed features

- **Evidence:** `docs/architecture.md:22,28,85,104-105,230` still lists companion/tavern/forum channels and directories; `docs/PROJECT_TREE.md` lists removed directories; `README.md:135,141` has the invalid flag; comments in `app/lib/speech/*`, `app/lib/ui/modes/mode_switch.dart`, `app/lib/ui/onboarding/*`, and `CalendarRead.kt:75` refer to removed UI.
- **Impact:** Maintenance and support risk; `CalendarRead`'s message is user-facing and is already covered as P-01. Other references are mostly comments.
- **Recommended action:** In Phase 4E, run a documentation/comment cleanup with a link check; do not use this to change runtime code in Phase 4A.
- **Regression risk:** Low.

#### N-03 — P3 — `tooling/companion/` is an ignored build artifact, not tracked source

- **Evidence:** `tooling/companion/` contains only `__pycache__` and is ignored (`git status --ignored` shows it); no tracked files were found.
- **Impact:** Local environment noise only; not part of the APK.
- **Recommended action:** Remove from local working copies in a later cleanup; no repository change is required.
- **Regression risk:** None.

## 9. Data and upgrade compatibility assessment

### Stable data identity

- Application ID and namespace remain `io.github.zhenwang1998.dsh_app` (`app/android/app/build.gradle.kts:104,122`); side/run variants add `.test`/`.run` suffixes (`build.gradle.kts:23-36,123`).
- Existing workspace, runtime, conversation, provider, and secure-storage paths were not changed by this audit.
- API keys remain in `flutter_secure_storage`; no key migration was introduced.
- `AppMode` currently contains only `work`; stored legacy mode names that no longer exist fall back to `work` (`app/lib/state/app_mode_state.dart`). `SlimFeature` uses `asNameMap()` and ignores unknown stored names. No new migration code is present for removed companion/tavern preferences, so old keys are simply unread.
- `allowBackup="false"` (`AndroidManifest.xml:64-65`) remains intentional for rootfs/credential protection; Android cloud backup cannot be relied on for upgrade/device migration.
- `targetSdk 28` plus `requestLegacyExternalStorage="true"` (`AndroidManifest.xml:71`) is deliberate for the rootfs/exec model; storage behavior on Android 11+ needs device validation.

### Findings

#### D-01 — P1 — Release signing fallback can block upgrades

- **Evidence:** `app/android/app/build.gradle.kts:220-222`; `README.md:139`. This is the same root issue as B-01.
- **Impact:** A release built without the production key cannot install over a properly signed previous release; users may have to uninstall, losing local data. This is an upgrade-compatibility risk as well as a distribution-security risk.
- **Recommended action:** Fix fail-closed release signing in Phase 4B and document the key requirement for all release builds.
- **Regression risk:** Medium.

#### D-02 — P3 — Version code is wall-clock derived with no monotonic guard against an installed build

- **Evidence:** `tooling/build_number.py` computes `(year - 2026) * 10^8 + MMDDhhmm` in UTC+8; `app/android/app/build.gradle.kts:96-100,134` repeats the calculation when Flutter's version is not supplied. `build-apk.sh` accepts a custom `--build-number`; no installed-version comparison is performed.
- **Impact:** Normal builds are monotonic with time, but a device/CI clock rollback or a manually lower build number can produce a versionCode lower than the installed build and fail `adb install -r`. This is an edge/process risk, not observed in the current CI.
- **Recommended action:** Keep release builds using current UTC+8 time and add a release checklist/automation check; do not change versioning without a migration plan.
- **Regression risk:** Medium if changed.

#### D-03 — P2 — Removed companion data is left on devices without a migration/cleanup path

- **Evidence:** `sqlite3` and the companion Dart/Android data layer were removed; no current code reads or deletes old companion SQLite/SharedPreferences data. The repository no longer contains a companion data reader, and the audit did not access device storage.
- **Impact:** Existing users may retain orphan companion databases/preferences after upgrade, consuming space and potentially retaining sensitive conversation/memory data. Active features do not read them, so there is no active-feature data loss.
- **Recommended action:** In Phase 4E, decide whether to leave, delete, or export old companion data; if deleting, implement a one-time migration with tests and a user-visible note. Do not guess paths or delete files in Phase 4A.
- **Regression risk:** Medium/high for data deletion; low if left read-only.

### Upgrade assessment

Application identity is stable and no active feature schema migration was found. The two upgrade-relevant risks are the fail-open release signing and the unverified/unspecified handling of orphan companion data. The audit did not inspect secrets, keystores, or real device data.

## 10. Test and CI baseline

### Local environment

The audit environment has no Flutter, Dart, Java, Gradle, Android SDK, or ADB:

```
flutter  missing
dart     missing
java     missing
gradle   missing
adb      missing
ANDROID_HOME= ANDROID_SDK_ROOT= JAVA_HOME=
```

Therefore no local Flutter test, Dart test, Gradle test, APK build, or device test was executed. The following safe checks were run locally and passed:

| Check | Result |
|---|---|
| `python3 tooling/check_docs_hygiene.py` | passed |
| `python3 app/tool/guide_sync.py --check` | passed, 36 files |
| `python3 app/tool/l10n_merge.py --check` | passed, 112 parts / 11810 keys |
| `python3 tooling/test_check_docs_hygiene.py` | 8 tests passed |
| `python3 tooling/test_build_apk_runtime.py` | 19 tests passed |
| `python3 tooling/test_release_assets.py` | 23 tests passed |
| `python3 tooling/test_build_number.py` | 14 tests passed |
| `python3 runtime/tests/test_bridge_dependencies.py` | 3 tests passed |
| `node --test runtime/tests/bridge-package.test.mjs` | 1 test passed |
| `node --test site/share/test/viewer_test.mjs site/share/test/share_test.mjs` | passed |
| `cd sdk/plugin-kit && npm test` | 143 passed, 12 skipped, 0 failed |
| `cd tooling/release && npm test` | 16 tests passed |

The stale README flag check was also run safely:

```
bash tooling/build-apk.sh -f arm64 --no-companion --dry-run
exit=1
build-apk: unknown option: --no-companion
```

### CI evidence

| Run | Head | Result |
|---|---|---|
| Current `main` CI `50865396500` | `32da2303d` | All jobs pass except `Runtime and bridge` and `Flutter 0`; `CI OK` fails only because of those jobs. |
| Current PR/branch CI `50863616306` | `9cc37be94` | All jobs pass except `Runtime and bridge`; all Flutter shards including `Flutter 0` pass. |
| Historical `main` baseline `50834246991` | `6174ed1a0` | Only `Runtime, bridge and memory replay` fails; all Flutter jobs pass. |

The current `Runtime and bridge` failures are exactly the four historical baseline failures:

- `agent-host-claude-install.test.mjs`: `SDK install uses pnpm only when npm is absent`
- `agent-host-claude-install.test.mjs`: `a public registry download failure gets one mirror attempt`
- `agent-host-claude-install.test.mjs`: `auth errors, private registries and an existing mirror do not trigger fallback`
- `direct-runtime-pty.test.mjs`: `native PTY preserves argv and cwd with Direct=true`

The same four test names are present in baseline run `50834246991`. They are network/environment-sensitive tests and are not introduced by Phase 4A or the companion cleanup. The current job name no longer includes `memory replay` because the companion memory-replay harness was removed in Phase 3; the four failures match the historical baseline.

`Flutter 0` failed in main run `50865396500` on `app/test/remote/gateway_p2p_test.dart` (`GatewayRoad + ComputerLink seamless relay -> p2p handover ...`). The same test passed in PR run `50863616306`; this is the known intermittent gateway P2P test, not a deterministic new regression. No other Flutter job failed in the current main run.

`Android JVM` passed in main run `50865396500`, confirming the checked-in Kotlin configuration compiles and its JVM tests pass under CI. This is not a release APK build or a real-device test. `release-apk.yml` was not executed; no APK artifact or signing validation was produced.

### Test inventory

- Dart tests: `app/test/phone/` 75 files, `app/test/pets/` 24 files, `app/test/speech/` 9 files, `app/test/voice/` 9 files.
- Android test sources: 542 files under `app/android/app/src/test` and `src/androidTest`.
- These counts are static file counts, not executed test results; only CI results above are observed execution evidence.

## 11. Residual companion-code assessment

| Residual | Reachability | Required by F038/F044/F060? | Assessment |
|---|---|---|---|
| `runtime/patches/companion/` (20 diffs), series/pins/target sets | Applied by runtime build chain; unchanged | F060 protected | **Keep**; not dead by directory name. Do not remove without F060 review and pin regeneration. |
| `PhonePlugin.kt:403` `setCompanionSessions` → `PhoneControl.kt:757-758` → `CompanionEngineSessions.kt` | Public method channel; no current Dart caller found | No F038 requirement; creates bypass | **Latent security/authorization path**; P-02. Remove only with F038 regression tests. |
| `PhoneControl.kt:379-386` `companion()` / `companionAdmission` | `companionAdmission` only set by unused `companionPhoneCall`; `companionSessions` only filled by channel method | No current feature requirement | Dead bypass scaffolding; P-02. |
| `PhoneTaskSessions.CompanionDomain` and `PhoneTaskSessions.kt` companion branches | Used by dead companion admission and one JVM test (`PhoneBackgroundCapacityTest.kt:456,470`) | No current feature requirement | Remove with P-02 and update the test; P2/P3. |
| `PhoneA11yService.companionScreens` / `CompanionScreenSampler` / `CompanionScreenChange` | Sampler instantiated on every accessibility connect (`PhoneA11yService.kt:114`); sample methods have no callers | No F038 requirement | Dead overhead; P-03. Remove after F038 regression. |
| `AskBar.kt` `companion` parameter/branches | Default false; `PetOverlay` constructs without it (`PetOverlay.kt:1837`) | No F044 requirement | Dead branch; U-01. |
| `OverlayViews.kt` `kind == "companion"` bubble branch | Only if native `PetBubble` emits `kind: "companion"`; no Dart producer found | No F044 requirement | Dead branch; U-01. |
| `pet_companion_room` / `pet_wheel_room` Android strings | Only dead menu/ask paths | No current requirement | P3 resource noise; U-03. |
| `SpeechVoicePlugin.kt:26-27` companion path comment | Comment only | No | P3 stale documentation; T-01. |
| `companion_*.arb` / `tavern_*.arb` l10n parts | Some companion keys active in F040/Hive; many likely unused | Some active | Do not bulk-delete; inventory and prune in Phase 4E; N-01. |
| `tooling/companion/__pycache__` | Ignored local artifact | No | P3 hygiene; not tracked; N-03. |
| `docs/architecture.md`, `docs/PROJECT_TREE.md`, README stale references | Documentation | No | P3 documentation drift; N-02. |
| `runtime/bridge` `pdfjs-dist`/receipt-sheet | F060 bridge packaging; no source import found | F060 build chain | P3; defer to F060 review; V-02. |

## 12. Prioritized issue list

### P0

None confirmed. No crash, data-corruption, or security regression was proven by static inspection or CI in this audit.

### P1

1. **B-01 / D-01 — Release signing fail-open.** A release build without `key.properties` is debug-signed; this can break upgrades and distribution.
2. **B-02 — Release APK workflow not clean-room reproducible.** Self-hosted runner assumptions, no Gradle/Flutter/JDK setup, and no tracked `gradlew`.
3. **B-06 — In-app updates and release tooling still target the upstream DSH Go repository and legacy feed.**
4. **P-01 — `calendar_list` permission has no request path and its error points to removed UI.**
5. **P-02 — Residual companion-session channel can whitelist sessions and bypass the F038 master switch (latent; no current Dart caller).**

### P2

1. **B-03** — README `--no-companion` command fails.
2. **B-04** — SDK/NDK/Flutter versions not pinned in release path.
3. **B-05** — Product label/application ID still legacy `DSH Go`; requires separate migration.
4. **B-07** — 16 KB page-size native ELF/APK alignment is unchecked.
5. **S-01** — Native auto-start can start the local engine before Flutter onboarding/host selection.
6. **S-02** — Foreground-service/background-start behavior is device/OS dependent and unverified.
7. **P-03** — Dead companion screen sampler allocated on every accessibility connection.
8. **P-04** — F038 real-device behavior unverified.
9. **U-01** — Dead companion AskBar/OverlayViews branches.
10. **U-02** — Remote-only pet process retention is best-effort and needs device testing.
11. **V-01** — Retained companion runtime patches require an explicit future F060 scope decision.
12. **D-03** — Orphan companion data remains on devices with no migration/cleanup path.

### P3

- T-01, T-02, T-03 (F040 stale comment, native test gap, targetSdk package-visibility TODO).
- U-03 (dead pet strings).
- V-02 (unused-by-source bridge PDF dependency).
- N-01/N-02/N-03 (l10n, docs, ignored pycache).
- D-02 (wall-clock versionCode edge).
- Stale comments in `app/lib/speech`, `app/lib/ui/modes`, `app/lib/ui/onboarding`, `app/lib/features`, `app/lib/plugins/native` etc.; inventory in Phase 4E.

## 13. Proposed Phase 4B–4E implementation sequence

### Phase 4B — Build and release safety (highest priority)

1. Make release signing fail closed when the complete release key is absent; keep debug fallback only for debug.
2. Make the release APK path reproducible: track a Gradle wrapper or install/pin Flutter, JDK, Gradle, Android SDK, and NDK explicitly; document the runner.
3. Add a non-publishing release smoke check and remove `--no-companion` from both READMEs.
4. Pin/document SDK/NDK/Flutter versions; do not change application ID or app label in this phase.
5. Introduce a configurable Lite update/release repository and feed, update the app update config, release scripts/manifests/tests/README, and verify URLs with a dry run before publishing.
6. Add 16 KB page-size/ELF alignment checks and a device/emulator verification target.

### Phase 4C — F038 permission and residual-bypass cleanup

1. Add a discoverable `READ_CALENDAR` permission flow or remove `calendar_list` from the advertised tool set; replace the removed-UI error message.
2. Remove or explicitly gate `setCompanionSessions`, `CompanionEngineSessions`, `CompanionDomain`-only branches, and the `companion()` bypass.
3. Remove the dead `CompanionScreenSampler` instantiation after F038 regression tests.
4. Run real-device accessibility/Shizuku/ADB/OCR/approval matrix and verify normal master-switch behavior.

### Phase 4D — F040/F044 lifecycle and dead-code cleanup

1. Add focused F040 native TTS/queue/audio-focus tests; test real TTS engines and speech recognition.
2. Remove dead companion `AskBar`/`OverlayViews` branches and dead pet strings with F044 regression tests.
3. Validate remote-only pet, foreground service, screen-off, recents-swipe, and battery-restriction behavior.
4. Keep the pixel pet lightweight; do not reintroduce Live2D.

### Phase 4E — Data/upgrade and residual cleanup

1. Decide and implement the old companion-data policy (leave, delete, or export) with a tested one-time migration.
2. Inventory and prune unused companion/tavern/forum l10n parts and stale docs/comments; preserve F040/Hive keys.
3. Remove orphan iOS license/tooling artifacts only after legal/resource checks.
4. Review F060 `runtime/patches/companion` and `pdfjs-dist` only with explicit F060 scope and runtime/pin verification.

## 14. Explicitly unverified items

The following were **not** executed or proven:

- Actual APK build, release APK build, signed release artifact, or `release-apk.yml` execution.
- Update/release feed identity and URL generation against the Lite repository (B-06); no update check or release dry run was executed.
- 16 KB page-size ELF/APK alignment and Android 15+ native startup (B-07).
- Local Flutter/Dart/Java/Gradle/Android SDK/ADB execution (toolchain absent).
- Any physical Android device test.
- Accessibility service behavior, overlay geometry, Shizuku permission/binder, self-ADB pairing, ML Kit OCR, or vendor background policies.
- Android `TextToSpeech` engine availability, audio focus, TTS queue/flush/detach, speech recognition, or microphone permission UX.
- Floating pet permission, overlay lifecycle, tap-to-open chat, process death, or remote-only service retention.
- Android 8/10/12/14/15 foreground-service and background-start restrictions.
- Upgrade from a previously installed release APK, signing continuity, or data migration on a real device.
- Old companion SQLite/SharedPreferences data presence or deletion.
- F060 patch application, runtime build, engine startup, tool execution, or release binary verification; only the checked-in patch/lock metadata and CI results were inspected.
- Real network behavior of the four historical Runtime tests; their failure is observed but their environment cause was not changed or fixed in Phase 4A.
- Any secret, keystore, API key, conversation content, or user data (none was accessed).

## 15. Phase 4B resolution status

Phase 4B work is on `fix/phase4b-release-integrity`, stacked on this audit report. The detailed implementation evidence and outstanding release blockers are in `docs/PHASE4_ANDROID_RELEASE_INTEGRITY.md`.

| Audit finding | Status after Phase 4B | Evidence / remaining limit |
|---|---|---|
| B-01 / D-01 — release signing fallback | **Resolved in source; real Gradle not run locally** | Release signing config is only created for a complete key; a release task graph without one fails with a clear error; debug still works. Static tests and a CI Gradle fail-closed script were added. |
| B-02 — clean-room release APK | **Partially resolved; still blocked** | Toolchain versions are explicit in `tooling/release-toolchain.json`; CI/release verify them; release workflow now sets JDK/Flutter/Gradle explicitly. Gradle wrapper is still not tracked and no APK was built in this environment. |
| B-03 — invalid `--no-companion` instruction | **Resolved** | Removed from READMEs and related docs; `build-apk.sh --help` no longer prints shell code; regression test added. |
| B-04 — unpinned SDK/NDK | **Partially resolved** | Platform 36, Build-Tools 36.0.0, NDK 28.2.13676358, CMake 3.22.1 and the rest are explicit in the toolchain config, README, and release verification. `setup-toolchain.sh` still derives defaults from Flutter. |
| B-05 — legacy app label/application ID | **Unresolved (deferred)** | Application ID must remain for data/upgrade compatibility; the user-facing label is still `DSH Go`. |
| B-06 — upstream update/release identity and legacy feed | **Resolved in source; release availability unverified** | One Lite config now feeds generated Dart constants, release assets, publisher, tests, and docs. The Lite repo exists publicly, but `gh release list` returned no releases at audit time; no verified Lite feed exists. The old `dl.chimneys.ai` default was disabled. Automatic replacement remains disabled pending signing verification. |
| B-07 — 16 KB page-size alignment | **Checker implemented; actual result blocked** | Pure-Python ELF PT_LOAD and ZIP alignment checks, optional Android `zipalign -P 16`, release-asset integration, and synthetic tests are present. No APK, runtime bundle, `readelf`, or `zipalign` existed locally, so no shipped binary or APK was actually verified. |
| P-01 — calendar permission dead end | **Unresolved** | F038 calendar permission acquisition and stale message remain for Phase 4C. |
| P-02 — residual companion-session bypass | **Unresolved** | The channel/whitelist bypass remains for Phase 4C; no protected F038 behavior was changed here. |
| P-03 / U-01 / T-01 / U-03 | **Unresolved** | Residual dead companion paths and stale comments/strings remain for later feature cleanup. |
| V-01 — retained F060 companion patches | **Retained; strengthened rationale** | The 20 patches remain protected. F038 phone-skill drafting calls `state.llm.prepareCompanionAuxiliaryCall`, which is supplied by `companion/dsh-llm.diff`; do not remove the chain as “dead companion code” without replacing that API and regenerating pins. |
| V-02 — bridge PDF dependency | **Unresolved** | Remains part of F060 packaging; separate dependency review required. |

No application permission, protected feature code, F060 patch content/order/pin, F062 legal notice, or F053 day-state behavior was modified by Phase 4B. No physical-device verification was possible.

## 16. Phase 4C resolution status

Phase 4C work is on `fix/phase4c-android-core-integrity` (PR #5), based on `main` @ `50913b613`.

| Audit finding | Status after Phase 4C | Evidence / remaining limit |
|---|---|---|
| P-01 — `calendar_list` permission dead end | **Resolved in source; device unverified** | `CalendarPermission` + foreground `PhonePlugin` request flow; `CalendarRead` returns explicit permission/provider errors and checks revocation. Tests cover granted, not-requested, denied, permanent denial, revocation, provider unavailable, and background/request-failure paths. No device permission-dialog test. |
| P-02 — residual companion-session bypass | **Resolved in source** | `CompanionEngineSessions`, `setCompanionSessions`, companion admission/call/cleanup methods, and `CompanionDomain` removed. `PhoneControl.createSessionCore` now authorizes only through the normal master switch; JVM tests cover already-admitted/stale sessions and revoked accessibility. |
| P-03 — companion sampler | **Unresolved** | Confirmed dead; retained because removal touches shared `ScreenShooter`/OCR and needs F038 regression. |
| U-01 — dead F044 companion branches | **Unresolved** | Retained for focused F044 cleanup; no phone-control authorization depends on them. |
| V-01 — companion F060 patches | **Retained; live F038 dependency** | 20 companion patches, series, pins, target sets, and locks unchanged; F038 phone-skill drafting still requires the companion LLM API. |
| T-01/U-03 and other l10n/comment residue | **Unresolved** | Not bulk-deleted; active/historical keys retained. |
| B-05 app label and release gates | **Unresolved** | App label remains `DSH Go`; production signing, APK build, and 16 KB verification remain separate release blockers. |

No application permission, application ID, release identity, runtime patch/pin/lock, F062 legal notice, or F053 behavior was changed by Phase 4C. No physical-device validation was performed.

## 17. Phase 4D resolution status

Phase 4D work is on `audit/phase4d-device-validation` (PR #6), based on the Phase 4C merge commit `2f66e2ad7`.

| Audit finding | Status after Phase 4D | Evidence / remaining limit |
|---|---|---|
| P-03 — companion sampler | **Resolved in source** | `CompanionScreenSampler`, `CompanionScreenChange`, the accessibility-service sampler wiring, and the sampler-only image-export helper were removed. The shared capture grid moved to neutral `ScreenGrid` and remains used by `ScreenShooter`. |
| U-01 — dead F044 companion branches | **Resolved in source for AskBar/OverlayViews branches** | Removed the `AskBarView` companion flag/branches and the `OverlayViews` companion bubble branch. Normal F044 code remains. Device layout validation is outstanding. |
| AskBar conversation/log pane | **Retained** | No production producer was found, but it is part of the shared AskBar layout and keyboard-height path; removal needs F044 layout/device regression. |
| `ScreenFormat.formatCompanion` / `companionElementTexts` | **Retained** | No production sampler caller remains; retained to avoid broadening into shared formatter/test cleanup. |
| F060 companion patches | **Protected and unchanged** | `git diff 2f66e2ad7..HEAD -- runtime/` is empty; local patch tests passed. |
| Physical-device validation | **Not run / blocked** | No Flutter/Android/Java/Gradle/ADB toolchain and no Phase 4D APK; installed app snapshot is not a Phase 4D build. |

No F038 authorization, F040 speech, F044 active overlay, F060 runtime patch, or F062 legal notice was intentionally changed by Phase 4D. Release signing, APK build, and 16 KB device verification remain separate blockers.
