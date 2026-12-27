# DSH Go Lite 3.0.1

DSH Go Lite is an Android Native AI Agent Client: a Flutter/Android-native front end around the DSH Engine, Bridge, and a local Linux runtime.

## 3.0.1 — runtime fixes

This is a bug-fix release for the runtime included in 3.0.0.

### Fixes

- **SDK / CLI package-manager lookup now respects the caller's PATH.** The installer no longer scans system-wide fallback directories such as `/usr/local/bin`, `/opt/homebrew/bin` or `Program Files\nodejs` when a scoped PATH excludes them. It still finds bundled managers and user-level pnpm/Volta installs, but it can no longer silently pick a host package manager that the caller's environment excluded. This makes SDK installs deterministic and fixes the three SDK-install runtime tests.
- **Direct mode no longer uses a host systemd scope for terminals.** A systemd scope bootstrap was being remapped into the guest and could exit before consuming the launch request. Direct mode now skips host scopes and uses its own process path, fixing the native PTY test on hosts with a user systemd manager.
- The full runtime test suite and CI pass with these fixes.

### Upgrade

- Package and signing are unchanged from 3.0.0: `io.github.zhenwang1998.dsh_app`, same production signing certificate. **3.0.1 can be installed over 3.0.0.**
- Users still on a 2.2.x build must uninstall it first because the package ID changed in 3.0.0.
- APK: `dsh-go-lite-3.0.1-arm64.apk`; checksums in `SHA256SUMS` and `update.json`.

## 3.0.1 更新说明

这是针对 3.0.0 内置运行时的错误修复版本。

### 修复

- **SDK / CLI 包管理器查找现在遵循传入的 PATH。** 当受限 PATH 排除了系统目录时，安装器不再扫描 `/usr/local/bin`、`/opt/homebrew/bin` 或 `Program Files\nodejs` 等系统级回退目录。它仍能找到随 Node 附带的管理器和用户目录中的 pnpm/Volta，但不会再静默使用调用方环境已排除的宿主包管理器。这使得 SDK 安装更可预测，并修复了 3 个 SDK 安装运行时测试。
- **Direct 模式的终端不再使用宿主 systemd scope。** systemd scope 的 bootstrap 之前会被映射进 guest，并可能在读取启动请求前退出。现在 Direct 模式跳过宿主 scope，使用自己的进程路径，修复了带用户 systemd 管理器的主机上的原生 PTY 测试。
- 修复后完整 runtime 测试与 CI 均通过。

### 升级

- 包名和签名与 3.0.0 相同：`io.github.zhenwang1998.dsh_app`，使用同一张生产签名证书。**3.0.1 可以直接覆盖安装 3.0.0。**
- 仍在使用 2.2.x 的用户需要先卸载旧版，因为 3.0.0 起包名已改变。
- APK：`dsh-go-lite-3.0.1-arm64.apk`；校验值在 `SHA256SUMS` 和 `update.json` 中。
