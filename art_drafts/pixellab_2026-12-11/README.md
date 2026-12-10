# PixelLab 美術草稿 第二版（2026-12-11）：32×32、正面俯視、風格統一

取代 `../pixellab_2026-12-10/` 的地板和樹（凱昀看了第一版說風格不統一、角度是斜的、太細）。規則記在決策紀錄 D-036（提議中）。
**還沒放進遊戲。全部是 AI 生成（PixelLab 試用方案），Steam 要揭露。**

## 規格（這版之後都照這個）

- 像素粗細一律 32×32：地板一格 32×32 像素；物件畫布都用 32 的倍數，和地板同一個像素大小。
- 視角「正面俯視」：東西正面朝畫面、邊是水平垂直，不用斜的等角視角。建築要看得到屋頂（屋頂佔大半、下面露一截正面牆）。
- `create_map_object` 一律：view `low top-down`、outline `single color outline`、shading `medium shading`、detail `medium detail`。
- 物件提示詞結尾一律加：
  - `, straight-on top-down orthographic view from the front, front face toward the viewer, no isometric, no diagonal angle`
  - `, 32x32 grid pixel art, clean readable shapes, muted earthy natural palette, gentle light from the top-left, dark brown outline, no ground shadow, no ground under it`
- 地板（`create_topdown_tileset` standard，32 px）上層一律接同一塊草地：`muted olive green meadow grass, soft painterly texture, subtle darker tufts`。

## 有什麼

| 檔案 | 內容 |
|---|---|
| `tilesets/ts_water` | 湖水（muted soft blue-green, faint ripples），有岸邊 |
| `tilesets/ts_dirt` | 泥土路（packed earth path, muted warm brown, small pebbles） |
| `tilesets/ts_stone` | 石板地（old cracked flagstone floor, muted grey-beige, moss in the gaps） |
| `tilesets/ts_forest` | 森林地（forest floor with fallen leaves and moss, muted dark green-brown） |
| `objects/tree_oak` 96×96、`tree_pine` 64×96、`tree_young` 64×96 | 闊葉樹、松樹、小樺樹 |
| `maps/mapB_full.png` | 同第一版的自然配置（整條河、湖、森林、路、石板地），換成這版的地板和樹 |

`.json` 是 PixelLab 給的每格角落資料和裁切範圍，接進遊戲時用。

## 還沒做（試用額度 40 次已用完）

- 灌木、高草、小花、蘆葦、睡蓮、大石、小石堆、倒木：已排好提示詞（同上規格），額度不夠沒生成。
- 房子：只用文字要求「看得到屋頂的正面俯視」，PixelLab 都畫成斜的等角；照 Claude 畫的底稿轉，角度對但很醜。要靠一張好的參考圖（凱昀用 Gemini 畫）再轉像素圖。
