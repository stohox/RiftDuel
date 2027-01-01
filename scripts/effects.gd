extends "res://scripts/art.gd"

var effects := []
var shake := 0.0
var flare := 0.0
var zoom := 1.0
var cam_x := 720.0
var reduced := false
var lost_hp := [1000.0,1000.0]

func reset_fx():
	effects.clear()
	shake = 0
	flare = 0
	zoom = 1
	cam_x = 720
	if sim.fighters.size() >= 2:
		lost_hp = [float(sim.fighters[0].max_hp), float(sim.fighters[1].max_hp)]
	else:
		lost_hp = [1000.0, 1000.0]

func advance_fx():
	shake *= 0.78
	flare *= 0.7
	for i in range(effects.size()-1,-1,-1):
		effects[i].age += 1
		if effects[i].age >= effects[i].life: effects.remove_at(i)
	for e in sim.events:
		sound.cue(e.type,e.size)
		if e.type == "charge": sound.play_voice(e.side, e.id, "skill")
		elif e.type == "cut": sound.play_voice(e.side, e.id, "ult")
		elif e.type == "enrage": sound.play_voice(e.side, e.id, "ult")
		if e.type == "rift": e.angle = sim.ticks*1.33
		var life: int = {"quake":23,"wish":32,"revive":50,"heal":23,"impact":19,"gun":11,"pillar":23,"hit":19,"rift":14,"empty":37,"dust":17,"swing":10,"break":33,"block":14,"counter":28,"enrage":48}.get(e.type,0)
		if life: effects.append({"data":e,"age":0,"life":life})
		if e.type in ["hit","break","blast","finish","block","quake","impact","gun","counter","enrage"]:
			shake = maxf(shake,e.size*9.0)
			flare = maxf(flare,0.11*e.size)
	for f in sim.fighters:
		lost_hp[f.side] = maxf(f.hp,lost_hp[f.side]-4.4) if f.flash==0 else lost_hp[f.side]
		var rushing := f.mode in ["skill","super"] and f.id in [Cast.KITE,Cast.EREN,Cast.SASUKE,Cast.LANCER,Cast.MIKASA,Cast.LEVI,Cast.KAKASHI,Cast.TITAN,Cast.KIRITSUGU,Cast.TRUNKS,Cast.SAKURA,Cast.KIREI] and absf(f.vx)>2
		if (f.mode=="dash" or rushing) and sim.ticks%2==0 and not sim.cutin:
			var ghost := {"type":"trail","face":f.face,"id":f.id,"pose":f.pose(),"pos":Vector2(f.x,f.y)}
			effects.append({"data":ghost,"age":0,"life":10})
	var a: Game.Fighter = sim.fighters[0]
	var b: Game.Fighter = sim.fighters[1]
	var focus := (a.x+b.x)*0.5
	var target_zoom := clampf(1.0+(870-absf(a.x-b.x))*0.00021,1.0,1.14)
	if sim.ending>0 or sim.cutin>0: target_zoom += 0.06
	zoom = lerpf(zoom,1.0 if reduced else target_zoom,0.085)
	cam_x = lerpf(cam_x,focus,0.13)

func environment():
	if harbor:
		draw_texture_rect(PORT,Rect2(-16,-9,1472,828),false)
		for i in (58 if touch_ui else 146):
			var pos := Vector2(fposmod(i*151.12-time*302,1510)-42,fposmod(i*96.43+time*997,850)-30)
			line(pos,pos+Vector2(-6,22),Color(0.76,0.92,1,0.10+i%3*0.06),1.1)
		for i in 29:
			var ratio := fposmod(i*0.722+time*1.78,1)
			ring(Vector2(fposmod(i*457.3,1440),590+fposmod(i*76.1,214)),3+ratio*32,Color(0.56,0.9,1,0.66*(1-ratio)),2,0.15)
		return
	draw_texture_rect(BG,Rect2(-16,-9,1472,828),false)
	# Foreground maple leaves at varied distances from the camera.
	for i in 42:
		var x := fposmod(i*512.1+time*(35+i%5*17),1550)-60
		var y := fposmod(i*138.5+time*(26+i%9*3),790)-20
		var dir := Vector2.from_angle(i*3+time*2.2)
		var p := Vector2(x+16*sin(y*0.019),y)
		var c := Color("f95632",0.85) if i%3 else Color("ffcf6b",0.9)
		spark(p,dir,5+i%8,absf(sin(i+time*3))*3+0.4,c)
		if i%3==1: spark(p,dir.rotated(-0.6),5,2,c)

