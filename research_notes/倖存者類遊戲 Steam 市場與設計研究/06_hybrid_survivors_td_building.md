# 06 倖存者類 × 塔防／建造／守基地 混合型：直接可比作品研究筆記

資料截止：2026-12-08。撰寫對象：整合報告撰寫者、兩位開發者、AI 代理。

## 0. 決策摘要（給報告撰寫者）

資料日期 2026-12-08；數字多為搜尋摘要、快照日期常未知；第三方估計誤差大。詳細來源與限制見第 2、3.5 節。

**(a) 關鍵發現**
1. 最接近原型的是 Monsters are Coming!（Ludogram／Raw Fury，PC 2025-11-20，US$8.99）：官方稱「Tower-Survivor」。【官方】2025-06 — [Game Developer](https://www.gamedeveloper.com/press-release/raw-fury-announces-tower-survivor-monsters-are-coming-rock-road-and-rpg-hack-and-slash-regions-of-ruin-runegate)
2. 該作第三方估計約 11.86 萬套／US$90.6 萬（Raijin，2026-07-22）；VG Insights 估 21.1 萬套／US$140 萬；兩者不一致，無官方數字。【第三方估計】— [Raijin](https://raijin.gg/app/2934220/Monsters_are_Coming)、[SteamPulse](https://steampulse.org/game/2934220)
3. 該作 Steam：全語言約 77%（1,614–1,775 則，2026-01 快照）；較新無日期快照全語言 2,569 則、英文 1,225 則 Very Positive。最高同時在線約 3,470–3,544（2025-11-23）。【第三方／商店頁】— [Steambase](https://steambase.io/apps/2934220)
4. 該作負評集中在重複、開局內容少、解鎖要刷、難度曲線、後期效能，不是混合概念本身；塔防玩家指出沒有 kill box。【媒體／玩家評論】2025-11～2026-04 — [FullCleared](https://fullcleared.com/reviews/monsters-are-coming-rock-road-review/)、[Vaporlens](https://vaporlens.app/app/2934220/monsters_are_coming_rock_road/stats/analysis)
5. 該作正評稱讚塔防融入倖存者的組合與美術。【媒體】— [PC Gamer](https://www.pcgamer.com/games/roguelike/this-brilliantly-strategic-roguelike-challenges-you-to-build-a-whole-city-on-wheels-and-keep-it-one-step-ahead-of-an-unending-horde-of-monsters)
6. 開發者：成長從英雄移到城市；同時管英雄與城市是最大難題。【官方】2026-05-13 — [Steam 新聞](https://store.steampowered.com/news/app/2934220/view/698764742929416235)
7. 採集方式（媒體預覽）：英雄武器打怪同時撿木頭；經驗寶石升級；路上有三個安全區。【媒體】— [GameGrin](https://www.gamegrin.com/previews/monsters-are-coming-rock-and-road-preview)。建造是否暫停、採集是否站定：兩輪都查不到。
8. 「Ludogram 宣布不再更新」第三輪無法重現（見 7 節矛盾 10）；已確認的是 2026-04 與 09 的兩個付費 DLC、2026-06 Endless Road、2026-08-06 Xbox／Game Pass。【官方】— [Xbox Wire](https://news.xbox.com/en-us/2026/08/06/monsters-are-coming-console-launch-update/)
9. Demo 與 Gamescom 2025 綁定而非 Next Fest；Next Fest 願望清單數據查不到。【媒體】— [GamesRadar](https://www.gamesradar.com/games/survival/ever-moving-tower-defense-rogue-lite-monsters-are-coming-rock-and-road-gets-a-new-release-window-and-demo)
10. DRG: Survivor（採礦為核心動作）EA 2024-02-14、US$9.99，首週 50 萬、約一個月 100 萬套、最高同時在線近 57k；批評為刷、平衡、無盡模式效能。【官方／媒體】2024-02～03 — [GameSpot](https://gamespot.com/articles/deep-rock-galactic-spin-off-sells-half-a-million-copies-in-its-first-week/1100-6521307/)
11. BALL x PIT（基地在局外）Overwhelmingly Positive，全語言約 23,600 則；多數評論稱城鎮上癮，AOL 稱城建「extremely clunky」。【媒體／商店頁】日期未知 — [AOL](https://www.aol.com/articles/ball-x-pit-review-003153390.html)
12. Thronefall（晝夜建造、2 人團隊）約 96%／23,271 則（2026-07）；官方稱破 100 萬套（2025-02）；GameDiscoverCo 標題 300k（EA 期間）；批評：短、解鎖要刷。【官方／第三方】— [gamesmarket.global](https://www.gamesmarket.global/indie-hit-thronefall-sells-over-one-million-copies-588b03986d04328e71544cbcb1d1b454/)、[GameDiscoverCo](https://newsletter.gamediscover.co/p/deep-dive-how-thronefall-went-minimal)
13. Achilles: Survivor（局內蓋防禦）Very Positive 約 1,400–1,600 則；Raijin 估 3.71 萬套／US$22.07 萬（2026-07-28）。【第三方估計】— [Raijin](https://raijin.gg/app/2922410/Achilles_Survivor)
14. 2026 新混合型 Sineus Arena Survivors（自發行，2026-06-22）Mostly Positive 758–1,119 則、約 74%；批評未完成、重複、效能。【商店頁／彙整】— [GG.deals](https://gg.deals/game/sineus-arena/)、[Vaporlens](https://vaporlens.app/app/4227400/sineus_arena_survivors)
15. Desperate Place（bullet heaven × 塔防，2025-04-22）Mixed 249 則；塔與資源平衡被批評。Sun Down Survivors（2023）Mixed 約 51%／194 則。Outpost: Infinity Siege Mixed 43.5%／4,179 則。【商店頁／媒體】— [GamePressure](https://www.gamepressure.com/games/desperate-place/z06d51)、[nodal.gg](https://nodal.gg/game/sun-down-survivors-2308360)、[PCGamesN](https://www.pcgamesn.com/outpost-infinity-siege/player-count-mixed-reviews)
16. 失敗／無聲案例：Towercore: Survivors 0–3 則；Lone Tower、Swarmhold（快照）0 則；Pixel Survivors: Defense demo 僅 21 則。【商店頁】— [Steam](https://store.steampowered.com/app/2630210)、[Datahumble](https://datahumble.com/lone-tower-4238180)
17. 低價小作可有高評價：They Are Coming（US$2.99、EA 2023）91%／322 則；Emberward 約 97%／3,095 則、峰值 1,367。【商店頁】— [Steam](https://store.steampowered.com/app/2630080)、[SteamDB](https://steamdb.info/app/2459550/charts)
18. HTMAG（2026-05-19）：Vital Shell 成功在沒有疊加多個類型，只把核心公式改進約 20%；類型對高品質小團隊仍可行，但不再是快速出貨就贏。【數據型分析／片段】— [HTMAG](https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/)
19. 題材：tinyBuild／Hypnohead 2026-09 公布 The Crab Is Walking（巨蟹背上建城的 roguelite 王國建造，2027 playtest）；The Wandering Village 已存在。動作／倖存者類的「巨獸背上」本輪未找到。【媒體】— [Gematsu](https://www.gematsu.com/2026/09/tinybuild-and-hypnohead-announce-roguelite-city-builder-the-crab-is-walking-for-pc)
20. Steam Tower Defense Fest 2026：2026-03-09～03-16；同年 Next Fest 2026-02-23～03-02。2027 日期查不到。【媒體】— [dlcompare](https://www.dlcompare.com/gaming-news/steam-tower-defense-fest-kicks-off-with-major-deals-running-until-march-16-72721)
21. 純倖存者對照：Yet Another Zombie Survivors 官方稱近 100 萬套（2026-08，三平台）、US$14.99。【官方】— [cogconnected](https://cogconnected.com/2026/08/yet-another-zombie-survivors-finally-launches-its-massive-1-0-update/)
22. 【推論】混合型沒有統一的好或壞：把玩法收斂成單一動作者（DRG、Thronefall）表現最好；「倖存者 + 塔防 + 守據點」的新作多為 Mostly Positive 以下。
23. 【推論】判斷：修改（modify），信心中低。需求存在但最近競品僅中小型成功，且負評指向內容量，兩人兼職團隊最缺的正是這個。

**(b) 主要比較表（壓縮）**

| 遊戲 | 團隊／發行 | 日期 | 價格 | 評論數與好評率 | 銷售估計（標示） | 主要抱怨 |
|---|---|---|---|---|---|---|
| Monsters are Coming! | Ludogram／Raw Fury | 2025-11-20 | US$8.99 | 全語言 2,569（英文 1,225），77–81% | 11.86 萬（Raijin 第三方，2026-07） | 重複、內容少、解鎖刷、難度 |
| DRG: Survivor | Funday／Ghost Ship | EA 2024-02 | US$9.99 | 英文 23,837 VP | 100 萬+（官方 2024-03） | 刷、平衡、效能 |
| Thronefall | GrizzlyGames（2 人） | EA 2023-08 | US$7（EA） | 23,271，約 96%（2026-07） | 100 萬+（官方 2025-02） | 短、解鎖刷 |
| Achilles: Survivor | Dark Point | 2025 | 查不到 | 約 1,400–1,600，81–83% | 3.71 萬（Raijin，2026-07） | 查不到 |
| Sineus Arena Survivors | Sineus Games | 2026-06-22 | 約 C$12.99 | 758–1,119，約 74% | 查不到 | 未完成、重複、效能 |
| Desperate Place | 查不到 | 2025-04-22 | 約 US$7 | 249，Mixed | 查不到 | 塔與資源平衡 |
| Sun Down Survivors | 查不到 | 2023-02-24 | 查不到 | 194，約 51% | 查不到 | 查不到 |
| Outpost: Infinity Siege | 見 1 節 | 查不到 | 查不到 | 4,179，43.5% | 查不到 | 查不到 |
| They Are Coming | OnHit | EA 2023-10 | US$2.99 | 322，91% | 查不到 | 查不到 |
| Towercore: Survivors | 查不到 | EA | 查不到 | 0–3 | 查不到 | 無評論 |

**(c) 最重要的 5 項仍未驗證**
1. Monsters are Coming! 建造是否暫停、採集是否需站定、單局長度（兩輪搜尋皆查不到；試玩一小時即可確認）。
2. 該作官方銷量、願望清單與 Next Fest 表現，以及團隊人數、引擎。
3. 「Ludogram 停止內容更新」是否屬實（目前單一來源、未重現）。
4. 2026 新混合型（Sineus 以外）的實際銷量與負評原文；是否有更多 2026 年作品。
5. The Crab Is Walking 的實際玩法與發售時間，以及 GameDiscoverCo 對混合型／Tower Defense 標籤需求的數據。

---

## 0. 先讀這段：本筆記的證據狀態（重要限制）

- **第三輪更新（2026-12-08）：** 本輪另用 32 次 WebSearch，新增 3.5 節（新可比作品、DRG／BALL x PIT 評價、HTMAG、題材檢查）；下文「全部【記憶，未查證】」的說法僅適用於第 3 節各款中未被 3.5 節取代者。
- **（第一、二輪情況）搜尋額度在研究中途用盡。** 本輪所有研究員共用 200 次 WebSearch 上限；我只成功執行 16 次搜尋（15 次集中在最接近的可比作品 *Monsters are Coming! Rock & Road*，1 次是類型總覽），之後 6 次查詢全部被系統拒絕。WebFetch 依規定只試 2 次（news.xbox.com、kekbur.net），兩者皆因網路政策無法解析，之後不再嘗試。
- **結果：只有 *Monsters are Coming!* 一款達到「有來源」的深度。** 其餘所有可比作品（Thronefall、Deep Rock Galactic: Survivor 的採礦、BALL x PIT、Achilles: Survivor、Atomicrops 等）在本筆記中**一律是【記憶，未查證】**，只能當作「待查線索」，不能當作事實引用。凡是沒有 URL 的句子都屬此類。
- 所有數字都只在搜尋摘要中看到（無法開啟原頁），一律標「（搜尋摘要）」。同一數字在不同快照間不一致之處，全部並列於第 7 節。
- 第 8 節附「補查查詢清單」，額度恢復後照單執行即可補齊缺口。
- 標籤：【官方】【第三方估計】（誤差可能很大）【媒體】【論壇/自述】【玩家評論】【推論】【記憶，未查證】。

---

## 0.1 第二輪補查進度存檔（暫存，完成後會併入各節）

第二輪（2026-12-08）已用 17 次 WebSearch，以下為尚未併入正文的新來源（皆為搜尋摘要）：

- *Monsters are Coming!*：VG Insights（經 SteamPulse 轉引）估 21.1 萬套、US$140 萬【第三方估計】— [SteamPulse](https://steampulse.org/game/2934220)；與 Raijin 11.86 萬套／US$90.6 萬不一致。開發期 2.5 年、靈感 *The Inverted World*（Edouard Gaudel）【媒體訪談】— [CGMagazine](https://www.cgmagonline.com/interviews/monsters-are-coming-play-it/)。英雄在城市自動前進時砍木、採石；英雄死了只是在城裡放墓碑再生一個新的，城市倒了才算輸；採石可以修城；途中有三個安全區（短的生存小遊戲、買建築或補血）【媒體】— [PC Gamer](https://www.pcgamer.com/games/roguelike/this-brilliantly-strategic-roguelike-challenges-you-to-build-a-whole-city-on-wheels-and-keep-it-one-step-ahead-of-an-unending-horde-of-monsters)、[playday.one](https://playday.one/2025/11/19/monsters-are-coming-rock-and-road-pc-review/)、[GameGrin preview](https://www.gamegrin.com/previews/monsters-are-coming-rock-and-road-preview)。「The Last Bastion」與「走到盡頭」公告本輪兩次搜尋都找不到（見矛盾）。
- How To Market A Game（2026-05-19）：Vital Shell「沒有犯下想同時當 Dating Sim + Horror + Vampire Survivor + Horse Game 的錯」，只是把核心公式改進 20%；此類型對能做出優秀品質的小團隊仍可行，但已不是快速出貨就能贏的類型 — [HTMAG](https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/)
- Thronefall：官方 2025-02 宣布破 100 萬套；約 19,000 則、96%（2025-02）— [gamesmarket.global](https://www.gamesmarket.global/indie-hit-thronefall-sells-over-one-million-copies-588b03986d04328e71544cbcb1d1b454/)、[AUTOMATON](https://automaton-media.com/articles/newsjp/thronefall-20250204-327272/)
- Achilles: Survivor：Very Positive 1,380–1,462 則；OpenCritic 79 — [Steam](https://store.steampowered.com/app/2922410)、[OpenCritic](https://opencritic.com/game/18965/achilles-survivor/reviews?page=1)
- Sun Down Survivors：2023-02-24、Mixed 171–176 則 — [Steam](https://store.steampowered.com/app/2308360)；Towercore: Survivors：EA、0–3 則 — [Steam](https://store.steampowered.com/app/2630210)；The Ember Guardian：81 則、約 84% — [Vaporlens](https://vaporlens.app/app/3570060/the_ember_guardian)
- Pesticide Not Required：2024-03-18、808–819 則 Very Positive、Raijin 估 2.18 萬套／US$12.06 萬（2026-07-23）— [Raijin](https://raijin.gg/app/2479320/Pesticide_Not_Required)
- Bore Blasters：8BitSkull、2024-03-08、751 則約 81%（2026-06-30）— [Steambase](https://steambase.io/games/bore-blasters/reviews)
- Sons of Valhalla：2024-04-05、Mixed、67%／970 則 — [Notebookcheck](https://www.notebookcheck.net/This-Viking-strategy-game-loved-by-67-of-players-is-now-75-off-on-Steam.1340198.0.html)
- Yet Another Zombie Survivors：1.0 於 2026-08-20；官方稱近 100 萬套（Steam+PS+Xbox）、15,000+ 則 — [cogconnected](https://cogconnected.com/2026/08/yet-another-zombie-survivors-finally-launches-its-massive-1-0-update/)、[gamespress](https://www.gamespress.com/Yet-Another-Zombie-Survivors-Launches-on-Nintendo-Switch-on-October-30)

---

## 1. 可比作品有哪些？（清單、總表、取捨）

### Takeaway
與原型「巨獸背上」最接近、且已查證的可比作品只有一款，而且接近到幾乎是同一個概念：*Monsters are Coming! Rock & Road*（Ludogram／Raw Fury，2025-11-20，後更名 *Monsters are Coming!*）——英雄採集資源、在一座**持續移動的城市**上蓋塔、抵禦怪物群。其餘可比作品的資料本輪無法查證，只能列為線索。

### Cited Findings（已查證，皆為搜尋摘要）

- *Monsters are Coming! Rock & Road* 由 Ludogram 開發、Raw Fury 發行，Raw Fury 官方稱之為「Tower-Survivor」，即塔防 × horde survivor 的混合【官方】（2025-06 新聞稿，搜尋摘要）— [Game Developer 新聞稿](https://www.gamedeveloper.com/press-release/raw-fury-announces-tower-survivor-monsters-are-coming-rock-road-and-rpg-hack-and-slash-regions-of-ruin-runegate)；[Raw Fury 官網](https://rawfury.com/monsters-are-coming-rock-road-announced-at-the-mix/)
- 類型總覽搜尋（2026-12-08 執行）另外浮現幾款較小或尚未上市的「倖存者 × 塔防／守基地」作品，全部**只知名稱與一句描述，沒有任何銷售或評價數字**【媒體／商店頁，搜尋摘要】：
  - *Defence Hell: Desperate Place*：標示為即將推出的 bullet heaven／tower defence 混合，蓋基地並抵禦怪物群 — [indiegames.substack.com](https://indiegames.substack.com/p/defence-hell-desperate-place)
  - *Towerful Defense: A Rogue TD*：單塔 roguelike 塔防，2024-07-29 發售（無英雄，屬鄰近類型）— [Steam](https://store.steampowered.com/app/2453610)
  - *Swarm Fortress*：只出現在統計站清單，無細節 — [games-stats.com](https://games-stats.com/steam/game/swarm-fortress/)
  - *Sineus Arena Survivors*（3D 第三人稱、1–4 人合作、要保護一座 Beacon、可在波次中建造）、*Tower Survivors: Fortress*（把單一塔升級成堡壘的塔防 auto battler）、*Fantasy Survivors*（傳統 bullet heaven）：搜尋摘要有提到，但**摘要沒有標出各自對應哪一個 Steam 連結**（結果清單含 [app/4442610](https://store.steampowered.com/app/4442610/)、[app/4785570](https://store.steampowered.com/app/4785570)、[app/5197160](https://store.steampowered.com/app/5197160/)、[app/4844470](https://store.steampowered.com/app/4844470)、[app/5237740](https://store.steampowered.com/app/5237740)，對應關係未知）
  - *Horde Hunters*：bullet heaven roguelite，有同伴但沒有基地建造（不相關）— [Steam demo 頁](https://store.steampowered.com/app/2194150/)
- 媒體把 *Monsters are Coming!* 當作這個混合型的代表作：Inverse 稱其把自動戰鬥與塔防機制混合，多了一層令人滿意的策略【媒體】（搜尋摘要，文章日期未知）— [Inverse](https://www.inverse.com/gaming/monsters-are-coming-tower-defense-survival)

### 總表（主比較表）

「查證」欄：✔ = 本輪有搜尋來源；✘ = 整列皆為【記憶，未查證】（日期與評價等級只是印象，銷售與評價數字一律不填）。

| 作品 | 開發／發行 | 發售 | 定價 | Steam 評價 | 銷售訊號 | 混合方式（一句話） | 查證 |
|---|---|---|---|---|---|---|---|
| **Monsters are Coming! (Rock & Road)** | Ludogram／Raw Fury | 2025-11-20（PC）；2026-08-06（Xbox，Game Pass 首日） | US$8.99／€8.99 | 全語言約 77%（1,614–1,775 則，「大多好評」）；英文約 81–82%（1,031–1,394 則，「極度好評」） | 【第三方估計】Raijin：約 11.86 萬套、毛收入約 US$90.6 萬（截至 2026-07-22）；最高同時在線約 3,470–3,540 | 英雄在地面採集與自動戰鬥，城市持續前進，建築與塔裝在城市上，城市被毀即敗，目標是抵達 Ark | ✔（詳見第 2 節） |
| Thronefall | GrizzlyGames（2 人）／自發行 | EA 2023-08；1.0 2024-10 | 查不到 | 「壓倒性好評」等級（確切數字查不到） | 開發者曾提及百萬套等級（未查證） | 騎馬的國王會自動攻擊；白天在固定地基花金幣蓋／升級，晚上守波次 | ✘ |
| Deep Rock Galactic: Survivor（只看採礦） | Funday Games／Ghost Ship Publishing | EA 2024-02；1.0 2025-09 | 查不到 | 「極度好評」等級 | 官方曾公布百萬套等級（未查證） | 邊走邊挖岩壁取得礦物，礦物換局內／局外升級；地形可當掩體與通道 | ✘（另有研究員負責） |
| BALL x PIT（只看基地） | Kenny Sun 等／Devolver Digital | 2025-10 | 查不到 | 查不到 | 官方曾公布首週數十萬套（未查證） | 基地建造完全在局與局之間；建築解鎖角色與加成，另有「收成」小玩法 | ✘（另有研究員負責） |
| Achilles: Survivor | Dark Point Games | EA 2025 年初 | 查不到 | 查不到 | 查不到 | bullet heaven 關卡內有固定建造點，用局內資源蓋塔／祭壇等建築 | ✘ |
| Atomicrops | Bird Bath Games／Raw Fury | 2019–2020 | 查不到 | 查不到 | 查不到 | 雙搖桿射擊 × 農場；白天探索與耕種，晚上守農田 | ✘ |
| Lumencraft | 2Dynamic Games／Star Drifters | 1.0 2023 | 查不到 | 查不到 | 查不到 | 俯視角挖礦 × 基地建造 × 波次防守；Godot 製作 | ✘ |
| Dome Keeper／Wall World | Bippinbits／Raw Fury；Alawar | 2022；2023 | — | — | — | 採礦 ↔ 回基地防守的來回循環 | ✘（另有研究員深入） |
| Cult of the Lamb | Massive Monster／Devolver | 2022-08 | 查不到 | 查不到 | 官方曾公布首週百萬玩家（未查證） | 動作 roguelite 出征 ↔ 回營地經營；基地不在戰鬥現場 | ✘ |
| Endless Dungeon | Amplitude／SEGA | 2023-10 | 查不到 | 查不到 | 印象中商業表現不如預期（未查證） | 英雄雙搖桿射擊 × 砲塔，護送會移動的水晶機器人 | ✘ |
| Outpost: Infinity Siege | Team Ranger／Lightning Games | 2024-03 | 查不到 | 印象中為「褒貶不一」 | 查不到 | FPS × 塔防 × 可移動的前哨基地 | ✘ |
| The Riftbreaker | EXOR Studios | 2021-10 | 查不到 | 印象中為「極度好評」 | 查不到 | 機甲英雄 × 基地建造 × 資源 × 波次塔防（規模遠大於本專案） | ✘ |
| Dream Engines: Nomad Cities | Suncrash | EA 2021 | 查不到 | 查不到 | 查不到 | 會起飛遷移的城市 × 機甲英雄 × 塔防 | ✘ |
| Heretic's Fork／Emberward／Rogue Tower／Tower Dominion／Nordhold／9 Kings／The King is Watching | 各自不同 | 2022–2025 | — | — | — | roguelike 塔防／王國建造，**沒有可操作的英雄**；只能佐證「roguelike 塔防」需求 | ✘ |

### Inferences【推論】

- 依我記憶中的玩法，下列線索**不屬於**本題（沒有塔、基地、採集或晝夜防守），建議整合報告直接略過：Whisker Squadron: Survivor（軌道射擊）、Nova Drift（太空街機射擊）、Minishoot' Adventures（雙搖桿冒險）、Boneraiser Minions（召喚流倖存者）、Nomad Survival、Survivors of the Dawn、Scarlet Tower（有晝夜但只是敵人變強）、Dwarves: Glory, Death and Loot（auto battler）、Tower Escape（反向塔防）、Sea of Survivors、Yet Another Zombie Survivors（小隊制，無建造）。以上判斷全部是【記憶，未查證】。
- 「英雄 + 自動攻擊 + 親手蓋塔 + 基地會移動 + 採集資源」五項全中的，已查證者只有 *Monsters are Coming!* 一款。

### Gaps

- 除 *Monsters are Coming!* 外，所有作品的開發者人數、引擎、定價、評價數、銷售估計、最高同時在線、demo／Next Fest 歷史：**查不到**（未能搜尋）。
- Steam 標籤組合（Bullet Heaven + Tower Defense／Base Building）的系統性清單：**查不到**。
- 2026 年新上市的同類作品數量與表現：只有上列幾個名稱，**表現查不到**。

---

## 2. Monsters are Coming! Rock & Road 深入（最接近的可比作品）

### Takeaway
這款作品證明「移動城市 × 倖存者 × 塔防」有需求，但規模是「中小型成功」而非爆紅：最高同時在線約 3,500 人、第三方估計上市 8 個月約 12 萬套，評價落在 77–82%。它有知名發行商全程行銷、上市後更新了約 12.5 個月並賣了兩個付費 DLC，然後宣布停止定期內容更新。負評集中在重複、內容量、解鎖要刷、難度曲線，而不是混合型本身。

### Cited Findings

**2.1 基本資料**

- 開發：Ludogram；發行：Raw Fury【官方】（搜尋摘要）— [Game Developer 新聞稿](https://www.gamedeveloper.com/press-release/raw-fury-announces-tower-survivor-monsters-are-coming-rock-road-and-rpg-hack-and-slash-regions-of-ruin-runegate)
- 2025-06 在 The MIX Summer Game Showcase 公布，同時開放願望清單與封閉測試報名【官方／媒體】（搜尋摘要）— [Raw Fury](https://rawfury.com/monsters-are-coming-rock-road-announced-at-the-mix/)；[OpenCritic 新聞](https://opencritic.com/news/17265/raw-fury-reveals-two-new-games-trailers-for-craftlings-esoteric-ebb-at-the-mix-summer-game-showcase)
- 2025-08 Gamescom 期間（Future Games Show）釋出免費 Steam demo，並公布新的發售時間【媒體】（搜尋摘要）— [GameGrin](https://www.gamegrin.com/news/future-games-show-gc-2025-monsters-are-coming-rock-and-road)；[GamesRadar（標示 Presented by Raw Fury）](https://www.gamesradar.com/games/survival/ever-moving-tower-defense-rogue-lite-monsters-are-coming-rock-and-road-gets-a-new-release-window-and-demo)
- 曾參加 Steam Next Fest（Raw Fury 旗下多款一起宣傳）；**是哪一屆，摘要沒有講清楚**【媒體】（搜尋摘要）— [GameGrin](https://www.gamegrin.com/news/feel-the-fury-in-steam-next-fest-with-upcoming-raw-fury-titles/)
- PC 版 2025-11-20 發售，定價 €8.99【媒體】（搜尋摘要）— [gamesmarket.global](https://www.gamesmarket.global/monsters-are-coming-rock-road/)；媒體評測日期為 2025-11-19 與 2025-11-20，可互相印證 — [Finger Guns](https://fingerguns.net/reviews/2025/11/19/monsters-are-coming-rock-road-review-pc-whats-that-coming-over-the-hill/)、[TheSixthAxis](https://www.thesixthaxis.com/2025/11/20/monsters-are-coming-rock-and-road-review/)
- Steam 定價 US$8.99；出現過 10%、25%、40% 折扣（40% 時為 US$5.39）【第三方／商店頁】（搜尋摘要，各快照日期未知）— [Steambase](https://steambase.io/games/monsters-are-coming-rock-road/steam-charts)；[Steam 商店頁](https://store.steampowered.com/app/2934220/Monsters_are_Coming/)
- Xbox Series X|S 版 2026-08-06 發售，且是 Game Pass 首日作品【官方／媒體】（搜尋摘要）— [Game Developer 新聞稿](https://www.gamedeveloper.com/press-release/raw-fury-s-monsters-are-coming-now-available-to-play-on-xbox-series-x-s)；[Xbox Wire](https://news.xbox.com/en-us/2026/08/06/monsters-are-coming-console-launch-update/)；[TrueAchievements](https://www.trueachievements.com/news/monsters-are-coming-roadmap-2026)
- 也在 GOG 上架【商店頁】— [GOG](https://www.gog.com/en/game/monsters_are_coming_rock_road?page=2)
- 遊戲後來在 Steam 上的名稱變成 *Monsters are Coming!*（去掉 Rock & Road）；改名日期查不到【商店頁】— [Steam 社群](https://steamcommunity.com/app/2934220)
- 團隊人數、引擎、開發時間：**查不到**。CGMagazine 的訪談有問到開發多久，但摘要沒有答案 — [CGMagazine 訪談](https://www.cgmagonline.com/interviews/monsters-are-coming-play-it/)

**2.2 兩種類型如何結合**

- 商店頁定位：Tower-Survivor rogue-lite，保護一座城市不被怪物群摧毀，目標是抵達 Ark【官方】（搜尋摘要）— [Steam 商店頁](https://store.steampowered.com/app/2934220/Monsters_are_Coming/)
- 堡壘「持續移動」；玩家同時養成自己的角色與一座移動堡壘【媒體】（搜尋摘要）— [GameGrin](https://www.gamegrin.com/news/feel-the-fury-in-steam-next-fest-with-upcoming-raw-fury-titles/)
- PC Gamer 的標題把它形容為「在輪子上蓋一整座城市，並讓它一直領先無盡怪物群一步」；文中指出把城市擴到最大寬度可以讓塔涵蓋更大範圍，但城市也變成更大的目標【媒體】（搜尋摘要，日期未知）— [PC Gamer](https://www.pcgamer.com/games/roguelike/this-brilliantly-strategic-roguelike-challenges-you-to-build-a-whole-city-on-wheels-and-keep-it-one-step-ahead-of-an-unending-horde-of-monsters)
- 局外貨幣投在「全城市」的加成上，而不是角色屬性【媒體】（搜尋摘要）— [finalboss.io](https://finalboss.io/monsters-are-coming-rock-and-road-a-rolling)
- 內容單位是：英雄、Townhall（城鎮中心變體）、武器、建築、遺物（Relics）、挑戰、生態區（biome）【官方】（搜尋摘要，見 DLC 與更新說明）— [Power Corrupts DLC](https://store.steampowered.com/app/4407410/Monsters_are_Coming_Power_Corrupts/)；[Madness Builds DLC](https://store.steampowered.com/app/5101150/Monsters_Are_Coming_Madness_Builds/)
- 【記憶，未查證】細節：英雄靠近樹木與岩石會自動採集木、石、金；資源讓城市升級，升級時三選一拿新建築並放到城市的格子上；城市沿著道路自動往上走；單局約 20 分鐘。以上我無法在本輪查證，尤其「建造時是否暫停」「採集是否需要停下」兩點對本專案很關鍵，務必補查。

**2.3 銷售與玩家數**

- 【第三方估計，誤差可能很大】Raijin（資料截至 2026-07-22）：Steam 約 11.86 萬套、毛收入約 US$90.62 萬（該站自評信心「中」）；估計願望清單 151,698（搜尋摘要；不清楚是上市時還是當下的數字）— [Raijin](https://raijin.gg/app/2934220/Monsters_are_Coming)
- 【第三方估計】Datahumble：平均遊玩時間 6.4 小時；銷量與營收欄位是空的（搜尋摘要，日期未知）— [Datahumble](https://datahumble.com/monsters-are-coming-rock-road-2934220)
- 最高同時在線，各站數字不同（搜尋摘要）：3,468 — [SteamCharts](https://steamcharts.com/app/2934220)；3,511 — [tracker.gg](https://tracker.gg/population/steam/2934220)；3,544 — [STMstat](https://stmstat.com/app/2934220)；3,544，發生在 2025-11-23 — [Steambase](https://steambase.io/apps/2934220)；2,879（截至 2026-07-22）— [Raijin](https://raijin.gg/app/2934220/Monsters_are_Coming)
- 尾端在線：2026-06-29 為 126 人 — [Steambase](https://steambase.io/apps/2934220)；另有 179 人、360 人兩個日期不明的快照 — [SteamCharts](https://steamcharts.com/app/2934220)、[Steambase](https://steambase.io/games/monsters-are-coming-rock-road/steam-charts)
- 官方銷售數字、官方願望清單數、demo 遊玩人數：**查不到**（搜尋結果明確表示沒有找到 Ludogram 或 Raw Fury 的官方銷量）。

**2.4 評價軌跡**

- demo：93% 好評（243 則，「極度好評」）；較早快照為 69 則【商店頁】（搜尋摘要，日期未知）— [Steam demo 頁](https://store.steampowered.com/app/3814210)
- 正式版，英文評價：82%（1,031 則）→ 81%（1,336／1,338 則）→ 81%（1,394 則），皆為「極度好評」【商店頁】（搜尋摘要，各快照日期未知）— [Steam 商店頁](https://store.steampowered.com/app/2934220/Monsters_are_Coming_Rock__Road/)
- 正式版，全語言評價：77%（1,614 則）、77%（1,692 則），皆為「大多好評」【商店頁】（搜尋摘要，日期未知）— [Steam 商店頁](https://store.steampowered.com/app/2934220/Monsters_are_Coming_Rock___Road/)
- Steambase：共 1,775 則、Player Score 79／100、「大多好評」；搜尋摘要稱此快照為 2026-01【第三方】— [Steambase](https://steambase.io/games/monsters-are-coming-rock-road/steam-charts)
- 近 30 天評價在不同快照間擺動：84%（411 則，應為上市初期）、87%（54 則）、73%（72 則）、72%（62 則）【商店頁】（搜尋摘要，日期未知）— [Steam 商店頁](https://store.steampowered.com/app/2934220/Monsters_are_Coming/)
- 媒體分數：Metacritic 79（8 家）；OpenCritic Top Critic 平均 84（12 家）、83% 推薦【媒體彙整】（搜尋摘要）— [Metacritic](https://www.metacritic.com/game/monsters-are-coming-rock-and-road/critic-reviews/)；[OpenCritic](https://opencritic.com/game/19705/monsters-are-coming-rock-and-road)

**2.5 負評與批評的主題**

- 重複：一位評論者說它輕巧、適合短時間玩，但「太常重複自己」；另一位說環境重複，且有刷資源的瓶頸【媒體】（搜尋摘要）— [OpenCritic 評論彙整](https://opencritic.com/game/19705/monsters-are-coming-rock-and-road/reviews)；[Metacritic](https://www.metacritic.com/game/monsters-are-coming-rock-and-road/critic-reviews/)
- 開局內容少：一開始能找到的武器與塔很少，同樣的選項一直出現；怪物種類不夠多【媒體】（搜尋摘要）— [Metacritic 評論彙整](https://www.metacritic.com/game/monsters-are-coming-rock-and-road/critic-reviews/)
- 塔防深度不足：FullCleared 指出塔防的核心元素「kill box（殺戮區）」在這款遊戲裡完全不存在【媒體】（搜尋摘要）— [FullCleared](https://fullcleared.com/reviews/monsters-are-coming-rock-road-review/)
- 局外進度設計：FullCleared 認為設計缺陷出在 meta progression——部分解鎖條件很特定，受隨機性影響難以達成，一直重骰卻拿不到需要的選項令人挫折；2025-11-27 的 1.0.10.0 更新加入 pick 與 banish 後有改善【媒體】（搜尋摘要）— [FullCleared](https://fullcleared.com/reviews/monsters-are-coming-rock-road-review/)。CGMagazine 也提到解鎖目標彼此差異很大 — [CGMagazine 評測](https://www.cgmagonline.com/review/game/monsters-are-coming-rock-road)
- 難度曲線與刷關：一則中文的「不推薦」Steam 評論說，普通難度打完四個大關卡就結束，之後難度跳得很陡；要反覆刷基本關卡，挑戰解鎖很繁瑣，玩久了乏味【玩家評論】（搜尋摘要）— [Steam 使用者評論](https://steamcommunity.com/profiles/76561197964535481/recommended/2934220)
- 玩家評論彙整站 Vaporlens（更新於 2026-04-18；樣本數未說明，屬二手彙整）：缺點是音樂與玩法重複、內容與變化不足、難度與平衡問題；另有高回合數掉幀與卡頓，以及部分玩家稱付費 DLC 是「cash grab」【第三方彙整／玩家評論】（搜尋摘要）— [Vaporlens](https://vaporlens.app/app/2934220/monsters_are_coming_rock_road/stats/analysis)
- **沒有找到**的抱怨類型：退款、太簡單、「建造打斷節奏」、「英雄太強導致塔沒用」。這只代表搜尋摘要中沒出現，不代表不存在（我沒有辦法直接讀 Steam 評論頁）。

**2.6 正評稱讚什麼**

- Vaporlens 彙整的優點：玩法好玩、把塔防融入這個類型的獨特組合、美術與音效【第三方彙整／玩家評論】（更新於 2026-04-18，搜尋摘要）— [Vaporlens](https://vaporlens.app/app/2934220/monsters_are_coming_rock_road/stats/analysis)
- 媒體把混合本身當賣點：PC Gamer 用「brilliantly strategic」形容 — [PC Gamer](https://www.pcgamer.com/games/roguelike/this-brilliantly-strategic-roguelike-challenges-you-to-build-a-whole-city-on-wheels-and-keep-it-one-step-ahead-of-an-unending-horde-of-monsters)；Green Man Gaming 部落格標題稱其為倖存者類型的「excellent twist」— [GMG](https://www.greenmangaming.com/blog/monsters-are-coming-rock-road-review-excellent-twist-on-survivors-genre/)；Inverse 稱塔防機制加了一層令人滿意的策略 — [Inverse](https://www.inverse.com/gaming/monsters-are-coming-tower-defense-survival)【媒體】（搜尋摘要）
- 也有保留意見的標題：「A Promising Idea」（2025-12-03）【媒體】— [Movies Games and Tech](https://moviesgamesandtech.com/2025/12/03/review-monsters-are-coming-rock-and-road/)

**2.7 開發者對設計的說法**

- Game Director Edouard Gaudel（Steam 官方訪談，貼文日期 2026-05-13）：團隊很早就想做「一座移動中的城市在逃離某種東西」的遊戲，倖存者類遊戲興起後這個點子才「突然全部對上」【官方】（搜尋摘要）— [Steam 新聞](https://store.steampowered.com/news/app/2934220/view/698764742929416235)
- 同一訪談：最大的挑戰是把 survivor、tower defense、city builder 三種類型融合；玩家必須同時管理英雄與城市【官方】（搜尋摘要）— [Steam 新聞](https://store.steampowered.com/news/app/2934220/view/698764742929416235)
- 同一訪談：第一版原型是可以朝任何方向移動的城市，但城市看起來太小，沒有「蓋城市」的感覺；後來改成更寬、更延展的城市配置，並加入一個走在城市前方、幫助城市前進的工人【官方】（搜尋摘要）— [Steam 新聞](https://store.steampowered.com/news/app/2934220/view/698764742929416235)
- Production Director Adrian Narcisi（Gamescom 2025 訪談）：成長進度從玩家角色身上移到城市上；概念的根源是文學而不是其他遊戲【媒體訪談】（搜尋摘要）— [Kekbur](https://kekbur.net/interviews/monsters-are-coming-gamescom-2025/)
- 另一則訪談把靈感歸於 Christopher Priest 的小說 *The Inverted World*（一座必須永遠移動的城市）【媒體訪談】（搜尋摘要未標明是哪一篇，可能是以下任一）— [CGMagazine 訪談](https://www.cgmagonline.com/interviews/monsters-are-coming-play-it/)；[Kekbur](https://kekbur.net/interviews/monsters-are-coming-gamescom-2025/)

**2.8 上市後更新、DLC 與結束**

- 2025-11-27（上市一週）：1.0.10.0 加入 pick 與 banish【媒體】（搜尋摘要）— [FullCleared](https://fullcleared.com/reviews/monsters-are-coming-rock-road-review/)
- 2025 年底：一則更新說明提到假期將至，團隊接下來幾週要休息【官方】（搜尋摘要）— [Steam 社群](https://steamcommunity.com/app/2934220/?curator_clanid=4777282)
- 「Districts and Streets」更新（日期查不到）【官方】— [Steam 活動頁](https://steamcommunity.com/app/2934220/eventcomments/806845127027011851/)
- 2026-04-22：付費 DLC *Power Corrupts*（新生態區、2 個 Townhall、1 位英雄、10 種新怪物；評價 93%，僅 16 則）【官方／商店頁】（搜尋摘要）— [Steam](https://store.steampowered.com/app/4407410/Monsters_are_Coming_Power_Corrupts/)
- 2026-06-02：Endless Road 更新——抵達 Ark 後可結束或進入無盡模式，城市在 Ark 之間前進（每兩段一個 Ark），每個 Ark 給新資源 Gears；同時加入排行榜【官方】（搜尋摘要）— [Raw Fury](https://rawfury.com/monsters-are-coming-endless-road-update/)；[Steam 公告](https://steamcommunity.com/games/2934220/announcements/detail/662734677473232608)
- 2026-06-23：1.4.17.0——無盡模式自 Ark 4 起怪物血量成長更快；城市單次受擊傷害上限設為最大生命的 40%【第三方轉載官方更新說明】（搜尋摘要）— [changelog.gg](https://changelog.gg/games/monsters-are-coming-2934220/updates/2026-06-23-patch-1-4-17-0-a50d61fad7056d91)
- 2026 路線圖：秋冬加入新怪物、遺物、英雄、Townhall、元素效果與萬聖節生態區【媒體】（搜尋摘要）— [jeu.video](https://jeu.video/en/article/monsters-are-coming-xbox-release-date-endless-roadmap)；[TrueAchievements](https://www.trueachievements.com/news/monsters-are-coming-roadmap-2026)
- 2026-09-08：付費 DLC *Madness Builds*（新生態區、3 個 Townhall、新英雄、武器、建築）【官方／商店頁】（搜尋摘要）— [Steam](https://store.steampowered.com/app/5101150/Monsters_Are_Coming_Madness_Builds/)
- 2026-10：Pumpkin Panic 更新（2026-10-12 有 hotfix 1.7.13.0）【官方／第三方】（搜尋摘要）— [Steam 新聞](https://store.steampowered.com/news/app/2934220/view/695399726270385378)；[SteamPeaks](https://steampeaks.com/app/2934220/monsters-are-coming/patches)
- 2026 年秋（搜尋結果標示約 43 天前，推算約 10 月下旬）：Ludogram 公告遊戲「走到這條路的盡頭」，之後不再推出定期內容更新，但會繼續維護與修正；還剩一次內容更新；團隊要去探索新方向【官方】（搜尋摘要，確切日期未確認）— [Steam 社群](https://steamcommunity.com/app/2934220)
- 12-03（推定為 2026 年）：最終內容更新「The Last Bastion」——新 Townhall、新英雄、新遺物與挑戰【官方】（搜尋摘要）— [Steam 社群](https://steamcommunity.com/app/2934220)

### Inferences【推論】

- **非英文玩家的評價明顯較低。** 用兩組快照反推：英文 1,394 則 × 81% ≈ 1,129 則好評；全語言 1,692 則 × 77% ≈ 1,303 則好評；相減得非英文約 298 則、好評約 174 則，約 58%。用另一組（1,336 則／1,614 則）算也是約 58%。前提是兩個快照日期接近，這點無法確認，所以只能當方向性訊號。搜尋中唯一看到的中文評論正好是負評（難度跳升、刷關）。對以繁中／簡中玩家為近端市場的台灣團隊，這值得補查：非英文負評到底是哪些語言、抱怨什麼。
- **銷量估計的合理範圍。** 若用業界常用的「評論數 × 20–60」粗估法（此倍率本身是【記憶，未查證】），1,692–1,775 則評論對應約 3.4 萬–10.7 萬套；Raijin 的 11.86 萬套落在上緣之外一點，但它的日期（2026-07）比評論快照晚，期間評論數應該更多。合理的說法是「上市 8 個月大約數萬到十餘萬套」。
- **毛收入不等於團隊收入。** US$90.6 萬是折扣前後混合的毛額估計；扣掉 Steam 抽成、稅、退款，再扣發行商分成後，開發者實拿會低很多（比例查不到）。
- **發行商的作用很大，但無法量化。** 可查證的曝光全部來自 Raw Fury 的管道：MIX 發表、Gamescom 的 Future Games Show、GamesRadar 的贊助文章、Next Fest 聯合宣傳、12 家以上媒體評測、Xbox 與 Game Pass 首日、GOG。一款 US$9 的倖存者類作品能拿到 PC Gamer 專文與 12 家 OpenCritic 評測，很可能不是自發行的兩人團隊能複製的。
- **「上市約 12.5 個月後停止內容更新」可以有兩種解讀。** 正面：它撐得起一年更新、兩個 DLC、一次主機移植，代表有穩定收入。保留：尾端同時在線只有 100–400 人，工作室選擇轉向新專案，代表它不是值得長期營運的大作。兩種解讀都與「中小型成功」一致。
- **負評幾乎都指向內容量與進度設計，不是混合概念本身。** 這對概念是好消息，對一個每週只有 15–20 人時的團隊是壞消息：混合型要同時做兩套內容（武器與建築），而連有發行商的工作室都被嫌內容少。

### Gaps

- 官方銷量、官方願望清單、demo 與 Next Fest 的實際數據、參加的是哪一屆 Next Fest：查不到。
- 團隊人數、引擎、開發時間、Raw Fury 的合約條件：查不到。
- 「建造時是否暫停」「採集是否要停下」「單局長度」：只有記憶，未查證。
- Reddit（r/survivorslikes、r/roguelites）討論串：搜尋引擎完全沒回傳相關結果，查不到。
- 2026-12 當下的評論總數與近期好評率：查不到（最新的可定日期快照是 2026-01 的 1,775 則）。
- Xbox Wire 的〈The Road Since Launch〉（2026-04-22）應該有開發者對玩家回饋的第一手整理，但無法開啟 — [Xbox Wire](https://news.xbox.com/en-us/2026/04/22/monsters-are-coming-post-launch-updates/)

---

## 3. 其他可比作品（全部【記憶，未查證】，僅供補查時定向）

### Takeaway
這一節沒有任何已查證的事實。它記錄的是我記憶中各作品「怎麼混合」以及「印象中玩家抱怨什麼」，用來告訴補查的人該查什麼；整合報告不應把這一節的內容寫成事實。

### Cited Findings
- 無（本節沒有可附來源的發現）。

### Inferences（依記憶整理，逐款）

**最值得補查的五款（與原型的結構最像）**

1. **Thronefall**【記憶，未查證】：兩人團隊 GrizzlyGames（Jonas Tyroller、Paul Schnepf）自發行。國王騎馬移動、靠近敵人自動攻擊；白天在地圖上**固定的地基**花金幣蓋與升級，**玩家自己按鍵開始夜晚**，晚上守波次，城堡中心被毀即敗。單關約 10–20 分鐘。印象中評價為「壓倒性好評」等級，開發者提過百萬套等級的銷量。它不是倖存者類（沒有升級三選一、沒有經驗寶石），但它是「兩人團隊 + 英雄自動攻擊 + 晝夜建造防守」最成功的例子，對本專案的參考價值可能比任何倖存者類都高。印象中的批評是內容量少、流程短。
2. **Deep Rock Galactic: Survivor（只看採礦）**【記憶，未查證】：採礦不需要停下來，角色往岩壁走就會挖；挖礦速度是可升級的屬性；礦物用於局內商店與局外升級；地形本身是戰術工具（挖通道、把蟲群卡在窄道）。採集與戰鬥在同一個動作裡完成，沒有另外的「採集階段」。
3. **Achilles: Survivor**【記憶，未查證】：bullet heaven 關卡內有建造點，花局內資源蓋攻擊塔、治療或增益建築。印象中建築是輔助，核心仍是英雄戰鬥。評價與銷量查不到。
4. **Atomicrops**【記憶，未查證】：Raw Fury 發行。白天離開農場探索、打怪拿種子與道具，晚上回農場守作物；耕種與射擊同時進行。印象中的批評是同時顧田與閃子彈的負擔很重、上手難。
5. **Lumencraft**【記憶，未查證】：Godot 製作。俯視角挖隧道採資源，在基地周圍蓋砲塔與牆，定時有波次來襲。印象中評價不錯但銷量不大。它是「Godot + 採集 + 蓋塔 + 守基地」在技術上的先例。

**基地在局外的混合（結構不同，但常被拿來類比）**

- **BALL x PIT**【記憶，未查證】：基地建造完全在局與局之間，建築解鎖角色與數值；另有把角色彈來彈去收成資源的小玩法。印象中有部分玩家嫌收成與擺放繁瑣、偏刷。
- **Cult of the Lamb**【記憶，未查證】：出征與營地經營交替。常見批評是兩半各自都比專門的遊戲淺，營地雜務會打斷戰鬥節奏。但它是混合型的大成功案例。

**英雄 × 砲塔 × 會移動的基地（規模較大、評價較差的反例候選）**

- **Endless Dungeon**【記憶，未查證】：護送會移動的水晶機器人，途中蓋砲塔。印象中評價普通、商業表現不如發行商預期；批評包括重複、策略性不如前作。
- **Outpost: Infinity Siege**【記憶，未查證】：FPS × 塔防 × 移動基地。印象中評價為褒貶不一，批評集中在 bug、效能、系統太雜與說明不清。
- **Dream Engines: Nomad Cities**【記憶，未查證】：城市必須定期起飛遷移。印象中是小眾作品，被迫搬家與重蓋是常見抱怨。
- **The Riftbreaker**【記憶，未查證】：機甲英雄 + 基地 + 資源 + 波次，印象中是成功作品，但製作規模遠超本專案。

**採礦 × 守基地**

- **Dome Keeper、Wall World**：另有研究員深入，此處只註記存在。Dome Keeper 是 Godot 製作、Raw Fury 發行【記憶，未查證】。
- **Bore Blasters、Swarm Grinder、Drill Core**【記憶，未查證】：都有「挖／磨地形取得資源」的元素，細節與表現查不到。

**沒有英雄的 roguelike 塔防／王國建造（只能佐證鄰近需求）**

- Rogue Tower、Emberward、Heretic's Fork、Tower Dominion、Nordhold、9 Kings、The King is Watching【記憶，未查證】：2022–2025 年間陸續有作品表現不錯，印象中 2025 年有一波「roguelike 王國建造 + 波次防守」的小熱潮。它們沒有可操作的英雄，所以不能直接推論到本專案。

**其他**

- Pesticide Not Required（農場 × 倖存者）、Sons of Valhalla（橫向卷軸英雄 + 基地，印象中評價褒貶不一、被嫌重複與刷）、Yet Another Zombie Defense HD（白天買砲塔與路障、晚上守屍潮的老作品）【記憶，未查證】。

### Gaps
- 本節每一款的開發者人數、引擎、日期、定價、評價數與好評率、銷售估計、最高同時在線、demo 歷史、負評與正評主題：**全部查不到**（未能搜尋）。

---

## 3.5 第三輪補查（2026-12-08，本輪 32 次搜尋）：新增可比作品與評價數據

說明：以下數字皆只見於搜尋摘要（「（搜尋摘要）」），快照日期多半未知，已逐項註明。「混合度」= 是否同時有 英雄自動戰鬥 + 建造/塔 + 守基地。

### 3.5.1 比較表（含失敗案例）

| 作品 | 團隊／發行 | 發售／價格 | 評價（日期） | 銷售訊號 | 主要負評／問題 | 混合度 | 來源 |
|---|---|---|---|---|---|---|---|
| Deep Rock Galactic: Survivor | Funday Games／Ghost Ship | EA 2024-02-14；US$9.99 | 英文 Very Positive 23,837 則；近期 Mostly Positive 2,875 則（日期未知）；OpenCritic 85 | 【官方／媒體】首週 50 萬、約一個月 100 萬套；最高同時在線近 57k | 刷（grind）、後期平衡與難度尖峰、無盡模式效能；僅單人 | 採礦=核心動作，非塔防 | [GameSpot](https://gamespot.com/articles/deep-rock-galactic-spin-off-sells-half-a-million-copies-in-its-first-week/1100-6521307/)、[Game World Observer](https://gameworldobserver.com/2024/02/22/deep-rock-galactic-survivor-sales-500k-copies-first-week)、[Game8/Twinfinite/Vaporlens 經搜尋彙整](https://vaporlens.app/app/2321470/deep_rock_galactic_survivor) |
| BALL x PIT | 見第1節 | 2025-10 | 全語言 23,592／英文 14,768，Overwhelmingly Positive（日期未知） | 官方銷量查不到 | 基地部分：AOL 評為「extremely clunky」（升級要彈球撞建築、重排城鎮）；PC Gamer 說對佈局幾乎無壓力；GameGrin/Push Square/Nintendo Life 稱城鎮同樣上癮 | 基地在局外 | [Steam](https://store.steampowered.com/app/2062430/BALL_x_PIT/)、[AOL](https://www.aol.com/articles/ball-x-pit-review-003153390.html)、[GameGrin](https://www.gamegrin.com/reviews/ball-x-pit-review) |
| Thronefall | GrizzlyGames／自發行 | EA 2023-08，US$7 | 23,271 則、約 96%（Steambase，2026-07） | 【第三方】GameDiscoverCo 標題「300k sales」（EA 期間）；官方 2025-02 稱破 100 萬（見 0.1）；VaporLens 模型估 205 萬（差異大） | 短（約 5 小時／核心幾小時）、解鎖要刷、修飾詞重玩價值有爭議 | 晝夜建造守，非倖存者 | [GameDiscoverCo](https://newsletter.gamediscover.co/p/deep-dive-how-thronefall-went-minimal)、[Steambase](https://steambase.io/games/thronefall/reviews)、[Vaporlens](https://vaporlens.app/app/2239150/thronefall/stats/details) |
| Achilles: Survivor | Dark Point Games | 1.0 後；價格查不到 | Very Positive，1,378–1,602 則、81–83%（日期不一） | 【第三方】Raijin 約 3.71 萬套、毛收入約 US$22.07 萬（2026-07-28，信心「中」）；官方查不到 | 建築玩法細節查不到 | 局內蓋防禦建築（商店頁：build deadly defenses） | [Raijin](https://raijin.gg/app/2922410/Achilles_Survivor)、[Steam](https://store.steampowered.com/app/2922410) |
| Sineus Arena Survivors | Sineus Games（自發行） | 2026-06-22；約 C$12.99（GG.deals） | Mostly Positive，758–1,119 則；GG.deals 854 則 74% | 查不到 | 像未完成、重複、效能（GPU 佔用高、崩潰）、被稱 Megabonk 複製品（Vaporlens 彙整，樣本小）；配音獲好評 | 3D 倖存者 + 塔防 + 守據點 + 1–4 人合作 | [GG.deals](https://gg.deals/game/sineus-arena/)、[Vaporlens](https://vaporlens.app/app/4227400/sineus_arena_survivors) |
| Desperate Place（原名 Defence Hell: Desperate Place） | 查不到 | 2025-04-22；約 US$7.14 | Mixed 249 則（Steam）；另一快照 Mostly Positive 261 則 | 查不到 | 塔的效力與資源管理平衡不佳 | bullet heaven × 塔防 | [GamePressure](https://www.gamepressure.com/games/desperate-place/z06d51)、[Steam](https://store.steampowered.com/app/3058140) |
| They Are Coming | OnHit Developments | EA 2023-10-30；US$2.99 | Very Positive，91%／322 則（另一快照 637 則） | 查不到 | 未取得 | roguelike × 塔防 × 基地建造 × 橫向射擊 | [Steam](https://store.steampowered.com/app/2630080)、[Steambase](https://steambase.io/games/2630080/info) |
| Sun Down Survivors | 查不到 | 2023-02-24 | Mixed，51%／194 則（另一快照 171–176 則） | 查不到 | 未取得 | 倖存者 + 基地建造 + 農場 | [nodal.gg](https://nodal.gg/game/sun-down-survivors-2308360)、[Steam](https://store.steampowered.com/app/2308360) |
| Sons of Valhalla | 見 0.1 | 2024-04-05 | Mixed 67%／970 則 | 查不到 | 見 0.1 | 英雄 + 基地 | [Notebookcheck](https://www.notebookcheck.net/This-Viking-strategy-game-loved-by-67-of-players-is-now-75-off-on-Steam.1340198.0.html) |
| Outpost: Infinity Siege（鄰近類型） | 見第1節 | 查不到 | Mixed，43.51%／4,179 則（SteamDB，經 PCGamesN） | 「許多玩家」但評價低 | 系統雜（記憶印象），本輪只確認評價 | FPS × 塔防 × 移動基地 | [PCGamesN](https://www.pcgamesn.com/outpost-infinity-siege/player-count-mixed-reviews) |
| Emberward（無英雄） | 查不到 | EA；US$14.99／€19.99 | 約 97%／約 3,095 則（SteamDB） | 最高同時在線 1,367（2024-07-27） | 未取得 | 迷宮式塔防 roguelite | [SteamDB](https://steamdb.info/app/2459550/charts) |
| Heretic's Fork（無英雄、為卡牌） | 查不到 | 查不到 | Very Positive 3,092 則 | 【第三方】Vaporlens 模型約 26.7 萬套 | 未取得 | 卡牌建塔 | [Vaporlens](https://vaporlens.app/app/2181610/heretics_fork/stats/details) |
| Towercore: Survivors（失敗候選） | 查不到 | EA | 0–3 則 | 查不到 | 無資料 | 倖存者 + 塔 | [Steam](https://store.steampowered.com/app/2630210)（見 0.1） |
| Pixel Survivors: Defense | 查不到 | 發售日各語言頁互相矛盾（2026-06-09／07-09／Q2） | 正式版查不到；Demo Positive 21 則 | 查不到 | — | 塔防 × 倖存者 roguelite | [Steam demo](https://store.steampowered.com/app/4074880/) |
| Swarmhold | Peng-O-Labs（開發兼發行） | 標示 2026，未見上市 | 0 則（快照） | 查不到 | — | 基地防守 roguelite，塔可升級成 bullet heaven，1–4 人合作 | [DekuDeals](https://www.dekudeals.com/items/swarmhold)、[Steam](https://store.steampowered.com/app/3965480) |
| Lone Tower | Genetix Studio／Not Famous | Coming soon（快照） | 0 則、26 followers | 查不到 | — | 單塔防守 | [Datahumble](https://datahumble.com/lone-tower-4238180) |
| Tower Survivors: Fortress | 單人開發，使用 AI 美術 | 查不到 | 查不到 | 查不到 | — | 塔防 auto battler（無英雄操作） | [Steam](https://store.steampowered.com/app/5197160/) |

不屬於混合型（只當對照）：Scarlet Tower（Pyxeralia，2024-03-25，Very Positive 1,809 則，有晝夜但是純倖存者玩法；差評：像 Vampire Survivors、bug、難度不平衡）— [Vaporlens](https://vaporlens.app/app/2181720/scarlet_tower)；Survivors of the Dawn（EA，Mostly Positive 683–758 則，是 bullet heaven，非建造）— [wasdland](https://www.wasdland.com/game/survivors-of-the-dawn-2285630)；Yet Another Zombie Survivors（Awesome Games Studio，1.0 US$14.99，全語言 12,374 則 Very Positive，OpenCritic 80，無建造）— [Steam](https://store.steampowered.com/app/2163330)；Nomad Survival（Vaporlens 模型約 16.5 萬套、約 US$82.5 萬、Very Positive 約 2,168 則 84%，2026-05；是否為混合型未確認）— [Vaporlens](https://vaporlens.app/app/1929870/nomad_survival/stats/details)。Lone Tower 之外，Boneraiser Minions、Sea of Survivors、Bore Blasters（見 0.1）本輪未再查。

### 3.5.2 本輪新發現（已查證）
- **題材撞車警訊：** *The Crab Is Walking*（Hypnohead，*The King is Watching* 的開發者；tinyBuild 發行）2026-09 公布：在巨大螃蟹背上建城的 roguelite 王國建造 + auto-battler；Gematsu 稱 2027 開始 playtest；無發售日。平台說法不一（Gematsu 僅 PC；GamingTrend 稱含主機）。它不是倖存者類，但「巨獸背上的城」這個視覺概念已被有發行商的團隊公布，且時間點與本專案 2027 發行重疊【媒體】— [Gematsu](https://www.gematsu.com/2026/09/tinybuild-and-hypnohead-announce-roguelite-city-builder-the-crab-is-walking-for-pc)、[GamingOnLinux](https://www.gamingonlinux.com/2026/09/build-a-city-on-top-of-a-giant-creature-in-the-crab-is-walking/)。另外 *The Wandering Village*（Stray Fawn，Onbu 背上的聚落，城市建造）已存在 — [Steam](https://store.steampowered.com/app/1121640/)。本輪沒有找到「巨獸背上 × 動作／倖存者」的作品（搜尋 1 次，不代表不存在）。
- **Monsters are Coming! 機制補充（媒體）：** 試玩預覽稱英雄的旋轉鋸刃會同時打怪並撿木頭；經驗來自擊殺掉落的經驗寶石並升級；路上有三個安全區（短生存小遊戲拿材料、買建築或補血）；核心目標是保護 Town Hall，英雄可犧牲；終點在 Steam 英文頁叫 The Arch、遊戲內叫 The Ark — [GameGrin preview](https://www.gamegrin.com/previews/monsters-are-coming-rock-and-road-preview)、[OpenCritic 彙整](https://opencritic.com/game/19705/monsters-are-coming-rock-and-road)。「建造時是否暫停」「採集是否需停下」「單局長度」本輪兩次定向搜尋仍查不到。
- **Monsters are Coming! 評論數更新（日期未知）：** Steam 英文 Very Positive 1,225 則、全語言 2,569 則；Datahumble 稱 2.3K 則、80.51%（日期未知）— [Datahumble](https://datahumble.com/monsters-are-coming-rock-road-2934220)。這比 0.1 的 1,775 則（2026-01）多很多，與「上市後評論持續累積」一致。用英文 1,225／全語言 2,569 反推非英文約 1,344 則，但好評率無法反推，先前「非英文約 58%」的推論作廢（那是用較舊快照）。
- **Demo 並非 Next Fest 主導：** 該作 demo 與 Gamescom 2025 綁在一起釋出，不是 Next Fest；Next Fest 的願望清單數據查不到 — [GamesRadar（Presented by Raw Fury）](https://www.gamesradar.com/games/survival/ever-moving-tower-defense-rogue-lite-monsters-are-coming-rock-and-road-gets-a-new-release-window-and-demo)。
- **塔防曝光檔期：** Steam Tower Defense Fest 2026 為 2026-03-09 至 03-16（多家媒體一致），同年 Next Fest 為 2026-02-23 至 03-02 — [dlcompare](https://www.dlcompare.com/gaming-news/steam-tower-defense-fest-kicks-off-with-major-deals-running-until-march-16-72721)、[gamehaunt](https://gamehaunt.com/steam-tower-defense-festival-kicks-off-and-runs-through-march-16)。2027 年日期本輪未查。
- **分析師觀點（How To Market A Game，2026-05-19）：** 作者認為 Vital Shell 成功在「沒有疊加多個類型」，只把已證實的核心公式改進約 20%，並有辨識度高的視覺與紮實執行；此類型對高品質小團隊仍可行，但不再是快速出貨就贏；玩家不會追新作，上市前沒有話題，銷量來自口碑（搜尋摘要，我只看到片段，未讀全文）。同一搜尋也提到 Vampire Crawlers 是成功轉類型案例，但那是「搬進另一個類型」而非疊加（我的推論）— [HTMAG](https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/)。GameDiscoverCo 對倖存者×塔防混合型沒有找到任何資料。

### 3.5.3 推論【推論】
- 有數據的混合型裡，**把成長收斂成單一動作的作品（DRG Survivor 採礦、Thronefall 晝夜建造）銷量最大**；真正「倖存者 + 塔防 + 守據點」的新作多落在 Mostly Positive 或更低（Sineus 74%、Desperate Place Mixed、Sun Down Mixed、Outpost 43%）。樣本小且品質變數太多，只能說「疊加不保證加分」。
- 小而成功的混合型（They Are Coming 91%、Achilles 約 3.7 萬套估計、Emberward 97%）都定價低或題材窄，銷量在數萬以內；符合 NT$2–3 萬預算團隊的「合理上限」是數千到數萬套，而不是 Monsters are Coming! 的十餘萬套。
- 「Thronefall 官方 100 萬」與「GameDiscoverCo 300k」不矛盾，前者晚於後者（EA 期間 vs. 2025-02），但兩者與 VaporLens 205 萬的差距顯示第三方模型誤差極大。

---

## 4. 混合型整體表現是高於還是低於純倖存者類？分析師怎麼說？

### Takeaway
本輪沒有取得任何分析師文章或跨作品數據，這一題**無法用證據回答**。唯一有來源的資料點是 *Monsters are Coming!*，一款作品不足以判斷整個群體。

### Cited Findings
- *Monsters are Coming!*：最高同時在線約 3,470–3,540（2025-11-23）、第三方估計約 11.86 萬套（截至 2026-07-22）、好評率 77–82%（來源見第 2 節）。
- How To Market A Game、GameDiscoverCo 對倖存者類混合型、「X + Vampire Survivors」提案、塔防需求或 Steam Tower Defense Fest 的評論：**查不到**（未能搜尋；howtomarketagame.com 也無法直接開啟）。

### Inferences【推論】
- 【記憶，未查證】印象中 How To Market A Game 長期主張 Steam 玩家偏好「蓋東西、經營、策略、模擬」與 roguelike 類型。若此說成立，在倖存者類上加一層建造是往 Steam 偏好的方向靠，而不是遠離。這是我的推論，不是該站對混合型的直接結論。
- 【記憶，未查證】印象中混合型的結果兩極：把兩個系統收斂成一個動作的（DRG Survivor 的採礦、Thronefall 的固定地基）表現很好；系統多、要分心管理的（Endless Dungeon、Outpost: Infinity Siege）評價普通。這個印象需要用數字驗證。
- 【記憶，未查證】Valve 在 2024 年辦過 Steam Tower Defense Fest，印象中 2026 年的活動行事曆也有塔防主題週；確切日期未查證。若屬實，塔防標籤可多一個官方曝光檔期。

### Gaps
- 混合型與純倖存者類的中位數營收或評論數比較：查不到。
- 2024–2026 年倖存者類的飽和程度、新作中位數表現：查不到（應由其他研究員的筆記補上）。

---

## 5. 題材檢查：「住在巨獸背上／行走堡壘」

### Takeaway
在動作／roguelite 領域，本輪沒有查到任何「住在巨獸背上」的作品；但「移動的城市」這個幻想已經被 *Monsters are Coming!* 以「輪子上的城市」的形象佔住。原型目前畫成有輪子的堡壘，視覺上會直接撞上它；回到「巨獸」反而是區隔。

### Cited Findings
- *Monsters are Coming!* 的城市被媒體描述為「city on wheels」【媒體】（搜尋摘要）— [PC Gamer](https://www.pcgamer.com/games/roguelike/this-brilliantly-strategic-roguelike-challenges-you-to-build-a-whole-city-on-wheels-and-keep-it-one-step-ahead-of-an-unending-horde-of-monsters)
- 其靈感被歸於小說 *The Inverted World*（必須永遠移動的城市），不是巨獸題材【媒體訪談】（搜尋摘要；出處是下列兩篇訪談之一，摘要未指明）— [Kekbur](https://kekbur.net/interviews/monsters-are-coming-gamescom-2025/)；[CGMagazine 訪談](https://www.cgmagonline.com/interviews/monsters-are-coming-play-it/)

### Inferences
- 【記憶，未查證】巨獸背上的題材在城市建造類已有先例：The Wandering Village（另有研究員負責）、World Turtles、Beyond These Stars；飛行或遷移城市有 Airborne Kingdom、Dream Engines: Nomad Cities。我記憶中沒有任何一款是動作 roguelite 或倖存者類，但「沒印象」不等於「不存在」。
- 【推論】若補查確認動作 roguelite 領域沒有巨獸背上的作品，「巨獸」就是本專案相對於 *Monsters are Coming!* 最便宜的區隔：同樣的機制，不同的一眼印象。巨獸還可以帶來輪子堡壘沒有的機制空間（巨獸會餓、會受驚、會自己反擊），但這些都會增加製作量。

### Gaps
- Steam 上以「giant creature back」「walking fortress」為題材的動作／roguelite 作品清單：查不到（未能搜尋）。
- 2026 年是否已有人做「巨獸背上 × 倖存者」：查不到。

---

## 6. 讓「倖存者 × 建造」成立或失敗的設計模式

### Takeaway
有來源支持的模式全部來自 *Monsters are Coming!* 一款：把成長放在基地上、讓基地永遠在畫面中移動、用空間取捨製造策略；它被扣分的地方是內容量、解鎖要刷、難度曲線。其餘模式來自記憶，需要驗證。

### Cited Findings（有來源）
- **成長集中在基地，而不是英雄。** 開發團隊把進度從角色移到城市；局外貨幣也投在全城加成【媒體訪談／媒體】— [Kekbur](https://kekbur.net/interviews/monsters-are-coming-gamescom-2025/)；[finalboss.io](https://finalboss.io/monsters-are-coming-rock-and-road-a-rolling)
- **基地要夠大、夠顯眼。** 第一版原型的城市太小，沒有蓋城市的感覺，後來改成更寬的配置【官方】— [Steam 新聞](https://store.steampowered.com/news/app/2934220/view/698764742929416235)
- **用空間取捨取代複雜規則。** 城市越寬，塔的涵蓋越大，但也越容易被打【媒體】— [PC Gamer](https://www.pcgamer.com/games/roguelike/this-brilliantly-strategic-roguelike-challenges-you-to-build-a-whole-city-on-wheels-and-keep-it-one-step-ahead-of-an-unending-horde-of-monsters)
- **「同時管英雄與城市」是開發者自己點名的最大難題。**【官方】— [Steam 新聞](https://store.steampowered.com/news/app/2934220/view/698764742929416235)
- **隨機選項需要 pick／banish 之類的控制手段**，否則解鎖條件會變成純運氣；該作上市一週就補上【媒體】— [FullCleared](https://fullcleared.com/reviews/monsters-are-coming-rock-road-review/)
- **會被扣分的地方：** 開局武器與塔太少、環境與怪物重複、解鎖要刷、難度在主線後陡升、後期效能下降、塔防玩家期待的 kill box 不存在（來源見 2.5）。
- **一句話就能講完的賣點有助於媒體報導**：「Tower-Survivor」「city on wheels」被多家媒體直接沿用【官方／媒體】— [Game Developer 新聞稿](https://www.gamedeveloper.com/press-release/raw-fury-announces-tower-survivor-monsters-are-coming-rock-road-and-rpg-hack-and-slash-regions-of-ruin-runegate)；[PC Gamer](https://www.pcgamer.com/games/roguelike/this-brilliantly-strategic-roguelike-challenges-you-to-build-a-whole-city-on-wheels-and-keep-it-one-step-ahead-of-an-unending-horde-of-monsters)

### Inferences【推論；其中引用其他作品之處為記憶，未查證】

看起來有效的做法：
1. **一條成長主軸。** 英雄升級三選一與基地升級並存時，玩家要學兩套系統，開發者要平衡兩套系統。*Monsters are Coming!* 選擇把主軸放在城市。
2. **採集與戰鬥是同一個動作。** DRG Survivor 的採礦不需要停下來（記憶，未查證）。倖存者類的核心是「一直在移動」，任何要求站著不動的機制都與它衝突。
3. **建造不需要另開一個階段，或由玩家決定何時結束。** Thronefall 的夜晚由玩家啟動（記憶，未查證）；*Monsters are Coming!* 的建造印象中是嵌在升級選擇裡（記憶，未查證）。
4. **固定或半固定的建造位。** 減少 UI 與平衡的工作量，也減少玩家的操作負擔。
5. **短局。** 10–20 分鐘一局，讓「防守階段重複」的感覺來不及累積。

看起來會失敗的做法：
1. **兩半都淺。** 塔防玩家找不到 kill box，倖存者玩家嫌武器少——混合型的內容需求是兩倍。
2. **系統數量超過教學能承受的量。** Endless Dungeon、Outpost: Infinity Siege 的印象（記憶，未查證）。
3. **局外解鎖靠刷或靠運氣。**
4. **主線結束後難度斷層。**
5. **後期單位數量壓垮效能。** 混合型同時有怪物群、子彈、塔與塔的子彈。

### Gaps
- 「英雄太強讓塔沒用」或「塔太強讓英雄沒事做」的實際案例與玩家原話：查不到。
- 「建造打斷節奏」的抱怨在哪些作品出現、比例多高：查不到。

---

## 7. 矛盾與不確定

1. **最高同時在線**：3,468（SteamCharts）、3,511（tracker.gg）、3,544（STMstat、Steambase）對上 2,879（Raijin，截至 2026-07-22）。前三者接近，Raijin 明顯偏低，原因不明。
2. **評論數與好評率**：英文 81–82% 對上全語言 77%；全語言總數有 1,614、1,692、1,775 三個數字，只有 1,775 被搜尋摘要標為 2026-01，其餘日期未知。若 2026-01 已有 1,775 則，到 2026-12 應該更多，目前數字查不到。
3. **Raijin 的銷量估計（11.86 萬套）相對於評論數偏高**（每則評論約 67 套，以 1,775 則計）。可能是估計偏高，也可能是評論數快照太舊。
4. **Raijin 的「願望清單 151,698」**：不清楚是上市時的累計、目前未轉換的數量，還是模型推估。
5. **Next Fest 屆別**：搜尋摘要同時提到 6 月的 Next Fest 與「之後的一次 Next Fest」，無法確定該作的 demo 參加哪一屆。
6. **更新日期**：SteamPeaks、changelog.gg 與 Steam 公告對後期更新的順序與日期不完全一致；「走到盡頭」公告的確切日期只有「約 43 天前」這個相對時間；「The Last Bastion」的年份是我依前後文推定為 2026。
7. **靈感來源的出處**：*The Inverted World* 的說法在摘要中歸於「另一則訪談」，沒有指明是 Kekbur 還是 CGMagazine。
8. **「small team」**：一次搜尋摘要說 Ludogram 自稱小團隊，下一次針對原文的搜尋卻無法確認這個用詞。團隊規模視為未知。
9. **中文負評的身分**：摘要稱其為「鑑賞家評論」，但連結是一般使用者的評論頁。內容可參考，身分不確定。
10. **（第三輪新增）「Ludogram 宣布走到盡頭、不再更新」未能重現。** 第三輪用專門查詢（2026-12-08）找不到此公告：搜尋回傳的是 2026-08-06 Xbox Wire 稱遊戲持續成長，以及 Raw Fury 的 Endless Road 公告；一則 itch.io 留言稱「已公開說這是最後一次更新」但未指明哪款遊戲。第二輪筆記（2.8）把此事列為【官方】，現降級為「單一搜尋摘要來源、第三輪未能驗證」，報告撰寫者不要把「停止更新」當成事實。另有 Xbox Wire 2026-04 稱計畫全年持續更新，與「結束」說法時間上不衝突但方向不同。
11. **Monsters are Coming! 評論數**：第二輪最新可定日期為 1,775 則（2026-01），第三輪見到全語言 2,569／英文 1,225、Datahumble 2.3K（80.51%），皆無日期。三者可能只是不同時間快照。
12. **Thronefall 銷量**：GameDiscoverCo 標題 300k（EA 期間）、官方 2025-02 破 100 萬（見 0.1）、VaporLens 模型 205 萬；三者時間與方法不同。
13. **Pixel Survivors: Defense 發售日**：不同語言頁分別顯示 2026-06-09、2026-07-09、Q2 2026，無法判定。
14. **The Crab Is Walking 平台**：Gematsu 僅列 PC，GamingTrend 稱含 PS5／Xbox／Switch。
15. **Sun Down Survivors 評論數**：171–176 則（第二輪）對 194 則（第三輪），快照日期不同。

---

## 8. 查不到的項目

**關於 Monsters are Coming!**
- 官方銷量、官方願望清單數、demo 遊玩人數、Next Fest 排名。
- 團隊人數、引擎、開發時間、與 Raw Fury 的合作條件。
- 建造時是否暫停、採集是否要停下、單局長度（只有記憶）。
- 2026-12 的評論總數、近期好評率、非英文評論的語言分布與內容。
- Reddit 與 YouTube 的玩家討論。

**關於其他可比作品**
- 第 1 節總表中仍標 ✘ 的作品（Atomicrops、Lumencraft、Cult of the Lamb、Endless Dungeon、The Riftbreaker、Dream Engines、Dome Keeper／Wall World）：第三輪未再查，仍是【記憶，未查證】。
- 第三輪新作的團隊人數、Desperate Place／Sineus 的銷量、They Are Coming 與 Pixel Survivors 的負評主題：查不到。
- Boneraiser Minions、Sea of Survivors、Bore Blasters 的混合度與負評：未查（預算用於其他項目）。
- 2026 年已上市混合型的完整清單：只見 Sineus、Pixel Survivors（日期不明）、Swarmhold（未上市快照）；是否還有更多：查不到。
- 玩家評論頁原文（Steam 負評分布）：WebSearch 只能取得彙整站摘要（Vaporlens 等），非原文。

**第三輪新增「查不到」**
- Monsters are Coming! 建造是否暫停、採集是否需停下、單局長度、官方願望清單、Next Fest 屆別、Ludogram 團隊人數與引擎（搜尋只回傳 20～30 人的無日期工作室簡介，無法確認與本作有關）。
- GameDiscoverCo 對倖存者×塔防混合型的分析；Tower Defense 標籤在 2024–2026 的需求趨勢（只確認 2026-03-09～16 的活動檔期）。
- DRG Survivor 採礦的專題評價（只有整體「刷」與平衡的批評）。

**關於類型與市場**
- How To Market A Game、GameDiscoverCo 對混合型、塔防需求、「X + Vampire Survivors」的評論。
- Steam Tower Defense Fest 的日期與參與成效。
- 巨獸背上／行走堡壘題材在動作 roguelite 領域的既有作品。

**建議補查的查詢（額度恢復後，依優先順序）**
1. `Monsters are Coming steam review hero city building pause gather resources how it works`
2. `Monsters are Coming steam reviews chinese negative 差评`
3. `Monsters are Coming Ludogram team size engine Unity`
4. `Monsters are Coming gamalytic` 與 `Monsters are Coming vginsights`
5. `Thronefall copies sold Jonas Tyroller` 與 `Thronefall steam reviews negative short content`
6. `Achilles Survivor steam reviews building structures` 與 `Achilles Survivor gamalytic`
7. `Deep Rock Galactic Survivor mining design interview Funday`
8. `BALL x PIT base building harvest tedious reviews`
9. `Atomicrops reviews farming shooting overwhelming`
10. `Lumencraft Godot sales reviews`
11. `Endless Dungeon sales underperformed SEGA` 與 `Outpost Infinity Siege reviews mixed complaints`
12. `bullet heaven tower defense steam 2026 new release reviews`
13. `howtomarketagame survivors-like hybrid` 與 `gamediscoverco survivors tower defense`
14. `Steam Tower Defense Fest 2026 dates`
15. `roguelite giant creature back walking fortress steam action`
16. `Sineus Arena Survivors reviews`、`Defence Hell Desperate Place release`、`Swarm Fortress steam reviews`

---

## 9. 對本專案的含意（推論）

以下全部是【推論】，而且建立在「只有一款可比作品有來源」的薄弱基礎上。

**判斷：修改（modify），不是照現狀保留，也還不到換掉的程度。**

理由：

1. **需求有被證明，但規模有上限。** 最接近的作品在有知名發行商、完整行銷、Game Pass 的條件下，拿到約 3,500 人的最高同時在線與估計約 12 萬套（第三方，誤差大）。這說明概念賣得動，也說明它不是那種概念本身就能爆紅的點子。兩人兼職、行銷預算幾乎為零的團隊，合理的期待值應該遠低於這個數字。
2. **「移動堡壘上蓋塔的倖存者」這個說法已經有主了。** 到 2027 年，這款作品會是一款有 13 個月更新、兩個 DLC、主機版、折扣後約 US$5 的成熟競品。本專案若仍是「有輪子的堡壘 + 塔 + 採集」，在商店頁上會被直接拿來比，而且比不過內容量。
3. **負評指向的正是小團隊最缺的東西。** 內容量、變化、解鎖設計、平衡、後期效能。混合型需要兩套內容。
4. **原型有三個設計點與目前的證據方向相反**，應優先用試玩驗證：
   - **站著不動才能採集**：與倖存者類「一直移動」的核心衝突。記憶中的成功案例都是邊走邊採（未查證）。
   - **登上甲板、時間暫停才能建造**：多一個切換步驟。可考慮把建造併入升級選擇，或讓玩家在地面上直接下指令。
   - **英雄升級與堡壘升級兩條主軸並存**：最接近的作品把成長收斂到城市上，開發者自己也說同時管兩者是最大難題。
5. **晝夜分段本身不是問題，但要避免「白天無聊、晚上才好玩」。** 這一點沒有來源，只能靠試玩。

**建議的修改方向（依成本由低到高）**

- 把美術與命名改回「巨獸」。這是與既有作品最便宜的區隔，前提是補查確認這個題材在動作 roguelite 領域確實沒人做。
- 縮小建造的範圍：格子更少、建築種類更少，但每一種都要與英雄的武器有明確的搭配關係。
- 選定一條成長主軸。
- 把單局壓在 15–20 分鐘內，10 天改成可調。
- 在投入內容製作前，先用可玩的 demo 與商店頁測願望清單。

**什麼證據會改變這個判斷**

- 會讓我傾向「保留並加碼」：補查顯示 Thronefall、Achilles: Survivor 這類小團隊混合型普遍達到數千則評論；或分析師資料顯示混合型的中位數表現高於純倖存者類；或試玩者主動說「蓋塔是我想再玩一局的原因」。
- 會讓我傾向「換掉」：補查顯示 2026 年已有多款同概念作品且多數評論不到 200 則；或 *Monsters are Coming!* 的非英文負評集中在「英雄與城市兩頭顧很累」這類結構性問題；或試玩時多數人忽略塔、只靠英雄通關（或反過來）；或兩人估算後發現兩套內容的製作量超過 2027 年前可投入的總工時。

**第三輪更新（2026-12-08，【推論】）**

- 判斷維持「修改（modify）」，信心中低。新證據：(1) 有數據的新混合型多落在 Mostly Positive／Mixed（Sineus 74%、Desperate Place、Sun Down、Outpost 43%），負評主題是未完成、重複、效能、平衡；(2) HTMAG 認為成功的倖存者類作品靠「單一核心 + 約 20% 改進」而非疊加類型；(3) 成功的相近案例（Thronefall、DRG Survivor）把玩法收斂成單一動作。
- **新增風險：** tinyBuild 的 *The Crab Is Walking*（2026-09 公布，巨蟹背上建城，2027 playtest）使「巨獸背上」不再是無人佔用的區隔；它是城市建造／auto-battler 而非倖存者類，所以仍可差異化為「第一人稱操作英雄的動作倖存者」，但商店頁截圖與一句話定位要避免被當成同類。
- 小型成功混合型的量級為數千到數萬套（Achilles 估 3.7 萬、They Are Coming 低價），可作為預算合理期望的上限參考。
- **會改變判斷的證據：** 若 Monsters are Coming! 的建造確實暫停且玩家不抱怨節奏，則保留「登甲板暫停」；若 The Crab Is Walking 的玩法接近動作倖存者，則應考慮換題材；若試玩顯示塔被忽略，則轉為單一成長主軸。

**對整合報告撰寫者的提醒**

- 引用本筆記時，請只把第 1、2、5、6 節的 Cited Findings（有 URL 的條目）當事實；第 3 節與所有【記憶，未查證】的句子只能寫成「待查」。
- 本題最關鍵的未知數是 *Monsters are Coming!* 的實際操作細節（採集與建造是否打斷移動），它直接決定原型的三個設計點該不該改。建議優先補查，或直接請開發者花 US$9 買來玩一小時。
