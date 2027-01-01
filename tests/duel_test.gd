extends SceneTree

const Game = preload("res://scripts/duel.gd")
const C = Game.Cast
var g := Game.new()

func super_ok(id: int, damage: int) -> bool:
	return damage==282 if id==C.SHENRON else damage>=350 and damage<420

func support_tests():
	setup(C.SHENRON,0,420)
	var dragon = g.fighters[0]
	dragon.meter = 100
	g.step(Game.SUPER,0)
	play(149)
	check(dragon.wish and dragon.spent_wish,"wish armed")
	dragon.hp = 16
	g.fighters[1].x = 590
	g.step(0,Game.HEAVY)
	play(21)
	check(not dragon.wish and dragon.ghost>0 and dragon.hp==158 and not g.ending,"revive")
	play(60)
	dragon.meter = 100
	g.step(Game.SUPER,0)
	play(150)
	check(not dragon.wish,"once per round")
	g.new_round()
	check(not g.fighters[0].spent_wish,"wish resets")
	setup(C.SAKURA,0,420)
	g.fighters[0].hp = 502
	g.fighters[0].meter = 100
	g.step(Game.SUPER,0)
	play(144)
	check(g.fighters[0].hp==598,"seal healing")
	setup(C.KIRITSUGU,0,420)
	g.fighters[0].meter = 100
	g.step(Game.SUPER,0)
	play(130)
	var foe = g.fighters[1]
	var remaining = foe.meter
	foe.gain(40)
	check(remaining<30 and foe.meter==remaining and foe.sealed>0,"origin bullet")
	play(100)
	check(foe.sealed==0 and foe.meter>remaining,"energy recovers")
	setup(C.IRISVIEL,0,420)
	g.fighters[0].meter = 100
	g.step(Game.SUPER,0)
	play(157)
	g.step(0,Game.DASH)
	check(g.fighters[1].bound>0 and g.fighters[1].mode!="dash","wire snare")
	play(100)
	g.step(0,Game.DASH)
	check(g.fighters[1].mode=="dash","wire release")
	setup(C.TITAN,0,130)
	g.step(Game.SKILL,Game.HEAVY)
	play(16)
	check(g.fighters[0].hp>950 and g.fighters[0].hp<1000 and g.fighters[0].mode=="skill","hardening")
	setup(C.WAVER,0,420)
	g.step(Game.SKILL,0)
	play(46)
	check(g.fighters[1].guard==58,"command weakens guard")
	setup(C.KAKASHI,0,420)
	g.fighters[0].meter=100
	g.step(Game.SUPER,0)
	g.fighters[1].x+=90
	play(82)
	check(absf(g.fighters[1].x-890)<34,"vortex pulls in")
	setup(C.ARMIN,0,420)
	g.fighters[0].meter=100
	g.step(Game.SUPER,0)
	g.fighters[1].x=1310
	play(150)
	check(g.fighters[1].hp==1000,"escape blast")
	for id in C.COUNT:
		check(C.index_after(C.index_after(id,1),-1)==id,"page order")

var errors := 0

func check(ok: bool, label: String):
	if not ok:
		errors += 1
		printerr("FAIL: ", label)

func setup(a:=0,b:=1,d:=145):
	g.start(a,b,false,1)
	g.intro = 0
	g.fighters[0].x = 470
	g.fighters[1].x = 470+d

func play(n: int,a:=0,b:=0):
	for i in n: g.step(a,b)

func _initialize():
	support_tests()
	setup()
	g.step(Game.LIGHT,Game.LIGHT)
	play(9)
	check(g.fighters[0].hp<1000 and g.fighters[1].hp<1000,"trade")
	setup()
	g.step(Game.HEAVY,Game.BLOCK)
	play(20,0,Game.BLOCK)
	check(g.fighters[1].hp>970 and g.fighters[1].guard<70,"guard")
	g.fighters[1].guard = 10
	play(25,0,Game.BLOCK)
	g.step(Game.HEAVY,Game.BLOCK)
	play(16,0,Game.BLOCK)
	check(g.fighters[1].mode=="broken","guard break")
	setup()
	g.step(Game.LIGHT,0)
	play(8)
	g.step(Game.LIGHT,0)
	play(10)
	g.step(Game.LIGHT,0)
	play(16)
	check(g.fighters[0].combo==3 and g.fighters[1].hp<820,"jab cancel chain")
	setup()
	g.step(Game.JUMP|Game.RIGHT,0)
	play(18,Game.RIGHT)
	g.step(Game.DASH|Game.RIGHT,0)
	play(60,Game.RIGHT)
	check(g.fighters[0].grounded() and g.fighters[0].x>g.fighters[1].x and g.fighters[0].face==-1,"cross up")
	play(210,Game.RIGHT,Game.RIGHT)
	check(g.fighters[0].x<=Game.MAX_X and absf(g.fighters[0].x-g.fighters[1].x)>=112,"corner")
	setup()
	g.step(Game.HEAVY,0)
	play(8)
	g.step(0,Game.DASH|Game.RIGHT)
	play(8)
	check(g.fighters[1].hp==1000,"dodge")
	for id in Game.Cast.COUNT:
		setup(id,(id+1)%Game.Cast.COUNT,420)
		g.step(Game.SKILL,0)
		play(80)
		var damage: int = 1000-g.fighters[1].hp
		print("Skill ",id," damage ",damage)
		check(damage>=100 and damage<200,"skill "+str(id))
		setup(id,(id+1)%Game.Cast.COUNT,420)
		g.fighters[0].meter = 100
		g.step(Game.SUPER,0)
		check(g.cutin==Game.CUT and g.fighters[0].meter==0,"cutin")
		play(152)
		damage = 1000-g.fighters[1].hp
		print("Super ",id," damage ",damage)
		check(super_ok(id,damage),"super "+str(id))
	setup()
	g.clock=1
	g.step(0,0)
	check(g.winner==-1 and g.ending==1,"draw")
	play(130)
	check(g.intro>0 and g.wins==[0,0],"repeat draw")
	for level in 3:
		for id in Game.Cast.COUNT:
			g.start(0,id,true,level,321+id)
			for frame in 16000:
				g.step(0,0)
				if g.finished: break
			check(g.wins[1]==2 and g.finished,"cpu "+str(id)+" level "+str(level))
			print("CPU ", level, "/", id, " match length ",g.ticks)
	for left in Game.Cast.COUNT:
		for right in Game.Cast.COUNT:
			setup(left,right,420)
			g.fighters[1].meter = 100
			g.step(0,Game.SUPER)
			play(150)
			check(super_ok(right,1000-g.fighters[0].hp) and g.fighters[1].hp==1000,"2P super %d vs %d"%[right,left])
			setup(left,right,420)
			g.fighters[1].meter = 100
			g.step(Game.BLOCK,Game.SUPER)
			play(150,Game.BLOCK)
			check(g.fighters[0].hp>651,"guard mitigates 2P super %d"%right)
	print("Checked all ordered pairs and defense")
	print("Test failures: ",errors)
	quit(1 if errors>0 else 0)