func ring(p: Vector2,r: float,c: Color, width:=2.0,ratio:=1.0):
	draw_set_transform_matrix(camera*Transform2D(0,Vector2(1,ratio),0,p))
	draw_arc(Vector2.ZERO,r,0,TAU,70,c,width,true)
	draw_set_transform_matrix(camera)

func glyph(p: Vector2,r: float,c: Color):
	glow(p,r*1.5,Color(c,0.4))
	ring(p,r,c,3)
	ring(p,r*0.84,Color.WHITE,1.4)
	for i in 12:
		var a := Vector2.from_angle(i*TAU/12+time*1.2)
		line(p+a*r,p+a.rotated(PI*2/3)*r,Color(c,0.8),1.8)
		spark(p+a*r,a,16,4,Color.WHITE)

func blade(p: Vector2,dir: Vector2,length: float,w: float,c: Color):
	var n := dir.orthogonal()
	var hilt := p-dir*length
	glow(hilt,w*6,c)
	line(p,hilt,Color(c,0.3),w*3)
	quad([p,p-dir*length*0.22+n*w,p-dir*length,p-dir*length*0.22-n*w],c)
	quad([p,p-dir*length*0.23+n*w*0.55,hilt,p-dir*length*0.23-n*w*0.55],PAPER)
	for signum in [-1,1]:
		var edge: Vector2 = n*w*signum
		quad([hilt-dir*w,hilt+edge*1.8,hilt+edge*3.4+dir*w,hilt+dir*w*0.48],GOLD)
	line(hilt,hilt-dir*w*3,PAPER,w*0.7)
	draw_circle(hilt,w*0.72,c)
	draw_circle(hilt,w*0.45,PAPER)

func plasma(origin: Vector2,dir: Vector2,radius: float,c: Color):
	# Turbulent outer stream, hot core and two independently moving filaments.
	var layers := [3.4,2.7,2.15,1.9,1.65,1.39,1.18,1.0,0.8,0.54]
	var colors := [Color(c,0.055),Color(c,0.09),Color(c,0.22),Color(c,0.29),
		Color(c.darkened(0.17),0.73),c,c.lightened(0.28),c.lightened(0.52),c.lightened(0.77),Color.WHITE]
	for k in layers.size():
		var points := PackedVector2Array()
		for signum in [1,-1]:
			for j in 57:
				var i := j if signum==1 else 56-j
				var phase: float = i*0.76-time*27+k*1.57+signum
				var n := 0.105*sin(phase)+0.07*cos(phase*3.1)+0.12*sin(phase*0.47)
				var width: float = radius*layers[k]*(0.68+i*0.011+n)
				points.append(origin+dir*27*i+Vector2(0,width*signum))
		draw_colored_polygon(points,colors[k])
	for signum in [-1,1]:
		var last := origin
		for i in range(1,54):
			var s: float = sin(i*11.3+time*31.7+signum)+sin(i*1.54-time*19.6)
			var pt: Vector2 = origin+dir*i*28+Vector2(0,radius*signum*(1.8+0.52*s))
			line(last,pt,Color(c,0.69),8)
			line(last,pt,Color.WHITE,2.4)
			last = pt

