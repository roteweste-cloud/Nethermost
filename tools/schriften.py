#!/usr/bin/env python3
"""Verkleinert die chinesischen Schriften auf die Zeichen, die das Spiel braucht: python tools/schriften.py <Ordner mit den vollen Schriften>
Die vollen Schriften (NotoSerifSC, MaShanZheng, ZhiMangXing, LiuJianMaoCao, LongCang) kommen von fonts.google.com und liegen nicht im Projekt.
Nach neuen chinesischen Texten noch einmal laufen lassen, tests/sprachen.gd meldet fehlende Zeichen. Die Textschrift bekommt dazu alle 3755 haeufigen Zeichen (GB 2312, Stufe 1)."""
import re, sys, pathlib
from fontTools import subset
from fontTools.ttLib import TTFont

wurzel = pathlib.Path(__file__).resolve().parent.parent
voll = pathlib.Path(sys.argv[1])
po = (wurzel / "sprachen/zh.po").read_text(encoding="utf-8")
gebraucht = set("".join(re.findall(r'^msgstr "(.*)"$', po, re.M)))
for f in ["kern/sprache.gd", "CHANGELOG.zh.md"]:
    if (wurzel / f).exists(): gebraucht |= set((wurzel / f).read_text(encoding="utf-8"))
gebraucht |= {chr(c) for c in list(range(32, 127)) + list(range(160, 256))} | set("–—‘’“”…·×−、。《》「」（），：；！？％")
gebraucht -= set("\n\t")
haeufig = {bytes([h, t]).decode("gb2312") for h in range(0xB0, 0xD8) for t in range(0xA1, 0xFF if h < 0xD7 else 0xFA)}
for name in ["NotoSerifSC", "MaShanZheng", "ZhiMangXing", "LiuJianMaoCao", "LongCang"]:
    zeichen = gebraucht | haeufig if name in ("NotoSerifSC",) else gebraucht
    o = subset.Options(); o.layout_features = ["kern", "locl", "lnum", "liga"]; o.name_IDs = ["*"]; o.notdef_outline = True; o.hinting = False
    s = TTFont(voll / f"{name}.ttf"); da = set(s.getBestCmap()); u = subset.Subsetter(o); u.populate(unicodes=[ord(c) for c in zeichen]); u.subset(s)
    ziel = wurzel / f"kunst/schrift/{name}.ttf"; s.save(ziel)
    print(f"{name}: {len(zeichen)} Zeichen, {ziel.stat().st_size // 1024} KB, fehlt: {''.join(sorted(c for c in gebraucht if ord(c) not in da and ord(c) > 255))}")
