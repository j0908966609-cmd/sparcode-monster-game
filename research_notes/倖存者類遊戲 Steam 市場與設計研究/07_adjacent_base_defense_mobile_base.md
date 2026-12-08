# 07 相鄰類型比較：日夜循環基地防禦／roguelike 塔防／採礦防禦／移動基地與巨獸聚落

> **狀態：未完成查證。本檔全部內容為模型記憶，沒有任何一筆經過本次搜尋或開頁驗證。**
>
> - 本次 WebSearch 的第一批 8 個查詢全部被拒：「this turn's web search budget is used up (limit: 200 WebSearch calls per turn, shared by every agent in it)」。也就是共用的搜尋額度在我開始前就用完了，**成功的搜尋次數 = 0**。
> - WebFetch 依規定只試 2 次，都失敗（`godotengine.org`、`en.wikipedia.org` 皆為 `getaddrinfo ENOTFOUND`，即不在本環境允許的網域內）。之後未再嘗試，也沒有用其他方式繞過。
> - 因此本檔 **不符合「每個事實旁附來源 URL」的證據規則**。我刻意 **不憑記憶填任何 URL、Steam app ID 或看似精確的數字**；記不清的一律寫「查不到」。
> - 使用方式：把本檔當成「待查證的線索清單 + 假說」，不要當成已確認事實引用。第 8 節是可以直接貼進 WebSearch 的查證查詢，按優先序排列。
> - 記憶的可靠範圍：2025 年中以前的資料相對可靠；**2025 下半年到 2026 年的發售結果、評價數、銷量幾乎全缺**。所有「評價數」都是我記憶中某個不明時點的量級，不是 2026-12 的數字。
> - 撰寫日期：2026-12-08。

## ※ 第二輪查證暫存（2026-12-08，進行中；已用 18 次 WebSearch，全部成功）

以下為搜尋摘要層級的已查證資料（尚未整併進下方各節；下方各節仍是第一輪的記憶稿）。數字皆為「（搜尋摘要）」，未開原頁。

