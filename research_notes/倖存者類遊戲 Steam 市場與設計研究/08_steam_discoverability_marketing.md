# 08 Steam 能見度與行銷：極低預算雙人團隊的實戰手冊（2026–2027）

> 筆記日期：2026-12-08。對象：台灣兩人兼職團隊（合計每週 15–20 人時）、Godot 4、Steam premium 買斷制 survivors-like / bullet heaven（可能混 tower defense）、定價約 US$5–10、總預算約 NT$20,000–30,000（≈US$620–930）、預計 2027 年前後上市。

## 0. 研究限制與標籤說明（務必先讀）

**本份筆記只完成了一部分查證，請勿當成完整研究。**

- 本次只成功執行 16 次 WebSearch。第 17–20 次查詢被系統拒絕，原因是「本回合 WebSearch 額度已用完（200 次，所有 agent 共用）」。之後我沒有再搜尋，也沒有繞過限制。
- WebFetch 依規定只試 2 次，兩次都失敗（`howtomarketagame.com`、`steamcommunity.com` 皆 `ENOTFOUND`，不在本 session 的允許網域內）。要開原文，需在 session 網路設定中允許這兩個網域。
- 因此：**所有帶來源的數字都只在搜尋結果摘要中看到，沒有開過原頁**，一律標「（搜尋摘要）」。搜尋摘要本身是機器整理的，可能轉述錯誤；重要數字在採用前請開原文核對。
- 搜尋摘要常常不指明某一句話出自哪一個搜尋結果。我附的是該次搜尋回傳、最可能的網址；標「（出處對應未確認）」的列，表示我無法確定數字就在那一頁。
- 有實際查證的主題：願望清單／Popular Upcoming／轉換率（§1）、Next Fest（§4）、Valve 主題節慶行事曆與 Bullet Fest（§5）。
- **沒有查證、只能靠記憶的主題**：Steam 頁面與膠囊圖（§2）、Demo 規則與基準（§3）、第三方與亞洲活動（§5 後半）、實況主（§6）、短影音（§7）、Reddit／itch（§8）、付費廣告（§9）、發行商與補助（§10）、上市機制（§11）。這些段落全部標【記憶，未查證】，而且多數規則我最後一次看到的版本早於 2025 年。

**標籤**

| 標籤 | 意義 |
|---|---|
| 【官方】 | Valve／開發者／發行商自己的說法 |
| 【第三方估計】 | How To Market A Game（HTMAG）、GameDiscoverCo 等資料分析；**誤差可能很大**，多為自願填答的問卷樣本 |
| 【媒體】 | 新聞報導（常是轉述官方公告） |
| 【論壇/自述】 | 開發者自述、論壇 |
| 【推論】 | 我自己的推論 |
| 【記憶，未查證】 | 來自模型記憶，本次沒有查到來源；附的網址是記憶中的出處，本次未開啟 |
| （搜尋摘要） | 數字只在搜尋結果摘要看到，沒開原頁 |
| 「二手」 | 來源是轉述 HTMAG／GameDiscoverCo 的行銷部落格，不是原始出處 |

---

## 1. 願望清單基準、Popular Upcoming、轉換率、Valve 2025–2026 變動

### 重點
- 「7,000–10,000 願望清單就能上 Popular Upcoming」在 2026 年已不可靠。2026-06 的抽樣顯示榜上遊戲中位數約 13,000，且 Valve 同月把該分頁改成偏向「未來一個月最受期待的作品」。小遊戲的新入口是 Personal Calendar（2026-10-23 正式上線）。
- 願望清單的「含金量」有爭議：HTMAG（2026-10）說 2023–2025 上市的遊戲每張願望清單的首月銷量約為 2020–2022 的一半；GameDiscoverCo（2025-10）用另一份資料說沒有下降。

### 有來源的發現

**A. 願望清單數量基準**

| 指標 | 數值 | 資料日期 | 標籤 | 來源 |
|---|---|---|---|---|
| Coming Soon 頁上線後前 2 週的願望清單（25–75 百分位） | Bronze 23–68；Silver 79–441；Gold 134–1,575；Diamond 426–4,275 | 原研究 2021-12-12（**早於 2025**）。搜尋摘要說 benchmarks 頁標「2026-09 研究」，但數字與 2021 版相同，日期存疑 | 【第三方估計】（搜尋摘要） | https://howtomarketagame.com/benchmarks/ ；https://howtomarketagame.com/2021/12/12/how-many-wishlists-can-you-expect-when-you-launch-your-games-coming-soon-steam-page |
| HTMAG 四級的定義：依**營收**分，不是依願望清單速度 | Bronze US$0–10,000；Silver US$10,001–249K；Gold US$250K–999K；Diamond US$1M+ | benchmarks 頁，2026 年仍在線；頁面內各研究日期不一 | 【第三方估計】（搜尋摘要） | https://howtomarketagame.com/benchmarks/ |
| 各級「上市時願望清單」中位數（較舊的一組） | Bronze 低於 6,000；Silver 6,000；Gold 30,000；Diamond 150,000 | 二手未註明日期；我推測是 HTMAG 2022-09-26 那篇的表（**早於 2025**） | 【第三方估計】二手（搜尋摘要） | https://www.steampageanalyzer.com/blog/how-many-wishlists-before-launch ；原文應為 https://howtomarketagame.com/2022/09/26/how-many-wishlists-should-i-have-when-i-launch-my-game/ |
| 同上（二手稱是 2026-06 更新版） | Bronze 5,000；Silver 8,000；Gold 50,000；Diamond 90,000 | 2026-06（二手說法，未在原站確認） | 【第三方估計】二手（搜尋摘要） | https://www.steampageanalyzer.com/blog/how-many-wishlists-before-launch |
| 另一個二手說法 | Gold（US$250K+）通常要 30,000–50,000；Diamond（US$1M+）通常要 100,000 以上 | 文章日期不明（2026 年搜尋到） | 【第三方估計】二手（搜尋摘要） | https://presskit.gg/field-guides/how-many-wishlists-to-launch |
| 每週願望清單速度分級（bronze/silver/gold/diamond） | **查不到**數字。只確認 HTMAG 註明「分級依營收，不是依每週速度，速度相近的遊戲可能落在不同級」 | — | 【第三方估計】（搜尋摘要） | https://howtomarketagame.com/benchmarks/ |

**B. Popular Upcoming 與 Personal Calendar**