func streak(p: Vector2,dir: Vector2,l: float,w: float,c: Color):
	for k in [4.0,1.5,0.5]:
		var half: Vector2 = dir.orthogonal()*w*k
		var color := Color(c,0.21) if k>2 else (c if k>1 else Color.WHITE)
		quad([p+half,p+dir*l,p-half,p-dir*l*0.8],color)

func charge(p: Vector2,c: Color,r: float):
	glow(p,3.7*r,c)
	for i in 10:
		var v := Vector2.from_angle(i*2.4+time*3)
		var dist := fposmod(i*0.22-time*2.8,1)
		spark(p+v*dist*r*3,v,dist*r,2,Color.WHITE)
	ring(p,r*1.33,Color(c.lightened(0.4),0.88),3)
	draw_circle(p,r,c.lightened(0.4))
	draw_circle(p,r*0.69,Color.WHITE)

func draw_fighter(f: Game.Fighter):
	var p := Vector2(f.x,f.y)
	var c: Color = HUE[f.id]
	var mirror := sim.fighters[1-f.side].id == f.id and f.side == 1
	var tint := Color(0.83,0.73,1.34) if mirror else Color.WHITE
	if f.flash > 0: tint = Color(2.9,2.4,2.6)
	var s := 1.0
	var rot := 0.0
	if f.id==Cast.SHENRON and f.mode=="idle": p.y-=14+sin(time*3)*8
	if f.mode == "idle" and f.grounded(): s += sin(time*5+f.side)*0.006
	if f.mode == "ko":
		var t := minf(1.0,f.frame/19.0)
		rot = -f.face*t*1.52
		p.y -= 28*t
		p.x += f.face*90*t
	if f.boss:
		var aura_col := Color("ff2455") if f.phase >= 2 else Color("b448ff")
		var aura_r := 238.0 if f.phase >= 2 else 175.0
		glow(p + Vector2(0, -124), aura_r, Color(aura_col, 0.54 if f.phase >= 2 else 0.34))
		for i in (22 if f.phase >= 2 else 10):
			var k := fposmod(time * (2.2 if f.phase >= 2 else 1.2) + i * 0.29, 1.0)
			var a := p + Vector2(sin(i * 21.7 + time * 3.0) * 115, -k * 310)
			spark(a, Vector2.UP, 32 * (1.0 - k) + 4, 2.8, Color(GOLD if i % 3 == 0 else aura_col, 1.0 - k))
	if f.mode=="super" or f.meter>=100:
		glow(p+Vector2(0,-119),204,Color(c,0.56))
		for i in 24:
			var k := fposmod(time*1.55+i*0.32,1)
			var a := p+Vector2(sin(i*32.71)*104,-k*285)
			spark(a,Vector2.UP,25*(1-k)+2,2,Color(c,1-k))
	if f.mode=="guard" or f.mode=="blockstun":
		var a := p+Vector2(28*f.face,-121)
		var start := -1.23 if f.face==1 else PI-1.23
		draw_arc(a,106,start,start+2.46,36,Color(TEAM[f.side],0.36),17,true)
		draw_arc(a,106,start,start+2.46,36,TEAM[f.side],3,true)
		glow(a,169,Color(TEAM[f.side],0.38))
	if f.id==Cast.LEVI and f.mode=="super" and f.frame>=16 and f.frame<53:
		rot = (f.frame-16)*0.48*f.face
		var middle := Vector2(0,-94)
		p += middle + Vector2(f.face*63,-65*sin((f.frame-16)*PI/37)) - middle.rotated(rot)
	var in_front := f.id in [Cast.TRUNKS,Cast.LEVI,Cast.TITAN,Cast.SAKURA,Cast.KIREI,Cast.GOHAN,Cast.VEGETA,Cast.RIDER]
	if in_front and f.mode=="super" and not sim.cutin: draw_super(f)
	sprite(f.id,f.pose(),p,f.face,tint,s,rot)
	if f.mode=="skill":
		var origin := p+Vector2(f.face*86,-141)
		if f.frame<=10: charge(origin,c,9+f.frame*2)
		if f.id in [Cast.KITE,Cast.EREN]:
			line(p+Vector2(0,-110),Vector2(f.target,Game.FLOOR-155),PAPER,2)
			if f.frame>=8: streak(p+Vector2(f.face*120,-121),Vector2.RIGHT,194,4,c)
		if f.id==Cast.LANCER and f.frame>=8:
			streak(p+Vector2(f.face*134,-105),Vector2.RIGHT,188,5,GOLD)
		if f.id==Cast.GIL:
			ring(Vector2(f.target,Game.FLOOR),140,GOLD,3,0.2)
			for i in 3:
				var age := f.frame-6*i
				if age>=0 and age<=21:
					gate(Vector2(f.target+(i-1)*135,238),Vector2(f.target,Game.FLOOR),clampf((age-6)/11.0,0,1),0.78)
		if f.id==3 and f.frame < 22:
			ring(Vector2(f.target,Game.FLOOR),133,c,4,0.21)
			blade(Vector2(f.target,150+f.frame*6),Vector2.DOWN,145,12,c)
	if not in_front and f.mode=="super" and not sim.cutin: draw_super(f)
	if sim.ending==0 and (sim.intro>0 or mirror or sim.fighters[0].id==sim.fighters[1].id):
		var color: Color = TEAM[f.side]
		var tag := Vector2(f.x,f.y-(407 if f.id in [Cast.SHENRON,Cast.KURAMA,Cast.TITAN] else 317))
		panel(tag.x-30,tag.y,56,24,5,color)
		number("1P" if f.side==0 else ("CPU" if sim.cpu else "2P"),tag.x,tag.y+20,21,INK)
		quad([tag+Vector2(-6,28),tag+Vector2(6,28),tag+Vector2(0,35)],color)