- Thronefall：Grizzly Games 宣布自 2023-08 EA 起累計售出逾 100 萬套，同時推出含 12 個新迷你模式的免費更新；Automaton 記為 2025-02-03 公告【官方，經媒體轉述】 https://www.gamesmarket.global/indie-hit-thronefall-sells-over-one-million-copies-588b03986d04328e71544cbcb1d1b454/ ／ https://automaton-media.com/articles/newsjp/thronefall-20250204-327272/ 。團隊＝Jonas Tyroller + Paul Schnepf 兩人、全遠端【媒體】 https://www.gamesmarket.global/publishing/indie-hit-grizzly-games-thronefall-releases-on-pc-and-switch-in-october-ff18d82b2e24ca32a6ca80ee0a534128 。GameDiscoverCo（2023 年秋，EA 約兩個月）估 Steam 約 31.5 萬套、毛收入略高於 150 萬美元【第三方估計】 https://newsletter.gamediscover.co/p/deep-dive-how-thronefall-went-minimal 。1.0＝2024-10-11；SteamDB 現價 12.99 美元、史低 5.24 美元（2024-02-05，-25%）→ 反推 EA 標準價 6.99 美元 https://steamdb.info/app/2239150 。Raijin 估 Steam 56.0 萬套、毛收入約 440 萬美元（2026-07，中信心）【第三方估計】 https://raijin.gg/app/2239150/Thronefall ← 與官方 100 萬套（含 Switch／手機？）矛盾。2025-12-18 Mythwright 宣布收購 Thronefall IP【官方新聞稿】 https://www.gamespress.com/Strategy-Darling-THRONEFALL-Acquired-By-Mythwright 。
- Dome Keeper：2022-09-27 發售；Raw Fury CEO 稱上市數小時回本、約一天內毛收入 100 萬美元（2022-09-30）【官方】 https://howtomarketagame.com/2022/10/17/how-dome-keeper-achieved-a-million-dollar-launch/ ；2023-10 新聞稿「逾 50 萬套」【官方】 https://gamespress.com/Celebrate-Dome-Keeper-s-One-Year-Anniversary-with-the-New-Double-Dome- ；2024-09-27「100 萬玩家」（措辭是 players；GamesMarkt 標題寫 units）【官方】 https://www.gamingonlinux.com/2024/09/dome-keeper-hits-1-million-players-multiplayer-and-modding-support-to-come ／ https://www.gamesmarket.global/publishing/saxonian-success-dome-keeper-by-bippinbits-reaches-one-million-units-ce406e3b6b945e16f91de158b285dcf8 。「只有兩名全職開發者」、此前在 itch.io 出過 14 款多為 Ludum Dare 的作品、Raw Fury 的 Johan Toresson 從開發者貼文發現、2022-02 試玩版首月 4 萬願望清單、上市前 18–18.9 萬願望清單、20 種語言【資料分析／媒體】 https://howtomarketagame.com/2022/10/19/6-interesting-lessons-from-the-dome-keeper-launch/ ／ https://gameworldobserver.com/2022/10/17/dome-keeper-1-million-revenue-wishlists-success-raw-fury 。
- The Wandering Village：Kickstarter（2020 年）目標約 3.6 萬美元、募得約 15 萬美元【媒體】 https://nichegamer.com/the-wandering-village-funded-over-250-on-kickstarter ；EA 首兩天 5 萬套【官方】；發行業務公告時「EA 以來逾 20 萬套」【官方，經媒體】 https://80.lv/articles/the-wandering-village-developer-branches-out-into-game-publishing ；1.0＝2025-07-17（PC／PS／Switch／Xbox），價格由 24.99 調為 29.99 美元【官方】 https://www.gamespress.com/The-Wandering-Village-10-Launches-July-17-on-All-Platforms-Physical-Ed ／ https://steamdb.info/app/1121640 ；SteamSpy 擁有者 20–50 萬【第三方估計】 https://steamspy.com/dev/Stray+Fawn+Studio 。
- The King is Watching（Hypnohead，塞爾維亞／tinyBuild；源自 Ludum Dare 的 GameMaker 原型）：4 天 10 萬、1 週 15 萬、2 週 20 萬、2026-03 逾 50 萬、2026-07 新聞稿「逾 60 萬」【官方】 https://www.gamespress.com/Oversee-a-Bustling-Kingdom-in-The-King-is-Watching-Coming-to-Consoles- ／ https://newsletter.gamediscover.co/p/how-the-king-is-watching-sold-200k ；價格 15 歐元級；試玩版早於上市約一年、下載約 50 萬次；Next Fest 20 萬願望清單；中國佔 39%、美國 16%、德國 9%；20% 銷量來自 Steam 組合包【官方／資料分析】 https://www.tinybuild.com/single-post/winning-before-next-fest-the-road-to-200k-wishlists 。
- 9 Kings（Sad Socket，巴西／Hooded Horse）：EA 2025-05-23；2 天 10 萬、首週逾 25 萬（2025-06-02 新聞稿）、一個月 40 萬、六週 50 萬、之後「逾 80 萬」【官方】 https://www.gamedeveloper.com/press-release/hail-to-the-king-s-brazilian-made-9-kings-smashes-past-250-000-copies-in-first-week ／ https://www.gamesmarket.global/9-kings-sells-over-800-000-copies/ 。
- Wall World 2（Alawar）：Steam 2025-11-11；Steam「Mostly Positive」約 1,600–1,750 則；摘要稱許多玩家認為不如前作【玩家評論摘要】 https://store.steampowered.com/app/3467710 ／ https://www.gamepressure.com/games/wall-world-2/zc702c 。初代 Wall World 91% 好評、約 5 美元【媒體】 https://gamesradar.com/games/roguelike/the-usd5-roguelike-banger-that-turned-terraria-into-a-sci-fi-tower-defense-game-is-getting-a-bigger-deeper-sequel 。銷量：查不到。
- Nordhold（StunForge）：2025-03-25、19.99 美元；約 3,200–3,300 則、87–89%；新聞稿「逾 13 萬套」（日期不明）【官方】 https://www.gamespress.com/Acclaimed-tower-defense-and-city-building-roguelite-Nordhold-receives- ；Raijin 估 6.98 萬套／83.7 萬美元（2026-07-22）【第三方估計】 https://raijin.gg/app/3028310/Nordhold ← 矛盾。
- Tower Dominion（Parallel 45 Games）：2025-05-07、17.49 美元；約 4,850–5,170 則、86%；SteamSpy 5–10 萬擁有者【第三方估計】 https://steamdb.info/app/3226530 ／ https://www.steamspy.com/app/3226530 。
- Dream Engines: Nomad Cities：Steam「Mostly Positive」約 550–578 則（約 75%）；評論摘要：換地圖後常需重排整座城市，蓋基地變成重複勞動【玩家評論摘要】 https://store.steampowered.com/app/1076750 ／ https://vaporlens.app/app/1076750/dream_engines_nomad_cities 。
- Monsters are Coming! Rock & Road（Ludogram／Raw Fury）：2025-11-20；約 2,400–2,700 則、80–81%；Raijin 估 11.9 萬套／90.6 萬美元，SteamPulse（VGI）估至多 21.1 萬套／140 萬美元【第三方估計，互相矛盾】 https://raijin.gg/app/2934220/Monsters_are_Coming ／ https://steampulse.org/game/2934220 。
- Steam Tower Defense Fest：2026-03-09 至 03-16【官方行事曆，經媒體】 https://www.gamingonlinux.com/2026/01/valve-reveal-all-the-steam-events-scheduled-for-2026 。
- （第 19–30 次搜尋）Drill Core：EA 2024-09-12、1.0 2025-07-17、19.99 美元【官方】 https://www.gamespress.com/BOOM-Drill-Core-Digs-A-Path-to-10-on-July-17-Arrives-on-Nintendo-Switc ；銷量、評價數查不到。
- The Last Spell：EA 兩個月約 13 萬套【官方自述】 https://newsletter.gamediscover.co/p/the-last-spell-how-we-surprised-ourselves ；之後「逾 40 萬套」【官方，經媒體，日期不明】 https://www.rpgsite.net/news/15719-tactical-roguelike-rpg-the-last-spell-surpasses-400000-units-sold-dwarves-of-runeberg-dlc-and-update-coming-on-april-24 ；約 13,000–13,500 則、91%。
- Diplomacy is Not an Option：1.0 2024-10-04、29.99 美元；EA 六天毛收入逾 100 萬美元（2022-02）【官方】；2026-05 報導稱售出第一個 100 萬套【媒體】 https://ixbt.games/en/news/2026/05/02/pervyi-million-i-dlinnoe-obnovlenie-avtory-rossiiskoi-rts-diplomacy-is-not-an-option-raskryli-prodazhi-i-pokazali-novyi-tizer.html 。
- Cataclismo：EA 2024-07 下旬、兩週 12 萬套；1.0 2025-03-20；2025-04 逾 25 萬套【官方】 https://gameworldobserver.com/2024/08/07/cataclismo-sales-120k-copies-digita-sun-hooded-horse ／ https://www.gamepressure.com/newsroom/cataclismo-hits-250k-sales-digital-sun-celebrates-with-experiment/z97c9f 。
- Sons of Valhalla：Steam「Mixed」約 720–830 則、約 67%；評測指重複與乏味【媒體】 https://www.softpedia.com/reviews/games/pc/sons-of-valhalla-review-537527.shtml ；銷量查不到。
- steampageanalyzer：Tower Defense 標籤 2024 年 535 款、2025 年 548 款、2026 年至 09-27 已 652 款；810 款樣本中 3.5% 達 1,000 則評價（全 Steam 4.2%），中位數不到 10 則，付費作中位定價 5.99 美元；子類 Action RTS 7.8%、Resource Management 6.5%；City Builder 頁的 Base Building 子類 21.2%（104 款）【第三方資料】 https://www.steampageanalyzer.com/niches/tower-defense ／ https://www.steampageanalyzer.com/niches/city-builder 。Bullet Heaven 2025 年 103 款（2024 年 69 款） https://www.steampageanalyzer.com/niches/bullet-heaven 。
- Thronefall 評價：第三方追蹤 23,271 則（22,384 正／887 負，約 96%，2026-07）【第三方資料】 https://steambase.io/games/thronefall/reviews ；評測稱主線數小時可通、全任務約四小時 https://www.thesixthaxis.com/2023/08/03/thronefall-review/ 。
- Dome Keeper：免費多人更新 + Lost Keepers DLC 於 2026-04-13 推出【官方】 https://news.xbox.com/en-us/2026/04/13/dome-keeper-multiplayer/ ；Steam 約 18,600 則「Very Positive」（時點不明） https://store.steampowered.com/app/1637320 。
- The Wandering Village：Metascore 75（11 篇）；玩家評論摘要指後期缺乏挑戰、內容變薄；評論者稱「節奏平、沒有充分發揮核心機制與題材」【媒體／玩家評論摘要】 https://vaporlens.app/app/1121640/the_wandering_village.md ／ https://legacy.prod.metacritic.com/game/pc/the-wandering-village/critic-reviews 。
- Beyond These Stars（Balancing Monkey Games／Hooded Horse，太空鯨背上的城市建造）：2026-10-16 推出；Steam 71% 好評、僅 117 則（搜尋摘要）【第三方資料】 https://www.gamesradar.com/games/city-builder/beyond-these-stars-is-the-weirdest-city-builder-ive-ever-seen-thanks-to-a-giant-space-whale-that-can-go-rogue-if-it-gets-too-hungry 。
- 列車／移動基地防禦 roguelite 的待發售名單（2026 Q4–2027 Q1，全為 Steam 商店頁、尚無評價）：Railhold、Path to Catakombs、Tawger Defense、Railsiege、Endless Rails、Railwarden https://store.steampowered.com/app/4601120/Endless_Rails/ 。
- Kingdom 系列銷量：查不到（搜尋結果全是別的 Kingdom）。Raw Fury 於 2019-05 自 noio 收購系列 https://www.kingdomthegame.com/news/2019/5/27/raw-fury-acquires-the-kingdom-series 。

