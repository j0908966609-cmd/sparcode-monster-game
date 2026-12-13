# 新增提示詞素材：補充圖示、工人、投射物與圖騰

依成員「GitHub上夥伴的新提示詞全部做完」指示，完成以下兩份提示詞：

- [12/12補充清單](../codex_prompts_v2_extra_2026-12-12.md)：32項，包括被動10、局外強化6、工事3、工人5、投射物8。
- [12/13圖騰清單](../codex_prompts_totem_2026-12-13.md)：6種普通／進化圖騰，共12張。

合計 **44張原圖、44張像素圖、59格**。工人每張4格，其餘每張1格。每張均由OpenAI image_gen實際生成一般高解析插圖，再由專案converter轉成指定大小，沒有使用程式繪圖替代生成。

此包依提示詞分組獨立存放，`.gdignore`讓Godot略過。圖騰仍是供兩位比較的候選，尚未取代遊戲現有塔；其他補充圖也以完整素材包交付。本次不修改遊戲、價格、效果、塔的名稱或既有209項素材。

## 預覽

### 補充圖示

![19個圖示](preview/icons.png)

### 工人四格與動畫

![5工人動畫](preview/workers.gif)

[查看所有四格](preview/workers_sheet.png)；個別動畫：
[農夫](preview/worker_farmer.gif)、[礦工](preview/worker_miner.gif)、[工匠](preview/worker_craftsman.gif)、[伐木工](preview/worker_lumberjack.gif)、[採石工](preview/worker_quarryman.gif)。

人物均朝右、底部對齊，每格32×48，四格不同。礦工已重生改善幀間大小，逐欄fit後仍有約3像素的輕微起伏；首版原圖、像素與提示詞保存在`attempts/worker_miner_v1/`供追溯。其餘素材及來源逐一保留。

### 投射物

![8個投射物](preview/projectiles.png)

箭與酸液首稿偏斜，最終版已重生為水平朝右。原工具檔未刪；採用版完整提示詞記在`extra/prompts/`與provenance。

### 圖騰比較

![既有塔與圖騰比較](preview/totem_comparison.png)

[12張圖騰全覽](preview/totems.png) · [依目前遊戲粗像素處理的比較](preview/totem_coarse_comparison.png)

進化版引用各自普通版原圖生成，引用SHA256記在來源資料。原轉換成品均32×48。粗像素對照圖另外套用目前專案的2×2粗化與棕色外框，僅用於比較；`totem/pixel/`仍是提示詞指定的原轉換結果。

## 來源與重現

- `plan.json`：完整來源提示詞、來源文件SHA256、尺寸與格數。
- `extra/`與`totem/`各包含`source/`原圖、`pixel/`成品、`prompts/`實際工具輸入、`provenance/`每張來源紀錄。
- provenance保存image_gen原工具路徑、實際提示、引用圖及hash、原圖尺寸與hash、成品尺寸與hash。
- `manifest.json`：44項成品與來源hash、59格、共用95色及converter版本。
- 全部像素圖使用草地64色＋既有31色，不加新色；透明度只有0或255。每張及每格都非空，動畫四格不重複。
- 原始生圖以已保存的原圖為來源，像素轉換可逐位重現；沒有宣稱重新呼叫生成模型會得到完全相同圖片。

第一次依專案既有版本安裝依賴：

```sh
python3 -m pip install -r art_drafts/codex_v2_2026-12-11/tools/requirements.txt
```

驗證／重建預覽：

```sh
python3 art_drafts/codex_followups_2026-12-13/tools/check.py --reproduce
python3 art_drafts/codex_followups_2026-12-13/tools/review.py
```

直接重轉其中一組：

```sh
python3 art_drafts/codex_convert.py art_drafts/codex_followups_2026-12-13/extra/source /tmp/codex-extra-pixels --prompts art_drafts/codex_prompts_v2_extra_2026-12-12.md
python3 art_drafts/codex_convert.py art_drafts/codex_followups_2026-12-13/totem/source /tmp/codex-totem-pixels --prompts art_drafts/codex_prompts_totem_2026-12-13.md
```

自動檢查：來源文件與實際提示一致、原圖及成品hash、圖像尺寸、二元透明度、合法色盤、完整格數、非空及不重複、進化版引用普通版，並逐位比對converter CLI的44張輸出。GitHub workflow會重跑此檢查。預覽使用Cubic 11字型，依專案既有字型授權；本包生成素材依repo根目錄LICENSE，Steam的AI素材揭露沿用立案結論。
