extends RefCounted

const C = preload("res://scripts/roster.gd")
# Contact timeline, individual impact damage, range, vertical tolerance.
# Zones: at the locked target, melee relative to the caster, or forward beam.
enum { TARGET, CLOSE, BEAM }
const SKILL := {
	C.SHENRON: [[16,23,30], [46,46,59], TARGET,179,230],
	C.MIKASA: [[17,23], [72,89], CLOSE,247,194],
	C.LEVI: [[14,19,24], [47,49,57], CLOSE,264,217],
	C.ARMIN: [[20,27,34], [49,50,54], TARGET,172,340],
	C.TITAN: [[24], [172], CLOSE,262,181],
	C.KAKASHI: [[18,21], [65,94], CLOSE,256,172],
	C.SAKURA: [[22], [169], CLOSE,290,133],
	C.KURAMA: [[14,20,26], [48,50,56], CLOSE,735,182],
	C.WAVER: [[17,27], [54,69], TARGET,148,302],
	C.RIDER: [[18,23,28], [49,51,61], TARGET,175,194],
	C.KIRITSUGU: [[12,16,21], [47,43,57], CLOSE,310,176],
	C.KIREI: [[14,18,22], [43,47,52], TARGET,132,232]
}
const SUPER := {
	C.VEGETA: [[18,24,30,36,42,48,56], [46,46,46,46,46,46,119], BEAM,1500,207],
	C.GOHAN: [[15,23,31,39,47,56], [49,49,49,69,69,114], BEAM,1500,199],
	C.TRUNKS: [[21,25,29,33,37,41,45,56], [36,36,36,36,36,36,36,142], CLOSE,333,213],
	C.SHENRON: [[27,41,56], [71,77,134], TARGET,225,400],
	C.MIKASA: [[21,28,35,42,49,56], [51,51,51,51,51,134], TARGET,218,372],
	C.LEVI: [[17,21,25,29,33,37,41,45,49,56], [32,32,32,32,32,32,32,32,32,105], CLOSE,294,321],
	C.ARMIN: [[24,36,56], [102,127,173], TARGET,374,500],
	C.TITAN: [[23,38,56], [103,113,195], CLOSE,316,215],
	C.KAKASHI: [[18,25,32,39,46,56], [39,39,39,39,39,175], TARGET,214,424],
	C.SAKURA: [[24,39,56], [88,108,158], CLOSE,311,187],
	C.KURAMA: [[31,36,41,46,51,56], [78,42,42,42,42,158], TARGET,288,307],
	C.WAVER: [[18,35,56], [92,121,161], TARGET,240,266],
	C.RIDER: [[19,23,32,36,45,49,56], [48,42,48,42,48,42,125], BEAM,1500,186],
	C.KIRITSUGU: [[33,56], [134,223], BEAM,1500,155],
	C.IRISVIEL: [[17,24,31,38,45,56], [48,48,48,48,48,120], TARGET,231,319],
	C.KIREI: [[20,24,28,32,36,40,44,56], [32,34,32,34,32,34,32,173], CLOSE,268,191]
}
# First and last travel ticks, maximum speed and stopping distance in pixels.
const LUNGES := {
	C.MIKASA:[7,16,52,131], C.LEVI:[6,14,64,126], C.TITAN:[9,22,41,158],
	C.KAKASHI:[8,17,54,121], C.SAKURA:[9,21,38,138], C.KIRITSUGU:[6,11,92,162]
}
const FINISHERS := {
	C.TRUNKS:[11,20,122,130], C.LEVI:[10,17,148,128], C.TITAN:[11,22,93,157],
	C.SAKURA:[10,23,87,142], C.KIREI:[11,19,130,122]
}
const SHOTS := {C.VEGETA:24, C.GOHAN:37, C.TRUNKS:29, C.IRISVIEL:26}

static func move(f, foe):
	var ult: bool = f.mode=="super"
	if not ult and f.mode!="skill": return
	var t: int = f.frame
	var spec: Array = (FINISHERS if ult else LUNGES).get(f.id,[])
	if not spec.is_empty() and t>=spec[0] and t<=spec[1]:
		var gap: float = (f.target-f.x)*f.face-spec[3]
		f.vx = f.face*clampf(gap/(spec[1]+1-t),0,spec[2])
	if not ult and f.id==C.KIRITSUGU and t in [6,7,8,9,10,11]: f.ghost = 2
	if not ult and f.id==C.TITAN and t==7: f.armor = 22
	if ult and f.id==C.KAKASHI and t>=17 and t<=54 and foe.ghost==0 and absf(foe.x-f.target)<214:
		foe.vx = (f.target-foe.x)*0.16

static func strike(duel, f, foe, ult: bool):
	var t: int = f.frame
	if not ult and SHOTS.has(f.id):
		if t==11:
			duel.projectiles.append({"side":f.side,"id":f.id,"face":f.face,"x":f.x+70*f.face,"y":duel.FLOOR-118,"age":0})
		return
	if ult and f.id==C.SHENRON and t==27 and not f.spent_wish:
		f.wish = true
		f.spent_wish = true
		duel.emit("wish",f,f.x,f.y-216)
	if ult and f.id==C.SAKURA and t in [15,29,43]:
		var restored := mini(32,f.max_hp-f.hp)
		f.hp += restored
		if restored>0: duel.emit("heal",f,f.x,f.y-218,restored)
	var data: Array = (SUPER if ult else SKILL)[f.id]
	var i: int = data[0].find(t)
	if i<0: return
	var last: bool = i+1==data[0].size()
	var dx: float = (foe.x-f.x)*f.face
	var aimed: bool = data[2]==TARGET
	var valid: bool = absf(foe.x-f.target)<data[3] if aimed else dx>=0 and dx<data[3]
	var target: float = f.target if aimed else f.x+f.face*146
	var force := (1.85 if ult else 1.47) if last else 0.88
	match f.id:
		C.LEVI,C.TRUNKS,C.MIKASA,C.KIREI:
			if not (ult and f.id==C.MIKASA): duel.emit("rift",f,target,foe.y-127,0.58 if not last else 1.29)
		C.TITAN,C.SAKURA,C.ARMIN,C.KURAMA:
			if ult or f.id!=C.KURAMA: duel.emit("quake",f,target,duel.FLOOR,force)
		C.SHENRON,C.WAVER: duel.emit("pillar",f,target,duel.FLOOR,1.4 if ult else 0.76)
		C.KIRITSUGU: duel.emit("gun",f,f.x+f.face*101,f.y-141,1.7 if ult else 0.75)
	if ult and last: duel.emit("impact",f,target,duel.FLOOR-118,1.95)
	if not valid or duel.FLOOR-foe.y>=data[4]: return
	var push := (22.0 if ult else 16.0) if last else 0.8
	var launch := (-14.0 if ult else -8.0) if last else 0.0
	duel.contact(f,data[1][i],push,launch,force,ult)

static func on_hit(f, foe, ultimate: bool):
	if ultimate:
		if f.id==C.KIRITSUGU:
			foe.gain(-26)
			foe.sealed = 88
		if f.id==C.IRISVIEL: foe.bound = 97
	elif f.mode=="skill" and f.id==C.WAVER:
		foe.guard = maxf(1,foe.guard-21)
		foe.guard_wait = 93
