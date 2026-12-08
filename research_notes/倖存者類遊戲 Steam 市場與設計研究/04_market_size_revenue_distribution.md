# 04 市場規模、飽和度與營收分布（survivors-like / bullet heaven，Steam 買斷制，截至 2026-12-08，展望 2027）

## 0. 決策摘要（給報告撰寫者）

說明：以下全部來自搜尋結果摘要（無法開啟原始頁面，WebFetch 被擋），第三輪共用 29 次搜尋。營收數字多由評論數反推，誤差大。資料日已標；未標日者為查詢日 2026-12-08。

### (a) 關鍵發現
1. 【官方】Valve GDC 2026-03-10：2025 年有 5,863 款遊戲在 Steam 營收超過 US$100K，2,395 款超過 US$500K（約為 2020 年的兩倍）。口徑含舊作，不是新作比例，Kotaku 批評其誤導。https://www.pcgamer.com/gaming-industry/valve-says-over-5000-games-made-over-usd100k-on-steam-last-year 、https://kotaku.com/the-games-industry-reacts-to-valves-misleading-boast-about-how-more-games-are-making-money-on-steam-2000679108
2. 【官方，媒體轉述】Year in Review 2024（2025-03）：新作發行後 30 天內營收 >US$250K 的 500+ 款（+27%），>US$1M 的 200+ 款（+15%）；以 SteamDB 的 18,908 款計，US$250K 以上約 2.6%。https://gamesradar.com/games/steams-new-game-revenue-is-10x-higher-than-it-was-10-years-ago-but-only-around-200-made-more-than-usd1-million-in-their-first-30-days 。Year in Review 2025 的同類數字：查不到。
3. 【第三方估計】Gamalytic（2025-10，約 13,000 款 2025 新作）：65.9% 營收 <US$1K、約 40% 賺不回 US$100 上架費、約 8% >US$100K。https://www.pcgamer.com/games/with-over-13-000-new-games-on-steam-this-year-so-far-over-a-third-of-them-havent-even-made-enough-to-break-even-on-valves-submission-fee
4. 【第三方估計】Steam 新作毛收入中位數：2026 年付費新作 US$1,728（Steam Revenue Report，約 2026-09-01，各年 cohort 連降 12 年）；Gamalytic 估 2025 年約 US$249、2024 年 US$222（搜尋摘要）；games-stats 2026-01-01 至 04-22 發行約 US$290。https://gameworldobserver.com/2026/09/01/the-median-revenue-of-games-on-steam-has-been-declining-for-12-consecutive-years 、https://games-stats.com/blog/Steam_in_Q12026/
5. 【第三方估計】集中度：前 1% 遊戲拿走約 84.5% 估計營收（2026）；games-stats 2026 Q1 樣本 3 款遊戲佔近 43% 營收。https://www.gamesradar.com/games/behold-the-whole-history-of-steams-economy-in-one-picture-the-top-1-percent-of-games-earn-84-5-percent-of-estimated-revenue-and-most-games-barely-make-anything/
6. 【第三方估計】Steam 發行量：2024 約 18.5–19.7K、2025 約 19.1–23.1K（來源不一）；Zukowski（2026-01-27）：2025 年 20,282 款，608 款（約 3%）達 1,000 則評論，為歷年最高比例。https://howtomarketagame.com/2026/01/27/what-the-hell-happened-in-2025/
7. 【媒體】「limited」遊戲佔比：2020 年 66%、2022 年 72%、2024 年 79%（14,951 款，SteamDB，Kotaku 2025-01）；2025 年查不到。https://kotaku.com/steam-19-000-new-games-limited-pc-valve-unplayed-80-1851738322
8. 【第三方估計】評論→銷量倍數：GameDiscoverCo 調查（237 款）平均 63、中位 58；2020 年發行平均 41、中位 38；Birkett 2018 年平均約 82、中位 77；Gamalytic 自測中位約 35，且單款誤差大（簡單模型僅 21% 的遊戲落在 ±10%、61% 落在 ±30%）；steampageanalyzer：2022 年起約 30（20–40）。便宜遊戲每則評論對應較多銷量，但查不到 US$3–10 的專屬數值。https://newsletter.gamediscover.co/p/how-that-game-sold-on-steam-using 、https://gamalytic.com/blog/how-to-accurately-estimate-steam-sales 、https://www.steampageanalyzer.com/blog/steam-review-to-sales-multiplier
9. 【第三方估計】類型供給（steampageanalyzer，2026-09-27 擷取，依 2026-05 新官方標籤）：2024 年 69、2025 年 103、2026 年前 9 個月 329（對 2025 同期 65，+406%，來源自承含貼標效應）。2022、2023 年無標籤數字。https://www.steampageanalyzer.com/niches/bullet-heaven
10. 【第三方估計】2022 年舊定義供給：一則搜尋摘要稱 How To Market A Game 計得 2022 年 Action Roguelike + Bullet Hell 標籤共 174 款、2022 年全站 76 款達 1,000 則評論；摘要未標明出自哪一篇文章，歸屬不確定（見 0.2）。https://howtomarketagame.com/2023/07/18/was-2022-a-bad-year-for-indies/
11. 【第三方估計】類型累計營收中位數四個說法：US$1.1K（Steam Revenue Calculator，951 款）、約 US$1.2–1.5K（games-stats，1,473–1,536 款）、US$6.4K（PureGameStats，1,223 款）、cohort 中位 75 則評論（steampageanalyzer，107 款，2024-01 至 2025-06 發行）。差異原因見 0.2 方法表。約 10–11% 超過 US$100K，約 2% 超過 US$1M（games-stats）。https://games-stats.com/steam/?tag=bullet-heaven 、https://www.puregamestats.com/genres
12. 【第三方估計】類型 1,000 則評論達成率 13.1%（偏高，含事後貼標）對 Steam 整體 4.2%；評論數中位 75 對 11。https://www.steampageanalyzer.com/niches
13. 【官方】Valve 於 2026-05 新增 Bullet Heaven 官方標籤；2026-06-08 至 06-15 舉辦 Steam Bullet Fest 主題特賣（Valve Steamworks 頁面，Technobezz 報導約 2,759 款參與折扣）。這是特賣不是含 demo 的節慶。https://partner.steamgames.com/doc/marketing/upcoming_events/themed_sales/bullet_2026 、https://www.technobezz.com/news/steam-bullet-fest-2026-offers-deep-discounts-on-over-2700-games-through-june-15
14. 【第三方估計】Vital Shell（US$5.99，2026-01-07）：Steam 頁面約 1,985 則評論（97%）；估計營收 US$190K（games-stats）或約 49.5K 套、US$237K（Raijin，中等信心）。How To Market A Game：發行前行銷數據偏弱，成功靠發行後品質。https://raijin.gg/app/3741860/Vital_Shell 、https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/
15. 【官方/媒體】類型頭部：Deep Rock Galactic: Survivor（US$9.99，EA，2024-02-14）首週 50 萬套、約一個月 100 萬套（開發商/發行商）；Megabonk（US$9.99）兩週 100 萬套（開發者 2025-10-02）、VGI 估約 130 萬；Ball x Pit 2025-12 破 100 萬、2026-08 破 200 萬（Devolver）。https://gameworldobserver.com/2024/02/22/deep-rock-galactic-survivor-sales-500k-copies-first-week 、https://www.gamingonlinux.com/2025/10/megabonk-is-a-mega-success-selling-1-million-in-2-weeks-after-being-repeatedly-told-to-delay-it 、https://www.pushsquare.com/news/2026/08/devolvers-brilliant-roguelite-dopamine-factory-ball-x-pit-is-a-smash-hit-at-2-million-sales
16. 【第三方估計】需求面：Alinea 估 roguelike 類 Steam 毛收入 2025 年約 US$4 億、2026-05-14 時已近 US$5 億；Steam 2026 上半年毛收入 US$111 億創紀錄，但新作佔比 29%（2024 H1）→27%（2025 H1）→21%（2026 H1）。https://tech4gamers.com/roguelikes-steam-500m-2026/ 、https://alineaanalytics.substack.com/p/steam-is-having-another-record-year
17. 【第三方估計】供給壓力：SteamDB 計 Roguelike 標籤新作 2024 年 1,601 款、2025 年 1,562 款（至 11/4）（Alinea 轉述）；另一 Substack 稱 roguelike/lite 由 2021 年 432 款增至 2025 年 1,926 款（定義不同，互相不吻合）。https://recognizingpatterns.substack.com/p/the-roguelite-cull-hasnt-happened
18. 【第三方估計】買家地區：查不到任何代表作的國別銷售分布。旁證：GameDiscoverCo 對 2021 年起 >10 萬玩家遊戲，美國 21.53%、中國 11.45%；Megabonk 有公開國別的評論者中美國 52.4%（SteamPulse，模型性質）；Steam 玩家 Steam Deck 約佔硬體調查 0.83%（2026，PCGamesN）。https://www.pcgamesn.com/steam/linux-users-hardware-survey
19. 【第三方估計】分組：價格帶、團隊類型、demo、混種的營收分布均查不到。僅知：類型付費定價中位 US$5.99；暢銷新作定價中位由 US$19.50（2023-02）降至 US$15.64（2025-10）；How To Market A Game 2026-06-30：只有約四分之一的 Next Fest demo 玩家會加願望清單。https://howtomarketagame.com/2026/06/30/nobody-plays-demos-and-that-is-ok/
20. 【第三方估計/分析師】2027：沒有任何量化預測。How To Market A Game 2026-05-19：類型對能交出 excellent quality 的小團隊仍可行，但不再是 quick-win-rapid-release；2025-11-12 另一篇稱前三名遊戲在 2025-05 前佔類型 75% 以上、仍有空間分流（搜尋摘要）。https://howtomarketagame.com/2025/11/12/the-cycle-of-a-hit-genre/

### (b) 分布表（緊湊版）
類型供給（Bullet Heaven 標籤，steampageanalyzer 2026-09-27）：2022 查不到｜2023 查不到｜2024 69｜2025 103｜2026（至 9/27）329｜標籤下總數 1,318（其他站 951–1,537）。

