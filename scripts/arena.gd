extends "res://scripts/legend_effects.gd"

const Pad = preload("res://scripts/touch_pad.gd")
const Campaign = preload("res://scripts/campaign.gd")
var pad := Pad.new()
const ACTIONS := [
	{KEY_A:Game.LEFT,KEY_D:Game.RIGHT,KEY_S:Game.BLOCK,KEY_W:Game.JUMP,KEY_J:Game.LIGHT,KEY_K:Game.HEAVY,KEY_U:Game.SKILL,KEY_I:Game.SUPER,KEY_L:Game.DASH},
	{KEY_LEFT:Game.LEFT,KEY_RIGHT:Game.RIGHT,KEY_DOWN:Game.BLOCK,KEY_UP:Game.JUMP,
	KEY_1:Game.LIGHT,KEY_2:Game.HEAVY,KEY_4:Game.SKILL,KEY_5:Game.SUPER,KEY_3:Game.DASH,
	KEY_KP_1:Game.LIGHT,KEY_KP_2:Game.HEAVY,KEY_KP_4:Game.SKILL,KEY_KP_5:Game.SUPER,KEY_KP_3:Game.DASH}
]
const LEVELS := ["新手","标准","高手"]
const START := Rect2(554,636,332,80)
const MODE_C := Rect2(492,18,152,53)
const MODE_A := Rect2(652,18,152,53)
const MODE_B := Rect2(812,18,152,53)
const LEVEL := Rect2(976,18,188,53)
const VOICE := Rect2(1174,18,120,53)
const HELP := Rect2(1304,18,94,53)
const STAGE := Rect2(1160,85,230,42)
const CATEGORIES := ["龙珠","火影忍者","进击的巨人","Fate 英灵","Fate 御主","原创"]
const TABS := [Rect2(509,84,71,44),Rect2(584,84,102,44),Rect2(690,84,123,44),
	Rect2(817,84,106,44),Rect2(927,84,106,44),Rect2(1037,84,73,44)]
const QUIT := Rect2(578,508,284,56)
const RESUME := Rect2(578,438,284,56)
const VOICE_OPT := Rect2(975,750,152,45)
const SILENT := Rect2(1134,750,123,45)
const REDUCE := Rect2(1260,750,151,45)
const LAB := Rect2(528,751,237,44)
const CARD_Y := 151
const CARD_H := 441
func stride() -> int:
	return 266 if Cast.PAGES[category].size()==5 else 333
const LEAN := 56

var choices := [Cast.GOKU,Cast.VEGETA]
var category := 0
var changed_page := false
var vs_cpu := true
var campaign_mode := false
var campaign_chapter := 0
var campaign_stage := 0
var cleared_chapters := []
var chapter_just_cleared := false
var practice := false
var difficulty := 1
var select_side := 0
var screen := "select"
var overlay := ""
var pointer := Vector2(-1,-1)
var edges := [0,0]
var held := {}
var pause_choice := 0
var selected_time := [0.0,0.0]
var frame_clock := 0

func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	init_art()
	var saved := Campaign.load_progress()
	cleared_chapters = saved.cleared.duplicate()
	sound.set_lang(saved.voice_lang)
	queue_redraw()

func save_state():
	Campaign.save_progress({"cleared": cleared_chapters, "voice_lang": sound.voice_lang})

func clear_inputs():
	held.clear()
	edges=[0,0]
	pad.reset()

func _notification(what: int):
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]:
		clear_inputs()
		if screen=="fight" and overlay=="": overlay = "pause"
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if overlay=="help": click("close")
		elif screen=="result": click("back")
		elif screen=="select": get_tree().quit()
		else: click("close" if overlay=="pause" else "pause")

func touch_action(p: Vector2) -> String:
	if overlay=="help":
		if Pad.PREVIOUS.has_point(p): return "page"+str(posmod(category-1,TABS.size()))
		if Pad.NEXT.has_point(p): return "page"+str((category+1)%TABS.size())
		return "close" if Pad.CLOSE.has_point(p) else ""
	if overlay=="pause" or screen=="select":
		if Pad.SOUND.has_point(p): return "mute"
		if Pad.FX.has_point(p): return "reduce"
	if overlay=="pause" and Pad.VOICE.has_point(p): return "voice"
	if overlay=="pause" and Pad.RESTART.has_point(p): return "restart"
	if overlay=="pause" or screen=="result":
		if Rect2(570,510,304,73).has_point(p): return "back"
		if Rect2(570,423,304,73).has_point(p): return "main"
		return ""
	if screen=="select":
		if Pad.PRACTICE.has_point(p): return "practice"
		if Pad.STAGE.has_point(p): return "stage"
		for i in Pad.TABS.size():
			if Pad.TABS[i].has_point(p): return "page"+str(i)
		if p.y>=723 or (p.y>=74 and p.y<=144): return ""
		return mouse_action(p)
	if screen=="fight":
		if Pad.PAUSE.has_point(p): return "pause"
		if practice and Pad.RESET.has_point(p): return "restart"
	return ""

func finger_down(index: int,p: Vector2):
	var action := touch_action(p)
	if action!="":
		click(action)
	elif screen=="fight" and overlay=="":
		pad.press(index,p,edges)

