extends "res://scripts/effects.gd"

const CART := "res://art/gordius.png"
const LEGION := "res://art/legion.png"
const COLOSSUS := "res://art/colossus.png"
const CYAN := Color("55e6ff")
const RED := Color("fb2447")
const ORANGE := Color("ff832f")
const VIOLET := Color("ab51ff")
const SILVER := Color("bcf8ff")

func backdrop(f: Game.Fighter):
	var t := f.frame
	var a := smoothstep(4,19,t)*smoothstep(68,55,t)
	if a<=0.0: return
	var c: Color = HUE[f.id]
	var mark := Vector2(f.target,Game.FLOOR-139)
	match f.id:
		Cast.GOHAN:
			# The second beam and the spirit appear together, on the fourth hit.
			var light := smoothstep(14,38,t)*a
			var father := Vector2(f.x-f.face*125,Game.FLOOR-54)
			glow(father+Vector2(0,-169),319,Color(CYAN,light))
			sprite(Cast.GOKU,11,father,f.face,Color(0.52,1.45,2,light*0.94),1.55)
			for j in 3: bolt(father,father+Vector2((j-1)*124,-412),CYAN,j)
		Cast.ARMIN,Cast.RIDER:
			var march := f.id==Cast.RIDER
			var rect := Rect2(-142+(t-27)*3*f.face,-85,1710,962) if march else Rect2(-70,5+(58-t)*1.9,1580,889)
			if march and f.face<0: rect.size.x*=-1
			draw_texture_rect(texture(LEGION if march else COLOSSUS),rect,false,Color(1,1,1,a))
			fade(Rect2(-24,488,1490,355),Color(INK,0),Color(INK,0.73*a))
			if march:
				for row in 3:
					for j in 10:
						var u := fposmod(j*209+row*114+t*(18+row*7),2110)
						var p := Vector2(720+(u-1055)*f.face,514+55*row+6*sin(t*0.56+j))
						infantry(p,f.face,0.56+row*0.2,j+row*1.2,a)
		Cast.SHENRON:
			var sky := Vector2(clampf(f.x,346,1094),344)
			glow(sky,482,Color(c,0.56*a))
			for j in 3:
				ring(sky,196+j*61,Color(GOLD,0.49*a),2)
			sprite(Cast.SHENRON,0,sky+Vector2(-f.face*57,271),f.face,Color(0.78,1.37,0.62,0.53*a),1.83)
		Cast.KAKASHI:
			var center := Vector2(f.x,308)
			glow(center,227,Color(RED,0.95*a))
			draw_circle(center,97,Color("1a0c20",a))
			draw_circle(center,88,Color("d92036",a))
			for j in 3:
				var v := Vector2.from_angle(j*TAU/3+time*1.7)
				var across := v.orthogonal()
				var pts := [center,center+v*80,center+v*34+across*18,center+across*47]
				quad(pts,Color(INK,a))
				draw_circle(center+v*60,8,Color(INK,a))
			draw_circle(center,24,Color(INK,a))
			glow(mark,381,Color("291048",a))
		Cast.KIRITSUGU:
			draw_rect(SCREEN,Color("061929",0.64*a))
			var dial := Vector2((f.x+f.target)*0.5,421)
			for i in 60:
				var v := Vector2.from_angle(i*TAU/60)
				line(dial+v*264,dial+v*(233 if i%5==0 else 250),Color(c,a),5 if i%5==0 else 2)
			for r in [268,280,313]: ring(dial,r,Color(c,a*0.63),2)
			var theta := 0.6*minf(t,32)
			for v in [Vector2.from_angle(theta),Vector2.from_angle(theta*0.18)]:
				spark(dial,v,238,6,Color(c,a))
		Cast.WAVER:
			glyph(Vector2(f.x,334),160,Color(RED,a))
			for i in 3:
				var v := Vector2.from_angle(i*TAU/3-PI/2)
				var p := Vector2(f.x,334)+v*58
				streak(p,v,65,17,RED if t<18+i*17 else GOLD)
		Cast.IRISVIEL:
			glyph(Vector2(f.x,374),191,c)
			glyph(mark,185+sin(time*5)*21,c)
		Cast.SAKURA:
			for i in 71:
				var p := Vector2(fposmod(i*391-t*7,1510),fposmod(i*67+t*(3+i%5),804))
				var dir := Vector2.from_angle(i+t*0.083)
				var color := Color("ffcbe1",0.91*a)
				spark(p,dir,19,5.5,color)
				spark(p+dir*8,dir.orthogonal(),7,4,color)
		Cast.TITAN:
			var weight := 1.24+smoothstep(13,52,t)*0.32
			var p := Vector2(f.target-284*f.face,656)
			sprite(Cast.TITAN,11 if t>48 else f.pose(),p,f.face,Color(1.56,0.95,0.79,0.87*a),weight)
			for i in 3: bolt(mark,mark+Vector2(168*(i-1),-501),GOLD,i)