類型分布（累計毛收入，非首年）：
| 來源／方法 | n | 中位 | >US$100K | >US$1M | 備註 |
|---|---|---|---|---|---|
| Steam Revenue Calculator（Boxleiter） | 951 | US$1.1K | 11% | 查不到 | 含大量新上架 |
| games-stats（評論反推，淨額？） | 1,473–1,536 | US$1.2–1.5K | 11% | 約 2% | 快照日不明 |
| PureGameStats（毛額） | 1,223 | US$6.4K | 9.6% | 查不到 | 僅含有評論的付費遊戲，最可能解釋 6 倍差距 |
| steampageanalyzer（評論數） | 107 | 75 則（約 US$8–15K，【推論】） | 13.1% 達 1,000 則 | 查不到 | 2024-01 至 2025-06 發行，存活者偏誤 |
【推論】P75 約 US$13–27K、P90 約 US$100–120K、P99 約 US$1M（對數常態內插，沿用第 2 節）。

Steam 全站：中位 US$1,728（2026 付費新作）／US$249（2025，Gamalytic）／US$290（2026 Q1）；2025 年新作 <US$1K 65.9%、>US$100K 約 8%；近半不到 10 則評論（SteamDB 2025-12）；1,000 則評論 3–4.2%；前 1% 佔 84.5% 營收。

首年毛收入情境（US$4.99–7.99、無名兩人團隊、2027；全為【推論】）：
| 分位 | 首年毛收入 | 約當評論數（每則 US$100–200） |
|---|---|---|
| P0–P50 | 0–約 1,500 | 0–約 10–15 |
| P50 | 約 1,000–3,000 | 約 10–30 |
| P75 | 約 10,000–25,000 | 約 100–200 |
| P90 | 約 80,000–150,000 | 約 700–1,300 |
| P99 | 約 1,000,000 以上 | 約 8,000 以上 |
依據：上表各來源；第三輪把每則評論係數由 US$90–150 微調為 US$100–200（倍數 30–60 × 實收單價 US$3.5–5，【推論】），對情境表影響不大。

### (c) 最重要的 5 項仍未驗證
1. How To Market A Game 2026-05-19 全文的逐年發行數、達 1,000 則評論的款數、median（只讀到摘要）。
2. 2022、2023 年的類型發行數（只有一則歸屬不明的 2022 舊定義 174 款）與首年（非累計）的類型分布。
3. 買家國別（特別是中國比例）與 Steam Deck 在此類型的比例：無任何分遊戲數字。
4. 低價（US$3–10）遊戲的專屬評論倍數，及價格帶／團隊類型／demo／混種的營收差異。
5. 任何 2027 年量化預測，以及 Valve Year in Review 2025 的新作營收門檻。

---

## 0.2 第三輪補查（2026-12-08，第 18–29 次搜尋；全部為搜尋摘要）

**四種類型中位數為何不同（方法）**【推論，依各站說明】：(1) Steam Revenue Calculator 與 games-stats 都用評論數反推，且樣本含所有貼標遊戲，包含大量剛上架幾週的作品，所以偏低；(2) PureGameStats 只計有評論的付費遊戲，等於剔除一批零評論作品，中位數必然較高（其全站中位 US$1.4K 也是同口徑）；(3) steampageanalyzer 取 2024-01 至 2025-06 的 107 款已累積 15–33 個月、且須被事後貼標，存活者偏誤最重。沒有任何一個是首年分布。

**倍數與誤差**：除第 8 點外，steampageanalyzer 的 Boxleiter 說明頁指常見範圍 20–60 倍（https://www.steampageanalyzer.com/blog/boxleiter-method-explained ）。GameDiscoverCo 2022 年起平均約 30 倍的說法來自二手部落格，非 GameDiscoverCo 原文。【推論】對 US$5.99 遊戲：30–60 倍 × 實收約 US$3.5–5 ≈ 每則評論 US$100–300，與 games-stats 對 Vital Shell 的隱含值（US$107–117）及 steampageanalyzer 的 US$150 一致。

**Vital Shell 數字**：（搜尋摘要）How To Market A Game 稱 Steam 頁面公開時 240 個願望清單、日增約 9；發行日當天 17,826 個（摘要稱屬頂級表現）；此與先前筆記「Next Fest 前 4,573、Next Fest 期間再增 2,187」的說法需對照原文才能整合。Raijin：願望清單 2026-05 為 76,346、2026-07 為 51,871、2026-10 約 54,000。https://raijin.gg/app/3741860/Vital_Shell 、https://usevania.com/game/Vital_Shell

**代表作銷量**：Brotato 說法不一：開發者新聞稿稱 Steam 超過 200 萬套（無日期）、Raijin 估約 300 萬套與 US$12.6M（中等信心）、某 Wikipedia 鏡像稱 2025 年超過 1,000 萬套（未證實，且含非 Steam 平台的可能）。https://www.gamespress.com/Brotato-10-Release 、https://raijin.gg/app/1942280/Brotato 。Halls of Torment 銷量：查不到（SteamDB 評論 3,416、定價 US$14.99，為搜尋摘要）。Megabonk：SteamPulse 頁面稱最多 410 萬套、營收 US$29.7M，與開發者 100 萬/VGI 130 萬（2025-10）差距大，日期與方法不明。https://steampulse.org/game/3405340

**中國與買家**：Alinea 報導 2026 上半年 Steam 營收成長部分來自中國玩家與舊作目錄（Tom's Hardware 標題）；GameDiscoverCo 2025-06 的當月最佳新作中國玩家佔 58%（單款）；Asia Game Buzz：中國 Steam 受眾 4,240 萬對海外 8,960 萬（2025 年底）；一款六人團隊作品自述約 90% 銷量來自中國（US$59K 毛收入，單一案例）。這些都不是 survivors-like 資料。https://newsletter.gamediscover.co/p/steams-top-new-games-for-june-2025 、https://gamedevreports.substack.com/p/weekly-gaming-reports-recap-june-9c2 、https://www.tomshardware.com/video-games/pc-gaming/steam-sales-reportedly-topped-usd11-billion-during-h1-2026-due-to-shifting-trends-staggering-growth-driven-by-influx-of-chinese-players-and-booming-legacy-catalogues 。steampageanalyzer 評論數可能只反映英文，Brotato 英文評論 29,299 對全語言 103,803（Steam 頁面快照，約 28%），顯示英文評論只佔一小部分（搜尋摘要）。https://store.steampowered.com/app/1942280/Brotato

**其他背景**：首款遊戲收入：Game Dev Reports（經 levvvel 轉述）稱團隊首款遊戲平均毛收入 US$120K、第二款 US$168K、第三款 US$209K（平均數，存活者偏誤，樣本不明）。https://levvvel.com/statistics/indie-gaming/ 。Zukowski 另稱許多遊戲只有 500 則評論也賺到 US$150K 以上（2026-01-27）。價格：PEAK 開發者稱 US$4–6 對買家感覺差不多，US$10 才是門檻（單一案例）；Newzoo 稱 US$30 以下且營收 >US$5M 的遊戲 2024 年 17 款、2025 年 26 款。https://www.techspot.com/community/topics/why-7-99-has-become-the-sweet-spot-for-indie-games-on-steam.296079/ 、https://www.tweaktown.com/news/110473/30-and-below-is-the-sweet-spot-for-pc-game-prices-analyst-firm-newzoo-finds/index.html

## 0. 研究限制（請先讀這一段）

- **搜尋額度提前用盡**：本輪 WebSearch 是所有 agent 共用的額度（每輪 200 次）。我完成第 20 次查詢後額度歸零，原本規劃的 40–70 次只做了 20 次。之後沒有再用任何方式繞過。
- **無法開啟任何網頁**：WebFetch 試了 2 次（www.steampageanalyzer.com、howtomarketagame.com），都被網路政策擋下，之後依規定不再嘗試。
- 所以：**本筆記每一個帶來源的數字都只來自搜尋結果摘要**，一律標「（搜尋摘要）」。沒有任何數字是我在原始頁面上親眼核對過的。搜尋摘要可能斷章取義或把不同頁面的數字混在一起，引用前請開原始網址覆核。
- 十個 key question 之中，供給數量、類型營收分布、Steam 整體背景三塊有資料；Valve 官方門檻數字、評論數換算倍數、需求面時間序列、價格帶／團隊／demo／混種的差異、買家地區分布、分析師 2027 預測，這幾塊**幾乎沒查到**，全部列在文末「查不到的項目」。
- 標【記憶，未查證】的內容是我訓練資料中的印象，本次沒有搜尋驗證，不能當事實引用，只能當成後續查證的線索。
- 標籤說明：【官方】Valve／開發者／發行商聲明；【第三方估計】資料站或分析師的估計或計數（營收估計誤差可以很大，多數是由評論數反推）；【媒體】新聞報導；【論壇/自述】；【推論】我自己的推論；【記憶，未查證】。

---

## 0.1 第二輪補查暫存（2026-12-08，第二輪搜尋第 1–17 次；尚未併入下方各節，全部為搜尋摘要）

