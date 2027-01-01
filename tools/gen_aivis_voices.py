"""Generate expressive Japanese anime skill & ultimate voices via AivisSpeech-Engine.

Writes hot-reloadable WAV clips directly into voice_pack/ja/<key>_{skill,ult}.wav
using multiple distinct free AivisHub voice models (with Shout / Heavy / Angry styles)
and NumPy combat DSP (onset trim, soft-clip presence, monster dual-layer reverb).
"""
import io
import json
from pathlib import Path
import urllib.parse
import urllib.request
import wave
import numpy as np

PROJECT = Path(__file__).resolve().parent.parent
MANIFEST = PROJECT / "tools" / "voice_lines.json"
OUT_DIR = PROJECT / "voice_pack" / "ja"
ENGINE = "http://127.0.0.1:10101"

# Map character key -> (preferred_speaker_substr, preferred_skill_style, preferred_ult_style, pitch_semitones, speed, fx)
# fx: "normal" | "sharp" | "deep" | "dragon" | "beast" | "titan"
CAST_MAP = {
    "sol":          ("M1",        "怒り",   "怒り",   +1.0, 1.12, "sharp"),
    "mist":         ("M2",        "ノーマル","怒り",  -1.0, 1.10, "sharp"),
    "kite":         ("凛音エル",   "Angry",  "Angry",  +0.5, 1.14, "sharp"),
    "iris":         ("F2",        "ノーマル","怒り",  -1.0, 1.04, "normal"),
    "goku":         ("F1",        "怒り",   "怒り",   -2.5, 1.10, "sharp"),   # boyish/Nozawa-inspired energy
    "naruto":       ("F1",        "怒り",   "怒り",   -1.0, 1.14, "sharp"),   # spirited youth
    "eren":         ("M1",        "怒り",   "怒り",   +0.5, 1.14, "sharp"),
    "sasuke":       ("M2",        "ノーマル","怒り",  -0.5, 1.08, "sharp"),
    "saber":        ("F2",        "怒り",   "怒り",   +0.0, 1.06, "sharp"),
    "gil":          ("阿井田",     "Mid",    "Shout",  -0.5, 1.02, "deep"),
    "lancer":       ("M2",        "怒り",   "怒り",   +0.8, 1.12, "sharp"),
    "berserker":    ("阿井田",     "Heavy",  "Shout",  -3.0, 0.98, "beast"),
    "vegeta":       ("阿井田",     "Mid",    "Shout",  +0.5, 1.08, "sharp"),
    "gohan":        ("F1",        "怒り",   "怒り",   +0.8, 1.10, "sharp"),
    "trunks":       ("M1",        "ノーマル","怒り",  +1.5, 1.10, "sharp"),
    "shenron":      ("阿井田",     "Heavy",  "Heavy",  -5.5, 0.90, "dragon"),
    "mikasa":       ("F2",        "ノーマル","怒り",  -1.2, 1.10, "sharp"),
    "levi":         ("M2",        "ノーマル","怒り",  -2.0, 1.12, "sharp"),
    "armin":        ("凛音エル",   "ノーマル","Angry",  -2.0, 1.10, "normal"),
    "attack_titan": ("阿井田",     "Heavy",  "Shout",  -6.5, 0.88, "titan"),
    "kakashi":      ("M2",        "ノーマル","怒り",  -1.5, 1.04, "normal"),
    "sakura":       ("凛音エル",   "Angry",  "Angry",  +1.0, 1.15, "sharp"),
    "kurama":       ("阿井田",     "Heavy",  "Shout",  -6.0, 0.86, "beast"),
    "waver":        ("M1",        "ノーマル","怒り",  +2.0, 1.12, "normal"),
    "iskandar":     ("阿井田",     "Shout",  "Shout",  -2.5, 1.00, "deep"),
    "kiritsugu":    ("阿井田",     "Calm",   "Mid",    -1.0, 1.05, "deep"),
    "irisviel":     ("F2",        "ノーマル","怒り",  +0.8, 1.03, "normal"),
    "kirei":        ("阿井田",     "Heavy",  "Heavy",  -2.8, 0.96, "deep"),
}


def http_get_json(url: str):
    with urllib.request.urlopen(url, timeout=30) as r:
        return json.loads(r.read().decode("utf-8"))


def http_post(url: str, body: bytes = b"", headers=None) -> bytes:
    req = urllib.request.Request(url, data=body, headers=headers or {}, method="POST")
    with urllib.request.urlopen(req, timeout=120) as r:
        return r.read()