func infantry(p: Vector2,face: int,size: float,offset: float,opacity: float):
	var dark := Color("3e1a1a",opacity)
	var edge := Color("ffd389",opacity)
	var step := sin(time*19+offset)
	draw_set_transform_matrix(camera*Transform2D(0,Vector2(face*size,size),0,p))
	for k in [-1,1]:
		var knee := Vector2(10+k*step*25,-33)
		line(Vector2(0,-64),knee,dark,11)
		line(knee,Vector2(k*step*42,-4-14*maxf(k*step,0)),dark,9)
	quad([Vector2(-8,-109),Vector2(25,-104),Vector2(8,-52),Vector2(-26,-51)],dark)
	quad([Vector2(7,-106),Vector2(-66,-98+step*11),Vector2(-82,-77),Vector2(-8,-73)],Color("911f10",opacity))
	draw_circle(Vector2(14,-121),14,dark)
	draw_arc(Vector2(14,-121),16,PI,TAU,13,edge,3,true)
	line(Vector2(-74,-64),Vector2(168,-154),dark,5)
	spark(Vector2(163,-152),Vector2(0.94,-0.34),28,5,edge)
	draw_circle(Vector2(28,-86),29,dark)
	draw_arc(Vector2(28,-86),29,0,TAU,26,edge,2.5,true)
	draw_circle(Vector2(28,-86),6,edge)
	draw_set_transform_matrix(camera)

func wheel(p: Vector2,face: int,size: float,opacity: float):
	var w := 490.0*size
	for i in 3:
		bolt(p+Vector2(-w*0.34*face,-69),p+Vector2(-face*(i+3)*145,-158+i*78),VIOLET,i)
	glow(p,404,Color(GOLD,opacity*0.5),0.29)
	draw_set_transform_matrix(camera*Transform2D(0,Vector2(face,1),0,p))
	draw_texture_rect(texture(CART),Rect2(-w*0.5,-w*0.603+4*sin(time*37),w,w*0.667),false,Color(1.2,1.12,1,opacity))
	draw_set_transform_matrix(camera)

func falcon(p: Vector2,face: int,size: float):
	# Paired swept wings. Filaments converge at the beak.
	glow(p,170*size,Color(CYAN,0.59))
	for side in [-1,1]:
		for j in 9:
			var u := j/9.0
			var bend := Vector2(-face*(9+j*4),side*(53-u*39))*size
			var tip := Vector2(-face*(121+j*3),side*(101-u*94+16*sin(time*18)))*size
			var root := p+Vector2(29*face,0)*size
			quad([root,p+bend,p+tip,p+bend*0.77],Color("bfefff",0.37))
			line(p+bend,p+tip,SILVER,2.4*size)
			line(p+bend,root,Color.WHITE,2.5*size)
	spark(p,Vector2.RIGHT*face,66*size,17*size,PAPER)
	spark(p,Vector2.LEFT*face,119*size,15*size,SILVER)

func missile(id: int,p: Vector2,face: int):
	var dir := Vector2.RIGHT*face
	match id:
		Cast.VEGETA:
			charge(p,CYAN,59)
			bolt(p,p-dir*157,CYAN,0.2)
		Cast.GOHAN:
			streak(p-dir*119,dir,192,23,GOLD)
			charge(p,GOLD,37)
		Cast.TRUNKS:
			for j in 17:
				spark(p+Vector2(0,sin(j*4)*33),-dir,63+j*6,9,Color(ORANGE,0.78))
			charge(p,ORANGE,45)
		Cast.IRISVIEL: falcon(p,face,0.8)

