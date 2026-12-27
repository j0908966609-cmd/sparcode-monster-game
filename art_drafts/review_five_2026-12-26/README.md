# 五批美術草稿

首輪樣本已由沙子軒確認。第二輪新增 31 張、151 格，包含 15 張人物、8 張野外建築和 8 張主線圖。另補爬行者上樓四格原圖，五批合計 62 張、252 格。這裡只交圖，沒有接入遊戲。

## 第二輪預覽

[居民與英雄](people.png) · [砍樹與挖石](gather.png) · [建築](buildings.png) · [空王與王冠](king.png) · [兩張結局](endings.png)

![結局預覽](endings.png)

## 首輪預覽

[六張樣本](samples.png) · [動作和物件](actions.png) · [頭目與碎片](bosses.png) · [介面](ui.png)

## 交接

- 人物、建築與介面共 31 張有像素輸出。建築加用王城色盤。動作和主線依文件只交原圖，縮圖供驗收。主線依 #414 的 832488b，角獸王衝撞計在新玩法。
- 採集每張前六格砍樹、後六格挖石。依專案 make_gather 的方法，每張以第四格身高 22 個色塊固定比例，腳底置中，逐格取樣為 32×32 再精確放大兩倍。請使用已交付的像素圖。兩位新英雄的走路圖及三張採集圖有相鄰輪廓跨過垂直分界，不宜用等寬切圖。分離洋紅底後按四連通區域、寬度大於 60 原圖像素、由左到右排序。
- 首輪爬梯與坐姿沿用舊角色。正式接入前請比對新造型並檢查動作銜接、九宮格拉伸和場景比例。王城專用 11 人另案。主線 D-070 仍為提議。
- [清單](manifest.json) 中 active 表示已有圖，sha256 對應原圖。cuts 是洋紅間隔切線，split 為 connected_components 時使用獨立輪廓。bounds 右、下界不含。原圖使用內建 imagegen。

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
|爬行者往上爬（4 格） `enemy_crawler_climb`|128×32|4|[原圖](../../art_drafts/codex_mechanics_2026-12-25/source/enemy_crawler_climb.png) · [縮小預覽](crawler.png)|
|國民 `npc_villager`|256×48|8|[原圖](../../art_drafts/grim_people_2026-12-26/source/npc_villager.png) · [像素圖](../../art_drafts/grim_people_2026-12-26/pixel/npc_villager.png)|
|遊民 `npc_wanderer`|256×48|8|[原圖](../../art_drafts/grim_people_2026-12-26/source/npc_wanderer.png) · [像素圖](../../art_drafts/grim_people_2026-12-26/pixel/npc_wanderer.png)|
|士兵 `npc_soldier`|256×48|8|[原圖](../../art_drafts/grim_people_2026-12-26/source/npc_soldier.png) · [像素圖](../../art_drafts/grim_people_2026-12-26/pixel/npc_soldier.png)|
|獵戶 `npc_trapper`|256×48|8|[原圖](../../art_drafts/grim_people_2026-12-26/source/npc_trapper.png) · [像素圖](../../art_drafts/grim_people_2026-12-26/pixel/npc_trapper.png)|
|藥師 `npc_herbalist`|256×48|8|[原圖](../../art_drafts/grim_people_2026-12-26/source/npc_herbalist.png) · [像素圖](../../art_drafts/grim_people_2026-12-26/pixel/npc_herbalist.png)|
|老兵 `npc_veteran`|256×48|8|[原圖](../../art_drafts/grim_people_2026-12-26/source/npc_veteran.png) · [像素圖](../../art_drafts/grim_people_2026-12-26/pixel/npc_veteran.png)|
|農夫 `worker_farmer`|128×48|4|[原圖](../../art_drafts/grim_people_2026-12-26/source/worker_farmer.png) · [像素圖](../../art_drafts/grim_people_2026-12-26/pixel/worker_farmer.png)|
|礦工 `worker_miner`|128×48|4|[原圖](../../art_drafts/grim_people_2026-12-26/source/worker_miner.png) · [像素圖](../../art_drafts/grim_people_2026-12-26/pixel/worker_miner.png)|
|工匠 `worker_craftsman`|128×48|4|[原圖](../../art_drafts/grim_people_2026-12-26/source/worker_craftsman.png) · [像素圖](../../art_drafts/grim_people_2026-12-26/pixel/worker_craftsman.png)|
|伐木工 `worker_lumberjack`|128×48|4|[原圖](../../art_drafts/grim_people_2026-12-26/source/worker_lumberjack.png) · [像素圖](../../art_drafts/grim_people_2026-12-26/pixel/worker_lumberjack.png)|
|採石工 `worker_quarryman`|128×48|4|[原圖](../../art_drafts/grim_people_2026-12-26/source/worker_quarryman.png) · [像素圖](../../art_drafts/grim_people_2026-12-26/pixel/worker_quarryman.png)|
|獵人 `hero_hunter`|320×48|10|[原圖](../../art_drafts/grim_people_2026-12-26/source/hero_hunter.png) · [像素圖](../../art_drafts/grim_people_2026-12-26/pixel/hero_hunter.png)|
|術士 `hero_warlock`|320×48|10|[原圖](../../art_drafts/grim_people_2026-12-26/source/hero_warlock.png) · [像素圖](../../art_drafts/grim_people_2026-12-26/pixel/hero_warlock.png)|
|工兵 `hero_engineer`|320×48|10|[原圖](../../art_drafts/grim_people_2026-12-26/source/hero_engineer.png) · [像素圖](../../art_drafts/grim_people_2026-12-26/pixel/hero_engineer.png)|
|獵人採集（砍樹 6 格＋挖石 6 格） `hero_hunter_gather`|768×64|12|[原圖](../../art_drafts/grim_people_2026-12-26/source/hero_hunter_gather.png) · [像素圖](../../art_drafts/grim_people_2026-12-26/pixel/hero_hunter_gather.png)|
|術士採集（砍樹 6 格＋挖石 6 格） `hero_warlock_gather`|768×64|12|[原圖](../../art_drafts/grim_people_2026-12-26/source/hero_warlock_gather.png) · [像素圖](../../art_drafts/grim_people_2026-12-26/pixel/hero_warlock_gather.png)|
|工兵採集（砍樹 6 格＋挖石 6 格） `hero_engineer_gather`|768×64|12|[原圖](../../art_drafts/grim_people_2026-12-26/source/hero_engineer_gather.png) · [像素圖](../../art_drafts/grim_people_2026-12-26/pixel/hero_engineer_gather.png)|
|破屋 `ruin_hut`|112×96|1|[原圖](../../art_drafts/match_town_2026-12-26/source/ruin_hut.png) · [像素圖](../../art_drafts/match_town_2026-12-26/pixel/ruin_hut.png)|
|破穀倉 `ruin_barn`|128×112|1|[原圖](../../art_drafts/match_town_2026-12-26/source/ruin_barn.png) · [像素圖](../../art_drafts/match_town_2026-12-26/pixel/ruin_barn.png)|
|破鐵匠鋪 `ruin_forge`|128×112|1|[原圖](../../art_drafts/match_town_2026-12-26/source/ruin_forge.png) · [像素圖](../../art_drafts/match_town_2026-12-26/pixel/ruin_forge.png)|
|破兩層樓 `ruin_twostory`|112×144|1|[原圖](../../art_drafts/match_town_2026-12-26/source/ruin_twostory.png) · [像素圖](../../art_drafts/match_town_2026-12-26/pixel/ruin_twostory.png)|
|破風車 `ruin_windmill`|112×144|1|[原圖](../../art_drafts/match_town_2026-12-26/source/ruin_windmill.png) · [像素圖](../../art_drafts/match_town_2026-12-26/pixel/ruin_windmill.png)|
|破大宅 `ruin_manor`|144×128|1|[原圖](../../art_drafts/match_town_2026-12-26/source/ruin_manor.png) · [像素圖](../../art_drafts/match_town_2026-12-26/pixel/ruin_manor.png)|
|破教堂 `ruin_chapel`|128×144|1|[原圖](../../art_drafts/match_town_2026-12-26/source/ruin_chapel.png) · [像素圖](../../art_drafts/match_town_2026-12-26/pixel/ruin_chapel.png)|
|完整小屋 `house_small`|112×96|1|[原圖](../../art_drafts/match_town_2026-12-26/source/house_small.png) · [像素圖](../../art_drafts/match_town_2026-12-26/pixel/house_small.png)|
|完整石屋 `house_stone`|128×112|1|[原圖](../../art_drafts/match_town_2026-12-26/source/house_stone.png) · [像素圖](../../art_drafts/match_town_2026-12-26/pixel/house_stone.png)|
|水井 `well`|64×80|1|[原圖](../../art_drafts/match_town_2026-12-26/source/well.png) · [像素圖](../../art_drafts/match_town_2026-12-26/pixel/well.png)|
|空王走路 `boss_hollowking`|1024×128|8|[原圖](../../art_drafts/story_bosses_2026-12-26/source/boss_hollowking.png)|
|空王第一段：拖劍衝撞 `boss_hollowking_charge`|512×128|4|[原圖](../../art_drafts/story_bosses_2026-12-26/source/boss_hollowking_charge.png)|
|空王第二段：召喚 `boss_hollowking_summon`|512×128|4|[原圖](../../art_drafts/story_bosses_2026-12-26/source/boss_hollowking_summon.png)|
|空王第三段：放出一圈酸液 `boss_hollowking_acid`|512×128|4|[原圖](../../art_drafts/story_bosses_2026-12-26/source/boss_hollowking_acid.png)|
|空王倒下，變回先王 `boss_hollowking_fall`|768×128|6|[原圖](../../art_drafts/story_bosses_2026-12-26/source/boss_hollowking_fall.png)|
|空王三段的頭和王冠 `boss_hollowking_stages`|192×64|3|[原圖](../../art_drafts/story_bosses_2026-12-26/source/boss_hollowking_stages.png)|
|角獸王倒下 `boss_hornking_fall`|480×96|5|[原圖](../../art_drafts/story_bosses_2026-12-26/source/boss_hornking_fall.png)|
|深淵母巢生小怪 `boss_broodmother_birth`|512×128|4|[原圖](../../art_drafts/story_bosses_2026-12-26/source/boss_broodmother_birth.png)|
|深淵母巢倒下 `boss_broodmother_fall`|640×128|5|[原圖](../../art_drafts/story_bosses_2026-12-26/source/boss_broodmother_fall.png)|
|酸霧女王放酸液圈 `boss_acidqueen_ring`|384×96|4|[原圖](../../art_drafts/story_bosses_2026-12-26/source/boss_acidqueen_ring.png)|
|酸霧女王倒下 `boss_acidqueen_fall`|480×96|5|[原圖](../../art_drafts/story_bosses_2026-12-26/source/boss_acidqueen_fall.png)|
|三塊王冠碎片 `crown_shards`|96×32|3|[原圖](../../art_drafts/story_bosses_2026-12-26/source/crown_shards.png)|
|王座廳的王冠：0～3 塊 `crown_progress`|256×48|4|[原圖](../../art_drafts/story_bosses_2026-12-26/source/crown_progress.png)|
|結局一：舊王座 `ending_throne`|640×400|1|[原圖](../../art_drafts/story_bosses_2026-12-26/source/ending_throne.png)|
|結局二：第一個沒有怪的早晨 `ending_dawn`|640×400|1|[原圖](../../art_drafts/story_bosses_2026-12-26/source/ending_dawn.png)|