func _input(event: InputEvent):
	if event is InputEventScreenTouch:
		touch_ui = true
		if event.pressed and not event.canceled: finger_down(event.index,event.position)
		else: pad.release(event.index)
		return
	if event is InputEventScreenDrag:
		pad.drag(event.index,event.position,edges)
		return
	if touch_ui and event is InputEventMouse:
		if event.device==InputEvent.DEVICE_ID_EMULATION: return
		if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
			if event.pressed: finger_down(-1,event.position)
			else: pad.release(-1)
		elif event is InputEventMouseMotion:
			pad.drag(-1,event.position,edges)
		return
	if event is InputEventMouseMotion:
		pointer = get_local_mouse_position()
		var active := mouse_action(pointer)
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if active!="" else Input.CURSOR_ARROW)
	elif event is InputEventMouseButton and event.pressed:
		pointer = get_local_mouse_position()
		if event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
			click(mouse_action(pointer),event.button_index==MOUSE_BUTTON_RIGHT)
	elif event is InputEventKey and not event.echo:
		var key: int = event.keycode
		if not event.pressed:
			held.erase(key)
			return
		held[key] = true
		keypress(key)

func pick(slot: int, id: int):
	choices[slot] = id
	category = Cast.page_of(id)
	changed_page = false
	selected_time[slot] = time
	sound.cue("select")

func cycle_fighter(slot: int,direction: int):
	var page: Array = Cast.PAGES[category]
	if changed_page and choices[slot] not in page:
		pick(slot,page[0 if direction>0 else -1])
	else:
		pick(slot,Cast.index_after(choices[slot],direction))

func mouse_action(p: Vector2) -> String:
	if overlay=="help": return "close"
	if overlay=="pause" or screen=="result":
		if QUIT.has_point(p): return "back"
		if RESUME.has_point(p): return "main"
	if screen=="select" or overlay=="pause":
		if SILENT.has_point(p): return "mute"
		if REDUCE.has_point(p): return "reduce"
	if overlay=="pause" and VOICE_OPT.has_point(p): return "voice"
	if overlay!="": return ""
	if screen=="select":
		if LAB.has_point(p): return "practice"
		if START.has_point(p): return "start"
		if MODE_C.has_point(p): return "campaign"
		if MODE_A.has_point(p): return "cpu"
		if MODE_B.has_point(p): return "pvp"
		if campaign_mode and LEVEL.has_point(p): return "chapter"
		if not campaign_mode and vs_cpu and LEVEL.has_point(p): return "level"
		if VOICE.has_point(p): return "voice"
		if HELP.has_point(p): return "help"
		if STAGE.has_point(p): return "stage"
		for i in TABS.size():
			if TABS[i].has_point(p): return "page"+str(i)
		if p.y>=CARD_Y and p.y<=CARD_Y+CARD_H:
			var x := p.x-35-LEAN*(1.0-(p.y-CARD_Y)/CARD_H)
			var step := stride()
			if x>=0 and x<step*Cast.PAGES[category].size() and fmod(x,step)<step-18:
				return "card"+str(int(x/step))
		if Rect2(42,620,462,110).has_point(p): return "left"
		if Rect2(940,620,462,110).has_point(p): return "chapter" if campaign_mode else "right"
	if screen=="fight" and Rect2(655,102,130,44).has_point(p): return "pause"
	return ""

func sync_campaign_preview():
	var ch := Campaign.chapter(campaign_chapter)
	harbor = ch.harbor
	choices[1] = Campaign.boss_stage(campaign_chapter).id

func click(action: String, right:=false):
	if action.is_empty(): return
	if action in ["pause","main","close","restart","back"]: clear_inputs()
	if action.begins_with("card"):
		if campaign_mode:
			pick(0,Cast.PAGES[category][int(action[-1])])
			select_side = 0
			return
		var slot := 1 if right else select_side
		pick(slot,Cast.PAGES[category][int(action[-1])])
		select_side = 1-slot
		return
	if action.begins_with("page"):
		category = int(action[-1])
		if touch_ui: trim_art(choices,true)
		changed_page = true
		sound.cue("select")
		return
	match action:
		"start":
			if campaign_mode:
				campaign_stage = 0
				begin_campaign_stage()
			else:
				begin()
		"practice": begin(true)
		"restart":
			if campaign_mode and not practice: begin_campaign_stage()
			else: begin(practice)
		"main":
			if screen=="result":
				if campaign_mode:
					if sim.winner == 0:
						if campaign_stage + 1 < Campaign.stage_count(campaign_chapter):
							campaign_stage += 1
						else:
							campaign_chapter = (campaign_chapter + 1) % Campaign.chapter_count()
							campaign_stage = 0
					begin_campaign_stage()
				else:
					begin()
			else: click("close")
		"campaign":
			campaign_mode = true
			vs_cpu = true
			campaign_stage = 0
			select_side = 0
			sync_campaign_preview()
		"cpu":
			campaign_mode = false
			vs_cpu = true
		"pvp":
			campaign_mode = false
			vs_cpu = false
		"chapter":
			campaign_chapter = (campaign_chapter + 1) % Campaign.chapter_count()
			campaign_stage = 0
			sync_campaign_preview()
		"level": difficulty = (difficulty+1)%3
		"stage": harbor = not harbor
		"voice":
			sound.cycle_lang()
			save_state()
			sound.play_voice(0, choices[0], "skill")
			return
		"reload_voices":
			sound.reload_voices()
			sound.play_voice(0, choices[0], "skill")
			return
		"help": overlay = "help"
		"pause":
			pause_choice = 0
			overlay = "pause"
		"close":
			overlay = ""
			held.clear()
			edges = [0,0]
		"left": select_side = 0
		"right": select_side = 1
		"back":
			screen = "select"
			if campaign_mode: sync_campaign_preview()
			trim_art(choices,true)
			category = Cast.page_of(choices[0])
			changed_page = false
			overlay = ""
			select_side = 0
			held.clear()
			sound.music.volume_db = -13
		"mute": sound.toggle()
		"reduce": reduced = not reduced
	sound.cue("select")

