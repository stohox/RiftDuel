extends RefCounted

const Cast = preload("res://scripts/roster.gd")
const SAVE_PATH := "user://riftduel_save.json"

# Six chapters matching the six roster tabs, ending with a reinforced final BOSS.
const CHAPTERS := [
	{
		"id": "dragon",
		"name": "第一章 · 赛亚纪元",
		"group": "龙珠",
		"harbor": false,
		"stages": [
			{"id": Cast.GOHAN, "level": 0},
			{"id": Cast.TRUNKS, "level": 1},
			{"id": Cast.VEGETA, "level": 1},
			{"id": Cast.GOKU, "level": 2},
			{"id": Cast.SHENRON, "level": 2, "boss": true, "hp": 1450, "dmg_scale": 1.12, "title": "创世神龙"}
		]
	},
	{
		"id": "ninja",
		"name": "第二章 · 忍界风云",
		"group": "火影忍者",
		"harbor": false,
		"stages": [
			{"id": Cast.SAKURA, "level": 0},
			{"id": Cast.KAKASHI, "level": 1},
			{"id": Cast.SASUKE, "level": 1},
			{"id": Cast.NARUTO, "level": 2},
			{"id": Cast.KURAMA, "level": 2, "boss": true, "hp": 1450, "dmg_scale": 1.12, "title": "灾厄九喇嘛"}
		]
	},
	{
		"id": "titan",
		"name": "第三章 · 墙外决战",
		"group": "进击的巨人",
		"harbor": true,
		"stages": [
			{"id": Cast.ARMIN, "level": 0},
			{"id": Cast.EREN, "level": 1},
			{"id": Cast.MIKASA, "level": 1},
			{"id": Cast.LEVI, "level": 2},
			{"id": Cast.TITAN, "level": 2, "boss": true, "hp": 1500, "dmg_scale": 1.12, "title": "始祖咆哮"}
		]
	},
	{
		"id": "servant",
		"name": "第四章 · 圣杯英灵",
		"group": "Fate 英灵",
		"harbor": true,
		"stages": [
			{"id": Cast.LANCER, "level": 0},
			{"id": Cast.BERSERKER, "level": 1},
			{"id": Cast.RIDER, "level": 1},
			{"id": Cast.SABER, "level": 2},
			{"id": Cast.GIL, "level": 2, "boss": true, "hp": 1450, "dmg_scale": 1.12, "title": "最古之王"}
		]
	},
	{
		"id": "master",
		"name": "第五章 · 魔术暗战",
		"group": "Fate 御主",
		"harbor": true,
		"stages": [
			{"id": Cast.WAVER, "level": 0},
			{"id": Cast.IRISVIEL, "level": 1},
			{"id": Cast.KIRITSUGU, "level": 2},
			{"id": Cast.KIREI, "level": 2, "boss": true, "hp": 1450, "dmg_scale": 1.12, "title": "愉悦代行者"}
		]
	},
	{
		"id": "original",
		"name": "第六章 · 裂界终章",
		"group": "原创",
		"harbor": false,
		"stages": [
			{"id": Cast.KITE, "level": 0},
			{"id": Cast.MIST, "level": 1},
			{"id": Cast.SOL, "level": 2},
			{"id": Cast.IRIS, "level": 2, "boss": true, "hp": 1450, "dmg_scale": 1.12, "title": "裂界女皇"}
		]
	}
]

static func chapter_count() -> int:
	return CHAPTERS.size()

static func chapter(index: int) -> Dictionary:
	return CHAPTERS[clampi(index, 0, CHAPTERS.size() - 1)]

static func stage_count(chapter_idx: int) -> int:
	return chapter(chapter_idx).stages.size()

static func stage_info(chapter_idx: int, stage_idx: int) -> Dictionary:
	var stages: Array = chapter(chapter_idx).stages
	return stages[clampi(stage_idx, 0, stages.size() - 1)]

static func boss_stage(chapter_idx: int) -> Dictionary:
	var stages: Array = chapter(chapter_idx).stages
	return stages[stages.size() - 1]

static func load_progress() -> Dictionary:
	var defaults := {"cleared": [], "voice_lang": "ja"}
	if not FileAccess.file_exists(SAVE_PATH):
		return defaults
	var text := FileAccess.get_file_as_string(SAVE_PATH)
	var parsed = JSON.parse_string(text)
	if parsed is Dictionary:
		if parsed.get("cleared") is Array:
			defaults.cleared = parsed.cleared
		if parsed.get("voice_lang") in ["ja", "zh", "en"]:
			defaults.voice_lang = parsed.voice_lang
	return defaults

static func save_progress(data: Dictionary):
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data))
