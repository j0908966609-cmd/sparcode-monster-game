# 單隻猛獁：依遊戲道路判斷方向，待驗收

依沙子軒 2026-12-23 最新指示，**先只做一隻靜態樣本，方向確認後才製作動畫和其餘巨獸**。前兩批的全側面／斜向右上方案都未獲接受，不是本次交付。

這次按實際道路朝向製作：道路水平延伸、戰車向右走（`sim.gd` 的 `beast.x` 增加），所以巨獸身體沿道路水平朝右。鏡頭從上方俯看，露出背甲、頭頂與平台地板。平台長邊與戰車、道路同向。

`reference/game_actual.png` 由 Godot 4.7.2 實際載入目前 main 的 `main.tscn`、出城後擷取 viewport。截圖腳本使用獨立存檔，不讀寫玩家正式存檔。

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

自動檢查通過：單隻單格、256×192、二值 alpha、專案共用色盤、3 倍 nearest 放大和轉換重現。**角度是否正確待沙子軒目視確認，動畫與其餘巨獸尚未開始。**

只製作美術候選，遊戲接入仍由夥伴處理。
