extends SceneTree

# Godot Movie Maker at 30 FPS. Two 60 Hz input steps are sampled per movie frame.
const Arena = preload("res://arena.tscn")
var game
var tick := 0
var log_file: FileAccess

func _initialize():
	game = Arena.instantiate()
	root.add_child(game)
	log_file = FileAccess.open("res://.work/route.tsv",FileAccess.WRITE)
	log_file.store_line("tick\tsource\taction")
	seed(24317)
	print("Reel ",Engine.get_version_info().string," audio=",AudioServer.get_driver_name()," movie=",OS.has_feature("movie"))

func key(k: int, down:=true):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = down
	game._input(e)
	log_file.store_line("%d\tinput\t%s %s"%[tick,OS.get_keycode_string(k),"down" if down else "up"])

func tap(k: int):
	key(k)
	key(k,false)

const C = preload("res://scripts/roster.gd")
# Enter the same menu selection and training shortcuts as a player.
const BOUTS := [
	[C.VEGETA,C.GOKU],[C.GOHAN,C.VEGETA],[C.TRUNKS,C.GOHAN],[C.SHENRON,C.TRUNKS],
	[C.KAKASHI,C.SASUKE],[C.SAKURA,C.KAKASHI],[C.KURAMA,C.NARUTO],
	[C.MIKASA,C.TITAN],[C.LEVI,C.TITAN],[C.ARMIN,C.EREN],[C.TITAN,C.LEVI],
	[C.WAVER,C.GIL],[C.KIRITSUGU,C.KIREI],[C.IRISVIEL,C.KIREI],[C.KIREI,C.KIRITSUGU],
	[C.RIDER,C.GIL]
]
const GROUPS := [0,4,7,11,15]
const LENGTH := 230
const MENU := 50
var finish_at: int = LENGTH*BOUTS.size()+MENU*GROUPS.size()
var cursor := 0
var local := 0

func select_bout():
	if game.screen=="fight":
		tap(KEY_ESCAPE)
		tap(KEY_BACKSPACE)
	if cursor==BOUTS.size(): return
	var pair: Array = BOUTS[cursor]
	for slot in 2:
		var page := C.page_of(pair[slot])
		var column: int = C.PAGES[page].find(pair[slot])
		game.click("page"+str(page))
		game.click("card"+str(column),slot==1)
		log_file.store_line("%d\tmenu\t%dP %s"%[tick,slot+1,C.ROMAN[pair[slot]]])
	game.click("page"+str(C.page_of(pair[0])))
	if cursor in [4,7,11]: tap(KEY_V)
	assert(game.choices==pair)

func route():
	if local==0: select_bout()
	if cursor<BOUTS.size():
		var age := local-(MENU if cursor in GROUPS else 0)
		if age==0: tap(KEY_T)
		if age==6: tap(KEY_U)
		if age==72:
			assert(game.sim.fighters[0].meter==100)
			tap(KEY_I)
		if age==LENGTH-1:
			cursor+=1
			local=-1
	game._physics_process(1.0/60)
	if game.screen=="fight":
		for event in game.sim.events:
			log_file.store_line("%d\t%s\t%s"%[tick,game.ROMAN[event.id],event.type])
	local+=1
	tick+=1

func _process(_delta):
	if not game.is_node_ready(): return false
	game.set_physics_process(false)
	route()
	route()
	if tick>=finish_at+4: game.sound.music.volume_db-=1.8
	if tick==finish_at+54:
		game.sound.music.stop()
		for player in game.sound.sources: player.stop()
	if tick>=finish_at+60:
		log_file.close()
		print("REEL_COMPLETE at ",tick," screen=",game.screen)
		return true
	return false