func keypress(key: int):
	if key == KEY_F11:
		var full := DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	if key==KEY_M: click("mute"); return
	if key==KEY_F2: click("reduce"); return
	if key==KEY_F3: click("voice"); return
	if key==KEY_F4: click("reload_voices"); return
	if screen=="select" and key in [KEY_Q,KEY_E]:
		click("page"+str(posmod(category+(1 if key==KEY_E else -1),TABS.size())))
		return
	if overlay=="help": click("close"); return
	if overlay=="pause" or screen=="result":
		match key:
			KEY_ESCAPE: click("back" if screen=="result" else "close")
			KEY_W,KEY_S,KEY_UP,KEY_DOWN: pause_choice = 1-pause_choice
			KEY_ENTER,KEY_KP_ENTER,KEY_SPACE: click("main" if pause_choice==0 else "back")
			KEY_R: click("restart")
			KEY_BACKSPACE: click("back")
		return
	if screen=="select":
		match key:
			KEY_A: cycle_fighter(0,-1)
			KEY_D: cycle_fighter(0,1)
			KEY_LEFT:
				if campaign_mode:
					campaign_chapter = posmod(campaign_chapter - 1, Campaign.chapter_count())
					campaign_stage = 0
					sync_campaign_preview()
					sound.cue("select")
				else:
					cycle_fighter(1,-1)
			KEY_RIGHT:
				if campaign_mode:
					click("chapter")
				else:
					cycle_fighter(1,1)
			KEY_V: click("stage")
			KEY_TAB:
				if campaign_mode: click("pvp")
				elif vs_cpu: click("campaign")
				else: click("cpu")
			KEY_C:
				if campaign_mode: click("chapter")
				elif vs_cpu: click("level")
			KEY_F1,KEY_H: click("help")
			KEY_T: begin(true)
			KEY_ENTER,KEY_KP_ENTER,KEY_SPACE: click("start")
			KEY_ESCAPE: get_tree().quit()
		return
	if key in [KEY_ESCAPE,KEY_P]: click("pause"); return
	if practice and key==KEY_R: begin(true); return
	for i in 2:
		if ACTIONS[i].has(key): edges[i] |= ACTIONS[i][key]

func begin_campaign_stage():
	var ch := Campaign.chapter(campaign_chapter)
	var st := Campaign.stage_info(campaign_chapter, campaign_stage)
	practice = false
	chapter_just_cleared = false
	harbor = ch.harbor
	choices[1] = st.id
	difficulty = st.level
	pad.reset()
	pad.pair = false
	trim_art(choices,false)
	sim.start(choices[0],st.id,true,st.level,Time.get_ticks_usec(),st)
	reset_fx()
	screen = "fight"
	overlay = ""
	edges = [0,0]
	held.clear()
	pause_choice = 0
	sound.music.volume_db = -10
	sound.cue("cut")

func begin(training:=false):
	practice = training
	chapter_just_cleared = false
	pad.reset()
	pad.pair=not (vs_cpu or training)
	trim_art(choices,false)
	sim.start(choices[0],choices[1],vs_cpu and not training,difficulty,Time.get_ticks_usec())
	if practice:
		sim.intro = 0
		sim.fighters[0].meter = 100
		sim.fighters[1].x = 860
	reset_fx()
	screen = "fight"
	overlay = ""
	edges = [0,0]
	held.clear()
	pause_choice = 0
	sound.music.volume_db = -10
	sound.cue("cut")

func _physics_process(_delta: float):
	if overlay=="":
		time += 1.0/60
		frame_clock += 1
		if screen=="fight":
			if practice:
				if sim.ending>52: begin(true)
				sim.clock = Game.ROUND
				if sim.fighters[0].mode not in ["skill","super"]: sim.fighters[0].meter = 100
				if sim.ending==0 and sim.fighters[0].combo_age>65 and sim.fighters[0].mode not in ["skill","super"]: sim.fighters[1].hp = sim.fighters[1].max_hp
			for i in 2:
				for k in held:
					var bit: int = ACTIONS[i].get(k,0)
					edges[i] |= bit & (Game.LEFT|Game.RIGHT|Game.BLOCK)
			pad.sample(edges)
			sim.step(edges[0],0 if practice else edges[1])
			edges = [0,0]
			if sim.intro==Game.INTRO: reset_fx()
			advance_fx()
			if sim.finished:
				if campaign_mode and not practice and sim.winner == 0 and campaign_stage + 1 >= Campaign.stage_count(campaign_chapter):
					var cid: String = Campaign.chapter(campaign_chapter).id
					if cid not in cleared_chapters:
						cleared_chapters.append(cid)
						save_state()
					chapter_just_cleared = true
				screen = "result"
				clear_inputs()
				pause_choice = 0
	queue_redraw()

