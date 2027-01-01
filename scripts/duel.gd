extends RefCounted

# One tick is one sixtieth of a second. All positions are measured at the feet.
const FLOOR := 662.0
const MIN_X := 95.0
const MAX_X := 1345.0
const LEFT := 1
const RIGHT := 2
const BLOCK := 4
const JUMP := 8
const LIGHT := 16
const HEAVY := 32
const SKILL := 64
const SUPER := 128
const DASH := 256
const Cast = preload("res://scripts/roster.gd")
const Signatures = preload("res://scripts/signatures.gd")
const SPEED := Cast.SPEED
const REACH := Cast.REACH
const POWER := Cast.POWER
const INTRO := 90
const CUT := 45
const ROUND := 99 * 60
const ULT_START := 11
const ULT_END := 56
const ULT_TOTAL := 73
const SKILL_COST := 25
const MAX_HP := 1000
const MOVES := ["", "jab", "cross", "kick"]

class Fighter:
	var side: int
	var id: int
	var x: float
	var y := FLOOR
	var face: int
	var vx := 0.0
	var vy := 0.0
	var max_hp := MAX_HP
	var hp := MAX_HP
	var boss := false
	var phase := 1
	var boss_title := ""
	var dmg_scale := 1.0
	var meter := 55.0
	var guard := 100.0
	var guard_wait := 0
	var mode := "idle"
	var frame := 0
	var duration := 0
	var combo := 0
	var combo_age := 0
	var combo_damage := 0
	var queue := 0
	var buffer := 0
	var dash_wait := 0
	var target := 0.0
	var connected := false
	var air_dash := true
	var ghost := 0
	var flash := 0
	var wish := false
	var spent_wish := false
	var armor := 0
	var bound := 0
	var sealed := 0

	func status_text() -> String:
		if bound>0: return "银丝束缚"
		if sealed>0: return "回能封印"
		if armor>0: return "硬质化"
		if wish: return "复生待命"
		if boss and phase>=2: return "BOSS 狂暴"
		return ""

	func move_phase() -> String:
		match mode:
			"jab","cross","kick":
				if frame < 4: return "前摇"
				if frame < 9: return "判定"
				return "后摇"
			"heavy":
				if frame < 11: return "前摇"
				if frame < 16: return "判定"
				return "后摇"
			"skill":
				if frame < Cast.SKILL_STARTUP[id]: return "前摇"
				if frame <= Cast.SKILL_ACTIVE_END[id]: return "判定"
				return "后摇"
			"super":
				if frame < ULT_START: return "前摇"
				if frame <= ULT_END: return "判定"
				return "后摇"
		return ""

	func is_startup() -> bool:
		if mode == "heavy": return frame < 11
		if mode == "skill": return frame < Cast.SKILL_STARTUP[id]
		return false

	func _init(slot: int, character: int, cfg: Dictionary = {}):
		side = slot
		id = character
		x = [415.0,1025.0][slot]
		face = 1 - slot * 2
		if cfg.get("boss", false):
			boss = true
			max_hp = int(cfg.get("hp", 1450))
			hp = max_hp
			dmg_scale = float(cfg.get("dmg_scale", 1.12))
			boss_title = str(cfg.get("title", ""))

	func state(next: String, length: int = 0):
		mode = next
		frame = 0
		duration = length
		connected = false

	func grounded() -> bool:
		return y >= FLOOR

	func pose() -> int:
		match mode:
			"jab","cross","kick","heavy":
				var wind := 4 if mode != "heavy" else 11
				if frame < wind: return 4
				if frame >= duration-5: return 1
				return {"jab":5,"cross":6,"kick":7,"heavy":6}[mode]
			"guard","blockstun": return 8
			"hurt","broken","ko": return 9
			"dash": return 3
			"skill":
				if frame < mini(8, Cast.SKILL_STARTUP[id]): return 4
				if frame > Cast.SKILL_ACTIVE_END[id] and frame >= duration - 6: return 1
				return Cast.SKILL_POSE[id]
			"super":
				if frame < ULT_START: return 4
				if frame > ULT_END: return 1
				if id == 2: return 10 if frame < 30 else 6
				if id == Cast.SASUKE and frame < 23: return 3
				if id in [Cast.TITAN,Cast.SAKURA] and frame<56: return 4 if frame%16<6 else 6
				if id==Cast.TRUNKS and frame>=46: return 11
				if id==Cast.KIREI and frame>=47: return 6
				if id in [Cast.LANCER,Cast.BERSERKER,Cast.TRUNKS,Cast.LEVI,Cast.KIREI]: return 5 if (frame/6)%2 else 6
				return Cast.ULT_POSE[id]
		if not grounded(): return 10
		if mode == "walk": return [2,3,2,1][(frame / 6) % 4]
		return int((frame / 25) % 2)

	func gain(value: float):
		if sealed==0 or value<0: meter = clampf(meter + value,0,100)

	func input_buffer(buttons: int):
		for key in [SUPER,SKILL,HEAVY,LIGHT,DASH,JUMP]:
			if buttons & key:
				queue = key
				buffer = 9
				return