---

標籤說明：本檔只會出現兩種標籤，【記憶，未查證】與【推論】。信心分三級：高＝穩定且多次見過的事實（開發者名稱、發售年份）；中＝大致正確但精確值可能有出入；低＝模糊印象，可能是錯的。

---

## 0. 一頁結論（全部為【推論】，建立在未查證的記憶上）

1. 「白天準備、夜晚防守」這個幻想在 Steam 上有跨規模的成功例子（Kingdom 系列、They Are Billions、Thronefall、Dome Keeper、Darkwood），其中 Thronefall（2 人）與 Dome Keeper（核心 2 人）是小團隊也做得出來的證明。但這兩款都有本專案沒有的條件：Thronefall 的開發者有大型 YouTube 頻道，Dome Keeper 有 Raw Fury 發行與 game jam 驗證。
2. 「會移動的基地」在記憶中的評價是兩極的：當移動帶來新內容而不增加重複勞動時是賣點（Wall World 的蜘蛛機甲、The Wandering Village 的 Onbu、Raft）；當移動等於「把剛蓋好的東西再蓋一次」時是摩擦（Dream Engines: Nomad Cities）。
3. 「巨獸背上的聚落」題材已有強勢先行者 The Wandering Village（城市建造類）。它證明題材有吸引力，但也代表同題材的新作在美術與宣傳上一定會被拿來比較。
4. 2025 年出現一波「roguelite 王國建造／塔防」小品（9 Kings、The King is Watching、Nordhold、Tower Dominion），顯示這個方向有需求，但也代表 2027 年上市時競品會更多。這波的實際銷量我查不到。
5. 以上每一點都需要先完成第 8 節的查證才能寫進報告。

---

## 1. 總比較表

**表內每一格都是【記憶，未查證】。** 「查不到」＝我沒有可靠記憶，且本次無法搜尋。價格為美金標準價的印象值。評價數只寫量級，時點不明（大約是 2024–2025 年間的印象）。

### A. 日夜循環或波次制的英雄／王國防禦

| 遊戲 | 開發（團隊規模）／發行 | 引擎 | EA／1.0 | 價格 | Steam 評價（量級） | 銷量說法 | 信心 |
|---|---|---|---|---|---|---|---|
| Thronefall | Grizzly Games（2 人：Jonas Tyroller、Paul Schnepf）／自發行 | Unity | EA 2023-08-02／1.0 2024-10-11 | EA 首發約 6.99；1.0 後約 12.99 | 壓倒性好評，約 96%；數萬則 | 查不到可靠數字。有「百萬套級」的模糊印象，無法確認 | 團隊、日期：高。價格：中。銷量：低 |
| Kingdom Two Crowns（含 Kingdom 系列） | Noio 與 Coatsink（後為 Fury Studios）／Raw Fury。初代 Kingdom 為 2 人作品 | Unity | Classic 2015、New Lands 2016、Two Crowns 2018-12-11、Eighties 2023 | 約 19.99 | 極度好評，約 90%；三萬則以上 | 模糊印象 Raw Fury 曾稱系列累計數百萬套，數字與日期查不到 | 日期：高。銷量：低 |
| The King is Watching | Hypnohead／tinyBuild | 查不到 | 2025-07（印象是 07-21） | 查不到（印象約 15） | 印象為極度好評；則數查不到 | 查不到 | 中／低 |
| 9 Kings | Sad Socket／Hooded Horse | 查不到 | EA 2025-05（印象是 05-23）；1.0 查不到 | 查不到 | 印象為極度好評；則數查不到 | 查不到 | 中／低 |
| Nordhold | StunForge／發行商查不到 | 查不到 | 2025（月份查不到） | 查不到 | 印象為好評；則數查不到 | 查不到 | 低 |
| Tower Dominion | Parallel 45 Games／發行商查不到 | 查不到 | 2025（月份查不到） | 查不到 | 印象為好評；則數查不到 | 查不到 | 低 |
| The Last Spell | Ishtar Games（約 20 人，低信心）／The Arcade Crew | Unity（中信心） | EA 2021-06-03／1.0 2023-03-09 | 約 24.99 | 極度好評，約 90%；約一萬則 | 查不到 | 日期：中高 |
| They Are Billions | Numantian Games（小團隊，人數查不到）／自發行 | 自研引擎（中信心） | EA 2017-12／1.0 2019-06-18 | 約 29.99 | 極度好評，約 85%；數萬則 | 查不到（有百萬套級的模糊印象） | 中 |
| Diplomacy is Not an Option | Door 407（小團隊）／自發行 | Unity（中信心） | EA 2022-02-09／1.0 2024-10-04 | 約 25–30 | 極度好評，約 85–88%；約一萬則 | 查不到 | 中 |
| Cataclismo | Digital Sun／Hooded Horse | 查不到 | EA 2024-07-22／1.0 2025（月份查不到） | 約 30 | 印象為極度好評；數千則 | 查不到 | 中／低 |
| Age of Darkness: Final Stand | PlaySide Studios／Team17 | 查不到 | EA 2021-10／1.0 2025-01 | 約 25–30 | 印象為多半好評 | 查不到 | 中 |
| Bad North | Plausible Concept（3 人）／Raw Fury | Unity | Steam 2018-11；Jotunn Edition 2019 | 約 14.99 | 極度好評，約 87%；約一萬則 | 查不到 | 中 |
| Sons of Valhalla | Pixel Chest／Hooded Horse | 查不到 | 2024-04-05 | 約 20（低信心） | 印象為褒貶不一到多半好評，約 70% | 查不到 | 中低（反例） |
| Tribes of Midgard | Norsfell（約 30 人以上，低信心）／Gearbox Publishing | 查不到 | 2021-07-27 | 約 19.99 | 印象為褒貶不一到多半好評，約 70% | 印象官方稱上市數日內 25 萬玩家，無法確認 | 日期：高。其餘：低 |
| The Riftbreaker | EXOR Studios（約 15 人，中信心）／自發行 | 自研引擎 | 2021-10-14 | 約 29.99 | 極度好評，約 89%；兩萬則上下 | 查不到 | 中 |
| Becastled | Mana Potion Studios／自發行 | 查不到 | EA 2021-02；1.0 查不到 | 查不到 | 印象為多半好評到極度好評；數千則 | 查不到 | 中低 |
| Darkwood | Acid Wizard Studio（3 人）／自發行 | Unity | 1.0 2017-08 | 約 14.99 | 極度好評；兩萬則以上 | 查不到 | 中 |
| Atomicrops | Bird Bath Games（約 3 人，低信心）／Raw Fury | 查不到 | 2020 | 約 14.99 | 極度好評，約 85%；數千則 | 查不到 | 中低 |

