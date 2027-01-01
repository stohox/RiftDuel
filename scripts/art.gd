extends Node2D

const Game = preload("res://scripts/duel.gd")
const Music = preload("res://scripts/audio.gd")
const BG = preload("res://art/shrine.png")
const PORT = preload("res://art/port.png")
const TITAN = "res://art/titan.png"
const FACES = ["res://art/faces.png","res://art/heroes.png","res://art/fate.png",
	"res://art/dragon_faces.png","res://art/scout_faces.png","res://art/ninja_faces.png","res://art/zero_faces.png"]
const ATLAS = [
	"res://art/sol.png","res://art/mist.png","res://art/kite.png","res://art/iris.png",
	"res://art/goku.png","res://art/naruto.png","res://art/eren.png","res://art/sasuke.png",
	"res://art/saber.png","res://art/gil.png","res://art/lancer.png","res://art/berserker.png",
	"res://art/vegeta.png","res://art/gohan.png","res://art/trunks.png","res://art/shenron.png",
	"res://art/mikasa.png","res://art/levi.png","res://art/armin.png","res://art/attack_titan.png",
	"res://art/kakashi.png","res://art/sakura.png","res://art/kurama.png","res://art/waver.png",
	"res://art/iskandar.png","res://art/kiritsugu.png","res://art/irisviel.png","res://art/kirei.png"]