var fighters: Array[Fighter] = []
var projectiles := []
var events := []
var wins := [0,0]
var cpu := true
var level := 1
var ticks := 0
var clock := ROUND
var intro := INTRO
var freeze := 0
var cutin := 0
var caster := 0
var ending := 0
var winner := -1
var finished := false
var ai_timer := 0
var ai_held := 0
var boss_cfg := {}
var rng := RandomNumberGenerator.new()
var _hits := []

func start(a: int, b: int, vs_cpu: bool, difficulty: int, ai_seed: int = 1, p2_cfg: Dictionary = {}):
	cpu = vs_cpu
	level = difficulty
	boss_cfg = p2_cfg.duplicate()
	rng.seed = ai_seed
	wins = [0,0]
	ticks = 0
	fighters = [Fighter.new(0,a),Fighter.new(1,b,boss_cfg)]
	new_round()

func new_round():
	fighters = [Fighter.new(0,fighters[0].id),Fighter.new(1,fighters[1].id,boss_cfg)]
	projectiles.clear()
	events.clear()
	clock = ROUND
	intro = INTRO
	freeze = 0
	cutin = 0
	ending = 0
	winner = -1
	finished = false
	ai_timer = 0
	ai_held = 0

func emit(kind: String, f: Fighter, x: float, y: float, scale := 1.0):
	events.append({"type":kind,"side":f.side,"id":f.id,"pos":Vector2(x,y),"size":scale,"face":f.face})

func ai() -> int:
	ai_timer -= 1
	if ai_timer > 0: return ai_held
	var f := fighters[1]
	var foe := fighters[0]
	var d := absf(foe.x-f.x)
	var enraged := f.boss and f.phase >= 2
	ai_timer = rng.randi_range([17,10,6][level],[31,20,13][level])
	if enraged: ai_timer = maxi(4, ai_timer - 2)
	var forward := LEFT if f.x > foe.x else RIGHT
	var back := RIGHT if forward == LEFT else LEFT
	var danger := (foe.mode == "super" or (foe.mode == "skill" and d < 550) or
		(d < 260 and foe.mode in ["jab","cross","kick","heavy"]))
	for p in projectiles:
		if p.side == 0 and absf(p.x-f.x) < 410: danger = true
	ai_held = 0
	var roll := rng.randf()
	var guard_rate: float = [0.15,0.42,0.72][level] + (0.08 if f.boss else 0.0)
	if danger and roll < guard_rate and f.guard > 14:
		ai_held = BLOCK
		return BLOCK
	if rng.randf() < ([0.29,0.11,0.025][level] * (0.5 if enraged else 1.0)): return 0
	if f.meter >= 100 and d < 835 and rng.randf() < (0.85 if enraged else 0.7): return SUPER
	if d > REACH[f.id]-8:
		var skill_rate: float = [0.16,0.26,0.31][level] + (0.14 if enraged else (0.05 if f.boss else 0.0))
		if f.meter >= 25 and f.meter < 92 and d < Cast.SKILL_RANGE[f.id] and roll < skill_rate:
			return SKILL
		ai_held = forward
		if roll > 0.87: return forward | JUMP
		if roll > 0.66 and d > 350: return forward | DASH
		return forward
	if foe.mode == "guard" and roll < 0.75: return HEAVY
	if roll < 0.16:
		ai_held = back
		return back
	if roll < 0.52: return HEAVY
	return LIGHT

