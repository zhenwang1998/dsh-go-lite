# 品牌与吉祥物素材

DSH Go Lite 的源码以 AGPL-3.0 发布（见 [LICENSE](LICENSE)）。

从 3.0.0 起，本仓库内的品牌图形、启动图标和内置桌宠素材是 Zhen Wang 制作的简单几何占位图：
`app/assets/brand/`、`app/assets/whale/`、`app/assets/pets/`、`app/tool/pet_src/`，以及由它们生成的
启动图标、站点图标和 `app/lib/ui/shell/brand_glyph.g.dart`。这些占位美术素材以 CC0-1.0 提供；
生成它们的脚本和其他源码一样以 AGPL-3.0 发布。

上游 DSH Go（`ccch1mneyyy/dsh-Go`）原有的品牌标识（鱼尾与气泡）、Deepy 小鲸鱼 / 小粉鱼 / 鲸娘桌宠、
鲸鱼尾巴图形（其中包含 DeepSeek 官方图标二创）等美术素材版权归原作者或相关权利人所有，
**未包含在本仓库的 3.0.0 及后续构建中**。相关历史来源与第三方声明保留在
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) 与 [docs/BRAND_CLEANUP.md](docs/BRAND_CLEANUP.md)。

占位宠物包由 `app/tool/make_pet_pack.py` 从 `app/tool/pet_src/` 生成，品牌图形代码由
`app/tool/make_brand_mark.py` 从 `app/assets/brand/` 生成。

伙伴小屋的 Live2D 素材不在这个仓库和 APK 里：Cubism Core（Live2D 专有许可）、Cubism Web Framework
（Live2D Open Software License）和角色模型都打成单独的素材包，用时才放进手机，见
[docs/design/companion.md](docs/design/companion.md)。模型的作者和授权写在素材包的 `character.json` 里，
App 菜单底部原样显示。

第三方的代码、字体、图标和运行时组件见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

## 端上语音模型

语音通话的判停模型放在 `app/android/app/src/main/assets/speech/`，随 APK 打包，按各自的许可证使用，不受上面的品牌素材限制。
要重新下载并校验，运行 `python3 app/tool/fetch_speech_models.py`。

| 文件 / 版本 | 固定来源 | SHA256 | 许可 |
|---|---|---|---|
| `silero_vad.onnx` / Silero VAD v6.2 | [snakers4/silero-vad, be95df9](https://raw.githubusercontent.com/snakers4/silero-vad/be95df9152c0d7618fa1edfeb296fc3dae32376f/src/silero_vad/data/silero_vad.onnx) | `1a153a22f4509e292a94e67d6f9b85e8deb25b4988682b7e174c65279d8788e3` | MIT；同目录 `silero-LICENSE.txt` |
| `smart-turn-v3.2-cpu.onnx` / smart-turn v3.2 int8 | [pipecat-ai/smart-turn-v3, f766f81](https://huggingface.co/pipecat-ai/smart-turn-v3/resolve/f766f81d3cfdf7737ac64aad813d91bbfd56bf93/smart-turn-v3.2-cpu.onnx) | `2bb026316b14a660486a75b1733cd3fbab8c2fd0314dc9af7be49f8cca967e4f` | BSD-2-Clause；同目录 `smart-turn-LICENSE.txt` |

前端按 [smart-turn 的官方推理示例](https://github.com/pipecat-ai/smart-turn/blob/main/inference.py)
使用 Whisper 8 秒特征，含补齐后的波形标准化 `do_normalize=True`。
Android / JVM 的 ONNX Runtime 均固定 1.27.0（MIT）。
