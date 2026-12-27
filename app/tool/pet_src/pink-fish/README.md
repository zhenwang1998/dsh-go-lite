# 小粉鱼（占位素材）

这里只保留 `reference.png` 占位图和 `build.py` 的打包脚本，作为 DSH Go Lite 宠物包的占位来源。
画面由简单几何图形组成，不包含原始的 AI 生成角色图。来源与许可见仓库根目录的 `ASSETS.md` 与 `NOTICE`。

构建命令：

```
cd app
python3 -I tool/pet_src/pink-fish/build.py <帧目录> assets/pets
```

段名与宠物状态的对应写在 `build.py` 的 `SEGMENTS`、`STATES`、`REACTIONS` 里。
