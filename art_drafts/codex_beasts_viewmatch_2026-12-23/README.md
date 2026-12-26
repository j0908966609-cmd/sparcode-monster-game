# 六隻巨獸沿道路行走

沙子軒已確認猛獁樣本的俯視角度。六隻皆向畫面右方行走，各 8 格，單格 256×192，透明 PNG 圖條 2048×192。正式接入與遊戲內步速仍待測試。

![六隻巨獸同步走路](walk/preview/all.gif)

上排由左至右為石甲猛獁、島背巨龜、樹角巨靈。下排為蕈背巨蟾、高腳骨行獸、熔殼巨甲蟲。

- [逐隻播放和逐格圖](walk/preview/index.html) 可在本機開啟。GIF 每格 160 毫秒，循環 1.28 秒。
- [遊戲用圖條](walk/pixel/) 已套用共用色盤。每隻全程同一縮放比例，依平台欄杆與木板對齊。站位參考見 [檢查結果](walk/review/checks.json)。
- [生成原圖](walk/raw/) 使用內建 imagegen，每隻一張四欄兩排原畫，參考 sample/preview/beast_mammoth_3x.png 與 [提示詞](walk/prompts/)。[單排原圖](walk/source/) 保留每格原始像素。請使用 walk/build.py 轉換，以保留平台位置。
- 在專案根目錄執行 `python3 art_drafts/codex_beasts_viewmatch_2026-12-23/walk/build.py --check` 可核對圖條、色盤、分格、平台對齊及 GIF。

## 最初的方向樣本

這次按實際道路朝向製作：道路水平延伸、戰車向右走（`sim.gd` 的 `beast.x` 增加），所以巨獸身體沿道路水平朝右。鏡頭從上方俯看，露出背甲、頭頂與平台地板。平台長邊與戰車、道路同向。

`reference/game_actual.png` 由 Godot 4.7.2 實際載入當時的 main 的 `main.tscn`、出城後擷取 viewport。截圖腳本使用獨立存檔，不讀寫玩家正式存檔。

`reference/game_road_guide.png` 是同一實際遊戲場景，加上向右的青色道路箭頭，供生成時判讀朝向。`sample/preview/in_scene.png` 是 Godot 臨時放入候選的場景比較，只在預覽程序記憶體隱藏原小馬，沒有改正式遊戲接線。

## 看樣本

- `sample/preview/in_scene_1280.png`：放在道路上、戰車前方的方向比較。
- `sample/preview/beast_mammoth_3x.png`：256×192 原生像素，整數放大 3 倍。
- `sample/pixel/beast_mammoth.png`：透明像素候選。
- `sample/source/beast_mammoth.png`：image_gen 原圖。
- `prompts/mammoth_road_sample.txt`：實際使用的完整提示詞。
- `sample/checks.json`：來源雜湊、尺寸、透明度、色盤與階段狀態。

```sh
python3 art_drafts/codex_beasts_viewmatch_2026-12-23/sample/build.py --check
godot --path . -s art_drafts/codex_beasts_viewmatch_2026-12-23/capture_game.gd -- sample
```

自動檢查通過：單隻單格、256×192、二值 alpha、專案共用色盤、3 倍 nearest 放大和轉換重現。

只製作美術候選，遊戲接入仍由夥伴處理。
