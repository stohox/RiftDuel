extends SceneTree
const Scene = preload("res://arena.tscn")
const Duel = preload("res://scripts/duel.gd")
var game
var failed := false

func _initialize():
	call_deferred("run")

func snap(tag: String):
	game.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var err := root.get_texture().get_image().save_png("res://docs/"+tag+".png")
	if err != OK: failed = true
	print("Captured ",tag)

func key(k: int, down:=true):
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = down
	game._input(e)

func tick(n: int):
	for i in n: game._physics_process(1.0/60)

func expect(flag: bool, msg: String):
	if not flag:
		printerr("FAIL ",msg)
		failed = true

func run():
	game = Scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.time = 1.4
	game.pointer = Vector2(-50,-50)
	var chosen := []
	for page in Duel.Cast.PAGES.size():
		game.click(game.mouse_action(game.TABS[page].get_center()))
		expect(game.category==page,"tab")
		for col in Duel.Cast.PAGES[page].size():
			var id: int = Duel.Cast.PAGES[page][col]
			var action = game.mouse_action(Vector2(180+game.stride()*col,320))
			game.select_side=0
			game.click(action)
			game.click(action,true)
			expect(game.choices==[id,id],"mouse pick "+str(id))
			chosen.append(id)
		game.choices=[Duel.Cast.PAGES[page][0],Duel.Cast.PAGES[page][1]]
		game.select_side=0
		await snap("page"+str(page))
	expect(chosen.size()==Duel.Cast.COUNT,"all fighters")
	game.choices=[4,12]
	game.time=2.0
	key(KEY_E)
	expect(game.category==0,"wrap to dragon")
	await snap("select")
	for step in 3: key(KEY_E)
	game.click(game.mouse_action(Vector2(230,320)))
	game.click(game.mouse_action(Vector2(510,320)),true)
	expect(game.choices==[8,9],"Fate mouse pick")
	await snap("fate")
	key(KEY_F1)
	await snap("fate-controls")
	key(KEY_E)
	await snap("masters-controls")
	key(KEY_ESCAPE)
	key(KEY_E)
	key(KEY_E)
	game.select_side=0
	game.click(game.mouse_action(Vector2(230,320)))
	expect(game.choices==[4,9],"cross-page selection")
	key(KEY_V)
	key(KEY_ENTER)
	tick(96)
	await snap("harbor")
	key(KEY_ESCAPE)
	key(KEY_BACKSPACE)
	key(KEY_V)
	game.choices=[4,5]
	key(KEY_T)
	expect(game.practice and game.sim.fighters[0].meter==100,"training")
	key(KEY_I)
	tick(180)
	expect(game.sim.fighters[0].meter==100 and game.sim.fighters[1].hp<1000,"practice recharge")
	key(KEY_R)
	expect(game.sim.fighters[1].hp==1000,"practice reset")
	key(KEY_ESCAPE)
	key(KEY_BACKSPACE)
	key(KEY_F1)
	await snap("controls")
	key(KEY_ESCAPE)
	key(KEY_TAB)
	key(KEY_RIGHT)
	expect(not game.vs_cpu and game.choices==[4,7],"PVP selection")
	key(KEY_ENTER)
	tick(110)
	await snap("arena")
	key(KEY_D)
	key(KEY_LEFT)
	tick(24)
	key(KEY_D,false)
	key(KEY_LEFT,false)
	key(KEY_K)
	tick(13)
	await snap("strike")
	key(KEY_ESCAPE)
	var before = game.sim.clock
	tick(6)
	expect(before==game.sim.clock,"pause")
	await snap("pause")
	key(KEY_ESCAPE)
	for id in Duel.Cast.COUNT:
		game.harbor = id>=8 or id==7
		game.choices=[id,(id+1)%Duel.Cast.COUNT]
		game.begin()
		tick(100)
		game.sim.fighters[0].meter=100
		key(KEY_I)
		tick(21)
		expect(game.sim.cutin>0,"ultimate")
		if id==4: await snap("cutin")
		for i in 105:
			tick(1)
			if i==71: await snap("overdrive"+str(id))
			if i==93 and id>=12: await snap("last"+str(id))
			if i==89 and id==3: await snap("finalblade")
		game.begin()
		tick(91)
		key(KEY_U)
		tick(19)
		await snap("skill"+str(id))
	game.sim.wins=[1,0]
	game.sim.clock=1
	game.sim.fighters[1].hp=390
	tick(133)
	await snap("result")
	expect(game.screen=="result","end")
	key(KEY_ESCAPE)
	expect(game.screen=="select","back")
	game.queue_free()
	await process_frame
	await process_frame
	quit(1 if failed else 0)
