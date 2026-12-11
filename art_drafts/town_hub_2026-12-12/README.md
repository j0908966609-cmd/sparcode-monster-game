# 王城一覽：第七版定稿素材

成員已表示「這版可以直接完成後續工作」。以第七版總圖為共同參考，保留右上城堡、錯落住宅、斜向街道、灰色屋頂、適量自然造景與連續溪流。

![第七版總圖](source/hub_master.png)

## 可重現的拆圖與轉換

- `source/`：23張執行用一般圖（包含背景）、完整實際提示詞與來源紀錄。所有單體引用第七版，使用洋紅背景；背景另移除互動建築。原始總圖1～7版與第一次背景嘗試均保留。
- `pixel/`：640×400原生座標的像素素材，共用原本95色，加12個黃昏／燈光顏色，透明度只有0／255。
- `layout.json`：建築底部中間位置、畫框大小、等級與巡覽順序。依核准構圖更新原始草稿位置，出征入口改為左側城門。門洞保留外側道路景色，城門獨立於城牆升級。
- `manifest.json`：來源與成品SHA256及尺寸。
- 公共井、攤位、民房、橋與溪流是背景造景；城堡不能點。

```sh
python3 art_drafts/town_hub_2026-12-12/tools/build.py
python3 -m unittest discover -s art_drafts/codex_v2_2026-12-11/tools -p test_converter.py
python3 art_drafts/codex_v2_2026-12-11/tools/check.py --reproduce
```

`build.py`執行共用converter，檢查23張尺寸、二元透明度、合法色盤及來源紀錄，再依位置表生成最近鄰2倍預覽。原文26張是加總筆誤，實際清單23張（含背景）。未改舊V2像素圖，209項／318格可逐位重現。

## 滿級與初始預覽

![滿級](pixel/preview_max.png)
![Lv0與未開收容所](pixel/preview_lv0.png)

這批美術不更動價格、效果、等級上限或模擬。遊戲接線另以PR B完成。素材由OpenAI image_gen生成並經專案程式轉換，來源依各JSON記錄；權利依repo LICENSE。AI生成素材的Steam揭露沿用立案結論。

第1～7版總圖、各輪回饋與布局推論均保留在本資料夾，詳見 `codex_town_hub.md` 與 `layout_rationale_v5.md`。