const Cast = preload("res://scripts/roster.gd")
const NAMES := Cast.NAMES
const ROMAN := Cast.ROMAN
const STYLE := Cast.STYLE
const SKILLS := Cast.SKILLS
const ULT := Cast.ULT
const HUE := Cast.HUE
var harbor := false
const TEAM := [Color("42edff"),Color("ff3968")]
const INK := Color("0b0d19")
const PAPER := Color("f8f8f2")
const GOLD := Color("ffe244")
const GREY := Color("b4bece")
const CENTER := Vector2(720,405)
const SCREEN := Rect2(0,0,1440,810)
# Atlas rectangles are left, top, right, sole line and center of balance.
const FRAMES := [
	[[60,1,289,355,175],[419,27,651,354,530],[748,25,1021,353,882],[1099,52,1421,351,1262],
	[23,385,324,707,166],[374,374,675,706,501],[678,443,1106,705,860],[1106,361,1446,705,1210],
	[35,736,312,1074,170],[367,740,688,1074,526],[756,719,977,991,866],[1069,731,1422,1074,1219]],
	[[14,3,292,346,195],[378,25,665,344,539],[738,18,1009,341,909],[1106,46,1425,337,1288],
	[10,387,326,696,175],[363,381,717,696,511],[700,418,1113,692,877],[1094,365,1441,696,1222],
	[11,736,303,1060,173],[346,734,666,1059,524],[696,714,993,965,873],[1070,748,1409,1059,1228]],
	[[39,2,283,339,175],[385,33,638,338,518],[744,34,1004,340,878],[1106,73,1396,335,1256],
	[10,384,336,691,170],[367,401,714,691,487],[651,443,1138,688,828],[1102,370,1439,690,1223],
	[12,727,304,1065,161],[348,728,643,1065,496],[697,718,1007,951,867],[1086,746,1412,1059,1220]],
	[[10,0,281,349,180],[383,34,649,348,545],[751,28,1041,348,906],[1092,81,1410,348,1274],
	[9,373,308,687,166],[341,393,729,686,476],[669,441,1137,682,858],[1088,363,1442,687,1194],
	[35,759,310,1069,174],[346,747,653,1069,507],[723,702,1018,959,879],[1079,738,1405,1069,1229]],
	# goku
	[[65,15,269,352,166],[424,43,631,351,527],[779,47,1021,352,895],[1119,81,1419,346,1269],
	[29,392,303,707,161],[376,391,681,707,503],[704,438,1073,706,881],[1116,374,1436,707,1209],
	[37,757,299,1068,167],[385,747,669,1066,539],[804,721,982,985,889],[1105,745,1394,1069,1235]],
	# naruto
	[[81,1,308,352,197],[430,40,652,351,536],[762,26,994,349,890],[1104,60,1410,351,1260],
	[32,391,323,707,174],[383,390,695,707,517],[704,454,1090,705,882],[1096,368,1430,707,1208],
	[42,772,322,1074,173],[380,746,661,1076,536],[783,718,959,977,869],[1062,730,1448,1075,1210]],
	# eren
	[[13,7,354,357,177],[367,52,694,357,515],[739,39,1069,354,893],[1089,79,1433,356,1250],
	[12,383,341,696,157],[357,400,727,694,480],[676,454,1102,689,824],[1076,372,1436,693,1209],
	[11,731,299,1070,178],[355,739,708,1067,521],[727,695,1066,943,888],[1090,746,1434,1072,1238]],
	# sasuke
	[[74,3,273,354,171],[407,27,633,355,515],[739,36,976,353,864],[1097,67,1395,353,1253],
	[33,372,293,715,164],[350,389,724,715,479],[660,449,1169,706,836],[1118,376,1435,710,1204],
	[35,759,284,1077,160],[377,748,650,1077,508],[717,721,923,966,829],[1010,728,1448,1077,1150]],
	# saber
	[[33,9,290,337,147],[364,37,656,337,494],[723,34,1035,336,864],[1097,71,1439,334,1248],
	[6,387,273,685,155],[302,403,702,684,449],[620,441,1139,676,792],[1128,362,1435,683,1212],
	[31,724,274,1070,148],[311,765,603,1072,476],[647,707,908,961,791],[911,791,1444,1068,1091]],
	# gil
	[[46,4,272,351,175],[386,40,643,351,525],[747,37,1019,350,895],[1095,92,1413,347,1264],
	[19,401,323,695,157],[367,387,674,695,501],[695,464,1092,692,878],[1096,371,1436,693,1195],
	[24,770,322,1069,172],[389,764,675,1069,521],[727,723,990,1005,897],[1082,729,1414,1076,1213]],
	# lancer
	[[9,15,346,343,157],[378,58,710,341,514],[739,48,1070,339,863],[1110,84,1444,337,1249],
	[4,402,345,688,161],[349,407,722,684,477],[676,467,1141,682,831],[1114,386,1439,687,1226],
	[30,775,284,1043,154],[356,771,658,1044,514],[687,730,1016,948,834],[1008,793,1445,1045,1156]],
	# berserker
	[[23,11,290,345,178],[396,41,650,344,526],[767,34,1014,338,906],[1096,70,1426,338,1263],
	[32,368,292,690,166],[348,402,723,688,488],[681,437,1119,681,813],[1101,369,1434,689,1229],
	[31,729,292,1061,161],[348,776,685,1053,516],[695,729,955,971,844],[977,767,1441,1055,1157]],
	# vegeta
	[[84,0,278,356,181],[418,38,642,352,528],[767,24,1014,352,891],[1099,54,1408,344,1263],
	[25,373,295,703,155],[378,373,672,703,499],[694,424,1084,692,852],[1128,375,1435,703,1217],
	[37,743,296,1074,169],[385,752,626,1066,515],[777,720,945,1004,863],[1066,748,1382,1077,1192]],
	# gohan
	[[88,8,263,351,176],[408,51,629,351,516],[747,49,980,348,864],[1102,83,1396,344,1258],
	[32,391,290,696,156],[366,387,653,697,484],[660,446,1056,696,820],[1111,375,1433,696,1204],
	[24,774,260,1072,144],[333,763,636,1072,497],[714,726,885,976,801],[962,750,1448,1072,1093]],
	# trunks
	[[80,10,275,347,178],[404,47,644,347,522],[769,46,1007,345,888],[1099,87,1410,345,1264],
	[30,349,308,705,163],[373,403,704,706,509],[704,452,1124,706,874],[1122,373,1440,707,1214],
	[54,756,301,1069,180],[406,731,638,1071,531],[767,712,997,971,884],[1070,753,1403,1071,1203]],
	# shenron
	[[34,15,324,331,179],[373,131,704,328,539],[730,73,1064,327,897],[1087,52,1445,326,1259],
	[18,356,320,699,169],[361,382,671,690,504],[680,453,1072,643,837],[1089,384,1441,653,1244],
	[34,766,303,1067,169],[371,740,658,1064,515],[734,701,1028,1041,881],[1089,725,1439,1057,1264]],
	# mikasa
	[[37,10,323,355,180],[405,36,687,354,538],[758,53,1044,350,901],[1114,90,1409,346,1285],
	[44,392,334,709,189],[343,402,732,704,491],[660,457,1148,704,855],[1100,376,1432,710,1216],
	[57,743,291,1074,181],[360,754,684,1063,525],[716,727,1003,970,860],[1010,780,1448,1069,1176]],
	# levi
	[[41,15,311,347,200],[391,50,680,346,564],[754,46,1031,344,906],[1096,102,1412,344,1286],
	[28,407,309,700,183],[361,404,710,696,522],[709,451,1132,688,908],[1098,377,1428,692,1227],
	[39,749,296,1058,193],[352,762,682,1055,547],[732,736,963,952,861],[987,784,1424,1053,1201]],
	# armin
	[[23,10,315,347,169],[375,44,678,344,517],[734,35,1012,339,873],[1096,68,1382,333,1262],
	[24,361,275,702,150],[341,396,720,701,485],[699,454,1130,688,871],[1104,380,1426,701,1217],
	[32,726,275,1068,161],[362,757,638,1066,503],[667,726,982,940,825],[995,730,1437,1061,1163]],
	# attack_titan
	[[63,0,292,358,178],[389,33,612,357,498],[769,19,1018,355,894],[1096,68,1433,352,1275],
	[33,381,328,714,175],[342,385,670,714,476],[683,454,1090,710,848],[1098,365,1437,715,1196],
	[33,749,310,1077,174],[373,742,663,1077,530],[746,718,966,965,858],[1051,799,1422,1076,1199]],
	# kakashi
	[[65,5,293,356,179],[415,40,646,356,528],[738,37,985,354,862],[1094,71,1418,354,1266],
	[32,393,323,711,172],[363,399,682,710,494],[685,448,1087,709,848],[1115,371,1430,715,1206],
	[39,759,293,1075,169],[392,746,633,1071,522],[732,727,957,939,847],[1027,778,1443,1070,1189]],
	# sakura
	[[76,6,292,356,184],[426,39,632,354,527],[763,38,1000,351,882],[1115,73,1393,352,1262],
	[38,401,309,718,168],[381,393,693,715,509],[679,457,1067,712,836],[1112,371,1438,714,1207],
	[42,764,303,1077,175],[384,752,646,1076,525],[771,726,966,963,870],[1075,812,1425,1077,1215]],
	# kurama
	[[10,47,328,307,169],[367,68,685,307,526],[720,62,1052,305,886],[1081,84,1442,294,1254],
	[3,376,319,659,161],[361,392,705,653,519],[719,411,1075,647,861],[1087,411,1448,646,1246],
	[8,764,342,1025,175],[361,747,697,1031,529],[721,738,1068,986,895],[1085,748,1435,1031,1260]],
	# waver
	[[90,5,264,345,177],[435,41,627,344,529],[769,36,981,343,875],[1111,83,1394,342,1261],
	[25,395,295,707,155],[356,398,651,706,477],[685,460,1101,701,853],[1127,395,1436,706,1217],
	[50,786,267,1076,161],[393,764,622,1076,517],[774,742,954,972,866],[1075,781,1405,1076,1228]],
	# iskandar
	[[18,13,294,336,181],[371,40,653,333,540],[728,40,1027,328,892],[1085,84,1439,329,1297],
	[3,371,319,678,177],[340,392,715,675,513],[685,434,1101,673,881],[1093,371,1444,674,1230],
	[14,764,294,1051,182],[329,758,658,1052,523],[692,699,964,948,844],[1006,774,1443,1052,1220]],
	# kiritsugu
	[[29,11,281,349,178],[391,46,637,348,539],[723,46,989,347,869],[1087,91,1400,347,1275],
	[17,400,301,704,173],[343,405,703,704,509],[676,469,1095,703,873],[1100,374,1439,702,1232],
	[9,759,305,1071,187],[382,763,638,1071,533],[695,727,963,957,845],[994,767,1429,1072,1207]],
	# irisviel
	[[85,5,282,348,184],[414,36,643,349,526],[762,31,1002,348,882],[1100,73,1401,348,1260],
	[49,390,311,708,175],[391,377,659,708,501],[697,424,1066,708,846],[1094,372,1441,708,1195],
	[35,758,315,1075,178],[350,751,674,1075,525],[763,727,970,972,869],[1104,735,1402,1075,1223]],
	# kirei
	[[58,8,296,355,198],[406,43,654,355,555],[747,44,989,354,880],[1107,96,1439,352,1306],
	[20,392,320,712,185],[356,389,700,712,514],[668,444,1084,711,864],[1097,366,1440,712,1231],
	[24,763,300,1074,190],[408,748,627,1074,537],[754,728,980,953,881],[990,771,1370,1074,1176]]
]
var touch_ui := OS.has_feature("mobile") or OS.has_feature("web") or "--touch" in OS.get_cmdline_user_args()
var ui: Font
var display: Font
var bold: Font
var textures := {}
var sim := Game.new()
var sound := Music.new()
var time := 0.0
var camera := Transform2D.IDENTITY
var glow_texture: GradientTexture2D
var slices := []

