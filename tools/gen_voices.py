"""Generate trilingual (ja / zh / en) skill & ultimate voice lines for Rift Duel."""
import asyncio
from pathlib import Path
import edge_tts

ROOT = Path(__file__).resolve().parent.parent / "art" / "voices"

# (id, gender_archetype, ja_skill, ja_ult, zh_skill, zh_ult, en_skill, en_ult)
# Archetypes: hero_m, cool_m, youth_m, deep_m, titan_m, agile_f, regal_f, spirited_f
CAST = [
    (0, "hero_m", "烈陽弾！", "焚天貫日砲！", "烈阳弹！", "焚天贯日炮！", "Solar Flare!", "Sunburst Cannon!"),
    (1, "cool_m", "双影襲！", "千影、瞬獄！", "双影袭！", "千影，瞬狱！", "Twin Shadow Strike!", "Thousand Shadow Prison!"),
    (2, "agile_f", "フックアサルト！", "緋空十字斬！", "飞索突刺！", "绯空十字斩！", "Grapple Thrust!", "Crimson Cross Slash!"),
    (3, "regal_f", "星落剣！", "王庭、万剣裁決！", "星落剑！", "王庭，万剑裁决！", "Starfall Blade!", "Royal Verdict, Ten Thousand Blades!"),
    (4, "hero_m", "気功弾！", "かめはめ波ぁー！", "气功弹！", "龟派气功！", "Ki Blast!", "Kamehameha!"),
    (5, "youth_m", "影分身の術！", "風遁、螺旋手裏剣！", "影分身之术！", "风遁，螺旋手里剑！", "Shadow Clone Jutsu!", "Wind Style, Rasenshuriken!"),
    (6, "hero_m", "立体機動！", "進撃の巨人！", "立体机动！", "进击的巨人！", "Omni-Directional Strike!", "Attack Titan!"),
    (7, "cool_m", "火遁、豪火球の術！", "千鳥！", "豪火球之术！", "千鸟！", "Fire Style, Fireball Jutsu!", "Chidori!"),
    (8, "regal_f", "ストライク・エア！", "エクスカリバー！", "风王铁槌！", "誓约胜利之剑！", "Strike Air!", "Excalibur!"),
    (9, "deep_m", "雑種め、沈め！", "ゲート・オブ・バビロン！", "宝具投射！", "王之财宝！", "Bow before me!", "Gate of Babylon!"),
    (10, "cool_m", "ゲイ・ボウ！", "ゲイ・ジャルグ！", "必灭的黄蔷薇！", "破魔的红蔷薇！", "Gae Buidhe!", "Gae Dearg!"),
    (11, "titan_m", "アロンダイト！", "アロンダイト、オーバーロード！", "魔剑重斩！", "无毁的湖光！", "Arondight Slash!", "Arondight Overload!"),
    (12, "deep_m", "ビッグバンアタック！", "ファイナルフラッシュ！", "大爆炸攻击！", "终极闪光！", "Big Bang Attack!", "Final Flash!"),
    (13, "youth_m", "魔閃光！", "親子かめはめ波！", "魔闪光！", "父子龟派气功！", "Masenko!", "Father-Son Kamehameha!"),
    (14, "cool_m", "バーニングアタック！", "シャイニングソードアタック！", "燃烧攻击！", "闪光斩击！", "Burning Attack!", "Shining Sword Attack!"),
    (15, "titan_m", "神龍の咆哮！", "さあ、願いを言え！", "龙吟！", "神龙许愿，复生！", "Dragon's Roar!", "Speak your wish!"),
    (16, "agile_f", "双刃突撃！", "雷槍、一斉射撃！", "双刃突袭！", "雷枪，齐射！", "Twin Blade Assault!", "Thunder Spear Barrage!"),
    (17, "cool_m", "削ぎ落とす！", "回転斬り！", "立体机动斩！", "回转斩！", "Spinning Slash!", "Cyclone Blade!"),
    (18, "youth_m", "信号弾、砲撃要請！", "超大型巨人！", "信号弹！", "超大型巨人！", "Signal Flare!", "Colossal Titan!"),
    (19, "titan_m", "硬質化！", "硬質化、崩拳！", "硬质化！", "硬质化，崩拳！", "Hardening!", "Hardened Smash!"),
    (20, "cool_m", "雷切！", "万華鏡、神威！", "雷切！", "万花筒，神威！", "Lightning Blade!", "Mangekyo, Kamui!"),
    (21, "spirited_f", "しゃーんなろー！桜花衝！", "忍法、百豪の術！", "樱花冲！", "百豪之术！", "Cherry Blossom Impact!", "Strength of a Hundred Seal!"),
    (22, "titan_m", "チャクラの爪！", "尾獣玉！", "查克拉之爪！", "尾兽玉！", "Chakra Claw!", "Tailed Beast Bomb!"),
    (23, "youth_m", "魔術支援！", "令呪をもって命ずる、ライダー！", "魔术支援！", "令咒，征服王！", "Magecraft Support!", "By my Command Seal, Rider!"),
    (24, "titan_m", "ゴルディアス・ホイール！", "アイオニオン・ヘタイロイ！", "神威车轮！", "王之军势！", "Gordius Wheel!", "Ionian Hetairoi!"),
    (25, "deep_m", "固有時制御！", "起源弾！", "固有时制御！", "起源弹！", "Time Alter!", "Origin Bullet!"),
    (26, "regal_f", "銀糸の使い魔！", "銀の鷹、拘束！", "银丝使魔！", "银之鹰，束缚！", "Silver Thread Familiar!", "Silver Falcon, Bind!"),
    (27, "deep_m", "黒鍵！", "八極拳、鉄山靠！", "黑键！", "八极拳，靠山崩！", "Black Keys!", "Bajiquan, Iron Mountain Lean!"),
]

