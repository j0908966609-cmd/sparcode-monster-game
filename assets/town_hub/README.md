# 王城像素素材

畫面就是第八版夕陽王城那張完整的圖（`art_drafts/town_hub_v8_2026-12-15/source/hub_master_sunset.png`，沙子軒的 Codex 用 OpenAI image_gen 生成，PR #264；實際提示詞和參考圖的雜湊記在同一套的 JSON）。

這裡的 PNG 全部由 `make_town.py` 產生（要 Pillow、numpy、scipy）：

```sh
python assets/town_hub/make_town.py
```

- 底圖用完整的那張。每棟建築照輪廓從上面裁下來，所以城門、路、城牆的銜接和原圖一樣。
- 會升級的四塊地（城牆、伐木場、戰車工坊、採石場），底圖換成同一套的空地 `hub_backdrop`，每升一級多擺一件，城牆、伐木場、採石場滿級就是原圖；戰車工坊 Lv3 是原圖，Lv4 是單張圖。
- 原圖沒有的等級（倒塌的石牆、木柵欄、矮石牆、小工坊、繩子圍欄）用同一套的單張圖，顏色調成和原圖一樣。伐木場 Lv2 被水車擋住的側牆、收容所沒開放時釘的木板是腳本畫的。
- 整套圖一起挑 160 色。

腳本會印出 `data.gd` 的 `TOWN_HUB_LAYOUT` 要填的位置和大小；改了輪廓就照著更新。

640×400 全景座標，遊戲以最近鄰放大 2 倍。城堡在底圖裡，不能點。煙、爐火、窗光、旗子（`hub_flag0`～`3`）、鳥和走路的人由 `view/town.gd` 畫。

權利依 repo 根目錄 LICENSE；Steam 的 AI 素材揭露沿用立案結論。