func _draw():
	if screen=="select":
		selection()
	else:
		draw_world()
		hud()
		if touch_ui and screen=="fight" and sim.cutin==0 and overlay=="": pad.draw_pad(self)
		if sim.cutin>0: cinematic()
		if screen=="result": dialog(true)
	if overlay=="pause": dialog(false)
	if overlay=="help": help()

func opponent() -> String:
	if screen!="select" and practice: return "BOT"
	if screen!="select" and campaign_mode and sim.fighters.size()>=2 and sim.fighters[1].boss: return "BOSS"
	return "CPU" if vs_cpu else "2P"

func button(rect: Rect2, title: String, active: bool, size:=24):
	var p := rect.position
	var s := rect.size
	var over := rect.has_point(pointer)
	var c := GOLD if active else (Color("454961") if over else Color("252a40"))
	if active and over: c = Color("fff18b")
	panel(p.x-6,p.y,s.x,s.y,12,c)
	label(title,p.x+s.x/2-2,p.y+s.y/2+size*0.37,size,INK if active else PAPER,true,0.1)

func option_buttons():
	if touch_ui:
		if overlay=="pause": button(Pad.VOICE,"语音 "+sound.lang_label(),false,26)
		button(Pad.SOUND,"静音" if sound.muted else "有声",false,26)
		button(Pad.FX,"弱特效" if reduced else "强特效",false,26)
		return
	if overlay=="pause":
		label("F3  语音:"+sound.lang_label(),1050,779,18,GOLD if VOICE_OPT.has_point(pointer) else GREY,true)
	label("M  "+("静音" if sound.muted else "有声"),1195,779,18,GOLD if SILENT.has_point(pointer) else GREY,true)
	label("F2  "+("弱特效" if reduced else "强特效"),1333,779,18,GOLD if REDUCE.has_point(pointer) else GREY,true)