PROFILES = {
    "ja": {
        "hero_m":     ("ja-JP-KeitaNeural",  "+4Hz",  "+12%"),
        "youth_m":    ("ja-JP-KeitaNeural",  "+12Hz", "+14%"),
        "cool_m":     ("ja-JP-KeitaNeural",  "-4Hz",  "+8%"),
        "deep_m":     ("ja-JP-KeitaNeural",  "-12Hz", "+4%"),
        "titan_m":    ("ja-JP-KeitaNeural",  "-22Hz", "-4%"),
        "agile_f":    ("ja-JP-NanamiNeural", "-2Hz",  "+12%"),
        "regal_f":    ("ja-JP-NanamiNeural", "-8Hz",  "+6%"),
        "spirited_f": ("ja-JP-NanamiNeural", "+8Hz",  "+15%"),
    },
    "zh": {
        "hero_m":     ("zh-CN-YunjianNeural", "+4Hz",  "+12%"),
        "youth_m":    ("zh-CN-YunxiNeural",   "+8Hz",  "+14%"),
        "cool_m":     ("zh-CN-YunxiNeural",   "-6Hz",  "+8%"),
        "deep_m":     ("zh-CN-YunyangNeural", "-8Hz",  "+4%"),
        "titan_m":    ("zh-CN-YunjianNeural", "-18Hz", "-6%"),
        "agile_f":    ("zh-CN-XiaoyiNeural",  "+0Hz",  "+12%"),
        "regal_f":    ("zh-CN-XiaoxiaoNeural","-6Hz",  "+6%"),
        "spirited_f": ("zh-CN-XiaoyiNeural",  "+8Hz",  "+15%"),
    },
    "en": {
        "hero_m":     ("en-US-AndrewNeural",      "+4Hz",  "+10%"),
        "youth_m":    ("en-US-BrianNeural",       "+10Hz", "+12%"),
        "cool_m":     ("en-US-EricNeural",        "-2Hz",  "+8%"),
        "deep_m":     ("en-US-ChristopherNeural", "-10Hz", "+4%"),
        "titan_m":    ("en-US-RogerNeural",       "-18Hz", "-4%"),
        "agile_f":    ("en-US-EmmaNeural",        "+0Hz",  "+10%"),
        "regal_f":    ("en-US-AriaNeural",        "-6Hz",  "+4%"),
        "spirited_f": ("en-US-AnaNeural",         "+4Hz",  "+12%"),
    },
}


async def synth_one(sem: asyncio.Semaphore, text: str, voice: str, pitch: str, rate: str, out_path: Path):
    if out_path.exists() and out_path.stat().st_size > 400:
        return
    async with sem:
        for attempt in range(4):
            try:
                comm = edge_tts.Communicate(text, voice=voice, pitch=pitch, rate=rate)
                await comm.save(str(out_path))
                if out_path.stat().st_size > 400:
                    return
            except Exception as exc:
                if attempt == 3:
                    raise RuntimeError(f"Failed {out_path}: {exc}") from exc
                await asyncio.sleep(0.8 * (attempt + 1))


async def main():
    for lang in ("ja", "zh", "en"):
        (ROOT / lang).mkdir(parents=True, exist_ok=True)
    sem = asyncio.Semaphore(12)
    tasks = []
    for cid, arch, ja_s, ja_u, zh_s, zh_u, en_s, en_u in CAST:
        lines = {
            "ja": (ja_s, ja_u),
            "zh": (zh_s, zh_u),
            "en": (en_s, en_u),
        }
        for lang, (s_txt, u_txt) in lines.items():
            voice, pitch, rate = PROFILES[lang][arch]
            tasks.append(synth_one(sem, s_txt, voice, pitch, rate, ROOT / lang / f"{cid}_skill.mp3"))
            tasks.append(synth_one(sem, u_txt, voice, pitch, rate, ROOT / lang / f"{cid}_ult.mp3"))
    await asyncio.gather(*tasks)
    counts = {lang: len(list((ROOT / lang).glob("*.mp3"))) for lang in ("ja", "zh", "en")}
    total_kb = sum(p.stat().st_size for p in ROOT.rglob("*.mp3")) / 1024.0
    print(f"Generated voice clips: {counts} (total {total_kb:.1f} KB)")


if __name__ == "__main__":
    asyncio.run(main())
