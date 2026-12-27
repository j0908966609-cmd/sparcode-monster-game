"""遊戲的字型: 中文用 GNU Unifont (16 格), 英文、數字和鍵盤上的符號換成 Jersey 10 (粗, 數字一眼看得到)。

用法: python make_font.py unifont_t-18.0.02.otf Jersey10-Regular.ttf   (要 fonttools)
兩套都是 SIL OFL 1.1; 改過的字型不能沿用原本的名字, 所以叫 Tide Pixel。
"""
import sys
from pathlib import Path

from fontTools import subset
from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.pens.t2CharStringPen import T2CharStringPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont

HERE = Path(__file__).parent
CELL = 4  # Unifont 一格是 4 單位 (一個字 16 格 = 64)
JERSEY = 75  # Jersey 10 一格是 75 單位
KEEP = [(0x20, 0x17F), (0x391, 0x3C9), (0x2000, 0x27BF), (0x3000, 0x30FF), (0x3105, 0x312F), (0x4E00, 0x9FFF), (0xFF00, 0xFFEF)]

base = TTFont(sys.argv[1])
latin = TTFont(sys.argv[2])
cut = subset.Subsetter(subset.Options(layout_features=[], hinting=False, notdef_outline=True, name_IDs=[], glyph_names=False))
cut.populate(unicodes=[c for a, b in KEEP for c in range(a, b + 1)])
cut.subset(base)

cff = base["CFF "].cff
top = cff.topDictIndex[0]
shapes = latin.getGlyphSet()
names, theirs = base.getBestCmap(), latin.getBestCmap()
for code in range(0x20, 0x7F):
    wide = round(latin["hmtx"][theirs[code]][0] / JERSEY) * CELL
    if code == 0x20:
        wide = 5 * CELL
    pen = T2CharStringPen(wide, None)
    ink = DecomposingRecordingPen(shapes)
    shapes[theirs[code]].draw(ink)
    ink.replay(TransformPen(pen, (CELL / JERSEY, 0, 0, CELL / JERSEY, 0, 0)))
    old = top.CharStrings[names[code]]
    new = pen.getCharString(old.private, old.globalSubrs)
    top.CharStrings[names[code]] = new
    left = min([round(p[0] * CELL / JERSEY) for _, pts in ink.value for p in pts if p], default=0)
    base["hmtx"][names[code]] = (wide, left)

# 行高 1.25 個字 (原本上下兩行會黏在一起)
for table, up, down in ((base["hhea"], "ascent", "descent"), (base["OS/2"], "sTypoAscender", "sTypoDescender")):
    setattr(table, up, 15 * CELL)
    setattr(table, down, -5 * CELL)
base["hhea"].lineGap = base["OS/2"].sTypoLineGap = 0
base["OS/2"].usWinAscent, base["OS/2"].usWinDescent = 15 * CELL, 5 * CELL

name = base["name"]
name.names = []
for i, text in {0: "Copyright (C) 1998-2026 Roman Czyborra, Paul Hardy, Qianqian Fang, et al. (GNU Unifont). Copyright 2023 The Soft Type Project Authors (Jersey 10).",
        1: "Tide Pixel", 2: "Regular", 3: "Tide Pixel 1.0", 4: "Tide Pixel", 5: "Version 1.0", 6: "TidePixel-Regular",
        13: "SIL Open Font License, Version 1.1", 14: "https://openfontlicense.org"}.items():
    name.setName(text, i, 3, 1, 0x409)
cff.fontNames = ["TidePixel-Regular"]
top.rawDict.pop("Notice", None)
top.FullName = top.FamilyName = "Tide Pixel"
top.Weight = "Regular"
base.save(HERE / "TidePixel.otf")
print(len(base.getBestCmap()), "字")