func step(one: int, two: int):
	events.clear()
	if finished: return
	ticks += 1
	if ending > 0:
		ending += 1
		for f in fighters:
			f.frame += 1
			physics(f)
		if ending > 125:
			if winner >= 0 and wins[winner] >= 2: finished = true
			else: new_round()
		return
	if intro > 0:
		intro -= 1
		for f in fighters: f.frame += 1
		if intro == 32: emit("fight",fighters[0],720,380)
		return
	fighters[0].input_buffer(one)
	if not cpu: fighters[1].input_buffer(two)
	if cutin > 0:
		cutin -= 1
		return
	if freeze > 0:
		freeze -= 1
		return
	if cpu:
		two = ai()
		fighters[1].input_buffer(two)
	clock -= 1
	_hits.clear()
	for f in fighters:
		var other := fighters[1-f.side]
		advance(f,other,one if f.side == 0 else two)
		physics(f)
	separate()
	for f in fighters: attack(f,fighters[1-f.side])
	shots()
	# Queue both sides' contacts before applying hit stun to allow simultaneous hits.
	for h in _hits: resolve(h)
	if fighters[0].hp == 0 or fighters[1].hp == 0 or clock == 0:
		var r0 := float(fighters[0].hp) / float(fighters[0].max_hp)
		var r1 := float(fighters[1].hp) / float(fighters[1].max_hp)
		var diff := r0 - r1
		winner = -1 if absf(diff) < 0.0001 else int(diff < 0)
		if winner != -1: wins[winner] += 1
		ending = 1
		cutin = 0
		freeze = 0
		projectiles.clear()
		for f in fighters:
			f.state("ko" if f.hp == 0 else "idle")
		emit("finish",fighters[0],720,360)

func advance(f: Fighter, foe: Fighter, keys: int):
	f.frame += 1
	f.ghost = maxi(0,f.ghost-1)
	f.flash = maxi(0,f.flash-1)
	f.armor = maxi(0,f.armor-1)
	f.sealed = maxi(0,f.sealed-1)
	f.bound = maxi(0,f.bound-1)
	f.dash_wait = maxi(0,f.dash_wait-1)
	f.combo_age += 1
	if f.combo_age > 38:
		f.combo = 0
		f.combo_damage = 0
	if f.guard_wait > 0: f.guard_wait -= 1
	elif f.mode != "guard": f.guard = minf(100,f.guard + (0.95 if f.boss and f.phase >= 2 else 0.58))
	f.gain(0.041 * (2.2 if f.boss and f.phase >= 2 else 1.0))
	if f.duration > 0 and f.frame >= f.duration:
		if f.mode == "broken": f.guard = 70
		f.state("idle")
	if f.buffer <= 0: f.queue = 0
	else: f.buffer -= 1
	var chain := f.mode in ["jab","cross","kick","heavy"] and f.connected and f.frame >= 8
	var free := f.mode in ["walk","idle","guard"]
	if not free and not chain: return
	var direction := int(bool(keys & RIGHT))-int(bool(keys & LEFT))
	if absf(foe.x-f.x)>1: f.face = 1 if foe.x>f.x else -1
	if free and keys & BLOCK and f.grounded():
		if f.mode != "guard": f.state("guard")
		f.vx = 0
		return
	var command := f.queue
	if command == SUPER and f.meter >= 100 and f.grounded() and cutin == 0 and foe.mode != "super":
		f.gain(-100)
		f.state("super",ULT_TOTAL)
		f.target = foe.x
		f.vx = 0
		cutin = CUT
		caster = f.side
		emit("cut",f,f.x,f.y-130)
	elif command == SKILL and f.meter >= SKILL_COST and f.grounded():
		f.gain(-SKILL_COST)
		f.state("skill",Cast.SKILL_FRAMES[f.id])
		if f.boss and f.phase >= 2:
			f.armor = maxi(f.armor, 10)
		f.target = foe.x
		f.vx = 0
		emit("charge",f,f.x+f.face*48,f.y-138)
	elif command == HEAVY and (free or f.mode != "heavy"):
		f.state("heavy",34)
		f.vx = direction*3.5
	elif command == LIGHT and (free or f.mode in ["jab","cross"]):
		var next := 2 if f.mode == "jab" else (3 if f.mode == "cross" else 1)
		f.state(MOVES[next],24 if next == 3 else 18)
		f.vx = f.face * (6.0 if chain else 3.0)
	elif free and command == DASH and f.bound==0 and f.dash_wait <= 0 and f.air_dash:
		f.state("dash",13)
		f.dash_wait = 36
		f.ghost = 8
		f.vx = (f.face if direction == 0 else direction) * 22.5
		if not f.grounded(): f.air_dash = false
		f.vy = 0
		emit("dash",f,f.x,f.y-45)
	elif free and command == JUMP and f.grounded():
		f.vy = -19.2
		f.vx = direction*SPEED[f.id]
		f.state("idle")
		emit("dust",f,f.x,f.y)
	else:
		if not free: return
		var motion := "idle" if direction == 0 else "walk"
		if f.mode != motion: f.state(motion)
		f.vx = move_toward(f.vx,direction*SPEED[f.id],4.0 if f.grounded() else 1.5)
		if (command == SKILL and f.meter < 25) or (command == SUPER and f.meter < 100):
			emit("empty",f,f.x,f.y-245)
			f.queue = 0
		return
	f.queue = 0