- 【官方】（經媒體轉述）Valve GDC 2026-03-10 演講（Tom Giardino、Kaci Aitchison Boyle）：2025 年有 5,863 款遊戲在 Steam 上營收超過 US$100K；2020 年約 3,000 款出頭；另一張投影片：2,395 款超過 US$500K（也是 2020 年的約兩倍）。口徑有爭議：多數報導指這是「2025 年內賺到 US$100K 以上的所有遊戲」，含舊作；Giardino 未說明納入範圍。https://www.pcgamer.com/gaming-industry/valve-says-over-5000-games-made-over-usd100k-on-steam-last-year 、https://www.gamesradar.com/platforms/pc-gaming/valve-peels-back-the-curtain-in-rare-steam-presentation-more-games-are-finding-success-than-ever-and-nearly-6-000-made-over-usd100-000-last-year/ 、https://kotaku.com/the-games-industry-reacts-to-valves-misleading-boast-about-how-more-games-are-making-money-on-steam-2000679108
- 【官方】（經媒體轉述）Steam Year in Review 2024（2025-03 發布）：新作在發行後前 30 天營收超過 US$250K 的有 500 多款（比 2023 年多 27%）；超過 US$1M 的 200 多款（多 15%）。GamesRadar 以 SteamDB 的 18,908 款計算，US$250K 以上佔 2.6%。https://tech4gamers.com/500-steam-games-earned-250k-last-year 、https://gamesradar.com/games/steams-new-game-revenue-is-10x-higher-than-it-was-10-years-ago-but-only-around-200-made-more-than-usd1-million-in-their-first-30-days
- 【媒體】Kotaku（2025-01，依 SteamDB）：2024 年 14,951 款新作屬於 limited，約 79%；2020 年 66%；2022 年 72%。https://kotaku.com/steam-19-000-new-games-limited-pc-valve-unplayed-80-1851738322
- 【第三方估計】Gamalytic（2025-10 快照，約 13,000 款 2025 年新作）：65.9%（8,388 款）低於 US$1,000；約 40% 賺不回 US$100 上架費；47.4% 賣不到 100 套；9.9% 達 US$50K 以上；約 8% 超過 US$100K。https://www.pcgamer.com/games/with-over-13-000-new-games-on-steam-this-year-so-far-over-a-third-of-them-havent-even-made-enough-to-break-even-on-valves-submission-fee 、https://opencritic.com/news/22399/only-8-of-steam-games-gross-over-100-thousand-40-make-less-than-steam-listing-fees
- 【第三方估計】Zukowski（2026-01-27）：2025 年發行 20,282 款，608 款達 1,000 則評論（過濾後 520 款），接近 3%，是歷年最高比例；他另說許多遊戲只有 500 則評論也能賺 US$150K 以上。https://howtomarketagame.com/2026/01/27/what-the-hell-happened-in-2025/ 、https://www.gamesradar.com/games/a-terrifying-20-282-games-were-released-on-steam-in-2025-and-just-608-managed-to-get-1-000-reviews-expert-finds-we-might-be-in-a-bit-of-an-indie-golden-age
- 【第三方估計】評論倍數：GameDiscoverCo 調查（237 位開發者）平均 63、中位數 58；2020 年發行的遊戲平均 41、中位數 38；非離群區間 20–60。Gamalytic 自測中位數約 35；單款誤差：簡單模型只有 21.05% 的遊戲落在 ±10% 內、61.4% 落在 ±30% 內，最佳模型 30.77%／76.92%。steampageanalyzer：2022 年以來約 30 倍（20–40）。https://newsletter.gamediscover.co/p/how-that-game-sold-on-steam-using 、https://gamalytic.com/blog/how-to-accurately-estimate-steam-sales 、https://www.steampageanalyzer.com/blog/steam-review-to-sales-multiplier
- 【第三方估計】Vital Shell：2026-01-07 發行；Steam Next Fest 前 4,573 個 wishlist，Next Fest 期間再得 2,187 個；HTMAG 文章當時 1,500 多則評論。https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/ 、https://www.fixgamingchannel.com/vital-shell-turns-gotw-38/
- 【第三方估計】steampageanalyzer：1,318 款貼標遊戲中 565 款已發行（其餘是未發行頁面）。https://www.steampageanalyzer.com/niches/bullet-heaven
- 【第三方估計】SteamPulse 對 Megabonk：有公開國別的評論者中美國 52.4%、英國 6.7%、加拿大 5.7%（中國未出現在摘要）。https://steampulse.org/game/3405340
- SteamDB 逐年發行數（媒體轉述）：2022 年約 12,560；2023 年 14,111–14,535；2024 年 18,558–19,078；2025 年 19,008（12 月快照）。https://www.gamingonlinux.com/2025/01/valve-saw-a-record-breaking-nearly-19-000-games-released-on-steam-in-2024

---

## 1. 供給：每年有多少款 bullet heaven 上架？「2026 年 329 款、+406%」是否屬實？官方標籤何時出現？

### 重點
「329 款、+406%」這個數字確實存在，來源是 steampageanalyzer 在 2026-09-27 擷取的 Steam 商店搜尋結果；但同一個網站自己就說，這個增幅有一部分是 2026 年 5 月才有官方標籤造成的貼標效應，不能當成真實的年增率。2022 與 2023 年的發行數查不到。

### 有來源的發現

**A. 依「Bullet Heaven」官方標籤計數（steampageanalyzer，擷取日 2026-09-27）**

| 發行年 | 帶有 Bullet Heaven 標籤的已發行款數 | 備註 | 來源 |
|---|---|---|---|
| 2022 | 查不到 | — | — |
| 2023 | 查不到 | — | — |
| 2024 | 69 | 標籤是事後補貼的 | 【第三方估計】（公開資料計數，搜尋摘要）https://www.steampageanalyzer.com/niches/bullet-heaven |
| 2025 全年 | 103 | 標籤是事後補貼的 | 同上 |
| 2025 同期（1/1 至約 9/27） | 65 | +406% 的比較基準 | 【第三方估計】（搜尋摘要）https://www.steampageanalyzer.com/blog/steam-niches-2026-filling-fastest |
| 2026（1/1 至 9/27） | 329 | 「比 2025 年同期多 406%」 | 【第三方估計】（搜尋摘要）https://www.steampageanalyzer.com/niches/bullet-heaven |
| 標籤下總款數 | 1,318 | 「Steam store search, 1,318 games tagged Bullet Heaven, captured Sep 27, 2026」 | 同上 |

- 驗算：329 ÷ 65 − 1 = +406%，兩個頁面的數字互相吻合。【推論】（算術）
- steampageanalyzer 的 blog 明講：Bullet Heaven 是 23 個 niche 裡成長最快的（65 → 329），但「Bullet Heaven 在 2026 年 5 月的標籤改版才成為 Steam 標籤，所以這個跳升有一部分是開發者採用新標籤」。【第三方估計】（搜尋摘要，資料日 2026-09-27）https://www.steampageanalyzer.com/blog/steam-niches-2026-filling-fastest
- 該站方法：只用 Steam 公開的商店搜尋，限定帶 Bullet Heaven 標籤的遊戲；每個 niche 取一個固定 cohort，於 2026-09-27 擷取。【第三方估計】（搜尋摘要）https://www.steampageanalyzer.com/niches
- 我沒有找到第二個獨立來源驗證 69／103／329 這組數字。

**B. 其他資料站在同一標籤下的款數（都不一致）**

| 來源 | 款數 | 日期 | 標籤 |
|---|---|---|---|
| steampageanalyzer | 1,318 | 2026-09-27 擷取 | 【第三方估計】（搜尋摘要）https://www.steampageanalyzer.com/niches/bullet-heaven |
| games-stats.com 標籤總表 | 1,473 | 頁面標題「as of 2026」，快照日不明（我於 2026-12-08 查詢） | 【第三方估計】（搜尋摘要）https://games-stats.com/steam/tags/?sort=revenue-median |
| games-stats.com 標籤清單頁 | 1,529–1,537（不同分頁快照） | 同上 | 【第三方估計】（搜尋摘要）https://games-stats.com/steam/?tag=bullet-heaven |
| PureGameStats | 1,223（同頁另一處寫 1,260） | 快照日不明（2026-12-08 查詢） | 【第三方估計】（搜尋摘要）https://www.puregamestats.com/genres |
| Steam Revenue Calculator | 951 | 快照日不明（2026-12-08 查詢） | 【第三方估計】（搜尋摘要）https://steam-revenue-calculator.com/tags |

**C. 官方標籤的日期與變動內容**

- 【官方】Valve 在 Steamworks Development 公告〈Update to Store Tags: Additions, Removals, and Edits〉寫道：「Today we've made some changes to the set of official store tags available on Steam, adding 17 new tags, removing 28, and merging/updating a handful of others.」（搜尋摘要；公告本身的日期我沒有直接看到）https://store.steampowered.com/news/group/4145017/view/528746250052307455
- 【官方】新增的 17 個標籤：Bullet Heaven、Desktop Companion、Organizing、Cleaning、Decorating、Wuxia、Xianxia、Falling Blocks、Espionage、Samurai、Zoo、Wolves、Capybaras、Animals、Cult、Poker、Language Learning。（搜尋摘要）https://store.steampowered.com/news/group/4145017/view/528746250052307455
- 【官方】Steam 對該標籤的描述：「The opposite of Bullet Hell; Focus on upgrades while automatically attacking hordes of enemies.」（搜尋摘要）https://store.steampowered.com/tags/en/Bullet%20Heaven/
- 【官方】Valve 表示通常每年會加幾個標籤，但上一次是 2024 年（加了 Dice、Dwarf、Boomer Shooter、Elf）；並請開發者到 Tag Wizard 檢查是否有新適用的標籤。（搜尋摘要）https://store.steampowered.com/news/group/4145017/view/528746250052307455
- 【媒體】日期：有一則搜尋摘要寫「Steam finally made Bullet Heaven an official genre on May 18, 2026」，但摘要沒標明出自哪一篇；同批結果包含 https://www.pcgamer.com/gaming-industry/its-official-steam-decrees-bullet-heaven-the-name-of-the-vampire-survivors-genre/ 、https://gamerant.com/best-bullet-heaven-games-steam-ranked/ 、https://rogueliker.com/bullet-heaven-fest-steam-tags/ 。其他報導的刊出日是 2026-05-19（https://gamewhims.com/2026/05/19/valve-steam-tags-update/ ）與 2026-05-20（https://playday.one/2026/05/20/bullet-heaven-games-finally-recognised-as-a-genre/ ）。所以「2026-05-18」與報導日期相容，但我沒有在 Valve 公告上直接看到日期。
- 【媒體】被移除的 28 個標籤包含 NSFW、RPGMaker、Warhammer 40K、LEGO、Kickstarter、Dungeons & Dragons，以及 Masterpiece、Well-Written 這類主觀標籤。（搜尋摘要，2026-05）https://kotaku.com/steam-deletes-a-bunch-of-game-tags-like-dungeons-dragons-warhammer-40k-and-lego-in-rare-purge-2000697376 、https://nichegamer.com/steam-adds-17-new-tags-and-retires-28-others-in-major-cleanup/
- 【媒體】有一篇評論指出，在它寫作時 Vampire Survivors 本身還沒被貼上 Bullet Heaven（當時是 Action Roguelike、Pixel Graphics、Bullet Hell），表示標籤的採用是逐步的。（搜尋摘要，2026-05；摘要未標明出自哪一篇，同批結果包含 https://gamesnest.org/news/steam-finally-solved-gamings-trickiest-genre-name-news/ 與 https://thelightworkers.co.uk/blog/what-is-a-bullet-heaven-game ）

