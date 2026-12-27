# Phase 4D — Android Device Validation and Residual Companion Cleanup

Date: 2026-12-22 (Asia/Shanghai)  
Repository: `zhenwang1998/dsh-go-lite`  
Branch: `audit/phase4d-device-validation`  
Base: `main` @ `2f66e2ad778874e2986de40b6d138327bf890b5b`  
Phase 4D implementation head at review: `600b9dda554778a2bc815a74d736063f948c3349`  
Pull request: [#6](https://github.com/zhenwang1998/dsh-go-lite/pull/6)

## 1. Phase 4C merge

Phase 4C PR [#5](https://github.com/zhenwang1998/dsh-go-lite/pull/5) was verified and squash-merged:

- PR head: `179eb613e6f91b941fe7ac4bf85f93b4905a8063`
- Merge commit: `2f66e2ad778874e2986de40b6d138327bf890b5b`
- Final `origin/main` after merge: `2f66e2ad778874e2986de40b6d138327bf890b5b`
- PR #5 state: `MERGED`
- Merge was performed only after the live PR was open, mergeable, its head matched the reviewed commit, all required checks were successful, and no blocking review comments were present.
- The Phase 4C files and tests were verified present in the merged tree before Phase 4D began.

## 2. Environment and device details

### Available host/device

- Host kernel: `Linux localhost 5.10.236-android12-9-2755199-abS9080ZCSBGZK7 #1 SMP PREEMPT Tue Nov 24 03:43:43 UTC 2026 aarch64`
- Device snapshot from the installed app's local diagnostics (`/root/.dsh/dsh-app/diagnostics.md`, generated 2026-12-21 15:12:24): Samsung `SM-S9080`, Android 16 (SDK 36), ABI `arm64-v8a`, 720×1466 display.
- Installed app in that snapshot: `2.2.0+12202012` (not a Phase 4D build).
- Phone-control switch in that snapshot: `false`; the accessibility service was connected. Phone control was not enabled for this review.
- The host is a physical Android device, not an emulator, but it was not available for installing or exercising a Phase 4D build.

### Toolchain availability

Checked on 2026-12-22 with `command -v`:

| Tool | Result |
|---|---|
| Flutter | MISSING |
| Dart | MISSING |
| Java / javac | MISSING |
| Gradle | MISSING |
| Android SDK / sdkmanager / avdmanager | MISSING |
| adb / emulator | MISSING |
| aapt / aapt2 / apksigner / zipalign | MISSING |

Consequences:

- No APK was built.
- No new build could be installed on the device.
- No 16 KB alignment, signing, or runtime validation was performed.
- `mcp__phone__android_shell` could not be used to inspect device properties because the installed app's phone-control switch was off; it returned the expected disabled error.
- The installed app version and diagnostics are environment evidence only, not Phase 4D validation evidence.

## 3. Exact commands executed

Repository and Phase 4C merge:

```text
git fetch origin --prune
gh pr view 5 --json state,headRefOid,baseRefName,mergeable,mergeStateStatus,reviewDecision,isDraft,url,statusCheckRollup
gh pr view 5 --json commits
gh pr merge 5 --squash --match-head-commit 179eb613e6f91b941fe7ac4bf85f93b4905a8063
git fetch origin --prune
git rev-parse origin/main
git switch -c audit/phase4d-device-validation origin/main
```

Environment and validation checks:

```text
uname -a
command -v flutter dart adb emulator avdmanager sdkmanager java javac gradle aapt aapt2 apksigner zipalign
getprop ro.build.version.release
mcp__phone__android_shell "getprop ..."   # refused: phone control is off
```

Local automated checks:

```text
python3 tooling/test_phase4d_cleanup.py
python3 tooling/test_phase4c_security.py
python3 -m unittest discover -s tooling -p 'test_*.py'
python3 -I runtime/tests/test_patch_dsh.py
node --test runtime/tests/bridge-package.test.mjs
python3 tooling/check_docs_hygiene.py
git diff --check
git diff --stat 2f66e2ad7..HEAD -- runtime/
```

No APK/Gradle/Flutter command was available to run.

## 4. Test matrix and results

| Check | Result | Evidence |
|---|---|---|
| Python tooling suite | PASSED | `199 passed, 1 skipped` |
| Phase 4C security regression tests | PASSED | `4 passed` |
| Phase 4D cleanup guards | PASSED | `4 passed` |
| F060 patch integrity | PASSED | `40 passed, 1 skipped` |
| Bridge package | PASSED | `1 passed` |
| Documentation hygiene | PASSED | `check_docs_hygiene: OK` |
| Android JVM | PASSED | PR #6 CI run `50914168291` |
| Flutter analyze / Flutter shards | PASSED | PR #6 CI run `50914168291` |
| Android startup policy | PASSED | PR #6 CI run `50914168291` |
| Generated files/tooling | PASSED | PR #6 CI run `50914168291` |
| APK build | BLOCKED | Flutter/Android/Java/Gradle toolchain missing |
| APK 16 KB alignment / signing | BLOCKED | No APK and no signing secrets |
| Physical-device F038/F040/F044/calendar tests | NOT RUN | No installable Phase 4D build; phone control off |

Path-filtered CI jobs that are skipped will be reported as SKIPPED, not passed.

## 5. F038 device-validation checklist

Status: **BLOCKED** — no Phase 4D APK could be built or installed. The following checklist is the manual matrix for a device run. None of these items is claimed as passed.

1. Master switch OFF rejects a screen read.
2. Master switch OFF rejects tap/swipe/type actions.
3. Master switch OFF rejects diagnostic screen reads (`testScreen`, trace self-check, navigation material).
4. An already-admitted session cannot execute after the switch is disabled.
5. Disabling and re-enabling does not revive the old admission.
6. A new admission succeeds when the switch, accessibility, lock, and approval state are valid.
7. Missing accessibility permission produces actionable guidance.
8. Revoking accessibility permission blocks subsequent operations.
9. Allow-once / deny / approval behavior remains correct.
10. Lock and ownership checks remain effective.
11. Screen capture and OCR produce correct, masked results.
12. Tap, swipe, and text input work.
13. Missing or revoked Shizuku/ADB authorization fails safely.
14. Background execution, task stop, and cleanup remain correct.

The code path for these checks remains the shared `PhoneCore`/`PhoneTaskSessions` authorization path. Phase 4D did not add an alternate admission or authorization path.

## 6. Calendar permission device-validation checklist

Status: **BLOCKED** — no installable build. Static Phase 4C coverage remains in the base; no new calendar permission was added.

- First request.
- Granted.
- Denied.
- Permanently denied (no prompt loop).
- Revoked after grant (rechecked before every read).
- Concurrent requests (one dialog).
- Activity detached/destroyed during request (pending channel result completes).
- Background/non-resumed request (clear actionable error).
- Provider unavailable.
- Invalid date range.
- Only `READ_CALENDAR`; no `WRITE_CALENDAR`.

## 7. F044 overlay/pixel-pet device-validation checklist

Status: **BLOCKED** — no installable build. Normal F044 code remains; only dead companion branches were removed.

- Overlay permission granted/denied.
- Show/hide and repeated show/hide.
- Pixel-pet animation and basic interactions.
- Clicking the pet opens the DSH conversation.
- Activity recreation.
- Background/foreground transitions.
- Service cleanup after termination.
- No unintended persistent rendering or resource leaks.
- Normal AskBar layout, keyboard handling, voice input, and send flow.

## 8. F040 speech device-validation checklist

Status: **BLOCKED** — no installable build. F040 production code was not changed.

- Microphone permission.
- Speech input and recognition failure handling.
- TTS initialization and playback.
- Lifecycle transitions.
- Missing/unsupported speech service behavior.

## 9. Manifest and packaging audit

Static inspection only; no new permission was introduced.

- Application ID: `io.github.zhenwang1998.dsh_app` (`app/android/app/build.gradle.kts`).
- `READ_CALENDAR` remains declared; `WRITE_CALENDAR` is not present.
- Existing permissions and service declarations were not changed by Phase 4D.
- Accessibility service, overlay service, foreground services, exported components, and their declared permissions were not changed.
- No application ID, signing configuration, update-feed identity, or release identity was changed.
- No APK was built, so native alignment, 16 KB compatibility, signing, and installed-package inspection are **BLOCKED**.

## 10. Residual companion cleanup inventory

### Removed

- `CompanionScreenSampler.kt` — dead sampler with no production caller; it was constructed on every accessibility connect.
- `CompanionScreenChange.kt` and `CompanionScreenChangeTest.kt` — the stateful companion change trigger had no production caller after sampler removal.
- `PhoneA11yService` sampler fields/methods and touch-activity tracking (`companionScreens`, `companionActivityAt`, `companionScreenSample`, `companionScreenFinish`, `companionForegroundPackage`, `companionScreenCurrent`).
- `companionScreenImage` and its test-only use.
- `AskBarView` `companion` constructor flag and companion-only styling, hint, padding, typing, and input-state branches.
- `OverlayViews` companion bubble state (`showsCompanionLine`, `companion`, `COMPANION_LINES`) and the `kind == "companion"` branch.
- The obsolete `ImageReadSourcesTest` image-export test method that depended on the removed sampler helper.

### Retained and why

| Retained code | Reason |
|---|---|
| `ScreenShooter` and its image/OCR safety path | Shared F038 screen capture; the grid helper was extracted to neutral `ScreenGrid` and remains used. |
| `PhoneA11yService` main driver, overlay, accessibility event handling | Active F038 integration. |
| `PetOverlay`, `PetOverlayService`, `PetOverlayPlugin`, `PetView`, `AskBar`, `OverlayViews` | Active F044 overlay/pixel-pet functionality; only verified dead companion branches were removed. |
| `AskBar` conversation/log pane (`setRecent`, `herLine`, `userLine`, scroll/log sizing) | It remains in the shared AskBar layout and keyboard-height path; no production producer was found, but removal needs F044 layout/device regression. |
| `ScreenFormat.formatCompanion` and `FormattedScreen.companionElementTexts` | Retained in the shared formatter to avoid broadening this phase into formatting/test cleanup; no production sampler caller remains. |
| `pet_companion_*` strings | Retained localization; not bulk-deleted in this phase. |
| `runtime/patches/companion/` and all F060 metadata | Strictly protected and unchanged. |

## 11. F038 / F040 / F044 / F060 / F062 integrity

- **F038:** No new authorization/session path was added. The Phase 4C master-switch and epoch-invalidation changes remain in the base. Phase 4D removed only the dead companion sampler and extracted a shared grid helper from `ScreenShooter`; accessibility, OCR, input, and agent tool execution remain through the shared path. CI results are recorded in section 12.
- **F040:** No production speech changes.
- **F044:** No overlay service, permission, pet channel, or normal animation code was removed. Companion-only AskBar/Bubble branches were removed; normal F044 paths remain. No device validation.
- **F060:** `git diff 2f66e2ad7..HEAD -- runtime/` is empty. Companion patches, series, pins, target sets, runtime locks, and bridge application inputs are unchanged. Local patch and bridge tests passed; CI's path-filtered Runtime job is not counted as passed.
- **F062:** No license, copyright, attribution, or third-party notice files were changed.

## 12. CI results

Final CI for the reviewed Phase 4D head `c9d57d5a3e2b84cb0693519e3ac05ef36de911ca` was run **50914168291** and completed **successfully**:

- **PASSED:** Android JVM; Flutter analyze; Flutter shards 0–9; Android startup policy; generated files/tooling/SDK/web; `CI OK`.
- **SKIPPED by path filter, not passed:** `Runtime and bridge`; `Dart packages`.
- **FAILED:** none.

An earlier run `50912958808` for `e5caf42db` (same production code plus the initial Phase 4D documentation) also completed successfully.

## 13. Remaining risks and release blockers

- No Phase 4D APK, no physical-device installation, and no F038/F040/F044/calendar hardware validation.
- Flutter/Android/Java/Gradle/ADB toolchain is absent in this environment.
- No production signing, APK validation, signing continuity, or 16 KB device verification.
- F044 layout/keyboard behavior needs device regression after the dead-branch cleanup.
- `ScreenFormat.formatCompanion`, `AskBar` conversation pane, and companion localization strings remain as documented residual candidates.
- CI Runtime and bridge jobs may be skipped by path filter; they must not be represented as passed.

## 14. Final recommendation

**READY TO MERGE** for the code-level Phase 4D cleanup, based on successful final CI run `50914168291`. Physical-device validation remains outstanding and release readiness is not claimed. PR #6 is not merged by this review.
