# 用 PixelLab 重生 codex_native_2026-12-11 的 209 項（進行中）

`codex_native_2026-12-11/` 那批是 Codex 用 Python 程式畫的，人物、怪、頭目品質不夠。
這裡改用 PixelLab 重新生成。**還沒接進遊戲。**

- `prompts.md`、`plan.json`：統一後的提示詞和每項要花幾次額度，由 `tools/build_prompts.py` 產生。
- 樣本和量產的圖之後放在 `samples/`、`sprites/`。

和凱昀 #149 的 `art_drafts/pixellab_2026-12-11/`（地形、樹、示範地圖）是不同的東西，放在子資料夾避免撞名。
資料夾裡的 `.gdignore` 讓 Godot 不匯入。