### 推論
- 【推論】2024 年的 69 款與 2025 年的 103 款，是「在 2024／2025 年發行、而且到 2026-09-27 為止被補貼上新標籤」的遊戲數，不是當年實際發行的 survivors-like 總數。標籤在 2026 年 5 月才存在，舊遊戲必須有開發者或玩家回頭補貼，沒人玩的舊作很可能永遠不會被貼。所以 2024–2025 的數字是低估，+406% 主要是貼標效應，真實的年增率無法從這組數字得知。
- 【推論】2026 年的 329 款比較接近真實的即時供給，因為 5 月之後上架的遊戲可以在發行時自己貼標。329 款 ÷ 約 38.6 週 ≈ 每週 8.5 款，年化約 440 款。1 至 5 月上架的遊戲仍需補貼，所以真實數字可能更高。
- 【推論】2024–2026 三年合計 501 款，但標籤下總數是 1,318 款，差額 817 款沒有解釋。可能是 2023 年以前發行的遊戲，也可能包含尚未發行的「coming soon」頁面（Steam 標籤頁確實列出許多有 2026 發行日的未上市作品，見 https://store.steampowered.com/tags/en/Bullet%20Heaven/ 的搜尋摘要）。兩者比例查不到。

### 缺口
- 2022、2023 年的發行數（任何定義）查不到。
- 用舊定義（Action Roguelike + Bullet Hell + auto-shooter 等組合）計算的逐年發行數查不到。
- How To Market A Game 2026-05-19 那篇文章裡是否有逐年發行數：文章存在，但搜尋摘要沒有帶出這類數字。

---

## 2. 類型的營收與評論數分布（中位數、P75、P90、P99）

### 重點
沒有任何來源直接公布這個類型的 P75、P90、P99。能查到的是：中位數（各來源從約 US$1,100 到 US$6,400，差了近 6 倍）、營收超過 US$100K 的比例（約 10–11%，三個來源大致一致）、以及一個偏高的評論數 cohort（中位數 75 則評論、13.1% 超過 1,000 則）。

### 有來源的發現

**A. 營收估計（全部是由評論數反推的第三方估計，誤差可以很大；都是「標籤下所有遊戲、發行至今累計」，不是首年）**

| 來源 | 樣本 | 中位數 | 其他 | 方法／日期 |
|---|---|---|---|---|
| games-stats.com 標籤總表 | 1,473 款 | 約 US$1,500 | 總營收約 US$1.2 億；平均約 US$160,000；在 477 個標籤中排第 134 | 【第三方估計】（搜尋摘要）方法未在摘要中說明；清單頁用語是「net revenue」，毛額或淨額不明；快照日不明（2026-12-08 查詢）https://games-stats.com/steam/tags/?sort=revenue-median |
| games-stats.com（另一個快照） | 1,536 款 | 約 US$1,200 | US$100K–1M 區間佔 9%；加上 US$1M 以上區間後 US$100K 以上合計 11%（即 US$1M 以上約 2%） | 【第三方估計】（搜尋摘要）同上；這組數字是另一則搜尋摘要轉述的，連結同為 https://games-stats.com/steam/?tag=bullet-heaven |
| Steam Revenue Calculator | 951 款 | US$1.1K | 11% 的遊戲超過 US$100K | 【第三方估計】（搜尋摘要）Boxleiter 法（評論數反推），非稽核數字；快照日不明（2026-12-08 查詢）https://steam-revenue-calculator.com/tags |
| PureGameStats | 1,223 款 | US$6.4K | 總毛收入 US$2.375 億；118 款達 US$100K 以上（= 9.6%）；「hit rate 24.9%」（定義不明）；營收最高的是 Megabonk | 【第三方估計】（搜尋摘要）快照日不明（2026-12-08 查詢）https://www.puregamestats.com/genres |
| Rogue Ranker | 57 款（Reddit 票選最佳清單） | 無 | 這 57 款的平均毛收入 US$10,368,486 | 【第三方估計】（搜尋摘要）是頭部清單的平均，不代表類型分布 https://rogueranker.com/best-bullet-heaven-games/ |

- games-stats 的 Bullet Heaven 清單第一名約 US$2,000 萬「net revenue」；Deep Rock Galactic: Survivor 在該站 Bullet Hell 頁約 US$1,200 萬 net revenue。【第三方估計】（搜尋摘要，2026-12-08 查詢）https://games-stats.com/steam/?tag=bullet-heaven 、https://games-stats.com/steam/?tag=bullet-hell
- WN Hub 在 2026 年 6 月有一篇講 survivors-like niche 現況的文章，內含「此子類型的中位營收」，但付費牆後看不到數字。【媒體】（搜尋摘要）https://wnhub.io/news/other/item-50056

**B. 評論數分布（steampageanalyzer，cohort = 2024-01-01 至 2025-06-30 發行、且在 2026-09-27 帶有 Bullet Heaven 標籤的 107 款）**

| 指標 | Bullet Heaven cohort | Steam 全體同期 | 來源 |
|---|---|---|---|
| 樣本 | 107 款 | — | 【第三方估計】（公開資料計數，搜尋摘要）https://www.steampageanalyzer.com/niches/bullet-heaven |
| 評論數中位數 | 75 | 11 | 同上 |
| 達到 10 則評論的比例 | 88.8% | 53.2% | 同上 |
| 達到 100 則評論的比例 | 41.1%（只在一則搜尋摘要出現，第二次查詢未能再確認） | 查不到 | 同上 |
| 達到 1,000 則評論的比例 | 13.1% | 4.2%（Bullet Heaven 是 3.1 倍） | 同上；https://www.steampageanalyzer.com/niches |
| 付費遊戲定價中位數 | US$5.99 | US$4.99 | https://www.steampageanalyzer.com/niches/bullet-heaven |

- 該站的經驗法則：1,000 則評論約等於 US$150,000 毛收入；100 則評論算「real traction」。該站不公布營收估計。【第三方估計】（搜尋摘要，2026-09-27）https://www.steampageanalyzer.com/niches/bullet-heaven
- 該站自己的警告：Bullet Heaven 的 13.1% 來自「2026 年 5 月標籤出現後，被玩家回頭補貼標籤的舊遊戲」，所以很可能高估。【第三方估計】（搜尋摘要）https://www.steampageanalyzer.com/blog/steam-niches-2026-filling-fastest
- 該站另註明：Steam 對 10 則以下的評論不顯示數字；評論數可能只反映英文評論。【第三方估計】（搜尋摘要）https://www.steampageanalyzer.com/niches/bullet-heaven
- 同一份 Niche Index 的對照：Open World Survival Craft 最高（138 款，28.3% 過 1,000 則，中位數 149 則）；Colony Sim 13.7%；Bullet Heaven 13.1%；Cozy 中位數 50 則；Life Sim 中位數 36 則；Precision Platformer 中位數不到 10 則。【第三方估計】（搜尋摘要，2026-09-27）https://www.steampageanalyzer.com/niches

### 推論
- 【推論】P75、P90、P98 的內插。用「中位數」與「US$100K 以上佔比」兩個已知點套對數常態分布（這是我選的模型，不是來源給的）：

| 輸入（來源） | P25 | P50 | P75 | P90 | P98 |
|---|---|---|---|---|---|
| 中位數 US$1.1K、11% 過 US$100K（Steam Revenue Calculator） | 約 US$90 | US$1,100 | 約 US$13K | 約 US$122K | 約 US$2.1M |
| 中位數 US$1.2K、11% 過 US$100K（games-stats 快照二） | 約 US$105 | US$1,200 | 約 US$14K | 約 US$122K | 約 US$2.0M |
| 中位數 US$6.4K、9.6% 過 US$100K（PureGameStats） | 約 US$1.5K | US$6,400 | 約 US$27K | 約 US$96K | 約 US$0.5M |

  games-stats 的區間資料顯示 US$1M 以上約 2%，而第二列模型算出的 US$1M 以上是 3.1%，表示真實尾端比對數常態略薄，P98 大約落在 US$1M 附近。
- 【推論】P90 是最穩的一點：三個來源都指向「約 10% 的已貼標遊戲累計毛收入超過 US$100K」。中位數最不穩，各來源差近 6 倍。
- 【推論】steampageanalyzer cohort 的中位數 75 則評論，換成營收約 US$8K–11K（用下方第 5 節的每則評論 US$107–150），遠高於資料站的 US$1.1K–1.5K。兩者的差別來自樣本：cohort 只含 2024-01 至 2025-06 發行、事後被補貼標籤的 107 款（偏向有人玩的遊戲，且已累積 15–33 個月）；資料站的 950–1,540 款包含 2026 年新上架、才幾週或幾個月的大量小作品（偏低）。對 2027 年的無名新作，兩者都不是乾淨的基準。

### 缺口
- 直接公布的 P75／P90／P99（營收或評論數）：查不到。
- Gamalytic、VG Insights／Sensor Tower、GameDiscoverCo 對此標籤的統計：沒有查到（額度用盡前未及查詢）。
- How To Market A Game 文章內的分布數字：搜尋摘要沒有帶出。
- 首年（而非累計）營收的分布：查不到。

---

## 3. 門檻佔比，以及類型中位數與 Steam 整體相比

### 重點
同一來源內的比較都顯示這個類型的中位數高於 Steam 整體（評論數 75 對 11；營收 US$6.4K 對 US$1.4K），但這些比較都受補貼標籤的選樣偏誤影響。絕對值仍然很低：不論哪個來源，中位數都不到 US$7K。