### B. 採礦／採集 + 守基地

| 遊戲 | 開發（團隊規模）／發行 | 引擎 | EA／1.0 | 價格 | Steam 評價（量級） | 銷量說法 | 信心 |
|---|---|---|---|---|---|---|---|
| Dome Keeper | Bippinbits（核心 2 人：René Habermann、Anne Hecker，另有外包）／Raw Fury | **Godot 3** | 2022-09-27（無 EA） | 約 17.99 | 極度好評，約 88–90%；一到兩萬則 | 模糊印象官方曾稱破百萬套，日期與確切數字查不到 | 引擎、日期：高。銷量：低 |
| Wall World | Alawar（中型公司，專案人數查不到）／自發行 | 查不到 | 2023-04-05 | 約 5–6 | 極度好評，約 88%；約一萬則 | 查不到 | 中 |
| Wall World 2 | Alawar | 查不到 | 印象為 2025 年公布、同年下半年發售；確切日期查不到 | 查不到 | 查不到 | 查不到 | 低 |
| Drill Core | Hungry Couch Games／tinyBuild | 查不到 | 印象 EA 2024、1.0 2025；確切日期查不到 | 查不到 | 查不到 | 查不到 | 低 |
| Lumencraft | 2Dynamic Games／Star Drifters | **Godot**（改造版 Godot 3，中信心） | 印象 EA 2022、1.0 2023 | 約 20（低信心） | 印象為極度好評；一到兩千則 | 查不到 | 中低 |

### C. 移動／遊牧基地、巨獸或載具上的聚落

| 遊戲 | 開發（團隊規模）／發行 | 引擎 | EA／1.0 | 價格 | Steam 評價（量級） | 銷量說法 | 信心 |
|---|---|---|---|---|---|---|---|
| The Wandering Village | Stray Fawn Studio（瑞士蘇黎世；約 10–20 人，低信心）／自發行 | Unity（中信心） | EA 2022-09-14／1.0 2025-07-17 | EA 約 24.99；1.0 約 29.99（低信心） | 極度好評，約 90%；約一萬則以上 | 查不到。Kickstarter 於 2020 年底成功，金額與人數查不到 | 日期：高。其餘：低 |
| Dream Engines: Nomad Cities | Suncrash（小團隊）／自發行 | 查不到 | EA 2021-07；1.0 印象 2023 | 查不到 | 印象為多半好評，約 75%；一到兩千則 | 查不到 | 中低 |
| Airborne Kingdom | The Wandering Band（4–5 人，中信心）／自發行 | Unity（中信心） | Epic 2020-12；Steam 2022-03 | 約 24.99 | 印象為極度好評；一到兩千則 | 查不到 | 中 |
| Airborne Empire（續作，加入戰鬥） | The Wandering Band | 查不到 | EA 2025-01；1.0 查不到 | 查不到 | 印象為極度好評；則數查不到 | 查不到 | 中低 |
| Monsters are Coming! Rock & Road | Ludogram／Raw Fury | 查不到 | 印象 2025-11 | 查不到 | 查不到 | 查不到 | 低。由另一位研究員深入，這裡只做對照 |
| Volcanoids | Volcanoid（約 6 人，低信心）／自發行 | Unity | EA 2019-01 | 約 20 | 印象為極度好評；數千則 | 查不到 | 中低 |
| Raft | Redbeet Interactive（起初 3 名學生）／Axolot Games | Unity | EA 2018-05／1.0 2022-06 | 約 19.99 | 極度好評；二十萬則以上 | 查不到 | 中 |
| World Turtles | 個人開發者（名稱查不到） | 查不到 | 印象 EA 2023 | 查不到 | 印象為數百則 | 查不到 | 低 |
| Beyond These Stars | Balancing Monkey Games／Hooded Horse | 查不到 | 印象原訂 2025 EA，是否已發售查不到 | 查不到 | 查不到 | 查不到 | 低 |
| Sandwalkers | Goblinz Studio | 查不到 | 印象 EA 2024、1.0 2025 | 查不到 | 查不到 | 查不到 | 低 |
| Laysara: Summit Kingdom | Quite OK Games | 查不到 | EA 2024-04 | 查不到 | 查不到 | 查不到 | 低。山地城市建造，基地不移動，關聯度低 |

### D. 補充線索（只記得存在，其餘查不到）

- Wanderburg（Randwerk，一座裝輪子的城堡沿途吞食村莊的 roguelite）：與本專案「輪式堡壘」的現行造型最接近。是否已發售、評價如何，查不到。信心低。【記憶，未查證】
- Skyshine's Bedlam（2015，橫越廢土的巨型移動堡壘）與 Convoy（2015，車隊版 FTL）：印象中評價平庸、商業表現不佳，是移動基地題材的早期反例。信心低。【記憶，未查證】
- Last Oasis（2020，行走機械遊牧 MMO）：印象中首發熱賣後玩家數快速流失。信心中低。【記憶，未查證】
- Last Train Home（2023，THQ Nordic，列車作為移動基地的 RTS）：印象為極度好評，但不是小團隊作品。信心中。【記憶，未查證】
- Unrailed!（2020，合作鋪軌讓列車不停）：印象為極度好評、約萬則，原始團隊是幾名學生。列車是移動的核心物件，但不是防禦遊戲。信心中。【記憶，未查證】
- Dwerve（2022，Half Human Games，俯視角 2D、主角蓋砲塔的地城冒險）：印象為好評但則數只有數百。是「2D 俯視角英雄 + 塔」的小規模例子。信心中低。【記憶，未查證】
- Yet Another Zombie Defense HD（2017，俯視角，白天蓋防禦、夜晚守）：印象為極度好評、數千則、價格約 5 美金。信心中。【記憶，未查證】
- Ratropolis（2020）、Until We Die（2021）：Kingdom 式橫向防禦的後繼者，印象中成績中等。信心低。【記憶，未查證】
- Rogue Tower（2022，個人開發者）：印象為極度好評、近萬則，是個人開發 roguelike 塔防的成功例子。信心中低。【記憶，未查證】
- Drop Duchy、Emberward、Gnomes、He is Coming、Kingdom Rush 5: Alliance、Bloons TD 6：2024–2025 塔防／王國建造周邊作品。只記得存在與大致好評，數字查不到。【記憶，未查證】
- Minos（Devolver Digital 發行的迷宮防禦）、Dawn of Defiance、Gatekeeper：任務指定要查，但我沒有可靠記憶。查不到。Gatekeeper 在我印象中是俯視角動作 roguelike，與基地防禦關聯低。

