extends SceneTree

const Scene = preload("res://arena.tscn")
const Game = preload("res://scripts/duel.gd")
const Cast = preload("res://scripts/roster.gd")
const Campaign = preload("res://scripts/campaign.gd")
const Music = preload("res://scripts/audio.gd")

var failures := 0

func check(ok: bool, msg: String):
	if not ok:
		failures += 1
		printerr("FAIL: ", msg)

func _initialize():
	call_deferred("run")

func run():
	# 1. Explicit frame data validation for all 28 fighters
	check(Cast.SKILL_STARTUP.size() == Cast.COUNT, "startup array size")
	check(Cast.SKILL_ACTIVE_END.size() == Cast.COUNT, "active_end array size")
	for id in Cast.COUNT:
		var st: int = Cast.SKILL_STARTUP[id]
		var ae: int = Cast.SKILL_ACTIVE_END[id]
		var tot: int = Cast.SKILL_FRAMES[id]
		check(st >= 8 and st <= ae and ae < tot, "valid frame data for id %d (%d/%d/%d)" % [id, st, ae, tot])
		check(Cast.skill_recovery(id) == tot - ae and Cast.skill_recovery(id) >= 9, "recovery frames for id %d" % id)

	# 2. Super recovery punish test (frames 0..ULT_END invulnerable, frames 57..72 punishable)
	var g := Game.new()
	g.start(Cast.GOKU, Cast.VEGETA, false, 1)
	g.intro = 0
	g.fighters[0].x = 500
	g.fighters[1].x = 640
	g.fighters[1].meter = 100
	g.step(0, Game.SUPER)
	for i in Game.CUT: g.step(0, 0)
	# Advance into active frames (e.g. frame 20) and check super fighter is invulnerable
	for i in 20: g.step(0, 0)
	g.fighters[0].x = 540
	g.fighters[0].y = Game.FLOOR
	g.fighters[0].state("idle")
	g.fighters[1].x = 640
	var hp_before_active := g.fighters[1].hp
	g.contact(g.fighters[0], 100, 5.0)
	for h in g._hits: g.resolve(h)
	g._hits.clear()
	check(g.fighters[1].hp == hp_before_active, "super invulnerable during active frames")
	# Advance into super recovery (frame 60 > ULT_END=56) and verify punishable!
	while g.fighters[1].mode == "super" and g.fighters[1].frame <= Game.ULT_END:
		g.step(0, 0)
	check(g.fighters[1].mode == "super" and g.fighters[1].move_phase() == "后摇", "super enters recovery phase")
	check(g.fighters[1].pose() == 1, "super recovery switches to recovery pose")
	g.contact(g.fighters[0], 100, 5.0)
	for h in g._hits: g.resolve(h)
	g._hits.clear()
	check(g.fighters[1].hp == hp_before_active - 100, "super recovery is punishable")

	# 3. Startup Counter-hit (破招) test
	g.start(Cast.GOKU, Cast.IRIS, false, 1)
	g.intro = 0
	g.fighters[0].x = 500
	g.fighters[1].x = 640
	g.fighters[1].meter = 50
	# Iris skill startup is 22 frames; Goku light jab hits on frame 4!
	g.step(Game.LIGHT, Game.SKILL)
	var saw_counter := false
	for i in 8:
		g.step(0, 0)
		for e in g.events:
			if e.type == "counter":
				saw_counter = true
	check(saw_counter, "counter-hit triggered during skill startup")
	# Normal Goku jab = roundi(49 * 1.09) = 53; countered = roundi(53 * 1.15) = 61
	check(1000 - g.fighters[1].hp == 61, "counter-hit deals +15%% bonus damage (got %d)" % (1000 - g.fighters[1].hp))

	# 4. Campaign 6 chapters & BOSS phase 2 mechanics test
	check(Campaign.chapter_count() == 6, "6 campaign chapters")
	for c_idx in Campaign.chapter_count():
		var ch := Campaign.chapter(c_idx)
		var boss := Campaign.boss_stage(c_idx)
		check(ch.stages.size() >= 4, "chapter %d has >=4 stages" % c_idx)
		check(boss.get("boss", false) == true and int(boss.get("hp", 0)) >= 1450, "chapter %d final stage is reinforced BOSS" % c_idx)

	var boss_cfg := Campaign.boss_stage(0)
	g.start(Cast.GOKU, boss_cfg.id, true, boss_cfg.level, 42, boss_cfg)
	g.intro = 0
	var b = g.fighters[1]
	check(b.boss and b.max_hp == 1450 and b.hp == 1450 and b.phase == 1, "boss initialized with 1450 HP phase 1")
	# Drop boss below 50% HP to trigger Phase 2 enrage
	g.contact(g.fighters[0], 750, 5.0)
	for h in g._hits: g.resolve(h)
	g._hits.clear()
	var saw_enrage := false
	for e in g.events:
		if e.type == "enrage": saw_enrage = true
	check(saw_enrage and b.phase == 2, "boss triggers phase 2 enrage at <=50%% HP")
	# Verify phase 2 skill cast grants brief startup armor
	b.state("idle")
	b.meter = 50
	b.armor = 0
	b.input_buffer(Game.SKILL)
	g.advance(b, g.fighters[0], 0)
	check(b.mode == "skill" and b.armor >= 10, "phase 2 boss gets brief startup armor on skill")

	# 5. Trilingual voice files existence check (28 * 2 * 3 = 168)
	var voice_count := 0
	for lang in Music.LANGS:
		for id in Cast.COUNT:
			for kind in ["skill", "ult"]:
				var p := "res://art/voices/%s/%d_%s.mp3" % [lang, id, kind]
				var ok := FileAccess.file_exists(p)
				if ok:
					var f := FileAccess.open(p, FileAccess.READ)
					if f != null and f.get_length() > 400:
						voice_count += 1
					else:
						check(false, "voice file empty: " + p)
				else:
					check(false, "missing voice file: " + p)
	check(voice_count == 168, "all 168 trilingual voice files present (got %d)" % voice_count)

	# 6. Arena campaign UI + language toggle integration check
	var arena = Scene.instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	await process_frame
	var start_lang: String = arena.sound.voice_lang
	arena.click("voice")
	check(arena.sound.voice_lang != start_lang, "voice language cycles on click")
	arena.sound.set_lang("ja")
	arena.save_state()
	arena.click("campaign")
	check(arena.campaign_mode and arena.vs_cpu, "campaign mode active")
	arena.click("start")
	check(arena.screen == "fight" and arena.campaign_stage == 0, "campaign stage 1 launched")
	arena.campaign_stage = Campaign.stage_count(arena.campaign_chapter) - 1
	arena.begin_campaign_stage()
	check(arena.sim.fighters[1].boss and arena.sim.fighters[1].max_hp >= 1450, "campaign final stage launches BOSS")
	# 7. External voice_pack hot-reload override & fallback check (non-destructive on en/)
	var vp_ja := ProjectSettings.globalize_path("res://voice_pack/ja")
	var ja_count := 0
	for k in Cast.KEYS:
		for kind in ["skill", "ult"]:
			if FileAccess.file_exists(vp_ja.path_join("%s_%s.wav" % [k, kind])):
				ja_count += 1
	check(ja_count == 56, "all 56 AivisSpeech Japanese voice_pack WAVs present (got %d)" % ja_count)
	arena.sound.set_lang("ja")
	var ja_cnt: int = arena.sound.reload_voices()
	var ja_resolved: String = arena.sound.voice_path(Cast.GOKU, "ult")
	var ja_stream: AudioStream = arena.sound.load_external_stream(ja_resolved)
	check(ja_cnt == 56 and ja_resolved.ends_with("goku_ult.wav") and ja_stream != null, "AivisSpeech goku_ult.wav loads via hot-reload")

	var vp_en := ProjectSettings.globalize_path("res://voice_pack/en")
	DirAccess.make_dir_recursive_absolute(vp_en)
	var tmp_wav := vp_en.path_join("goku_skill.wav")
	var wf := FileAccess.open(tmp_wav, FileAccess.WRITE)
	if wf != null:
		var samples := 160
		var data_size := samples * 2
		wf.store_buffer("RIFF".to_ascii_buffer())
		wf.store_32(36 + data_size)
		wf.store_buffer("WAVE".to_ascii_buffer())
		wf.store_buffer("fmt ".to_ascii_buffer())
		wf.store_32(16)
		wf.store_16(1)
		wf.store_16(1)
		wf.store_32(16000)
		wf.store_32(32000)
		wf.store_16(2)
		wf.store_16(16)
		wf.store_buffer("data".to_ascii_buffer())
		wf.store_32(data_size)
		for i in samples: wf.store_16(0)
		wf.close()
	arena.sound.set_lang("en")
	var cnt: int = arena.sound.reload_voices()
	var resolved: String = arena.sound.voice_path(Cast.GOKU, "skill")
	var stream: AudioStream = arena.sound.load_external_stream(resolved)
	check(cnt >= 1 and resolved.ends_with("goku_skill.wav") and stream != null, "external voice_pack .wav override loads")
	DirAccess.remove_absolute(tmp_wav)
	arena.sound.reload_voices()
	check(arena.sound.voice_path(Cast.GOKU, "skill") == "res://art/voices/en/4_skill.mp3", "falls back to built-in voice after removal")
	arena.sound.set_lang("ja")
	arena.sound.reload_voices()

	arena.queue_free()
	await process_frame

	print("Feature tests complete. Failures: ", failures)
	quit(1 if failures > 0 else 0)