func texture(path: String) -> Texture2D:
	if not textures.has(path): textures[path]=load(path)
	return textures[path]

func trim_art(choices: Array,selection: bool):
	var keep := []
	for id in choices:
		keep.append(FACES[id/4])
		if not selection:
			keep.append(ATLAS[id])
			if id==Cast.GOHAN: keep.append(ATLAS[Cast.GOKU])
			if id==Cast.EREN: keep.append(TITAN)
			if id in [Cast.WAVER,Cast.RIDER]: keep.append("res://art/gordius.png")
			if id==Cast.RIDER: keep.append("res://art/legion.png")
			if id==Cast.ARMIN: keep.append("res://art/colossus.png")
	for path in textures.keys():
		if path not in keep: textures.erase(path)
	for path in keep: texture(path)

func init_art():
	if touch_ui:
		ui=load("res://art/RiftSC.ttf")
		bold=ui
		display=ui
	else:
		var body := SystemFont.new()
		body.font_names = PackedStringArray(["Microsoft YaHei UI","Microsoft YaHei","Noto Sans CJK SC","PingFang SC","Source Han Sans SC"])
		body.font_weight = 600
		var title := SystemFont.new()
		title.font_names = body.font_names
		title.font_weight = 900
		var digits := SystemFont.new()
		digits.font_names = PackedStringArray(["Impact","Bahnschrift","Arial Black","DejaVu Sans"])
		digits.font_weight = 800
		ui=body
		display=digits
		bold=title
	glow_texture = GradientTexture2D.new()
	glow_texture.width = 128
	glow_texture.height = 128
	glow_texture.fill = GradientTexture2D.FILL_RADIAL
	glow_texture.fill_from = Vector2(0.5,0.5)
	glow_texture.fill_to = Vector2(1,0.5)
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0,0.12,0.38,0.7,1.0])
	gradient.colors = PackedColorArray([Color.WHITE,Color.WHITE,Color(1,1,1,0.5),Color(1,1,1,0.12),Color.TRANSPARENT])
	glow_texture.gradient = gradient
	slices.resize(Cast.COUNT)
	add_child(sound)