| 指標 | 數值 | 資料日期 | 標籤 | 來源 |
|---|---|---|---|---|
| Valve 是否公布門檻 | 沒有公布 | 2026 | 【第三方估計】二手（搜尋摘要） | https://www.trapster.gg/blog/steam-popular-upcoming |
| Zukowski 對榜上遊戲的一日抽樣 | 第 30 百分位 8,470；中位數 13,270；第 70 百分位 20,000；有些低於 7,000 | 2026-06 | 【第三方估計】二手（搜尋摘要） | https://www.trapster.gg/blog/steam-popular-upcoming ；https://www.steampageanalyzer.com/blog/steam-popular-upcoming-list |
| 相反說法：Popular Upcoming 現在約需 100k（原本約 7k） | 約 100,000（稱是 Zukowski 估計） | 2026（搜尋摘要沒指明是哪一篇，候選如下） | 【第三方估計】二手、單一來源（搜尋摘要） | https://gleam.io/blog/steam-wishlist-strategies/ ；https://www.thegamemarketer.com/insight-posts/steam-wishlist-growth-strategies-that-actually-work |
| Valve 修改 Popular Upcoming 分頁 | 改為更能呈現「未來一個月最受期待的作品」；小眾作品導向 Personal Calendar | 2026-06（只有一個二手來源給這個月份） | 【第三方估計】二手（搜尋摘要） | https://www.trapster.gg/blog/steam-popular-upcoming |
| 進 Personal Calendar 的願望清單量 | 約 8,000 起（Zukowski 早期抽樣）；另一說 8k–30k | 2026 | 【第三方估計】二手（搜尋摘要；出處對應未確認） | https://www.salientpr.com/blog/steam-wishlists-bank-the-total-time-the-launch ；https://gleam.io/blog/steam-wishlist-strategies/ |
| Personal Calendar 時程 | 2025-10 起在 Steam Labs 測試；2026-10-23 成為商店正式功能 | 2026-10-23 | 【媒體】（搜尋摘要） | https://www.neowin.net/news/valve-launches-steam-personal-calendar-for-enhanced-game-recommendations/ |
| Personal Calendar 顯示範圍 | 首頁版：本週、過去兩週、未來兩週；專頁：八週視窗 | 2026-10 | 【媒體】（搜尋摘要） | https://www.neowin.net/news/valve-launches-steam-personal-calendar-for-enhanced-game-recommendations/ |
| Personal Calendar 規則 | 不能付費買位置；遊戲須有公開的 Coming Soon 頁，且**設定明確的發售日期** | 2026-10 | 【媒體】轉述官方（搜尋摘要；出處對應未確認） | https://tech.yahoo.com/gaming/articles/steams-personal-calendar-feature-nudges-161544554.html ；https://www.neowin.net/news/valve-launches-steam-personal-calendar-for-enhanced-game-recommendations/ |
| 仍在流傳的舊數字 | 許多 2026 年指南仍寫「約 7,000 可上 Popular Upcoming」 | 2026 | 【第三方估計】二手（搜尋摘要） | https://presskit.gg/field-guides/how-to-build-steam-wishlist |
| Zukowski 對 2026 變動的結論 | 「動能（momentum）並沒有變得更重要」 | 2026 | 【第三方估計】二手（搜尋摘要；出處對應未確認） | https://www.salientpr.com/blog/steam-wishlists-bank-the-total-time-the-launch ；https://www.trapster.gg/blog/steam-popular-upcoming |

**C. 願望清單 → 銷量轉換**

| 指標 | 數值 | 資料日期 | 標籤 | 來源 |
|---|---|---|---|---|
| 首月「每張上市願望清單的銷量」 | 2023–2025 上市：0.22；2020–2022 上市：0.45（範圍很寬） | 2026-10-13 | 【第三方估計】（搜尋摘要） | https://howtomarketagame.com/2026/10/13/wishlist-inflation-is-real-but-they-are-still-important/ |
| 六個月 | 0.43 對 0.82 | 2026-10-13 | 【第三方估計】二手（搜尋摘要） | https://gamedevreports.substack.com/p/how-to-market-a-game-steam-wishlists |
| 一年 | 0.7 對 0.99 | 2026-10-13 | 【第三方估計】二手（搜尋摘要） | https://gamedevreports.substack.com/p/how-to-market-a-game-steam-wishlists |
| 上述樣本 | 160 款（2020–2022：34 款；2023–2025：126 款），讀者問卷 | 2026-10 | 【第三方估計】二手（搜尋摘要） | https://spritzconsulting.com/resources/tools/steam-sales-forecast-calculator.html |
| 願望清單仍能預測首月銷量 | 兩個時期的預測力差不多，只是每張換到的銷量變少 | 2026-10 | 【第三方估計】二手（搜尋摘要） | https://www.steampageanalyzer.com/blog/how-many-wishlists-before-launch |
| GameDiscoverCo 首週轉換（2024 年上市、約 420 款） | 中位數 10.5%；第 25 百分位 4.8%；第 75 百分位 26.0% | 2024-12（**早於 2025**） | 【第三方估計】二手（搜尋摘要） | https://www.steampageanalyzer.com/blog/steam-wishlist-conversion-rates |
| GameDiscoverCo 首週（只含上市時 >25,000 願望清單的遊戲） | 中位數 0.15；排除成人遊戲約 0.14；定價 >US$10 的遊戲 0.10；未發現下降 | 2025-10 | 【第三方估計】二手（搜尋摘要） | https://flockbay.com/blog/wishlist-conversion-rate/ ；https://www.trapster.gg/blog/steam-wishlist-conversion-rate ；https://www.salientpr.com/blog/steam-wishlists-bank-the-total-time-the-launch |
| HTMAG 舊表：首週轉換依營收級距 | US$1,000：11.93%；US$10,000：20.49%；US$100,000：25.35%；US$1,000,000：27.08% | 二手說是 2020 年研究（**早於 2025**） | 【第三方估計】（搜尋摘要） | https://howtomarketagame.com/benchmarks/ |
| 依價格分級的轉換率 | 只找到「>US$10 為 0.10、整體 0.15」這一刀；US$5–10 級距的細分**查不到** | 2025-10 | — | https://flockbay.com/blog/wishlist-conversion-rate/ |

**D. 競爭基數（與能見度直接相關）**

- 【媒體】SteamDB 統計 2026-10 單月 Steam 有 3,765 款新發行（搜尋摘要）。https://maketecheasier.com/valve-cancels-february-next-fest/
- 【第三方估計】一篇文章標題為「11 月的 Steam 新作有 83% 同時在線從未超過 10 人」；只看到標題，推測指 2026-11（搜尋摘要）。https://indietooling.com/posts/steam-november-releases-10-players

**E. Valve 2025–2026 的變動（有查到的）**

- 【媒體】Personal Calendar：2025-10 Labs 測試 → 2026-10-23 正式（見上表）。
- 【第三方估計】二手：Popular Upcoming 於 2026-06 改版（見上表；月份只有單一來源）。
- 【媒體】Valve 於 2026-11-30 的 Steamworks 公告取消 2027-02 Next Fest（詳見 §4）。https://videocardz.com/newz/valve-cancels-february-2027-steam-next-fest-following-surge-in-game-submissions
- 【媒體】同一公告說 Steam Direct 新夥伴註冊大增、上線流程等待變長，Valve 表示「未來幾週」會說明 Steam Direct 上線流程的調整（2026-11-30；搜尋摘要；出處對應未確認）。https://hwbusters.com/news/valve-cancels-februarys-steam-next-fest-as-demo-reviews-and-developer-sign-ups-pile-up/ ；https://maketecheasier.com/valve-cancels-february-next-fest/
- 【記憶，未查證】2025 年 Valve 推出新版商店選單（導覽列）與加寬的商店頁；2025-08 起評論分數改為可依語言計算。出處查不到，請補查。
- 願望清單通知信、launch visibility round 在 2025–2026 是否有變：**查不到**。

### 推論
- 【推論】對願望清單很可能只有數百到數千的遊戲，Popular Upcoming 不應列入計畫。Personal Calendar 的估計門檻（約 8,000 起）也高於本專案的中位預期（見 §12），但它要求「明確發售日期」這一點是零成本的，應該照做。
- 【推論】US$5–10 的遊戲每張願望清單換到的銷量，可能高於 GameDiscoverCo 的 0.15（因為 >US$10 的是 0.10），但該樣本只含 >25,000 願望清單的遊戲，不能直接套到小遊戲。

### 缺口
- New & Trending 的進榜門檻（營收或銷量）：查不到。
- HTMAG 每週願望清單速度分級的實際數字：查不到。
- GameDiscoverCo 2026 年的轉換率更新：查不到（搜尋結果只到 2025-10）。

---

## 2. Steam 頁面時機、膠囊圖、標籤

### 重點
本節沒有查到任何 2025–2026 來源，全部是記憶，使用前必須補查。