func draw_fighter(f: Game.Fighter):
	super.draw_fighter(f)
	var p := Vector2(f.x,f.y-125)
	if f.bound>0:
		for i in 6:
			ring(p+Vector2(0,-64+i*24),95+18*sin(time*6+i),SILVER,2,0.25)
	if f.wish: dragon_ball(p-Vector2(0,198),7,17)
	if f.mode!="skill" or f.id<Cast.VEGETA: return
	var c: Color = HUE[f.id]
	var aim := Vector2(f.target,Game.FLOOR-118)
	var dir := Vector2.RIGHT*f.face
	var t := f.frame
	var q := (t-6.0)/(f.duration-6.0)
	match f.id:
		Cast.MIKASA,Cast.LEVI:
			for j in [-1,1]:
				var anchor := aim+Vector2(74*j,-279)
				line(p,anchor,INK,4)
				line(p,anchor,PAPER,1.6)
			if t>=8: cyclone(p+dir*83,c,q,125)
		Cast.TITAN:
			if f.armor>0: crystal(p+dir*130+Vector2.DOWN*25,69,CYAN)
		Cast.KAKASHI:
			for j in 5: bolt(p+dir*134,p+Vector2.from_angle(j*2.4+time*5)*148,CYAN,j)
			charge(p+dir*134,CYAN,37)
		Cast.ARMIN:
			var fire := aim+Vector2(0,-345)
			streak(fire,Vector2.UP,101,13,RED)
			for i in 3:
				var k := clampf((t-i*7-7)/13.0,0,1)
				var start := fire+Vector2((i-1)*198,0)
				streak(start.lerp(aim,k),start.direction_to(aim),122,8,ORANGE)
		Cast.RIDER:
			if t>5 and t<37:
				wheel(aim+Vector2((t-24)*42*f.face,112),f.face,1.0,smoothstep(37,29,t))
		Cast.WAVER,Cast.SHENRON:
			for j in 3: ring(aim,32+fposmod(t*5+j*64,198),c,3,0.78)
			if f.id==Cast.WAVER: glyph(p+dir*128,80,c)
		Cast.SAKURA:
			if t>10: charge(p+dir*111+Vector2.DOWN*48,c,39+9*sin(time*27))
		Cast.KURAMA:
			var hand := p.lerp(aim,clampf(q*3,0,1))
			for j in 4:
				var off := Vector2(0,j*35-52)
				line(p+off*0.43,hand+off,Color(ORANGE,0.52),28)
				streak(hand+off,dir.rotated(-0.33*f.face),103,12,ORANGE)
		Cast.KIRITSUGU:
			for j in 3:
				var pos := p+Vector2(-f.face*86*(j+1),125)
				sprite(f.id,3,pos,f.face,Color(0.31,0.93,1.6,0.48-j*0.1))
			if t in range(11,23): streak((p+aim)*0.5,dir,p.distance_to(aim)*0.64,3.0,GOLD)
		Cast.KIREI:
			for j in 3:
				var start := p+Vector2(0,-145+j*112)
				var k := clampf((t-j*4-4)/10.0,0,1)
				var v := start.direction_to(aim)
				var tip := start.lerp(aim,k)
				streak(tip-v*83,v,115,4,c)
				spark(tip-v*74,v,103,8,PAPER)
				line(tip-v*95,tip-v*130,INK,9)

func dragon_ball(p: Vector2,stars: int,r: float):
	glow(p,r*2.9,Color(ORANGE,0.85))
	draw_circle(p,r,GOLD)
	draw_circle(p,r*0.9,ORANGE)
	draw_circle(p+Vector2(-0.13,-0.13)*r,r*0.75,Color("ffbb24"))
	draw_circle(p+Vector2(-0.41,-0.49)*r,r*0.16,PAPER)
	for i in stars:
		var v := Vector2.from_angle(i*TAU/stars+PI*0.5)
		var pos := p if stars==1 else p+v*r*0.53
		for j in 5: spark(pos,Vector2.from_angle(-PI/2+j*TAU/5),r*0.22,r*0.07,Color("c6250e"))

func cyclone(p: Vector2,c: Color,progress: float,radius: float):
	for j in 11:
		var angle := progress*34+j*1.87
		var r := radius*(0.69+0.046*j)
		draw_arc(p,r,angle,angle+1.5,28,Color(c,0.56),12,true)
		draw_arc(p,r+4,angle,angle+1.83,28,PAPER,2.5,true)
		spark(p+Vector2.from_angle(angle)*r,Vector2.from_angle(angle-1.57),64,6,PAPER)

