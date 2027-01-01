# 配音与模型署名（Credits）

`voice_pack/ja/` 内的 56 条日语技能/奥义配音由本地部署的 **AivisSpeech-Engine 1.3.1**（开源，兼容 VOICEVOX 协议）配合以下免费 AivisHub 音声模型批量生成，并经静音裁剪、音高整形、动态压缩与巨兽混响后期处理：

- **AivisSpeech**：https://aivis-project.com/
- **F1 / F2 / M1 / M2**（Style-Bert-VITS2 默认情绪模型，含「怒り」）：CC BY-SA 4.0
- **阿井田 茂**（CV：古山キリヲ，含 `Shout` / `Heavy` / `Calm` / `Mid`）
- **凛音エル**（電脳天使工業，含 `Angry`）

如需重新生成或调整角色声线与语速，可编辑 `tools/gen_aivis_voices.py` 后运行。
游戏内按 **`F4`** 热重载 `voice_pack/`，按 **`F3`** 切换 **日 / 中 / 英**。