### 有來源的發現
- 【第三方估計】Coming Soon 頁上線後前兩週的願望清單，可當作頁面健康度的第一個讀數：Silver 級 79–441、Bronze 級 23–68（原研究 2021-12；搜尋摘要）。https://howtomarketagame.com/benchmarks/
- 【記憶，未查證】Valve 自 2022-09-01 起規定：膠囊圖只能放遊戲美術、遊戲名稱與正式副標；不得放評論分數、獎項名稱或標誌、折扣文案、宣傳其他產品的文字；重大更新文字只能用限時的 Artwork Override。最後確認早於 2025。https://partner.steamgames.com/doc/store/assets/rules
- 【記憶，未查證】2024 年 Valve 把商店圖像素材的解析度要求加倍。確切尺寸與生效日查不到。https://partner.steamgames.com/doc/store/assets
- 【記憶，未查證】付 Steam Direct 費用後要等 30 天才能首次發行；商店頁須以 Coming Soon 公開至少兩週才能上市。最後確認早於 2025。https://partner.steamgames.com/doc/gettingstarted/appfee
- 【記憶，未查證】Steam Direct 費用為每款 US$100，調整後總營收達 US$1,000 後可回收。最後確認早於 2025；且 Valve 已預告流程調整（§1-E）。https://partner.steamgames.com/doc/gettingstarted/appfee
- 【記憶，未查證】委託專業膠囊圖畫師的行情約在「數百到一千多美元」；這是印象，沒有 2026 年報價來源，誤差大。出處查不到。
- 【記憶，未查證】標籤順序越前面權重越高，影響「More Like This」與推薦的對象。https://partner.steamgames.com/doc/store/tags

### 推論
- 【推論】Zukowski 一貫主張「越早開頁越好，有可信的美術與預告片就開」。對本專案，開頁時點受限於素材是否成形，而不是行銷日程。
- 【推論】膠囊圖若外包，可能吃掉總預算的三分之一以上。這是本專案預算中最需要先決定的一筆。

### 缺口
- 曝光 → 造訪 → 願望清單的轉換基準：查不到。
- 2026 年膠囊圖畫師報價：查不到。
- Steam 是否已有正式的「Bullet Heaven」或「Survivors-like」標籤：查不到。搜尋摘要只說 Bullet Fest 報名時要選 bullet hell 或 bullet heaven，「未確認有專屬標籤」。https://rogueliker.com/bullet-heaven-fest-steam-tags/ 開發者可在 Steamworks 的標籤精靈直接確認。
- 混種遊戲的標籤策略實證：查不到。

---

## 3. Demo

### 重點
有查到的只有「demo 玩家轉願望清單的比例」，而且各來源差距大。Demo 專屬商店頁、demo 評論、demo 榜單的現況沒有查證。

### 有來源的發現
- 【第三方估計】HTMAG 分析 2024-06 Next Fest：平均約 20% 的 demo 玩家會加願望清單（2024-06，**早於 2025**；搜尋摘要）。https://howtomarketagame.com/2024/06/24/do-demos-help-earn-wishlists-steam-next-fest-june-2024/
- 【第三方估計】HTMAG 2026-06-30〈Most people will play your demo and not wishlist it and that is ok〉：大多數人玩了 demo 不會加願望清單；文中提到一個 24.5% 的「玩了且加願望清單」數字（搜尋摘要，脈絡不明）。https://howtomarketagame.com/2026/06/30/nobody-plays-demos-and-that-is-ok/
- 【第三方估計】二手：有來源把「demo→願望清單中位數 19.3%」歸給 HTMAG 的 2026-06 Next Fest 資料，Gleam 則寫「約 19%」；19.3% 出自哪一頁搜尋摘要沒指明，也未在原站確認（搜尋摘要）。https://gleam.io/blog/steam-wishlist-strategies/
- 【第三方估計】相反數字：Game-Ace 引「業界座談」說 Next Fest 期間打磨良好的 demo 是 5–10%（日期不明；搜尋摘要）。https://game-ace.com/blog/how-to-make-a-game-demo/
- 【第三方估計】Masa Kei 分析 2026-06 Next Fest：許多願望清單來自沒玩過 demo 的人（搜尋摘要）。https://note.com/masa_kei/n/n369bc7982143?hl=en
- 【第三方估計】HTMAG 2026-02-02 有一篇〈Should you keep your demo up post launch?〉；**只看到標題，結論查不到**。https://howtomarketagame.com/2026/02/02/should-you-keep-your-demo-up-post-launch/
- 【官方】Next Fest 的 demo 若要給媒體預覽，須在活動開始前 10 天（或更早）公開（搜尋摘要）。https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest
- 【記憶，未查證】2024-07 Valve 的 demo 更新：demo 可選擇擁有獨立商店頁；有獨立頁的 demo 可有自己的使用者評論；demo 可出現在免費類榜單；demo 上線時可通知已加願望清單或追蹤的玩家。現況未確認，最後確認早於 2025。https://partner.steamgames.com/doc/store/application/demos
- 【記憶，未查證】Steam 首頁有「Trending Free」分頁，demo 可上榜。現況未確認。

**Survivors-like 的 demo／免費版先行案例（全部【記憶，未查證】，出處查不到）**

| 遊戲 | 記憶中的事實 |
|---|---|
| Vampire Survivors | 2021-03 先有 itch.io 免費網頁版；2021-12-17 Steam Early Access，US$2.99；2022-01 經實況主與 YouTuber 帶動爆紅 |
| Brotato | 個人開發者 Blobfish；先有免費 demo；2022-09-27 Early Access，US$4.99 |
| 20 Minutes Till Dawn | 先有免費網頁版；2022-06 Steam Early Access，US$2.99 |
| Halls of Torment | Chasing Carrots；2023-05-24 Early Access，US$4.99；上市前有 demo |
| Deep Rock Galactic: Survivor | Funday Games 開發、Ghost Ship Publishing 發行；Next Fest demo；2024-02-14 Early Access，US$9.99 |
| Megabonk | 個人開發者 vedinad；2025-09 上市，US$9.99；兩週內破百萬套 |

### 推論
- 【推論】這個類型的代表作幾乎都先有免費可玩版本，再進 Early Access。這與「demo 對 survivors-like 有效」一致，但都是倖存者偏差下的成功案例，不能證明 demo 對一般作品有同樣效果。

### 缺口
- Demo 中位遊玩時間的基準、什麼算「好」：查不到。
- Demo 獨立頁與 demo 評論在 2026 年的現況：查不到。
- 上市後是否保留 demo 的資料結論：查不到（只知有 HTMAG 2026-02-02 一文）。
- Megabonk、2026 年新作的 demo 數據：查不到。

---

## 4. Steam Next Fest

### 重點
- **2027-02 場已取消**（Valve 2026-11-30 公告）。下一場是 2027-06-14 至 06-21，Valve 只說「目標」是趕上；活動本身與陳列方式會改，細節預定 2027 年初公布。
- 2026 年三場的資料一致指向：進場時願望清單越多，收穫越多；進場低於 1,000 的遊戲在 2026-06 被淹沒；2026-10 參加數暴增到約 7,000 款，典型收穫大幅下滑。

### 有來源的發現

**A. 日期與規則**

| 場次 | 日期 | 報名／繳件 | 標籤 | 來源 |
|---|---|---|---|---|
| 2026-02 | 2026-02-23 至 03-02 | — | 【媒體】（搜尋摘要） | https://www.gamesradar.com/games/steam-next-fest-guide/ |
| 2026-06 | 2026-06-15 至 06-22 | — | 【官方】（搜尋摘要） | https://steamcommunity.com/groups/steamworks/announcements/detail/493837645658461608 |
| 2026-10 | 2026-10-19 至 10-26 | 第三方稱報名截止 2026-08-31；官方頁列 2026-09-28 為所有必要項目送審期限 | 【官方】＋【第三方估計】（搜尋摘要） | https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest/2026october?language=english ；https://rocketbrush.com/blog/steam-next-fest |
| 2027-02 | 原訂 2027-02-22 至 03-01，**已取消**，無替代活動 | 原報名截止為 01-10 23:59 PST（已無意義） | 【媒體】轉述官方（搜尋摘要） | https://www.notebookcheck.net/Valve-cancels-February-2027-Steam-Next-Fest.1464213.0.html ；https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest/feb_2027 |
| 2027-06 | 2027-06-14 至 06-21 | 第三方稱報名截止 2027-04-25 23:59 PDT（**單一來源**，且活動正在重整，可能變動） | 【官方】日期／【第三方估計】截止日（搜尋摘要） | https://steamcommunity.com/groups/steamworks/announcements/detail/668369251018480125 ；https://rocketbrush.com/blog/steam-next-fest ；官方頁 https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest/june_2027 |
| 2027-10 | **查不到**（2027 下半年行事曆尚未公布） | — | — | https://fullcleared.com/news/steams-2027-spring-and-summer-sale-dates-are-locked-in/ |