func draw_super(f: Game.Fighter):
	var t := f.frame
	var c: Color = HUE[f.id]
	var origin := Vector2(f.x+f.face*93,f.y-141)
	var aim := Vector2(f.target,Game.FLOOR-115)
	if t<11:
		charge(origin,c,22+t*3)
		if f.id not in [Cast.SOL,Cast.GOKU,Cast.SABER]: ring(aim,145,c,4)
		return
	if t>62: return
	var fade_out := clampf((63.0-t)/7.0,0.01,1.0)
	match f.id:
		Cast.SOL,Cast.GOKU:
			if f.id==Cast.GOKU: origin += Vector2(f.face*20,-42)
			var dir := Vector2.RIGHT*f.face
			var radius := (55+sin(time*52)*6)*fade_out
			plasma(origin,dir,radius,c)
			for i in 29:
				var offset := fposmod(i*164.0+time*1600,1540)
				var p := origin+dir*offset+Vector2(0,sin(i*144.4+time*4)*radius*1.52)
				spark(p,dir,150+i*3,3.8,c.lightened(0.43))
			for i in 6:
				var d := fposmod(time*1000+i*234,1400)
				var p := origin+dir*d
				draw_set_transform_matrix(camera*Transform2D(0,Vector2(0.24,1),0,p))
				draw_arc(Vector2.ZERO,radius*1.89,0,TAU,56,Color.WHITE,6,true)
				draw_set_transform_matrix(camera)
			charge(origin,c,radius*1.16)
			for i in 19:
				var ray := Vector2.from_angle(i*2.4+time*2)
				spark(origin+ray*radius*0.7,ray,radius*(0.75+sin(i*13.2+time*19)*0.43),5+i%7,c.lightened(0.71))
		1:
			glyph(aim,179,c)
			for i in 5:
				var dir := 1 if i%2==0 else -1
				var tt := fposmod(i*0.21+t/18.0,1)
				var p := aim+Vector2((tt-0.5)*880*dir,125-i*46)
				sprite(1,6,p,dir,Color(0.6,1.85,1.7,sin(tt*PI)*0.91))
				streak(p+Vector2(64*dir,-88),Vector2.RIGHT,171,3,c)
		2:
			var mount := Vector2(f.x-f.face*12,f.y-(105 if t<30 else 81))
			for dir in [-1,1]:
				var anchor := aim + Vector2(dir*345,-650)
				line(anchor,mount,INK,5)
				line(anchor,mount,PAPER,2.4)
				streak(aim,Vector2(dir,0.7).normalized(),445,11*fade_out,c)
			glow(mount,48,c)
			draw_circle(mount,6,PAPER)
			for i in 3:
				var angle := t*0.21+i*TAU/3
				draw_arc(aim,192+i*12,angle,angle+1.68,44,Color.WHITE,5,true)
				draw_arc(aim,200+i*12,angle,angle+1.6,44,c,10,true)
		3:
			glyph(aim+Vector2(0,-222),156,c)
			for i in 13:
				var k := fposmod(t*0.048+i*0.31,1)
				var p := Vector2(f.target+(i-6)*58+(1-k)*160,55+k*608)
				blade(p,Vector2(-0.26,1).normalized(),188,10,c)
			if t>=43: blade(Vector2(f.target,clampf((t-43)*55,50,672)),Vector2.DOWN,447,48,c)
		Cast.NARUTO:
			var start := origin+Vector2(47*f.face,-18)
			var center := start.lerp(aim,clampf((t-11)/12.0,0,1))
			for side in [-1,1]:
				var clone := Vector2(f.x+side*132,f.y-37-68*sin((t-11)*0.06))
				sprite(Cast.NARUTO,5,clone,f.face,Color(1.35,1.05,0.74,0.7*fade_out),0.85)
			var radius := (49+clampf((t-17)*2.6,0,104))*fade_out
			wind_shuriken(center,radius)
		Cast.EREN:
			titan_strike(aim,f.face,t,fade_out)
		Cast.SASUKE:
			var center := Vector2(f.x+f.face*152,f.y-157)
			glow(center,248,Color("0075ff",0.94))
			for i in 13:
				var v := Vector2.from_angle(i*2.4+sin(time*21+i)*0.47)
				bolt(center,center+v*(140+i*19)*fade_out,Color("3aadff"),i*3.4)
			bolt(center,center+Vector2(-209*f.face,-629),Color("938aff"),28)
			charge(center,Color("40dcff"),fade_out*(44+sin(t)*6))
		Cast.SABER:
			excalibur(f,origin,t,fade_out)
		Cast.GIL:
			for i in 13:
				var angle := lerpf(-2.96,-0.18,i/12.0)
				var portal := Vector2(clampf(aim.x+cos(angle)*577,38,1402),414+sin(angle)*260+(i%2)*82)
				var target := aim+Vector2(cos(i*17.4)*94,89)
				var k := fposmod(t-11+i*3.4,18.0)/18.0
				gate(portal,target,k,fade_out*(0.8+(i%3)*0.16))
			if t>=46:
				blade(Vector2(aim.x,clampf((t-45)*59,40,663)),Vector2.DOWN,387,42,GOLD)
		Cast.LANCER:
			var grip := Vector2(f.x,f.y-108)
			for i in 10:
				var dir := Vector2(f.face,sin(i*3.8+time*6)*0.38).normalized()
				var k := fposmod(i*0.74+time*3.6,1)
				var reach := (135+k*413)*fade_out
				var tint := Color("ff1741") if i%3 else GOLD
				streak(grip+dir*reach*0.59,dir,reach*0.66,5.2,tint)
				spark(grip+dir*reach,dir,56,10,tint.lightened(0.47))
			if t>=48: streak(grip+Vector2(224*f.face,0),Vector2.RIGHT*f.face,795,28*fade_out,c)
		Cast.BERSERKER:
			glow(aim,356,Color("27002b",0.86))
			for i in 7:
				var angle := time*7+i*TAU/7
				var r := (195+sin(time*14+i)*65)*fade_out
				draw_arc(aim,r,angle,angle+1.41,44,Color("16091d"),30,true)
				draw_arc(aim,r+8,angle,angle+1.43,44,Color("e11141"),6,true)
				blade(aim+Vector2.from_angle(angle)*r,Vector2.from_angle(angle+1.81),157,11,c)
			bolt(aim,Vector2(aim.x+sin(t)*84,56),Color("bf00e7"),3)

