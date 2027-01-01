extends RefCounted

# IDs are shared by the combat simulation, portraits and 12-pose animation sheets.
enum { SOL, MIST, KITE, IRIS, GOKU, NARUTO, EREN, SASUKE, SABER, GIL, LANCER, BERSERKER,
	VEGETA, GOHAN, TRUNKS, SHENRON, MIKASA, LEVI, ARMIN, TITAN, KAKASHI, SAKURA, KURAMA, WAVER, RIDER, KIRITSUGU, IRISVIEL, KIREI }
const PAGES := [
	[GOKU,VEGETA,GOHAN,TRUNKS,SHENRON],
	[NARUTO,SASUKE,KAKASHI,SAKURA,KURAMA],
	[EREN,MIKASA,LEVI,ARMIN,TITAN],
	[SABER,GIL,LANCER,BERSERKER,RIDER],
	[WAVER,KIRITSUGU,IRISVIEL,KIREI],
	[SOL,MIST,KITE,IRIS]
]
const NAMES := ["曜拳","雾隐","赤枭","紫冕","孙悟空","鸣人","艾伦","佐助","阿尔托莉雅","吉尔伽美什","迪卢木多","兰斯洛特",
	"贝吉塔","孙悟饭","特兰克斯","神龙",
	"三笠","利威尔","阿尔敏","进击的巨人",
	"卡卡西","春野樱","九尾","韦伯",
	"伊斯坎达尔","卫宫切嗣","爱丽丝菲尔","言峰绮礼"]
const ROMAN := ["SOL","MIST","KITE","IRIS","GOKU","NARUTO","EREN","SASUKE","SABER","ARCHER","LANCER","BERSERKER",
	"VEGETA","GOHAN","TRUNKS","SHENRON",
	"MIKASA","LEVI","ARMIN","TITAN",
	"KAKASHI","SAKURA","KURAMA","WAVER",
	"RIDER","KIRITSUGU","IRISVIEL","KIREI"]
const KEYS := [
	"sol","mist","kite","iris",
	"goku","naruto","eren","sasuke",
	"saber","gil","lancer","berserker",
	"vegeta","gohan","trunks","shenron",
	"mikasa","levi","armin","attack_titan",
	"kakashi","sakura","kurama","waver",
	"iskandar","kiritsugu","irisviel","kirei"
]
const STYLE := ["爆气拳师","幻影忍者","飞索双刃","圣剑骑士","龙珠  /  赛亚人","火影忍者  /  漩涡鸣人","进击的巨人  /  调查兵团","火影忍者  /  宇智波佐助","Fate/Zero  /  剑之骑士","Fate/Zero  /  英雄王","Fate/Zero  /  枪之骑士","Fate/Zero  /  狂战士",
	"赛亚人王子","混血赛亚人","未来剑士","七龙珠守护者",
	"调查兵团","调查兵团兵长","调查兵团军师","艾伦巨人形态",
	"拷贝忍者","医疗忍者","九喇嘛","骑兵的御主",
	"征服王","魔术师杀手","炼金术师","代行者"]
const SKILLS := ["烈阳弹","双影袭","飞索突刺","星落剑","气功弹","影分身之术","立体机动","豪火球之术","风王铁槌","宝具投射","必灭的黄蔷薇","魔剑重斩",
	"大爆炸攻击","魔闪光","燃烧攻击","龙吟",
	"双刃突袭","立体机动斩","信号弹","硬质化",
	"雷切","樱花冲","查克拉之爪","魔术支援",
	"神威车轮","固有时制御","银丝使魔","黑键"]
const ULT := ["焚天贯日炮","千影 · 瞬狱","绯空十字斩","王庭 · 万剑裁决","龟派气功","风遁 · 螺旋手里剑","进击的巨人","千鸟","誓约胜利之剑","王之财宝","破魔的红蔷薇","无毁的湖光",
	"终极闪光","父子龟派气功","闪光斩击","神龙许愿 · 复生",
	"雷枪 · 齐射","回转斩","超大型巨人","硬质化 · 崩拳",
	"万花筒 · 神威","百豪之术","尾兽玉","令咒 · 征服王",
	"王之军势","起源弹","银之鹰 · 束缚","八极拳 · 靠山崩"]
const HUE := [Color("ff7d25"),Color("27f6d9"),Color("ff274b"),Color("c282ff"),
	Color("39ceff"),Color("ff9a23"),Color("42e5a6"),Color("a580ff"),
	Color("ffe05a"),Color("ffae26"),Color("ff3559"),Color("df45ff"),
	Color("ffe32f"),Color("78caff"),Color("b693ff"),Color("72f986"),
	Color("ff5063"),Color("63ffd7"),Color("ffa750"),Color("ff825a"),
	Color("74ccff"),Color("ff81c6"),Color("ff792c"),Color("76fab2"),
	Color("ffae40"),Color("68e6ff"),Color("b0f7ff"),Color("fd4564")]