- 【官方】資格：尚未發行、有可玩 demo 的遊戲；對發售日沒有要求，只要晚於該場 Next Fest（2026 年頁面；搜尋摘要）。https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest
- 【官方】一款遊戲只能參加一次：demo 參加過一場後，不能再出現在之後的 Next Fest（2026；搜尋摘要）。https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest
- 【官方】Press Preview：demo 須在活動前 10 天或更早公開；活動當天才公開只算公開場（2026；搜尋摘要）。https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest
- 【媒體】取消 2027-02 場的理由（Valve 2026-11-30）：遊戲、demo、DLC 數量大增拖慢審核，而每次 Next Fest 前湧入的 demo 讓情況更糟；Next Fest 參加者成長；Steam Direct 新註冊大增（搜尋摘要）。https://tech.yahoo.com/gaming/articles/valve-cancels-steams-february-2027-125911600.html
- 【媒體】Valve 預告的改善：送審工具在審核前先抓出問題、增加審核人力與工具、協助 build 一次過審；並「重整活動的某些面向與陳列遊戲的方式」。已報名 2 月場的遊戲自動取消報名，可參加之後的場次。Valve 重申只有未發行遊戲可參加（2026-11-30；搜尋摘要）。https://maketecheasier.com/valve-cancels-february-next-fest/ ；https://videocardz.com/newz/valve-cancels-february-2027-steam-next-fest-following-surge-in-game-submissions
- 【媒體】取消之前，2026-10 場因 AI 生成遊戲受到批評（搜尋摘要）。https://www.techradar.com/gaming/pc-gaming/valve-cancels-next-fest-following-a-substantial-increase-in-games-flooding-onto-steam-as-pc-gamers-wonder-how-itll-fight-the-rising-tide-of-ai-slop

**B. 收穫基準**

| 場次 | 指標 | 數值 | 標籤 | 來源 |
|---|---|---|---|---|
| 2026-02 | HTMAG 問卷（182 份）活動期間新增願望清單 | 中位數 806；第 70 百分位 1,839；第 95 百分位 13,461 | 【第三方估計】二手（搜尋摘要；出處對應未確認，原站未見到這三個數字） | https://ziva.sh/blogs/steam-next-fest-2026 ；https://recognizingpatterns.substack.com/p/steam-next-fest-june-2026-communities （也引 806）；原站 https://howtomarketagame.com/2025/03/26/benchmarks-how-many-wishlists-can-i-get-from-steam-next-fest/ |
| 2026-02 | HTMAG 分級 | Bronze 0–999；Silver 1,000–6,999；Gold 7,000–9,999；Diamond 10,000+ | 【第三方估計】（搜尋摘要） | https://howtomarketagame.com/2025/03/26/benchmarks-how-many-wishlists-can-i-get-from-steam-next-fest/ |
| 2026-02 | 最強預測因子 | 進場前願望清單數，Spearman r = 0.825 | 【第三方估計】（搜尋摘要） | https://howtomarketagame.com/2025/03/26/benchmarks-how-many-wishlists-can-i-get-from-steam-next-fest/ |
| 2026-06 | 參加 demo 數 | 4,244（SakujoData）；約 4,400（GameDiscoverCo） | 【第三方估計】（搜尋摘要） | https://www.sakujodata.com/reports/steam-next-fest-june-2026 ；https://tech-insider.org/steam-next-fest-june-2026/ |
| 2026-06 | 依進場願望清單分組的典型收穫 | 進場 <1k：322；進場 1k–10k：1,006（二手轉述 HTMAG 問卷，場次歸屬未完全確認） | 【第三方估計】二手（搜尋摘要） | https://gleam.io/blog/steam-wishlist-strategies/ |
| 2026-06 | 與 2026-02 比較 | 進場 >1,000 的各組中位數都比 2 月好；進場 <1,000 的組被擠壓，但仍有少數在活動中拿到 13K | 【第三方估計】（搜尋摘要） | https://howtomarketagame.com/2026/07/13/did-ai-slop-ruin-steam-next-fest-june-2026/ |
| 2026-06 | 集中度 | 約 4% 的遊戲拿走近 70% 的願望清單增量 | 【第三方估計】（搜尋摘要） | https://www.sakujodata.com/reports/steam-next-fest-june-2026 |
| 2026-06 | 「真實中位數」估計（含未填問卷者） | 約 200 | 【第三方估計】單一 Substack（搜尋摘要） | https://recognizingpatterns.substack.com/p/steam-next-fest-june-2026-communities |
| 2026-06 | 動能 vs 基數 | 活動前兩週的願望清單動能相關 0.61；進場基數相關 0.47（HTMAG 自稱是弱訊號） | 【第三方估計】（搜尋摘要） | https://howtomarketagame.com/2026/07/14/games-that-used-momentum-for-steam-next-fest-success/ |
| 2026-10 | 參加數 | 6,942（HTMAG）；7,300 以上，比 6 月多 66.6%（GameDiscoverCo） | 【第三方估計】（搜尋摘要） | https://howtomarketagame.com/2026/10/21/how-sloppy-is-the-october-2026-steam-next-fest/ ；https://tech-insider.org/steam-next-fest-june-2026/ |
| 2026-10 | 前 10% 遊戲的收穫（稱是 GameDiscoverCo 估計） | 63 個追蹤者，約 1,500 願望清單，比 6 月少 48%（**兩個數字的比例不合理，見 §14**） | 【第三方估計】二手（搜尋摘要；出處對應未確認） | https://tech-insider.org/steam-next-fest-june-2026/ ；https://gamedevreports.substack.com/p/how-to-market-a-game-first-results |
| 2026-10 | 全體中位數 | 追蹤者 +13，約 125 願望清單（某指南，該指南未註明資料出處） | 【第三方估計】二手、無出處（搜尋摘要；出處對應未確認） | https://www.immutable.com/guides/how-to-win-at-steam-next-fest ；https://app.cinevva.com/guides/steam-next-fest-strategy |
| 2026-10 | 活動前一週的追蹤者變化 | 前 25 名：進場中位約 5,500 追蹤者，最後一週 +220（+7%）；第 101 名以後：約 +1 | 【第三方估計】（搜尋摘要） | https://howtomarketagame.com/2026/10/21/how-sloppy-is-the-october-2026-steam-next-fest/ |
| 2026-10 | 相關性 | 進場追蹤者總數與尖峰同時在線 Spearman ρ 0.55；活動前成長百分比 −0.13 | 【第三方估計】（搜尋摘要） | https://howtomarketagame.com/2026/10/21/how-sloppy-is-the-october-2026-steam-next-fest/ |

- 「新增 <500／>5,000 的遊戲占比」：**查不到**確切數字。能確定的界線：2026-02 問卷中位數 806，所以過半填答者落在 Bronze（<1,000）；第 70 百分位 1,839、第 95 百分位 13,461，所以新增超過 5,000 的填答者介於 5% 與 30% 之間（【推論】，由上表推得）。問卷填答者偏向較積極的開發者，全體應更低。

### 推論
- 【推論】一次性參加的規則加上「進場基數決定收穫」，表示應該把 Next Fest 放在上市前最後一場，並在進場前盡量累積願望清單。這也是 Zukowski 多年來的建議【記憶，未查證】。
- 【推論】2027 年上市的話，可用的只有 2027-06（06-14 至 06-21）與尚未公布的 2027-10。若 6 月前願望清單低於 1,000，2026 年的資料顯示收穫多半只有數百。
- 【推論】Valve 正在改 Next Fest 的陳列與流程，2026 年的基準不一定適用於 2027-06。2027 年初 Valve 的更新是本專案必看的一則公告。
- 【推論】Valve 承認審核變慢，demo 與商店頁送審應比過去預留更多時間。

