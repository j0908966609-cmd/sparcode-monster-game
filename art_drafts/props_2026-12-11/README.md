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

`python compose.py` 產生。地板是 `../pixellab_2026-12-11/` 的 PixelLab 地板（`source/terrain_full.png`，地形種類在 `source/grid.txt`），破屋是 `../ruins_2026-12-11/`。12/11 凱昀看過後調低密度：廢墟 10 → 5 棟、樹約 68 → 38 棵、灌木少一半、大草叢只佔草的 12%（小草照舊多）。之後凱昀說花太多、整體太雜，再改成：花只佔 2%、花圃只留 2 片、草整體疏一點（約 440 叢）、石頭少一半。

擺法（之後接進遊戲照這個規則）：
- **前後關係**：所有物件依「腳底」的 y 由上往下畫，腳底越下面越前面。樹在房子前面就蓋住房子，在後面就被房子蓋住。貼地的東西（`grass_low`、`grass_patch`、`clover`、`flagstones`）最先畫。
- **樹和灌木的腳不能落在房子畫出來的範圍內**（房子圖的外框再外推 6 像素），所以不會有「樹長在屋子裡、葉子被地板蓋住」。程式最後有檢查。
- 樹：森林地上密集，森林旁邊次之，草原上零星；不長在水和路上。
- 草叢：以小草為主（這張約 440 叢），大草叢（`grass_big`、`grass_patch`、`grass_tall`、`grass_weeds`）少量。草原到處都有；水邊、林邊、廢墟旁密度 2.5 倍。花很少，只有零星幾朵和 2 片小花圃。
- 灌木在林邊和廢墟旁；石頭在路邊和廢墟旁；斷柱、陶罐只在廢墟旁。
