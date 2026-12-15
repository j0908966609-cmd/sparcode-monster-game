# 八格動作與油燈

依 [12/15 新提示詞](../codex_prompts_anim8_2026-12-15.md) 完成 **29 項、236 格**：英雄 4 位各 10 格（站、走 8、倒地），NPC 6 種、怪 15 種、頭目 3 隻各 8 格，手提油燈 4 格。

素材獨立保存在此，不修改 `assets/v2` 或遊戲程式。換圖與格數接線依提示詞由凱昀的 Claude 處理。

每項均用 OpenAI image_gen 內建工具生成，以既有角色原圖為外觀參考；油燈為全新生成。沒有用程式畫角色、補出動作或複製四格來湊八格。來源的完整提示詞在 `plan.json`，實際工具提示詞在 `prompts/`。

## 預覽

[打開全部動畫與圖條](preview/index.html) · [全覽](preview/overview.png)

![獵人八格走路](preview/hero_hunter.gif)
![角獸王八格動作](preview/boss_hornking.gif)
![油燈四格火焰](preview/hand_lantern.gif)

每張 GIF 播放走路循環；英雄的站立和倒地在完整圖條另看。`preview/*_sheet.png` 為整數倍最近鄰放大，`pixel/` 為指定大小的透明 PNG。

## 轉換與追溯

- `source/`：29 張未修改的工具生成原圖（洋紅底）。
- `references/`：既有原圖第一格的外觀參考；英雄生成引用既有完整圖條，其他角色引用此處單格。
- `aligned/`：英雄先依完整連通輪廓分離並補等寬空白，避免寬倒地姿勢的腳被切進前一格。只移動、補白，沒有畫新像素或新姿勢；原圖保留。
- `pixel/`：交給專案原版 `codex_convert.py`，依新提示詞清單去背、縮放、限制共用 95 色，透明度只有 0／255。
- `generation.json`、`provenance/`、`manifest.json`：保存工具原路徑、實際提示詞、參考圖及原圖／成品 SHA256、尺寸、格數、各格邊界和循環差異。
- `process.py --check`：檢查 29 項／236 格齊全、每格非空且不重複、尺寸、色盤、二元透明度、提示詞及來源一致，並逐位重現英雄分格及全部像素圖。

重建與檢查（依賴沿用專案既有固定版本）：

```sh
python3 -m pip install -r art_drafts/codex_v2_2026-12-11/tools/requirements.txt
python3 art_drafts/codex_anim8_2026-12-15/process.py
python3 art_drafts/codex_anim8_2026-12-15/process.py --check
```

檢查不會呼叫生成模型或花費 API 額度；只重轉已保存原圖。GitHub 的「八格動作與油燈素材檢查」會自動執行。

## 驗收範圍

已檢視全數圖條：角色外觀延續參考圖，8 格都有動作差異，分格沒有混入鄰格角色；英雄倒地另有一格。已提供每張循環 GIF 供比較。生成動畫仍可能有輕微輪廓、裝備和大小變化，尤其怪物與頭目的動作幅度偏小；數值檢查通過不等於真人覺得流暢。尚未在遊戲實播驗收，由凱昀後續接線時確認速度與手感。

遊戲場景測試 `tests/test_scene.gd` 為 `failed: 0`，退出時仍有既有資源釋放警告。Mac 上 `tests/run_tests.gd` 有 7 個既有模擬指紋差異；本分支未修改遊戲程式、平衡或現有素材，不調整指紋來讓測試通過。

本包只提供美術候選，不代表已取代遊戲畫面。生成素材依 repo LICENSE；Steam AI 素材揭露沿用立案結論。