func crystal(p: Vector2,r: float,c: Color):
	glow(p,r*2,c)
	for i in 7:
		var v := Vector2.from_angle(i*TAU/7)
		var axis := p+v*r
		var edge := p+v.rotated(TAU/7)*r
		quad([p,axis,edge],Color(c,0.34))
		line(p,axis,PAPER,2)
		line(axis,edge,PAPER,4)

func detonate(p: Vector2,r: float,c: Color,opacity: float):
	glow(p,r*1.85,Color(c,0.86*opacity))
	for j in 34:
		var v := Vector2.from_angle(j*2.4+time*0.83)
		var k := 0.51+fposmod(j*0.64+time*3.9,0.55)
		spark(p+v*k*r,v,r*(0.55+sin(j*1.41)*0.38),r*0.08,Color(PAPER if j%3==0 else c,opacity))
	ring(p,r*0.88,Color(PAPER,opacity),5)
	ring(p,r*1.48,Color(c,opacity),9,0.29)
	glow(p,r*0.98,Color(PAPER,opacity))

func vortex(p: Vector2,r: float,c: Color):
	glow(p,r*1.81,VIOLET)
	draw_circle(p,r*0.85,Color("160a29",0.77))
	for j in 6:
		var path := PackedVector2Array()
		for i in 42:
			var k := 1.0-i/42.0
			var theta := time*6+j*TAU/6+k*4.73
			path.append(p+Vector2.from_angle(theta)*r*k*1.2)
		draw_polyline(path,Color(c,0.19),26,true)
		draw_polyline(path,Color(VIOLET,0.97),11,true)
		draw_polyline(path,PAPER,2.4,true)
	draw_circle(p,r*0.31,INK)
	ring(p,r*0.32,SILVER,3)
	for i in 32:
		var k := fposmod(i*0.33-time*1.7,1.0)
		var dir := Vector2.from_angle(i*2.4+time*4)
		spark(p+dir*r*(k+0.56),dir.rotated(1.1),62,3.2,Color(PAPER,1-k))

