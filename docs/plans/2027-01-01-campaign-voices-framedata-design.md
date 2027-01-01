# Rift Duel: Campaign PVE, Trilingual Skill Voices & Frame-Data Control

## 1. Stage-Based PVE Campaign (`scripts/campaign.gd`, `scripts/duel.gd`, `scripts/arena.gd`)
- Three play modes in selection screen: `闯关 PVE` (Campaign), `自由 PVE` (Quick CPU), `本地 PVP`.
- 6 chapters aligned with the 6 roster groups (龙珠 / 火影忍者 / 进击的巨人 / Fate 英灵 / Fate 御主 / 原创), each consisting of 4–5 consecutive bouts with escalating AI difficulty and a customized **Final BOSS**:
  1. 赛亚纪元 (龙珠): 悟饭 → 特兰克斯 → 贝吉塔 → 悟空 → **BOSS 神龙「创世神龙」**
  2. 忍界风云 (火影忍者): 春野樱 → 卡卡西 → 佐助 → 鸣人 → **BOSS 九尾「灾厄九喇嘛」**
  3. 墙外决战 (进击的巨人): 阿尔敏 → 艾伦 → 三笠 → 利威尔 → **BOSS 进击的巨人「始祖咆哮」**
  4. 圣杯英灵 (Fate 英灵): 迪卢木多 → 兰斯洛特 → 伊斯坎达尔 → 阿尔托莉雅 → **BOSS 吉尔伽美什「最古之王」**
  5. 魔术暗战 (Fate 御主): 韦伯 → 爱丽丝菲尔 → 卫宫切嗣 → **BOSS 言峰绮礼「愉悦代行者」**
  6. 裂界终章 (原创): 赤枭 → 雾隐 → 曜拳 → **BOSS 紫冕「裂界女皇」**
- **BOSS mechanics**:
  - `Fighter.max_hp = 1450`, `boss = true`, `phase = 1 -> 2`.
  - Phase 1: BOSS aura, `WARNING // FINAL BOSS` intro banner, 1.12x attack damage scaling.
  - Phase 2 (triggered once at `hp <= max_hp * 0.5`): emits `"enrage"` event with shockwave & announcement, 2.2x meter regen, faster guard recovery, brief `armor = 10` on skill startup, more aggressive AI.
- Campaign clear badges and language preference persist in `user://riftduel_save.json`.

## 2. Trilingual Skill & Ultimate Voices (`tools/gen_voices.py`, `scripts/audio.gd`)
- Pre-generated 168 `.mp3` clips via `edge-tts` (`28 characters × 2 moves × 3 languages [ja/zh/en]`) under `art/voices/{ja,zh,en}/{id}_{skill|ult}.mp3`.
- Dual independent voice channels (one per fighter side) so 1P and 2P never mute each other while rapid casts by the same fighter cleanly replace the previous clip.
- Default language: Japanese (`ja`), toggleable anytime via `F3` or UI button (`日 / 中 / 英`), including touch layout.

## 3. Explicit Startup / Active / Recovery Frame Control (`scripts/roster.gd`, `scripts/duel.gd`, `scripts/effects.gd`, `scripts/arena.gd`)
- Explicit `SKILL_STARTUP` and `SKILL_ACTIVE_END` arrays alongside `SKILL_FRAMES` in `roster.gd`, exposing exact `[startup, active_end, total]` and `recovery = total - active_end` for every fighter.
- Fix super recovery invulnerability: in `duel.gd`, super invulnerability applies only during `frame <= ULT_END` (frames 0–56); recovery frames 57–72 (16f) are now punishable.
- Counter-hit ("破招") during `heavy` or `skill` startup (`frame < startup`): 1.15x damage, extra hitstop, and `"counter"` event visual.
- Recovery pose transition (`pose = 1`) during late skill recovery and super recovery (`frame > ULT_END`); move list displays startup/recovery frames and LAB mode displays real-time phase (`前摇 / 判定 / 后摇`).