### 缺口
- 2027-06 場的正式報名截止日、資格是否新增條件（例如願望清單下限）：查不到，等 Valve 2027 年初更新。
- Next Fest 排序方式在 2025–2026 的具體改動：查不到。
- 開發者 Q&A（原訂 2026-12-08）是延期還是取消，報導不一。https://maketecheasier.com/valve-cancels-february-next-fest/

---

## 5. 主題節慶與第三方／亞洲活動

### 重點
- Valve 在 2026 年辦了 Tower Defense Fest（3 月）與首屆官方 Bullet Fest（6 月，明確涵蓋 survivors-like）。
- **2027 上半年公布的主題節慶裡，沒有一個適合 bullet heaven 或 tower defense**。下半年尚未公布。
- 第三方與亞洲活動本次完全沒查證。

### 有來源的發現

**A. Valve 官方行事曆**

| 活動 | 日期 | 標籤 | 來源 |
|---|---|---|---|
| Tower Defense Fest | 2026-03-09 至 03-16 | 【官方】（搜尋摘要） | https://steamcommunity.com/groups/steamworks/announcements/detail/532102384016426892 |
| Bullet Fest（首屆官方） | 2026-06-08 至 06-15 | 【媒體】轉述官方（搜尋摘要） | https://www.gamingonlinux.com/2026/01/valve-reveal-all-the-steam-events-scheduled-for-2026/ ；https://rogueliker.com/bullet-heaven-fest-steam-tags/ |
| Summer Sale 2026 | 2026-06-25 至 07-09 | 【媒體】（搜尋摘要） | https://www.gamingonlinux.com/2026/01/valve-reveal-all-the-steam-events-scheduled-for-2026/ |
| Programming Fest／Party-Based RPG Fest | 2026-09-10 至 09-14／2026-09-14 至 09-21 | 【官方】（搜尋摘要） | https://steamcommunity.com/groups/steamworks/announcements/detail/493837645658461608 |
| 2027 上半年主題節慶 | Desktop Companion Fest 01-14 至 01-18；Shop Keeper Fest 01-25 至 02-01；Sheep Fest 02-04 至 02-08；Couch Co-Op Fest 02-08 至 02-15；Rhythm Fest 03-08 至 03-15；Dinos vs. Robots Fest 03-29 至 04-05；Racing Fest 04-12 至 04-19；Witch Fest 04-22 至 04-26；Fighting Fest 04-26 至 05-03；Real-Time Strategy Fest 05-10 至 05-17；Mountaineering Fest 05-31 至 06-03 | 【官方】（搜尋摘要；清單可能不完整） | https://steamcommunity.com/groups/steamworks/announcements/detail/668369251018480125 ；https://www.notebookcheck.net/Valve-announces-Steam-Sales-and-Festivals-for-first-half-of-2027.1344181.0.html |
| Spring Sale 2027 | 2027-03-18 至 03-25 | 【官方】（搜尋摘要） | https://steamcommunity.com/groups/steamworks/announcements/detail/668369251018480125 |
| Summer Sale 2027 | 2027-06-24 至 07-08 | 【官方】（搜尋摘要） | https://steamcommunity.com/groups/steamworks/announcements/detail/668369251018480125 |
| 2027 下半年 | 尚未公布 | 【媒體】（搜尋摘要） | https://fullcleared.com/news/steams-2027-spring-and-summer-sale-dates-are-locked-in/ |

**B. Bullet Fest 的範圍與資格（2026 年版）**

- 【媒體】轉述官方：涵蓋「從經典 Bullet Hell 到現代 Survivor-like」（搜尋摘要）。https://rogueliker.com/bullet-heaven-fest-steam-tags/
- 【媒體】轉述官方：bullet hell 指要閃躲大量子彈，通常是 2D 或俯視；reverse bullet hell、bullet heaven、survivor-like 指玩家是子彈來源、用投射物掃蕩成群敵人。一般射擊遊戲不符資格；平台動作與 Metroidvania 通常不符，除非畫面上大量子彈是玩法的一部分；多數第一人稱遊戲不適合（2026；搜尋摘要）。https://rogueliker.com/bullet-heaven-fest-steam-tags/
- 【媒體】報名時 Steam 要開發者選擇自己是 bullet hell 還是 bullet heaven（2026；搜尋摘要）。https://screenrant.com/steam-category-update-bullet-heaven-hell/
- 【媒體】一篇新聞稿標題為「Steam Launches a New Festival Following a Community-Led Push」；只看到標題，它出現在 Bullet Fest 的搜尋結果中，我推測指的是 Bullet Fest（2026；搜尋摘要）。https://www.gamespress.com/Steam-Launches-a-New-Festival-Following-a-Community-Led-Push
- 【記憶，未查證】在官方 Bullet Fest 之前，類型開發者自辦過「Bullet Heaven Festival」（約 2023 年底起），並推動 Steam 增設 bullet heaven 分類。主辦者、2025–2026 是否續辦、報名條件：查不到。
- 一個第三方行事曆把 Bullet Fest 寫成「Bullet Heaven Fest」，名稱以 Steamworks 公告為準。https://www.gamer.org/all-2026-steam-fest-dates-you-should-watch-out-for/

**C. 第三方與亞洲活動（全部【記憶，未查證】，日期、費用、報名條件一律查不到）**

- 歐美線上活動（通常附 Steam 活動頁）：Wholesome Direct、Tiny Teams（Yogscast Games）、Indie Assemble、各類 Godot 作品展示。是否收 survivors-like、2027 年是否舉辦：查不到。
- 亞洲：Taipei Game Show 的 Indie House 與 Indie Game Award（約每年 1 月底至 2 月初）、G-EIGHT（台北，約 12 月）、BitSummit（京都，約 7 月）、INDIE Live Expo（日本線上節目）、WePlay（上海，約 11 月）、Tokyo Game Show 的 Selected Indie 80。
- Steam 上的台灣區域特賣：查不到。

### 推論
- 【推論】Tower Defense Fest 與 Bullet Fest 都不在 2027 上半年清單裡。若它們每年或每一年半辦一次，最早可能出現在 2027 下半年或 2028 年，但這完全沒有官方依據。上市日不應為了等某個主題節慶而延後。
- 【推論】Bullet Fest 的資格定義明確收 survivor-like。混 tower defense 的作品只要「玩家是子彈來源、掃蕩成群敵人」這個核心成立，應可兩種節慶都報。

### 缺口
- 主題節慶帶來多少願望清單或銷量的基準：查不到。
- 主題節慶的報名期限、是否收未發行遊戲的現行規則：查不到（入口：https://partner.steamgames.com/doc/marketing/upcoming_events）。
- 2026 下半年完整主題節慶清單、2027 下半年清單：查不到。

---

## 6. 實況主／YouTuber

### 重點
本節沒有任何 2025–2026 來源。以下全部是記憶，頻道規模只給量級。

### 有來源的發現
- 【記憶，未查證】常做 survivors-like／roguelite demo 的英語頻道（規模為 2024–2025 印象）：SplatterCatGaming（近百萬訂閱級，獨立遊戲試玩）、Wanderbots、Retromation、Olexa、DexTag（大量 bullet heaven 內容）、Idle Cub、Sifd、Aliensrock、Northernlion、ImCade、DangerouslyFunny。Tower defense 向：Real Civil Engineer。出處查不到。
- 【記憶，未查證】Vampire Survivors 的爆紅起點常被歸因於 2022-01 的 YouTuber 影片與之後的實況擴散。出處查不到。
- 【記憶，未查證】【論壇/自述】開發者自述中，一支數十萬訂閱級獨立遊戲頻道的影片常帶來「數百到數千」願望清單，變異極大。沒有 2025–2026 的系統性基準。
- 【記憶，未查證】金鑰發放平台有 Keymailer、Lurkit；Woovit 是否仍營運我不確定。現況與費用：查不到。