### 有來源的發現

| 門檻 | Bullet Heaven | Steam 整體 | 來源／日期 |
|---|---|---|---|
| 少於 10 則評論 | 11.2%（= 100% − 88.8%，偏樂觀的 cohort） | 46.8%（= 100% − 53.2%） | 【第三方估計】（搜尋摘要；2024-01 至 2025-06 發行，2026-09-27 擷取）https://www.steampageanalyzer.com/niches/bullet-heaven |
| 少於 10 則評論（另一來源，Steam 整體） | — | 2025 年發行的 19,000 多款中「將近一半」 | 【第三方估計】（公開資料計數，搜尋摘要，2025-12）https://x.com/SteamDB/status/1999420488271937702 |
| 少於 50 則評論 | 查不到 | 查不到 | — |
| 少於 100 則評論 | 58.9%（= 100% − 41.1%；41.1% 只出現在一則摘要） | 查不到 | https://www.steampageanalyzer.com/niches/bullet-heaven |
| 超過 1,000 則評論 | 13.1% | 4.2%（2024-01 至 2025-06 發行）；另一來源 2.99%（2025 年發行，定義可能不同） | 【第三方估計】（搜尋摘要）https://www.steampageanalyzer.com/niches 、https://pokeindie.com/blog/game-genre-study-2026-which-genres-are-worth-building |
| 毛收入低於 US$1K／5K／10K | 無來源直接給出 | 見第 4 節 | — |
| 毛收入超過 US$100K | 11%（Steam Revenue Calculator）；11%（games-stats 兩個區間相加）；9.6%（PureGameStats，118／1,223） | 查不到同來源的 Steam 整體值 | 【第三方估計】（搜尋摘要，2026-12-08 查詢）https://steam-revenue-calculator.com/tags 、https://games-stats.com/steam/?tag=bullet-heaven 、https://www.puregamestats.com/genres |
| 毛收入超過 US$1M | 約 2%（games-stats，由區間相減得出） | 查不到 | 同上 |

同來源的中位數比較：

| 來源 | Bullet Heaven 中位數 | Steam 整體中位數 | 倍數 |
|---|---|---|---|
| steampageanalyzer（評論數，2024-01 至 2025-06 發行） | 75 則 | 11 則 | 6.8 倍 【第三方估計】（搜尋摘要）https://www.steampageanalyzer.com/niches/bullet-heaven |
| PureGameStats（累計毛收入） | US$6.4K | US$1.4K（所有有評論的付費遊戲） | 4.6 倍 【第三方估計】（搜尋摘要）https://www.puregamestats.com/genres 、https://www.puregamestats.com/data/steam-economy |
| games-stats | 約 US$1,200–1,500 | 沒有同口徑的全站累計中位數；2026-01-01 至 04-22 發行的 6,169 款中位數約 US$290 | 不可直接比較 【第三方估計】（搜尋摘要）https://games-stats.com/steam/tags/?sort=revenue-median 、https://games-stats.com/blog/Steam_in_Q12026/ |

其他標籤的中位數對照（games-stats，同站同口徑）：Survival 約 US$760；Open World Survival Craft 約 US$14,000。【第三方估計】（搜尋摘要，2026-12-08 查詢）https://games-stats.com/steam/tags/?sort=revenue-median 。WN Hub 另報 Soulslike 中位數超過 US$59,000（來源與方法不同）。【媒體】（搜尋摘要，2026）https://wnhub.io/news/stores-and-publishing/item-51892

### 推論
- 【推論】用第 2 節的對數常態內插，標籤下累計毛收入的門檻佔比大約如下。這是模型輸出，不是觀測值：

| 門檻 | 用 US$1.1K–1.5K 中位數的來源 | 用 PureGameStats（US$6.4K） |
|---|---|---|
| 低於 US$1K | 約 45–49% | 約 19% |
| 低於 US$5K | 約 64–66% | 約 45% |
| 低於 US$10K | 約 71–73% | 約 58% |
| 低於 US$100K | 89%（輸入值） | 90.4%（輸入值） |

- 【推論】類型中位數「比 Steam 整體好一些，但好的幅度被高估」。兩個同來源比較都偏向類型（4.6 倍、6.8 倍），但兩者都只算到已貼標的遊戲。保守的讀法是：這個類型頭部（過 1,000 則評論或 US$100K）的比例明顯高於 Steam 平均，中位數的優勢則不確定。

### 缺口
- 少於 50 則評論的比例：查不到。
- 直接觀測的 US$1K／5K／10K 門檻佔比：查不到（games-stats 頁面可能有完整區間，但摘要只帶出 US$100K–1M 的 9%）。

---

## 4. Steam 整體背景（2024–2026）

### 重點
2025 年 Steam 發行約 2.0–2.3 萬款遊戲，2026 年更多；將近一半的新作不到 10 則評論；2026 年發行的付費遊戲毛收入中位數依來源不同是 US$290–1,728。Valve 官方的營收門檻統計這次沒有查到。

### 有來源的發現

**A. 每年發行款數**

| 年 | 款數 | 來源／日期 |
|---|---|---|
| 2024 | 18,452 | 【第三方估計】（公開資料計數，搜尋摘要；一篇引用 SteamDB 的報導，摘要未標明是哪一篇，同批結果包含 https://www.thegamer.com/steam-most-games-released-end-of-october/ 與 https://indiegame.com/en/archives/18779 ） |
| 2024 | 19,714 | 【第三方估計】（搜尋摘要）Steam Revenue Report（Totally Human Media 與 VaporLens），2026 年發表 https://weloveit.io/developers/steam-revenue-report/ |
| 2025 | 21,268（另一個 SteamDB 快照 21,170，未標日期） | 【第三方估計】（公開資料計數，搜尋摘要）https://steamdb.info/stats/releases/?tagid=0 |
| 2025 | 2025-12-13 時為 19,112；另一報導 19,468 | 【媒體】（搜尋摘要，2025-12）https://thisweekinvideogames.com/news/over-19000-games-were-released-on-steam-in-2025/ |
| 2025 | 20,282（Chris Zukowski 用 VG Insights 資料）；20,558（GameDiscoverCo） | 【第三方估計】（搜尋摘要；轉述來源未標明，同批結果包含 https://www.steampageanalyzer.com/blog/median-steam-game-2026 ） |
| 2025 | 23,107 | 【第三方估計】（搜尋摘要）Steam Revenue Report https://weloveit.io/developers/steam-revenue-report/ |
| 2025-11 單月 | 1,943 款，史上最多的一個月 | 【媒體】（搜尋摘要，來源未標明；同批結果包含 https://indiegame.com/en/archives/18779 ） |
| 2026 | TheGamer 圖表標示「2026 · 20,220*」，文章標題是〈Steam's October Releases Will Officially Make 2026 The Most Potent Year For Games〉。搜尋摘要對這個數字是 2025 還是 2026 截至 10 月 1 日的計數有疑義 | 【媒體】（搜尋摘要，2026-10 前後，解讀不確定）https://www.thegamer.com/steam-most-games-released-end-of-october/ |
| 2026 | 文章標題〈Steam passed 30,000 new games this year. Most of them won't matter〉；只看到標題，另一則搜尋摘要明說找不到任何來源支持 2026 年超過 30,000 | 【媒體】（僅標題，未驗證）https://indietooling.com/posts/steam-releases-30000-games-2026 |

**B. 低評論數／低營收的比例**

- 【第三方估計】SteamDB（2025-12）：「2025 年 Steam 發行超過 19,000 款遊戲，將近一半不到 10 則評論。」（搜尋摘要）https://x.com/SteamDB/status/1999420488271937702
- 【第三方估計】steampageanalyzer：2024-01 至 2025-06 發行的 Steam 遊戲，53.2% 達到 10 則評論，4.2% 達到 1,000 則，中位數 11 則。（搜尋摘要，2026-09-27）https://www.steampageanalyzer.com/niches/bullet-heaven 、https://www.steampageanalyzer.com/niches
- 【第三方估計】PokeIndie 的 2026 類型研究：2025 年發行的遊戲整體「成功率」2.99%（定義我沒看到，可能與 1,000 則評論相近）。（搜尋摘要）https://pokeindie.com/blog/game-genre-study-2026-which-genres-are-worth-building
- 【第三方估計】Gamalytic：「67% 的 Steam 遊戲收入低於 US$5K」。我只看到文章標題，樣本與年份不明。（僅標題）https://gamedevreports.substack.com/p/gamalytic-67-of-games-on-steam-earned
- 【媒體】另有標題〈Steam Hits Record 700+ Weekly Game Launches, but Most Lack Reviews〉。（僅標題，日期不明）https://www.newsy-today.com/steam-hits-record-700-weekly-game-launches-but-most-lack-reviews/

**C. 新作的毛收入中位數**

| 來源 | 樣本 | 中位數 | 日期／方法 |
|---|---|---|---|
| Steam Revenue Report（Totally Human Media／VaporLens，發布於 We Love It） | 2026 年發行的付費遊戲 | US$1,728（毛額） | 【第三方估計】（搜尋摘要）截至約 2026-09-01；由評論數反推；18,435 款免費遊戲不計；共研究 98,555 款 https://gameworldobserver.com/2026/09/01/the-median-revenue-of-games-on-steam-has-been-declining-for-12-consecutive-years 、https://weloveit.io/developers/steam-revenue-report/ |
| 同上 | 2016 年發行 | 約 US$15,000（2026 年的 10 倍以上）；各年 cohort 中位數連續 12 年下降 | 同上 |
| 同上 | 所有付費遊戲（累計） | US$3,622 | 【第三方估計】（搜尋摘要，2026）https://pokeindie.com/blog/half-of-paid-steam-games-made-less-than-3622 |
| 同上 | 集中度 | 前 1% 的遊戲拿走 84.5%（另一報導寫 84.6%）的估計營收；Steam 歷來總營收估計 US$1,300 億；約 8,000 款幾乎沒人買 | 【第三方估計】（搜尋摘要，2026）https://www.gamesradar.com/games/behold-the-whole-history-of-steams-economy-in-one-picture-the-top-1-percent-of-games-earn-84-5-percent-of-estimated-revenue-and-most-games-barely-make-anything/ 、https://vgtimes.com/gaming-news/165320-analysts-estimate-total-steam-game-revenue-at-130-billion-across-the-platforms-history-and-found-that-almost-no-one-bought-8000-of-its-games.html |
| games-stats.com〈The "Indie-pocalypse" is here? Steam Q1 2026 Data Analysis〉 | 2026-01-01 至 04-22 發行的 6,169 款 | 約 US$290（含免費）；排除約 1,048 款免費遊戲（17%）後約 US$350 | 【第三方估計】（搜尋摘要，約 2026-04 底）平均約 US$120,000；3 款遊戲佔全體營收近 43%；去掉前 50 名後平均約 US$1,500；毛額或淨額不明 https://games-stats.com/blog/Steam_in_Q12026/ |
| PureGameStats | 所有有評論的付費遊戲（累計） | US$1.4K | 【第三方估計】（搜尋摘要，2026-12-08 查詢）https://www.puregamestats.com/data/steam-economy |