---

## 2. 深入個案

以下全部是【記憶，未查證】。負評主題來自我對 Steam 評論與媒體評測的整體印象，沒有逐則引用，也沒有統計。

### 2.1 Thronefall（與本專案「白天建、夜晚守、英雄 + 塔」最接近）

- 玩法：白天騎馬在固定建築點花金幣蓋房、塔、兵營；按鍵進入夜晚後敵人來襲，英雄自動攻擊並可帶兵。每關約十幾個夜晚。信心高。
- 範圍：EA 首發約 3–4 張地圖、數小時內容；1.0 時約 7–8 張地圖加上無盡挑戰模式 Eternal Trials。信心中低。
- 開發時間：兩人從 2022 年開始做原型，2023-08 進 EA，2024-10 出 1.0。也就是原型到 EA 約一年，EA 期約 14 個月。信心中。
- 負評主題（信心中）：
  - 內容太少、太短，通關後缺乏重玩理由。這是最常見的一項，但常被「價格很低」抵銷。
  - 建築只能蓋在固定點，策略自由度有限。
  - 後期關卡或挑戰條件難度跳升。
- 好評主題（信心中）：極簡、節奏緊湊、一局短、美術乾淨、價格對得起內容、英雄親自下場讓防守有參與感。
- 開發者說法（信心中）：Jonas Tyroller 在自己的 YouTube 影片中講過，他們先做大量小原型再挑反應最好的一個（他稱為「把設計當成搜尋演算法」），刻意砍掉所有非必要系統，並用低價對應小範圍。
- 重要干擾因素（信心高）：Jonas Tyroller 有訂閱數很高的遊戲開發 YouTube 頻道，上市時自帶觀眾。這是本專案沒有的條件。
- 後續現象（信心中）：手機遊戲 Kingshot 的廣告與前期玩法大量借用 Thronefall 的外觀與循環。【推論】這表示該幻想對大眾市場有吸引力，但也表示它很容易被複製。

### 2.2 Dome Keeper（Godot 製、採礦 ↔ 回防）

- 起源：2021 年 4 月 Ludum Dare 48 的 72 小時 jam 作品「Dome Romantik」，反應很好後擴充成完整遊戲，簽 Raw Fury，2022 年改名 Dome Keeper。jam 到上市約 17 個月。信心高到中。
- 技術：Godot 3。Godot 官方 showcase 有該作訪談頁（本次無法開啟）。信心高。
- 上市前：印象中試玩版在 2022 年的 Steam Next Fest 表現突出。信心中。
- 負評主題（信心中）：
  - 重複：每局流程相似，十小時左右開始乏味。
  - 上市時內容量對 18 美金來說偏少。
  - 前期挖礦與搬運慢，節奏拖。
- 好評主題（信心中）：「再挖一格就回去」的貪心與時間壓力、像素美術與音樂、循環清楚易懂。
- 上市後：持續免費更新（新角色、新模式），並宣布多人模式。確切時程查不到。信心中低。

### 2.3 Wall World（移動基地 + 採礦 + 波次，低價）

- 玩法：蜘蛛機甲沿垂直巨牆上下移動，在各礦點下車挖礦，敵襲時回機甲操作武器；roguelite 局外升級。信心高。
- 價格約 5–6 美金，是本表最低價的成功例子。信心中。
- 開發方 Alawar 是有多年歷史的公司，不是兩人團隊。信心高。
- 負評主題（信心中）：局外升級需要反覆刷、戰鬥單調、流程短、常被說是 Dome Keeper 的變體。
- 好評主題（信心中）：機甲在牆上移動並發現新生態區的探索感、價格便宜、循環上癮。
- 【推論】在這款遊戲裡，移動基地是賣點而不是負擔，因為移動只需要按住方向鍵，不需要重蓋任何東西，而且移動會帶來新的礦點與環境。

### 2.4 The Wandering Village（題材最接近）

- 玩法：在巨獸 Onbu 背上經營村莊，Onbu 自行行走穿越不同生態區（毒霧、沙漠等），玩家可以選擇與牠共生或剝削牠。信心高。
- 資金：2020 年底 Kickstarter 成功（金額、人數查不到）；印象中也進過 Xbox Game Preview／Game Pass。信心中低。
- 負評主題（信心中）：
  - EA 期間內容偏薄，十小時左右就沒有新東西；更新慢。
  - 穩定後太簡單、缺乏後期目標。
  - 與 Onbu 的互動比預期淺，巨獸比較像背景而不是深度系統。
  - 可建造空間有限。
- 好評主題（信心高）：題材獨特、吉卜力風美術、音樂、對 Onbu 的情感連結、氛圍放鬆。
- 【推論】玩家買單的是題材與情感，抱怨的是系統深度。這對本專案的含意是：巨獸題材能吸引點擊，但如果巨獸只是造型，會被同樣的方式批評。

### 2.5 Kingdom Two Crowns（日夜循環的長青作）

- 玩法：君主騎馬只能丟金幣，不直接戰鬥；白天擴建，夜晚 Greed 來襲。初代由 2 人完成。信心高。
- 負評主題（信心中）：節奏慢、等待多；機制不解釋；後期冗長；臣民 AI 的愚蠢行為；更新後的 bug。
- 好評主題（信心高）：像素美術與氛圍、極簡操作、合作模式、探索未知機制的樂趣。
- 【推論】Kingdom 證明日夜防守可以在主角完全不戰鬥的情況下成立。主角是否要打，是設計選擇而不是必要條件。

### 2.6 Dream Engines: Nomad Cities（移動基地成為摩擦的例子）

- 玩法：城市可以起飛。威脅值升高到守不住時就飛走，受載重限制只能帶走部分建築，落地後重新鋪設生產線。信心中。
- 負評主題（信心中低）：每次遷移都要重建相同的生產鏈，變成重複勞動；系統多、上手難；EA 早期內容不足。
- 成績：印象為多半好評、一到兩千則，屬於小眾。信心中低。
- 【推論】這是「移動 = 重做一遍」的設計，與 Wall World 的「移動 = 看到新東西」相反。兩者的評價差異和這一點方向一致，但我沒有數據能證明因果。

