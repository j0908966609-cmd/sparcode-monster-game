# 10｜失敗案例、事後檢討與「中間層」結果（survivors-like / bullet heaven，Steam 付費 PC）

## 0. 決策摘要（給報告撰寫者）

資料日 2026-12-08；三輪共約 57 次搜尋，**全部為搜尋摘要，未開原頁**；細節與衝突見下文各節與文末「更新版收尾」。

**(a) 關鍵發現**
1. 【第三方估計】Bullet Heaven 標籤：2024 年 69 款、2025 年 103 款、2026 年至 9/27 已 329 款，另有 753 款待發行；中位數 75 則評論，約 65% 未達 100 則（2026-09-27）。steampageanalyzer.com/niches/bullet-heaven
2. 【媒體/分析】HTMAG 2026-05-19：Bullet Heaven 對高品質小團隊仍可行，但「不再是 quick-win」。howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/
3. 【第三方估計】Steam 全體基準：2019 世代獨立遊戲終身營收中位數 US$1,136（2022-11）；2026 年付費新作毛營收中位數 US$1,728（至 2026-09-01）。gameworldobserver.com/2022/11/29/median-indie-game-earnings-steam-barely-over-1000；gameworldobserver.com/2026/09/01/the-median-revenue-of-games-on-steam-has-been-declining-for-12-consecutive-years
4. 【媒體】Zukowski：上市首月需約 250 則評論，否則「大概起不來」（日期查不到）。gamesradar.com（250 reviews 一文，見下文連結）
5. 【論壇/自述】兄弟檔首作 twin-stick：Fest 後 550 願望清單 → 一週 40 套、淨收入 US$166，被當成 VS 複製品（2024-09）。reddit 鏡像 axebps-redlib.hf.space/r/gamedev/comments/1f8ynlu
6. 【論壇/自述】PUTRID SHOT ULTRA（相鄰類型）：620 願望清單 → 3 週 285 套、一年約 840 套（2022–2023）。abhisundu.github.io/posts/psupostmortem/
7. 【論壇/自述】Star Survivors 於 2023-09-27 終止：核心玩法「不好玩」、競品數百款先上市。dandoesathing.itch.io/star-survivors/devlog/612575/postmortem
8. 【論壇/自述】Dipso Facto：6 個月 bullet heaven 原型後主動止損。kcpm.itch.io/dipso-facto/devlog/671186/postmortem-dipso-facto
9. 【論壇/自述，LinkedIn】Grind Survivors（發行商＋65K 願望清單）：好評率 89% → 約 70%（上市約 3 個月）。ua.linkedin.com/in/vlada-pyanik
10. 【第三方估計】授權 IP 沒有保險效果：Pathfinder Gallowspire Mixed 559 則；Renfield 約 840 則、峰值 339 人。store.steampowered.com/app/2388460；steamdb.info/app/2354600/charts
11. 【論壇/自述】最貼近本團隊的正面案例：Cozy Space Survivors（solo、Godot、約 650 小時、US$2.99、1,696 願望清單、一年 US$14,604 稅前、自留約 40%，2024-05 與約 2025-05）。simonschreibt.de/?p=10395
12. 【媒體】Vital Shell（solo、兼職、首作、框限約一年；2026-01-07 上市 US$4.79；>1,500 則壓倒性好評）。notebookcheck.net（Steam launch 一文）；howtomarketagame.com/2026/05/19/…
13. 【論壇/自述，經 HTMAG】Gnomes（塔防，2 人、約 10 個月，上市 14,510 願望清單，毛營收 US$367,484，2025-08-13）；同開發者的 VS-like Sea of Survivors 僅 412 則。howtomarketagame.com/2025/08/13/gnomes-tower-defense-with-10-month-dev-time-hits-367484/
14. 【玩家評論，聚合】Monsters are Coming! Rock & Road（「Tower Survivor」，移動城市）：約 1,600–1,900 則、Mostly Positive、ITAD 峰值 3,434；銷量查不到。isthereanydeal.com/game/monsters-are-coming-rock-and-road/info/
15. 【第三方估計】AI 美術：揭露使用者評論數約少 53%（控制變數後，相關性，2025 年約 9,879 款，報導於 2026-06）。pcgamer.com/software/ai/data-analyst-finds-ai-stigma-on-steam-…
16. 【玩家評論，聚合】多款 survivors-like 有「敵人密集掉幀」評論（DRG: Survivor、Reap and Rush、Rogue: Genesia）；未量化。vaporlens.app/app/2321470/deep_rock_galactic_survivor
17. 【媒體】爆紅不是中間層：20 Minutes Till Dawn 4 天 220,523 套（2022-06）、Rogue: Genesia 1.0 後峰值近 6,000 人。howtomarketagame.com/2022/06/14/20-minutes-till-dawn/；gamepressure.com（Rogue Genesia 一文）
18. 【第三方估計】願望清單轉換中位數可能約 0.15（首週）；Next Fest 願望清單中位數：賽前 <1,000 者 322。newsletter.gamediscover.co/p/the-state-of-steam-wishlist-conversions；alineaanalytics.substack.com
19. 【推論】本團隊約 825–1,100 人時（至 2027 年底）≈ Cozy Space Survivors 的 1.3–1.7 倍，不足以打磨四個系統。
20. 【記憶，未查證】Steam 上架費 US$100。

**(b) 案例表（簡）**

| 失敗/不如預期 | 團隊・時間 | 價格 | 願望清單 | 結果 | 自述原因 |
|---|---|---|---|---|---|
| PUTRID SHOT ULTRA | solo 首作 | 查不到 | 620 | 首月約 300、年約 840 套 | 願望清單低 |
| 兄弟檔 twin-stick（名稱查不到） | 2 人首作 | 查不到 | 550 | 一週 40 套/US$166 | 被當複製品、聲量 |
| Alien Shepherd（類型未確認） | 首作 | 查不到 | 80 | 11 套/US$46 | 無受眾 |
| Star Survivors | 查不到・約 9 個月（2022-12 起） | — | — | 終止（2023-09） | 核心不好玩、太慢 |
| Dipso Facto | 6 個月 | — | — | 止損 | 主動決定 |
| Grind Survivors | 發行商支援 | 查不到 | 65K→>100K | 近 100K 套（全平台自述），評價 89→~70% | 上市後品質 |
| Pathfinder / Renfield | 工作室/發行商 | 查不到/US$4.99 | 查不到 | 559/約 840 則 | 無官方說法 |

| 中間層成功 | 團隊・時間 | 價格 | 願望清單 | 結果 |
|---|---|---|---|---|
| Cozy Space Survivors | solo・650 小時 | US$2.99 | 1,696 | 首月 1,608 套；年 US$14,604 |
| Vital Shell | solo 兼職・約 1 年 | US$4.79 | 240→17,826（上市日） | >1,500 則好評（2026-05） |
| Void Scrappers | solo | US$3.99 | 查不到 | 567–620 則；估約 US$43K |
| Picayune Dreams | 查不到 | US$4.99 | 查不到 | 約 4,054 則 |
| Army of Ruin / Time Wasters / Nomad Survival / Bounty of One | 查不到 | 多為 US$4–8 | 查不到 | 約 2,765 / 2,599 / 2,168 / 2,996 則 |
| Gnomes（塔防） | 2 人・10 個月 | 查不到 | 14,510 | 毛營收約 US$367K |

**(c) 失敗原因排序（證據強度）**
1. 核心不好玩／做不完／拖太久：Star Survivors、Archetype（約 17 個月）、Dipso Facto。
2. 無聲量上市、願望清單太少：PUTRID SHOT、兄弟檔、Alien Shepherd；Next Fest 中位 322。
3. 被視為複製品、賣點不清：兄弟檔、HTMAG「玩家能辨識換皮」；三款主力占 >75% 市占（2025-05）。
4. 品質門檻上升、上市後評價/效能守不住：HTMAG 2026-05；Grind Survivors；掉幀抱怨。
5. 價格天花板 US$5 與到手僅約四成：Vogel、Cozy Space Survivors。
6. AI 美術反彈（相關性證據，-53% 評論）。
7. 證據不足（查不到）：capsule、demo 時機、上市撞期、meta 太農、EA 放棄。

**(d) 最重要的 5 項未驗證**
1. survivors-like × 塔防/建造混合體的失敗率（只有 Gnomes、Rock & Road、Heretic's Fork 的正面或中性資料）。
2. 本類型的真實中位營收／評論分布（75 則可能高估）。
3. Vital Shell 與 Gnomes 的實際工時與兼職成分。
4. 兼職團隊的完成率與工期偏差統計。
5. 被放棄的 survivors-like EA 與 Reddit 第一手失敗自述的數量級。

資料截止日：2026-12-08（檢索日）。對象：兩人兼職團隊（合計 15–20 人時/週、總預算 NT$20,000–30,000 ≈ US$620–930、Godot 4、預計 2027 上市）。

## 研究狀態與限制（請先讀）

- **本筆記只完成了 27 次有效搜尋。** 第 28 次起 WebSearch 回傳「本回合搜尋額度已用盡（200 次/回合，所有代理共用）」，後續 5 個查詢（HTMAG〈Are Vampire Survivor-likes dead?〉內容、Zukowski 首款遊戲中位數、1,000 則評論基準、GameDiscoverCo 中位數營收、PC Gamer 複製品數量）**未被執行**。
- WebFetch 依規定只試 2 次（`www.steampageanalyzer.com`、`www.gamedeveloper.com`），皆為 `ENOTFOUND`（主機不在本工作階段允許的網域內），之後未再嘗試。
- 因此：**本檔所有數字都只來自搜尋結果摘要，沒有任何一頁原文被打開核對**，一律標「（搜尋摘要）」。摘要可能斷章取義或把不同日期的快照混在一起；引用前請回原頁核對。
- 指定要查的多數「中間層成功案例」（20 Minutes Till Dawn、Nomad Survival 等）與多個失敗類型**沒有查到**，詳見文末 (b)。沒有查到的地方一律寫「查不到」，沒有以看似合理的數字填補。

**標記**：【官方】開發商/發行商/Valve 或 Steam 商店頁本身的數字；【第三方估計】追蹤站或模型估計（誤差可能很大，除非註明「追蹤值」）；【媒體】；【論壇/自述】開發者自己寫的事後檢討、論壇、LinkedIn、itch devlog；【玩家評論】；【推論】我自己的推論；【記憶，未查證】來自模型記憶、本次未能搜尋驗證。

---

## 1. 基準率：多數 survivors-like 的結局是什麼？

### Takeaway
能查到的唯一量化基準（steampageanalyzer，2026-09-27 擷取）顯示：被標為 Bullet Heaven 的遊戲中位數約 75 則評論、約 65% 到不了 100 則、約 10–13% 到 1,000 則——比 Steam 整體好，但這個樣本很可能漏掉了大量沒人標籤的死亡複製品；HTMAG（2026-05）的結論是「對能做出極高品質的小團隊仍可行，但已不是快速出貨就能贏的類型」。

### Cited Findings

