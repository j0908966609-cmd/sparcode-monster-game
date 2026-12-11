# 原生像素材質包

依凱昀的 Codex Pixel Prompts（209 項）以 Python/Pillow 在原生解析度繪製。
本目錄新增獨立素材；現有遊戲素材與夥伴的地圖美術接線不變。

## 查看素材

- `sprites/`：清單全部 **209 項**，檔名及 PNG 尺寸與原始標頭一致。
- `variants/`：三種地面各多三個變體（共 9 張）；第一種在 `sprites/`。
- `sheets/`：三種地面各一張 128×32 四格圖集。
- [本機預覽頁](review/index.html)：可搜尋檔名／中文，查看原圖、人物動畫及王城三等級。
- `review/contact_01.png` 至 `contact_07.png`：全部素材的分類全覽。

預覽頁下載整個資料夾後直接用瀏覽器開啟，不需伺服器。GitHub 不會直接執行 HTML，
可先在 GitHub 看 PNG 全覽。只有預覽會用 nearest-neighbor 放大；素材 PNG 不縮放。

## 規格與用法

原生整數座標繪製；所有圖片共用 `palette.json` 的 31 個不透明色，外加全透明。
沒有反鋸齒、模糊、半透明像素、量化或事後縮圖。形狀由 Python 程式直接畫在最終尺寸上。
物件保留至少 1px 透明邊距。樹冠、屋頂及角色頭頂使用左上受光的離散色塊。

`manifest.json` 保留每項的原始提示詞、尺寸與說明。所有圖均為 RGBA PNG。
來源提示詞在 `prompts.md`，來自夥伴的 `art/pixellab-terrain-drafts` 分支提交
`025459ddde12a600416495fdd308d5ab5d27c733`。

- 英雄：192×48，6 格橫排；站立、走路 4 格、倒地。每格 32×48。
- NPC：128×48，4 格走路，每格 32×48。
- 怪物／頭目：4 格橫排，各格尺寸見 manifest；以朝右為主，交由遊戲翻轉。
- 王城建築：3 格橫排，分別為等級 1、2、3，並非移動動畫。
- 塔：32×48，底部中央錨點為 `(16, 46)`；進化型為獨立圖檔。
- 投射武器的圖示斜向放置、場上圖朝右，場上可旋轉。
- 地面：`ground_*` 的原始標頭寫 32×32、提示詞內文要 128×32 四變體，所以兩種形式都保留。
  地面完全不透明，四向及同組變體可無縫接合。
- `road_dirt` 按英文內文作橫向泥土路、左右無縫；`river_v` 作直向河流、上下無縫。
- 戰車 Lv1～5 與尚未定案的拉車動物依清單排除，沒有重畫。

`.gdignore` 讓此獨立素材包不被 Godot 自動匯入；目前沒有替換或接入遊戲程式。
後續挑選後可把要使用的 PNG 複製到 `assets/`，設定 nearest texture filter，
依上述 frame 尺寸取圖；不要直接將動畫圖當單張物件拉伸。

## 重建與驗證

在 repo 根目錄執行（Python 3.12+，Pillow 13.0.0）：

```sh
python3 -m pip install -r art_drafts/codex_native_2026-12-11/tools/requirements.txt
python3 art_drafts/codex_native_2026-12-11/tools/build.py
python3 art_drafts/codex_native_2026-12-11/tools/validate.py --reproduce
```

驗證器獨立解析原始提示詞，比對所有 209 項、實際 PNG 尺寸、共同色盤、二值 alpha、
透明邊距、動畫格差異、人物腳底基線、地面接縫／變體、圖集及 SHA256。
`--reproduce` 會在臨時目錄重新繪製，要求與已提交的 PNG 完全一致。
GitHub workflow `原生像素材檢查` 使用相同命令，任何錯誤會失敗。

這些檢查不會替代美術方向、動畫觀感或接入遊戲後的畫面評估；預覽頁提供全部圖與動畫供查看。

## 來源

圖像由 Codex 在本專案中用 Python/Pillow 原生座標繪製，依夥伴提供的文字需求製作，
使用者已選擇此製作方式。沒有使用前次高解析教堂草稿、PixelLab 輸出、外部遊戲圖或素材包圖檔。
這批屬 AI 輔助生成素材，沿用專案在 Steam 如實揭露的既定規則。
保留完整繪製程式、共用色盤、原始文字及 PNG 雜湊，方便追溯與重建。