func bolt(start: Vector2,end: Vector2,c: Color,phase: float):
	var normal := (end-start).normalized().orthogonal()
	var path := PackedVector2Array([start])
	for i in range(1,14):
		var q := i/14.0
		var noise := sin(phase+13.41*i+floorf(time*20)*1.52)+sin(i*2.41+phase*6)
		path.append(start.lerp(end,q)+normal*noise*20*sin(q*PI))
	path.append(end)
	draw_polyline(path,Color(c,0.25),13,true)
	draw_polyline(path,c,5,true)
	draw_polyline(path,PAPER,1.9,true)

func wind_shuriken(p: Vector2,r: float):
	var blue := Color("66e6ff")
	glow(p,2.9*r,Color("00aaff",0.78))
	for i in 4:
		var n := Vector2.from_angle(time*14+i*PI/2)
		var v := n.orthogonal()
		quad([p+n*r*2.43,p+v*r*0.62+n*r*0.35,p-v*r*0.27,p+n*r*1.41-v*r*0.11],Color(blue,0.7))
		spark(p+n*r*0.5,n,r*2.13,r*0.23,PAPER)
	for i in 14:
		var base := time*(6.0 if i%2==0 else -6.0)+i*2.4
		draw_arc(p,r*(0.32+i*0.082),base,base+1.97,41,Color(PAPER if i%3 else blue,0.69),3+i%5,true)
	charge(p,blue,r*0.5)