func selection():
	draw_rect(SCREEN,INK)
	draw_texture_rect(PORT if harbor else BG,SCREEN,false,Color(0.3,0.32,0.46,0.58))
	fade(SCREEN,Color(INK,0.19),INK)
	for i in 30:
		var x := fposmod(i*87+time*13,1950)
		line(Vector2(x,-10),Vector2(x-456,840),Color(0.55,0.67,1,0.042),1.5)
	panel(-130,0,515,125,52,Color("14172a"))
	for i in 3: panel(393+i*15,0,7,125,52,Color(GOLD,1.0-i*0.34))
	label("裂界",41,101,83,TEAM[1],false,0.22)
	label("裂界",36,96,83,PAPER,false,0.22)
	number("RIFT",263,61,43,GOLD)
	number("DUEL",275,103,50)
	line(Vector2(34,122),Vector2(371,122),GOLD,3)
	button(MODE_C,"关卡闯关",campaign_mode,21)
	button(MODE_A,"自由人机",not campaign_mode and vs_cpu,21)
	button(MODE_B,"本地双人",not campaign_mode and not vs_cpu,21)
	if campaign_mode:
		var ch_short: String = Campaign.chapter(campaign_chapter).group
		button(LEVEL,"第%d章 %s ›"%[campaign_chapter+1, ch_short],false,19)
	elif vs_cpu: button(LEVEL,"难度  "+LEVELS[difficulty]+"  ›",false,20)
	else: label("双人触控" if touch_ui else "同屏 / 共用键盘",1070,53,19,GREY,true)
	var voice_tag := "语音 · "+sound.lang_label()+("*" if sound.custom_voice_count>0 else "")
	button(VOICE,voice_tag,false,19)
	button(HELP,"招式表",false,19)
	if not touch_ui: label("Q / E",472,113,16,GREY,true)
	for group in TABS.size():
		var tab: Rect2 = Pad.TABS[group] if touch_ui else TABS[group]
		var chosen_tab := group==category
		var color := GOLD if chosen_tab else (PAPER if tab.has_point(pointer) else GREY)
		var cleared_mark := "★" if Campaign.chapter(group).id in cleared_chapters else ""
		label(CATEGORIES[group]+cleared_mark,tab.get_center().x,113,21 if touch_ui else 18,color,true,0.08)
		if chosen_tab: panel(tab.position.x,122,tab.size.x,4,2,GOLD)
	button(Pad.STAGE if touch_ui else STAGE,("" if touch_ui else "V    ")+("雷雨港湾" if harbor else "落日神社")+"    ›",false,20)
	var hover := mouse_action(pointer)
	var first := 1
	for j in category: first += Cast.PAGES[j].size()
	for column in Cast.PAGES[category].size():
		var i: int = Cast.PAGES[category][column]
		var x: int = 35+column*stride()
		var y := CARD_Y
		var w := stride()-18
		var h := CARD_H
		var focus := hover=="card"+str(column)
		var left: bool = choices[0]==i
		var right: bool = (not campaign_mode) and choices[1]==i
		var chosen := left or right
		var border: Color = TEAM[0 if left else 1] if chosen else (GOLD if focus else Color("494e64"))
		var thick := 5 if chosen or focus else 2
		panel(x-thick,y-thick,w+thick*2,h+thick*2,LEAN,border)
		portrait(i,Rect2(x,y,w,h),LEAN,0.095 if focus else 0.035,Color.WHITE if chosen or focus else Color(0.78,0.78,0.85))
		if left and right: panel(x+w,y-4,5,h+8,LEAN,TEAM[1])
		var p := Vector2(x+LEAN*0.41,y+h*0.59)
		var q := Vector2(x+w,y+h)
		draw_polygon(PackedVector2Array([p,p+Vector2(w,0),q,Vector2(x,q.y)]),PackedColorArray([Color(INK,0),Color(INK,0),INK,INK]))
		for side in (1 if campaign_mode else 2):
			if choices[side]!=i: continue
			var tag_x := x+LEAN-7+side*int(left)*91
			var active := maxf(0.0,1.0-(time-selected_time[side])*4)
			panel(tag_x-1,y-6,87,44+active*6,8,TEAM[side])
			number("1P" if side==0 else opponent(),tag_x+43,y+28+active*4,33,INK)
		if not chosen:
			number("%02d"%(first+column),x+LEAN+35,y+43,34,PAPER,true,5)
		var name_size := mini(51,int((w-44)/NAMES[i].length()))
		number(ROMAN[i],x+35,y+h-108,26,HUE[i],false,5)
		label(NAMES[i],x+24,y+h-49,name_size,PAPER,false,0.15,6)
		panel(x+24,y+h-33,6,16,4,HUE[i])
		label(STYLE[i],x+39,y+h-17,16 if w<300 else 19,PAPER)
		for j in (3 if STYLE[i].length()<10 else 0): panel(x+w-48+j*11,y+h-29,6,13,4,Color(border,0.42+j*0.28))
	for i in 2:
		var x := 43 if i==0 else 936
		var c: Color = TEAM[i]
		if i==1 and campaign_mode:
			var ch := Campaign.chapter(campaign_chapter)
			var boss := Campaign.boss_stage(campaign_chapter)
			var cleared: bool = ch.id in cleared_chapters
			panel(x,633,455,88,13,Color(GOLD if cleared else c,0.12))
			panel(x,633,5,88,13,GOLD if cleared else c)
			label(ch.name + ("  ★" if cleared else ""),x+22,668,23,GOLD if cleared else PAPER)
			label("点此/←→ 切章" if not touch_ui else "点此切换章节",x+314,667,17,GREY)
			label("共%d关 · 终战BOSS：%s「%s」"%[ch.stages.size(), NAMES[boss.id], boss.title],x+22,704,18,Color("ff8fa3"))
			line(Vector2(x,725),Vector2(x+452,725),GOLD if cleared else c,2)
			continue
		var id: int = choices[i]
		var focused := select_side==i
		panel(x,633,455,88,13,Color(c,0.12 if focused else 0.04))
		panel(x,633,5,88,13,c)
		var tag := "1P" if i==0 else opponent()
		number(tag,x+33,668,30,c,false)
		label(NAMES[id],x+114,669,26,PAPER)
		if touch_ui: label("选角中" if focused else "点此切换",x+337,667,22,c if focused else GREY)
		else: label("A / D  选角" if i==0 else "← / →  选角",x+326,667,18,GREY)
		label(SKILLS[id]+"   /   "+ULT[id],x+30,704,21,PAPER)
		if focused: line(Vector2(x,725),Vector2(x+452,725),c,2)
	var over := START.has_point(pointer)
	panel(548,644,334,79,18,Color("cc5823"))
	panel(543,636,334,79,18,PAPER if over else GOLD)
	label("开始闯关" if campaign_mode else "开始对战",694,688,38,INK,true,0.15)
	for i in 3:
		var p := Vector2(789+i*15,662)
		line(p,p+Vector2(11,13),INK,5)
		line(p+Vector2(11,13),p+Vector2(-4,26),INK,5)
	if touch_ui:
		label("选择角色与章节开始闯关" if campaign_mode else "点头像选人，依次选择双方",64,770,24,GREY)
		button(Pad.PRACTICE,"满能量练习",false,27)
		option_buttons()
		return
	line(Vector2(44,747),Vector2(1390,747),Color("35384a"))
	label("TAB 模式    C 难度/章节    F3 配音    F1 招式表",45,780,17,GREY)
	label("T  满能量练习",646,780,19,PAPER if LAB.has_point(pointer) else GOLD,true)
	label("ENTER 开战  /  点击选角",796,780,17,GREY)
	option_buttons()