### 2.7 The King is Watching 與 9 Kings（2025 年的 roguelite 王國建造）

- The King is Watching：只有國王視線範圍內的格子會運作，玩家移動視線來分配生產，同時抵擋波次。9 Kings：在 3×3 的格子上打牌組建王國，自動戰鬥。信心中。
- 兩款印象中都是小團隊加上知名獨立發行商（tinyBuild、Hooded Horse），試玩版在 2025 年上半年就很受歡迎。信心中低。
- 負評主題（信心低）：內容量與重玩性在十幾小時後下降、數值平衡容易被特定流派打穿、隨機性。
- 銷量：查不到。我有「上市數週內數十萬套」的模糊印象，但無法分辨是哪一款、哪個日期、是否官方。不要引用。
- 【推論】這兩款都沒有可操作的英雄，賣點是「一句話講得完的規則反轉」。

### 2.8 反例：Tribes of Midgard、Sons of Valhalla

- Tribes of Midgard：合作生存 ARPG，白天採集、夜晚守村中的世界樹種子，並有巨人倒數壓力。印象中首發很熱，之後評價落到褒貶不一附近。負評主題（信心中）：重複、農資源、單人體驗差、強制的時間壓力讓人疲勞、賽季制。
- Sons of Valhalla：橫向卷軸的英雄戰鬥 + 基地建造 + 攻城。負評主題（信心中低）：重複、節奏慢、戰鬥與建造都偏淺、流程短。
- 【推論】兩款都嘗試「英雄親自打 + 基地經營」而且兩邊都做得不夠深。這是本專案（倖存者戰鬥 + 採集 + 蓋塔 + 守城）最需要注意的失敗模式。

---

## 3. 極簡小團隊成功案例做了什麼

### 重點
Thronefall 與 Dome Keeper 的共同點是範圍極小、循環只有一個、定價與內容量相稱，並且在上市前就有外部驗證。兩者也都有本專案不具備的曝光來源。【推論】

### 資料（全部【記憶，未查證】）

| 項目 | Thronefall | Dome Keeper |
|---|---|---|
| 核心人數 | 2 | 2（另有美術、音樂外包） |
| 引擎 | Unity | Godot 3 |
| 原型到首發 | 約 1 年到 EA | 約 17 個月（jam 到 1.0） |
| 首發內容量 | 約 3–4 張地圖、數小時 | 單一模式加少量變體，重玩導向 |
| 首發價格 | 約 6.99 美金 | 約 17.99 美金 |
| 上市前驗證 | 多個原型內部比較後選出 | Ludum Dare 作品的實際反應；Next Fest 試玩 |
| 曝光來源 | 開發者自己的 YouTube 頻道 | Raw Fury 發行；jam 與實況主 |
| 最常見負評 | 內容少 | 重複、內容少 |

### 推論
- 兩款最常見的負評都是「內容少／重複」，但 Thronefall 用約 7 美金的價格把這項負評的殺傷力壓到很低（好評率約 96%），Dome Keeper 定價約 18 美金時好評率印象約 88–90%。兩者差距和「價格對內容量的比例」方向一致。樣本只有兩款，不能當成定律。
- 兩款都只有一個核心循環。本專案目前有三個（倖存者式戰鬥、採集、甲板建造），以每週 15–20 人時來看，範圍風險明顯高於這兩個標竿。

### 缺口
- 兩款的實際銷量、收入、願望清單數、首週數字：查不到。
- Dome Keeper 在 Godot showcase 訪談中的原話：無法開啟頁面。
- Thronefall 開發者關於銷量與定價的原話與影片連結：查不到。

---

## 4. 「塔防／基地防禦」在 Steam 的受眾規模

### 重點
我沒有任何可引用的數字。這一題在本次等於沒有回答。

### 資料（全部【記憶，未查證】）
- How To Market A Game（Chris Zukowski）長期主張 Steam 玩家偏好他稱為「crafty-buildy-strategy-simulation」的類型，並定期發表各類型的中位數收入比較。這個論點存在的信心高；塔防標籤在他排名中的確切位置與數字，查不到。
- Valve 在 2024 年辦過 Steam Tower Defense Fest，印象是 2024-07-29 到 08-05。信心中高。2025、2026 年是否再辦，查不到。
- Bloons TD 6 是 Steam 上評價數最多的塔防遊戲，量級為數十萬則。信心中。【推論】塔防標籤的平均值會被它拉高，看類型數據時要用中位數。
- 2025 年上半年有一批 roguelite 塔防／王國建造作品在試玩與上市階段表現不錯（見 2.7）。信心中低。

### 缺口
- Tower Defense、Base Building、Bullet Heaven、Action Roguelike 各標籤的中位數收入、每年上市數量、成功率：查不到。
- GameDiscoverCo 對這幾個子類型的分析：查不到。
- Tower Defense Fest 的參展數量與成效：查不到。

---

## 5. 移動基地機制與巨獸聚落題材

### 重點
記憶中的案例顯示，移動基地本身不保證是賣點或負擔，取決於移動有沒有增加重複勞動。巨獸聚落題材有明確的先行者。【推論】

### 資料（全部【記憶，未查證】，信心見各列）

| 遊戲 | 基地怎麼移動 | 玩家對移動的反應（印象） | 信心 |
|---|---|---|---|
| Wall World | 玩家直接駕駛，沿牆上下 | 正面：探索感，是識別度來源 | 中 |
| The Wandering Village | 巨獸自己走，玩家可下指令影響路線 | 正面：題材與情感；負面：互動偏淺 | 中 |
| Raft | 隨洋流漂流，後期可操舵 | 正面：是整個遊戲的核心 | 中 |
| Airborne Kingdom | 玩家駕駛飛行城市探索地圖 | 正面：氛圍；負面：太簡單、沒有威脅 | 中 |
| Dream Engines | 危機時起飛，落地重建 | 負面：重複重建 | 中低 |
| Volcanoids | 鑽地船潛入地下躲避噴發 | 正面：是賣點 | 低 |
| Skyshine's Bedlam、Convoy | 沿節點地圖前進 | 評價平庸，移動只是選單上的節點 | 低 |

巨獸或生物背上聚落的其他作品：World Turtles（巨龜，小規模）、Beyond These Stars（太空鯨，Hooded Horse 發行）。兩款的現況查不到。2024–2026 年是否還有其他同題材作品公布，查不到。