func gate(p: Vector2,target: Vector2,age: float,s: float):
	var gold := Color("ffbb27")
	var r := 47*s
	glow(p,3*r,Color(gold,0.76))
	for i in 5:
		var start := i*0.78+time*(3+i)
		draw_arc(p,r*(0.44+0.16*i),start,start+4.85,34,PAPER if i%2 else gold,3,true)
	var d := p.direction_to(target)
	var tip := p.lerp(target,smoothstep(0.15,0.94,age))
	line(p,tip,Color(gold,0.52),4)
	blade(tip+d*30,d,111*s,8*s,gold)

func titan_strike(aim: Vector2,face: int,t: int,opacity: float):
	# Keep the knuckles over the locked impact point. Wind-up and recoil follow the hit ticks.
	var delay := minf(absf(t-24),minf(absf(t-36),absf(t-56)))
	var strength := clampf(1-delay/7,0,1)
	var width := 814.0
	var pos := aim+Vector2(face*(66-173*(1-strength)),-89)
	var alpha := minf(1,(t-10)/9.0)*opacity
	for i in 4:
		var side := (i-1.5)*177
		bolt(aim+Vector2(side,-551),aim+Vector2(side*0.75,99),Color("ffe56b"),i*13.7)
	draw_set_transform_matrix(camera*Transform2D(0,Vector2(face,1),0,pos))
	draw_texture_rect(texture(TITAN),Rect2(-width*0.86,-width*0.36,width,width*2/3),false,Color(1,1,1,alpha))
	draw_set_transform_matrix(camera)
	if strength>0.25:
		ring(aim,105+(1-strength)*224,Color(GOLD,strength),7)
		glow(aim,237,Color(GOLD,strength*0.55))
		for i in 20:
			var dir := Vector2.from_angle(i*2.4)
			spark(aim+dir*155,dir,136*strength,3+i%7,Color("ffedac",strength))

