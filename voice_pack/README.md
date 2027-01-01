# 自定义原声 / 克隆语音包使用指南（支持游戏内热重载）

本目录用于放置**原动漫角色语音切片**或**声音克隆生成的语音**。游戏启动及运行时会自动优先加载此目录，**无需重新打包、无需重新导入 Godot 资源**；未覆盖的角色会自动回退到内置语音。

---

## 用法一：直接拖入原动漫语音切片（最简单）

将音频文件（支持 `.wav` / `.ogg` / `.mp3`，推荐 `.wav` 或 `.ogg`）按语言放入对应子目录：
- 日语：`voice_pack/ja/`
- 中文：`voice_pack/zh/`
- 英语：`voice_pack/en/`

命名格式（**角色代号** 或 **数字 ID** 均可）：
- 技能：`<代号>_skill.wav`（例如 `goku_skill.wav`、`saber_skill.mp3`）
- 奥义：`<代号>_ult.wav`（例如 `goku_ult.wav`、`naruto_ult.ogg`）

放好后，在**运行中的游戏窗口按 `F4`**（或按 `F3` 切一次语言）即可立刻热重载试听！顶部按钮出现 `语音 · 日*` 中的星号 `*` 即表示已成功识别外置语音包。

---

## 用法二：放 5~10 秒参考干声，一键批量克隆三语招式

1. 为想要还原的角色准备一段 **5~10 秒无背景音乐的原动漫干声**，放入 `voice_pack/refs/`：
   - 音频：`voice_pack/refs/<代号>.wav`（如 `goku.wav`、`vegeta.wav`、`saber.wav`）
   - 对应台词文本（强烈推荐，GPT-SoVITS / Fish-Speech / CosyVoice 克隆效果大幅提升）：`voice_pack/refs/<代号>.txt`
   - 若使用 RVC，则放入对应角色的 `.pth` 模型：`voice_pack/refs/<代号>.pth`
2. 查看当前已就绪的参考音频与覆盖进度：
   ```powershell
   python tools/clone_voices.py --status
   ```
3. 启动你的本地克隆服务后，运行对应后端（只放了几个角色就会增量只克隆那几个）：
   ```powershell
   # GPT-SoVITS (默认 http://127.0.0.1:9880/tts)
   python tools/clone_voices.py --backend gpt-sovits --ref-lang ja --langs ja zh en

   # Fish-Speech / OpenAudio (默认 http://127.0.0.1:8080/v1/tts)
   python tools/clone_voices.py --backend fish-speech --langs ja zh en

   # CosyVoice (默认 http://127.0.0.1:50000/inference_zero_shot)
   python tools/clone_voices.py --backend cosyvoice --langs ja zh en

   # RVC 变声转换 (默认 http://127.0.0.1:7865/api/convert)
   python tools/clone_voices.py --backend rvc --langs ja zh en
   ```
4. 完成后回到游戏按 **`F4`** 热重载！台词内容可在 `tools/voice_lines.json` 中自由修改。

---

## 全部 28 角色代号与推荐声优参考表

| ID | 代号 (`key`) | 角色 | 原作声优参考 | 技能文件名 | 奥义文件名 |
|---:|---|---|---|---|---|
| 0 | `sol` | 曜拳 | 热血拳师男声 | `sol_skill.wav` | `sol_ult.wav` |
| 1 | `mist` | 雾隐 | 冷峻忍者男声 | `mist_skill.wav` | `mist_ult.wav` |
| 2 | `kite` | 赤枭 | 干练疾风女声 | `kite_skill.wav` | `kite_ult.wav` |
| 3 | `iris` | 紫冕 | 高贵威严女声 | `iris_skill.wav` | `iris_ult.wav` |
| 4 | `goku` | 孙悟空 | 野泽雅子 | `goku_skill.wav` | `goku_ult.wav` |
| 5 | `naruto` | 鸣人 | 竹内顺子 | `naruto_skill.wav` | `naruto_ult.wav` |
| 6 | `eren` | 艾伦 | 梶裕贵 | `eren_skill.wav` | `eren_ult.wav` |
| 7 | `sasuke` | 佐助 | 杉山纪彰 | `sasuke_skill.wav` | `sasuke_ult.wav` |
| 8 | `saber` | 阿尔托莉雅 | 川澄绫子 | `saber_skill.wav` | `saber_ult.wav` |
| 9 | `gil` | 吉尔伽美什 | 关智一 | `gil_skill.wav` | `gil_ult.wav` |
| 10 | `lancer` | 迪卢木多 | 绿川光 | `lancer_skill.wav` | `lancer_ult.wav` |
| 11 | `berserker` | 兰斯洛特 | 置鲇龙太郎 | `berserker_skill.wav` | `berserker_ult.wav` |
| 12 | `vegeta` | 贝吉塔 | 堀川亮 | `vegeta_skill.wav` | `vegeta_ult.wav` |
| 13 | `gohan` | 孙悟饭 | 野泽雅子 | `gohan_skill.wav` | `gohan_ult.wav` |
| 14 | `trunks` | 特兰克斯 | 草尾毅 | `trunks_skill.wav` | `trunks_ult.wav` |
| 15 | `shenron` | 神龙 | 内海贤二 / 大友龙三郎 | `shenron_skill.wav` | `shenron_ult.wav` |
| 16 | `mikasa` | 三笠 | 石川由依 | `mikasa_skill.wav` | `mikasa_ult.wav` |
| 17 | `levi` | 利威尔 | 神谷浩史 | `levi_skill.wav` | `levi_ult.wav` |
| 18 | `armin` | 阿尔敏 | 井上麻里奈 | `armin_skill.wav` | `armin_ult.wav` |
| 19 | `attack_titan` | 进击的巨人 | 巨人咆哮音效 | `attack_titan_skill.wav` | `attack_titan_ult.wav` |
| 20 | `kakashi` | 卡卡西 | 井上和彦 | `kakashi_skill.wav` | `kakashi_ult.wav` |
| 21 | `sakura` | 春野樱 | 中村千绘 | `sakura_skill.wav` | `sakura_ult.wav` |
| 22 | `kurama` | 九尾 | 玄田哲章 | `kurama_skill.wav` | `kurama_ult.wav` |
| 23 | `waver` | 韦伯 | 浪川大辅 | `waver_skill.wav` | `waver_ult.wav` |
| 24 | `iskandar` | 伊斯坎达尔 | 大冢明夫 | `iskandar_skill.wav` | `iskandar_ult.wav` |
| 25 | `kiritsugu` | 卫宫切嗣 | 小山力也 | `kiritsugu_skill.wav` | `kiritsugu_ult.wav` |
| 26 | `irisviel` | 爱丽丝菲尔 | 大原沙耶香 | `irisviel_skill.wav` | `irisviel_ult.wav` |
| 27 | `kirei` | 言峰绮礼 | 中田让治 | `kirei_skill.wav` | `kirei_ult.wav` |