func physics(f: Fighter):
	if f.id>=Cast.VEGETA: Signatures.move(f,fighters[1-f.side])
	if f.mode == "skill" and f.id in [Cast.KITE,Cast.EREN,Cast.LANCER] and f.frame >= 8 and f.frame < 20:
		f.vx = f.face*(32.0 if f.id==Cast.KITE else 35.0)
	if f.mode == "super" and f.id in [Cast.SASUKE,Cast.LANCER] and f.frame in range(11,24):
		# Stop at striking distance from the position locked at cast time.
		var remaining := (f.target-f.x)*f.face-123
		f.vx = f.face*clampf(remaining/(24-f.frame),0,100)
	if f.mode == "super" and f.id == 2:
		if f.frame == 11: f.vy = -21.5
		if f.frame == 30: f.vy = 16
		if f.frame >= 30 and f.frame < 42: f.vx = (f.target-f.x)*0.23
	f.x = clampf(f.x + f.vx,MIN_X,MAX_X)
	if f.mode != "dash": f.vx *= 0.78 if f.grounded() else 0.94
	if not f.grounded() or f.vy != 0:
		f.y += f.vy
		f.vy += 0.84
		if f.y >= FLOOR:
			f.y = FLOOR
			f.vy = 0
			f.air_dash = true
			emit("dust",f,f.x,FLOOR)

func separate():
	var a := fighters[0]
	var b := fighters[1]
	if absf(a.y-b.y) > 156: return
	var dist := b.x-a.x
	if absf(dist) < 113:
		var first := a if dist >= 0 else b
		var second := b if dist >= 0 else a
		first.x = clampf((first.x+second.x-113)/2,MIN_X,MAX_X-113)
		second.x = first.x+113

func contact(f: Fighter, damage: int, push: float, launch := 0.0, impact := 1.0, ultimate := false):
	_hits.append({"side":f.side,"dmg":damage,"push":push,"launch":launch,"force":impact,"super":ultimate})

