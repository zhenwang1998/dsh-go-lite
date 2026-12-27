# Phase 4F — Android Build Infrastructure, Signing & Device Validation

Date: 2026-12-22 (Asia/Shanghai)  
Repository: `zhenwang1998/dsh-go-lite`  
Branch: `feat/phase4f-android-build-signing-device-validation`  
PR: [#8](https://github.com/zhenwang1998/dsh-go-lite/pull/8)

## 1. Phase 4E PR merge status

Phase 4E PR [#7](https://github.com/zhenwang1998/dsh-go-lite/pull/7) was verified and squash-merged:

- Reviewed head: `ac88285283fc3360f15e532b82d94821b3646037`
- CI: run `50931957771`, success
- Merge commit / new `origin/main`: `7294a9b36537cefacb78d8edd33c662220ce33fb`
- Merged at: `2026-12-22T00:53:29Z`
- PR state: `MERGED`
- Phase 4E files were verified present in the merged tree.

## 2. Phase 4F base SHA and branch

- Base SHA: `7294a9b36537cefacb78d8edd33c662220ce33fb`
- Branch: `feat/phase4f-android-build-signing-device-validation`
- PR: [#8](https://github.com/zhenwang1998/dsh-go-lite/pull/8)
- Implementation head at the successful validation build: `1455d960d81f0ad662a1a10d6225fc575c388c73`

## 3. Host architecture and operating system

The local execution host is an Android device, not a Linux build server:

- OS/kernel: Android 16, kernel `5.10.236-android12-9-2755199-abS9080ZCSBGZK7`
- Architecture: `aarch64` (ARM64)
- Memory: ~10 GiB total, ~2.6 GiB available
- Disk: ~225 GiB, ~81 GiB free
- Local Java/JDK: missing
- Local Flutter: missing from PATH; the previously downloaded x64 SDK is not natively runnable on ARM64
- Local Gradle, Android SDK Platform, Build Tools, NDK, CMake, ADB, emulator, aapt2, apksigner, zipalign, readelf: missing
- Connected physical devices/emulators: none; no ADB
- GitHub-hosted runners: available
- Self-hosted runners: `0` registered

The host is therefore not a supported native Android build environment.

## 4. Toolchain installation and versions

The pinned Phase 4B toolchain was preserved:

| Component | Version | Validation |
|---|---|---|
| Flutter | `3.47.7` | `flutter-action`; `check_release_toolchain.py` passed |
| JDK | `17` | Temurin 17; `check_release_toolchain.py` passed |
| Gradle | `9.3.1` | `gradle/actions/setup-gradle`; `check_release_toolchain.py` passed |
| Android SDK Platform | `36` | installed with `sdkmanager` |
| Build Tools | `36.0.0` | installed with `sdkmanager` |
| NDK | `28.2.13676358` | installed with `sdkmanager`; `ANDROID_NDK_HOME` set |
| CMake | `3.22.1` | installed with `sdkmanager` |

The hosted workflow installs Android command-line tools `13114758`, accepts licenses, installs the pinned SDK components, and verifies the toolchain with `python3 tooling/check_release_toolchain.py` before building.

## 5. Build environment strategy

The chosen strategy is **B. x64 Linux GitHub-hosted runner**:

- Runs on `ubuntu-24.04` x64.
- Uses officially supported Flutter/JDK/Gradle/Android SDK toolchains.
- Requires no emulation and no self-hosted runner.
- Keeps production signing secrets out of pull-request jobs.
- Builds a temporary-signed validation APK only.

The local ARM64 host and the absent self-hosted runners are not used for the build. No QEMU-based Flutter build was introduced.

## 6. ARM64/x64 compatibility findings

- Flutter's x64 toolchain is not natively executable on the ARM64 host.
- The x64 Flutter tool previously failed under QEMU; emulation is not an acceptable build strategy.
- A native ARM64 Android build environment was not available locally.
- The x64 GitHub-hosted runner is the least complex supported path for the pinned toolchain.
- No native ARM64 runner was available; the self-hosted runner list is empty.

## 7. Fresh-checkout reproducibility

The validation workflow starts from a fresh checkout of the PR head and performs the full install/build/verification sequence. Run `50948218352` completed successfully from a fresh checkout. The APK and evidence were uploaded as workflow artifacts; the APK was not committed.

## 8. Build commands

Workflow sequence:

```bash
python3 tooling/check_release_toolchain.py
cd app && flutter pub get --enforce-lockfile
bash runtime/build-runtime.sh arm64-v8a
tooling/build-apk.sh --keep-daemon --build-name 2.2.0
zipalign -P 16 -f 4 <apk> <aligned.apk>
apksigner sign --ks <temporary-validation.jks> \
  --ks-key-alias validation --out <signed.apk> <aligned.apk>
python3 tooling/check_native_alignment.py --zipalign --require-zipalign <apk>
apksigner verify --verbose --print-certs <apk>
sha256sum <apk>
```

The temporary validation keystore is generated per job, written under `RUNNER_TEMP`, and removed in an `always()` step. It is not a production key.

## 9. Debug APK build result

**NOT RUN.** The validation workflow builds a release-mode arm64 APK with temporary test signing. A debug APK is not treated as a release APK.

## 10. Release validation APK build result

**PASSED** on hosted x64 validation run `50951482552`:

- Variant: `arm64-v8a` release, temporarily test-signed
- APK path in artifact: `validation-output/app-arm64-release.apk`
- APK size: `276,029,951` bytes
- Build: `tooling/build-apk.sh --keep-daemon --build-name 2.2.0`
- Runtime build: `runtime/build-runtime.sh arm64-v8a`
- APK SHA-256: `e745beb92dce140f935ae7c09f99df630380930ecfc5fa8848f310ef5e28894a`

The validation APK is **not** production-signed and is not a public release.

## 11. Production signing status

**BLOCKED — production credentials are not available.**

- `app/android/key.properties` is absent.
- `gh secret list` returned no signing secrets.
- No production keystore is present locally or in the repository.
- The production release workflow uses the self-hosted label `dsh-go-release`; no self-hosted runner is registered.
- The validation workflow does not receive production secrets and never publishes a release.

Required repository-owner setup for production signing (values must never be committed):

- GitHub Actions secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.
- A self-hosted runner with the `dsh-go-release` label and the pinned toolchain.
- A production keystore whose certificate becomes the first official DSH Go Lite signing identity.

The existing fail-closed Gradle behavior remains unchanged: missing key fields fail with `Release signing is not configured`, and release builds never fall back to the debug signing key.

## 12. Signing continuity analysis

- `gh release list` returned no public releases.
- No existing public DSH Go Lite APK or signing certificate is available to verify.
- No prior Lite signing certificate can be compared with this validation certificate.
- Application ID remains `io.github.zhenwang1998.dsh_app`.
- A temporary validation certificate cannot establish production signing continuity.
- The project is **not yet establishing or continuing a production DSH Go Lite signing identity**; that requires the repository owner's production key and first official release.
- An upstream DSH Go signing key is not assumed reusable.

## 13. APK package and version information

From `aapt2 dump badging` of the validation artifact:

| Field | Value |
|---|---|
| Package | `io.github.zhenwang1998.dsh_app` |
| Version name | `2.2.0` |
| Version code | `12221027` (run `50951482552`) |
| Application label | `DSH Go Lite` |
| ABI | `arm64-v8a` |
| minSdk | 26 |
| targetSdk | 28 |
| compileSdk | 36 |
| Calendar permission | `READ_CALENDAR` only; no `WRITE_CALENDAR` |

## 14. APK signature verification

`apksigner verify --verbose --print-certs` on the validation artifact:

- Verifies: yes
- APK Signature Scheme v1: false
- APK Signature Scheme v2: true
- APK Signature Scheme v3: true
- v3.1/v4: false
- Signers: 1
- Signer DN: `CN=DSH Go Lite validation, OU=CI, O=DSH Go Lite, C=US`
- Signer certificate SHA-256: `0c1e731015d21888aebc25abefee6605bb4e9f69a36a0437b3cc5bab45f8f1c8`

This is a temporary validation certificate, not a production signing certificate.

## 15. APK SHA-256

Validation run `50951482552`:

```text
e745beb92dce140f935ae7c09f99df630380930ecfc5fa8848f310ef5e28894a  app-arm64-release.apk
```

The APK is retained only as a short-lived CI artifact; no public release was created.

## 16. Native `.so` inventory

The actual APK contains 20 top-level `lib/arm64-v8a/*.so` libraries. All 20 are compressed in the APK and were checked as ELF files:

| Library | Bytes | Minimum PT_LOAD alignment |
|---|---:|---:|
| `libandroid-shmem.so` | 14,432 | `0x4000` |
| `libapp.so` | 47,711,112 | `0x10000` |
| `libbarhopper_v3.so` | 4,946,720 | `0x4000` |
| `libconscrypt_jni.so` | 2,786,872 | `0x4000` |
| `libdartjni.so` | 131,248 | `0x4000` |
| `libdatastore_shared_counter.so` | 7,784 | `0x4000` |
| `libdsh-pty.so` | 11,264 | `0x4000` |
| `libflutter.so` | 11,747,864 | `0x10000` |
| `libimage_processing_util_jni.so` | 32,528 | `0x4000` |
| `libjingle_peerconnection_so.so` | 12,266,048 | `0x4000` |
| `libmlkit_google_ocr_pipeline.so` | 11,064,544 | `0x4000` |
| `libonnxruntime.so` | 21,688,912 | `0x4000` |
| `libonnxruntime4j_jni.so` | 83,208 | `0x4000` |
| `libproot-loader.so` | 18,136 | `0x4000` |
| `libproot.so` | 295,928 | `0x4000` |
| `libsherpa-onnx-c-api.so` | 4,441,504 | `0x4000` |
| `libspake2.so` | 28,192 | `0x4000` |
| `libsurface_util_jni.so` | 4,896 | `0x4000` |
| `libtalloc.so` | 34,096 | `0x4000` |
| `libtawcroot.so` | 117,640 | `0x4000` |

The runtime tarball `assets/runtime/rootfs-arm64-v8a.tar.xz` contains 39,818 members, including 378 names ending in `.so` and 487 shared-object-like names including versioned `.so.*` files. The checker scanned the ELF files inside the tarball as well as the top-level libraries. All checked ELF files passed the PT_LOAD alignment requirement; no incompatible native library was identified.

Transitive native dependencies remain those packaged by ONNX Runtime, sherpa-onnx, ML Kit, Conscrypt, Jingle/WebRTC, and the runtime proot stack. No dependency was removed or stubbed.

## 17. ELF alignment results

- `python3 tooling/check_native_alignment.py --zipalign --require-zipalign <apk>`: **OK**
- All 20 top-level arm64 `.so` libraries have minimum PT_LOAD `p_align` of at least `0x4000` (16 KB).
- The runtime tarball's ELF files were scanned; no PT_LOAD alignment issue was reported.
- The checker's ELF program-header parser was corrected during Phase 4F: ELF64 `e_phentsize`/`e_phnum` are read at offsets 54/56, and ELF32 at 42/44. The previous implementation read the wrong fields and produced false `invalid or truncated program header table` results.
- Regression tests were added for a nonzero ELF64 section-header offset and for stored non-native assets.

## 18. APK ZIP alignment results

- `zipalign -P 16 -c -v 4` was executed by the validation workflow via the repository checker; the combined check returned **OK**.
- All 20 top-level `.so` libraries are compressed in this validation APK, so there are no stored native libraries to page-align in the ZIP.
- The ZIP contains 312 stored non-native entries (resources/assets); ordinary zipalign does not require these to be 16 KB aligned. The checker was corrected to apply the 16 KB ZIP rule only to uncompressed `.so` entries, matching Android's native-library requirement and `zipalign -P 16` semantics.
- ELF alignment and ZIP alignment were checked separately; both passed.

## 19. Dependency remediation

- No native dependency version was changed.
- No required library was deleted or replaced with a stub.
- The validation found all checked native libraries meet the 16 KB ELF alignment requirement.
- Tooling defects were corrected instead of suppressing results: ELF program-header parsing and the ZIP scope of the 16 KB check.
- The earlier Phase 4B false-positive parser issue was not a dependency defect.
- No speculative ONNX/sherpa/ML Kit/Conscrypt upgrade was made.

## 20. 16 KB runtime validation

**BLOCKED — no verified 16 KB runtime environment available.**

- No ADB, emulator, or physical device was available for installation.
- No 16 KB Android runtime page-size environment was verified.
- Static ELF/ZIP checks are not runtime verification.
- The validation APK was not installed or launched.

## 21. Physical-device test results

**BLOCKED — no ADB-connected physical device or emulator available.**

The execution host itself is an Android device, but it has no ADB and the app could not be installed through the available tooling. Therefore no Phase 4F physical-device installation, launch, F038/F040/F044/F053 smoke test, upgrade test, or log capture was performed. No claim of device validation is made.

## 22. F038/F040/F044/F053 integrity

- **F038:** phone-control authorization, master-switch epoch invalidation and shared session path were not changed. No runtime F038 validation was possible without a device.
- **F040:** speech input/TTS production code was not changed.
- **F044:** pixel-pet and overlay production code was not changed.
- **F053:** access/conversation-day production code was not changed.
- The validation APK includes the existing features and native libraries; runtime behavior was not device-tested.

## 23. F060/F062 integrity

- **F060:** no changes to protected runtime patches, series, pins, target sets, runtime locks, or bridge inputs. `git diff` against the Phase 4F base for those paths was empty.
- **F062:** no license, copyright, attribution, or third-party notice files were changed.
- No unrelated product ecosystem removals were performed.

## 24. CI workflow results

Workflow added: `.github/workflows/android-validation.yml`

- Runs only on pull requests touching Android/build paths.
- Hosted x64 runner; pinned toolchain.
- No production signing secrets are available to PR jobs.
- Builds a temporary-signed validation APK, verifies identity/signature/alignment, writes a machine-readable report, and uploads short-lived artifacts.
- Does not publish a release.
- Production publishing remains the separate manual `release-apk.yml` path and requires the unavailable production signing prerequisites.

Local checks:

- Python tooling suite: **207 passed, 1 skipped**.
- Native alignment tests: **6 passed** (including new parser and ZIP-scope regressions).
- Successful hosted validation build with the machine-readable report: run `50951482552` (head `ebd2d746a`).
- The workflow report is uploaded as `android-validation-apk` / `validation-output/report.json`.

PR CI and the final validation run are recorded in PR #8. Skipped jobs are not counted as passed.

## 25. Remaining blockers

- No production signing keystore/secrets and no signing continuity.
- No self-hosted `dsh-go-release` runner.
- No production-signed APK; the validation APK uses a temporary test key.
- No 16 KB runtime environment and no physical-device/emulator validation.
- No install/upgrade test from a prior public Lite release.
- No public release was published.
- The four historical Runtime failures remain baseline failures and are not fixed by Phase 4F.

## 26. Release-readiness recommendation

- **Code PR recommendation:** READY TO MERGE for the build/signing/validation infrastructure scope, based on successful hosted validation build and passing automated checks.
- **Public release recommendation:** **BLOCKED**. Production signing credentials, a production-signed APK, signing continuity, a 16 KB runtime environment, and physical-device validation remain required.
