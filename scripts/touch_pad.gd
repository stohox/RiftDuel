extends RefCounted

# The engine converts physical coordinates to the 1440 x 810 playfield, including
# letterboxing. Keep hit tests and drawing on the same logical coordinates.
const G = preload("res://scripts/duel.gd")
const PAUSE := Rect2(652,103,136,68)
const RESET := Rect2(625,663,190,81)
const RESTART := Rect2(576,601,288,68)
const PREVIOUS := Rect2(505,60,128,72)
const NEXT := Rect2(889,60,128,72)
const CLOSE := Rect2(1120,60,195,72)
const PRACTICE := Rect2(554,726,332,67)
const VOICE := Rect2(760,726,180,67)
const SOUND := Rect2(950,726,193,67)
const FX := Rect2(1156,726,221,67)
const TABS := [Rect2(465,76,87,66),Rect2(554,76,118,66),Rect2(675,76,142,66),
	Rect2(820,76,118,66),Rect2(941,76,124,66),Rect2(1068,76,85,66)]
const STAGE := Rect2(1164,78,226,59)
const BUTTONS := [G.LIGHT,G.HEAVY,G.SKILL,G.SUPER,G.DASH]
const TITLES := ["轻击","重击","技能","奥义","冲刺"]
const SOLO := [Vector2(1126,723),Vector2(1260,711),Vector2(1191,599),Vector2(1331,566),Vector2(360,702)]
const PAIR := [Vector2(413,723),Vector2(542,716),Vector2(446,601),Vector2(580,591),Vector2(328,624)]
const HOLD := G.LEFT|G.RIGHT|G.BLOCK
var fingers := {}
var pair := false
var knob := [Vector2.ZERO,Vector2.ZERO]
var direction := [0,0]

func reset():
	fingers.clear()
	for side in 2:
		knob[side] = Vector2.ZERO
		direction[side] = 0

func center(side: int) -> Vector2:
	return Vector2(155 if side==0 else 1285,656)

func action_pos(side: int,index: int) -> Vector2:
	var p: Vector2 = PAIR[index] if pair else SOLO[index]
	return Vector2(1440-p.x,p.y) if side==1 else p

func radius(index: int) -> float:
	if pair: return [56,56,54,60,49][index]
	return [61,60,55,65,56][index]

func steer(side: int,p: Vector2) -> int:
	var offset := (p-center(side)).limit_length(91.0)
	knob[side] = offset
	var bits := 0
	if absf(offset.x)>27: bits |= G.RIGHT if offset.x>0 else G.LEFT
	if offset.y>36: bits |= G.BLOCK
	if offset.y< -39: bits |= G.JUMP
	var edge: int = bits & ~direction[side]
	direction[side] = bits
	return edge

func press(index: int,p: Vector2,edges: Array):
	release(index)
	for side in (2 if pair else 1):
		for i in BUTTONS.size():
			if p.distance_to(action_pos(side,i))<=radius(i)+6:
				fingers[index]=[side,BUTTONS[i]]
				edges[side] |= BUTTONS[i]
				return
		if p.distance_to(center(side))<=146 and not fingers.values().has([side,0]):
			fingers[index]=[side,0]
			edges[side] |= steer(side,p)
			return

func drag(index: int,p: Vector2,edges: Array):
	if not fingers.has(index): return
	var ref: Array = fingers[index]
	if ref[1]==0: edges[ref[0]] |= steer(ref[0],p)

func release(index: int):
	if not fingers.has(index): return
	var ref: Array = fingers[index]
	if ref[1]==0:
		direction[ref[0]]=0
		knob[ref[0]]=Vector2.ZERO
	fingers.erase(index)

func sample(edges: Array):
	for side in 2: edges[side] |= direction[side] & HOLD

func draw_pad(view):
	view.fade(Rect2(0,499,1440,311),Color(view.INK,0),Color(view.INK,0.97))
	for side in (2 if pair else 1):
		var tint: Color = view.TEAM[side]
		var p := center(side)
		view.draw_circle(p,126,Color(view.INK,0.52))
		view.ring(p,125,Color(tint,0.67),3)
		view.ring(p,65,Color(view.PAPER,0.23),2)
		for k in [-1,1]:
			var end := p+Vector2(k*110,0)
			for j in [-1,1]: view.line(end,end+Vector2(-k*23,j*18),view.PAPER,7)
		view.label("跳",p.x,p.y-78,31,view.PAPER,true,0.0,3)
		view.label("防",p.x,p.y+106,31,view.PAPER,true,0.0,3)
		var stick: Vector2 = p+knob[side]*0.76
		view.draw_circle(stick,47,Color(tint,0.28 if direction[side]==0 else 0.83))
		view.ring(stick,46,tint,4)
		view.draw_circle(stick,35,Color(view.PAPER,0.11))
		var meter: float = view.sim.fighters[side].meter
		for i in BUTTONS.size():
			var pos := action_pos(side,i)
			var r := radius(i)
			var active := fingers.values().has([side,BUTTONS[i]])
			var cost := [0,0,25,100,0][i] as int
			var col: Color = view.GOLD if i==3 else (tint if i in [1,2] else view.PAPER)
			var available := meter>=cost
			if not available: col=Color("a1a7b8")
			if active: r-=4
			if i==3 and available: view.glow(pos,r*1.65,Color(view.GOLD,0.48+0.15*sin(view.time*6)))
			view.draw_circle(pos,r,Color(view.INK,0.77))
			view.draw_circle(pos,r-5,Color(col,0.9 if active else (0.22 if i==3 and available else 0.08)))
			view.ring(pos,r,col,4 if available else 2)
			if cost>0 and not available:
				view.draw_arc(pos,r,-PI/2,-PI/2+TAU*meter/cost,48,view.GOLD if i==3 else tint,5,true)
			var text_color: Color = view.INK if active else col
			view.label(TITLES[i],pos.x,pos.y+(2 if cost>0 else 11),29 if pair else 32,text_color,true,0.09)
			if cost>0: view.number(str(cost),pos.x,pos.y+30,23,text_color)
	if view.practice: view.button(RESET,"练习复位",false,28)
