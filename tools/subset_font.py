"""Build the mobile game's OFL font subset from Noto Sans SC Variable."""
from pathlib import Path
import sys
from fontTools import subset
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools.ttLib import TTFont

base = Path(__file__).resolve().parent.parent
chars = set("".join(chr(x) for x in range(32, 127)))
for file in (base / "scripts").glob("*.gd"):
    chars.update(file.read_text(encoding="utf-8"))
font = TTFont(sys.argv[1])
opts = subset.Options()
opts.name_IDs += [13, 14]
sub = subset.Subsetter(options=opts)
sub.populate(text="".join(sorted(chars)))
sub.subset(font)
font = instantiateVariableFont(font, {"wght": 730})
for i, value in [(1, "Rift SC"), (2, "Bold"), (4, "Rift SC Bold"), (6, "RiftSC-Bold")]:
    font["name"].setName(value, i, 3, 1, 1033)
font.save(base / "art" / "RiftSC.ttf")
print("Characters outside font coverage", [ord(c) for c in chars if ord(c) >= 32 and ord(c) not in font.getBestCmap()])