def pick_style_id(speakers, sp_substr: str, st_name: str) -> int:
    for sp in speakers:
        if sp_substr in sp["name"]:
            for st in sp["styles"]:
                if st["name"] == st_name:
                    return int(st["id"])
            for st in sp["styles"]:
                if st_name.lower() in st["name"].lower():
                    return int(st["id"])
            return int(sp["styles"][0]["id"])
    # fallback to first available speaker
    return int(speakers[0]["styles"][0]["id"])


def wav_bytes_to_f32(raw: bytes):
    with wave.open(io.BytesIO(raw), "rb") as w:
        sr = w.getframerate()
        nch = w.getnchannels()
        sw = w.getsampwidth()
        data = w.readframes(w.getnframes())
    if sw == 2:
        x = np.frombuffer(data, dtype=np.int16).astype(np.float32) / 32768.0
    elif sw == 4:
        x = np.frombuffer(data, dtype=np.int32).astype(np.float32) / 2147483648.0
    else:
        raise ValueError(f"Unsupported sample width: {sw}")
    if nch > 1:
        x = x.reshape(-1, nch).mean(axis=1)
    return x, sr


def f32_to_wav(path: Path, x: np.ndarray, sr: int):
    x = np.clip(x, -0.98, 0.98)
    pcm = (x * 32767.0).astype(np.int16)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sr)
        w.writeframes(pcm.tobytes())


def trim_silence(x: np.ndarray, sr: int, thresh: float = 0.015) -> np.ndarray:
    idx = np.where(np.abs(x) > thresh)[0]
    if idx.size == 0:
        return x
    pad_pre = int(sr * 0.025)
    pad_post = int(sr * 0.08)
    a = max(0, int(idx[0]) - pad_pre)
    b = min(x.size, int(idx[-1]) + pad_post)
    return x[a:b]


def resample_pitch(x: np.ndarray, semitones: float) -> np.ndarray:
    if abs(semitones) < 0.05:
        return x
    ratio = 2.0 ** (semitones / 12.0)
    new_len = max(1, int(round(x.size / ratio)))
    old_t = np.linspace(0.0, 1.0, x.size, dtype=np.float32)
    new_t = np.linspace(0.0, 1.0, new_len, dtype=np.float32)
    return np.interp(new_t, old_t, x).astype(np.float32)


def add_reverb(x: np.ndarray, sr: int, decays):
    out = x.copy()
    max_tail = int(max(d for d, _ in decays) * sr) + 1
    buf = np.zeros(x.size + max_tail, dtype=np.float32)
    buf[:x.size] += out
    for delay_s, gain in decays:
        d = int(delay_s * sr)
        buf[d:d + x.size] += x * gain
    return buf


def combat_fx(x: np.ndarray, sr: int, pitch_st: float, fx: str, is_ult: bool) -> np.ndarray:
    x = trim_silence(x, sr)
    # Remove DC offset
    x = x - float(np.mean(x))
    # Subtle natural pitch shift via resampling
    if abs(pitch_st) >= 0.1:
        x = resample_pitch(x, pitch_st)
    # Normalize peak before shaping
    peak = float(np.max(np.abs(x)) + 1e-6)
    x = x / peak * 0.85

    if fx == "dragon":
        # Shenron: deep voice + sub-octave layer + sacred hall echo
        sub = resample_pitch(x, -6.0)
        n = max(x.size, sub.size)
        mix = np.zeros(n, dtype=np.float32)
        mix[:x.size] += x * 0.78
        mix[:sub.size] += sub * 0.45
        mix = add_reverb(mix, sr, [(0.055, 0.34), (0.125, 0.24), (0.21, 0.14), (0.31, 0.08)])
        x = np.tanh(mix * 1.65)
    elif fx == "beast":
        # Kurama / Berserker: guttural growl + overdrive + roar tail
        sub = resample_pitch(x, -5.0)
        n = max(x.size, sub.size)
        mix = np.zeros(n, dtype=np.float32)
        mix[:x.size] += x * 0.82
        mix[:sub.size] += sub * 0.52
        mix = np.tanh(mix * 2.15)
        x = add_reverb(mix, sr, [(0.04, 0.26), (0.095, 0.16), (0.17, 0.09)])
    elif fx == "titan":
        # Attack Titan: massive layered roar reverb
        sub = resample_pitch(x, -7.0)
        n = max(x.size, sub.size)
        mix = np.zeros(n, dtype=np.float32)
        mix[:x.size] += x * 0.75
        mix[:sub.size] += sub * 0.62
        mix = np.tanh(mix * 2.35)
        x = add_reverb(mix, sr, [(0.06, 0.36), (0.14, 0.26), (0.24, 0.16), (0.36, 0.10)])
    elif fx == "deep":
        x = np.tanh(x * (1.75 if is_ult else 1.45))
        x = add_reverb(x, sr, [(0.032, 0.16), (0.075, 0.09)])
    elif fx == "sharp":
        # Bright energetic fighting-game punch
        diff = np.diff(x, prepend=x[0])
        x = np.tanh((x * 1.35 + diff * 0.65) * (1.35 if is_ult else 1.2))
        if is_ult:
            x = add_reverb(x, sr, [(0.028, 0.14), (0.065, 0.07)])
    else:
        x = np.tanh(x * (1.45 if is_ult else 1.25))
        if is_ult:
            x = add_reverb(x, sr, [(0.028, 0.12)])

    # Resample down to 24kHz if huge to keep game pack nimble
    target_sr = 24000
    if sr != target_sr:
        new_n = max(1, int(round(x.size * target_sr / sr)))
        old_t = np.linspace(0.0, 1.0, x.size, dtype=np.float32)
        new_t = np.linspace(0.0, 1.0, new_n, dtype=np.float32)
        x = np.interp(new_t, old_t, x).astype(np.float32)
        sr = target_sr

    # Final peak normalize + short fade-in/out to prevent clicks
    peak = float(np.max(np.abs(x)) + 1e-6)
    x = x / peak * (0.94 if is_ult else 0.88)
    fi = min(x.size, int(sr * 0.006))
    fo = min(x.size, int(sr * 0.025))
    if fi > 1:
        x[:fi] *= np.linspace(0.0, 1.0, fi, dtype=np.float32)
    if fo > 1:
        x[-fo:] *= np.linspace(1.0, 0.0, fo, dtype=np.float32)
    return x, sr