func attack(f: Fighter, foe: Fighter):
	var t := f.frame
	var d := (foe.x-f.x)*f.face
	var height := absf(foe.y-f.y)
	match f.mode:
		"jab","cross","kick","heavy":
			var hard := f.mode == "heavy"
			var active := 11 if hard else 4
			var reach: float = REACH[f.id]+(72 if hard else (44 if f.mode != "jab" else 0))
			if t == active:
				emit("swing",f,f.x+f.face*70,f.y-122,1.45 if hard else 0.94)
				if hard: f.vx = f.face * 8
			if not f.connected and t >= active and t < active+5 and d >= -18 and d < reach and height < (174 if hard else 139):
				var finish := hard or f.mode == "kick"
				contact(f,roundi({"jab":49,"cross":56,"kick":78,"heavy":116}[f.mode] * POWER[f.id]),16 if finish else 3.8,-10 if finish else 0,1.52 if finish else 0.85)
				f.connected = true
		"skill":
			if t == 9: emit("release",f,f.x+f.face*90,f.y-133)
			if f.id>=Cast.VEGETA:
				Signatures.strike(self,f,foe,false)
				return
			match f.id:
				Cast.SOL,Cast.MIST,Cast.GOKU,Cast.NARUTO,Cast.SASUKE,Cast.SABER,Cast.BERSERKER:
					if t == 9 or (f.id in [Cast.MIST,Cast.NARUTO] and t == 18):
						projectiles.append({"side":f.side,"id":f.id,"face":f.face,"x":f.x+70*f.face,"y":FLOOR-118,"age":0,"last":t==18})
				Cast.KITE,Cast.EREN,Cast.LANCER:
					if t in [10,15,20] and d >= 0 and d < 242 and height < 190:
						if f.id != Cast.KITE: emit("rift",f,foe.x,foe.y-125,0.51)
						contact(f,51,7 if t<20 else 19,-13 if t==20 else 0,1.18)
				Cast.GIL:
					if t in [17,23,29] and absf(foe.x-f.target)<149:
						contact(f,54,14 if t==29 else 1,-8 if t==29 else 0,1.12)
				3:
					if t == 22:
						emit("pillar",f,f.target,FLOOR,1.7)
						if absf(foe.x-f.target) < 143: contact(f,163,11,-16,1.7)
		"super":
			if t == ULT_START: emit("blast",f,f.x+f.face*86,f.y-135,2.0)
			if t < ULT_START or t > ULT_END: return
			if f.id>=Cast.VEGETA:
				Signatures.strike(self,f,foe,true)
				return
			var end := t == ULT_END
			match f.id:
				Cast.SOL,Cast.GOKU:
					if (t-11)%9 == 0 and d >= 0 and height < 199:
						contact(f,103 if end else 53,22 if end else 1.6,-12 if end else 0,1.5 if end else 0.8,true)
				Cast.NARUTO:
					if t in [23,28,33,38,43,48,56] and absf(foe.x-f.target)<222:
						contact(f,122 if end else 43,22 if end else 0.8,-15 if end else 0,1.7 if end else 0.86,true)
				Cast.EREN:
					if t in [24,36,56] and absf(foe.x-f.target)<245:
						contact(f,202 if end else 92,24 if end else 2,-18 if end else 0,2.25 if end else 1.55,true)
				Cast.SASUKE:
					if t in [23,29,35,41,47,56] and d>=0 and d<315 and height<186:
						contact(f,147 if end else 46,24 if end else 1.2,-10 if end else 0,1.62 if end else 1.0,true)
				Cast.SABER:
					if t in [22,30,38,46,56] and d>=0 and height<225:
						contact(f,140 if end else 61,26 if end else 1.0,-15 if end else 0,1.5,true)
				Cast.GIL:
					if t in [14,20,26,32,38,44,50,56] and absf(foe.x-f.target)<226:
						contact(f,97 if end else 41,22 if end else 1,-11 if end else 0,1.2,true)
				Cast.LANCER:
					if t in [23,27,31,35,39,43,47,51,56] and d>=0 and d<369:
						contact(f,113 if end else 33,18 if end else 1,-16 if end else 0,1.02,true)
				Cast.BERSERKER:
					if t in [11,18,25,32,39,46,56]:
						emit("rift",f,f.target,FLOOR-110,2.0 if end else 1.04)
						if absf(foe.x-f.target)<217: contact(f,132 if end else 43,24 if end else 1.2,-12 if end else 0,1.4,true)
				1:
					if t in [11,17,23,29,35,41,47,56]:
						emit("rift",f,f.target,foe.y-113,2.0 if end else 1.0)
						if absf(foe.x-f.target)<245:
							contact(f,86 if end else 41,19 if end else 1,-14 if end else 0,1.2,true)
				2:
					if t in [11,19,27,35,43,56]:
						emit("rift",f,f.target,FLOOR-110,1.6)
						if absf(foe.x-f.target)<264: contact(f,148 if end else 47,25 if end else 1,-17 if end else 0,2.1 if end else 0.99,true)
				3:
					if t in [16,24,32,40,48,56]:
						emit("pillar",f,f.target,FLOOR,2.6 if end else 1.2)
						if absf(foe.x-f.target)<213: contact(f,120 if end else 52,21 if end else 1,-15 if end else 0,1.4,true)