func excalibur(f: Game.Fighter,origin: Vector2,t: int,opacity: float):
	var dir := Vector2.RIGHT*f.face
	var axis := Vector2(f.face*0.13,-1).normalized().lerp(dir,smoothstep(12,22,t)).normalized()
	var start := origin+Vector2(f.face*113,-29)
	var end := start+axis*1470
	for i in range(10,0,-1):
		var w := (16.0+i*14.0)*opacity
		var n := axis.orthogonal()*w
		quad([start+n*0.37,end+n*1.85,end-n*1.85,start-n*0.37],Color(GOLD if i>4 else PAPER,0.19+i*0.044))
	line(start,end,Color.WHITE,54*opacity)
	charge(start,GOLD,49*opacity)
	for i in 52:
		var offset := fposmod(i*76.4+time*1067,1420)
		var p := start+axis*offset+axis.orthogonal()*sin(i*19.2)*(150+offset*0.18)
		spark(p,axis,135*opacity,3+i%4,Color(PAPER,0.85))
		spark(p,axis.orthogonal(),21,2,GOLD)

func draw_effect(e: Dictionary):
	var data: Dictionary = e.data
	var t: float = float(e.age)/e.life
	var p: Vector2 = data.pos
	var a := 1.0-t
	var c: Color = HUE[data.id]
	var size: float = data.get("size",1.0)
	if data.id>=Cast.VEGETA and data.type in ["rift","hit"]: size*=0.72
	match data.type:
		"trail":
			sprite(data.id,data.pose,p,data.face,Color(c,a*0.43))
		"hit","block","break":
			var block: bool = data.type=="block"
			if block: c = Color("58eaff")
			var r := size*(25+sqrt(t)*116)
			glow(p,r*1.38,Color(c,a))
			ring(p,r,Color(c,a*0.78),a*6+0.3)
			ring(p,r*0.7,Color(PAPER,a),a*2.1+0.1)
			for i in (13 if block else 29):
				var v := Vector2.from_angle(i*2.4+p.x)
				var tip := p+v*r*(0.32+fmod(i*0.71,1.3))
				spark(tip,v,(24+i%8*10)*a*size,(1+i%6)*a+0.15,Color(PAPER if i%2 else c,a))
			if t<0.48 and (data.id<Cast.VEGETA or size>=0.92):
				streak(p,Vector2(0.97,-0.22),a*163*size,a*12,c)
				streak(p,Vector2(0.39,-0.91),a*113*size,a*9,c)
			if data.type=="break": label("破防",p.x,p.y-126-t*50,36,GOLD,true,0.17,9)
		"swing":
			var base := -1.53 if data.face==1 else PI-1.53
			var r := 99*size+t*34
			for i in 15:
				var start := base+i*0.154+t*1.4
				draw_arc(p,r,start,start+0.16,5,Color(c,a),a*(i+1)*1.88,true)
				draw_arc(p,r+3,start,start+0.16,5,Color(PAPER,a),a*(i+1)*0.61,true)
		"rift":
			var dir := Vector2.from_angle(fmod(p.x+e.life+data.angle,PI))
			streak(p,dir,size*487,15*a,c)
			streak(p,dir.rotated(1.51),size*309,8*a,c)
		"pillar":
			ring(p,203*size*(t+0.2),Color(c,a),6*a,0.19)
			streak(p-Vector2(0,350),Vector2.UP,580,size*41*a,c)
			for i in 12:
				var offset := Vector2(sin(i*37.12)*size*73,-t*(i+3)*52)
				spark(p+offset,Vector2.UP,139*a,7*a,Color(PAPER,a))
		"dust":
			for i in 13:
				draw_circle(p+Vector2(sin(i*17.4)*t*125,-sin(t*PI)*(8+3*i)),(5+i)*a,Color(1,0.8,0.64,a*0.39))
		"empty":
			label("能量不足",p.x,p.y-t*40,24,Color(GOLD,a),true,0.1,6)
		"counter":
			ring(p, 32 + t * 145, Color(GOLD, a), 5 * a + 1.0)
			label("破招 !", p.x, p.y - 45 - t * 54, 34, Color(GOLD, a), true, 0.16, 8)
		"enrage":
			ring(p, 55 + t * 420, Color("ff2455", a), 9 * a + 1.5)
			ring(p, 35 + t * 310, Color(GOLD, a), 5 * a + 1.0)
			for i in 24:
				var v := Vector2.from_angle(i * TAU / 24.0 + t * 2.0)
				spark(p + v * (40 + t * 260), v, 95 * a, 6 * a + 1.0, Color(GOLD if i % 2 == 0 else Color("ff2455"), a))
			label("BOSS 狂暴 · 二阶段 !", 720, 260 - t * 26, 46, Color(GOLD, minf(1.0, a * 1.5)), true, 0.14, 10)

