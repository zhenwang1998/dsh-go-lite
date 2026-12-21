# Phase 4C — Android Core Integrity

Date: 2026-12-22 (Asia/Shanghai)  
Repository: `zhenwang1998/dsh-go-lite`  
Branch: `fix/phase4c-android-core-integrity`  
Actual base: `main` @ `50913b613f46c81529a90c86c85636577d6f40c6`

This phase implements the P-01 calendar permission flow and the P-02 F038 authorization fix from the Phase 4A audit. It does not approve a release: production signing, an actual APK, 16 KB alignment, and physical-device verification remain separate gates.

## 1. Actual Git baseline and branch

- `origin/main`: `50913b613f46c81529a90c86c85636577d6f40c6` (PR #4 merged).
- Phase 4A report commit `c047c7132` and Phase 4B commits are ancestors of `main`.
- Feature branch: `fix/phase4c-android-core-integrity`.
- Implementation commit: `8bc955d49b12a5e2448984cedee6ef4813814424`.
- Pull request: [#5](https://github.com/zhenwang1998/dsh-go-lite/pull/5).
- No direct push to `main`, no force-push, no merge.

## 2. P-01 — Calendar permission acquisition

### Implementation

- `CalendarPermission.kt` defines `READ_CALENDAR` as the only calendar permission, records whether the app has requested it, and classifies the actual state as `granted`, `notRequested`, `denied`, `permanentlyDenied`, or `foregroundRequired`.
- `PhonePlugin` implements `RequestPermissionsResultListener` and exposes `calendarPermissionStatus` / `requestCalendarPermission` on `dsh/phone`.
- A `calendar_list` call that requires permission invokes a foreground-only requester registered by `PhonePlugin`. If no resumed Activity is attached, no request is attempted and the tool returns a foreground-required/actionable error; it never silently treats the permission request as successful.
- The request is made with `Activity.requestPermissions(arrayOf(READ_CALENDAR), ...)` from the attached Activity. `WRITE_CALENDAR` is not requested.
- A permission callback completes the pending request and recomputes the state. Permanent denial is checked before re-prompting; the tool directs the user to Android app permissions instead of repeatedly asking.
- `CalendarRead.kt` checks the permission on every read, so revocation after an earlier successful read is handled by the next call. It separates permission errors, provider-unavailable/illegal-range errors, and successful results through the `CalendarSource` boundary.
- The removed companion instruction “小屋 → 系统数字助理” is no longer present. The current error points to the existing `设置 → 手机操控` page and Android app permissions.
- No `READ_CALENDAR` runtime request is issued from a background tool thread; background requests return `foregroundRequired`.

### Tests

`CalendarReadTest.kt` covers:

1. Permission already granted and event serialization.
2. Permission not requested and denied/permanent-denial state transitions.
3. Permission revoked after a successful read.
4. Provider unavailable.
5. Provider security exception and illegal range.
6. Request reported as started vs. background/request-failure path.
7. Agent-visible permission errors are non-empty and never contain an “events” success field.
8. No stale deleted-UI guidance.

No physical-device calendar test was performed. Provider behavior on a real device, OEM calendar providers, and runtime permission dialog behavior remain unverified.

## 3. P-02 — F038 master-switch authorization

### Change

- Removed `CompanionEngineSessions.kt`.
- Removed the `setCompanionSessions` method-channel entry point.
- Removed `companionPhoneCall`, `endCompanionPhoneRun`, `closeCompanionDisplays`, `companionAdmission`, and `CompanionEngineSessions` use from `PhoneControl`.
- Removed `PhoneTaskSessions.CompanionDomain` and all companion-domain admission/parking branches.
- `createSessionCore` now builds one authorization environment: `enabled()` is only the normal `PhoneControl.isEnabled()`, and the trace gate uses the same live master switch.
- `PhoneCore` remains the shared authorization layer for tool execution; it checks `env.enabled()` before executing phone tools and again on the admission/execution paths. Accessibility state and user-gate checks remain in the same layer.
- The internal debug-probe epoch/lock was renamed from companion terminology to probe terminology; no companion admission path remains.
- `PhoneTaskSessions` parked-display status still reports `source: "engine"` for API compatibility.

### Security regression tests

- `PhoneRuntimeCoreTest.revokedAccessibilityPermissionBlocksScreenReadsAndActions` revokes accessibility availability and verifies screen read and tap are refused through the real `PhoneCore`.
- `PhoneTaskSessionsTest.masterSwitchOffRefusesAnAlreadyAdmittedCallBeforeItRuns` verifies an already-admitted call cannot execute after the switch is turned off and new calls are refused.
- `PhoneTaskSessionsTest.staleAdmissionDoesNotSurviveMasterSwitchDisableAndReenable` verifies a stale admission is refused after disable/`stopAll`/re-enable and a new admission is required.
- Existing `PhoneAndroidShellTest` master-off tests cover the shell path; existing approval/denial/lock tests cover user-gate behavior.
- `tooling/test_phase4c_security.py` asserts the removed companion symbols are absent and that the calendar path has no deleted-UI text and no write permission.
- `PhoneTaskSessionsTest` and `PhoneRuntimeCoreTest` exercise the shared `PhoneCore`/session path, not an isolated helper.

## 4. F038 phone-control entry-point inventory

| Entry point | Authorization path |
|---|---|
| Agent MCP/tool call | `PhoneBridge`/`PhoneOperatorBridge` → `PhoneTaskSessions.admit` → `PhoneCore` → `PhoneEnv.enabled()`, locked state, user gate, a11y/permission checks. |
| `run`/`skill` plans | `PhoneCore` preparation and execution check `env.enabled()`, owner/task state, and the same gate. |
| Accessibility/OCR reads and taps | `PhoneCore` checks the master switch and `a11yState` before screen/action dispatch; `PhoneA11yService` continues normal service checks. |
| Shizuku/ADB shell | `PhonePlugin`/`PhoneAndroidShell` checks enabled state; tool-level `PhoneCore` gate still applies for agent calls. |
| Background tasks/parked screens | `PhoneTaskSessions` admission/parking no longer has a companion domain; tasks still need the normal master switch and owner/lifecycle checks. |
| Native method channels | `PhonePlugin` no longer exposes a companion-session whitelist. Session creation alone does not grant an action. |
| F044 pixel pet | Separate `dsh/pet_overlay` channel and overlay service; no phone-control authorization path was changed. |

## 5. Companion residual decisions

| Residual | Decision |
|---|---|
| `CompanionEngineSessions` / `setCompanionSessions` / `companionPhoneCall` / `endCompanionPhoneRun` / `CompanionDomain` | Removed; no remaining callers or security value. |
| `companionSessions` admission branch in `PhoneControl` | Removed. |
| F060 `runtime/patches/companion/` (20 patches), series, pins, target sets, locks | **Retained unchanged.** F038 phone-skill drafting still calls an API supplied by this chain; do not remove without an F060 replacement and pin regeneration. |
| F044 `AskBar` / `OverlayViews` dead companion branches | Confirmed dead but retained in this phase; they share F044 pixels UI and would need F044/flutter regression before removal. No phone-control authorization depends on them. |
| `CompanionScreenSampler` / `CompanionScreenChange` | Confirmed dead; retained in this phase because the shared `ScreenShooter`/OCR path needs F038 device regression. Plan Phase 4D. |
| Companion/tavern l10n and historical comments | Retained where keys are active or historical; not bulk-deleted. |

No broad rename or directory cleanup was performed.

## 6. Permission audit

- `READ_CALENDAR` remains declared and is now reachable through a foreground request flow. Only reading is requested.
- No `WRITE_CALENDAR` permission was added.
- Other permissions were not changed: accessibility/overlay/foreground-service/Shizuku/ADB/OCR/file/media/audio/location permissions remain as audited.
- No application ID, data path, signing configuration, release identity, runtime patch, pin, lock, or legal notice was changed.

## 7. Protected feature regression status

- **F038:** authorization path and calendar permission changed as above; existing accessibility/Shizuku/ADB/OCR/approval/task tests remain in the JVM suite. No new device validation.
- **F040:** speech/TTS registration and permissions were not changed; no new dependency on companion modules.
- **F044:** pixel pet channel/service/assets were not changed; companion dead branches were intentionally retained for later focused cleanup.
- **F060:** patch contents, order, series, pins, target sets, locks, and bridge compatibility were not changed. The companion patch chain remains protected and actively required.
- **F053:** access/conversation-day code was not changed.
- **F062:** license and third-party notices were not changed.

## 8. Tests and CI

Local checks in this phase:

- Python tooling tests: `194 passed, 1 skipped` (includes `test_phase4c_security.py`).
- F060 patch integrity: `python3 -I runtime/tests/test_patch_dsh.py` -> 40 tests passed, 1 skipped.
- Bridge package: `node --test runtime/tests/bridge-package.test.mjs` -> 1 passed.
- `check_docs_hygiene.py`: passed.
- The first PR #5 Android JVM run failed only the newly added accessibility test because its fixture still returned a driver after revocation; the fixture was fixed and the rerun passed.

CI run **50903583120** (PR #5, head `a9e279cb2`) completed **successfully**:

- Android JVM: success (including 5074 JVM tests and the signing fail-closed check).
- Flutter analyze, all Flutter shards (0-9), generated files/tooling/SDK/web, and Android startup policy: success.
- `Runtime and bridge` and `Dart packages`: skipped by the path filter because this phase changed no runtime/Dart package inputs.
- `CI OK`: success.

The previously documented four Runtime failures remain baseline failures; they were not observed or reclassified in this path-filtered run. No physical-device tests were executed; this is a source/unit/CI result only.

## 9. Remaining blockers

- Physical-device F038 calendar permission, a11y, Shizuku/ADB, OCR, tap/swipe/type, and task lifecycle validation.
- Production signing, release APK build, and 16 KB compatibility remain blocked by the separate release gates from Phase 4B.
- Dead F044 `AskBar`/`OverlayViews` companion branches and the companion sampler require later focused cleanup.
- F040/F044 device lifecycle validation remains outstanding.
- The four historical Runtime test failures remain open baseline failures.
- This phase does **not** make the product release-ready.

## 10. Device tests performed

None. All tests described here are source/unit/static checks or CI compilation/tests. No Android device or emulator was available for actual permission dialog, provider access, accessibility, Shizuku/ADB, or overlay validation.

## 11. Final review — 2026-12-22

### 11.1 Git and CI verification

- `origin/main`: `50913b613f46c81529a90c86c85636577d6f40c6` (unchanged).
- PR #5 head reviewed: `f935fb13facc90731502f7abbec201d17ef4949b`.
- PR #5 is open and mergeable; it was **not merged** by this review.
- New commits were pushed after the earlier reported final commit `60059dfd`:
  - `ad5abc6fd` — serialize the calendar permission request guard.
  - `6aad6776e` — clear the pending calendar request under the same guard.
  - `e037f5256` — make the re-enable regression test mirror production `clearStop`.
  - `f935fb13f` — gate diagnostic screen reads behind the master switch.
- The final code CI run for `f935fb13f` is **50907856297** and completed **successfully**:
  - Android JVM: success.
  - Flutter analyze and all Flutter shards: success.
  - Android startup policy, generated files/tooling/SDK/web: success.
  - `Runtime and bridge` and `Dart packages`: skipped by path filter (no runtime/Dart package inputs changed); not counted as passed.
  - `CI OK`: success.
- A documentation-only commit for this section follows the code review; its CI result is reported in the PR checks and in the final review response. It changes no production code.

### 11.2 Authorization review

The shared production path is:

`PhoneBridge` / `PhoneOperatorBridge` → `PhoneTaskSessions` admission → `PhoneCore` (`rejection` checks `env.enabled()`, execution checks owner/lock/approval/a11y) → driver or shell action.

Reviewed entry points:

- **Agent tool execution**: `PhoneControl` server/bridge routes every non-diagnostic tool through `sessions.run`/`nativeToolWork`; `PhoneCore` applies the live master switch.
- **PhoneRuntimeCore**: `PhoneCore.rejection` refuses when `env.enabled()` is false; tests exercise already-admitted and stale calls.
- **Accessibility actions / OCR / click / swipe / text**: only `PhoneCore` invokes the accessibility driver; `MainScreenDriver` actions remain behind the core gate.
- **Shizuku / ADB execution**: agent shell calls go through `PhoneCore`/`PhoneShellExecutor`; pairing/setup methods are setup flows, not task execution.
- **Background execution**: `PhoneTaskSessions` still enforces owner, stop, and task epoch checks; no companion domain remains.
- **Diagnostic screen reads**: two production diagnostic paths were found that bypassed the master switch and were fixed in `f935fb13f`:
  - `PhoneControl.testScreen` now checks `isEnabled()` and `isLocked()` before reading the accessibility screen.
  - `PhoneControl.startTraceSelfCheck` now checks `isEnabled()` in addition to its existing lock check.
  - `collectNavigationMaterial` already checked `enabled()`/`isLocked()`; `PhoneSelfCheck` already maps disabled/locked to refused reasons.
- **Debug-only probe**: `PhoneProbeRun` goes through `PhoneTaskSessions.nativeToolWork` and `PhoneCore`; the separate `A11yProbe` direct gesture/debug commands require a debuggable build and `android.permission.DUMP` and are not a normal production phone-control entry point. They remain debug-only.

No remaining normal production path was found that executes a phone-control action without the current master switch. The diagnostic fixes are included in the final code CI above.

### 11.3 Master-switch invalidation

`PhoneControl.setEnabled(false)` calls `PhoneTaskSessions.stopAll("手机操控已关闭")`. `stopAll` increments the session registry `epoch` and stops active task scopes before callbacks. Every `Admission` captures that epoch; `PhoneTaskSessions.live(admission)` requires `admission.epoch == epoch` and the exact task identity. `setEnabled(true)` calls `tasks.clearStop()` but does not reset the session epoch, so an old admission remains invalid.

The regression test now performs the production-equivalent sequence:

1. admit an action;
2. disable the master switch;
3. `stopAll`;
4. re-enable;
5. `legacy.clearStop()` (as `setEnabled(true)` does);
6. attempt the old admission.

The old admission is refused and a new admission is required. The Flutter `PhoneController` also serializes toggles through its `toggling` state and awaits the native result. No old admission becomes valid merely because the switch is re-enabled. No additional generation field was needed.

### 11.4 Calendar permission concurrency and lifecycle

- `PhonePlugin` uses `calendarPermissionLock` to make the check-and-set of `calendarPermissionInFlight`/the pending `MethodChannel.Result` atomic. Concurrent requests cannot start two dialogs; a second caller receives `requesting`.
- A single pending `MethodChannel.Result` is associated with the fixed `CALENDAR_PERMISSION_REQUEST` code. `onRequestPermissionsResult` completes only that pending request.
- `onDetachedFromActivity` / `onDetachedFromEngine` clear the pending request and complete it with a foreground-required/background status, so Activity teardown does not leave the channel future unresolved.
- Background or non-resumed Activity requests return `foregroundRequired`; they do not silently report success.
- Every calendar read checks `CalendarPermission.granted(context)` through the source boundary, so revocation after an earlier grant is detected before the read.
- Permanent denial is checked before re-prompting; the tool returns an actionable Android-app-permissions message instead of looping.
- No `WRITE_CALENDAR` permission or calendar write capability was added.
- Focused tests cover granted, not-requested, denied, permanently denied, revoked, provider unavailable, provider errors, and foreground/background request paths. No multi-thread JVM test for the Android Activity request exists; the guard is covered by code review and the static security test.

### 11.5 Companion bypass and F044

Production search found no `setCompanionSessions`, `CompanionEngineSessions`, `companionPhoneCall`, `endCompanionPhoneRun`, `companionAdmission`, or `CompanionDomain` symbols, and no equivalent session-whitelist channel. Remaining `companion` references are historical comments, the protected companion patch chain, retained dead sampler/UI branches, and the retained `companion:` prompt-session formatting. None grants phone-control authorization.

F044 pixel-pet production files were not changed by this PR. `AskBar`/`OverlayViews` dead companion branches remain retained; no phone-control action depends on them. The normal F044 pet channel/service path remains intact.

### 11.6 F060 integrity

`git diff 50913b613..f935fb13f -- runtime/` is empty. The companion patch directory, patch series, pins, target sets, runtime locks, and bridge patch application inputs are unchanged. Local checks before this review:

- `python3 -I runtime/tests/test_patch_dsh.py`: 40 passed, 1 skipped.
- `node --test runtime/tests/bridge-package.test.mjs`: 1 passed.

CI's `Runtime and bridge` job was skipped by path filter for this PR, so it is not claimed as passed. No F060 behavior was weakened.

### 11.7 Remaining limitations

- No physical-device or emulator validation: runtime permission dialog, OEM calendar providers, accessibility, Shizuku/ADB, OCR, tap/swipe/type, background execution, and F044/F040 lifecycle remain unverified on a device.
- Dead F044 companion UI branches and the companion sampler remain for a later focused cleanup (Phase 4D).
- The four historical Runtime baseline failures remain; they were not exercised by this path-filtered PR run.
- Release signing, an actual APK, and 16 KB verification remain separate Phase 4B release blockers.

### 11.8 Merge recommendation

**READY TO MERGE** for the code-level Phase 4C scope, based on the final code CI run `50907856297` and the review above. Physical-device validation remains outstanding and release readiness is not claimed. The PR was not merged by this review.
