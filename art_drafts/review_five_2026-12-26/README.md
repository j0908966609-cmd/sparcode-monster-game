# 五批美術驗收

先交居民與英雄、野外建築、主線頭目三組樣本，以及可先製作的動作和介面。只交美術草稿，不變更正式素材或玩法。主線依 #414，角獸王衝撞沿用新玩法清單的同一項。

## 先看六張樣本

![人物、建築、王冠和空王](samples.png)

1. 國民、獵人。請看身材比例和臉部陰影。定案後再製作另外 12 張走路圖，英雄定案後再畫 3 張採集。王城專用 11 人另案等國民定案。
2. 完整小屋、破兩層樓。請與王城比較屋瓦、灰褐石牆和正面視角。定案後還有 8 張。
3. 王冠碎片、空王。請看三塊碎片能否分辨，以及空王持劍、披風和步幅。定案後再做 5 張空王動作與頭像、王冠進度及 2 張結局。主線 D-070 仍為提議。

## 其他草稿

[動作和物件](actions.png) · [頭目與碎片](bosses.png) · [介面](ui.png)

- 五份文件共 62 個檔名，先交 30 張 97 格。角獸王衝撞依 #414 開放，列在新玩法資料夾。爬行者上樓等兩位確認。
- 人物、房屋、介面共 8 張有原圖和專案轉換結果。房屋加用王城色盤。介面留白與九宮格拉伸尚未進遊戲驗收。
- 動作與頭目共 22 張依提示詞只交原圖。縮圖僅供辨識，交接轉換時請整張共用比例。坐姿與爬梯依現行角色圖製作，新人物定案後請再比對。爬梯左右手有交替，腳步與走路循環仍需動態驗收。
- 清單內 active 表示本次有交圖。其餘路徑為預定位置。cuts 是按洋紅間隙取得的分格位置，bounds 為各格前景範圍，座標右、下界不含。原圖使用內建 imagegen。主線文件取自 #414 的 832488b。

## 逐項清單

