# Android 发版工具

从 `services/share-worker/scripts/` 迁出的发布器，供 F009/F054 的稳定更新与发版使用。

```bash
CF_TOKEN_FILE=<file> tooling/release/scripts/publish-release.sh dist --dry-run
CF_TOKEN_FILE=<file> tooling/release/scripts/publish-release.sh dist --github
CF_TOKEN_FILE=<file> tooling/release/scripts/publish-release.sh dist-run --run
```

发布器负责 R2 公开下载桶（dl）、GitHub Release 与回读校验；`test/` 保留迁移后的 preflight 与下载探针测试。当前仍包含尚未从 Share Worker 退役的 beta 与页面核对分支，随后续批次裁剪。