- 【媒體】另一個標題：〈A Two-Person, $6 Indie Game Outsold Everything in 2026 — While the Median Steam Release Earned Under $2,000〉。只看到標題，不知道指哪一款。（僅標題）https://beacondigitalpr.com/indie-game-statistics-2026

### 推論
- 【推論】若 TheGamer 的 20,220 是 2026 年截至 10 月 1 日的數字（文章標題支持這個讀法），年化約 27,000 款，比 2025 年的 21,268 多約 27%。這個讀法未經驗證。
- 【推論】games-stats 的 US$290–350 與 Steam Revenue Report 的 US$1,728 不矛盾：前者在 4 月 22 日擷取，樣本裡的遊戲平均只上架約兩個月；後者在 9 月 1 日前後擷取，方法也不同。兩者都指向「2026 年新作第一年毛收入中位數在 US$2,000 以下」。

### 缺口
- Valve 官方（Steam Year in Review 2024／2025、Steamworks blog）關於「多少新作在首年或首兩週超過 US$10K／100K／250K」的數字：**查不到**（額度用盡前未及查詢）。
- 「limited」（個人檔案功能受限）遊戲的佔比：查不到。【記憶，未查證】我印象中 2025 年 1 月有媒體依 SteamDB 報導，2024 年約 1.9 萬款新作中約八成屬於 limited；數字未經本次查證。
- VG Insights〈Indie Games on Steam in 2024〉的內容：只看到標題（https://gamedevreports.substack.com/p/video-game-insights-indie-games-on ）。

---

## 5. 評論數如何換算成銷量與營收

### 重點
本次沒有查到 2024–2026 年 Boxleiter／NB 倍數的任何一手來源。唯一有來源的換算線索是兩個「每則評論對應多少毛收入」的數字：一般法則 US$150，以及一款 US$5.99 的 bullet heaven 實例約 US$107–117。

### 有來源的發現
- 【第三方估計】steampageanalyzer 的經驗法則：1,000 則評論約等於 US$150,000 毛收入，即每則評論約 US$150（不分價位）。（搜尋摘要，2026-09-27）https://www.steampageanalyzer.com/niches/bullet-heaven
- 【第三方估計】Vital Shell（定價 US$5.99，首發折扣 20% 為 US$4.79）：Steam 頁面某次快照約 1,622 則評論；steampageanalyzer 記為 1,768 則、96% 好評（應為 2026-09-27）；games-stats 估計營收約 US$190,000（快照日不明，2026-12-08 查詢）。（搜尋摘要）https://games-stats.com/steam/game/vital-shell/ 、https://www.steampageanalyzer.com/niches/bullet-heaven
- 【第三方估計】Steam Revenue Calculator 與 Steam Revenue Report 都明說是用評論數反推（Boxleiter 法），不是稽核數字。（搜尋摘要）https://steam-revenue-calculator.com/tags 、https://weloveit.io/developers/steam-revenue-report/

### 推論
- 【推論】Vital Shell：US$190,000 ÷ 1,622–1,768 則 ≈ 每則評論 US$107–117。注意這是循環論證的風險：games-stats 的營收本身就是由評論數推出來的，所以這只說明該站對 US$5.99 遊戲用的係數，不是實測。
- 【推論】對定價 US$4.99–7.99 的遊戲，我在本筆記用「每則評論約 US$90–150 毛收入」做換算。對應關係：10 則 ≈ US$0.9K–1.5K；100 則 ≈ US$9K–15K；1,000 則 ≈ US$90K–150K。

### 缺口與未查證的記憶
- 2024–2026 年的 Boxleiter／NB 倍數、低價（US$3–10）遊戲的倍數、官方或分析師給的誤差範圍：**查不到**。
- 【記憶，未查證】Jake Birkett 約 2018 年把「銷量 ÷ 評論數」稱為 Boxleiter number，當時常見值約 50–80。
- 【記憶，未查證】Simon Carless（GameDiscoverCo）2020 年 8 月的開發者調查，2020 年發行遊戲的中位數約 38，常見區間約 20–60；之後幾年 GameDiscoverCo 與 How To Market A Game 常用約 30 倍，區間約 20–50 或 20–60。
- 【記憶，未查證】VG Insights 與 Gamalytic 的模型會依發行年、價格、好評率調整倍數；常見說法是低價與休閒向遊戲每則評論代表的銷量較多。
- 【記憶，未查證】follower 對 wishlist 的比例，GameDiscoverCo 的中位數約 1：10–12；wishlist 對首週銷量的轉換，How To Market A Game 與 GameDiscoverCo 常引用的中位數約 0.1–0.2 倍，範圍很寬。行銷細節由另一位研究者負責，這裡不展開。

---

## 6. 需求面：玩家興趣在成長還是萎縮？

### 重點
能查到的需求訊號都是正面的但屬於間接證據：Valve 在 2026 年 5 月設立官方標籤，並且（依標題）確認了首屆官方 Steam Bullet Fest；類型頭部比例高於 Steam 平均；2025 年的 Megabonk 是某資料站標籤下營收最高的遊戲。逐年類型總營收、CCU、Google Trends、tag follower 數這次都沒有查到。

### 有來源的發現
- 【官方】Valve 於 2026 年 5 月把 Bullet Heaven 設為官方標籤（見第 1 節）。https://store.steampowered.com/news/group/4145017/view/528746250052307455
- 【媒體】Rogueliker 的標題：〈The first official Steam Bullet Fest 2026 is confirmed for this summer〉。只看到標題，沒有內容與日期。（僅標題）https://rogueliker.com/bullet-heaven-fest-steam-tags/
- 【媒體】Games Press 的標題：〈Steam Launches a New Festival Following a Community-Led Push〉。只看到標題。（僅標題）https://www.gamespress.com/Steam-Launches-a-New-Festival-Following-a-Community-Led-Push
- 【官方】（Steam 商店特賣頁與 SteamDB 活動頁）Bullet Heaven Festival 至少辦到第 4 屆：Steam 上有〈Bullet Heaven Festival 2.0 - Human Qube Games〉特賣頁，SteamDB 有 Bullet Heaven Festival 4.0 的活動頁；Vital Shell 在 4.0 期間打 8 折。「由開發者社群（Human Qube Games）主辦而非 Valve 主辦」是我依頁面標題的判讀，未驗證。（搜尋摘要；各屆日期不明）https://store.steampowered.com/sale/BulletHeaven2 、https://steamdb.info/sales/event/697653428543820596/
- 【第三方估計】標籤下累計總營收：games-stats 約 US$1.2 億（1,473 款）；PureGameStats 毛額 US$2.375 億（1,223 款）。（搜尋摘要，2026-12-08 查詢）https://games-stats.com/steam/tags/?sort=revenue-median 、https://www.puregamestats.com/genres
- 【第三方估計】PureGameStats 標籤下營收最高的是 Megabonk。（搜尋摘要）https://www.puregamestats.com/genres
- 【第三方估計】類型的 1,000 則評論達成率 13.1%，是 Steam 整體 4.2% 的 3.1 倍（來源自承高估）。（搜尋摘要，2026-09-27）https://www.steampageanalyzer.com/niches
- 【第三方估計】How To Market A Game 的觀察：玩家喜歡玩 bullet heaven，但發行前不會為它興奮；Vital Shell 發行前的行銷數據很慢，在該站的基準上很少超過 Silver Tier，成功是發行後靠品質得來的。（搜尋摘要，2026-05-19）https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/
- 【論壇/自述】有 Medium 文章〈Report: Bullet Heaven As A Separate Genre〉（Anton Emelianov，與 Bullet Heaven Festival 相關）與〈The Bullet Heaven Genre Is Eating Gaming From the Inside〉。只看到標題。（僅標題）https://medium.com/@anton.emelianov/bullet-heaven-fest-report-f337b7f1cfbd 、https://medium.com/@choost-games/the-bullet-heaven-genre-is-eating-gaming-from-the-inside-f06410e938c0

### 推論
- 【推論】Valve 很少新增標籤（上一次是 2024 年），而且這次同時刪掉 28 個；把 Bullet Heaven 列為新增之首，加上官方主題節，表示 Valve 判斷這個類型的玩家需求是持續性的，值得做成導覽入口。這是需求持續的訊號，不是需求成長率的量測。
- 【推論】官方標籤與主題節同時也會吸引更多供給。2026 年貼標新作每週約 8.5 款，需求訊號再正面，單一新作分到的注意力未必增加。
- 【推論】games-stats 的標籤總營收（約 US$1.2 億）與清單第一名約 US$2,000 萬的數字，看起來不包含 Vampire Survivors 這類早期大作的完整營收（否則總額應更高），可能是這些舊作在快照當時尚未被貼標。所以這些「標籤總營收」不能當成類型的市場總量。未驗證。