# Clip protruding weapons where two poses share the same horizontal range.
func frame_region(id: int, pose: int) -> Array:
	var r: Array = FRAMES[id][pose]
	var l: int = r[0]
	var top: int = r[1]
	var right: int = r[2]
	var bottom: int = r[3]+3
	var polygon := PackedVector2Array([Vector2(l,top),Vector2(right,top),Vector2(right,bottom),Vector2(l,bottom)])
	if id in [Cast.MIST,Cast.KITE,Cast.IRIS]:
		var seam: int = [0,674,631,624][id]
		var height: int = [0,523,493,503][id]
		if pose == 5:
			polygon = PackedVector2Array([Vector2(l,top),Vector2(right,top),Vector2(right,height),Vector2(seam,height),Vector2(seam,bottom),Vector2(l,bottom)])
		if pose == 6:
			polygon = PackedVector2Array([Vector2(l,height),Vector2(739,height),Vector2(739,top),Vector2(1055,top),Vector2(1055,520),Vector2(right,520),Vector2(right,bottom),Vector2(l,bottom)])
		if pose == 7:
			polygon = PackedVector2Array([Vector2(l,top),Vector2(right,top),Vector2(right,bottom),Vector2(1142,bottom),Vector2(1142,520),Vector2(l,520)])
	elif id in [Cast.EREN,Cast.SASUKE,Cast.SABER,Cast.LANCER,Cast.BERSERKER]:
		var seam := 604 if id==Cast.SABER else 641
		var level := 506 if id==Cast.SABER else 520
		var cut := 1172 if id==Cast.SASUKE else 1147
		if pose==5:
			polygon = PackedVector2Array([Vector2(l,top),Vector2(right,top),Vector2(right,level),Vector2(seam,level),Vector2(seam,bottom),Vector2(l,bottom)])
		elif pose==6:
			polygon = PackedVector2Array([Vector2(l,level),Vector2(747,level),Vector2(747,top),Vector2(1068,top),Vector2(1068,level),Vector2(right,level),Vector2(right,596),Vector2(1068,596),Vector2(1068,bottom),Vector2(l,bottom)])
		elif pose==7:
			polygon = PackedVector2Array([Vector2(l,top),Vector2(right,top),Vector2(right,bottom),Vector2(l,bottom),Vector2(l,596),Vector2(cut,596),Vector2(cut,level),Vector2(l,level)])
	elif id in [Cast.MIKASA,Cast.LEVI,Cast.ARMIN,Cast.SAKURA,Cast.RIDER,Cast.KIRITSUGU,Cast.KIREI]:
		# Crossing weapons share parts of the cell above or beneath a neighbour.
		if pose==5:
			polygon = PackedVector2Array([Vector2(l,top),Vector2(right,top),Vector2(right,501),Vector2(654,501),Vector2(654,bottom),Vector2(l,bottom)])
		elif pose==6:
			var x1 := 1080 if id in [Cast.MIKASA,Cast.LEVI,Cast.ARMIN] else right
			var x2 := 1073 if id==Cast.RIDER else right
			polygon = PackedVector2Array([Vector2(l,501),Vector2(743,501),Vector2(743,top),Vector2(x1,top)])
			if x1!=right: polygon.append_array(PackedVector2Array([Vector2(x1,564),Vector2(right,564)]))
			if x2!=right: polygon.append_array(PackedVector2Array([Vector2(right,540),Vector2(x2,540)]))
			polygon.append_array(PackedVector2Array([Vector2(x2,bottom),Vector2(l,bottom)]))
		elif pose==7 and id in [Cast.MIKASA,Cast.LEVI,Cast.ARMIN]:
			polygon = PackedVector2Array([Vector2(l,top),Vector2(right,top),Vector2(right,bottom),Vector2(1152,bottom),Vector2(1152,564),Vector2(l,564)])
	var uv := PackedVector2Array()
	var points := PackedVector2Array()
	for pt in polygon:
		uv.append(pt / texture(ATLAS[id]).get_size())
		points.append(pt-Vector2(r[4],r[3]))
	return [points,uv]