### 推論
- 【推論】對零預算團隊，創作者外聯的唯一成本是時間。免費公開 demo 讓創作者不必索取金鑰，這是 demo 早於 Next Fest 上線的主要理由之一。
- 【推論】台灣團隊可自行處理繁中與簡中，接觸 Bilibili 與華語實況主的語言成本低於歐美團隊。這個優勢是否能換成願望清單，沒有資料。

### 缺口
- 2025–2026 實際在做這個類型的頻道名單與規模：查不到。
- 中型 YouTuber 影片的願望清單產出基準：查不到。
- Bilibili、日本、韓國創作者對這個類型的實際貢獻：查不到。
- 冷郵件最佳做法的資料佐證：查不到。

---

## 7. 短影音（TikTok／YouTube Shorts／Reels／抖音／Bilibili）

### 有來源的發現
- 2025–2026 年短影音轉 Steam 願望清單的資料、成功與失敗案例：**全部查不到**（搜尋額度用盡前沒排到這個主題）。
- 【記憶，未查證】Megabonk 的開發者 vedinad 在上市前已有影片受眾。受眾規模與對銷量的貢獻：查不到。
- 【記憶，未查證】Zukowski 過去的立場是：短影音對「一眼看得出賣點」的遊戲有效，對多數遊戲則是觀看數高而願望清單少。出處查不到，最後印象早於 2025。

### 推論
- 【推論】每週 15–20 人時的團隊，短影音的機會成本很高。在沒有資料前，合理做法是把開發中自然產生的畫面剪成少量短片測試，看商店頁的 UTM 流量有沒有反應，沒有就停。

### 缺口
- 見上，整節都是缺口。

---

## 8. Reddit、X、Bluesky、Discord、Imgur、itch.io／網頁版 demo

### 有來源的發現
- 2025–2026 年各社群平台對願望清單貢獻的資料：**查不到**。
- 【記憶，未查證】Vampire Survivors（itch.io 免費網頁版，2021-03）、20 Minutes Till Dawn、Brotato 都先有免費版本再上 Steam。它們在漏斗中的實際占比：查不到。
- 【記憶，未查證】Steam 的 UTM 追蹤只計入已登入瀏覽器的訪客，會低估站外來源。https://partner.steamgames.com/doc/marketing/utm_analytics

### 推論
- 【推論】Godot 4 可輸出 Web 版，放 itch.io 的邊際成本低。它的價值主要是早期取得遊玩回饋與留存觀察，而不是願望清單數；這點有先例但沒有量化證據。

### 缺口
- CrazyGames、Newgrounds 等網頁平台導流到 Steam 的資料：查不到。
- Reddit 自然貼文在 2025–2026 的效果：查不到。

---

## 9. 付費廣告

### 有來源的發現
- 2024–2026 年各平台「每張願望清單成本」的基準：**查不到**。
- 【記憶，未查證】【論壇/自述】過去的開發者自述與 Zukowski 的說法中，Reddit 廣告是願望清單成本最低的平台，常見約 US$0.5–2 一張；Meta 較貴；TikTok 與 X 普遍不佳。這是 2023–2024 的印象，誤差大，出處查不到。

### 推論（以 §1 有來源的數字試算）
- 【推論】假設定價 US$6.99，開發者每套實收約為標價的一半（扣 Steam 抽成、稅、退款、區域定價與折扣；這個「一半」是我的假設）。套用 HTMAG 2023–2025 的中位數：
  - 首月：0.22 套 × 約 US$3.5 ≈ 每張願望清單 US$0.77。
  - 一年：0.7 套 × 約 US$3.5，再打八折反映後續折扣 ≈ 每張 US$2.0。
- 【推論】所以廣告成本要低於約 US$0.8 一張才能在首月回本，低於約 US$2 才能在一年內回本，而且前提是廣告帶來的願望清單和自然流量一樣會買。
- 【推論】US$300 即使全投、每張 US$1，也只有約 300 張，離任何能見度門檻都很遠。在這個預算下，付費廣告不能當成成長手段。唯一值得做的是 US$50–100 的小測試，用來量商店頁的造訪→願望清單轉換是否正常。

### 缺口
- 見上。HTMAG 與 GameDiscoverCo 的付費廣告文章本次沒有查到。

---

## 10. 發行商與台灣補助

### 有來源的發現
- 2025–2026 年獨立發行合約條款、各發行商現況、簽約前要求的願望清單或 demo 數據、發行商是否改善小型低價遊戲成績的證據：**全部查不到**。
- 【記憶，未查證】Raw Fury 曾公開自家發行合約範本與相關文件。https://rawfury.com/developer-resources/
- 【記憶，未查證】常見條款：發行商先回收投入成本，之後分潤多在發行商 30–50% 之間；純行銷型合作比例較低。最後印象早於 2025，出處查不到。
- 【記憶，未查證】與這個類型有關的發行商：Ghost Ship Publishing（Deep Rock Galactic: Survivor）、Erabit（20 Minutes Till Dawn、Brotato 的行動版）、2 Left Thumbs（多款小型 bullet heaven）、poncle presents（Vampire Survivors 團隊的發行品牌）、Devolver（Ball x Pit）、Raw Fury（Monsters are Coming! Rock & Road）。各家 2026 年是否仍在簽新作：查不到。
- 【記憶，未查證】Neon Doctrine 是台灣相關的發行商，過去有開發者公開指控延遲付款；現況查不到，接洽前務必查證。
- Gamirror、IndieArk、Gamersky Games、Spiral Up Games、Hooded Horse、tinyBuild、Yogscast Games 與這個類型的關聯及現況：查不到。
- 台灣補助：依要求只列已查證者，而本次**沒有任何一項查證成功**。待查線索【記憶，未查證】：文化部、文策院（TAICCA）、數位發展部數位產業署的遊戲相關計畫；Taipei Game Show 的 Indie Game Award；巴哈姆特 ACG 創作大賽。主管機關、金額、資格、2027 年是否開放：查不到。

### 推論
- 【推論】發行商通常在看到願望清單或 demo 數據後才談。本專案在 demo 上線並有數據之前，找歐美發行商的成功率低，時間應該先花在 demo。
- 【推論】對 US$5–10、營收預期落在 HTMAG Bronze 級（US$0–10,000）的遊戲，分走 30–50% 的發行合約只有在發行商帶來的增量明顯超過分潤時才划算。較可能有價值的是只處理中國大陸或日本市場的區域合作，但這需要查證實際條件。

### 缺口
- 見上，整節都是缺口。

---

## 11. 上市機制

### 有來源的發現
- 【媒體】Personal Calendar 需要明確發售日期，且顯示未來兩週（首頁）或八週視窗（專頁）內的遊戲（2026-10；搜尋摘要）。https://www.neowin.net/news/valve-launches-steam-personal-calendar-for-enhanced-game-recommendations/
- 【第三方估計】HTMAG 2026-08 的三篇〈The Week of the Golden Age〉記錄了 2026-07 底上市的三款小團隊遊戲（搜尋摘要；數字為該站報導，未獨立驗證）：
  - Sir, We Have an Orc Problem：兩人、開發四個多月、**incremental 加 tower defense**；上市時 150,000 願望清單；首 24 小時 US$361,657。
  - Bills Must Be Paid：兩人、約七個月；首 24 小時 US$163,842；首 20 天 330,000 套。
  - How Many Dudes?：七人、約一年；自 2026-07-30 上市後 242,000 套。
  - 來源：https://howtomarketagame.com/2026/08/18/the-week-of-the-golden-age/ ；https://howtomarketagame.com/2026/08/20/part-2-the-week-of-the-golden-age/ ；https://howtomarketagame.com/2026/08/21/part-3-the-week-of-the-golden-age-how-many-dudes/