### 缺口與未查證的記憶
- 逐年類型總營收、新作佔暢銷榜的比例、CCU、tag follower 數、Google Trends：**查不到**。
- 2022→2026 每年新出現的類型熱門作數量：查不到可引用的統計。
- 【記憶，未查證】我印象中的各年代表作：2022 年 Vampire Survivors（1.0）、20 Minutes Till Dawn、Brotato（EA）、Soulstone Survivors；2023 年 Halls of Torment（EA）、Death Must Die；2024 年 Deep Rock Galactic: Survivor（EA，印象中官方宣布首月售出 100 萬套）；2025 年 Megabonk（印象中單人開發、US$9.99、兩週內 100 萬套、同時在線峰值約 11.7 萬）、Ball x Pit。這份清單與數字都未經本次查證，2026 年的熱門作我沒有可靠印象。

---

## 7. 分布是否因價格帶、團隊類型、demo、混種而不同？

### 重點
幾乎沒有查到分組資料。只知道類型的定價中位數是 US$5.99，以及一個 US$5.99 的成功案例。

### 有來源的發現
- 【第三方估計】Bullet Heaven 付費遊戲的定價中位數 US$5.99，Steam 整體 US$4.99。（搜尋摘要，2026-09-27）https://www.steampageanalyzer.com/niches/bullet-heaven
- 【第三方估計】Vital Shell：定價 US$5.99、首發 8 折；約 1,622–1,768 則評論、96% 好評；估計營收約 US$190,000；賣點是 PS1 風格的機甲美術與配樂。（搜尋摘要）https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/ 、https://games-stats.com/steam/game/vital-shell/
- 【媒體】一篇上市報導說首發 8 折是為了「在 bullet heaven 飽和的情況下」刺激首日購買。（搜尋摘要，日期不明）https://en.techinbengali.com/vital-shell-launch-mech-bullet-hell-steam-2026/
- 【論壇/自述】相反意見：有 YouTube 評論說 Vital Shell 的 demo 畫面平淡、玩法陽春，評論者玩不完。（搜尋摘要）https://m.youtube.com/watch?v=6MFilS9ytgQ

### 推論
- 【推論】US$4.99–7.99 的定價落在類型中位數附近，本專案設定的價位與類型常態一致。至於哪個價格帶的中位營收較高，沒有資料。

### 缺口
- 依價格帶（US$2.99–4.99／6.99–9.99／12.99 以上）的分布：查不到。
- 依團隊類型（單人或業餘／工作室／有發行商）的分布：查不到。
- 有無 demo 的差異：查不到（steampageanalyzer 該頁的搜尋摘要明說沒有 demo 資料）。
- 與其他類型混種（例如塔防、基地建設）的表現：查不到任何數據。本專案的混種假設在這份筆記裡得不到支持，也得不到否定。

---

## 8. 買家是誰？

### 重點
這一題沒有查到任何資料。

### 有來源的發現
- 【第三方估計】唯一相關的線索：steampageanalyzer 註明它的評論數可能只反映英文評論。若屬實，中文玩家比例高的遊戲會在該站的統計裡被低估。（搜尋摘要，2026-09-27）https://www.steampageanalyzer.com/niches/bullet-heaven

### 缺口
- 代表作的國家別銷售佔比（中國、美國、日本、韓國、德國等）：查不到。
- Steam Deck 佔比：查不到。
- 與其他 roguelite 受眾的重疊：查不到。
- 【記憶，未查證】我印象中這個類型在簡體中文市場的評論佔比偏高，但沒有可引用的數字。

---

## 9. 2027 展望：類型對小團隊是否仍可行？

### 重點
唯一查到的分析師判斷來自 How To Market A Game（2026-05-19）：這個類型對能做出極高品質的小團隊仍可行，但已經不是可以快速開發、快速上架就賺到錢的類型。沒有查到任何針對 2027 年的明確預測。

### 有來源的發現

| 方向 | 論點 | 來源 |
|---|---|---|
| 仍可行 | 「Bullet Heaven 對能交出 excellent quality 的小團隊仍是可行的類型」 | 【第三方估計】（分析師判斷，搜尋摘要，2026-05-19）https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/ |
| 仍可行 | Vital Shell（US$5.99）在發行前數據平平的情況下，靠品質做到約 1,700 則評論、估計約 US$190,000 | 同上；https://games-stats.com/steam/game/vital-shell/ |
| 仍可行 | 類型的 1,000 則評論達成率是 Steam 平均的 3.1 倍；Valve 給了官方標籤與主題節 | https://www.steampageanalyzer.com/niches 、https://store.steampowered.com/news/group/4145017/view/528746250052307455 |
| 變難 | 「它已經不是 quick-win-rapid-release 的類型」 | 【第三方估計】（搜尋摘要，2026-05-19）https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/ |
| 變難 | 發行前的 wishlist 動能偏弱，玩家不會為 bullet heaven 預先興奮 | 同上 |
| 變難 | 2026 年貼標新作 329 款（至 9/27），是 23 個 niche 中「填滿最快」的 | 【第三方估計】（搜尋摘要，2026-09-27）https://www.steampageanalyzer.com/blog/steam-niches-2026-filling-fastest |
| 變難 | 標籤下的中位營收只有約 US$1.1K–1.5K（兩個資料站） | https://steam-revenue-calculator.com/tags 、https://games-stats.com/steam/tags/?sort=revenue-median |
| 變難 | Steam 整體：各年 cohort 中位數連續 12 年下降，2026 年為 US$1,728 | https://gameworldobserver.com/2026/09/01/the-median-revenue-of-games-on-steam-has-been-declining-for-12-consecutive-years |

### 推論
- 【推論】兩邊的證據並不互斥。頭部比例高（約 10% 過 US$100K）與中位數低（約 US$1K–6K）同時成立，表示這是一個結果高度分化的類型：做得出眾的作品回報明顯高於 Steam 平均，做得普通的作品與 Steam 上任何普通新作一樣幾乎沒有收入。
- 【推論】2027 年的供給大概率高於 2026 年：官方標籤降低了被發現的門檻，官方主題節給了上架時間點的誘因，而且類型開發成本低。沒有來源直接預測這一點。

### 缺口
- GameDiscoverCo 對 survivors-like 子類型的分析：查不到。
- 任何針對 2027 年的量化預測：查不到。
- 「這個類型的玩家會買很多款」的數據佐證（例如玩家持有同類遊戲數）：查不到。

---

## 10. 首年毛收入情境表（定價 US$4.99–7.99、無名的兩人團隊、2027 年前後上架）

**整張表都是【推論】。** 它不是任何來源給的分布，而是我把第 2–5 節的來源數字拼起來的結果。主要不確定性：(1) 所有營收都是由評論數反推的第三方估計；(2) 來源是「標籤下累計」而不是「首年」；(3) 已貼標的樣本偏向有人玩的遊戲；(4) 中位數各來源差近 6 倍。

| 情境 | 首年毛收入（US$） | 約當評論數 | 依據 |
|---|---|---|---|
| 後半段（P0–P50） | 0 至約 1,500；其中相當一部分低於 1,000 | 0 至約 10–15 則 | 標籤中位數 US$1.1K（https://steam-revenue-calculator.com/tags ）、約 US$1.2K–1.5K（https://games-stats.com/steam/tags/?sort=revenue-median ）；Steam 整體 2026 cohort 中位數 US$1,728（https://gameworldobserver.com/2026/09/01/the-median-revenue-of-games-on-steam-has-been-declining-for-12-consecutive-years ）；2025 年新作近半不到 10 則評論（https://x.com/SteamDB/status/1999420488271937702 ） |
| 中位數（P50） | 約 1,000–3,000（各來源的範圍是 1,100–6,400） | 約 10–30 則 | 同上；上緣參考 PureGameStats 的 US$6.4K（https://www.puregamestats.com/genres ）。我把中心放在低的一側，因為無名小團隊的表現應低於含工作室與發行商作品的整體 |
| 前 25%（P75） | 約 10,000–25,000 | 約 100–200 則 | 對數常態內插得 US$13K–27K（第 2 節）；偏樂觀的 cohort 中有 41.1% 達 100 則評論（https://www.steampageanalyzer.com/niches/bullet-heaven ，該數字只見於一則摘要） |
| 前 10%（P90） | 約 80,000–150,000 | 約 700–1,300 則 | 三個資料站都顯示約 10–11% 過 US$100K（https://steam-revenue-calculator.com/tags 、https://games-stats.com/steam/?tag=bullet-heaven 、https://www.puregamestats.com/genres ）；cohort 中 13.1% 過 1,000 則評論（https://www.steampageanalyzer.com/niches ）。Vital Shell（US$5.99、約 1,700 則、估計約 US$190,000）落在這一檔的上緣，而它是 How To Market A Game 拿來當成功案例的作品 |
| 前 1–2%（P98–P99） | 約 1,000,000 以上 | 約 8,000 則以上 | games-stats 區間：US$1M 以上約 2%（https://games-stats.com/steam/?tag=bullet-heaven ）；對數常態內插的 P98 為 US$0.5M–2M（第 2 節） |

使用這張表時的修正方向：
- 【推論】往下修的理由：來源是累計值而非首年；已貼標樣本有存活者偏誤（來源自承，https://www.steampageanalyzer.com/blog/steam-niches-2026-filling-fastest ）；Steam 各年 cohort 的中位數逐年下降；2027 年的供給可能更多；「無名兩人兼職團隊」位於整體母體的下半部。
- 【推論】往上修的理由：資料站樣本含大量 2026 年才上架幾週的新作，累計值尚未跑完第一年；PureGameStats 與 steampageanalyzer 的同來源比較都顯示類型中位數高於 Steam 整體。
- 【推論】開發者實收大約是毛收入的五到六成（扣除退款、各地銷售稅、Steam 的 30% 分成），自己的所得稅另計。這個比例是【記憶，未查證】的通則，本次沒有查到來源。

---

## 矛盾與不確定

