extends Node

const Cast = preload("res://scripts/roster.gd")
const TRACK = preload("res://art/duel.ogg")
const LANGS := ["ja", "zh", "en"]
const LANG_NAMES := {"ja": "日", "zh": "中", "en": "英"}
const VOICE_EXTS := ["wav", "ogg", "mp3"]
var music := AudioStreamPlayer.new()
var bank := {}
var sources := []
var voice_players := []
var voice_cache := {}
var voice_lang := "ja"
var custom_voice_count := 0
var cursor := 0
var muted := false
var enabled := true

func _ready():
	enabled = DisplayServer.get_name() != "headless" and (AudioServer.get_driver_name() != "Dummy" or OS.has_feature("movie"))
	add_child(music)
	if not enabled: return
	# Preserve headroom when multiple hit sounds and the score coincide.
	AudioServer.set_bus_volume_db(0,-5.0)
	var limiter := AudioEffectLimiter.new()
	limiter.ceiling_db = -1.5
	AudioServer.add_bus_effect(0,limiter)
	for i in 12:
		var player := AudioStreamPlayer.new()
		sources.append(player)
		add_child(player)
	for i in 2:
		var vp := AudioStreamPlayer.new()
		voice_players.append(vp)
		add_child(vp)
	for spec in [["hit",0.29,160],["block",0.22,980],["swing",0.16,280],["cut",0.76,95],["blast",1.12,86],["select",0.075,750],["release",0.45,175],["finish",1.0,115],
			["impact",0.64,71],["quake",0.75,54],["gun",0.38,386],["wish",0.65,551]]:
		bank[spec[0]] = synth(spec[0],spec[1],spec[2])
	music.stream = TRACK
	music.stream.loop = true
	music.volume_db = -13
	music.play()

func _exit_tree():
	music.stop()
	music.stream = null
	for source in sources: source.stop()
	for vp in voice_players: vp.stop()

# Short synthesized Foley. The samples are rendered once, never on a hit.
func synth(kind: String, duration: float, hz: float) -> AudioStreamWAV:
	var sample := AudioStreamWAV.new()
	sample.mix_rate = 24000
	sample.format = AudioStreamWAV.FORMAT_16_BITS
	var count := int(sample.mix_rate * duration)
	var data := PackedByteArray()
	data.resize(count*2)
	var phase := 0.0
	var slow := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = int(hz)
	for i in count:
		var t := i/float(count)
		var noise := rng.randf_range(-1,1)
		slow = lerpf(slow,noise,0.19)
		phase += TAU * hz * (0.36 + 1.88*exp(-t*12))/sample.mix_rate
		var envelope := exp(-5*t)
		var v := 0.0
		match kind:
			"gun": v = noise*exp(-24*t)+slow*2.8*exp(-8*t)+sin(phase*0.6)*exp(-11*t)
			"impact": v = (noise*0.16+slow*2.8+sin(phase*1.6))*exp(-4.8*t)
			"quake": v = (slow*1.8+sin(phase*2.07)*0.88)*exp(-3.8*t)
			"wish": v = (sin(phase*1.9)+sin(phase*3.05)*0.55)*sin(PI*t)*0.28
			"block": v = (sin(phase*2.6)+0.52*sin(phase*5.3)+noise*0.7)*envelope*0.53
			"swing": v = (slow*1.6+0.14*noise)*sin(PI*t)
			"select": v = sin(phase*2)*envelope*0.5
			"cut": v = (sin(phase*1.6)+slow*2)*sin(PI*sqrt(t))*0.55+noise*envelope*0.18
			"release": v = (sin(phase*2)+slow*3.4+noise*0.3)*exp(-3*t)*0.6
			"blast","finish": v = (slow*2.8+noise*0.21+sin(phase)*0.58)*exp(-2.9*t)
			_: v = (sin(phase)*0.94+slow*1.6)*envelope + noise*exp(-23*t)
		v *= minf(i/32.0,1.0)*minf((count-i)/250.0,1.0)
		data.encode_s16(i*2,roundi(tanh(v)*30000))
	sample.data = data
	return sample