- 【記憶，未查證】使用者評論滿 10 則才會顯示評論分數；用金鑰啟用的評論不計入分數。最後確認早於 2025。https://partner.steamgames.com/doc/store/reviews
- 【記憶，未查證】Steam 在遊戲上市時、以及折扣達 20% 以上時，寄信通知已加願望清單的玩家。最後確認早於 2025。https://partner.steamgames.com/doc/marketing/wishlist
- 【記憶，未查證】兩次折扣之間有 30 天冷卻期（2023 年起）；上市折扣不受此限但結束後同樣要等。常見上市折扣為 10–15%。最後確認早於 2025。https://partner.steamgames.com/doc/marketing/discounts
- 【記憶，未查證】每款遊戲有數次 Update Visibility Round，可在重大更新時使用。次數與曝光量上限我不確定。https://partner.steamgames.com/doc/marketing/visibility/update_rounds
- 【記憶，未查證】Zukowski 主張「Early Access 上市就是真正的上市」，1.0 的能見度通常小於 Early Access 首發，除非 Early Access 期間已成功。出處查不到，最後印象早於 2025。https://partner.steamgames.com/doc/store/earlyaccess

### 推論
- 【推論】Sir, We Have an Orc Problem 顯示 2026 年中 incremental 加 tower defense 的小品有市場，但它是 HTMAG 挑出來的當月暢銷案例，不能代表一般結果。
- 【推論】上市日應避開季節特賣：2027-03-18 至 03-25、2027-06-24 至 07-08（§5），以及尚未公布的秋冬特賣。

### 缺口
- 首日或首週營收與演算法能見度的關係、New & Trending 門檻：查不到。
- 10 則評論是否觸發額外能見度：查不到 2025–2026 的資料。
- Daily Deal、Weeklong Deal 的資格門檻：查不到。
- Early Access 轉 1.0 的能見度資料：查不到。

---

## 12. 現實漏斗：沒沒無聞的兩人團隊、行銷支出約 US$0–300（【推論】）

以下全部是我的推論，依據是 §1 與 §4 有來源的基準。沒有任何來源直接給出這種團隊的百分位。

| 階段 | 估計新增願望清單 | 依據 |
|---|---|---|
| Coming Soon 頁上線前兩週 | 約 30–400 | HTMAG Bronze 到 Silver 的四分位範圍（2021 年研究） |
| 之後的自然累積（約 40 週） | 約 200–1,200 | 假設每週 5–30；**每週速度基準沒查到，這是假設** |
| Demo 上線加創作者外聯 | 0 到約 2,000 | 沒有基準；結果取決於有沒有頻道願意做 |
| Next Fest | 約 100–1,000 | 進場 <1k 的典型收穫 322（2026-06）；「真實中位數」約 200；2026-10 更低 |
| 主題或第三方節慶 | 0 到約 1,000 | 沒有基準；2027 上半年沒有合適的官方節慶 |

| 上市時願望清單 | 估計值 |
|---|---|
| 第 25 百分位 | 約 400–800 |
| 第 50 百分位 | 約 1,000–2,500 |
| 第 75 百分位 | 約 3,000–6,000 |
| 第 90 百分位 | 約 8,000–15,000 |

- 換算銷量（HTMAG 2023–2025 中位數 0.22 套／張首月、0.7 套／張一年）：1,500 張 → 首月約 330 套、一年約 1,050 套。以 US$6.99、實收約一半計，首月約 US$1,150，一年約 US$3,000–3,700。這落在 HTMAG 的 Bronze 級（總營收 US$0–10,000）。
- 這個換算的弱點：HTMAG 樣本是讀者問卷；GameDiscoverCo 的轉換資料只含 >25,000 願望清單的遊戲；小遊戲的轉換率可能不同。
- 中位情境下收入只能大致打平 US$620–930 的預算，不足以支付人力。要脫離這個區間，靠的是 demo 是否被創作者與玩家自發傳播，而不是任何付費手段。

---

## 13. 時間軸／檢查清單模板（【推論】）

以相對時間 T（上市日）排列。所有時點都是推論；括號內是依據。

| 時點 | 要做的事 |
|---|---|
| T-18 至 T-12 個月 | 原型驗證；把可玩版本放 itch.io（Godot Web 輸出）收集回饋。決定一句話賣點。不花錢。 |
| T-12 至 T-10 個月 | 付 Steam Direct 費用並完成上線流程，預留比過去更長的等待（Valve 2026-11 承認註冊與審核變慢）。決定膠囊圖自製或外包。Coming Soon 頁上線，放 gameplay 預告片與截圖。記錄前兩週願望清單，對照 Bronze 23–68／Silver 79–441。 |
| T-10 至 T-7 個月 | 小規模測試後，Steam demo 公開上線，當成獨立的宣傳節點。寄信給做這個類型的創作者，附 demo 連結。追蹤 demo 遊玩時間與願望清單轉換。 |
| T-7 至 T-4 個月 | 依數據改 demo。準備繁中、簡中、英文。留意 Valve 行事曆有無新公布的合適主題節慶。若想談區域發行，這時才有數據可談。 |
| T-4 至 T-2 個月 | 參加上市前最後一場 Next Fest（一款只能一次）。在報名截止前報名；demo 至少提前 10 天公開以進 Press Preview。進場前盡量把願望清單推過 1,000。 |
| T-2 個月至 T-0 | 在商店頁設定**明確發售日期**（Personal Calendar 的條件）。避開季節特賣。上市前約兩週把金鑰或完整版寄給創作者。設定上市折扣。 |
| T-0 至 T+1 個月 | 盡快取得 10 則評論。快速修補。第一次重大更新搭配 Update Visibility Round。 |
| T+1 個月之後 | 冷卻期滿後參加第一次特賣；報名之後出現的主題節慶（Bullet Fest、Tower Defense Fest 若再辦）。 |

**對應到實際日曆的兩個方案（【推論】）**

| | 方案 A：2027-06 Next Fest | 方案 B：2027-10 Next Fest（尚未公布） |
|---|---|---|
| 商店頁上線 | 2027-01 至 02 | 2027-03 前後 |
| Demo 公開 | 2027-03 至 04 | 2027-06 至 07 |
| Next Fest | 2027-06-14 至 06-21；報名截止據稱 2027-04-25（單一來源） | 日期查不到 |
| 上市 | 2027-08 至 10（避開 06-24 至 07-08 夏季特賣） | 2027-11 至 2028 年初 |
| 風險 | 進場願望清單可能不到 1,000；每週 15–20 人時要在 4 個月內做出可公開的 demo | 依賴尚未公布的場次；上市可能落到 2028 年 |

---

## 14. 矛盾與不確定