func draw_super(f: Game.Fighter):
	if f.id<Cast.VEGETA:
		super.draw_super(f)
		return
	var t := f.frame
	if t>62: return
	var dir := Vector2.RIGHT*f.face
	var c: Color = HUE[f.id]
	var body := Vector2(f.x,f.y-123)
	var muzzle := body+dir*117+Vector2.UP*41
	var aim := Vector2(f.target,Game.FLOOR-128)
	var a := clampf((63.0-t)/7.0,0.01,1)
	var u := (t-11.0)/45.0
	if t<11:
		charge(muzzle,c,17+t*3)
		if Game.Signatures.SUPER[f.id][2]==Game.Signatures.TARGET: ring(aim,165,c,4)
		return
	match f.id:
		Cast.VEGETA,Cast.GOHAN:
			var prince := f.id==Cast.VEGETA
			var color := GOLD if prince else CYAN
			var powered := t>=37 and not prince
			muzzle.y-=15
			if t<(18 if prince else 15):
				for j in [-1,1]: charge(muzzle+Vector2(0,(18-t)*j*14),color,52)
				return
			var width := (77.0 if prince else (89.0 if powered else 42.0))*a
			if powered:
				var previous := muzzle-dir*152+Vector2.UP*139
				streak(previous.lerp(muzzle,0.5),previous.direction_to(muzzle),186,32,CYAN)
			plasma(muzzle,dir,width,color)
			charge(muzzle,color,width*0.85)
			for i in 5:
				var pos := muzzle+dir*fposmod(time*1540+i*281,1450)
				ring(pos,width*0.43,Color(PAPER,0.83),4,4.5)
			for j in [-1,1]:
				bolt(muzzle,muzzle+dir*1250+Vector2(0,width*j*2.86),VIOLET if prince else CYAN,j)
		Cast.TRUNKS:
			if t<48:
				for j in 5:
					var v := Vector2.from_angle((t/4+j)*1.38)
					streak(aim+v.orthogonal()*(j-2)*37,v,(420-j*57)*a,10-j*1.6,c)
			else:
				charge(muzzle,ORANGE,73*a)
				plasma(muzzle,dir,(t-43)*4*a,ORANGE)
		Cast.SHENRON:
			var sky := Vector2(clampf(f.x,346,1094),344)
			for j in 7:
				var v := Vector2.from_angle(j*TAU/7+u*1.7)
				var orb := sky+v*(260-41*sin(u*PI))
				if j%2==0: bolt(orb,aim,c,j)
				dragon_ball(orb,j+1,32*a)
			if t>24: detonate(aim,119*a,GOLD,a)
		Cast.MIKASA:
			for i in 6:
				var age := clampf((t-10-i*7)/11.0,0,1)
				if age<=0: continue
				var start := Vector2(f.target-(430-i*133)*f.face,101+37*(i%2))
				var tip := start.lerp(aim,age)
				var axis := start.direction_to(aim)
				if age<1:
					line(start,tip,Color(PAPER,0.46),5)
					line(tip-axis*131,tip,INK,22)
					line(tip-axis*127,tip,Color("d0c4ad"),14)
					spark(tip,axis,39,11,SILVER)
					streak(tip-axis*147,axis,53,9,ORANGE)
					bolt(tip-axis*96,body,RED,i)
				else:
					var radius := 44+19*sin(time*29+i)
					detonate(aim+Vector2.from_angle(i*2.4)*95,radius*a,ORANGE,a)
			if t>=50: detonate(aim,(t-49)*34*a,ORANGE,a)
		Cast.LEVI:
			for j in 2:
				line(body,aim+Vector2((j*2-1)*198,-420),SILVER,2)
			cyclone(aim-Vector2(32*f.face,28),c,u,188*a)
			for i in 4:
				var angle := u*PI*6+i*PI/2
				var pos := aim+Vector2.from_angle(angle)*157
				sprite(f.id,10,pos+Vector2(0,74),f.face,Color(0.58,1.24,1.15,0.4*a),0.86)
			if t>=49: streak(aim,Vector2(0.87,-0.49),799*a,26,c)
		Cast.ARMIN:
			for i in 6:
				var cloud := Vector2(f.target+sin(i*2.4)*529,82)
				bolt(aim,cloud,GOLD,i)
			if t>=19:
				var radius := (55+sqrt(u)*271)*a
				for j in 24:
					var v := Vector2.from_angle(j*2.4)
					var point := aim+v*radius*Vector2(1.48,0.51)
					glow(point,68+j%5*19,Color("ffdfab",0.48*a))
				detonate(aim,radius*0.71,ORANGE,a)
		Cast.TITAN:
			crystal(body+dir*123,78*a,CYAN)
			for i in 12:
				var v := Vector2.from_angle(i*2.4)
				var length := fposmod(time*441+i*41,243)
				crystal(aim+v*(61+length),a*(32-length*0.12),CYAN)
			if t>48: detonate(aim,206*a,CYAN,a)
		Cast.KAKASHI:
			line(muzzle,aim,Color(RED,0.44),8)
			var r := (65+sin(u*PI)*151)*a
			vortex(aim,maxf(5,r),c)
			if t>50: streak(aim,dir,819*a,13,RED)
		Cast.SAKURA:
			var seal := body-Vector2(0,115)
			for j in 2: streak(seal,Vector2.from_angle(j*PI/2),51,14,VIOLET)
			for i in 11:
				var finger := Vector2.from_angle(PI+PI*i/10.0)
				var root := aim+Vector2(0,133)
				var to := root+finger*(236+i%4*82)*a
				bolt(root,to,c,i)
			detonate(aim,89*a,c,a)
		Cast.KURAMA:
			var pos := muzzle.lerp(aim,smoothstep(21,31,t))
			var r := (56+smoothstep(11,38,t)*109)*a
			glow(pos,r*2.43,VIOLET)
			for j in 43:
				var v := Vector2.from_angle(j*2.4+u*5)
				var k := fposmod(j*0.31-u*3,1)
				var pt := pos+v*r*(1+k)
				draw_circle(pt,3+7*k,CYAN if j%3 else RED)
				spark(pt,v.rotated(0.73),41,3.6,VIOLET)
			draw_circle(pos,r,Color("110621"))
			ring(pos,r+2,VIOLET,9)
			ring(pos,r+8,SILVER,3)
			for i in 5:
				var phase := time*(i+1)*1.4
				draw_arc(pos,r*(0.47+i*0.095),phase,phase+1.64,30,Color("69219b"),6,true)
			if t>=48: detonate(aim,(t-47)*36*a,VIOLET,a)
		Cast.WAVER:
			var k := smoothstep(11,51,t)
			var p := Vector2(lerpf(f.x-154*f.face,f.target+125*f.face,k),Game.FLOOR-5)
			wheel(p,f.face,1.23,a)
			for j in 3: bolt(aim,aim+Vector2((j-1)*310,-526),VIOLET,j)
		Cast.RIDER:
			for i in 30:
				var travel := fposmod(i*177+t*44,1800)
				var pos := Vector2(720+(travel-900)*f.face,441+i%9*27)
				spark(pos,dir,165,3.6,Color(GOLD,a*0.94))
			var cycle := fposmod(t-11,18)/18.0
			var p := aim+Vector2(f.face*(cycle-0.5)*1402,116)
			wheel(p,f.face,0.89+0.21*u,a)
		Cast.KIRITSUGU:
			var target := Vector2(f.target,muzzle.y)
			for i in 3: ring(target,42+i*43,RED,2)
			for i in 4:
				var v := Vector2.from_angle(i*PI/2)
				line(target+v*16,target+v*162,RED,3)
			var x := smoothstep(20,33,t)
			var bullet := muzzle.lerp(target,x)
			streak(bullet-dir*33,dir,89,12,ORANGE)
			line(muzzle,bullet,GOLD,3)
			if t>=33:
				for i in 17:
					var v := Vector2.from_angle(i*2.4)
					var q := target+v*(101+i%4*75)*a
					line(target,q,Color(RED,a),4)
					line(q,q+v.rotated(1)*58,Color(PAPER,a),2)
				if t>=53: streak(target,dir,813*a,31,RED)
		Cast.IRISVIEL:
			for j in 3:
				var v := Vector2.from_angle(u*TAU+j*TAU/3)
				var bird := aim+v*193*a
				line(muzzle,bird,SILVER,2)
				falcon(bird,1 if v.y<0 else -1,0.92*a)
			for i in 9:
				var r := (132+cos(i+time*9)*40)*a
				ring(aim+Vector2(0,i*38-164),r,SILVER,2.4,0.31)
		Cast.KIREI:
			for i in 8:
				var angle := i*TAU/8+0.38
				var v := Vector2.from_angle(angle)
				var pos := aim+v*(203+sin(time*14)*45)*a
				streak(pos,v,135*a,6,RED)
				line(pos+v*54,pos+v*97,INK,14)
				line(pos+v*54,pos+v*97,GOLD,4)
			for j in 4:
				sprite(f.id,5+j%2,body+Vector2(-f.face*(j+1)*45,125-j*14),f.face,Color(1.3,0.1,0.3,(0.47-j*0.09)*a))
			if t>45:
				detonate(aim,201*a,RED,a)
				streak(aim,dir,675*a,26,RED)