|項目|目標像素|格數|進度|
|---|---|---|---|
|天亮的橫幅 `ui_banner_dawn`|192×32|1|[原圖](../../art_drafts/codex_ui2_2026-12-23/source/ui_banner_dawn.png) · [像素圖](../../art_drafts/codex_ui2_2026-12-23/pixel/ui_banner_dawn.png)|
|頭目出現的橫幅 `ui_banner_boss`|192×32|1|[原圖](../../art_drafts/codex_ui2_2026-12-23/source/ui_banner_boss.png) · [像素圖](../../art_drafts/codex_ui2_2026-12-23/pixel/ui_banner_boss.png)|
|矮的長條框（九宮格：四個角不動，中間和邊拉長） `ui_strip`|48×20|1|[原圖](../../art_drafts/codex_ui2_2026-12-23/source/ui_strip.png) · [像素圖](../../art_drafts/codex_ui2_2026-12-23/pixel/ui_strip.png)|
|遊戲名稱的底板 `ui_title`|160×40|1|[原圖](../../art_drafts/codex_ui2_2026-12-23/source/ui_title.png) · [像素圖](../../art_drafts/codex_ui2_2026-12-23/pixel/ui_title.png)|
|路旁的鳥（6 格） `bird_field`|192×32|6|[原圖](../../art_drafts/codex_mechanics_2026-12-25/source/bird_field.png)|
|獵人爬樓梯（4 格） `hero_hunter_climb`|128×48|4|[原圖](../../art_drafts/codex_mechanics_2026-12-25/source/hero_hunter_climb.png)|
|鬥士爬樓梯（4 格） `hero_warrior_climb`|128×48|4|[原圖](../../art_drafts/codex_mechanics_2026-12-25/source/hero_warrior_climb.png)|
|術士爬樓梯（4 格） `hero_warlock_climb`|128×48|4|[原圖](../../art_drafts/codex_mechanics_2026-12-25/source/hero_warlock_climb.png)|
|工兵爬樓梯（4 格） `hero_engineer_climb`|128×48|4|[原圖](../../art_drafts/codex_mechanics_2026-12-25/source/hero_engineer_climb.png)|
|路邊神龕（2 格） `shrine_blessing`|64×48|2|[原圖](../../art_drafts/codex_mechanics_2026-12-25/source/shrine_blessing.png)|
|會醒來的破石像（2 格） `statue_sleeping`|64×48|2|[原圖](../../art_drafts/codex_mechanics_2026-12-25/source/statue_sleeping.png)|
|加碼圖騰（3 格） `bet_totem`|96×64|3|[原圖](../../art_drafts/codex_mechanics_2026-12-25/source/bet_totem.png)|
|獵戶坐著烤火 `npc_trapper_sit`|32×48|1|[原圖](../../art_drafts/codex_mechanics_2026-12-25/source/npc_trapper_sit.png)|
|國民坐著烤火 `npc_villager_sit`|32×48|1|[原圖](../../art_drafts/codex_mechanics_2026-12-25/source/npc_villager_sit.png)|
|遊民坐著烤火 `npc_wanderer_sit`|32×48|1|[原圖](../../art_drafts/codex_mechanics_2026-12-25/source/npc_wanderer_sit.png)|
|士兵坐著烤火 `npc_soldier_sit`|32×48|1|[原圖](../../art_drafts/codex_mechanics_2026-12-25/source/npc_soldier_sit.png)|
|老兵坐著烤火 `npc_veteran_sit`|32×48|1|[原圖](../../art_drafts/codex_mechanics_2026-12-25/source/npc_veteran_sit.png)|
|藥師坐著烤火 `npc_herbalist_sit`|32×48|1|[原圖](../../art_drafts/codex_mechanics_2026-12-25/source/npc_herbalist_sit.png)|
|角獸王衝撞（4 格） `boss_hornking_charge`|384×96|4|[原圖](../../art_drafts/codex_mechanics_2026-12-25/source/boss_hornking_charge.png)|
|爬行者往上爬（4 格） `enemy_crawler_climb`|128×32|4|等兩位確認|
|國民 `npc_villager`|256×48|8|[原圖](../../art_drafts/grim_people_2026-12-26/source/npc_villager.png) · [像素圖](../../art_drafts/grim_people_2026-12-26/pixel/npc_villager.png)|
|遊民 `npc_wanderer`|256×48|8|等人物定案|
|士兵 `npc_soldier`|256×48|8|等人物定案|
|獵戶 `npc_trapper`|256×48|8|等人物定案|
|藥師 `npc_herbalist`|256×48|8|等人物定案|
|老兵 `npc_veteran`|256×48|8|等人物定案|
|農夫 `worker_farmer`|128×48|4|等人物定案|
|礦工 `worker_miner`|128×48|4|等人物定案|
|工匠 `worker_craftsman`|128×48|4|等人物定案|
|伐木工 `worker_lumberjack`|128×48|4|等人物定案|
|採石工 `worker_quarryman`|128×48|4|等人物定案|
|獵人 `hero_hunter`|320×48|10|[原圖](../../art_drafts/grim_people_2026-12-26/source/hero_hunter.png) · [像素圖](../../art_drafts/grim_people_2026-12-26/pixel/hero_hunter.png)|
|術士 `hero_warlock`|320×48|10|等人物定案|
|工兵 `hero_engineer`|320×48|10|等人物定案|
|獵人採集（砍樹 6 格＋挖石 6 格） `hero_hunter_gather`|768×64|12|等人物定案|
|術士採集（砍樹 6 格＋挖石 6 格） `hero_warlock_gather`|768×64|12|等人物定案|
|工兵採集（砍樹 6 格＋挖石 6 格） `hero_engineer_gather`|768×64|12|等人物定案|
|破屋 `ruin_hut`|112×96|1|等建築定案|
|破穀倉 `ruin_barn`|128×112|1|等建築定案|
|破鐵匠鋪 `ruin_forge`|128×112|1|等建築定案|
|破兩層樓 `ruin_twostory`|112×144|1|[原圖](../../art_drafts/match_town_2026-12-26/source/ruin_twostory.png) · [像素圖](../../art_drafts/match_town_2026-12-26/pixel/ruin_twostory.png)|
|破風車 `ruin_windmill`|112×144|1|等建築定案|
|破大宅 `ruin_manor`|144×128|1|等建築定案|
|破教堂 `ruin_chapel`|128×144|1|等建築定案|
|完整小屋 `house_small`|112×96|1|[原圖](../../art_drafts/match_town_2026-12-26/source/house_small.png) · [像素圖](../../art_drafts/match_town_2026-12-26/pixel/house_small.png)|
|完整石屋 `house_stone`|128×112|1|等建築定案|
|水井 `well`|64×80|1|等建築定案|
|空王走路 `boss_hollowking`|1024×128|8|[原圖](../../art_drafts/story_bosses_2026-12-26/source/boss_hollowking.png)|
|空王第一段：拖劍衝撞 `boss_hollowking_charge`|512×128|4|等空王與碎片定案|
|空王第二段：召喚 `boss_hollowking_summon`|512×128|4|等空王與碎片定案|
|空王第三段：放出一圈酸液 `boss_hollowking_acid`|512×128|4|等空王與碎片定案|
|空王倒下，變回先王 `boss_hollowking_fall`|768×128|6|等空王與碎片定案|
|空王三段的頭和王冠 `boss_hollowking_stages`|192×64|3|等空王與碎片定案|
|角獸王倒下 `boss_hornking_fall`|480×96|5|[原圖](../../art_drafts/story_bosses_2026-12-26/source/boss_hornking_fall.png)|
|深淵母巢生小怪 `boss_broodmother_birth`|512×128|4|[原圖](../../art_drafts/story_bosses_2026-12-26/source/boss_broodmother_birth.png)|
|深淵母巢倒下 `boss_broodmother_fall`|640×128|5|[原圖](../../art_drafts/story_bosses_2026-12-26/source/boss_broodmother_fall.png)|
|酸霧女王放酸液圈 `boss_acidqueen_ring`|384×96|4|[原圖](../../art_drafts/story_bosses_2026-12-26/source/boss_acidqueen_ring.png)|
|酸霧女王倒下 `boss_acidqueen_fall`|480×96|5|[原圖](../../art_drafts/story_bosses_2026-12-26/source/boss_acidqueen_fall.png)|
|三塊王冠碎片 `crown_shards`|96×32|3|[原圖](../../art_drafts/story_bosses_2026-12-26/source/crown_shards.png)|
|王座廳的王冠：0～3 塊 `crown_progress`|256×48|4|等空王與碎片定案|
|結局一：舊王座 `ending_throne`|640×400|1|等空王與碎片定案|
|結局二：第一個沒有怪的早晨 `ending_dawn`|640×400|1|等空王與碎片定案|