func sprite(id: int, pose: int, pos: Vector2, face: int, tint:=Color.WHITE, size:=1.0, rot:=0.0):
	var s: float = [0.737,0.72,0.755,0.753,0.805,0.72,0.745,0.741,0.814,0.78,0.822,0.839,
		0.736,0.738,0.786,1.02,0.737,0.725,0.731,1.045,0.747,0.735,1.12,0.743,0.915,0.81,0.781,0.799][id]*size
	if slices[id]==null:
		var poses := []
		for frame in 12: poses.append(frame_region(id,frame))
		slices[id]=poses
	var data: Array = slices[id][pose]
	draw_set_transform_matrix(camera * Transform2D(rot,Vector2(s*face,s),0,pos))
	draw_polygon(data[0],PackedColorArray([tint]),data[1],texture(ATLAS[id]))
	draw_set_transform_matrix(camera)

func quad(points: Array, color: Color):
	draw_colored_polygon(PackedVector2Array(points),color)

func panel(x: float,y: float,w: float,h: float,lean: float,c: Color):
	quad([Vector2(x+lean,y),Vector2(x+w+lean,y),Vector2(x+w,y+h),Vector2(x,y+h)],c)

func line(a: Vector2,b: Vector2,c: Color,w:=2.0):
	draw_line(a,b,c,w,true)

