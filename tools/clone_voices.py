"""Batch clone character-accurate skill & ultimate voices into voice_pack/.

Supported local cloning backends:
  - gpt-sovits : GPT-SoVITS v2/v3/v4 API (default http://127.0.0.1:9880/tts)
  - fish-speech: Fish-Speech / OpenAudio API (default http://127.0.0.1:8080/v1/tts)
  - cosyvoice  : CosyVoice / CosyVoice2 API (default http://127.0.0.1:50000/inference_zero_shot)
  - rvc        : RVC WebUI / API voice conversion over existing art/voices/ clips

Workflow:
  1. Put 5-10s clean anime reference audio clips into:
       voice_pack/refs/<key>.wav  (or .mp3 / .flac)
     and optionally the spoken transcript of the reference clip into:
       voice_pack/refs/<key>.txt
     (For RVC, put per-character .pth models in voice_pack/refs/<key>.pth)
  2. Run:
       python tools/clone_voices.py --status
       python tools/clone_voices.py --backend gpt-sovits --langs ja zh en
  3. Press F4 inside the running game to hot-reload voice_pack/ without restarting!
"""
import argparse
import base64
import json
from pathlib import Path
import sys
import requests

PROJECT = Path(__file__).resolve().parent.parent
MANIFEST = PROJECT / "tools" / "voice_lines.json"
VOICE_PACK = PROJECT / "voice_pack"
REFS_DIR = VOICE_PACK / "refs"
BUILTIN_DIR = PROJECT / "art" / "voices"
REF_EXTS = (".wav", ".mp3", ".flac", ".ogg")
VOICE_EXTS = (".wav", ".ogg", ".mp3")


def load_manifest():
    return json.loads(MANIFEST.read_text(encoding="utf-8"))


def find_ref_audio(key: str):
    for ext in REF_EXTS:
        p = REFS_DIR / f"{key}{ext}"
        if p.exists():
            return p
    return None


def find_ref_text(key: str) -> str:
    p = REFS_DIR / f"{key}.txt"
    return p.read_text(encoding="utf-8").strip() if p.exists() else ""


def find_installed(lang: str, key: str, cid: int, kind: str):
    ldir = VOICE_PACK / lang
    for stem in (f"{key}_{kind}", f"{cid}_{kind}"):
        for ext in VOICE_EXTS:
            p = ldir / f"{stem}{ext}"
            if p.exists() and p.stat().st_size > 400:
                return p
    return None


def print_status(cast, langs):
    print(f"Voice Pack Root : {VOICE_PACK}")
    print(f"References Dir  : {REFS_DIR}\n")
    hdr = f"{'ID':>2} {'Key':<13} {'角色':<6} {'参考音频':<10} " + " ".join(f"{l.upper():<5}" for l in langs)
    print(hdr)
    print("-" * len(hdr))
    ready_refs = 0
    for c in cast:
        ref = find_ref_audio(c["key"])
        has_txt = (REFS_DIR / f"{c['key']}.txt").exists()
        if ref:
            ready_refs += 1
            ref_str = f"OK{'+txt' if has_txt else ''}"
        else:
            ref_str = "-"
        cols = []
        for l in langs:
            s_ok = "S" if find_installed(l, c["key"], c["id"], "skill") else "."
            u_ok = "U" if find_installed(l, c["key"], c["id"], "ult") else "."
            cols.append(f"{s_ok}{u_ok:<4}")
        print(f"{c['id']:>2} {c['key']:<13} {c['name']:<6} {ref_str:<10} " + " ".join(cols))
    print(f"\nReferences ready: {ready_refs}/{len(cast)}  (S=Skill custom, U=Ult custom)")


def synth_gpt_sovits(url: str, ref_audio: Path, ref_text: str, ref_lang: str, text: str, text_lang: str, out_path: Path):
    payload = {
        "text": text,
        "text_lang": text_lang,
        "ref_audio_path": str(ref_audio.resolve()),
        "prompt_text": ref_text,
        "prompt_lang": ref_lang,
        "text_split_method": "cut5",
        "media_type": "wav",
        "streaming_mode": False,
    }
    resp = requests.post(url, json=payload, timeout=120)
    resp.raise_for_status()
    out_path.write_bytes(resp.content)