1. **Popular Upcoming 門檻**：舊說 7,000（多數 2026 年指南仍沿用，https://presskit.gg/field-guides/how-to-build-steam-wishlist ）；Zukowski 2026-06 抽樣中位數 13,270（https://www.trapster.gg/blog/steam-popular-upcoming ）；另有單一二手來源說約 100,000（https://gleam.io/blog/steam-wishlist-strategies/ ，搜尋摘要未明確指出是哪一篇）。Valve 沒公布。抽樣是在 Valve 改版之前還是之後也不清楚。
2. **願望清單是否貶值**：HTMAG 2026-10 說每張的首月銷量減半（https://howtomarketagame.com/2026/10/13/wishlist-inflation-is-real-but-they-are-still-important/ ）；GameDiscoverCo 2025-10 用另一份資料說沒有下降（https://www.salientpr.com/blog/steam-wishlists-bank-the-total-time-the-launch ）。兩者樣本不同，尚無定論。
3. **「上市時願望清單」分級有三組互不相容的數字**（§1-A）：<6,000／6,000／30,000／150,000；5,000／8,000／50,000／90,000；以及 presskit.gg 的 30,000–50,000 與 100,000+。哪一組是 HTMAG 現行版本，未在原站確認。
4. **HTMAG benchmarks 頁的日期**：搜尋摘要說「頁面開張兩週願望清單」標示 2026-09 研究，但數字與 2021-12 版完全相同。
5. **Next Fest 的預測因子**：2026-02 是進場基數（r 0.825）；2026-06 說動能略勝基數（0.61 對 0.47）；2026-10 說活動前成長百分比與結果略呈負相關（−0.13）；Zukowski 另說「動能沒有變得更重要」。指標定義各不相同，不能直接比。
6. **Next Fest 中位收穫**：問卷中位數 806（2026-02）；「真實中位數」約 200（2026-06 估計）；約 125（2026-10，無出處）。問卷樣本偏向積極的開發者。
7. **GameDiscoverCo 2026-10 的數字自相矛盾**：「前 10% 遊戲 +63 追蹤者，約 1,500 願望清單」。同一批摘要裡另一個數字是 13 追蹤者約 125 願望清單，即每個追蹤者約 9.6 張；照這個比例，1,500 張應對應約 156 個追蹤者。可能是摘要轉述錯誤，須開原文。https://tech-insider.org/steam-next-fest-june-2026/
8. **Demo 玩家轉願望清單的比例**：19.3%、約 20%、24.5%，對上 5–10%（§3）。
9. **參加數**：2026-10 為 6,942（HTMAG）或 7,300 以上（GameDiscoverCo）；2026-06 為 4,244 或約 4,400。
10. **2027-02 Next Fest**：較舊的指南仍列為舉行；rocketbrush 同一頁的表格寫取消、FAQ 卻寫舉行（https://rocketbrush.com/blog/steam-next-fest ）。多家媒體一致報導 2026-11-30 已取消，以此為準。
11. **AI 生成遊戲的影響**：HTMAG 2026-07 的結論是 6 月場只傷到進場 <1,000 的遊戲；但 10 月場後的批評與 Valve 取消 2 月場顯示問題在擴大。
12. **2026-10 場的期限**：第三方說 08-31 報名截止、09-21 demo、10-05 全部項目；官方頁說 09-28 所有必要項目送審。可能是不同里程碑。
13. **名稱**：Bullet Fest 對「Bullet Heaven Fest」；「Dinos vs. Robots Fest」對「Robots Fest」；「Sheep Fest」對「Sheep Rest」。以 Steamworks 公告為準。
14. **2027 上半年節慶清單可能不完整**：來自搜尋摘要對 Steamworks 公告的轉述，我沒看到原文。

**與常見建議相反的證據（有來源者）**
- 願望清單換到的銷量可能只剩過去一半（第 2 點）。
- 進場願望清單低於 1,000 的遊戲，Next Fest 的幫助有限，而且 2026 年越來越差（§4-B）。
- 大多數玩 demo 的人不會加願望清單（§3）。
- Popular Upcoming 對小遊戲已基本不可及（第 1 點）。
- 2026-11 的新作有 83% 同時在線從未超過 10 人（只看到標題，§1-D）。

---

## 15. 查不到的項目

**原因多數是搜尋額度用盡，不是資料不存在。**

- 願望清單：每週速度分級數字；New & Trending 門檻；US$5–10 級距的轉換率；願望清單通知信與 launch visibility round 在 2025–2026 的變動；新版商店選單的官方公告。
- 商店頁：曝光→造訪→願望清單基準；2026 年膠囊圖畫師報價；現行膠囊圖規則與尺寸；是否有 Bullet Heaven 標籤；混種遊戲的標籤策略。
- Demo：獨立頁與 demo 評論的現況；Trending Free 等榜單的現行機制；中位遊玩時間基準；上市後是否保留 demo；survivors-like 的 demo 數據。
- Next Fest：2027-06 的正式報名截止與新規則；2027-10 的日期；排序方式的改動；新增 <500／>5,000 的確切占比。
- 節慶：2026 下半年與 2027 下半年的主題節慶清單；節慶的收穫基準；Bullet Heaven Festival（開發者自辦）的現況；所有第三方與亞洲活動的日期、費用、條件；Steam 台灣區域特賣。
- 實況主、短影音、Reddit／社群、itch／網頁版、付費廣告、發行商、台灣補助：整個主題。
- 上市機制：首週營收與能見度的關係；10 則評論的能見度效果；上市折扣規則；Update Visibility Round 細節；Daily Deal／Weeklong Deal 門檻；Early Access 轉 1.0 的能見度。

**建議補查的查詢（額度恢復後）**

1. `howtomarketagame "Should you keep your demo up post launch"`
2. `Steamworks demos documentation separate store page demo reviews 2026`
3. `Steam demo median playtime benchmark Next Fest`
4. `Megabonk demo wishlists marketing vedinad`
5. `howtomarketagame Reddit ads cost per wishlist 2025 2026`
6. `GameDiscoverCo TikTok shorts wishlists conversion 2025 2026`
7. `howtomarketagame weekly wishlists benchmark bronze silver gold diamond numbers`
8. `Steam Daily Deal eligibility threshold Steamworks 2026`
9. `Steam capsule artist cost 2026` 與 `Steamworks store graphical asset rules 2026`
10. `indie publisher deal terms revenue share recoup 2025 2026`
11. `文化部 遊戲 補助 2026 獨立遊戲`、`Taipei Game Show 2027 Indie House 報名`
12. `Bullet Heaven Festival 2026 Steam organizers`
13. `YouTubers covering survivors-like demos 2026`
14. `Steam Next Fest June 2027 registration changes Valve update`（2027 年初再查）

也可直接允許 `howtomarketagame.com`、`steamcommunity.com`、`partner.steamgames.com` 三個網域後開原文，其中 https://howtomarketagame.com/benchmarks/ 一頁就能補上多數基準。

---

## 16. 對本專案的含意（推論）

1. **把 Next Fest 的決定延到 2027 年初再做。** 2 月場已取消，6 月場的規則正在改，10 月場還沒公布。Valve 的下一則 Next Fest 公告會直接決定方案 A 或 B。在那之前只需要確保 demo 的開發不依賴某個特定場次。
2. **Demo 是整個計畫的核心，而且要早於 Next Fest 公開。** 有來源的資料說進場基數決定 Next Fest 收穫，進場低於 1,000 的遊戲在 2026 年被淹沒。能在進場前累積願望清單的零成本手段，只有公開 demo 加創作者外聯。
3. **不要以 Popular Upcoming 為目標。** 把「設定明確發售日期」當成必做事項以取得 Personal Calendar 資格，其餘不必為榜單調整計畫。
4. **付費廣告基本排除。** 依 §9 的試算，US$300 買不到有意義的量，首月也難回本。最多保留 US$50–100 做一次商店頁診斷測試。
5. **預算優先順序（共約 US$620–930）**：Steam Direct 費用是固定支出；膠囊圖是商店頁轉換的第一關，值得列為最大的一筆或投入最多自製時間；其餘留給音效與必要素材。本地化的繁中與簡中自己做。這個排序沒有 2026 年報價資料支持，膠囊圖行情必須先補查。
6. **財務預期要保守。** 中位情境是上市時約 1,000–2,500 張願望清單、一年淨收入數千美元（§12）。這個專案在中位情境下只能回收現金支出。若目標是收入，決定成敗的是 demo 能否引發自發傳播，這一點要在 itch.io 與 Steam demo 階段用留存與遊玩時間儘早驗證，驗證不過就改設計而不是加行銷。
7. **Tower defense 混種有一個新的正面訊號，也只有一個。** Sir, We Have an Orc Problem（incremental 加 tower defense，兩人四個月，2026-07）是挑選過的成功案例。它說明這個方向在 2026 年中有玩家，並不說明成功機率。
8. **上線流程要預留時間。** Valve 承認 Steam Direct 註冊與審核都在排隊，並預告流程會改。越早完成 Steam Direct 註冊越好，而且這一步只花 US$100。
9. **發行商與補助先不投入時間。** 兩者都要等 demo 有數據、且補查到 2026–2027 的實際條件之後再評估。
10. **本份筆記的行銷戰術段落（§6–§10）不足以支持決策。** 這些段落在寫進參考報告前需要補查，否則應明確標示為未查證。