func glow(pos: Vector2,r: float,c: Color,aspect:=1.0):
	draw_texture_rect(glow_texture,Rect2(pos-Vector2(r,r*aspect),Vector2(r*2,r*2*aspect)),false,c)

func fade(rect: Rect2, start: Color, end: Color, horizontal:=false):
	var p := rect.position
	var q := rect.end
	var colors := [start,start,end,end] if not horizontal else [start,end,end,start]
	draw_polygon(PackedVector2Array([p,Vector2(q.x,p.y),q,Vector2(p.x,q.y)]),PackedColorArray(colors))

func label(value: String,x: float,y: float,size: int,c:=PAPER,center:=false,slant:=0.0,outline:=0,latin:=false):
	var font := display if latin else (bold if size>=28 else ui)
	var width := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var start := Vector2(-width/2.0 if center else 0.0,0)
	draw_set_transform_matrix(camera * Transform2D(Vector2.RIGHT,Vector2(-slant,1),Vector2(round(x),round(y))))
	if outline>0: draw_string_outline(font,start,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,outline,INK)
	draw_string(font,start,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)
	draw_set_transform_matrix(camera)

func number(value: String,x: float,y: float,size: int,c:=PAPER,center:=true,outline:=0):
	label(value,x,y,size,c,center,0.16,outline,true)

func portrait(id: int, rect: Rect2, shear:=0.0, crop:=0.0, shade:=Color.WHITE, flip:=false):
	# Crop around the eyes, filling the target parallelogram.
	var sheet: Texture2D = texture(FACES[id/4])
	var w := sheet.get_width()*0.25-5.0
	var h := float(sheet.get_height())
	var width := minf(w,h*rect.size.aspect())*(1.0-crop)
	var height := width/rect.size.aspect()
	var x := (id%4)*sheet.get_width()*0.25+2.5+(w-width)*0.5
	var y := clampf(h*(0.397 if id in [12,13,14,15] else 0.301)-height*0.44,0,h-height)
	var p := rect.position
	var q := rect.end
	var corners := PackedVector2Array([p+Vector2(shear,0),Vector2(q.x+shear,p.y),q,Vector2(p.x,q.y)])
	var uv := PackedVector2Array()
	for pt in [Vector2(x,y),Vector2(x+width,y),Vector2(x+width,y+height),Vector2(x,y+height)]: uv.append(pt/sheet.get_size())
	if flip: uv = PackedVector2Array([uv[1],uv[0],uv[3],uv[2]])
	draw_polygon(corners,PackedColorArray([shade]),uv,sheet)

func spark(pos: Vector2, direction: Vector2, length: float, width: float, col: Color):
	var n := direction.orthogonal()*width
	quad([pos-n,pos+direction*length,pos+n,pos-direction*length*0.17],col)
