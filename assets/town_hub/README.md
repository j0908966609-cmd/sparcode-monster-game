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

640×400 全景座標，遊戲以最近鄰放大 2 倍。城堡在底圖裡，點它進王座廳（`view/throne.gd`，圖是 `assets/story/make_throne.py` 拼的）；`hub_castle.png` 只拿來判斷點到沒有、畫選取框，不會畫出來。爐火、窗光、旗子（`hub_flag0`～`3`）由 `view/town.gd` 畫。

會動的東西是一格一格的動畫，由 `make_life.py` 產生（要 Pillow、numpy；讀上面那些 PNG，不改它們），擺在哪、什麼時候動寫在 `view/town_life.gd`：

- `hub_water` 溪水（24 格）、`hub_wheel` 水車和引水槽（8 格，伐木場滿級才有）、`hub_smoke_big`／`small` 煙（48 格）。
- `hub_bird_big`／`small`／`perch` 鳥。
- `hub_folk0`～`4` 居民：五種身高各一張，遠的人換小張的，不縮放。人和走路的四格是沙子軒 `art_drafts/grim_people_2026-12-26` 的圖縮下來的，工作的動作在同一張圖上改。
- `hub_stall`、`hub_rail` 從底圖裁下來，蓋在攤子裡、木橋上的人前面；`hub_ladder` 梯子。

早晨、白天、晚上的天空 `hub_sky_dawn`／`day`／`night` 和去掉天空的底圖 `hub_land` 由 `make_sky.py` 從 `hub_backdrop` 產生。整座城的日夜和春夏秋是 `view/town.gdshader` 用算的，不是另外的圖。

冬天的雪和冰是疊在原圖上的 `hub_snow_*`，由 `make_snow.py` 產生（要 Pillow、numpy、scipy）：雪只在屋頂、牆頂、樹冠頂、地面和山頂。屋頂、樹叢、石頭的範圍是手描的多邊形，寫在腳本最上面。

救回的國民不夠時的破屋 `hub_ruin_*` 和雜草、花、掛旗由 `make_ruins.py` 產生，哪一棟什麼時候修好寫在 `data.gd` 的 `TOWN_REPAIRS`。

畫面比 16:10 寬時，左右接 `make_side.py` 產生的 `hub_side_l`／`r`。底圖換成更寬的圖時，把 `view/town.gd` 的 `LAND_X` 改成底圖左緣的位置：底圖比畫面寬，鏡頭就能左右移動。

換了底圖要依序重跑 `make_sky.py`、`make_side.py`、`make_life.py`、`make_ruins.py`、`make_snow.py`（多邊形要重描），並重量 `view/town_life.gd` 的路線（`tests/run_tests.gd` 的 `check_town_life` 會查有沒有踩到水、走到草上、在屋頂踩空）。

權利依 repo 根目錄 LICENSE；Steam 的 AI 素材揭露沿用立案結論。
