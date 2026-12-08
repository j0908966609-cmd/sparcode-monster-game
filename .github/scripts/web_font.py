"""網頁版試玩用的中文字型（只在 GitHub Actions 打包試玩版時用，不會提交進專案）。

電腦版的 Godot 會借用系統的中文字型，網頁版沒辦法，中文會變成方塊。
這裡從 Noto Sans TC 裡只挑出遊戲程式用到的字，做成一個小字型，
再在專案設定裡把它設成網頁版（feature tag: web）的預設字型。

用法（在專案根目錄）：
    python3 .github/scripts/web_font.py NotoSansTC.ttf
需要 fonttools（pip install fonttools）。
"""

import os
import string
import sys

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

OUT_DIR = "web_font"
OUT = f"{OUT_DIR}/cjk.ttf"


def used_text():
    chars = set(string.printable)
    chars |= set("，。、；：？！「」『』（）《》〈〉…—～・／％＋－×÷→←↑↓★☆◆●○")
    for root, dirs, files in os.walk("."):
        dirs[:] = [d for d in dirs if not d.startswith(".") and d not in ("docs", "reports", "research_notes", "build")]
        for name in files:
            if name.endswith((".gd", ".tscn", ".tres", ".godot")):
                with open(os.path.join(root, name), encoding="utf-8") as f:
                    chars |= set(f.read())
    return "".join(sorted(c for c in chars if c.isprintable()))


def main(src):
    font = TTFont(src)
    if "fvar" in font:  # 可變字型先固定在中等粗細，檔案小很多
        font = instancer.instantiateVariableFont(font, {"wght": 500})
    options = subset.Options()
    options.layout_features = ["*"]
    sub = subset.Subsetter(options)
    text = used_text()
    sub.populate(text=text)
    sub.subset(font)
    os.makedirs(OUT_DIR, exist_ok=True)
    font.save(OUT)
    # 只對網頁版生效（.web 是 Godot 的 feature tag），電腦版照舊用系統字型
    with open("project.godot", "a", encoding="utf-8") as f:
        f.write(f'\n[gui]\n\ntheme/custom_font.web="res://{OUT}"\n')
    print(f"{OUT}: {len(text)} 個字, {os.path.getsize(OUT) / 1e3:.0f} KB")


if __name__ == "__main__":
    main(sys.argv[1])
