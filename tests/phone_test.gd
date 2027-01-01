extends SceneTree

const Scene = preload("res://arena.tscn")
const G = preload("res://scripts/duel.gd")
const Pad = preload("res://scripts/touch_pad.gd")
var arena
var failures := 0

func _initialize():
	call_deferred("run")

func check(ok: bool, what: String):
	if not ok:
		printerr("FAIL ",what)
		failures+=1

func touch(index: int, p: Vector2, down:=true, cancel:=false):
	var event := InputEventScreenTouch.new()
	event.position=p
	event.index=index
	event.pressed=down
	event.canceled=cancel
	root.push_input(event,true)

func drag(index: int,p: Vector2):
	var event := InputEventScreenDrag.new()
	event.position=p
	event.index=index
	root.push_input(event,true)

func tap(p: Vector2):
	touch(8,p)
	touch(8,p,false)

func tick(count: int):
	for i in count: arena._physics_process(1.0/60)

func snap(tag: String):
	if DisplayServer.get_name()=="headless": return
	arena.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://docs/phone-"+tag+".png")==OK,"capture")

func run():
	arena=Scene.instantiate()
	arena.touch_ui=true
	root.add_child(arena)
	arena.set_physics_process(false)
	await process_frame
	await snap("select")
	tap(arena.HELP.get_center())
	tap(Pad.NEXT.get_center())
	check(arena.category==1 and arena.overlay=="help","guide pages")
	await snap("guide")
	tap(Pad.CLOSE.get_center())
	for page in G.Cast.PAGES.size():
		tap(Pad.TABS[page].get_center())
		for col in G.Cast.PAGES[page].size():
			tap(Vector2(171+arena.stride()*col,360))
			var i: int = G.Cast.PAGES[page][col]
			check(arena.choices[1-arena.select_side]==i,"select "+str(i))
	tap(Pad.TABS[0].get_center())
	tap(Vector2(167,380))
	tap(Pad.TABS[1].get_center())
	tap(Vector2(162,355))
	check(arena.choices==[G.Cast.GOKU,G.Cast.NARUTO],"cross category")
	tap(Pad.PRACTICE.get_center())
	tick(2)
	check(arena.practice and arena.sim.fighters[0].meter==100,"lab")
	await snap("lab")
	var stick: Vector2 = arena.pad.center(0)
	touch(1,stick+Vector2(87,0))
	tick(9)
	touch(2,Pad.SOLO[0])
	tick(5)
	check(arena.sim.fighters[0].x>435 and arena.sim.fighters[0].mode=="jab","move + hit")
	touch(2,Pad.SOLO[0],false)
	drag(1,stick+Vector2(60,-77))
	check(arena.edges[0]&G.JUMP!=0,"swipe up")
	tick(3)
	check(arena.edges[0]==0,"single jump edge")
	touch(1,stick,false,true)
	check(arena.pad.direction[0]==0 and arena.pad.fingers.is_empty(),"cancel touch")
	tap(Pad.RESET.get_center())
	touch(2,stick+Vector2(0,75))
	tick(1)
	check(arena.sim.fighters[0].mode=="guard","hold guard")
	tap(Pad.PAUSE.get_center())
	check(arena.overlay=="pause" and arena.pad.fingers.is_empty(),"pause reset")
	await snap("pause")
	tap(Pad.RESTART.get_center())
	for i in Pad.BUTTONS.size():
		tap(Pad.SOLO[i])
		tick(1)
		check(arena.sim.fighters[0].mode==["jab","heavy","skill","super","dash"][i],"button "+str(i))
		tap(Pad.RESET.get_center())
	tap(Pad.SOLO[3])
	tick(91)
	await snap("ultimate")
	tick(48)
	check(arena.sim.fighters[1].hp<1000,"damage")
	arena._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(arena.overlay=="pause","background")
	tap(Vector2(713,550))
	tap(arena.MODE_B.get_center())
	tap(arena.START.get_center())
	tick(100)
	check(not arena.vs_cpu and arena.pad.pair and not arena.practice,"local pvp")
	touch(0,arena.pad.center(0)+Vector2(77,0))
	touch(1,arena.pad.center(1)-Vector2(81,0))
	tick(14)
	touch(2,arena.pad.action_pos(0,1))
	touch(3,arena.pad.action_pos(1,2))
	tick(2)
	check(arena.sim.fighters[0].mode=="heavy" and arena.sim.fighters[1].mode=="skill","independent four touches")
	await snap("pvp")
	touch(0,stick,false)
	check(arena.pad.direction[1]==G.LEFT and arena.pad.direction[0]==0,"release only one")
	tap(Pad.PAUSE.get_center())
	tap(Vector2(721,460))
	check(arena.overlay=="" and arena.pad.fingers.is_empty(),"resume no stale fingers")
	tap(Pad.PAUSE.get_center())
	tap(Vector2(720,545))
	tap(arena.MODE_A.get_center())
	tap(arena.START.get_center())
	tick(94)
	check(arena.sim.cpu and not arena.pad.pair,"cpu mode")
	await snap("cpu")
	print("Touch checks complete, failures ",failures)
	arena.queue_free()
	await process_frame
	quit(1 if failures else 0)