const GUIDE := [
	"发射火球，奥义横扫前方。起跳可越过光束。",
	"双影先后突袭，奥义围攻锁定点。冲刺撤离。",
	"飞索近身连斩，奥义腾空俯冲。拉开距离。",
	"预判落剑，奥义召唤剑雨。离开标记区域。",
	"快速发射气功弹。奥义贯穿前方，起跳闪避。",
	"两名分身先后突击。奥义在锁定位置引爆。",
	"用钢索突进斩击。巨人重拳落下前冲出标记。",
	"以火球牵制，蓄雷突刺。避开突进的终点。",
	"挥出风刃。圣剑光柱横扫前方，及时防御。",
	"召唤宝具定点轰击。离开金色涟漪范围。",
	"快速突进双枪连刺。奥义可追击空中目标。",
	"挥出暗红剑气。魔剑在标记范围连续劈斩。",
	"单手轰出蓝色气弹。金色光束可跳过。",
	"短蓄力发射魔闪光。父子合力贯穿前方。",
	"火球牵制，近身连斩后以掌心炮收尾。",
	"龙吟震地。首次许愿可抵消一次致死伤害。",
	"飞索突进后双斩。离开雷枪交汇点。",
	"飞索突进三连。回转斩会追击到起跳点。",
	"信号弹呼叫炮击。变身前远离爆心。",
	"硬化冲锋能扛住攻击，崩拳会击飞对手。",
	"雷切近身突刺。神威会把目标拉入漩涡。",
	"怪力震碎地面。百豪解印可回血并追击。",
	"伸出查克拉巨爪。远离紫黑色爆心。",
	"以术式削弱防御。三道令咒召来骑兵。",
	"牛车碾过前方，军势分三波冲锋。",
	"加速突进射击。起源弹命中会削减能量。",
	"银丝结成猎鹰。束缚结束前无法冲刺。",
	"黑键齐射。八极拳近身后以靠击收尾。"
]
const SPEED := [7.6,9.2,8.7,7.0,8.3,9.1,8.8,8.7,7.7,7.1,8.5,7.2,
	8.1,8.4,8.7,6.8,9.1,9.6,8.2,6.9,8.8,8.3,7.3,8,7.4,9,7.9,8.2]
const REACH := [166.0,174.0,183.0,199.0,169.0,164.0,189.0,181.0,192.0,174.0,211.0,196.0,
	167,171,198,211,192,181,165,221,180,177,218,160,204,173,170,188]
const POWER := [1.12,0.98,1.0,1.02,1.09,1.0,0.98,1.0,1.03,1.06,0.94,1.08,
	1.11,1.04,0.99,1.01,0.99,0.94,0.95,1.15,1.02,1.12,1.07,0.95,1.1,0.96,0.96,1.08]
const SKILL_RANGE := [950,740,545,900,1060,820,570,810,915,997,590,850,
	1030,930,990,860,580,620,955,620,620,600,710,905,835,630,980,948]
const SKILL_FRAMES := [35,32,37,43,30,34,37,42,36,41,33,39,
	37,33,34,43,35,33,43,43,34,41,38,37,43,31,38,35]
# Explicit frame data: startup (first active/release frame) and active_end (last active frame).
# Recovery frames = SKILL_FRAMES[id] - SKILL_ACTIVE_END[id].
const SKILL_STARTUP := [9,9,10,22,9,9,10,9,9,17,10,9,
	11,11,11,16,17,14,20,24,18,22,14,17,18,12,11,14]
const SKILL_ACTIVE_END := [13,18,20,24,13,18,20,13,13,29,20,13,
	14,14,14,30,23,24,34,26,21,24,26,27,28,21,14,22]
const SKILL_POSE := [11,6,6,5,11,5,6,11,6,11,6,6,
	11,5,11,11,6,6,4,6,6,6,6,11,11,5,11,5]
const ULT_POSE := [11,5,6,11,11,11,4,11,11,11,6,6,
	11,11,6,11,11,6,4,6,11,6,11,11,5,11,11,6]
const COUNT := KIREI + 1

static func skill_recovery(id: int) -> int:
	return maxi(0, SKILL_FRAMES[id] - SKILL_ACTIVE_END[id])

static func page_of(id: int) -> int:
	for page in PAGES.size():
		if id in PAGES[page]: return page
	return -1

static func index_after(id: int, offset: int) -> int:
	var order := []
	for page in PAGES: order.append_array(page)
	return order[posmod(order.find(id)+offset,COUNT)]