func cue(kind: String, amount:=1.0):
	if not enabled: return
	var key: String = {"revive":"wish","rift":"swing","dash":"swing","fight":"release","break":"blast","pillar":"release","empty":"select","counter":"impact","enrage":"blast"}.get(kind,kind)
	if not bank.has(key) or muted: return
	var source: AudioStreamPlayer = sources[cursor]
	cursor = (cursor+1)%sources.size()
	source.stream = bank[key]
	source.pitch_scale = clampf(1.12/amount,0.67,1.5)*randf_range(0.94,1.04)
	source.volume_db = -10.0 if key in ["select","swing","release"] else -5.5
	source.play()

func set_lang(lang: String):
	if lang in LANGS:
		voice_lang = lang
		refresh_custom_count()

func cycle_lang() -> String:
	var idx := LANGS.find(voice_lang)
	voice_lang = LANGS[(idx + 1) % LANGS.size()]
	for vp in voice_players: vp.stop()
	reload_voices()
	return voice_lang

func lang_label() -> String:
	return LANG_NAMES.get(voice_lang, "日")

func voice_pack_dirs() -> PackedStringArray:
	var dirs := PackedStringArray()
	var proj_dir := ProjectSettings.globalize_path("res://voice_pack")
	if not proj_dir.is_empty() and proj_dir not in dirs:
		dirs.append(proj_dir)
	var exe_dir := OS.get_executable_path().get_base_dir().path_join("voice_pack")
	if not exe_dir.is_empty() and exe_dir not in dirs:
		dirs.append(exe_dir)
	var user_dir := ProjectSettings.globalize_path("user://voice_pack")
	if not user_dir.is_empty() and user_dir not in dirs:
		dirs.append(user_dir)
	return dirs

func external_voice_path(char_id: int, kind: String, lang := "") -> String:
	var l := voice_lang if lang.is_empty() else lang
	var key: String = Cast.KEYS[char_id] if (char_id >= 0 and char_id < Cast.KEYS.size()) else str(char_id)
	var stems := [key + "_" + kind, str(char_id) + "_" + kind]
	for base in voice_pack_dirs():
		var lang_dir := base.path_join(l)
		if not DirAccess.dir_exists_absolute(lang_dir): continue
		for stem in stems:
			for ext in VOICE_EXTS:
				var candidate := lang_dir.path_join(stem + "." + ext)
				if FileAccess.file_exists(candidate):
					return candidate
	return ""

func load_external_stream(abs_path: String) -> AudioStream:
	var ext := abs_path.get_extension().to_lower()
	match ext:
		"wav": return AudioStreamWAV.load_from_file(abs_path)
		"ogg": return AudioStreamOggVorbis.load_from_file(abs_path)
		"mp3": return AudioStreamMP3.load_from_file(abs_path)
	return null

func refresh_custom_count() -> int:
	var n := 0
	for id in Cast.COUNT:
		for kind in ["skill", "ult"]:
			if not external_voice_path(id, kind).is_empty():
				n += 1
	custom_voice_count = n
	return n

func reload_voices() -> int:
	voice_cache.clear()
	return refresh_custom_count()

func voice_path(char_id: int, kind: String) -> String:
	var ext_path := external_voice_path(char_id, kind)
	if not ext_path.is_empty():
		return ext_path
	return "res://art/voices/%s/%d_%s.mp3" % [voice_lang, char_id, kind]

func play_voice(side: int, char_id: int, kind: String):
	if not enabled or muted or voice_players.is_empty(): return
	var path := voice_path(char_id, kind)
	var stream: AudioStream = voice_cache.get(path)
	if stream == null:
		if path.begins_with("res://"):
			if ResourceLoader.exists(path):
				stream = load(path)
			elif FileAccess.file_exists(path):
				stream = AudioStreamMP3.load_from_file(path)
		else:
			stream = load_external_stream(path)
		if stream != null:
			voice_cache[path] = stream
	if stream == null: return
	var vp: AudioStreamPlayer = voice_players[clampi(side, 0, voice_players.size() - 1)]
	vp.stop()
	vp.stream = stream
	vp.pitch_scale = 1.0
	vp.volume_db = 2.0
	vp.play()

func toggle():
	muted = not muted
	music.stream_paused = muted
	for s in sources: s.stop()
	for vp in voice_players: vp.stop()