**供給量（第三方估計）**
- 【第三方估計】標有 Bullet Heaven 標籤的 Steam 發行數：2024 年 69 款、2025 年 103 款、2026 年至 9 月下旬 329 款（比 2025 年同週數 +406%）。該站自己提醒：Bullet Heaven 在 2026-05 才成為官方標籤，暴增有一部分是既有遊戲改貼標籤。資料擷取日 2026-09-27（搜尋摘要）— [steampageanalyzer: Bullet Heaven niche](https://www.steampageanalyzer.com/niches/bullet-heaven)、[steampageanalyzer blog](https://www.steampageanalyzer.com/blog/steam-niches-2026-filling-fastest)
- 【第三方估計】尚未發行、已有商店頁的 Bullet Heaven 遊戲 753 款，其中 102 款標示 90 天內上市（2026-09-27 擷取；搜尋摘要）— [steampageanalyzer: Bullet Heaven niche](https://www.steampageanalyzer.com/niches/bullet-heaven)
- 【第三方估計】games-stats.com 的 bullet-heaven 標籤頁顯示「Found 1422 games」（日期不明，檢索日 2026-12-08；搜尋摘要）。未取得該站的標籤中位數營收 — [games-stats.com](https://games-stats.com/steam/?tag=bullet-heaven)
- 【官方/媒體】Valve 於 2026-05-18 將 Bullet Heaven 列為官方標籤；Steam 另舉辦官方 Bullet Fest（bullet hell + bullet heaven），報名時會問開發者屬於哪一種（搜尋摘要；5 月 18 日這個日期出自 Choost Games）— [HTMAG 2026-05-19](https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/)、[Choost Games](https://choostgames.com/blog/new-survivors-like-games-2026/)、[Games Press](https://www.gamespress.com/Steam-Launches-a-New-Festival-Following-a-Community-Led-Push)、[Kotaku](https://kotaku.com/steam-bullet-fest-best-vampire-survivors-sektori-gungeon-2000704325)
- 【媒體】一篇類型專門 Substack 稱 2026 年夏天是此類型史上最擁擠的一季（2026 年；搜尋摘要）— [Choost Games Substack](https://choostgames.substack.com/p/the-indie-bullet-heavens-im-watching)

**評論數分布（第三方估計；誤差與選樣偏差都可能很大）**
- 【第三方估計】2024-01-01 至 2025-06-30 發行的 Bullet Heaven 標籤遊戲：評論數中位數 75（Steam 全體為 11）；達 1,000 則評論的比例 13.1%（Steam 全體 4.2%，約 3.1 倍）。2026-09-27 擷取（搜尋摘要）— [steampageanalyzer niches](https://www.steampageanalyzer.com/niches)、[Bullet Heaven niche](https://www.steampageanalyzer.com/niches/bullet-heaven)
- 【第三方估計】同站 Action Roguelike 頁的子類型表：Bullet Heaven 樣本 77 款，35.1% 達 100 則評論、10.4% 達 1,000 則（2024–2025 世代；2026-09-27 擷取；搜尋摘要）— [steampageanalyzer: Action Roguelike](https://www.steampageanalyzer.com/niches/action-roguelike)
- 【第三方估計】該站把「1,000 則評論」當作約 US$150,000 毛營收的粗略換算（非營收中位數；搜尋摘要）— [steampageanalyzer niches](https://www.steampageanalyzer.com/niches)
- **<10 則、<50 則的比例：查不到。** 可得的只有「中位數 75」與「約 64.9% 未達 100 則」（由 35.1% 反推【推論】）。

**分析者評論**
- 【媒體/分析】HTMAG（Chris Zukowski，2026-05-19）：Bullet Heaven「對能交出優異品質的小團隊仍是可行類型，但已不再是 quick-win、rapid-release 的類型」（搜尋摘要）— [HTMAG 2026 State of Bullet Heavens](https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/)
- 【媒體/分析】同文以 Vital Shell 為例：上市前聲量弱、行銷指標多半只到該站基準的 Silver 級，仍然成功；作者的理論是「玩家仍愛玩 Bullet Heaven，但不會期待（anticipate）它們」，銷售主要在上市後靠口碑；並把成功歸因於它**專注、沒有混入太多其他類型**（搜尋摘要）— [HTMAG 2026-05-19](https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/)
- 【第三方估計】HTMAG：到 2025-05，VS-like 基本上只有三款主力（Deep Rock Galactic: Survivor、Vampire Survivors、Brotato），三者合計市占超過 75%，被稱為「把其他進入者擋在門外一年多的寡占」；Deep Rock Galactic: Survivor 被描述為「基本上最後一款突破並擠壓前兩名的遊戲」（搜尋摘要；摘要未明確指出是哪一篇，候選為下列兩篇）— [HTMAG〈The cycle of a hit genre〉2025-11-12](https://howtomarketagame.com/2025/11/12/the-cycle-of-a-hit-genre/)、[HTMAG 2026-05-19](https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/)
- 【論壇/自述，經 HTMAG 引用】一位開發者：「這是非常飽和的市場，你得有非常高的精緻度與打磨，或某種程度的轉向（pivot）」；HTMAG 並指出玩家似乎能辨識出看起來像 Brotato 或 Vampire Survivors 的換皮 sprite 遊戲（搜尋摘要；日期為該部落格 2025-11 至 2026-05 之間）— [HTMAG](https://howtomarketagame.com/2025/11/12/the-cycle-of-a-hit-genre/)
- 【媒體/分析】Jeff Vogel（Bottom Feeder）：Vampire Survivors 賣 5 美元，複製品被迫最多也只能賣這個價；在這麼擠的市場，幾乎沒有一款能在這個價位賣到足以賺錢的量。他推薦 Brotato 與 20 Minutes Till Dawn，稱 Soulstone Survivors「還行」但已在 Early Access 很久（搜尋摘要；文章日期查不到，【記憶，未查證】約 2023 年）— [Bottom Feeder](https://bottomfeeder.substack.com/p/the-fast-life-and-fiery-death-of)
- 【媒體】Vampire Survivors 作者 Luca Galante 承認自己的成功有運氣成分，並說「其他人得在數百款之中脫穎而出」（搜尋摘要；日期查不到）— [GamesRadar](https://gamesradar.com/games/roguelike/vampire-survivors-creator-admits-his-success-was-lucky-amid-a-wave-of-cheap-mobile-knock-offs-for-everyone-else-they-have-to-stand-out-among-the-hundreds)
- 【媒體】PC Gamer 有專文〈So, so many Vampire Survivors clones came out this year〉描述一波「迷你類型熱潮」（搜尋摘要；具體數量查不到）— [PC Gamer](https://www.pcgamer.com/so-so-many-vampire-survivors-clones-came-out-this-year)
- 【媒體】倖存者偏差的另一端：solo 開發的 Megabonk 於 2025-09-18 上市，兩週賣出 100 萬套（搜尋摘要）— [Notebookcheck](https://www.notebookcheck.net/Vampire-Survivors-esque-indie-Reverse-Bullet-Hell-Game-Megabonk-Sells-1-Million-Copies-in-Just-Two-Weeks.1132354.0.html)

**一般性願望清單基準（非本類型專屬）**
- 【第三方估計】多個來源引用的願望清單→銷售轉換率約 10–20%；其中一個來源稱若「忽略」Popular Upcoming 帶來的願望清單，中位數約 20%（搜尋摘要未指明是哪一篇；候選來源如下）— [HTMAG Success metrics](https://howtomarketagame.com/?p=3746)、[Game Developer: anatomy of a Steam game launch](https://www.gamedeveloper.com/business/data-dive-anatomy-of-a-steam-game-launch-2)
- 【官方（經開發者與 HTMAG 轉述）】願望清單（大體上）不是 Steam 演算法曝光的因素，例外是 Popular Upcoming 這類分頁；它的作用在於上市與折扣時觸發 email 通知（搜尋摘要）— [HTMAG](https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/)、[Archetype retrospective 2025-01-10](https://serfofcinder.itch.io/archetype-portal-to-hell/devlog/866477/a-retrospective)

### Inferences
- 【推論】steampageanalyzer 的「中位數 75 則」很可能**高估**典型結果：(a) 樣本只有 77 款（18 個月），而 games-stats 同標籤列出 1,422 款，顯示樣本經過較嚴格的篩選；(b) 標籤 2026-05 才官方化，沒人玩的遊戲較不會被補貼標籤。真實的「所有自稱 survivors-like 的遊戲」中位數應該更低，但低多少查不到。
- 【推論】即使採用偏樂觀的數字，一款在 $4.99 價位落在中位數（約 75 則評論）的遊戲，營收也只是數千美元等級——第 4 節的 Cozy Space Survivors（約 128+ 則評論、一年 US$14,604）可當實測對照。
- 【推論】「1,000 則評論 ≈ US$150,000」這個換算對 $3–5 的低價遊戲會高估：Cozy Space Survivors 首月 128 則評論對應 US$3,741（約 US$29/則）。對本專案應改用低價遊戲自己的比例。
- 【推論】2026 年供給面仍在加速（329 款已發行 + 753 款排隊中），而且官方標籤與官方 Fest 會讓更多人進場；2027 年上市時的競爭只會比現在的數字更擠。

### Gaps
- HTMAG〈2026 State of Bullet Heavens〉原文中的類型統計（多少款、中位數、各門檻比例）沒有出現在搜尋摘要中：查不到。
- HTMAG〈Are Vampire Survivor-likes dead?〉（2023-01-09）只確認存在（[連結](https://howtomarketagame.com/2023/01/09/are-vampire-survivor-likes-dead/)），內容查不到。
- GameDiscoverCo 2024-11 談 Survivors-like 崛起的電子報為付費牆（[連結](https://newsletter.gamediscover.co/p/charting-the-rise-of-vampire-survivors)），數字查不到。
- Gamalytic、VG Insights 的類型中位數營收：查不到（未及搜尋）。

---

## 2. 失敗與表現不如預期的案例

### Takeaway
能以數字證實的「小型失敗」幾乎都長同一個樣子：上市時只有 80–620 個願望清單、首月賣出 11–300 套；而授權 IP 與發行商並沒有把成績拉到中位以上（Pathfinder: Gallowspire Survivors 褒貶不一 559 則、Renfield 約 840 則）。但我**沒有查到**任何一篇明確是「我做了 Vampire Survivors 複製品然後慘賠」的第一手 Reddit 事後檢討，也沒有查到被放棄的 Early Access 實例。

### 案例表 A（失敗／不如預期／停滯；全部為搜尋摘要）

| # | 遊戲 | 失敗型態 | 團隊／開發時間 | 價格 | 上市時願望清單 | 結果（日期・標記） | 來源 |
|---|---|---|---|---|---|---|---|
| A1 | PUTRID SHOT ULTRA | (2) 願望清單太少；**相鄰類型**（商店頁自稱 chaotic roguelike shoot-em-up，非嚴格 bullet heaven） | solo，第一款 Steam 遊戲；開發時間查不到 | 查不到 | 約 620【論壇/自述】 | 上市（2022-11-07）後 3 週 285 套；首月約 300 套；約 1 年約 840 套，另有約 1,800 個未轉換願望清單【論壇/自述，2022-11-27 與約 2023-11】 | [postmortem](https://abhisundu.github.io/posts/psupostmortem/)、[一年後](https://abhisundu.github.io/posts/yearofpsu/) |
| A2 | Archetype and the Four Winds of Hell（原名 Archetype: Portal to Hell） | (1)/(2) 無聲量上市＋範圍膨脹；**類型未確認是否為 survivors-like** | solo＋外包；2023-07 以「每月一個原型」計畫起步，約 2024-12 上市（回顧寫於 2025-01-10，稱上市剛滿一個月） | 查不到 | 343【論壇/自述】 | 一則搜尋摘要稱營收 US$134、外包成本約 US$2,000；另一則摘要未能重現此數字（見「矛盾」）【論壇/自述，2025-01-10】 | [retrospective](https://serfofcinder.itch.io/archetype-portal-to-hell/devlog/866477/a-retrospective)、[timelines devlog](https://serfofcinder.itch.io/archetype-portal-to-hell/devlog/831119/whats-the-deal-with-development-timelines) |
| A3 | Alien Shepherd | (1)/(2)；**類型未確認** | 第一款遊戲；其餘查不到 | 查不到 | 80【論壇/自述】 | 賣出 11 套、毛營收 US$46【論壇/自述；日期查不到】 | [release postmortem](https://volnt.itch.io/alien-shepherd/devlog/351914/release-postmortem) |
| A4 | Dipso Facto | 上市前即終止 | 6 個月的 roguelite bullet heaven 原型，開發者決定不做成完整商業版 | — | — | 無商業發行【論壇/自述；devlog 日期查不到】 | [postmortem](https://kcpm.itch.io/dipso-facto/devlog/671186/postmortem-dipso-facto) |
| A5 | The Last Humble Bee | 結果未知（列為線索） | solo（Jacob Weersing）的 survivors-like，他的第二款 Steam 遊戲 | US$4.99 | 約 3,000（第一款遊戲約 500）【論壇/自述】 | 撰文時銷售「TBD」；之後結果查不到 | [Game Developer postmortem](https://www.gamedeveloper.com/business/the-last-humble-bee-postmortem-staying-sane-in-solo-development) |
| A6 | Pathfinder: Gallowspire Survivors | (3) 授權 IP、評價褒貶不一 | BKOM Studios；EA 2023-09-14 → 1.0 2024-04-04 | 查不到 | 查不到 | Steam 整體評價 Mixed，559 則（快照日期不明，檢索日 2026-12-08）【官方】 | [Steam](https://store.steampowered.com/app/2388460/Pathfinder_Gallowspire_Survivors/)、[Paizo](https://paizo.com/community/blog/v5748dyo6siiu)、[SVG review](https://svg.com/1394982/pathfinder-gallowspire-survivors-review) |
| A7 | Renfield: Bring Your Own Blood | (3)(4) 電影授權＋發行商，成績平平 | Mega Cat Studios／Skybound Games；EA 2023-04 → 正式版 2023-09-20 | US$4.99（上市特價 US$3.74；2024-10 曾見 US$1.69） | 查不到 | SteamDB：663 正面／177 負面（78.9%，共 840 則；另一快照 822 則）；歷史同時在線高峰 339 人（2023-10-14）【第三方估計・追蹤值；快照日期不明】。官方銷量查不到 | [SteamDB](https://steamdb.info/app/2354600/charts)、[Skybound](https://skybound.com/games/renfield/renfield-bring-your-own-blood-available-now-3-74-limited-time)、[Slickdeals](https://slickdeals.net/f/17838963-renfield-bring-your-own-blood-pc-digital-download-1-70) |
| A8 | Whisker Squadron: Survivor | (5)(6) 長 EA、混合型，尾端極弱 | Flippfly；Kickstarter 募得 US$57,693（1,300+ 支持者，目標 US$30,000），之後拆成兩款遊戲；EA 2023-08-21 → 1.0 2025-02-21（同步 PS5） | 查不到 | Raijin 估 48,180（非上市時）【第三方估計】 | Steam「Mostly Positive」480 則（快照日期不明）【官方】；Raijin（2026-07-23）：549 則 78%、估 12.9K 套、估毛營收 US$155.1K（中等信心）、當月平均每日 1 人在線【第三方估計，誤差可能很大】 | [Wikipedia](https://en.wikipedia.org/wiki/Whisker_Squadron:_Survivor)、[Raijin](https://raijin.gg/app/2140100/Whisker_Squadron_Survivor)、[Tone Madison](https://tonemadison.com/articles/whisker-squadron-survivor-takes-aim-at-its-pain-points/) |
| A9 | Grind Survivors | (4)(7) 發行商支援、開局強、評價下滑 | Pushka Studios／發行商 Assemble Entertainment（自述為「第一個自有專案」）；上市日查不到 | 查不到 | 65K（之後 >100K）【論壇/自述，LinkedIn，未標日期】 | 上市約 3 個月：全平台近 100,000 套；好評率由上市時 89% 降到約 70–71%【論壇/自述】。Steam 商店頁：Mostly Positive 1,270 則、近期評價 Mixed（快照日期不明）【官方】。Raijin（2026-07-22）：估 Steam 35.8K 套、願望清單 47,064【第三方估計】 | [LinkedIn 1](https://ua.linkedin.com/in/vlada-pyanik)、[LinkedIn 2](https://ua.linkedin.com/in/alexey-z-469461145)、[Steam](https://store.steampowered.com/app/3816930)、[Raijin](https://raijin.gg/app/3816930/Grind_Survivors) |
| A10 | Temtem: Swarm | (3) 自有 IP 衍生作；**不算失敗**，列為「尾端衰退」對照 | Crema；EA 2024-11-13 → 1.0 2026-04-02 | 查不到 | 查不到 | EA 期間銷量破 100,000（2025-03 報導）【媒體，轉述官方】；同時在線高峰約 2,806（2024-11）；月平均在線由 163（2026-05）降到 33（2026-11）【第三方估計・追蹤值】；英文評論 1,240 則 77% 正面，各站總數約 2,200–2,800 則【官方/第三方，快照日期不明】 | [GamingOnLinux 2025-03](https://www.gamingonlinux.com/2025/03/temtem-swarm-recently-hit-100k-sales-and-a-big-update-is-out-now/)、[SteamDB](https://steamdb.info/app/2510960/charts/)、[SteamPeaks](https://steampeaks.com/app/2510960/temtem-swarm) |
| A11 | Soulstone Survivors | (5) 長期 EA（僅評論者意見） | 查不到 | 查不到 | 查不到 | Jeff Vogel 稱其「還行」，但提醒已在 EA 很久；無數字 | [Bottom Feeder](https://bottomfeeder.substack.com/p/the-fast-life-and-fiery-death-of) |
| A12 | Dream Warrior（**非本類型**：回合制 RPG；僅作「第一款小遊戲」基準） | (2) | High Tower Games（Robert），由 game jam 作品延伸 | US$4.99（itch 最低價） | 167【論壇/自述】 | Steam 107 套、毛營收 US$486、未轉換願望清單 418（一則搜尋摘要；另一則未能重現）【論壇/自述；日期查不到】 | [postmortem](https://high-tower-games.itch.io/dream-warrior/devlog/860725/dream-warrior-postmortem) |

### 各案例：開發者／評論者說出了什麼問題

- **PUTRID SHOT ULTRA**【論壇/自述，2022-11 與約 2023-11；搜尋摘要】：開發者自評「上市時不到 2,000 個願望清單仍然很低」；早期銷售高峰來自願望清單轉換；Steam Next Fest 是「CP 值最高」的管道（約 300 個願望清單，除了報名之外零投入）；Reddit 貼文對願望清單幫助不大，但對取得回饋有用；首月約 300 套已「超出預期」— [postmortem](https://abhisundu.github.io/posts/psupostmortem/)、[一年後](https://abhisundu.github.io/posts/yearofpsu/)
- **Archetype and the Four Winds of Hell**【論壇/自述，2025-01-10；搜尋摘要】：開發者認為 343 個願望清單「不多」，主張「願望清單不是銷售」，約一半的銷售來自從未加入願望清單的人；引用 Steam 文件說明願望清單幾乎不影響演算法曝光，只影響 Popular Upcoming 與通知信。另一篇 devlog 承認：專案源自 2023 年「每月一個原型」計畫，之前的專案也都超時，這款則範圍擴大（2D 轉 3D、加入多個模式）— [retrospective](https://serfofcinder.itch.io/archetype-portal-to-hell/devlog/866477/a-retrospective)、[timelines](https://serfofcinder.itch.io/archetype-portal-to-hell/devlog/831119/whats-the-deal-with-development-timelines)
- **Pathfinder: Gallowspire Survivors**【媒體；搜尋摘要】：SVG 的 EA 評測標題即為「Not Enough Pathfinder In Your Pathfinder」，給 7/10，肯定核心循環「令人上癮」，批評 UI 打磨不足與 IP 風味太薄。官方原計畫只在 EA 停留「幾個月」，實際約 7 個月（2023-09-14 → 2024-04-04）；1.0 加入社群要求的功能、UI 改善、平衡與 Steam Deck 相容。1.0 之後是否仍更新：查不到 — [SVG](https://svg.com/1394982/pathfinder-gallowspire-survivors-review)、[PC Gamer](https://pcgamer.com/gallowspire-survivors-a-mash-up-of-pathfinder-and-vampire-survivors-comes-to-steam-early-access-on-september-14)、[Paizo](https://paizo.com/community/blog/v5748dyo6siiu)
- **Renfield: Bring Your Own Blood**：沒有查到 Mega Cat 或 Skybound 對成績的任何說法，也沒有查到負評內容。可確認的只有：電影授權、US$4.99、同時在線高峰 339 人、約 820–840 則評論（來源見表）。
- **Whisker Squadron: Survivor**：沒有查到 Flippfly 的銷售事後檢討。Tone Madison 有一篇以「針對自身痛點動刀」為題的報導（內容未取得；日期查不到）— [Tone Madison](https://tonemadison.com/articles/whisker-squadron-survivor-takes-aim-at-its-pain-points/)
- **Grind Survivors**【論壇/自述，LinkedIn；搜尋摘要】：團隊公開承認好評率從 89% 掉到約 70–71%，並表示計畫「修復評價」、持續更新並製作第一個大型 DLC。評價下滑的具體原因（負評在罵什麼）：查不到 — [LinkedIn](https://ua.linkedin.com/in/alexey-z-469461145)、[LinkedIn](https://ua.linkedin.com/in/vlada-pyanik)
- **Temtem: Swarm**：沒有任何來源稱其商業失敗；Crema 是否裁員：查不到。能確認的只是「2026-04 推出 1.0 之後七個月，月平均在線已降到 33 人」— [SteamPeaks](https://steampeaks.com/app/2510960/temtem-swarm)

### 失敗類型涵蓋情況
| 指定類型 | 是否找到實例 |
|---|---|
| (1) 純複製品淹沒在人群中 | **查不到**確認為 survivors-like 的第一手案例；A2、A3 的類型未確認 |
| (2) 做得不差但行銷/願望清單不足 | A1（相鄰類型）；第 4 節的 Cozy Space Survivors 是「品質好、幾乎零行銷 → 小而正」的版本 |
| (3) 授權 IP 表現平平 | A6、A7 有數字；A10 不算失敗 |
| (4) 發行商/較大預算而令人失望 | A7、A9 只有間接證據；沒有任何發行商承認失望的說法：查不到 |
| (5) EA 被放棄或卡住 | **查不到**被放棄的實例；A8（EA 18 個月）、A11（評論者意見）僅為長 EA |
| (6) 混合型的賣點沒打中 | **查不到**有開發者自述的案例；A8 僅為我的推論 |
| (7) 開局強、評價崩落 | A9（89% → 約 70%，近期 Mixed） |

### Inferences
- 【推論】A1/A2/A3/A12 四個「極小上市」的共同點是上市時願望清單 80–620、沒有既有受眾，首月銷量 11–300 套。這與類型無關，是「沒人知道這款遊戲存在」的問題；類型只決定了天花板。
- 【推論】授權 IP（Pathfinder、Renfield）在這個類型裡換到的大約是 500–850 則評論，並沒有超過同價位的原創作品（對照第 4 節 Karate Survivor 2,873 則、Achilles: Survivor 約 1,400–1,600 則）。評測對 Pathfinder 的批評正是「IP 只是貼皮」。
- 【推論】Whisker Squadron: Survivor 是「Kickstarter → 拆成兩款 → EA 18 個月 → 估計毛營收約 US$155K」的軌跡；若該估計接近事實，對一個有前作的工作室而言，多年投入的回報偏低。但估計值誤差可能很大，且沒有開發者說法佐證。
- 【推論】Grind Survivors 顯示「上市時 65K 願望清單＋發行商」也擋不住上市後好評率掉近 20 個百分點；對小團隊的含意是：上市後的平衡/內容/錯誤修復能量是評價能否守住的變數，而兼職團隊在這點上最弱。

### Gaps
- Reddit（r/gamedev、r/IndieDev、r/SoloDevelopment、r/godot）上的 survivors-like 失敗自述：兩次針對性搜尋都沒有命中，之後額度用盡。查不到 ≠ 不存在。
- A5 The Last Humble Bee 的實際銷售、A2/A3 的遊戲類型、A6–A9 的負評主題、任何 YouTube devlog 事後檢討：查不到。
- 指定線索中 Warhammer 等其他 IP 衍生作：未及搜尋，查不到。

---

## 3. 反覆出現的失敗原因（依證據強度與對本專案的相關性排序）

| 排名 | 原因 | 支持案例與量化證據 | 證據性質 |
|---|---|---|---|
| 1 | **沒有一眼可辨的差異點，被當成換皮** | HTMAG：三款主力占 >75% 市占、寡占擋住新進者一年多；「玩家能辨識換皮 sprite 遊戲」；開發者引言「要嘛極高精緻度，要嘛 pivot」。供給：2026 年前九個月 329 款發行＋753 款排隊。Galante：「得在數百款中脫穎而出」。Pathfinder 被評「IP 風味太薄」 | 分析者數據＋引言（有證據）；但沒有任何失敗開發者親口說「我輸在沒差異」 |
| 2 | **上市時願望清單太少／沒有既有受眾** | A1：620 → 3 週 285 套；A2：343 → US$134（待核）；A3：80 → 11 套；A12：167 → 107 套。A1 開發者自評 <2,000 即偏低 | 開發者自述數字（有證據，但 n 小、且 A2/A3/A12 類型不符或未確認） |
| 3 | **US$5 價格天花板 → 就算「成功」單位經濟也差** | Vogel 的價格上限論；本檔所有查到價格的案例都是 US$4.99（Renfield、Karate Survivor、Achilles: Survivor、The Last Humble Bee）。Cozy Space Survivors：一年 US$14,604，開發者自述只能留下約 40% | 分析者意見＋定價事實＋一筆自述營收 |
| 4 | **品質門檻上升：不再是「快速出貨就贏」** | HTMAG 2026-05 的明確結論；Vital Shell 是靠上市後口碑（Overwhelmingly Positive）而非聲量 | 分析者結論（有個案支持） |
| 5 | **範圍膨脹／時程失控** | A2：「每月一個原型」→ 約 17 個月，2D 轉 3D、加模式；A8：募資後拆成兩款、EA 18 個月；Pathfinder：EA「幾個月」→ 約 7 個月 | 開發者自述＋公開時程（有證據）；時程與銷售失敗的因果為【推論】 |
| 6 | **上市後撐不住：評價下滑、尾端快速歸零** | A9：89% → 約 70%，近期 Mixed；A10：1.0 後七個月月均在線 33；A8：平均每日 1 人 | 自述＋追蹤值（現象有證據；原因查不到） |
| 7 | **以為 IP 或發行商是保險** | A6（Mixed 559 則）、A7（約 840 則、高峰 339 人） | 公開數據（有證據）；「失望」與否無官方說法 |
| 8 | **把願望清單當銷售、轉換預期失準** | A2 開發者：「願望清單不是銷售」；非本類型旁證：一款生存建造遊戲 1.0 上市失利九個月後才發現 Steam 從未寄信給 13 萬名願望清單用戶（[PC Gamer](https://www.pcgamer.com/games/survival-crafting/9-months-after-its-1-0-launch-flopped-an-indie-dev-just-learned-that-steam-never-emailed-the-130-000-people-who-wishlisted-its-game)，日期查不到，搜尋摘要） | 自述＋媒體 |
| 9 | **毛營收 ≠ 到手收入** | Cozy Space Survivors 自述留下約 40%；非本類型旁證（遊戲類型查不到）：兩款 Steam 遊戲 135,000 套、US$560,000 毛營收，共同創作者每年實拿約 US$15,000，原因為中國區高退款率、Steam 30% 抽成與發行商分潤（[Tom's Hardware](https://www.tomshardware.com/video-games/pc-gaming/two-steam-games-generated-usd560-000-across-135-000-sales-but-the-co-creator-only-took-home-usd15-000-annually-high-chinese-refund-rates-steams-30-percent-fee-and-publisher-cuts-eat-most-of-the-profit-leaving-the-co-creator-driving-a-2012-mazda)，日期查不到，搜尋摘要） | 自述＋媒體 |

**任務指定但本次完全沒有找到證據的原因（不代表不重要，只是查不到）**：商店頁/capsule 不佳、太晚或沒有 demo、上市時機撞上類型大作或大特賣、大量敵人時的效能與手感、meta 進度太農、EA 更新中斷、團隊倦怠或拆夥、過度依賴單一爆紅貼文、在地化失誤、AI 美術反彈。這些在本檔中**不能**被引用為「有證據支持」。

**因果推理（短）**
- 【推論】原因 1、3、4 是類型層級的結構問題：寡占＋低價＋品質門檻上升，使得「普通水準的 survivors-like」期望值很低；原因 2 則是所有小遊戲共通的問題。兩者相乘，就是 A1–A3 那種首月 11–300 套的結果。
- 【推論】反例也存在且有數字：Vital Shell（上市前只算 Silver 級，仍 >1,500 則壓倒性好評）與 Cozy Space Survivors（1,696 願望清單、幾乎零行銷，首月 1,608 套、99% 好評）。兩者共同點是**範圍小而聚焦、玩家滿意度極高**，而不是行銷強。這支持「在這個類型，上市後口碑比上市前聲量更關鍵」，但樣本只有兩個。
- 【開發者推測，非證據】A2 開發者把結果歸因於願望清單少；他並沒有（摘要中也看不出）檢驗遊戲本身的吸引力，這屬於開發者自己的解讀。

---

## 4. 對照：小團隊的「中間層」結果

### Takeaway
唯一查到完整數字的 1 人、Godot、業餘時間案例是 Cozy Space Survivors：約 650 小時、1,696 個願望清單、一年 US$14,604、作者自述留下約 40% 且「不足以全職」。指定要查的其他中間層案例（20 Minutes Till Dawn 等）都沒有查到。

### 案例表 B（全部為搜尋摘要）

| # | 遊戲 | 團隊／引擎／開發量 | 價格 | 願望清單 | 結果（日期・標記） | 行銷做了什麼 | 作者怎麼評價 | 來源 |
|---|---|---|---|---|---|---|---|---|
| B1 | **Cozy Space Survivors** | solo（Simon，simonschreibt）；Godot；約 650 小時；2024-05-03 上市 | 查不到 | 上市時 1,696【論壇/自述】 | 約一個月：1,608 套、58 筆退款、128 則評論 99% 正面；首月 US$3,741；一年 US$14,604；退款率 3.9%【論壇/自述，2024-05 與約 2025-05】 | 「基本上沒有真正的行銷」（GamingOnLinux 語）；上市後最大的銷售高峰來自 BulletHeaven2-Fest 與一位實況主（Dex）；直接把遊戲送到 Steam Curator 頁面（不需要給 key） | 原本預期只轉換 10%（約 160 套），遠超預期；但「如果我是全職獨立開發者，這樣的銷售不夠」；一年營收中自己能留約 40% | [GamingOnLinux 2024-05](https://www.gamingonlinux.com/2024/05/the-cozy-space-survivors-post-release-update-has-some-simple-lessons-for-indie-devs)、[作者部落格](https://simonschreibt.de/?p=10395)、[Godot 論壇](https://forum.godotengine.org/t/cozy-space-survivors/34670?page=5) |
| B2 | **Vital Shell** | 「第一次做遊戲的開發者」；人數、引擎、開發時間查不到 | 查不到 | 商店頁上線時 240；上市當日 17,826【自述數據，經 HTMAG 發表】 | >1,500 則評論、Overwhelmingly Positive（2026-05-19）【官方數據，經 HTMAG】 | 上市前沒有在 Reddit 或社群爆紅，指標多半只到 Silver 級；上市後靠口碑 | 開發者本人說法查不到；HTMAG 稱其為類型仍可行的證明 | [HTMAG 2026-05-19](https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/) |
| B3 | Karate Survivor（**工作室作品**，團隊人數查不到；非 1–3 人） | Alawar；2024-08 開放 playtest → 2024-10-30 上市 | US$4.99（上市兩週 -10%） | 查不到 | 英文評論 936 則 Very Positive；另一快照總計 2,873 則 Very Positive（快照日期不明）【官方】；近兩週高峰 2,846 人（ITAD，日期不明）【第三方估計・追蹤值】 | 上市前開放 Steam playtest | 查不到 | [新聞稿](https://gamedeveloper.com/press-release/1980s-action-movies-meets-melee-roguelike-martial-arts-in-karate-survivor-available-today-on-pc)、[Steam](https://store.steampowered.com/app/3027930/Karate_Survivor/)、[ITAD](https://isthereanydeal.com/game/karate-survivor/info/) |
| B4 | Achilles: Survivor（**工作室作品**；既有遊戲的衍生作） | Dark Point Games；EA 2025-01-29 → 1.0 2025-07-29（同步主機）；EA 期間修掉 863 個 bug【官方 patch notes】 | US$4.99 | 查不到 | Steam Very Positive 1,380 則（快照日期不明）【官方】；Raijin（2026-07-28）：1,602 則 83%、估 37.1K 套、估毛營收 US$220.7K；SteamData.AI（未標日期）：89.03K 套、US$425.83K【第三方估計，兩者差約 2 倍】 | 查不到 | 查不到 | [Raijin](https://raijin.gg/app/2922410/Achilles_Survivor)、[SteamData.AI](https://steamdata.ai/game/2922410)、[Gematsu](https://gematsu.com/2025/01/achilles-survivor-launches-in-early-access-on-january-29)、[SteamDB patch notes](https://steamdb.info/patchnotes/19388334) |

A7 Renfield（約 840 則）、A8 Whisker Squadron: Survivor（約 480–549 則）、A10 Temtem: Swarm（約 2,200–2,800 則）以評論數而言也落在「中間層」，但都不是 1–3 人兼職團隊的成本結構，已列於表 A。

### 指定線索的查證狀態
- **20 Minutes Till Dawn、Nomad Survival、Bounty of One、Spirit Hunters: Infinite Horde、Rogue: Genesia、Army of Ruin、Time Wasters、Void Scrappers、Geometry Arena、Picayune Dreams、Disfigure、Bio Prototype、Pesticide Not Required：全部查不到**（搜尋額度在查到它們之前用盡）。團隊、開發時間、價格、評論數、行銷方式、財務自評皆無來源。
- 【記憶，未查證】（僅供後續查證時當起點，**不可引用為事實**，且刻意不附數字）：20 Minutes Till Dawn 為 solo 開發者 flanne 作品，2022 年以約 US$3 進入 EA；Nomad Survival、Void Scrappers、Time Wasters、Geometry Arena、Rogue: Genesia 印象中皆為 solo 開發；Army of Ruin 出自兩人工作室；Picayune Dreams 為三人團隊並有小型發行商；Disfigure 在 Steam 上為免費遊戲（因此不適合作為付費營收對照）。
- 【媒體】Jeff Vogel 把 Brotato 與 20 Minutes Till Dawn 列為「值得那個低價」的複製品（搜尋摘要）— [Bottom Feeder](https://bottomfeeder.substack.com/p/the-fast-life-and-fiery-death-of)
- 另有一篇 Graveyard Gunslingers 的行銷心得（只取得標題，數字查不到）— [OP Game Marketing Substack](https://opgamemarketing.substack.com/p/forging-an-indie-success-marketing)

### Inferences
- 【推論】Cozy Space Survivors 的時薪：US$14,604 × 約 40% ≈ US$5,840；÷ 約 650 小時 ≈ **US$9/小時**（只算上市前工時，且只算第一年）。以本專案假設匯率（約 NT$32/US$）約 NT$187,000，是本團隊現金預算的 6–9 倍，但遠低於兩個人的時間成本。
- 【推論】該案例首月每套實收約 US$2.33（3,741 ÷ 1,608；不確定是毛額或淨額），推測定價在 US$3 上下。評論/銷量比約 1:12.6（128 ÷ 1,608），遠高於常見的 1:30–50 經驗值【記憶，未查證】——低價、小而滿意度高的遊戲不適用通用換算。
- 【推論】首年/首月營收倍數：Cozy Space Survivors 約 3.9 倍（14,604 ÷ 3,741），PUTRID SHOT ULTRA 套數約 2.8 倍（840 ÷ 約 300）。與 GameDiscoverCo 個案（Core Defense）引用的「第一年約為首週營收的 2–5 倍」經驗法則方向一致（[GameDiscoverCo](https://newsletter.gamediscover.co/p/case-study-making-core-defense-a)，搜尋摘要；注意該法則的基準是首週而非首月）。
- 【推論，重要但未查證的前提】Cozy Space Survivors 的作者是知名的遊戲 VFX 美術與部落客，原本就有追蹤者【記憶，未查證】。「幾乎零行銷仍有 1,696 願望清單」對沒有既有受眾的團隊可能不可複製。
- 【推論】兩個正面案例（B1、B2）都偏向「單一核心、範圍小」。HTMAG 明確把 Vital Shell 的成功部分歸因於沒有混太多類型——這對本專案的混合型假設是一個需要正面回應的反證。

### Gaps
- 1–3 人團隊、300–5,000 則評論區間的案例只確認了 1–2 個（B1；B2 人數未知）。「值不值得」的自述只有 B1 一筆。
- 2025–2026 年的新中間層案例（Vital Shell 以外）：查不到。

---

## 5. 兼職／第一款商業遊戲的證據

### Takeaway
本次只找到零散的個案數字，沒有找到任何關於「兼職團隊完成率」「首款遊戲營收中位數」的統計來源；個案顯示沒有受眾的首款小遊戲常見結果是首月數十到三百套，時程則常是原計畫的數倍。

### Cited Findings
- 【論壇/自述】一位兼職 solo 開發者公開記錄：商店頁上線後 14 天取得 148 個願望清單（目標 150），第二週動能明顯下滑（日期查不到；非本類型；搜尋摘要）— [Gamasutra/Game Developer](https://gamasutra.com/design/shy-of-150-a-part-time-solo-dev-s-first-two-weeks-of-collecting-steam-wishlists-)
- 【論壇/自述】第一款 Steam 遊戲的實例：PUTRID SHOT ULTRA 620 願望清單 → 首月約 300 套 → 一年約 840 套（2022–2023；搜尋摘要）— [來源](https://abhisundu.github.io/posts/yearofpsu/)
- 【論壇/自述】第一款遊戲的實例：Alien Shepherd 80 願望清單 → 11 套、US$46（日期查不到；搜尋摘要）— [來源](https://volnt.itch.io/alien-shepherd/devlog/351914/release-postmortem)
- 【論壇/自述】時程：Archetype 的開發者原訂 2023 年每月做一個原型，其中一個原型自 2023-07 起做到約 2024-12 才上市，且自述先前專案也都超時（2025-01；搜尋摘要）— [來源](https://serfofcinder.itch.io/archetype-portal-to-hell/devlog/831119/whats-the-deal-with-development-timelines)
- 【論壇/自述】第二款比第一款好：The Last Humble Bee 的作者第一款上市時約 500 願望清單，第二款（survivors-like）約 3,000（日期查不到；搜尋摘要）— [Game Developer](https://www.gamedeveloper.com/business/the-last-humble-bee-postmortem-staying-sane-in-solo-development)
- 【論壇/自述】主動止損的實例：Dipso Facto 做了 6 個月原型後決定不進入完整製作（日期查不到；搜尋摘要）— [來源](https://kcpm.itch.io/dipso-facto/devlog/671186/postmortem-dipso-facto)
- 【論壇/自述】Cozy Space Survivors：約 650 小時完成並上市（2024-05；搜尋摘要）— [來源](https://simonschreibt.de/?p=10395)

### Inferences
- 【推論】本團隊每年可投入約 780–1,040 人時（15–20 人時/週 × 52 週）。從現在（2026-12）到 2027 年底約 55 週 ≈ 825–1,100 人時；若 2027 年中就上市只有約 420–560 人時（皆不含已投入原型的時間）。也就是 Cozy Space Survivors（一名資深從業者、刻意做小，約 650 小時）的 0.65–1.7 倍。兩人協作有溝通成本、且原型是「戰鬥＋塔防/建造＋移動要塞＋日夜循環」四個系統，這個工時預算**不足以**把四個系統都打磨到 HTMAG 所說的品質門檻。
- 【推論】「第二款比第一款好很多」（500 → 3,000 願望清單）與「6 個月止損」兩個個案，都與 Zukowski 一貫的「先快速做小遊戲」主張方向一致；但本次未能取得 Zukowski 原文與任何統計，所以這只是個案層級的支持。

### Gaps
- Zukowski／HTMAG 關於「首款遊戲營收中位數」「make small games fast」「1,000 則評論基準」的原文與數字：查不到（查詢未被執行）。【記憶，未查證】：他長期主張新手應連續快速出數款小遊戲、把 1,000 則評論視為「真正進入 Steam 市場」的門檻；具體中位數金額我不確定，故不填。
- Simon Carless／GameDiscoverCo 對「可行類型裡的小遊戲能否穩定拿到小成績」的評論與中位數：查不到。
- 兼職/業餘團隊的完成率、計畫工期 vs 實際工期的統計：查不到。

---

## 6. 類型污名、AI 美術

### Takeaway
「又一個 Vampire Survivors 複製品」的反感在玩家留言與分析者評論中都看得到，但本次沒有查到它對評論分數、媒體或實況主意願的量化影響；AI 美術反彈在本類型的具體案例完全查不到。

### Cited Findings
- 【玩家評論】Steam 討論區與 itch.io 留言出現對複製品數量的負面情緒，例如「我看過的大多數都爛得可以」「玩了太多爛的 vampire survivors 複製品，讓我對一個專案失去信心」（日期查不到；搜尋摘要未指明各句出自哪一則）— [Steam 討論](https://steamcommunity.com/app/1794680/discussions/0/6266252158288773561)、[itch 留言 1](https://itch.io/post/11738551)、[itch 留言 2](https://itch.io/post/9100773)、[itch 留言 3](https://itch.io/post/9010596)
- 【媒體】Poncle 表示曾出現大量「真正的複製品」（偷用程式碼、素材、數據與進度設計），迫使他們提早推出手機版（2022 年前後；搜尋摘要）— [Kotaku](https://kotaku.com/vampire-survivors-free-iphone-steam-mobile-smartphone-1849955308)
- 【媒體/分析】HTMAG：玩家似乎能辨識出看起來像 Brotato 或 Vampire Survivors 的換皮 sprite 遊戲（2025-11 至 2026-05；搜尋摘要）— [HTMAG](https://howtomarketagame.com/2025/11/12/the-cycle-of-a-hit-genre/)
- 【媒體】反向觀點：AV Club 有專文主張「請多來點 Vampire Survivors 複製品」，GameGrin 也有文章談「複製品的重要性」（只取得標題；日期查不到）— [AV Club](https://avclub.com/game-theory-deep-rock-galactic-survivor-1851336446)、[GameGrin](https://cdn.gamegrin.com/articles/vampire-survivors-greatest-achievement-and-the-importance-of-clones)

### Inferences
- 【推論】污名的實際作用點比較可能在「第一眼」（capsule、截圖、預告片前 5 秒看起來像不像換皮），而不是在已經買了的玩家的評論裡：本檔所有小案例的好評率都不差（Cozy Space Survivors 99%），問題是沒人點進來。

### Gaps
- 2025–2026 年污名對媒體/實況主興趣的影響：查不到。
- AI 生成美術在 survivors-like 上引發負評或退款的具體案例：查不到。

---

## 7. survivors-like × 塔防／基地建造 混合體（順帶記錄）

- **本次沒有查到任何這類混合體的失敗案例或事後檢討。** 查不到。
- 【媒體/分析】唯一相關的有來源說法是反向的：HTMAG 認為 Vital Shell 成功的原因之一是專注、沒有混入太多其他類型（2026-05-19；搜尋摘要）— [HTMAG](https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/)
- 【論壇/自述，經 GameDiscoverCo】塔防 × roguelike（非 survivors-like）的 solo 正面案例：Core Defense 首週毛營收 US$20,186，幾個月內賣出的套數幾乎等於累積的願望清單數（日期查不到，【記憶，未查證】約 2020 年；搜尋摘要）— [GameDiscoverCo](https://newsletter.gamediscover.co/p/case-study-making-core-defense-a)
- 【記憶，未查證】可交給負責混合體的研究者查證的線索（不附數字）：Achilles: Survivor 印象中帶有在場上蓋建築的機制；Heretic's Fork 是 bullet heaven × 塔防 × 牌組構築；Monsters are Coming! Rock & Road（2025）印象中是「保護一座移動中的城市」的 tower survivor，與本專案的移動要塞概念最接近，其實際成績與評價值得優先查。

---

## (a) 矛盾與不確定

1. **Bullet Heaven 達 1,000 則評論的比例：13.1% vs 10.4%。** 兩者都出自 steampageanalyzer（niche index vs Action Roguelike 頁的子類型表，後者樣本 77 款）。樣本定義不同，未能開頁確認。— [niches](https://www.steampageanalyzer.com/niches)、[action-roguelike](https://www.steampageanalyzer.com/niches/action-roguelike)
2. **類型規模：77 款（18 個月世代）、69＋103 款（2024＋2025 年）、1,422 款（games-stats 標籤頁）。** 三個數字無法互相對上，顯示各站篩選條件差異極大；任何「中位數」都取決於用哪個母體。— [steampageanalyzer](https://www.steampageanalyzer.com/niches/bullet-heaven)、[games-stats](https://games-stats.com/steam/?tag=bullet-heaven)
3. **Grind Survivors 銷量：** 開發團隊自述全平台近 100,000 套（LinkedIn，未標日期）vs Raijin 估 Steam 35.8K 套（2026-07-22）。可能因平台範圍不同，也可能是估計誤差。願望清單：自述 >100K vs Raijin 估 47,064。評論數：商店頁 1,270 vs 另一追蹤站 1,375（73%）。— [LinkedIn](https://ua.linkedin.com/in/vlada-pyanik)、[Raijin](https://raijin.gg/app/3816930/Grind_Survivors)
4. **Achilles: Survivor 銷量：** Raijin 37.1K 套／US$220.7K（2026-07-28）vs SteamData.AI 89.03K 套／US$425.83K（未標日期），差約 2 倍。— [Raijin](https://raijin.gg/app/2922410/Achilles_Survivor)、[SteamData.AI](https://steamdata.ai/game/2922410)
5. **Archetype 的 US$134 營收／US$2,000 外包成本：** 只出現在第一次搜尋的摘要，第二次針對性搜尋沒有重現；該遊戲是否為 survivors-like 也未確認。使用前必須開原文核對。— [retrospective](https://serfofcinder.itch.io/archetype-portal-to-hell/devlog/866477/a-retrospective)
6. **Dream Warrior 的 US$486／107 套／167 願望清單：** 同上，只在一次摘要出現；且該遊戲是回合制 RPG，不屬本類型。— [postmortem](https://high-tower-games.itch.io/dream-warrior/devlog/860725/dream-warrior-postmortem)
7. **Temtem: Swarm、Renfield、Whisker Squadron、Karate Survivor 的評論數**在不同快照間不一致（例如 Temtem 英文 1,199–1,240 則 vs 全語言 2,200–2,800 則；Karate Survivor 936 英文 vs 2,873 總計），原因是語言篩選與擷取日期不同；所有快照日期都不明。
8. **「上市前聲量重要嗎？」** Vital Shell（聲量弱仍成功，但上市日仍有 17,826 願望清單）與 A1–A3（聲量弱且失敗，願望清單 80–620）並不真的矛盾：差別在數量級與上市後口碑。但 HTMAG「玩家不期待但愛玩」的理論只建立在單一個案上。
9. **Cozy Space Survivors 的 US$14,604 是毛額還是 Steam 淨額**：摘要未說明；「留下約 40%」的計算基礎也不明。
10. **授權／衍生作是否算「失敗」**：以評論數看，Renfield、Achilles、Karate Survivor、Temtem: Swarm 都高於類型中位數；是否「不如預期」取決於各自成本，而成本與官方評價全部查不到。任務線索把它們列為疑似表現不佳，本次查證結果是：**Karate Survivor、Achilles: Survivor、Temtem: Swarm 不應被當作失敗案例引用。**

## (b) 查不到的項目

- 任何明確屬於 survivors-like、帶完整數字的 Reddit 第一手失敗事後檢討（r/gamedev、r/IndieDev、r/SoloDevelopment、r/godot、r/roguelites、r/survivorslikes）。
- YouTube devlog 事後檢討；Steam 公告中宣布停止開發的 survivors-like；被放棄的 Early Access 實例。
- 混合型賣點沒打中的自述案例；survivors-like × 塔防/基地建造的失敗案例。
- <10、<50 則評論的比例；games-stats／Gamalytic／VG Insights 的類型中位數營收；HTMAG 2026 年報告內的統計表。
- HTMAG〈Are Vampire Survivor-likes dead?〉內容；Zukowski 的首款遊戲中位數營收、1,000 則評論基準、「make small games fast」原文；Simon Carless／GameDiscoverCo 的相關評論與數字。
- 全部 13 個指定的中間層線索（20 Minutes Till Dawn、Nomad Survival、Bounty of One、Spirit Hunters: Infinite Horde、Rogue: Genesia、Army of Ruin、Time Wasters、Void Scrappers、Geometry Arena、Picayune Dreams、Disfigure、Bio Prototype、Pesticide Not Required）的任何數字；Vital Shell 的團隊人數、價格、引擎、開發時間。
- 各案例的負評主題（Pathfinder 除了一篇媒體評測外）；Grind Survivors 評價下滑的原因；Renfield、Whisker Squadron 的官方成績說法；Crema 是否裁員；Pathfinder 1.0 後是否持續更新。
- 下列失敗原因的任何證據：capsule/商店頁、demo 時機、上市時機、效能與手感、meta 進度過農、EA 更新中斷、倦怠/拆夥、單一爆紅貼文依賴、在地化失誤、AI 美術反彈。
- 兼職/業餘團隊完成率與工期統計。
- Warhammer 或其他 IP 衍生 survivors-like 的成績。
- 多數案例的價格、開發時間、引擎，以及幾乎所有 Steam 快照的擷取日期。

**若要補齊**：需要新的搜尋額度（後續訊息續查，或調高 `CLAUDE_CODE_MAX_WEB_SEARCHES_PER_SESSION`）；若要開原文，需在工作階段網路設定中允許 `www.steampageanalyzer.com`、`www.gamedeveloper.com`（以及 howtomarketagame.com、reddit.com 等）。

## (c) 對本專案的含意（推論）

以下全部為【推論】，括號內是所依據的本檔證據。

**期望值校準**
- 把「普通結果」設定為：上市時數百到約 2,000 個願望清單、首月數百到約 1,600 套、第一年毛營收約 US$1,000–15,000，到手約四成。上緣是 Cozy Space Survivors（而它的作者可能有既有受眾），下緣是 PUTRID SHOT ULTRA／Alien Shepherd。
- **現金面幾乎一定能回本，時間面幾乎一定不能。** 現金預算 US$620–930 ÷ 約 40% 到手率 ≈ 需要毛營收 US$1,550–2,325；以每套實收 US$2.3–3.5 估算約需 450–1,000 套，大約是 PUTRID SHOT ULTRA 一年的量。但約 800–1,100 人時（到 2027 年底）換到的即使是 Cozy Space Survivors 的成績，到手也只有約 US$5–7/小時。這個專案應該被當成「付費學習＋作品集＋第二款的受眾基礎」來決策（The Last Humble Bee：第一款 500 → 第二款 3,000 願望清單）。
- 預算裡要先扣掉 Steam 上架費（【記憶，未查證】每款 US$100，約占現金預算的 11–16%），剩下的錢不足以外包美術（Archetype 花了約 US$2,000 外包，據一則摘要只回收 US$134）。

**有證據支持的低成本槓桿**
- 報名 Steam Next Fest（PUTRID SHOT ULTRA：約 300 願望清單、零額外投入）。
- 報名類型主題活動：由開發商 Human Qube Games 掛名主辦的 Bullet Heaven Festival（[3.0 商店頁](https://store.steampowered.com/sale/BulletHeaven3)；Cozy Space Survivors 上市後最大銷售高峰之一來自「BulletHeaven2-Fest」）與 Steam 官方 Bullet Fest。報名條件與 2027 年是否續辦：查不到。
- 至少爭取一位類型實況主（Cozy Space Survivors 的另一個最大高峰）。
- 直接把遊戲送到 Steam Curator 頁面，不必發 key（Cozy Space Survivors 的心得）。
- 定價不要超過 US$4.99（本檔所有同類案例的價位；Vogel 的價格上限論）。
- 把資源押在「上市後玩家滿意度」而非上市前聲量（Vital Shell、Cozy Space Survivors 都是好評率極高、範圍聚焦）。

**Pre-mortem：這個團隊最可能的 5 種失敗方式**

1. **做不完，或拖到 2028 年之後才以半成品上市。** 四個系統（自動攻擊戰鬥＋塔防/建造＋移動要塞＋日夜循環）對上每年 780–1,040 人時（到 2027 年底約 825–1,100 人時）。佐證：Archetype「一個月的原型」做了約 17 個月且自述歷來都超時；Whisker Squadron 募資後拆案、EA 18 個月；Cozy Space Survivors 光是一個刻意做小的單一核心就花了 650 小時。對策方向：先定義一個 300–400 小時能上市的「單一核心」版本，並仿 Dipso Facto 預先寫下止損條件與日期。
2. **混合型賣點在 capsule 與預告片前幾秒講不清楚，結果既被當成「又一個 VS 複製品」，又比純 VS-like 更難上手。** 佐證：HTMAG 把 Vital Shell 的成功歸因於不混太多類型；「玩家能辨識換皮」；Pathfinder 被評賣點只是貼皮；而這個混合假設目前未經驗證，本次也沒查到任何同類混合體的成敗資料。對策方向：在投入內容製作前，用可玩的 demo/原型測試「移動要塞」是否真的是玩家會轉述的那一句話；測不出來就砍到只剩一個核心。
3. **上市時願望清單不到 2,000、沒有任何既有受眾，首月只賣出幾十到幾百套。** 佐證：PUTRID SHOT ULTRA（620 → 285 套/3 週）、Archetype（343）、Alien Shepherd（80 → 11 套）；兼職開發者兩週只累積 148 個願望清單的個案。對策方向：商店頁儘早上線、排進 Next Fest 與類型 Fest、接觸實況主；並接受這仍可能不夠。
4. **品質與手感達不到 2026–2027 年的門檻，上市後評價守不住。** 佐證：HTMAG「已不是 quick-win 類型」「要極高精緻度或 pivot」；Grind Survivors 即使有發行商與 65K 願望清單，好評率仍從 89% 掉到約 70%；兼職團隊上市後的修補能量最弱。零美術預算、Godot 在「大量敵人＋大量建築」同屏時的效能（本次查不到證據，純屬我的顧慮）都會放大這個風險。對策方向：把敵人數量、建築數量與特效密度當成預算項目，及早做效能壓力測試；範圍寧小勿雜。
5. **就算一切順利，也只落在類型中位數附近（數十到一兩百則評論、數千美元），而 2027 年的貨架比現在更擠。** 佐證：中位數 75 則且可能高估；2026 年前九個月 329 款發行＋753 款排隊；三款主力占 >75%；US$5 價格天花板；到手僅約四成。這不是執行失誤，而是基準率——團隊應在開工前就決定這樣的結果是否仍然「值得」，並把它寫下來，避免沉沒成本驅動的延長戰。

**給後續代理的提醒**：本檔的負面結論（類型擁擠、中位數低、小上市的數字）有多個獨立來源支持；正面校準（中間層案例）只有 1–2 個樣本，且指定線索全未查證。在補查之前，不要用本檔去支持任何「小團隊可以穩定拿到 N 則評論」的說法。

---

## 第二輪補查｜中間存檔（2026-12-08，第 1–18 次搜尋；尚未整合進上文，最終版會併入各節）

全部為搜尋摘要，未開原頁。

**第一手失敗自述（新）**
- 【論壇/自述】r/gamedev 2024-09-04〈My brother and I published our first game on…〉：兩人團隊（兄弟）、第一款遊戲、twin-stick shooter；Steam Next Fest 前 160 願望清單 → Fest 後 400 → 上市時 550；上市一週賣出 40 套、淨收入 US$166；作者說玩家把它當成「又一個 Vampire Survivors 複製品」，雖然他們自認不是。遊戲名稱、價格：查不到（搜尋摘要）— [reddit 鏡像](https://axebps-redlib.hf.space/r/gamedev/comments/1f8ynlu/my_brother_and_i_published_our_first_game_on)
- 【論壇/自述】r/gamedev 2024-02-28〈How it feels to read the average postmortem on…〉：一篇 VS 風格遊戲的事後檢討把失敗歸咎於行銷不佳，留言反駁「只要看 Steam 頁面就能立刻知道它為什麼失敗」，另有留言指獨立開發充滿倖存者偏差（搜尋摘要）— [reddit 鏡像](https://redlib.hbubli.cc/r/gamedev/comments/1b2dh67/how_it_feels_to_read_the_average_postmortem_on)
- 【媒體】Iron Mandate（Emerick Gibson；2023-03 進入 EA；Dune 風格 roguelike shooter，是否算 survivors-like 未確認）：開發者表示遊戲「fails in fundamental ways that make it hard to fix」，直接結束 EA、永久免費、轉做下一款（城市建造）（搜尋摘要；文章日期查不到）— [GamesRadar](https://www.gamesradar.com/games/roguelike/despite-positive-reviews-indie-dev-declares-their-early-access-roguelike-fails-in-fundamental-ways-makes-it-free-forever-and-moves-the-heck-on)、[PC Gamer](https://www.pcgamer.com/games/roguelike/dune-inspired-indie-roguelike-admits-it-kinda-ran-out-of-ideas-but-releases-out-of-early-access-anyway-and-goes-100-percent-free-only-so-many-things-you-can-do-that-fit-into-the-lateral-worm-cannon-mold)
- 注意：搜尋結果中 wayline.io 一系列「EA roguelike 失敗事後檢討」（Eternal Void、Dungeon Descent、Ember Spark 等）看起來是內容農場式的泛論文章，遊戲真實性無法確認，**不採用**。

**中間層／成功案例查證（新）**
- Cozy Space Survivors 價格：US$2.99，上市週 -30%；US$3,741 為 Steam 抽成與稅前【論壇/自述】— [作者部落格](https://simonschreibt.de/?p=10395)
- 20 Minutes Till Dawn（solo，flanne；「幾個月內做出」【媒體】）：2022-04-22 商店頁上線、2022-06-08 進入 EA；上市時願望清單 143,196、追蹤者 5,836；前 36 小時 110,042 套；4 天 220,523 套、退款率 2%、毛營收 US$538,035【自述數據，經 HTMAG 發表，2022-06】；Going Rogue festival 只帶來幾百個願望清單；SteamSpy 估擁有者 100–200 萬【第三方估計】；現行原價 US$4.99（曾見 US$2.99 特價）【官方】。**結論：是爆紅案例，不是「中間層」。** — [HTMAG 2022-06-14](https://howtomarketagame.com/2022/06/14/20-minutes-till-dawn/)、[HTMAG](https://howtomarketagame.com/?p=2112)、[Kotaku](https://kotaku.com/vampire-survivors-bullet-hell-roguelike-steam-hit-1849367325)、[SteamSpy](https://www.steamspy.com/dev/flanne)、[Steam](https://store.steampowered.com/app/1966900)
- Void Scrappers（solo，Alex Asvegren／8BitSkull；Defold 引擎）：2022-10-21 上市；原價 US$3.99；Very Positive 567–620 則（快照日期不明）、好評率 88.71%；games-stats 估營收約 US$43,000【第三方估計】；作者自述目的為「找到一個能兼顧創作與維生的可行利基」；之後續出 Bore Blasters、Skull Horde（2026-05 訪談）— [Defold postmortem 2022-11-24](https://www.defold.com/2022/11/24/Void-Scrappers-post-mortem/)、[Defold 2023-03-13](https://defold.com/2023/03/13/Releasing-Void-Scrappers-on-Nintendo-Switch/)、[Defold 2026-05-15](https://defold.com/2026/05/15/8BitSkull-Skull-Horde-Interview/)、[games-stats](https://games-stats.com/steam/game/void-scrappers/)、[steambase](https://steambase.io/games/void-scrappers)
- Bounty of One（OptizOnion 自發行）：SteamDB 上市日 2023-09-08；US$6.99（2026-05-26）；Very Positive 2,996 則（2,627 正面／369 負面；快照日期不明）；團隊人數、銷量查不到 — [wasdland](https://www.wasdland.com/game/bounty-of-one-1968730)、[SteamDB](https://steamdb.info/app/1968730)
- Army of Ruin（Milkstone Studios，由 Steam bundle 推定）：2023-06-08 Steam；MSRP US$7.99；英文評論 Very Positive 1,330 則（舊快照）；團隊人數、銷量查不到 — [Steam](https://store.steampowered.com/app/1918040)、[dekudeals](https://www.dekudeals.com/items/army-of-ruin?platform=all)
- Rogue: Genesia（solo，Ouadi Huard；發行 Gamersky Games）：1.0 於 2025-03-07；1.0 好評 92%、離開 EA 後同時在線近 6,000；SteamSpy 估擁有者 20–50 萬；games-stats 估營收約 US$240 萬【第三方估計】。**是爆紅案例，不是中間層。** — [gamepressure](https://www.gamepressure.com/newsroom/thousands-of-players-appreciated-efforts-of-one-developer-rogue-g/zd7ae0)、[SteamSpy](https://www.steamspy.com/dev/Ouadi+Huard)、[games-stats](https://games-stats.com/steam/game/rogue-genesia/)
- Spirit Hunters: Infinite Horde（Creature Cauldron）：EA 2022-05-25；2023 年中正式版（Game*Spark 2023-06-21 報導正式發行；dekudeals 列 2023-07-19）；MSRP US$9.99；Mostly Positive 1,534 則（快照日期不明）— [新聞稿](https://gamedeveloper.com/press-release/spirit-hunters-infinite-horde-releasing-may-25-2022)、[Game*Spark](https://www.gamespark.jp/article/2023/06/21/131343.html)、[dekudeals](https://www.dekudeals.com/items/spirit-hunters-infinite-horde)、[Steam](https://store.steampowered.com/app/1914580?l=dutch)
- Picayune Dreams（開發 Stepford；發行 2 Left Thumbs）：2023-12-04 上市；US$4.99；英文 Overwhelmingly Positive 3,426 則、全語言 4,054 則（快照日期不明）— [SteamDB](https://steamdb.info/app/2088840)、[Steam](https://store.steampowered.com/app/2088840?l=czech)
- Pesticide Not Required：2024-03-18 上市；Very Positive 470 則、94%（快照日期不明）；Prologue 版由 Jampacked Games 發行、已下架；團隊、價格查不到 — [Steam](https://store.steampowered.com/app/2479320/Pesticide_Not_Required/)
- Nomad Survival、Time Wasters、Disfigure：兩次搜尋無結果，查不到。

**基準率（新）**
- 【第三方估計，經媒體】Zukowski 以 VG Insights 資料分析 2019 年所有獨立遊戲：終身營收中位數 US$1,136（報導日 2022-11-29）；並建議第一款遊戲降低預期、多做幾款（同站另文稱以第 80 百分位約 US$34,000 為目標——僅一個二手來源，未核對）— [Game World Observer 2022-11-29](https://gameworldobserver.com/2022/11/29/median-indie-game-earnings-steam-barely-over-1000)、[GWO](https://gameworldobserver.com/?p=16807)
- 【第三方估計】Totally Human Media＋VaporLens《Steam Revenue Report》：2026 年發行的付費 Steam 遊戲毛營收中位數 US$1,728（截至 2026-09-01）；GWO 標題稱 Steam 遊戲營收中位數已連續 12 年下滑 — [mezha.ua](https://mezha.ua/en/news/steam-games-statistics-315726/)、[GWO 2026-09-01](https://gameworldobserver.com/2026/09/01/the-median-revenue-of-games-on-steam-has-been-declining-for-12-consecutive-years)
- 【第三方估計】2025 年 20,282 款 Steam 新作中近半數未達 10 則評論（steampageanalyzer，二手整理）— [steampageanalyzer](https://www.steampageanalyzer.com/blog/median-steam-game-2026)
- 【媒體】Zukowski：上市後第一個月要有 250 則評論，否則「大概不會起來」；另稱 Schedule 1 這類爆紅作是「危險的標竿」、Steam 的健康在於默默賺到數十萬美元的 hidden gems — [GamesRadar 250 reviews](https://gamesradar.com/games/steam-expert-says-devs-need-250-reviews-in-the-first-month-after-launch-or-else-its-probably-not-gonna-happen-but-admits-one-ingenious-factory-game-defied-the-odds-they-somehow-pulled-it-off)、[GamesRadar](https://www.gamesradar.com/games/hits-like-schedule-1-are-a-dangerous-bar-for-indies-steam-expert-says-that-top-potential-has-completely-warped-peoples-brains-about-what-they-should-be-making)
- 【媒體】Deep Rock Galactic: Survivor 團隊曾擔心每次 Steam Next Fest 都塞滿 survivors-like、自己的上市會被淹沒；Soulstone Survivors 在 EA 期間即累積 7,000+ 則評論（→ 不應列為失敗）— [PC Gamer](https://www.pcgamer.com/so-so-many-vampire-survivors-clones-came-out-this-year)、[GamesRadar](https://gamesradar.com/games/action/vampire-survivors-kicked-off-a-game-development-gold-rush-but-has-a-legitimately-new-genre-emerged-between-the-cash-ins)

**AI 美術（新）**
- 【媒體】Valve 自 2024 年起要求揭露生成式 AI；2025 上半年約 8,000 款新作揭露使用（2024 全年約 1,000 款）；2026-01 Valve 改寫表單，聚焦「玩家會看到的內容」；約五分之一的 Steam Next Fest demo 有 AI 揭露；媒體稱已有遊戲因商店頁 AI 揭露在上市前即遭反彈；**沒有查到任何銷售影響的量化資料**（Tim Sweeney 亦批評此政策）— [GamesRadar](https://www.gamesradar.com/games/steams-required-ai-disclosure-is-the-right-move-devs-say-gen-ai-should-be-called-out-in-games-and-support-valves-store-mandate/)、[GamingOnLinux 2026-01](https://gamingonlinux.com/2026/01/valve-tweak-steam-ai-disclosure-form-for-developers-to-clarify-its-for-content-consumed-by-players)、[Engadget](https://engadget.com/2195840/around-a-fifth-of-steam-next-fest-demos-have-a-generative-ai-disclosure)、[ScreenHub](https://www.screenhub.com.au/news/games/steam-generative-ai-games-2673234/)
- 【媒體】反例：一位 solo 開發者的第一款遊戲「儘管使用生成式 AI」，一週在 Steam 賺到 US$130 萬（遊戲名稱待查）— [GamesRadar](https://gamesradar.com/games/roguelike/a-solo-developers-first-game-made-usd1-3-million-on-steam-in-a-week-despite-gen-ai-use)

**混合體（新）**
- Monsters are Coming! Rock & Road（開發者自稱「Tower Survivor」：保護一座不斷移動的城市）：Steam Mostly Positive 1,609 則、近期 Very Positive（900 則）；另一快照 1,586 則 77%；ITAD/Fanatical 80%；Metascore 79；Steam 的 AI 評論摘要稱「需要大幅平衡與更多內容」；銷量查不到（快照日期不明）— [Steam](https://store.steampowered.com/app/2934220/)、[gamepressure](https://www.gamepressure.com/games/monsters-are-coming-rock-road/z37039)、[Fanatical](https://www.fanatical.com/en/game/monsters-are-coming-rock-and-road)、[PC Gamer](https://www.pcgamer.com/games/roguelike/this-brilliantly-strategic-roguelike-challenges-you-to-build-a-whole-city-on-wheels-and-keep-it-one-step-ahead-of-an-unending-horde-of-monsters)

**發行商／較大預算（新；非本類型旁證）**
- Luna Abyss（bullet hell FPS，**非 survivors-like**；Kwalee Labs）：2026-05 上市後不到一個月，九人團隊全數被裁；SteamDB 同時在線高峰 317；Metacritic 81 — [PC Gamer](https://pcgamer.com/games/fps/the-team-behind-bullet-hell-fps-luna-abyss-just-got-laid-off-less-than-a-month-after-the-games-release/)、[Game Informer 2026-06-16](https://gameinformer.com/2026/06/16/weeks-after-launching-luna-abyss-its-entire-development-team-at-kwalee-labs-has-been)

---

## 第三輪補查（2026-12-08；本輪第 1–30 次搜尋，預算已用盡；全部為搜尋摘要，未開原頁）

**第一手失敗／止損自述**
- 【論壇/自述，2023-09-27】Star Survivors（原名 Monday Night Missilemania，DanDoesAThing）事後檢討：專案已終止；作者把失敗部分歸因於時機——開工在 Vampire Survivors 之後，開發太慢，「數百款競品」先上市；更根本的是 2022-12 原型期之後「核心玩法一直不好玩」，無法前進；部分系統後來被重用於 twin-stick shooter 框架。無銷售數字（未上市）。— [itch devlog](https://dandoesathing.itch.io/star-survivors/devlog/612575/postmortem)
- 【論壇/自述，2024-09-04，已記於上節】兄弟檔 twin-stick 首作：550 願望清單 → 一週 40 套、淨收入 US$166，被當成 VS 複製品。
- 【媒體】Arco 開發者（Franek）自述銷售不如預期、離回本很遠，並稱下次應「做暢銷類型、在類型內謹慎創新」（類型為戰術 RPG，非本類型；日期查不到）；Bramble Royale（Slothwerks）首週 621 套、毛營收約 US$7,100（類型非 survivors-like）— [GamesRadar](https://gamesradar.com/games/strategy/dev-of-slept-on-tactical-rpg-says-it-sold-badly-despite-glowing-reviews-my-next-project-will-be-more-focused-on-does-this-sell)、[Slothwerks](https://slothwerks.substack.com/p/bramble-royale-steam-launch-retro)
- 【論壇/自述】非本類型旁證：Extraneum 一年後檢討，上市前 10,000 願望清單，約 2,400 套、扣抽成/稅/退款後約 US$12,000（日期查不到）— [itch](https://davidjalbert.itch.io/extraneum/devlog/1090186/extraneum-post-mortem-one-year-later)
- 仍查不到：被放棄且玩家反彈的 survivors-like EA 實例（只有 Iron Mandate 主動結束 EA、Soulstone 長 EA）；本輪對 Reddit 的 4 次針對性搜尋只命中上述 r/gamedev 兩篇鏡像。

**中間層／成功案例補充**
- 【媒體/自述，2026】Vital Shell：solo（Marvin Wizard），首作，兼職、保有全職工作；他選擇「可框限在約一年」的專案；2026-01-07 上市（Kotaku 稱 01-08），上市價 US$4.79、1-21 後升 US$5.99；上市 48 小時同時在線高峰 333；>1,500 則壓倒性好評 — [Notebookcheck](https://www.notebookcheck.net/Steam-launch-New-action-roguelike-RPG-lands-on-Steam-with-98-positive-reviews-and-launch-discount.1199950.0.html)、[Kotaku](https://kotaku.com/vampire-survivors-armored-core-vital-shell-mechs-2000658252)、[PC Gamer](https://pcgamer.com/a-solo-indie-developers-journey-from-youtube-tutorials-to-steams-front-page-at-one-point-i-just-physically-collapsed)、[Fix Gaming 訪談 2026-02-10](https://www.fixgamingchannel.com/vital-shell-developer-interview/)。**這是目前最貼近本團隊條件（兼職、首作、約一年、低價）的正面案例；PC Gamer 標題含「at one point I just physically collapsed」，代價面值得讀原文。**
- 【官方/第三方】Nomad Survival（The Fox Knocks，自發行）：約 2,100–2,168 則評論、84% 好評；某追蹤站估 165,370 套（評論/銷量比異常，視為上緣猜測）；價格 US$3.99 vs US$5 衝突 — [vaporlens](https://vaporlens.app/app/1929870/nomad_survival/stats/details)、[SteamDB](https://steamdb.info/app/1929870/charts)
- 【官方/第三方】Army of Ruin（Milkstone，自發行）：SteamBase 2,765 則 Very Positive；團隊人數、銷量查不到 — [SteamBase](https://steambase.io/apps/1918040)
- 【官方/第三方】Time Wasters（Proton Studio）：2025-04 為 2,482 則（2,209 正面），2026-06 為 2,599 則；類型描述不一致（有來源稱是 bullet heaven，有來源稱是廢棄物管理），團隊人數查不到 — [Steambase](https://steambase.io/games/time-wasters/reviews)、[wasdland](https://www.wasdland.com/game/time-wasters-1290330/)
- Disfigure：查不到。Picayune Dreams 團隊：查不到。
- **混合型（塔防/建造）**：Gnomes（Dystopian，兩人、約 10 個月開發；2025-04-04 上市）上市時 14,510 願望清單，毛營收 US$367,484（HTMAG 2025-08-13）；俄文標題稱開發成本約 US$700（未核對）；demo 在創作者試玩前對願望清單幫助小；作者聯絡超過 1,000 位內容創作者；【媒體】GamesRadar 稱同開發者的 VS-like Sea of Survivors「從未找到同樣動能」，Steam 412 則 Very Positive（81%）。**是塔防，非 survivors-like，但兩人、10 個月、塔防勝過同組的 VS-like，是本專案混合策略的重要對照。** — [HTMAG](https://howtomarketagame.com/2025/08/13/gnomes-tower-defense-with-10-month-dev-time-hits-367484/)、[GamesRadar](https://www.gamesradar.com/games/strategy/2-devs-spent-10-months-making-a-roguelike-tower-defense-game-and-its-soaked-up-over-usd360-000-on-steam-as-players-construct-impossibly-dense-labyrinths-for-the-gnome-gods)、[Steam Sea of Survivors](https://store.steampowered.com/app/2347940)
- Monsters are Coming! Rock & Road（Ludogram）：1,586–1,887 則（另一快照英文 1,225/全語言 2,569）、Mostly Positive 約 77–79%；Metascore 79；ITAD 同時在線高峰 3,434；銷量查不到 — [ITAD](https://isthereanydeal.com/game/monsters-are-coming-rock-and-road/info/)、[Fanatical](https://www.fanatical.com/en/game/monsters-are-coming-rock-and-road)
- Heretic's Fork：2,596–4,136 則、約 85–86%；Raijin 估 70.8K 套／US$565.8K，games-stats 估約 US$600K，VaporLens 估 267K 套／US$2.67M（差 4 倍）；商店頁類型為策略/卡牌，不能確認算 bullet heaven — [Raijin](https://raijin.gg/app/2181610/Heretics_Fork)

**失敗原因的證據（第 5 項）**
- AI 美術：【第三方估計】Ross Burton（Game Oracle）分析約 9,879 款（2025-01 至 10 月）：控制發行商、開發者經驗與類型後，揭露使用 AI 的遊戲評論數約少 53%；首月平均評論 4 vs 7；好評中位數 84.6% vs 88.3%。僅為相關性，作者自稱低品質遊戲不受影響；小團隊資源較少為混淆因素。AI 揭露比例：2024 10.9%、2025 19.9%、2026-07 30.8%。另有誤判案例（Shrine's Legacy 被誤指用 AI）。**對本團隊含意：零美術預算誘惑用 AI，但這是目前唯一的量化負面證據。** — [PC Gamer 2026-06](https://www.pcgamer.com/software/ai/data-analyst-finds-ai-stigma-on-steam-can-reduce-the-number-of-reviews-a-game-gets-by-around-53-percent-and-the-reviews-it-does-get-are-more-negative/)、[TechPowerUp 2026-06-23](https://www.techpowerup.com/350230/games-made-with-gen-ai-suffer-up-to-53-worse-sales-on-steam)
- 效能：【玩家評論，聚合】VaporLens 的評論摘要顯示 Deep Rock Galactic: Survivor、Reap and Rush、Rogue: Genesia（後期）、Malignant Survivors、RICE、Trials Survivors（越玩越卡，疑似記憶體洩漏）都有「敵人密集時掉幀」的抱怨；僅證明抱怨存在，未量化對評價或銷售的影響 — [vaporlens DRG:S](https://vaporlens.app/app/2321470/deep_rock_galactic_survivor)、[Reap and Rush](https://vaporlens.app/app/3116700/reap_and_rush)
- Demo／Next Fest 時機：【第三方估計】各分析互相矛盾（有說 demo 提早數月上線的遊戲願望清單中位數約 2.5 倍；也有說要靠近上市）；demo→願望清單中位轉換約 19.3%；Next Fest 願望清單中位數：賽前 <1,000 者 322、1,000–9,999 者 1,006、10,000–99,999 者 5,215；願望清單效益一週內回落、上市離 Fest 超過 6 個月轉換下降（某分析）；保留 demo 的遊戲評分均值 89.83 vs 84.22（疑為品質篩選）。無 survivors-like 專屬數據。— [Alinea](https://alineaanalytics.substack.com/p/wishlist-to-buyer-conversions-for)、[HTMAG 2026-06-30](https://howtomarketagame.com/2026/06/30/nobody-plays-demos-and-that-is-ok/)
- 願望清單→銷量：【第三方估計】GameDiscoverCo 稱目前中位數可能接近 0.15（1 萬願望清單 → 首週約 1,500 套）；日期與原文未核對 — [GameDiscoverCo](https://newsletter.gamediscover.co/p/the-state-of-steam-wishlist-conversions)
- 供給：【第三方估計】GameDiscoverCo：OG 之後三年約 600 款 Survivors-like 上 Steam（搜尋摘要）— [GameDiscoverCo](https://newsletter.gamediscover.co/p/charting-the-rise-of-vampire-survivors)
- 基準率：Zukowski 2019 世代中位終身營收 US$1,136；建議首作降低預期、瞄準第 80 百分位約 US$34,000（二手轉述，僅一來源，未核對）、並多做幾款（已記於上節）。另一個過濾掉低價遊戲的分析中位數約 US$4,000，另一篇約 US$17,000（母體定義不同）。— [HTMAG 2022-11-28](https://howtomarketagame.com/2022/11/28/the-median-indie-game-does-not-earn-a-whole-lot/)、[GWO](https://gameworldobserver.com/2022/11/29/median-indie-game-earnings-steam-barely-over-1000)
- 「首款遊戲的營收中位數」「兼職團隊計畫工期 vs 實際」：仍**查不到**統計；只有個案（Archetype 約 17 個月、Vital Shell 刻意框限一年）。

## 更新版收尾（第三輪後；與上文 (a)(b)(c) 衝突時以此為準）

**矛盾與不確定（新增）**
1. Gnomes 營收：GamesRadar「超過 US$360K」vs HTMAG US$367,484（毛額），另有俄文標題稱「超過 US$250K」（較早日期）；上市銷量 10,000 套/4 天（新聞稿）。口徑差異未解。
2. Sea of Survivors：GamesRadar 稱「未找到動能」，Steam 卻是 412 則 Very Positive——「失敗」只是相對 Gnomes，不是絕對失敗，不可列為失敗案例。
3. Nomad Survival 價格（US$3.99 vs US$5）與估計銷量（165K/約 2,100 則）異常。
4. Vital Shell 上市日 01-07（Notebookcheck/Steam）vs 01-08（Kotaku）。
5. Time Wasters 的類型描述不一致。
6. AI 美術 53%：相關性，非因果。
7. Demo 時機：各分析互相矛盾。
8. Monsters are Coming 價格 8.99€ vs £6.65 vs 其他；評論數 1,586–1,887。

**仍查不到**：survivors-like 的第一手 Reddit 失敗事後檢討（僅兄弟檔一篇）；被放棄的 survivors-like EA；混合型失敗案例（survivors-like × 塔防）；Gnomes 以外的混合型團隊自述；Vital Shell 完整工時與營收；Army of Ruin/Time Wasters/Disfigure/Picayune Dreams 的團隊與營收；兼職團隊完成率；首款遊戲營收中位數；Steam 類型專屬 demo 時機。

**對本專案的含意（推論，更新）**
- 【推論】最貼近的正面對照有兩個：Vital Shell（兼職 solo、約一年、US$4.79–5.99、單一核心）與 Gnomes（兩人、10 個月、塔防，毛營收約 US$367K）。共同點：範圍小、一個清楚賣點、上市後口碑好。Gnomes 也顯示「塔防端」可能比「VS-like 端」更有空間，但這只有一個案例，不能證明混合型有效。
- 【推論】AI 美術量化負面證據（-53% 評論，相關性）→ 不要把「用 AI 生美術」當作預算解法；改用程式化／極簡美術風格。
- 【推論】效能抱怨在本類型是常見評論主題 → Godot 4 下的敵人數量與建築數量壓力測試應排在內容製作之前。

**Pre-mortem（更新版，依證據強度排序）**
1. 核心不好玩或做不完：Star Survivors（核心手感不佳→終止）、Archetype（約 17 個月）、Dipso Facto（6 個月後止損）。本團隊每年約 780–1,040 人時，四個系統同時做是最大風險。
2. 賣點一句話講不清、被當成換皮：兄弟檔（550 願望清單 → 40 套，被貼 VS 複製品標籤）、HTMAG（Vital Shell 專注）。Gnomes 的反例顯示清楚的單一賣點可行。
3. 上市時沒有受眾：PUTRID SHOT ULTRA、兄弟檔、Alien Shepherd；Next Fest 中位願望清單（賽前 <1,000 者僅 322）說明小團隊的自然上限；Gnomes 靠聯絡 >1,000 位創作者。
4. 手感／效能／評價守不住：Grind Survivors 89% → 約 70%；多款 survivors-like 有掉幀抱怨。
5. 落在基準率（中位終身毛營收約 US$1–2K；Bullet Heaven 標籤中位 75 則）而團隊沒有事先定義「這樣也值得」。
