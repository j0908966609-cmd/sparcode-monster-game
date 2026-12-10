# 樹、草叢、灌木、花、石頭 28 種 + 示範地圖（2026-12-11）

**還沒放進遊戲。** 來源是凱昀用 **Google Gemini** 生成的三張圖（`source/gemini_*.jpg`，洋紅背景）。**AI 生成，Steam 要揭露；Gemini 的商用條款還沒查。**

## 轉換（沒有用 AI）

`python convert_sheet.py`：和 `../ruins_2026-12-11/` 同一套。去洋紅背景、把靠近的小石子算同一個物件、每 3×3 原圖像素合成 1 像素（32×32 粗細，D-036）、每個減到 24 色、去洋紅邊。

- 樹：`tree_s` 小、`tree_tall` 高瘦、`tree_m` 中、`tree_l` 大
- 草：`grass_xs`、`grass_s`、`grass_low`、`grass_flower`、`grass_big`、`grass_patch`、`grass_tall`、`grass_weeds`
- 灌木：`bush_leafy`、`bush_round`、`bush_wide`、`bush_big`
- 花：`daisies`、`poppies`、`lavender`、`buttercups`、`wildflowers`、`clover`
- 石頭和雜物：`stones_s`、`stones_m`、`flagstones`、`pillar_broken`、`amphora`、`mossy_rock`

## 示範地圖 `village_map.png`（1520×1024，一格 32）

12/11 起地板換成 Gemini 那三組（不再用 PixelLab 地板）：`python make_ground.py` 用 `../grass_2026-12-11/`（草地＋貼片）、`../river_2026-12-11/`（河）、`../road_2026-12-11/`（給戰車走的一條路）拼出 `source/terrain.png` 和每格地形 `source/grid.txt`，再 `python compose.py` 擺樹、廢墟、草叢。草地也有 32×32 版（`../grass_2026-12-11/tiles/grass32_r*c*.png`，第 (x, y) 格放 r{y%3}c{x%3}）。

擺法：
- 前後關係：依腳底 y 由上往下畫；貼地的東西先畫。
- 樹和灌木的腳不能落在房子範圍內；草、花、石頭的腳也不能落在房子或樹的範圍內（不會像長在樹冠上）。
- 樹：森林區密、旁邊次之、草原零星；不長在河和路上。草以小草為主、花很少。