func meter(x: float,y: float,w: float,h: float,value: float,c: Color,side: int):
	if value<=0: return
	var d := 1-2*side
	var size := w*minf(1,value)
	panel(x if side==0 else x-size,y,size,h,h*0.28*d,c)

func hud():
	fade(Rect2(0,0,1440,183),Color(INK,0.96),Color(INK,0))
	fade(Rect2(0,660,1440,150),Color(INK,0),Color(INK,0.95))
	for f in sim.fighters:
		var i := f.side
		var d := 1-2*i
		var c: Color = TEAM[i]
		var base := 1440*i
		var x := base+d*136
		var face_x := 23 if i==0 else 1324
		panel(face_x-4,21,101,101,17*d,c)
		portrait(f.id,Rect2(face_x,25,93,93),17*d,0.05,Color.WHITE,(i==0)!=(f.id in [0,1,5,6,7,8,9,12,13,16,17,20,21,25]))
		var tag := "1P" if i==0 else opponent()
		number(tag,base+d*174,49,28,GOLD if f.boss else c)
		var display_name: String = (NAMES[f.id] + "·" + f.boss_title) if (f.boss and f.boss_title != "") else NAMES[f.id]
		var name_sz := 22 if display_name.length() > 7 else 30
		label(display_name,base+d*(222+display_name.length()*(11 if name_sz==22 else 15)),49,name_sz,GOLD if f.boss else PAPER,true,0.13,5)
		number(str(f.hp),base+d*590,48,26)
		meter(x-5*d,56,500,38,1,INK,i)
		meter(x,61,490,28,1,Color("442338"),i)
		meter(x,61,490,28,lost_hp[i]/float(f.max_hp),Color("f25331"),i)
		var hp := f.hp/float(f.max_hp)
		var bar_col: Color = (Color("c83cff") if f.phase == 1 else Color("ff2455")) if f.boss else (c if hp>0.23 else Color("ff542a"))
		meter(x,61,490,28,hp,bar_col,i)
		meter(x+6*d,62,490,7,hp,Color(PAPER,0.48),i)
		for j in range(1,10):
			var mark := x+j*49*d
			line(Vector2(mark,89),Vector2(mark+8*d,61),Color(INK,0.42))
		if f.boss:
			var mid_x := x + 245 * d
			line(Vector2(mid_x,58),Vector2(mid_x+8*d,92),GOLD,3)
		meter(x,100,275,8,1,INK,i)
		meter(x,100,275,8,f.guard/100.0,GOLD,i)
		for j in 2:
			var p := Vector2(base+d*(598-j*32),112)
			draw_set_transform(p,PI/4)
			draw_rect(Rect2(-9,-9,18,18),GOLD if j<sim.wins[i] else INK)
			draw_rect(Rect2(-9,-9,18,18),PAPER,false,2)
			draw_set_transform(Vector2.ZERO)
		if touch_ui:
			phone_energy(f)
		else:
			var m := base+45*d
			var ready := f.meter>=100
			if ready: glow(Vector2(m+d*195,741),286,Color(HUE[f.id],0.68),0.22)
			meter(m-d*4,729,398,26,1,INK,i)
			meter(m,733,390,18,1,Color("404055"),i)
			meter(m,733,390,18,f.meter/100.0,GOLD if ready else HUE[f.id],i)
			for j in range(1,4):
				var k := m+j*97.5*d
				line(Vector2(k,753),Vector2(k+d*6,732),INK,4)
			number("MAX" if ready else "%02d"%int(f.meter),base+483*d,754,35,GOLD if ready else PAPER,true,5)
			var bindings := "J 轻击    K 重击    L 冲刺    U 技能    I 奥义" if i==0 else "1 轻击    2 重击    3 冲刺    4 技能    5 奥义"
			if i==1 and vs_cpu:
				if f.boss:
					bindings = "FINAL BOSS   /   %s   (%s)"%[f.boss_title, "二阶段狂暴" if f.phase>=2 else "一阶段"]
				else:
					bindings = "CPU   /   "+LEVELS[difficulty]+"     "+STYLE[f.id]
			if i==1 and practice: bindings = "练习模式     R 复位     I 奥义     F3 语音:"+sound.lang_label()
			label(bindings,base+d*263,785,19,GOLD if f.boss else PAPER,true,0.0,3)
			if ready or f.mode in ["skill","super"]:
				var special: String = SKILLS[f.id] if f.mode=="skill" else ULT[f.id]
				var key := "I " if i==0 else ("" if vs_cpu else "5 ")
				label((key if ready else "")+special,base+d*221,717,25,GOLD,true,0.13,6)
		var status := f.status_text()
		if status!="": label(status,base+d*216,207 if touch_ui else 146,23,HUE[f.id],true,0.09,6)
		if practice and i==0:
			var ph := f.move_phase()
			if ph != "":
				var ph_col := GOLD if ph == "前摇" else (Color("ff5063") if ph == "判定" else Color("55e6ff"))
				label("%s  %d/%dF"%[ph, f.frame, f.duration], 220, 174 if touch_ui else 146, 22, ph_col, true, 0.08, 6)
		if f.combo>=2:
			var size := 76+maxi(0,12-f.combo_age*2)
			number(str(f.combo),base+d*133,263,size,GOLD,true,10)
			number("HITS",base+d*226,261,45,PAPER,true,9)
			number(str(f.combo_damage)+" DMG",base+d*177,294,25,PAPER,true,6)
	quad([Vector2(626,16),Vector2(814,16),Vector2(783,102),Vector2(657,102)],INK)
	line(Vector2(630,16),Vector2(810,16),GOLD,4)
	if practice: number("LAB",713,82,62,GOLD)
	else: number("%02d"%ceili(sim.clock/60.0),715,88,77,GOLD if sim.clock<600 else PAPER)
	if touch_ui: button(Pad.PAUSE,"暂停",false,26)
	else: label("ESC  暂停",720,130,17,PAPER,true,0.0,4)
	if campaign_mode and not practice:
		var ch := Campaign.chapter(campaign_chapter)
		var total := Campaign.stage_count(campaign_chapter)
		var st_label: String = ("FINAL BOSS · " + sim.fighters[1].boss_title) if sim.fighters[1].boss else ("第 %d / %d 关 · %s"%[campaign_stage+1, total, ch.group])
		label(st_label,720,194 if touch_ui else 156,18,GOLD if sim.fighters[1].boss else PAPER,true,0.08,5)
	if sim.intro>0:
		var round_id: int = sim.wins[0]+sim.wins[1]+1
		if sim.fighters[1].boss and round_id==1 and sim.intro>32:
			banner("FINAL BOSS",false)
			label("WARNING // " + NAMES[sim.fighters[1].id] + "「" + sim.fighters[1].boss_title + "」",720,486,28,Color("ff5063"),true,0.12,8)
		else:
			banner("ROUND  "+str(round_id) if sim.intro>32 else "FIGHT !",sim.intro>32)
	elif sim.ending>0 and not sim.finished:
		banner("DRAW" if sim.winner==-1 else ("TIME !" if sim.clock==0 else "K.O. !"),false)