func backdrop(_f: Game.Fighter): pass

func missile(_id: int,_p: Vector2,_face: int): pass

func draw_world():
	var impulse := Vector2(sin(time*198),cos(time*159)) * (0.0 if reduced else shake)
	var dx := clampf(720-cam_x*zoom,1440*(1-zoom),0)
	camera = Transform2D(0,Vector2(zoom,zoom),0,Vector2(dx,602*(1-zoom)-(94 if touch_ui else 0))+impulse)
	draw_set_transform_matrix(camera)
	environment()
	for f in sim.fighters:
		if f.mode=="super":
			draw_rect(SCREEN,Color(0.025,0.015,0.08,0.60))
			glow(Vector2(f.x,f.y-95),610,Color(HUE[f.id],0.35))
			for i in (24 if touch_ui else 44):
				var angle := i*2.4
				var dir := Vector2.from_angle(angle)
				spark(CENTER+dir*(490+sin(i+time*21)*96),dir,550,i%10+1,Color(HUE[f.id],0.34))
			if sim.cutin==0: backdrop(f)
	for f in sim.fighters:
		glow(Vector2(f.x,Game.FLOOR+1),138,Color(0.045,0.02,0.09,0.78),0.14)
	for e in effects:
		if e.data.type=="trail": draw_effect(e)
	var front := 0 if sim.fighters[0].mode in ["super","skill","heavy","jab","cross","kick"] else 1
	draw_fighter(sim.fighters[1-front])
	draw_fighter(sim.fighters[front])
	for shot in sim.projectiles:
		var p := Vector2(shot.x,shot.y)
		var c: Color = Color("ff6123") if shot.id==Cast.SASUKE else HUE[shot.id]
		streak(p-Vector2(96*shot.face,0),Vector2.RIGHT*shot.face,148,14,c)
		match shot.id:
			Cast.VEGETA,Cast.GOHAN,Cast.TRUNKS,Cast.IRISVIEL: missile(shot.id,p,shot.face)
			Cast.MIST,Cast.NARUTO:
				var tint := Color(0.62,1.9,1.85,0.84) if shot.id==Cast.MIST else Color(1.4,1.12,0.91,0.9)
				sprite(shot.id,6,p+Vector2(-82*shot.face,108),shot.face,tint)
			Cast.SASUKE:
				for i in 16:
					var v := Vector2(-shot.face,sin(time*9+i*2.4)*0.53)
					spark(p+v*30,v,66+i*7,14,Color("ff641a",0.74))
				charge(p,Color("ff530e"),69)
			Cast.SABER,Cast.BERSERKER:
				var angle := 0.0 if shot.face>0 else PI
				for i in 4:
					var color := Color.WHITE if i==0 else Color(c,0.5)
					draw_arc(p-Vector2(109*shot.face,0),115+i*9,angle-1.22,angle+1.22,48,color,8+i*2,true)
			_: charge(p,c,39)
	for e in effects:
		if e.data.type!="trail": draw_effect(e)
	camera = Transform2D.IDENTITY
	draw_set_transform_matrix(camera)
	if not reduced and flare>0.01: draw_rect(SCREEN,Color(1,0.93,0.76,flare))