### 推論
- 移動基地被稱讚的案例有兩個共同點：移動的操作成本很低；移動會帶來新的資源、環境或事件。被批評的案例則是移動後要重做已經做過的事。
- 本專案的英雄在地面採集、堡壘自己往前走，這會產生一個上述案例都沒有的摩擦：玩家得追上堡壘、登上甲板才能建造。如果這段追趕與上下車不產生有趣的決策，它比較可能落在「負擔」這一側。這一點建議用原型實測，而不是靠類比判斷。
- The Wandering Village 的存在同時支持兩種解讀。它證明題材能賣；它也讓「巨獸背上」的新作在商店頁第一眼就會被比較。由於它是城市建造遊戲而本專案是動作防禦，玩法上不算重疊，但美術若也走手繪吉卜力風，被視為跟風的機率會升高。
- 現行的「輪式堡壘」造型則會撞上 Monsters are Coming! Rock & Road 與 Wanderburg。也就是說兩種造型各有一個鄰居，沒有完全空白的選項。

### 缺口
- The Wandering Village 的銷量、Kickstarter 金額、1.0 之後的評價變化：查不到。
- Wall World 2 是否保留並強化移動基地、玩家反應如何：查不到。
- Monsters are Coming! Rock & Road 的實際成績：查不到，請以另一位研究員的筆記為準。

---

## 6. 動作英雄 + 塔防的混合（倖存者類以外）

### 資料（全部【記憶，未查證】）
- 3D 第三人稱或第一人稱：Dungeon Defenders（2011）、Orcs Must Die! 系列（最新作 Deathtrap 於 2025-01 發售，約 29.99 美金，印象為多半好評）、Sanctum 2。這些都是十人以上到數十人的團隊，3D 製作，價格約 15–30 美金。信心中。
- 俯視角或等角：The Riftbreaker（約 15 人、自研引擎、約 30 美金）、X-Morph: Defense（EXOR 前作，印象為好評但銷量平平）、Endless Dungeon（Amplitude／SEGA，2023，印象為多半好評）、Thronefall（2 人、約 7–13 美金）。信心中。
- 2D 俯視角的小型作品：Dwerve（好評但規模小）、Yet Another Zombie Defense HD（低價、數千則）。信心中低。
- 橫向 2D：Kingdom 系列（主角不戰鬥）、Dome Keeper（主角挖礦，武器在基地上）。信心高。

### 推論
- 小團隊做成功的例子裡，英雄的戰鬥都被刻意簡化：Thronefall 是自動攻擊，Kingdom 完全不打，Dome Keeper 把戰鬥放在基地武器上。把英雄戰鬥做深的作品都來自大得多的團隊。
- 2D 俯視角的「英雄 + 塔」不是不可行，但我記憶中沒有純 2D 俯視角、非倖存者類的大型成功案例。這是空白還是墳場，要查證後才能判斷。
- 價格帶：極簡作品 5–15 美金，中型作品 20–30 美金。

### 缺口
- 上述各作的銷量與團隊人數：查不到。
- 2025–2026 是否出現新的 2D 俯視角英雄塔防成功作：查不到。

---

## 7. 對兩人兼職團隊：較有希望與較沒希望的相鄰子類型

全部為【推論】，而且建立在未查證的記憶上。規模標竿欄只寫我有印象的量級。

| 子類型 | 判斷 | 理由 | 規模標竿（印象） |
|---|---|---|---|
| 極簡日夜防禦（固定建築點、短局、英雄簡化） | 較有希望 | 2 人做得出來的先例；範圍可切成「幾張地圖」；低價可吸收內容少的負評 | Thronefall：2 人、約 1 年到 EA、約 7 美金、數萬則評價 |
| 採礦／採集 ↔ 回防的單循環 | 較有希望 | 循環單一、已有 Godot 先例；低價作品也能成立 | Dome Keeper：核心 2 人、約 18 美金、一到兩萬則。Wall World：約 5–6 美金、約一萬則（但開發方是公司） |
| roguelite 王國建造／塔防，帶一個規則反轉 | 有機會但會變擠 | 2025 年有多款成功，代表需求存在，也代表 2027 年競品更多；需要一個一句話講得完的反轉 | 9 Kings、The King is Watching：數字查不到 |
| 移動基地作為主要識別 | 不確定 | 案例兩極，取決於是否增加重複勞動 | Wall World（正面）、Dream Engines（負面） |
| 英雄深度戰鬥 + 基地經營並重 | 較沒希望 | 兩邊都要做深，反例是 Sons of Valhalla、Tribes of Midgard | 均為較大團隊，評價約 70% |
| 殭屍潮式 RTS 基地防禦 | 較沒希望 | 內容量與尋路、效能需求高 | They Are Billions、Diplomacy is Not an Option、Cataclismo、Age of Darkness，皆非兩人兼職規模 |
| 3D 動作塔防 | 較沒希望 | 3D 製作與合作連線需求 | Orcs Must Die!、Dungeon Defenders |
| 巨獸背上的城市建造 | 較沒希望 | 直接對上 The Wandering Village，且模擬類內容量大 | The Wandering Village：十人以上團隊、EA 近三年 |

---

## 8. 下一輪優先查證清單

可直接貼進 WebSearch。前 10 項決定本檔最重要的結論能不能成立。

1. `Thronefall copies sold Jonas Tyroller`（銷量、開發時間、定價說法）
2. `Dome Keeper sold copies Raw Fury Bippinbits`（銷量里程碑與日期）
3. `Dome Keeper Godot showcase interview team size`（Godot 訪談內容）
4. `The Wandering Village copies sold Stray Fawn 1.0`（銷量、1.0 日期、價格）
5. `The Wandering Village Kickstarter backers raised`（募資金額與人數）
6. `Wall World copies sold Alawar`、`Wall World 2 release date Steam reviews`
7. `"The King is Watching" copies sold tinyBuild`
8. `"9 Kings" copies sold Hooded Horse`
9. `"Monsters are Coming" Rock & Road Steam reviews sales`（與另一位研究員對照即可）
10. `How To Market A Game tower defense genre median revenue`、`howtomarketagame genre viability 2025`
11. `GameDiscoverCo tower defense roguelike 2025`
12. `Steam Tower Defense Fest 2024 dates`、`Steam Tower Defense Fest 2026`
13. `Nordhold Steam reviews sales StunForge`、`"Tower Dominion" Steam reviews sales`
14. `Drill Core 1.0 release Steam reviews`、`Lumencraft Godot Steam reviews`
15. `Dream Engines Nomad Cities reviews repetitive rebuild`（移動基地是否為負評主因）
16. `Airborne Empire early access reviews combat`
17. `Wanderburg castle on wheels release`、`Beyond These Stars space whale early access`、`World Turtles Steam reviews`
18. `Sons of Valhalla Steam reviews mixed repetitive`、`Tribes of Midgard players first week Gearbox`
19. `Kingdom series copies sold Raw Fury`
20. `They Are Billions copies sold Numantian`、`The Riftbreaker copies sold EXOR`
21. `Thronefall Steam review count`、`Dome Keeper Steam review count`（各作 2026 年的評價數與好評率，建議用 SteamDB 或 Gamalytic 的摘要）
22. `Minos Devolver maze defense release`、`Gatekeeper Steam 1.0 reviews`、`Dawn of Defiance Steam reviews`
23. `city on giant creature game announced 2026`、`walking fortress game Steam 2026`
24. `train defense roguelite Steam 2025`、`caravan defense roguelike Steam 2026`
25. `Orcs Must Die Deathtrap sales reviews`、`top-down hero tower defense indie Steam 2025`