def synth_clip(text: str, style_id: int, speed: float, intonation: float, volume: float) -> bytes:
    q_url = f"{ENGINE}/audio_query?" + urllib.parse.urlencode({"text": text, "speaker": style_id})
    query = json.loads(http_post(q_url).decode("utf-8"))
    query["speedScale"] = speed
    query["intonationScale"] = intonation
    query["volumeScale"] = volume
    query["prePhonemeLength"] = 0.03
    query["postPhonemeLength"] = 0.06
    # Use raw synthesis without auto pitchScale distortion (we handle crisp pitch DSP)
    s_url = f"{ENGINE}/synthesis?" + urllib.parse.urlencode({"speaker": style_id})
    return http_post(s_url, json.dumps(query).encode("utf-8"), {"Content-Type": "application/json"})


def main():
    speakers = http_get_json(f"{ENGINE}/speakers")
    print("Loaded AivisSpeech speakers:")
    for sp in speakers:
        print(f"  {sp['name']}: {[s['name'] + '=' + str(s['id']) for s in sp['styles']]}")

    cast = json.loads(MANIFEST.read_text(encoding="utf-8"))
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    # Build jobs sorted by speaker so each AI model is loaded only once!
    jobs = []
    for c in cast:
        key = c["key"]
        sp_sub, sk_st, ul_st, pitch_st, speed, fx = CAST_MAP[key]
        jobs.append((sp_sub, sk_st, False, key, c["ja"]["skill"], pitch_st, speed, fx))
        jobs.append((sp_sub, ul_st, True,  key, c["ja"]["ult"],   pitch_st, speed, fx))
    jobs.sort(key=lambda j: (j[0], j[1], j[3]))

    total_kb = 0.0
    skipped = 0
    for sp_sub, st_name, is_ult, key, text, pitch_st, speed, fx in jobs:
        kind = "ult" if is_ult else "skill"
        out_path = OUT_DIR / f"{key}_{kind}.wav"
        if out_path.exists() and out_path.stat().st_size > 2000:
            total_kb += out_path.stat().st_size / 1024.0
            skipped += 1
            continue
        style_id = pick_style_id(speakers, sp_sub, st_name)
        inton = 1.45 if is_ult else 1.32
        spd = speed * (0.94 if is_ult else 1.03)
        raw = synth_clip(text, style_id, spd, inton, 1.15 if is_ult else 1.05)
        x, sr = wav_bytes_to_f32(raw)
        x, sr = combat_fx(x, sr, pitch_st, fx, is_ult)
        f32_to_wav(out_path, x, sr)
        kb = out_path.stat().st_size / 1024.0
        total_kb += kb
        print(f"  OK {key}_{kind}.wav ({sp_sub}/{st_name} -> {style_id}) {kb:.1f}KB <- {text}", flush=True)
    print(f"All 56 AivisSpeech Japanese voices ready in {OUT_DIR} (skipped={skipped}, {total_kb:.1f} KB total)")


if __name__ == "__main__":
    main()