def synth_fish_speech(url: str, ref_audio: Path, ref_text: str, text: str, out_path: Path):
    audio_b64 = base64.b64encode(ref_audio.read_bytes()).decode("ascii")
    payload = {
        "text": text,
        "format": "wav",
        "references": [{"audio": audio_b64, "text": ref_text}],
        "normalize": True,
    }
    resp = requests.post(url, json=payload, timeout=120)
    resp.raise_for_status()
    out_path.write_bytes(resp.content)


def synth_cosyvoice(url: str, ref_audio: Path, ref_text: str, text: str, out_path: Path):
    with ref_audio.open("rb") as fh:
        files = {"prompt_wav": (ref_audio.name, fh, "audio/wav")}
        data = {"tts_text": text, "prompt_text": ref_text}
        resp = requests.post(url, data=data, files=files, timeout=120)
    resp.raise_for_status()
    out_path.write_bytes(resp.content)


def synth_rvc(url: str, model_pth: Path, src_audio: Path, out_path: Path, pitch: int = 0):
    with src_audio.open("rb") as fh:
        files = {"audio": (src_audio.name, fh, "audio/mpeg")}
        data = {"model_path": str(model_pth.resolve()), "f0_up_key": str(pitch)}
        resp = requests.post(url, data=data, files=files, timeout=120)
    resp.raise_for_status()
    out_path.write_bytes(resp.content)


DEFAULT_URLS = {
    "gpt-sovits": "http://127.0.0.1:9880/tts",
    "fish-speech": "http://127.0.0.1:8080/v1/tts",
    "cosyvoice": "http://127.0.0.1:50000/inference_zero_shot",
    "rvc": "http://127.0.0.1:7865/api/convert",
}


def main():
    ap = argparse.ArgumentParser(description="Batch clone character voices into RiftDuel voice_pack/.")
    ap.add_argument("--status", action="store_true", help="Show reference clips and installed custom voices.")
    ap.add_argument("--backend", choices=list(DEFAULT_URLS.keys()), default="gpt-sovits")
    ap.add_argument("--url", default="", help="Override local backend endpoint URL.")
    ap.add_argument("--ref-lang", default="ja", choices=["ja", "zh", "en"], help="Language of reference audio clips.")
    ap.add_argument("--langs", nargs="+", default=["ja", "zh", "en"], choices=["ja", "zh", "en"])
    ap.add_argument("--chars", nargs="*", default=[], help="Optional character keys to process (default: all with refs).")
    ap.add_argument("--overwrite", action="store_true", help="Overwrite existing custom voice files.")
    ap.add_argument("--rvc-pitch", type=int, default=0, help="Pitch shift semitones for RVC backend.")
    args = ap.parse_args()

    cast = load_manifest()
    if args.status:
        print_status(cast, ["ja", "zh", "en"])
        return 0

    url = args.url or DEFAULT_URLS[args.backend]
    selected = [c for c in cast if not args.chars or c["key"] in args.chars]
    generated = 0
    skipped = 0
    for c in selected:
        key = c["key"]
        if args.backend == "rvc":
            model_pth = REFS_DIR / f"{key}.pth"
            if not model_pth.exists():
                continue
            ref_audio, ref_text = None, ""
        else:
            ref_audio = find_ref_audio(key)
            if ref_audio is None:
                continue
            ref_text = find_ref_text(key)

        for lang in args.langs:
            out_dir = VOICE_PACK / lang
            out_dir.mkdir(parents=True, exist_ok=True)
            for kind in ("skill", "ult"):
                out_path = out_dir / f"{key}_{kind}.wav"
                if out_path.exists() and not args.overwrite:
                    skipped += 1
                    continue
                text = c[lang][kind]
                print(f"[{args.backend}] {lang}/{key}_{kind}.wav <- {text}")
                if args.backend == "gpt-sovits":
                    synth_gpt_sovits(url, ref_audio, ref_text, args.ref_lang, text, lang, out_path)
                elif args.backend == "fish-speech":
                    synth_fish_speech(url, ref_audio, ref_text, text, out_path)
                elif args.backend == "cosyvoice":
                    synth_cosyvoice(url, ref_audio, ref_text, text, out_path)
                elif args.backend == "rvc":
                    src = BUILTIN_DIR / lang / f"{c['id']}_{kind}.mp3"
                    synth_rvc(url, model_pth, src, out_path, pitch=args.rvc_pitch)
                generated += 1

    print(f"Done. Generated={generated}, Skipped={skipped}. Press F4 in-game to hot-reload.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