1. **類型中位營收**：US$1.1K（Steam Revenue Calculator，951 款）、約 US$1.2K 與約 US$1.5K（games-stats 兩個快照，1,473–1,536 款）、US$6.4K（PureGameStats，1,223 款）。另有 cohort 中位數 75 則評論（steampageanalyzer，107 款），換算約 US$8K–11K。四者並列，沒有辦法判定哪個對；樣本與方法都不同。
2. **標籤下款數**：951、1,223（同頁另寫 1,260）、1,318、1,473、1,529–1,537。來源與快照日不同，且標籤仍在被陸續補貼。
3. **標籤總營收**：games-stats 約 US$1.2 億（用語是 net revenue）對 PureGameStats 的 US$2.375 億（gross）。毛額與淨額的定義、倍數都可能不同。
4. **+406% 的意義**：數字本身經兩個頁面互相印證（65 → 329），但來源自己說有一部分是貼標效應。真實年增率未知。
5. **2024–2026 三年合計 501 款，對標籤總數 1,318 款**：差額 817 款的組成（2023 年以前的舊作，或未發行的頁面）不明。
6. **「達到 100 則評論 41.1%」**：只在一則搜尋摘要出現；我第二次查詢時，摘要說找不到這個數字。可信度低於同表其他數字。
7. **PureGameStats 的「hit rate 24.9%」**：與同頁「118 款達 US$100K 以上」（= 9.6%）對不上，hit rate 的定義不明。
8. **Steam 整體 2026 年新作中位數**：US$1,728（Steam Revenue Report，約 9 月 1 日）對 US$290–350（games-stats，1 月 1 日至 4 月 22 日發行）。擷取時間與方法不同；另有二手網站引用「7,478 款、中位數約 US$250」歸給 r/gamedev，與 games-stats 原文的 6,169 款不符。
9. **Steam 每年發行數**：2024 年 18,452 對 19,714；2025 年 21,268／21,170 對 23,107 對 20,282 對 20,558；2026 年「20,220」的歸屬年份有疑義，另有未驗證的「超過 30,000」標題。
10. **Steam 整體 1,000 則評論達成率**：4.2%（2024-01 至 2025-06 發行）對 2.99%（2025 年發行，定義可能不同）。
11. **前 1% 佔營收比例**：84.5% 對 84.6%（不同媒體轉述同一份報告）。
12. **標籤上線日**：一則摘要寫 2026-05-18；媒體報導日為 05-19 與 05-20；Valve 公告只寫「Today」，日期我沒看到。
13. **Vital Shell 評論數**：1,622（Steam 頁面某次快照）對 1,768（steampageanalyzer）。應是不同時間點。
14. **類型中位數是否優於 Steam 整體**：同來源比較顯示較好（4.6 倍、6.8 倍），但兩者都受補貼標籤偏誤影響；games-stats 沒有可比的全站數字。結論是「頭部比例確定較高，中位數優勢不確定」。

15. **（第三輪新增）Brotato 銷量**：200 萬以上（開發者新聞稿）、約 300 萬（Raijin 估）、1,000 萬（Wikipedia 鏡像，未證實）。
16. **（第三輪新增）Megabonk 銷量**：100 萬（開發者，2025-10-02）、約 130 萬（VGI）、最多 410 萬（SteamPulse，日期不明）。
17. **（第三輪新增）Vital Shell**：營收 US$190K（games-stats）對 US$237K（Raijin）；評論數 1,114（Raijin）／1,622／1,768／1,985（不同日期）；願望清單敘述與先前筆記的 4,573 對不上。
18. **（第三輪新增）Roguelike 供給**：SteamDB 計 2024–2025 年各約 1,600 款，對另一 Substack 稱 2025 年 1,926 款；標籤定義不同。
19. **（第三輪新增）Valve 口徑**：5,863 款 >US$100K 含舊作，不能與 Gamalytic 的 8%（2025 新作）直接比較。
20. **（第三輪新增）「Steam Bullet Fest」**：先前筆記推測為含 demo 的節慶，實為 Valve 主題特賣（2026-06-08 至 06-15）；先前「官方主題節」的需求訊號推論需降級為「官方曝光活動」。
21. **（第三輪新增）Memory 項目查證結果**：Boxleiter 倍數（Birkett 2018 約 82/77、GameDiscoverCo 63/58 與 41/38）已有來源；「2024 年 limited 約八成」已有來源（79%）；「Megabonk 兩週 100 萬、DRG Survivor 首月 100 萬」已有來源；follower/wishlist 轉換、台灣預扣稅率、實收五到六成仍為【記憶，未查證】。

## 查不到的項目

（第三輪更新：以下第 6 項的 Year in Review 2024 與 limited 佔比已查到，見 0.2 與摘要；第 7 項的倍數已部分查到；其餘仍為查不到。第三輪另確認以下仍查不到：2022/2023 標籤制供給、國別分布、價格帶／團隊／demo／混種分組、2027 預測、Halls of Torment 銷量、Year in Review 2025 新作門檻。）

以下項目多數是因為搜尋額度在第 20 次查詢後用盡而沒有查，不是查過確認不存在。補查時建議的來源一併列出。

1. 2022、2023 年 bullet heaven／survivors-like 的發行數；以舊標籤組合計算的 2022–2026 逐年發行數。（建議：How To Market A Game 2026-05-19 全文、SteamDB 標籤頁、Gamalytic）
2. 類型營收與評論數的 P75／P90／P99 直接數字；少於 50 則評論的比例；US$1K／5K／10K 門檻的直接觀測佔比。（建議：games-stats 標籤頁的完整區間、Gamalytic 標籤統計）
3. How To Market A Game〈2026 State of Bullet Heavens〉全文中的數字（逐年款數、中位營收、成功比例、Vital Shell 的 wishlist 與銷量）。文章存在，摘要只帶出定性結論。
4. WN Hub 2026 年 6 月 survivors-like 文章的中位營收（付費牆）。https://wnhub.io/news/other/item-50056
5. Gamalytic、VG Insights／Sensor Tower、GameDiscoverCo 對此類型的任何統計或分析。
6. Valve 官方：Steam Year in Review 2024／2025、Steamworks blog 中關於新作超過 US$10K／100K／250K 的款數；「limited」遊戲佔比。
7. 2024–2026 年的 Boxleiter／NB 倍數、低價遊戲的倍數、誤差範圍；follower→wishlist、wishlist→首週銷量的基準（本筆記只有未查證的記憶）。
8. 需求面時間序列：逐年類型總營收、新作佔暢銷榜比例、CCU、tag follower 數、Google Trends、每年新熱門作數量。
9. 官方 Steam Bullet Fest 2026 的日期、參與規模與成效（只看到標題）。
10. 依價格帶、團隊類型、有無 demo、是否混種的分布差異。
11. 買家地區分布、Steam Deck 佔比、與其他 roguelite 受眾的重疊。
12. 任何針對 2027 年的分析師預測。
13. 2026 年 Steam 發行總數的可靠數字。
14. Megabonk、Deep Rock Galactic: Survivor、Brotato 等代表作的官方銷量（本筆記只有未查證的記憶）。
15. Vital Shell 的發行日期。

## 對本專案的含意（推論）

以下全部是【推論】，依據是上面各節的來源數字。

1. **把首年毛收入的預設值放在 US$1,000–3,000。** 這是情境表的中位數區間。大約一半的機率低於 US$1,500。團隊的現金預算 NT$20,000–30,000（約 US$620–930）大約需要 US$1,100–1,700 的毛收入才能打平（以實收五到六成估算，該比例未查證），所以回收現金成本的機率大約是一半；兩人投入的工時在中位數情境下沒有實質報酬。每週 15–20 人時、做一年約 780–1,040 人時，中位數情境的實收折合每小時約 US$1–2。
2. **「做得好」的合理目標是前 25%，不是前 10%。** 前 25% 大約是 100–200 則評論、US$10K–25K 毛收入。前 10%（約 700–1,300 則評論、US$80K–150K）是 Vital Shell 那一級，How To Market A Game 把它的條件描述為 excellent quality。規劃時不應以前 10% 為基準情境。
3. **類型並沒有死，但已經不是低門檻的快速獲利類型。** 支持可行的證據：約 10% 的已貼標遊戲過 US$100K、1,000 則評論達成率是 Steam 平均的 3.1 倍（高估）、Valve 設立官方標籤與主題節。支持變難的證據：How To Market A Game 明說它不再是 quick-win-rapid-release；2026 年每週約 8.5 款貼標新作；中位營收只有 US$1K 出頭。兩者同時成立，表示結果高度取決於作品本身是否出眾。
4. **發行前的 wishlist 數字在這個類型可能偏低，不宜單獨當成停損訊號，也不能指望它帶來首發能見度。** 依據是 How To Market A Game 對 Vital Shell 的觀察（發行前很少超過 Silver Tier，發行後靠品質成功）。這只是一個案例加上作者的理論，樣本為一。行銷細節請以另一份筆記為準。
5. **定價 US$4.99–7.99 與類型常態一致。** 類型定價中位數是 US$5.99，Vital Shell 也是 US$5.99。沒有資料顯示哪個價格帶的結果較好。
6. **混種（survivors-like 加塔防／基地建設）假設在這份筆記裡沒有任何數據支持或否定。** 市場資料查不到混種作品的分組表現。這個假設只能靠 demo 與試玩數據驗證，不能靠本筆記的市場數字背書。
7. **上架時要貼 Bullet Heaven 官方標籤，並留意官方 Steam Bullet Fest 的時程。** 標籤是 2026 年 5 月才有的官方導覽入口；官方主題節若在 2027 年續辦，是少數免費的類型內曝光機會。主題節的日期與成效本次查不到，需要補查。
8. **評論數是本專案最實用的追蹤指標。** 以每則評論約 US$90–150 毛收入換算：10 則約等於打平現金成本，100 則約等於前 25%，1,000 則約等於前 10%。這個換算係數本身是第三方估計，誤差大。
9. **需要補查才能下的決定**：(a) Valve 官方的營收門檻統計；(b) Gamalytic 或 GameDiscoverCo 對此標籤的首年分布；(c) 買家地區分布（決定是否優先做簡體中文在地化）；(d) 低價遊戲的評論倍數；(e) 台灣開發者在 Steam 的美國來源收入預扣稅率（【記憶，未查證】台灣與美國沒有所得稅協定，可能適用較高的預扣稅率，會直接影響實收）。
