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
- 河改成沿平滑曲線蜿蜒、寬窄慢慢變（`../river_2026-12-11/natural.py`），不再是格子拼的直角河；控制點在 `make_ground.py` 的 `RIVER`。
- 地板另外有：左上一個湖、河和路中間一個小水塘（`../lake_2026-12-11/`）；河和路隨機用到 Gemini 變化款，同一種變化款只出現一次。
- 廢墟腳下和旁邊鋪石板地貼片（`../floor_2026-12-11/`），取代原本的 `flagstones`。
- 光源（`source/gemini_lights.jpg` 轉的，6×6 合 1，`convert_sheet.py` 最後一行）：營火 `campfire_lit`、熄掉的營火 `campfire_out`、立式火把 `torch_stand`、牆上火把 `torch_wall`、路燈 `lantern_post`、油燈 `oil_lamp`、火盆 `brazier`、蠟燭 `candles`。地圖上擺了營火、火盆、火把、路燈、蠟燭各一個，熄掉的營火一個；夜晚版每個都會發光，營火和火盆附近的東西影子往火的反方向投。
- 樹、草、灌木往上長會蓋到水的不放（不會像長在湖裡）。
- 碎瓶罐（`amphora`）縮成 45%、倒塌的柱子（`pillar_broken`）縮成 55%，和房子比例才對；原圖不動，`compose.py` 擺的時候縮，顏色用原圖自己的色。
- 樹：森林區密、旁邊次之、草原零星；不長在河和路上。草以小草為主、花很少。

## 光影（12/11，凱昀要的柔和光影風格）

`compose.py` 畫完後加光影，輸出兩張：
- `village_map.png` 白天：
  - 影子：太陽在左上後方，樹、灌木、廢墟、石頭的影子壓扁往右下投，腳下再加一圈接地陰影；影子偏冷藍、分 4 階（像素風，不是平滑漸層）。
  - 受光邊：樹、灌木、廢墟、石頭朝左上的外緣 1～2 像素提亮（暖色），背光那側外緣壓暗。草和花不描邊。
  - 林下比較暗，地上有葉縫透下來的光斑。
  - 雲影：幾大片淡淡的陰影，連樹一起蓋到。
  - 水面有零星的橫向亮點。
  - 左上有幾道很淡的斜斜暖色光束。
  - 調色：亮處偏暖、暗處偏冷、飽和度 +12%、左上比較亮、四角暗角。
- `village_map_night.png` 夜晚：
  - 月光很暗的藍，物件上緣有淡淡的藍色月光邊；水面有月光碎點。
  - 營火、火盆、火把、路燈、蠟燭照出暖色光圈，光大致分階、邊緣不硬，再加一層柔光。
  - 營火附近的東西：朝火那側被照亮（橘色受光邊），影子往火的反方向投；離火遠的只有接地陰影，沒有太陽的影子。
  - 河邊和林邊有 30 隻螢火蟲。

每一層光影都分階（光圈、柔光、陽光、影子、暗角），沒有平滑漸層，保持像素風。全圖減成固定色數試過，營火和廢墟的顏色會跑掉，所以沒用。

只改示範圖的畫法。遊戲裡的光影在 `view/`（沙子軒正在改畫面），要搬進遊戲另外開 PR。