若網域白名單可以調整，最值得開放的是 `godotengine.org`（Dome Keeper 訪談）與 `en.wikipedia.org`（發售日與開發商的快速核對）。這需要使用者在環境的網路設定中處理，我沒有提出變更。

---

## (a) 矛盾與不確定

- 本次沒有取得任何外部來源，所以沒有「來源互相矛盾」可記錄。以下是我記憶內部不一致或特別沒把握的地方：
  - Thronefall 與 Dome Keeper 是否達到「百萬套」：兩者我都有這個模糊印象，但說不出來源、日期與確切措辭。有可能是把其中一款的消息記到另一款上。
  - The King is Watching 與 9 Kings 的銷量：我有「數週內數十萬套」的印象，但無法分辨是哪一款，也無法分辨是官方數字還是第三方估計。
  - Wall World 的首發價格是 4.99 還是 5.99 美金：不確定。
  - Thronefall 的 1.0 後價格（約 12.99 美金）與 EA 首發地圖數（3 或 4）：不確定。
  - Cataclismo、Drill Core、Lumencraft、Dream Engines、Wall World 2、Monsters are Coming! Rock & Road 的確切發售日：不確定。
  - 所有評價數與好評率：是不明時點的量級印象。2026-12 的實際數字一定不同，特別是 2025 年出 1.0 的作品。
  - 所有團隊人數（除了 Grizzly Games 2 人、Plausible Concept 3 人、Acid Wizard 3 人）：低信心。
- 第 2 節的負評主題是整體印象，沒有抽樣。不同時期（EA 與 1.0）的評論重點可能不同，我無法區分。
- 第 5 節「移動是賣點或摩擦」的對比只有少數案例，而且這些遊戲在類型、價格、團隊規模上都不同，移動機制不是唯一變因。

## (b) 查不到的項目

實際上是「本次無法搜尋，且我沒有可靠記憶」。

- 表中所有遊戲的官方銷量公告與日期。
- 所有第三方估計（Gamalytic、VG Insights、SteamSpy、SteamDB）。
- 截至 2026-12 的 Steam 評價數與好評率。
- The Wandering Village 的 Kickstarter 金額、贊助人數、其他資金來源、銷量。
- The King is Watching、9 Kings、Nordhold、Tower Dominion 的價格、引擎、團隊人數、銷量、試玩與 Next Fest 數據。
- Wall World 2、Drill Core、Monsters are Coming! Rock & Road、Airborne Empire、Beyond These Stars、Wanderburg、World Turtles、Sandwalkers、Laysara 的現況與成績。
- Minos、Dawn of Defiance、Gatekeeper 的資料。
- 2025–2026 年新出的移動基地、列車或商隊防禦、巨獸聚落作品。
- How To Market A Game、GameDiscoverCo 對塔防／基地防禦的類型數據；Tower Defense、Base Building、Bullet Heaven、Action Roguelike 各標籤的中位數收入。
- Steam Tower Defense Fest 的成效，以及 2025–2026 是否續辦。
- 各子類型的失敗案例清單與其數字。我只記得少數反例，無法提供有代表性的失敗率。
- 開發者訪談與 postmortem 的原話（Thronefall、Dome Keeper、Wall World、The Wandering Village）。

## (c) 對本專案的含意（推論）

以下全部是【推論】，前提是第 1–6 節的記憶大致正確。在第 8 節查證完成前，請視為待驗證的假說。

1. **幻想本身有先例，但成功者都只做一件事。** 「白天準備、夜晚防守」有多個成功例子，小團隊也有。它們幾乎都只有一個核心循環。本專案把倖存者式戰鬥、採集、甲板建造、夜間守城疊在一起，範圍比任何一個兩人標竿都大。較安全的做法是決定哪一個循環是主角，其餘的降到最簡。
2. **英雄戰鬥不必深。** Thronefall（自動攻擊）、Kingdom（不打）、Dome Keeper（武器在基地上）都把英雄戰鬥簡化。本專案的倖存者式自動攻擊方向與此一致；需要小心的是三選一升級與經驗寶石會不會把重心拉回純倖存者類，讓基地變成附屬品。
3. **移動基地要帶來新東西，不要帶來重工。** 記憶中的正面案例是移動成本低且帶來新環境，負面案例是移動後重蓋。本專案特有的風險是「追上堡壘、上下甲板」這段。建議用原型直接測：玩家是覺得緊張有趣，還是覺得被拖著跑。
4. **題材兩邊都有鄰居。** 巨獸背上有 The Wandering Village；輪式堡壘有 Monsters are Coming! Rock & Road 與 Wanderburg。巨獸題材在動作防禦類型裡可能比較沒人做，但美術風格應避開手繪吉卜力路線，並且讓巨獸在玩法上有作用（例如牠的狀態影響夜戰），以免重演「巨獸只是背景」的批評。
5. **定價與內容量。** 兩個小團隊標竿最常見的負評都是內容少。Thronefall 以約 7 美金、3–4 張地圖上 EA 並維持很高好評率；Wall World 約 5–6 美金。對一個「10 天通關」的結構，較低的定價與明確的重玩變化（不同路線、不同巨獸或堡壘、不同威脅）比較能吸收這類負評。確切價位需要查證後的數據支持。
6. **要預先處理的負評主題。** 內容少與重複；局外成長需要刷；白天節奏拖、有等待時間；夜晚難度跳升；建造選擇太淺。
7. **不要把標竿的結果當成可複製的預期。** Thronefall 有開發者自己的 YouTube 觀眾，Dome Keeper 有 jam 驗證與 Raw Fury，Wall World 背後是公司。本專案的預算約新台幣 2–3 萬元、沒有既有觀眾，合理的對照組應該是同類型中沒有發行商、沒有既有社群的作品，而這一組的數據我完全查不到。這是整份筆記最大的缺口。