func draw_effect(e: Dictionary):
	var d: Dictionary = e.data
	var p: Vector2 = d.pos
	var t: float = float(e.age)/e.life
	var a := 1.0-t
	var c: Color = HUE[d.id]
	match d.type:
		"wish","revive","heal":
			var message := "复生待命" if d.type=="wish" else ("复生  +158" if d.type=="revive" else "+%d"%d.size)
			label(message,p.x,p.y-t*94,32,Color(SILVER,a),true,0.1,7)
			ring(p+Vector2(0,138),66+109*t,Color(c,a),5,0.27)
		"gun":
			streak(p,Vector2.RIGHT*d.face,193*a,18,ORANGE)
			glow(p,197*a,PAPER)
		"quake":
			var r: float = d.size*(25+t*251)
			ring(p,r*1.6,Color(c,a),7,0.19)
			for i in 23:
				var v := Vector2(cos(i*9.43)*r,-sin(PI*t)*(74+i%6*48))
				var point := p+v
				spark(point,v.normalized(),43*a,13*a,Color(c,a))
				var rock := Vector2.from_angle(i+t*9)*(i%5+4)*2.8*a
				var normal := rock.orthogonal()
				quad([point+rock,point+normal,point-rock*1.52,point-normal*0.62],Color("352639",a))
				line(point+rock,point+normal,Color(GOLD,a),2)
		"impact":
			ring(p,40+346*sqrt(t),Color(c,a),1+9*a)
			ring(p,40+548*sqrt(t),Color(PAPER,0.58*a),3,0.42)
			for j in 28:
				var dir := Vector2.from_angle(j*2.4)
				spark(p+dir*(51+357*t),dir,a*237,6*a,Color(c,a))
		_: super.draw_effect(e)