func banner(title: String, white: bool):
	panel(335,300,731,145,51,Color(INK,0.78))
	panel(304,300,14,145,51,GOLD)
	panel(1080,300,14,145,51,GOLD)
	number(title,705,423,129,PAPER if white else GOLD,true,12)

func cinematic():
	var f: Game.Fighter = sim.fighters[sim.caster]
	var c: Color = HUE[f.id]
	var t := 1.0-float(sim.cutin)/Game.CUT
	var slide := maxf(0.0,0.17-t)*7700 - maxf(0.0,t-0.85)*9100
	if reduced: slide = 0
	draw_rect(SCREEN,Color(INK,0.76))
	draw_set_transform(Vector2(-slide,0),-0.037)
	draw_rect(Rect2(-60,239,1600,367),c)
	draw_rect(Rect2(-60,248,1600,348),INK)
	for i in 81:
		var y := 252+fmod(i*51.2,333)
		var w := fmod(i*229,577)+25
		var x := fposmod(i*538+t*1900,2100)-500
		spark(Vector2(x,y),Vector2.RIGHT,w,1+i%6,Color(c,0.27))
	portrait(f.id,Rect2(28+t*36,248,541,348),96,0.12,Color.WHITE,f.id in [2,3,4,10,11,14,15,18,19,22,23,24,26,27])
	panel(584+t*36,248,9,348,96,PAPER)
	draw_set_transform(Vector2.ZERO)
	number("RIFT   /   OVERDRIVE",995,337,48,c,true,5)
	label(ULT[f.id],1001,459,mini(76,int(622.0/ULT[f.id].length())),PAPER,true,0.16,11)
	line(Vector2(735,494),Vector2(1292,473),c,6)
	number(ROMAN[f.id]+"    //    100%",995,546,29)

func dialog(result: bool):
	draw_rect(SCREEN,Color(INK,0.77))
	panel(396,187,587,435,63,INK)
	panel(459,187,587,5,0,GOLD)
	var primary_text := "再战一局" if result else "继续对战"
	if result:
		if campaign_mode:
			var ch := Campaign.chapter(campaign_chapter)
			var total := Campaign.stage_count(campaign_chapter)
			if sim.winner == 0:
				if chapter_just_cleared:
					label("★ 章节制霸！",716,274,48,GOLD,true,0.14)
					label(ch.name + "  最终 BOSS 已击破",716,326,23,PAPER,true)
					number("%d   -   %d"%sim.wins,714,400,72)
					primary_text = "挑战下一章"
				else:
					var nxt := Campaign.stage_info(campaign_chapter, campaign_stage + 1)
					label("第 %d/%d 关通关！"%[campaign_stage+1, total],716,274,46,GOLD,true,0.14)
					var next_desc: String = ("终战 BOSS：" + NAMES[nxt.id] + "「" + str(nxt.get("title", "")) + "」") if nxt.get("boss", false) else ("下一关对手：" + NAMES[nxt.id])
					label(next_desc,716,326,23,Color("ff8fa3") if nxt.get("boss", false) else PAPER,true)
					number("%d   -   %d"%sim.wins,714,400,72)
					primary_text = "进入下一关"
			else:
				label("挑战失败 · 第 %d/%d 关"%[campaign_stage+1, total],716,282,42,Color("ff5063"),true,0.14)
				label(ch.name,716,330,22,GREY,true)
				number("%d   -   %d"%sim.wins,714,400,72)
				primary_text = "重试本关"
		else:
			var victor: String = ("1P" if sim.winner==0 else opponent())+"  "+NAMES[choices[sim.winner]]+"  获胜"
			label(victor,716,298,49,GOLD,true,0.14)
			number("%d   -   %d"%sim.wins,714,396,88)
	else:
		label("暂停对战",719,292,52,GOLD,true,0.14)
		label("轻击可接重击或技能，满能量释放奥义",720,357,22,PAPER,true)
		if touch_ui: button(Pad.RESTART,"重新开始",false,27)
		else: label("R 重新开始  /  F3 语音:"+sound.lang_label()+"  /  F11 全屏",720,399,19,GREY,true)
		draw_rect(Rect2(960,750,480,60),INK)
		option_buttons()
	button(Rect2(578,423,284,73) if touch_ui else RESUME,primary_text,pause_choice==0)
	button(Rect2(578,510,284,73) if touch_ui else QUIT,"返回选角",pause_choice==1)