func shots():
	for i in range(projectiles.size()-1,-1,-1):
		var p: Dictionary = projectiles[i]
		var owner := fighters[p.side]
		var foe := fighters[1-p.side]
		var speed: int = {Cast.SOL:18,Cast.GOKU:30,Cast.SASUKE:17,Cast.BERSERKER:20}.get(p.id,Signatures.SHOTS.get(p.id,24))
		p.x += p.face*speed
		p.age += 1
		if absf(foe.x-p.x) < 81 and foe.y > FLOOR-165:
			match p.id:
				Cast.MIST,Cast.NARUTO: contact(owner,77,14 if p.last else 2,-8 if p.last else 0,1.05)
				Cast.VEGETA: contact(owner,161,21,-8,1.65)
				Cast.GOHAN: contact(owner,143,15,-6,1.25)
				Cast.TRUNKS: contact(owner,151,17,-9,1.38)
				Cast.IRISVIEL: contact(owner,132,9,-5,1.14)
				Cast.GOKU: contact(owner,134,15,-5,1.3)
				Cast.SASUKE: contact(owner,161,16,-8,1.6)
				Cast.SABER: contact(owner,142,19,-12,1.42)
				Cast.BERSERKER: contact(owner,159,21,-8,1.65)
				_: contact(owner,147,17,-7,1.55)
			projectiles.remove_at(i)
		elif p.x < -70 or p.x > 1510: projectiles.remove_at(i)

func resolve(hit: Dictionary):
	var f := fighters[hit.side]
	var foe := fighters[1-hit.side]
	# Super invulnerability lasts through startup & active frames (0..ULT_END); recovery (57..72) is punishable.
	if foe.ghost > 0 or (foe.mode == "super" and foe.frame <= ULT_END): return
	var defend := foe.mode in ["guard","blockstun"]
	var dmg: int = roundi(hit.dmg * f.dmg_scale)
	var dir := signf(foe.x-f.x)
	var pos := Vector2(foe.x-dir*42,foe.y-130)
	if foe.armor>0 and not hit.super:
		foe.hp = maxi(1,foe.hp-roundi(dmg*0.26))
		emit("block",foe,pos.x,pos.y)
		return
	var countered := false
	if defend:
		foe.guard -= dmg*0.38
		foe.guard_wait = 65
		if foe.guard > 0:
			foe.state("blockstun",10)
			foe.vx = dir*hit.push*0.36
			foe.hp = maxi(1,foe.hp-roundi(dmg*0.09))
			foe.gain(5)
			emit("block",f,pos.x,pos.y)
			freeze = 3
			return
		foe.guard = 0
		foe.state("broken",48)
		emit("break",f,pos.x,pos.y,1.7)
	else:
		countered = foe.is_startup()
		if countered:
			dmg = roundi(dmg * 1.15)
			emit("counter",f,pos.x,pos.y-36,1.35)
		foe.state("hurt",(21 if countered else 17) if hit.force >= 1.2 else (18 if countered else 14))
	foe.hp = maxi(0,foe.hp-dmg)
	Signatures.on_hit(f,foe,hit.super)
	if foe.hp==0 and foe.wish:
		foe.wish = false
		foe.hp = 158
		foe.ghost = 46
		emit("revive",foe,foe.x,foe.y-167)
	if foe.boss and foe.phase == 1 and foe.hp > 0 and foe.hp <= foe.max_hp / 2:
		foe.phase = 2
		foe.dmg_scale = 1.18
		foe.ghost = maxi(foe.ghost, 24)
		foe.guard = 100.0
		foe.gain(35)
		emit("enrage",foe,foe.x,foe.y-140,2.0)
		freeze = maxi(freeze, 12)
	foe.flash = 5
	foe.vx = dir*hit.push
	if hit.launch != 0: foe.vy = hit.launch
	foe.gain(dmg*0.143)
	if not hit.super: f.gain(dmg*0.145)
	f.combo_age = 0
	f.combo += 1
	f.combo_damage += dmg
	emit("hit",f,pos.x,pos.y,hit.force)
	freeze = maxi(freeze,(3 if hit.super else roundi(hit.force*5)) + (3 if countered else 0))
