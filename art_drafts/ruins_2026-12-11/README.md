# 破屋 12 種（2026-12-11）：凱昀的 Gemini 圖，轉成 32×32 粗細

**還沒放進遊戲。** 不是 PixelLab 生的（試用額度已用完）。

- 來源：凱昀用 **Google Gemini** 生成的兩張圖（`source/`，洋紅背景，各 6 棟）。**AI 生成，Steam 要揭露；Gemini 的商用條款還沒查**（同戰車參考圖）。
- 轉換：Claude 寫的 `convert.py`（在這個資料夾裡跑 `python convert.py`）。沒有用 AI，只做：
  1. 去掉洋紅背景，按 2 列 × 3 欄切開。
  2. 每 3×3 原圖像素合成 1 像素（只平均前景，不混到背景），房子寬約 100～133 像素，和 96 寬的樹、32 格地板同一個像素大小（D-042）。
  3. 每棟減到 28 色；邊上帶洋紅的像素去掉。
- 檔名：`ruin_forge` 鐵匠鋪、`ruin_windmill` 風車、`ruin_barn` 穀倉、`ruin_chapel` 教堂、`ruin_gatehouse` 城門樓、`ruin_manor` 有壁爐的大屋、`ruin_hut` 小屋、`ruin_twostory` 兩層木屋、`ruin_burnt` 燒毀的屋、`ruin_wall_window` 殘牆（窗）、`ruin_wall_barrels` 殘牆（木桶）、`ruin_wall_arch` 殘牆（拱門）。
- `village_demo.png`：擺在第二版 32×32 地板上的樣子（`../pixellab_2026-12-11/`）。
- 已知差異：這批比 PixelLab 的樹顏色暗、對比高、外框更黑。要不要統一調色，等兩位看過再定。