func help():
	if touch_ui:
		phone_help()
		return
	draw_rect(SCREEN,Color(INK,0.93))
	label("招式表",123,127,56,GOLD,false,0.16)
	number("HOW TO PLAY",358,125,39,GREY,false)
	label("Q / E    "+CATEGORIES[category],684,120,24,GOLD)
	label("F3 配音("+sound.lang_label()+")   /   F11 全屏   /   Esc 返回",980,120,20,GREY)
	for i in 2:
		var y := 186+i*54
		number("1P" if i==0 else "2P",156,y+6,33,TEAM[i])
		label("A D  移动       W  跳跃      S  防御       J  轻击       K  重击       L  冲刺       U  技能       I  奥义" if i==0 else
			"← →  移动      ↑  跳跃      ↓  防御       1  轻击       2  重击       3  冲刺       4  技能       5  奥义",220,y+5,24)
	line(Vector2(118,273),Vector2(1314,273),GREY)
	for row in Cast.PAGES[category].size():
		var i: int = Cast.PAGES[category][row]
		var y: int = 283+row*66
		portrait(i,Rect2(125,y,67,57),9)
		label(NAMES[i],225,y+43,25,HUE[i])
		label(SKILLS[i]+"   /   "+ULT[i],378,y+30,19)
		label("技能前摇 %dF · 后摇 %dF"%[Cast.SKILL_STARTUP[i], Cast.skill_recovery(i)],378,y+54,15,GOLD)
		label(Cast.GUIDE[i],762,y+42,20,GREY)
	line(Vector2(118,620),Vector2(1314,620),GREY)
	label("连按三次轻击，或命中后接重击、技能。重击/技能前摇被打断触发【破招】(+15%伤害)；奥义最后16F后摇可确反。",128,670,21)
	label("关卡闯关共 6 章，每章终战为强化 BOSS（半血进入二阶段狂暴）。F3 切换日/中/英配音，F4 热重载 voice_pack 自定义语音包。",128,716,20,GOLD)

func phone_energy(f: Game.Fighter):
	var side := f.side
	var dir := 1-2*side
	var x := 1440*side+dir*140
	var c: Color = GOLD if f.meter>=100 else HUE[f.id]
	meter(x,122,275,17,1,Color("28233a"),side)
	meter(x,122,275,17,f.meter/100.0,c,side)
	for j in range(1,4):
		var mark := x+dir*j*68.75
		line(Vector2(mark,139),Vector2(mark+dir*4,122),INK,4)
	number("MAX" if f.meter>=100 else "%02d"%int(f.meter),x+dir*319,141,25,c,true,4)
	var special: String = ""
	if f.mode=="skill": special=SKILLS[f.id]
	elif f.mode=="super" or f.meter>=100: special=ULT[f.id]
	if special!="": label(special,x+dir*136,177,25,GOLD,true,0.09,5)

func phone_help():
	draw_rect(SCREEN,Color(INK,0.96))
	label("招式表",123,117,52,GOLD,false,0.14)
	button(Pad.PREVIOUS,"上一页",false,25)
	button(Pad.NEXT,"下一页",false,25)
	button(Pad.CLOSE,"返回选角",true,27)
	label(CATEGORIES[category],759,107,29,PAPER,true)
	label("摇杆左右移动，上推跳跃，下拉防御。连点轻击可追打，命中后可接重击或技能。",121,187,27)
	label("技能耗能 25，奥义耗能 100。冲刺起步可闪避，空中还能冲刺一次。",121,233,27,GOLD)
	for row in Cast.PAGES[category].size():
		var id: int = Cast.PAGES[category][row]
		var y: int = 263+row*96
		panel(106,y,1212,86,14,Color("1b2033"))
		portrait(id,Rect2(126,y+5,92,76),9)
		label(NAMES[id],244,y+51,30,HUE[id])
		label(SKILLS[id]+"   /   "+ULT[id],484,y+35,26,PAPER)
		label(Cast.GUIDE[id],484,y+70,25,GREY)
