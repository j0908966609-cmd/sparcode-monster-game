# 09 定價、折扣、DLC、EA→1.0、淨收入、損益兩平、在地化、外包（Steam premium PC；台灣開發者；資料基準日 2026-12-08）

## 0. 決策摘要（給報告撰寫者）

> 基準日 2026-12-08。第二輪補查成功 20 次 WebSearch（第 21–25 次被共用額度擋下），全部只看過搜尋摘要（「（搜尋摘要）」）、未開原頁。稅務僅供資訊，**非專業意見**，標「需會計師」者務必確認。詳細出處見第 1–3 節與第 11 節。

### (a) 關鍵發現
1. 【官方/媒體，2026-11】《美台加速雙重課稅減免法》(H.R.33)：眾院 2025-01-15 以 423:1 通過，送參院財委會；美國商會 2026-11-17 仍在呼籲參院年內通過，**截至最新來源（2026-11）未立法、未生效**，故無可引用的新扣繳率。[USChamber](https://www.uschamber.com/taxes/u-s-chamber-others-urge-senate-passage-of-u-s-taiwan-double-tax-relief)、[FAPA](https://fapa.org/2026-0623-taiwan-urges-u-s-passage-of-double-tax-relief-legislation-senate-committee-advances-blue-skies-for-taiwan-act/)、[財政部](https://www.mof.gov.tw/eng/singlehtml/f48d641f159a4866b1d31c0916fbcc71?cntId=7a7ba994862b4a92af5f515827f4d420)
2. 【媒體，2026-06】台灣國發會官員稱參院通過「應該不是問題」，差最後一步送總統簽名；2026-06 之後進展查不到。[工商時報](https://www.ctee.com.tw/news/20260617700108-430104)
3. 【官方】Steamworks Tax FAQ：美國來源收益預扣 0%–30%，依稅務訪談結果；要用租稅協定優惠須填 W-8BEN 並提供外國或美國 TIN；後台可看實際扣繳率。無台灣專屬條文。[Steamworks](https://partner.steamgames.com/doc/finance/taxfaq)
4. 【推論】台美目前無生效的所得稅協定（法案未過）→ 預設按 30% 扣繳美國來源分潤；需會計師與 Steam 後台確認。台灣開發者第一手報告：查不到；PTT 討論互相矛盾、不可靠（有人提「改填中國適用 10%」，不應仿效）。[PTT](https://www.ptt.cc/bbs/Foreign_Inv/M.1743827649.A.FE2.html)
5. 【官方/媒體】台灣個人海外所得：全戶全年 ≥NT$100 萬才計入基本所得額；基本所得額免稅額 NT$750 萬（2024、2025 年度相同）。Steam 分潤算海外所得或營利所得：查不到（需會計師）。[財政部 eTax](https://www.etax.nat.gov.tw/etwmain/tax-info/understanding/tax-saving-manual/national/individual-income-tax/6xKrvGR)、[UDN](https://udn.com/news/story/7243/9367169)
6. 【第三方】KPMG 稅務通報：境內創作者對境外平台提供勞務、觀眾在境外者可適用營業稅零稅率（按境外觀眾比例）；**未涵蓋 Steam 遊戲銷售**，僅能類比（需會計師）。[KPMG](https://assets.kpmg.com/content/dam/kpmg/tw/pdf/2025/09/e-tax-alert-issue-206.pdf)
7. 【官方】Steam Direct 費 US$100，非退款但產品調整後毛營收達 US$1,000 後退還；付款於次月 30 日前、以 EFT、前月銷售超過 US$100 才付，未達則滾入下月。[appfee](https://partner.steamgames.com/doc/gettingstarted/appfee)、[付款 FAQ](https://partner.steamgames.com/doc/finance/payments_salesreporting/faq)
8. 【第三方估計，2024 調查，單位數非金額】GameDiscoverCo 開發者調查：退款率平均 10.8%、中位 9.5%；直上 1.0 中位 8%、EA 中位 12.4%；售價 <US$5 為 8%、≥US$30 為 11.9%。[GameDiscoverCo](https://newsletter.gamediscover.co/p/steam-refunds-how-many-should-you)
9. 【媒體，2026-07】極短遊戲個案退款率約 21%（開發者 Zoroarts），業界常態被視為 <10%；Summer of '58 自述 10.7%（單位）。短局遊戲風險屬個案，非統計。[Game*Spark](https://www.gamespark.jp/article/2026/07/07/168917.html)、[GamesRadar](https://gamesradar.com/games/dev-tells-valve-to-fix-steams-exploitable-2-hour-refund-policy-as-over-55-000-players-refund-his-short-game-and-even-brag-about-it-in-reviews)
10. 【官方描述＋第三方】Valve 先扣稅、退款、拒付再抽成；常見說法開發者拿毛額約 55%–60%（不含美國預扣、區域降價）；某例以退款 9%、稅後 82.5% 再抽 30% 得 57.75%，屬作者假設。[GameDiscoverCo](https://newsletter.gamediscover.co/p/game-refunds-and-the-hidden-costs)、[Fungies](https://fungies.io/steam-revenue-share-explained/)
11. 【第三方估計】熱門 Steam 遊戲擁有者國別中位：美國 20.8%、中國 8.4%；≥10 萬玩家者美 21.5%、中 11.5%；中國被低估（香港 IP）。非營收佔比、非倖存者類專屬。[Game World Observer](https://gameworldobserver.com/2024/08/07/steam-top-countries-us-china-russia-hit-games)、[GameDiscoverCo](https://gamedevreports.substack.com/p/gamediscoverco-in-which-countries)
12. 【推論】重算瀑布（見下表）：每 US$1 毛營收入帳 US$0.49／0.54／0.58（低／基準／高，扣美國預扣、未扣台灣所得稅）；若預扣降到 10%：0.52／0.56／0.60。
13. 【媒體/第三方，第 1 節】倖存者類價格：2021–23 的 2D 小作 US$2.99–6.99 起步；2024–26 熱門作 US$9.99–14.99 但多為 3D／合作／發行商；2026-09/10 新作付費中位 US$8.99。無名團隊定 ≥US$10 的成敗數據：查不到。
14. 【官方，2026-03】Valve 新區域定價工具（35 幣別＋4 區域群組，三種換算法，不自動改價）；US$4.99 在中國約 ¥22（62%）、台灣 NT$102–117（63–73%）。[PCGamesN](https://www.pcgamesn.com/steam/regional-pricing-tools-2026)
15. 【官方/第三方，2026】折扣 10%–95%、上市折扣 ≤40%、折扣後 30 天冷卻、漲價後 30 天不能打折、上市／漲價冷卻中不能參加季節特賣。[Steamworks](https://partner.steamgames.com/doc/marketing/discounts)
16. 【第三方，2026】EA→1.0：僅約 20–21% 的 EA 畢業遊戲在 1.0 賺得比 EA 首發多；1.0 當月營收中位數約為 EA 首發月的 40%；仍有第二次願望清單通知與重新定價機會。二手轉述，未開原文。[GamesMarket](https://www.gamesmarket.global/the-1-0-illusion-why-relying-on-a-post-early-access-revenue-spike-is-a-losing-bet/)、[SteamPageAnalyzer](https://www.steampageanalyzer.com/blog/steam-early-access-graduation)、[GameDiscoverCo](https://newsletter.gamediscover.co/p/your-early-access-launch-it-kinda)
17. 【第三方估計，2023-07～2025-07 樣本】首年營收約為首週的 2.46 倍（2021 調查為 3.05 倍）；首年末為首月 1.67 倍、第二年末 2 倍 → 長尾弱、首週約佔首年 40%，折扣是主因。[GameDiscoverCo](https://gamedevreports.substack.com/p/gamediscoverco-games-long-tail-revenue)
18. 【媒體，2026-09/10】Steam 語言調查（單月波動大）：2026-09 英文 34.20%、簡中 31.39%、俄文 9.05%（俄媒轉述）；2026-10 英文 39.04%、簡中下滑約 9.4 個百分點；2026-11 語言分布「穩定」但無數字；2026-02 曾出現簡中 54.6% 的抽樣異常。[iXBT](https://ixbt.games/en/news/2026/10/02/valve-nazvala-samye-populiarnye-videokarty-steam-v-sentiabre-2026-goda-i-podtverdila-vaznost-russkoi-lokalizacii.html)、[TheFPSReview](https://www.thefpsreview.com/?p=157952)
19. 【官方】Steam 商店頁在地化與遊戲內語言是獨立的；Valve 建議先把商店頁翻成考慮加入的語言，並看各區願望清單、流量、銷售決定。[Steamworks](https://partner.steamgames.com/doc/store/localization)
20. 【第三方】在地化費率：簡中 US$0.11–0.13／字，繁中與日文 US$0.13–0.15／字（Allcorrect 價目）；小案 1,300 字 CJK 收 US$390（管理費超過一半）；商店頁 500–1,000 字約 US$100–300／語言、中型遊戲全文約 US$3,000–5,000／語言（Steam Page Analyzer）。[Allcorrect](https://allcorrectgames.com/localization-pricing/)、[SteamPageAnalyzer](https://www.steampageanalyzer.com/blog/steam-localization-languages)
21. 【官方（媒體轉述），2026-01】Steam AI 揭露問卷改寫：重點為玩家會接觸的內容（預先生成＋即時生成），純開發效率工具不在範圍；即時生成須說明防護並提供玩家檢舉。AI 美術屬預先生成需揭露。[PC Gamer](https://www.pcgamer.com/software/ai/steam-updates-ai-disclosure-form-to-specify-that-its-focused-on-ai-generated-content-that-is-consumed-by-players-not-efficiency-tools-used-behind-the-scenes/)、[GameSpot](https://www.gamespot.com/articles/game-developers-will-need-to-disclose-ai-use-on-steam/1100-6520235/)
22. 【第三方估計，2026-06】Game Oracle（Ross Burton）：揭露 AI 的遊戲評論數少約 53%（控制變數後，以評論數代理銷量），好評中位 84.6% 對 88.3%；相關非因果。另一份 5.3 萬款研究稱用 AI 的遊戲並未更容易失敗。個案：Party Animals 因 AI 影片比賽被灌 800+ 負評（2026-05）；Shrine's Legacy 被誤指用 AI。[TechPowerUp](https://www.techpowerup.com/350230/games-made-with-gen-ai-suffer-up-to-53-worse-sales-on-steam)、[GamesRadar](https://www.gamesradar.com/games/steam-study-of-over-53-000-games-finds-60-90-percent-of-the-growth-in-monthly-releases-on-valves-store-is-from-games-using-ai-and-almost-none-of-them-make-money/)、[PC Gamer](https://www.pcgamer.com/gaming-industry/steam-week-in-review-a-touch-of-ai-is-all-it-takes-to-trigger-backlash-as-a-promising-new-indie-falls-afoul-of-slop-skeptics/)
23. 【第三方，非報價】Steam capsule 委託：Fiverr 類 US$200–400／組、複雜案 US$800–1,000；itch.io 畫師起價 US$100／張；論壇有人說 US$50–100（非正式）。音樂、像素素材包、音效庫、預告片剪輯：查不到。[Fiverr 例](https://www.fiverr.com/alexnicee/create-concept-art-and-steam-capsule-art)
24. 【推論】預算幣別：若為 US$20,000–30,000，損益兩平套數約為 NT$ 預算的 30 倍（基準 US$4.99 約 1.5–1.9 萬套）。
25. 【記憶，未查證】DLC 附購率、DLC 價格（僅 Brotato US$3.99 有證）、跨開發者組合包成效、2025–26 作曲報價：本輪因額度用盡未補。

### (b) 表格
**倖存者類價格（上市 → 現價，第 1 節）**

| 遊戲 | 上市 | 近期／現價（日期） |
|---|---|---|
| Vampire Survivors | US$2.99（2021-12） | 4.99（2022-09 起） |
| Brotato | 4.99（2022-09） | 4.99 |
| Halls of Torment | 4.99 | 6.66（1.0，2024-09） |
| 20 Minutes Till Dawn | 約 2.99【推論】 | 4.99 |
| Death Must Die | 6.99（EA） | 6.99（2025-07，仍 EA） |
| Soulstone Survivors | 【記憶】約 9.99 | 14.99（1.0，2025-06） |
| DRG: Survivor | 【記憶】9.99 | 12.99（2025-01 起） |
| Megabonk | 9.99（2025-09，非 EA） | 9.99；冬特 −25%（2025-12） |
| BALL x PIT | 14.99（2025-10） | 14.99 |
| The Spell Brigade | 9.99（EA 2024-09） | 1.0（2026-04）報導 12.99，未確認 |

**折扣規則與 2027 檔期（第 3 節；日期為第三方轉引 Steamworks 行事曆）**

| 項目 | 內容 |
|---|---|
| 折扣範圍／上市折扣／冷卻 | 10–95%（舊報導 90%）／≤40%／30 天；漲價後 30 天不能打折 |
| 冬特 2026／春特 2027 | 2026-12-17～2027-01-04／2027-03-18～03-25 |
| Next Fest／夏特 2027／秋特 2027 | 2027-06-14～21／2027-06-24～07-08／TBD |
| 本類型折扣階梯 | 首發 −10～15%；1.0 −25～35%；第 2–3 年 −30～40% |

**區域價（第 2 節；Valve 2026-03 建議價為第三方工具轉載，非 Valve 原表）**

| 美價 | CNY | TWD | JPY | KRW | BRL |
|---|---|---|---|---|---|
| US$4.99 | ¥22 | NT$102–117 | ¥580–655 | ₩5,450–5,600 | R$16.99–19.49 |
| US$6.99 | 查不到 | 查不到 | 查不到 | 查不到 | 查不到 |
| US$9.99 | 約 ¥42（回推） | 約 NT$188（回推） | 查不到 | 查不到 | 查不到 |

**毛營收 → 銀行（每 US$1 毛營收；【推論】模型，輸入出處在右）**

| 輸入 | 低 | 基準 | 高 | 依據 |
|---|---|---|---|---|
| 退款（單位） | 12% | 9% | 8% | 發現 8：EA 12.4%、中位 9.5%、<US$5 為 8% |
| VAT／銷售稅 | 12% | 9% | 6% | 僅作者假設（發現 10 的例子約 9%）；實測查不到 |
| Steam 抽成 | 30% | 30% | 30% | 官方；US$1,000 萬以上降階與本專案無關 |
| 美國佔比×扣繳 | 30%×30% | 20%×30% | 12%×30% | 發現 11（擁有者佔比 20–21%）；扣繳 30% 為無協定預設 |
| 電匯換匯 | 1.5% | 0.7% | 0.3% | 【記憶，未查證】，台灣銀行實際費用查不到 |
| **入帳／毛營收** | **48.6%** | **54.1%** | **58.2%** | 公式見第 7 節 |
| 預扣降至 10% | 51.8% | 56.4% | 59.6% | 假設法案生效；稅率本身本輪未查證 |
| 無美國預扣（對照） | 53.4% | 57.6% | 60.4% | — |

**損益兩平套數（低／基準／高；售價係數 0.45／0.60／0.75 為【推論】；每套淨入帳 US$4.99＝1.09／1.62／2.18、6.99＝1.53／2.27／3.05、9.99＝2.18／3.24／4.36）**

| 目標 | US$4.99 | US$6.99 | US$9.99 |
|---|---|---|---|
| 現金 US$700（約 NT$2.3 萬） | 641／432／321 | 458／308／229 | 320／216／161 |
| 現金 US$930（約 NT$3 萬） | 852／574／427 | 608／410／305 | 426／287／213 |
| 淨入帳 NT$100 萬 | 28,458／19,174／14,259 | 20,315／13,687／10,178 | 14,213／9,577／7,122 |

未計 Steam Direct US$100（毛營收 US$1,000 後退還）與台灣所得稅；假設不同價位銷量相同，實際並非如此。

**在地化優先序（證據：發現 18–20；仍缺國別營收與投報率）**

| 順位 | 語言 | 理由 | 成本（自做／外包） |
|---|---|---|---|
| 1 | 英文＋簡中＋繁中（團隊自做） | 英＋簡中合計約 65–73%（2026-09/10 單月）；簡中需用語在地化 | 0／簡中約 US$0.11–0.13/字 |
| 2 | 日、韓商店頁 | 第三方建議的第一梯隊；日文繁中 US$0.13–0.15/字 | 商店頁約 US$100–300/語言 |
| 3 | 俄、巴西葡、西、土 | 俄文約 9%；其餘佔比本輪查不到 | 同上，先翻商店頁 |
| 4 | 德、法、波 | 第三梯隊（Steam Page Analyzer） | 全文每語言 US$3,000–5,000，超出預算 |

**外包基準（發現 23；皆為詢價級別、非成交價）**

| 項目 | 本輪查到 | 備註 |
|---|---|---|
| capsule | US$200–400／組；複雜 US$800–1,000；起價 US$100 | 佔預算 22%–100% |
| 音樂／像素素材包／音效庫／預告片 | 查不到 | 僅有第 10 節記憶值 |

### (c) 最重要仍未查證的 5 件事
1. 美台減免法生效後的實際權利金扣繳率與起算日，及 Valve 對台灣個人／公司目前實際扣繳率（以後台為準）；**需會計師**。
2. Steam 分潤在台灣的所得性質（海外／營利／權利金）、是否要登記行號或公司、營業稅零稅率可否適用；**需會計師**。
3. VAT 佔比、台灣銀行電匯費、倖存者類實際國別營收（含中國）等瀑布輸入的實測值。
4. 無名團隊定價 ≥US$10 的成敗、DLC 附購率、折扣期銷量佔比、EA 對 1.0 的小團隊個案。
5. 2025–26 的作曲、像素素材、音效、預告片報價，以及機翻簡中／日文造成評論受損的案例（Silksong 僅為記憶）。

---

> **研究狀態聲明（請報告撰寫者務必先讀）**
> - **第二輪（2026-12-08）**：另完成 20 次成功 WebSearch（第 21–25 次被額度擋下），補查稅務、退款、Direct 費、EA、長尾、語言、在地化費率、capsule、AI 政策，結果見第 0 節與新增的第 11 節。第 6–8 節中的百分比已被第 0 節的重算取代（本輪輸入）；原表保留供比對。第 4、5、10 節其餘【記憶，未查證】項目多數仍未查證。
> - 第一輪：本筆記只完成了 **22 次成功的 WebSearch**（第 23 次起系統回覆「本回合搜尋額度已用完（上限 200 次，所有代理共用）」）。WebFetch 試了 1 次（partner.steamgames.com）被網路政策擋下，之後未再嘗試。
> - 因此：**第 1–3 節（類型價格、區域定價、折扣規則／特賣日期）有搜尋佐證**；**第 4–10 節（DLC 附購率、EA 證據、淨收入瀑布／美台稅務、台灣稅務、在地化、外包、AI 揭露）幾乎全部來不及搜尋**，只能列出【記憶，未查證】的內容與「查不到」。這些章節在採用前必須重新查證。
> - 所有「有來源」的數字都只看過搜尋摘要、沒有開過原頁，一律標「（搜尋摘要）」。
> - 稅務內容僅供資訊參考，**不是專業稅務意見**；凡涉及美國扣繳、台灣所得稅／營業稅，必須由會計師確認。
>
> **標記**：【官方】【第三方估計】（誤差可能很大）【媒體】【論壇/自述】【推論】【記憶，未查證】。
> **匯率假設**：1 US$ ≈ NT$32.2（由任務說明「NT$20,000–30,000 ≈ US$620–930」反推）；其他幣別匯率為【記憶，未查證】的概略值（CNY 7.1、JPY 150、KRW 1,400、BRL 5.5），只用來示意，需以當日匯率重算。

---

## 1. 類型價格帶：各作品的上市價、調價、現價

### 重點
2021–2023 的代表作以 US$2.99–4.99 起步，但 2024–2026 的熱門作幾乎都在 US$9.99–14.99，且「EA 期間或 1.0 時漲價」是常態（+US$1.67 到 +US$3）。不過高價作品多半有 3D／合作連線／知名 IP／發行商；「無名小團隊定價 ≥US$10 的倖存者類」的成敗數據查不到。

### 已確認事實（全部為搜尋摘要）

| 遊戲 | EA／上市價（日期） | 價格變動 | 最近確認的定價（資料日期） | 上市折扣 | 標記與來源 |
|---|---|---|---|---|---|
| Vampire Survivors | US$2.99（EA，2021-12）| 2022-09-21 漲至 US$4.99（刻意在 1.0 之前漲，以免漲價冷卻期卡住季節特賣）；1.0 於 2022 秋 | US$4.99（SteamDB 快照，日期不明；另見 −30% 特價 US$3.49）| EA 首發 −10%（最低紀錄 US$2.69，2021-12-17）| 【媒體】引述開發者 Poncle（2022-09）[PCGamesN](https://www.pcgamesn.com/vampire-survivors/price-increase-steam)、[Destructoid](https://www.destructoid.com/vampire-survivors-price-increase-september-21-new-missingno-patch/)；【第三方估計】SteamDB 價格紀錄 [SteamDB](https://steamdb.info/app/1794680)（搜尋摘要）|
| Brotato | US$4.99（EA 2022-09 起）| 查不到任何漲價；媒體稱「US$5 是 Brotato 在 Steam 上的最高價」| US$4.99（Steam 頁面顯示 −40% → US$2.99，促銷至 10/6，年份摘要未標，推測 2025）| 查不到 | 【官方】Steam 商店頁 [Steam](https://store.steampowered.com/app/1942280/Brotato/)；【媒體】[ComicBook](https://comicbook.com/gaming/news/steam-games-brotato-update-coop)（搜尋摘要）|
| Halls of Torment | US$4.99（EA；EA 起始日【記憶，未查證】2023-05）| 開發者新聞稿：1.0（2024-09-24）正式價 US$／€6.66 | US$6.66（SteamDB，2025-09 快照）| 1.0 首週 −25%。SteamDB 最低紀錄是 US$3.74（−25%，2024-09-24），等於從 US$4.99 打折，而不是從 US$6.66 → 漲價與折扣的先後順序不明，見矛盾第 12 點 | 【官方】開發者新聞稿（2024-09）[Game Developer 新聞稿](https://www.gamedeveloper.com/press-release/halls-of-torment-will-release-its-1-0-version-on-steam-this-september-24)；【媒體】[Full Cleared](https://fullcleared.com/news/halls-of-torment-exits-early-access-in-september/)；【第三方估計】[SteamDB](https://steamdb.info/app/2218750)（搜尋摘要）|
| Deep Rock Galactic: Survivor | EA 價搜尋未證實；【記憶，未查證】US$9.99（EA 2024-02-14）| 2025-01-02 漲至 US$12.99／€12.99／£11.99（仍在 EA 期間，理由：內容增加）| US$12.99（1.0，2025-09-17）| 1.0 −30%（US$9.09）至 2025-09-24 | 【媒體】引述開發者（2024-12）[GamingOnLinux](https://www.gamingonlinux.com/2024/12/deep-rock-galactic-survivor-is-getting-a-price-increase-in-january-2025)；【官方】新聞稿 [Mynewsdesk](https://www.mynewsdesk.com/uk/swipe-right/pressreleases/deep-rock-galactic-survivor-releases-into-1-dot-0-on-pc-and-xbox-today-3405039)；【媒體】[PCGamesN](https://www.pcgamesn.com/deep-rock-galactic-survivor/1-0-launch)（搜尋摘要）|
| 20 Minutes Till Dawn | 【推論】US$2.99（SteamDB 最低紀錄 US$2.69＝−10%，2022-08-01 → 回推原價 US$2.99）| 何時漲到 US$4.99 查不到（1.0 為 2023-06-08）| US$4.99（SteamDB／DekuDeals，快照日期不明）；歷史低價 US$2.99（−40%）| EA 首發 −10% | 【第三方估計】[SteamDB](https://steamdb.info/app/1966900)、[DekuDeals](https://www.dekudeals.com/items/20-minutes-till-dawn?platform=all)；【媒體】1.0 日期 [TouchArcade](https://toucharcade.com/2023/06/06/20-minutes-till-dawn-1-0-update-release-date-iphone-android-pc-free/)（搜尋摘要）|
| Soulstone Survivors | EA 自 2022-11；EA 價搜尋未證實（【記憶，未查證】約 US$9.99，可信度中低）| 1.0（2025-06）定價 US$14.99 | US$14.99（SteamDB，2025-10 快照）| 1.0 −35%（約 US$9.74）至 2025-06-26 | 【媒體】[Notebookcheck](https://www.notebookcheck.net/New-hack-and-slash-roguelite-RPG-hits-Steam-with-21-000-Very-Positive-reviews-massive-skill-trees-and-35-launch-discount.1038942.0.html)、[PCGamesN](https://www.pcgamesn.com/soulstone-survivors/steam-user-ratings-full-launch)；【第三方估計】[SteamDB](https://steamdb.info/sub/738150)（搜尋摘要）|
| Death Must Die | US$6.99（EA；【記憶，未查證】EA 起始 2023-11）| 商店頁寫明「EA 價較低，會隨每次大更新逐步調漲」；SteamDB 更新紀錄有一則「價格將小幅上調」（日期、幅度查不到）| US$6.99（SteamDB，最後更新 2025-07-10；仍標示 EA）| 查不到 | 【官方】Steam 商店頁 [Steam](https://store.steampowered.com/app/2334730/Death_Must_Die)；【第三方估計】[SteamDB](https://steamdb.info/app/2334730)（搜尋摘要）|
| Megabonk | US$9.99（2025-09-18 上市；【記憶，未查證】直接 1.0、非 EA）| 無漲價紀錄 | US$9.99（Steam；2025-12 冬特 −25% → US$7.49 至 1/5，媒體稱「首次跌破 US$8」）| −15%（US$8.49）至 2025-10-02 | 【第三方估計】[SteamDB](https://steamdb.info/app/3405340)；【媒體】[Notebookcheck](https://www.notebookcheck.net/Innovative-roguelite-drops-below-8-on-Steam-for-the-first-time-80K-reviews-95-positive.1178768.0.html)、[ComicBook](https://comicbook.com/gaming/news/new-10-steam-game-tops-charts-and-sells-one-million-copies)（搜尋摘要）|
| BALL x PIT（Devolver）| US$14.99（2025-10-15，PC＋主機同步，非 EA）| 無 | US$14.99（SteamDB 快照）| 查不到 | 【第三方估計】[SteamDB](https://steamdb.info/app/2062430)；【媒體】[Gematsu](https://www.gematsu.com/2025/12/ball-x-pit-sales-top-one-million-three-free-content-updates-set-for-2026)（搜尋摘要）|
| The Spell Brigade | US$9.99（EA 2024-09-16）| 1.0（2026-04-29，PC＋PS5）：開發者表示正式版會小幅漲價；一則報導稱漲至 US$12.99，另一則把 US$12.99 寫成「上市特價」→ 1.0 後的牌價不確定 | 查不到 2026-12 的現價 | EA 期間最低 US$7.49（−25%）| 【官方】Steam 商店頁 [Steam](https://store.steampowered.com/app/2904000/_/)；【媒體】[Gematsu](https://www.gematsu.com/2026/03/co-op-bullet-heaven-roguelite-game-the-spell-brigade-launches-april-29-for-ps5-pc)、[Niche Gamer](https://nichegamer.com/the-spell-brigade-leaves-early-access-this-month/)、[VPEsports](https://vpesports.com/featured-news/the-spell-brigade-exits-early-access)；【第三方估計】[SteamDB](https://steamdb.info/app/2904000)（搜尋摘要）|

**銷量對照（判斷「高價也賣得動」用）**
- Megabonk：開發者宣布上市 2 週售出 100 萬套（2025-10 初）【官方（經媒體轉述）】[PC Gamer](https://www.pcgamer.com/games/roguelike/vampire-survivors-like-megabonk-makes-megabucks-selling-a-million-copies-in-2-weeks-and-currently-has-more-daily-players-than-borderlands-4-on-steam-ill-be-eating-spaghetti-with-extra-sauce-tonight)；上市 3 天 10 萬套【媒體】[Game*Spark](https://www.gamespark.jp/article/2025/09/22/157449.html)；VGI 估計最高 410 萬套、營收 US$2,970 萬【第三方估計，誤差可能很大，日期不明】[SteamPulse](https://steampulse.org/game/3405340)（搜尋摘要）。
- BALL x PIT：發行商宣布 2025-12-02 全平台累計 100 萬套（不含 Game Pass）；上市 5 天 30 萬套【官方（經媒體轉述）】[Gematsu](https://www.gematsu.com/2025/12/ball-x-pit-sales-top-one-million-three-free-content-updates-set-for-2026)、[Spilled](https://spilled.gg/ball-x-pit-300000-copies-sold)（搜尋摘要）。
- The Spell Brigade：多家媒體稱 EA 期間售出超過 100 萬套（另有一家寫「100 萬次下載」，口徑不同）【媒體，2026-03/04】[Full Cleared](https://fullcleared.com/news/the-spell-brigade-1-0-launches-april-29-on-pc-playstation-5/)（搜尋摘要）。
- Halls of Torment：EA 期間願望清單→購買的總轉換率 50%–70%【官方自述，2024-09；摘要未指明是哪一篇，可能是開發者新聞稿】[Game Developer 新聞稿](https://www.gamedeveloper.com/press-release/halls-of-torment-will-release-its-1-0-version-on-steam-this-september-24)（搜尋摘要）。

### 第三方估計：整體價格趨勢
- GameDiscoverCo：按銷量排名的「新上市付費遊戲前 50 名」上市價中位數，從 2023-02 的 US$19.50 降到 2025-10 的 US$15.64（−20%）；按上市營收排名則 US$23.70 → US$20.35（−14%）；平均價 US$21.80 → US$21.41。價格分布呈兩端集中：很多 US$60–70、一批 US$5–10、一些 US$15–20，US$25–55 很少【第三方估計，2025-10】[GameDiscoverCo](https://newsletter.gamediscover.co/p/are-steam-game-prices-dropping-and)（搜尋摘要）。
- 2026-09～10 上市的 1,731 款付費新作，美國定價中位數 US$8.99；評論數 ≥200 的作品中位數 US$14.99【第三方估計，2026-10；摘要未明確指出來源，應為下列其一】[JumboJelly](https://jumbojelly.com/steam-launch-price-points-2026/)、[Steam Page Analyzer](https://www.steampageanalyzer.com/blog/median-steam-game-2026)（搜尋摘要）。
- PC Gamer：Steam 上獨立遊戲平均價低於 US$9；Heat Signature 開發者對 beta 玩家調查顯示 US$10 與 US$15 的預估營收差異很小（買的人變少，但單價補回）【媒體；文章年代早於 2025，屬舊資料】[PC Gamer](https://www.pcgamer.com/are-indie-games-too-cheap)（搜尋摘要）。
- How To Market A Game（Chris Zukowski）2022-08 有兩篇：〈Are Indie Games Too Cheap?〉與〈4 tips to help you price your indie game〉，但搜尋摘要沒有帶出內文論點 → 具體主張**查不到**；只確認文章存在【第三方，2022-08，早於 2025】[HTMAG](https://howtomarketagame.com/2022/08/23/)（搜尋摘要）。
- 【記憶，未查證】HTMAG 的一貫立場是「定價太低不會換來更多銷量；較高的牌價讓折扣有空間」，但我無法在本次查到原文與數據，請勿當成引文。

### 推論
- 【推論】價格帶確實在上移，但更像「高製作規格的新作把上限推到 US$9.99–14.99」，不是「同等規格的 2D 像素小品也能賣 US$10」。證據：2021–2023 的 2D 小團隊作品為 US$2.99–6.99（Vampire Survivors、Brotato、20 Minutes Till Dawn、Halls of Torment、Death Must Die），US$9.99 以上的都是 3D／知名 IP／合作連線／有發行商（DRG: Survivor、The Spell Brigade、Megabonk、Soulstone Survivors、BALL x PIT）。
- 【推論】「上市低價、內容增加後漲價」是本類型最常見的路徑：Vampire Survivors +US$2（1.0 前一個月）、Halls of Torment +US$1.67（1.0 前後，確切時點不明）、DRG: Survivor +US$3（EA 中途）、The Spell Brigade 約 +US$3（1.0）。
- 【推論】整體市場並沒有漲價：GameDiscoverCo 的前 50 名中位數在降，2026 秋季全體付費新作中位數是 US$8.99。US$4.99–6.99 對 2D 小品仍是主流、安全的價位。

### 缺口
- 無名開發者把倖存者類定在 ≥US$10 的成敗數據：查不到（未搜尋到）。
- 2026 年新熱門作的價格表：查不到（搜尋額度用盡）。
- 低價獨立遊戲的價格彈性量化數據：查不到；只有 Heat Signature 的舊調查（US$10 對 US$15）。

---

## 2. 區域定價

### 重點
Valve 在 2026-03 推出自 2022-10 以來第一次大改版：開發者可在三種換算法（匯率、購買力、多變數）之間選擇，不會自動改既有價格。依目前查到的數字，US$4.99 的遊戲在中國約 ¥22（約為美價的 6 成）、台灣 NT$102–117、日本 ¥580–655；US$9.99 的 Megabonk 在中國 ¥42、台灣 NT$188（都約為美價的 58–59%）。

### 已確認事實（搜尋摘要）
- 2022-10（約 10/20–25）：Valve 更新區域建議價並推出新版定價工具（變動摘要、偏離警示、CSV 匯入匯出），並表示之後會定期檢視；建議價只是建議，開發者可全部、部分或完全不採用【官方（經媒體轉述），2022-10，早於 2025】[Game Developer](https://gamedeveloper.com/business/valve-updates-steam-pricing-tools-so-devs-can-better-manage-global-sales)、[Game World Observer](https://gameworldobserver.com/2022/10/20/steam-regional-pricing-recommendations-update-valve)。
- 該次更新讓土耳其里拉與阿根廷披索的建議價分別上調 454%、485%【媒體，2022-10】[PC Gamer](https://pcgamer.com/steams-cheapest-games-are-getting-pricier-outside-the-us)。
- 阿根廷、土耳其改用美元計價，併入新的「區域化美元定價」區塊（兩個區域共 25 國，即 LATAM 與 MENA）【媒體；摘要未附日期，【記憶，未查證】為 2023-11 生效】[Yahoo Tech](https://tech.yahoo.com/general/articles/valve-dropping-local-currency-support-221043235.html)。
- 2026-03（報導日期約 3/28–3/30）：Valve 推出新定價工具，「協助開發者為 35 種貨幣與 4 個區域群組定價」；提供三種換算法：(1) 純匯率、(2) 購買力（用公開的各國平均購買力資料）、(3) 多變數（購買力＋當地同類娛樂價格＋匯率，最接近舊工具的建議）。可混用或手動設定；**不會自動改價**；若選純匯率，部分國家價格可能比舊建議高出近一倍；資料會定期更新【官方（經媒體轉述），2026-03】[PCGamesN](https://www.pcgamesn.com/steam/regional-pricing-tools-2026)、[TheGamer](https://www.thegamer.com/steam-regional-pricing-update-2026/)、[GamesRadar/Yahoo](https://tech.yahoo.com/gaming/articles/steam-finally-addresses-huge-disparity-112617506.html)、[GamingBible](https://www.gamingbible.com/news/platform/steam/steam-regional-pricing-update-239845-20260330)。
- 區域群組為美元計價的 CIS、MENA、South Asia（以及 LATAM）【第三方，2026】[Hushcrasher](https://hushcrasher.com/tools/steam-regional-pricing/by-currency)（摘要只看到 CIS／MENA／South Asia 三列）。

**各幣別價格（搜尋摘要；美元換算為【推論】，用文首假設匯率）**

| 美國定價 | 幣別 | 當地價 | 約合 US$ | 佔美價 | 性質、日期、來源 |
|---|---|---|---|---|---|
| US$4.99 | CNY | ¥22.00 | 3.10 | 62% | 【第三方估計】工具標示「Steam 2026-03 建議價」[Hushcrasher](https://hushcrasher.com/tools/steam-regional-pricing/by-currency) |
| US$4.99 | TWD | NT$117 | 3.63 | 73% | 同上 |
| US$4.99 | JPY | ¥655 | 4.37 | 88% | 同上 |
| US$4.99 | KRW | ₩5,450 | 3.89 | 78% | 同上 |
| US$4.99 | BRL | R$19.49 | 3.54 | 71% | 同上 |
| US$4.99 | CNY／TWD／JPY／KRW／BRL | ¥22／NT$102／¥580／₩5,600／R$16.99 | 3.10／3.17／3.87／4.00／3.09 | 62%／63%／77%／80%／62% | 【第三方估計】某款 US$4.99 遊戲的實際上架價（2026-11 更新；是該開發者的選擇，不等於 Valve 建議）[SteamPeaks](https://steampeaks.com/app/3722600/last-term/price-history) |
| US$9.99 | CNY | ¥42（由首發 −15% 價 ¥35.70 回推）| 5.92 | 59% | 【推論】由 SteamDB 的 Megabonk 首發折扣價回推（2025-09）[SteamDB](https://steamdb.info/app/3405340) |
| US$9.99 | TWD | NT$188（由首發 −15% 價 NT$160 回推）| 5.84 | 58% | 同上 |
| US$9.99 | CNY／JPY／KRW／BRL | ¥46.67／¥1,606／₩13,000／R$39.86 | — | — | 【第三方估計】該工具自己的 PPP＋即時匯率估算，**不是** Valve 建議，與上列數字不一致 [Trapplan](https://www.trapplan.com/en/steam-pricing-planner) |
| US$19.99 | CNY／BRL／KRW／JPY | 約為美價的 65%／55%／95%／100%（US$12.99／10.99／18.99／19.99）| — | — | 【第三方估計】自稱是 Valve 建議階梯的美元近似值（2026）[Steam Page Analyzer](https://www.steampageanalyzer.com/blog/cheapest-steam-regions-2026) |

- US$6.99 檔的各幣別建議價：**查不到**。RUB／CIS、各美元區域群組的實際美元價：**查不到**。
- Valve 官方完整建議價對照表：**查不到**（Steamworks 定價工具需登入；partner.steamgames.com 無法開啟）。

### 風險與最佳做法
- 禮物跨區套利（gifting arbitrage）是 2026 指南點名的風險項目【第三方，2026】[Playio](https://blog.playio.co/steam-regional-pricing-guide)（搜尋摘要，細節未取得）。
- 【記憶，未查證】Steam 限制跨區贈禮（價差過大時無法贈送）、Steam 金鑰可在申請時設定區域鎖；低價遊戲的金鑰轉售誘因本來就低。
- 【推論】對 US$4.99–6.99 的遊戲，直接採用 Valve 的「多變數」建議價即可；低價作品在低價區的絕對價差只有 US$1–2，VPN 跨區購買的誘因小。唯一建議手動檢查的是 CNY 與 TWD：兩者都是本團隊的主場市場。

### 推論：平均實收單價佔美國牌價的比例
- 【推論】只看區域定價（不含折扣），若銷量組成約為「歐美日等近全價區 45%、中國 30%（約 60%）、其他低價區 25%（約 72%）」，平均單價約為美價的 81%。再假設一半銷量發生在平均 −30% 的折扣期，則約 69%。模型採用 低 45%／基準 60%／高 75%。
- 這個比例**沒有查到實測數據**（GameDiscoverCo、Gamalytic 的相關數字未搜尋到）。

### 缺口
- 「實收平均單價佔美國牌價的比例」的業界實測值：查不到。
- 2024–2025 年間是否有其他幣別或區域調整：查不到（只確認 2022-10、阿根廷／土耳其改美元、2026-03 三個節點）。
- 貨幣數量是 35 還是 37：見「矛盾與不確定」。

---

## 3. 折扣規則與特賣檔期

### 重點
現行規則：折扣 10%–95%、上市折扣最高 40%、每次折扣後 30 天冷卻、漲價後 30 天不能打折、上市後 30 天內不能參加季節特賣。2026 年的秋季特賣已移到 10 月初，並且沒有全站黑色星期五特賣；下一檔是冬季特賣 2026-12-17～2027-01-04。

### 已確認事實（搜尋摘要）

| 規則 | 內容 | 標記、日期、來源 |
|---|---|---|
| 折扣幅度 | 不可低於 10%、不可高於 95% | 【官方】Steamworks 文件摘錄（擷取日約 2026）[Steamworks](https://partner.steamgames.com/doc/marketing/discounts)。2022-03 的媒體報導是 90% 上限 → 見矛盾 |
| 上市折扣 | 最高 40%；另一份表格寫 10%–40%、為期 7–14 天 | 【官方】同上（40% 上限）；7–14 天出自第三方指南 [Playio](https://blog.playio.co/steam-launch-guide) |
| 折扣冷卻 | 折扣結束後 30 天內不能再開新折扣；上市折扣結束後同樣適用 | 【第三方，2026】[Steam Page Analyzer](https://www.steampageanalyzer.com/blog/steam-discount-rules-2026)（稱「28 天」是 2023-01 之前的舊規則）|
| 漲價冷卻 | 任一幣別漲價後 30 天內不能打折；降價不觸發冷卻 | 【官方】[Steamworks](https://partner.steamgames.com/doc/marketing/discounts)；【第三方】[A+ Games Studio](https://aplusgamesstudio.com/blog/steam-discounts-and-sales-rules) |
| 季節特賣豁免 | 季節特賣前後 30 天內排過折扣仍可參加（豁免「折扣冷卻」）；但處於 30 天上市冷卻或 30 天漲價冷卻的產品**不能**參加 | 【官方】[Steamworks 季節特賣](https://partner.steamgames.com/doc/marketing/discounts/seasonalsales) |
| 上市與特賣的距離 | 上市未滿 30 天就遇到季節特賣 → 該檔只能缺席 | 【第三方，2026】[GameDevProducer](https://gamedevproducer.com/steam-sale-dates/) |
| 舊規則（已過時）| 2022-03 起：冷卻 28 天、上限 90%、下限 10% | 【媒體，2022-02/03，早於 2025】[PC Gamer](https://www.pcgamer.com/uk/valve-targets-dodgy-discounts-in-new-rules-for-steam-game-sales)、[NME](https://www.nme.com/news/steam-game-discounts-to-be-capped-at-90-per-cent-3165118) |

**季節特賣與活動日期**（來源都是引用 Steamworks 行事曆的第三方網站，不是 Valve 原頁）

| 檔期 | 日期 | 來源 |
|---|---|---|
| 秋季特賣 2026 | 2026-10-01～10-08（已結束）；2026 年沒有全站黑色星期五特賣 | 【第三方】[GameDevProducer](https://gamedevproducer.com/steam-sale-dates/)、[Lowstamp](https://lowstamp.com/guide/steam-sale-calendar) |
| 冬季特賣 2026 | 2026-12-17～2027-01-04（太平洋時間上午 10 點開始）| 同上、[SteamStat](https://steamstat.io/steam-sale-dates) |
| 春季特賣 2027 | 2027-03-18～03-25 | 同上 |
| Steam Next Fest | 2027-06-14～06-21 | 同上 |
| 夏季特賣 2027 | 2027-06-24～07-08 | 同上 |
| 秋季特賣 2027 | 未定（TBD）| 同上 |
| 主題活動 | Desktop Companion Fest 2027-01-14～18；Shop Keeper Fest 2027-01-25～02-01 | 同上 |

- 一年 4 檔季節特賣（春、夏、秋、冬）【第三方，2026】[GameDevProducer](https://gamedevproducer.com/steam-sale-dates/)。
- 2027 年是否有彈幕天堂／roguelike 主題的官方 Fest：**查不到**。2027-02 與 2027-10 的 Next Fest 日期：**查不到**。

**本類型實際折扣階梯（由第 1 節的價格紀錄整理）**

| 階段 | 觀察到的折扣 | 例子與來源 |
|---|---|---|
| EA／首發 | −10%～−15% | Vampire Survivors −10%（2021-12）、20 Minutes Till Dawn −10%（2022-08）、Megabonk −15%（2025-09）[SteamDB](https://steamdb.info/app/3405340) |
| 1.0 上市 | −25%～−35% | Halls of Torment −25%（2024-09）、DRG: Survivor −30%（2025-09）、Soulstone Survivors −35%（2025-06）（來源見第 1 節）|
| 上市後 3 個月內的季節特賣 | −25% | Megabonk 冬特 −25%（2025-12）[Notebookcheck](https://www.notebookcheck.net/Innovative-roguelite-drops-below-8-on-Steam-for-the-first-time-80K-reviews-95-positive.1178768.0.html) |
| 第 2–3 年 | −30%～−40% | Brotato −40%（US$2.99；2024-11 澳洲站也是 −40%）[Steam](https://store.steampowered.com/app/1942280/Brotato/)、[OzBargain](https://ozbargain.com.au/node/873896)；20 Minutes Till Dawn −40% [SteamDB](https://steamdb.info/app/1966900)；Vampire Survivors −30%（US$3.49）[SteamDB](https://steamdb.info/app/1794680) |

### 【記憶，未查證】（無已查證 URL）
- 願望清單通知信：折扣 ≥20% 時 Steam 會寄信給加入願望清單的使用者（可信度高）。
- 自訂折扣最長 14 天；每日特惠等由 Valve 策展的檔位另計（可信度中）。
- 2025 年起秋季特賣從 11 月底移到 9 月底／10 月初（2025 年為 9/29–10/6）（可信度中高；與 2026-10-01～08 的日期相符）。

### 推論
- 【推論】本類型低價作品很少打超過 −40%：牌價只有 US$4.99 時，−40% 已是 US$2.99，再深的折扣對營收幫助有限。
- 【推論】排程限制：正式上市日要離下一檔季節特賣 ≥30 天；漲價要比想參加的特賣早 ≥30 天（Vampire Survivors 正是因此在 1.0 前一個月先漲）【媒體引述開發者，2022-09】[PCGamesN](https://www.pcgamesn.com/vampire-survivors/price-increase-steam)。
- 【推論】上市折扣是否有用：本類型的成功作幾乎都有 10–15% 的首發折扣，但這是倖存者偏差，不是因果證據。

### 缺口
- 終身銷量中「折扣期售出」的佔比（GameDiscoverCo／HTMAG／開發者數據）：查不到（未搜尋到）。
- 上市折扣對轉換率的量化效果：查不到。

---

## 4. DLC、原聲帶、組合包與長尾

### 重點
本類型 DLC 的已確認價位是 Brotato「Abyssal Terrors」US$3.99；Vampire Survivors 各 DLC 的 US$1.99–3.99 只有記憶、未能在本次查證。DLC 附購率、長尾營收曲線、跨開發者組合包的效果，全部查不到。

### 已確認事實（搜尋摘要）
- Brotato: Abyssal Terrors：US$3.99（SteamDB 2025-10 更新；Steam 商店頁同價），曾 −20%（US$3.19）；與免費合作模式更新同日推出【官方／第三方】[Steam](https://store.steampowered.com/app/2868390)、[SteamDB](https://steamdb.info/app/2868390/subs)、[PCGamesN](https://www.pcgamesn.com/brotato/coop-update-dlc)。
- Brotato 本體＋DLC 組合包：歐元區一筆紀錄為 €8.08 → €5.56（−31%，其中本體 €2.99、DLC €3.19）【論壇/自述，日期不明】[mydealz](https://www.mydealz.de/deals/brotato-299eur-roguelite-couch-co-op-spiel-abyssal-terrors-dlc-319eur-im-bundle-556eur-steam-2835199)；澳洲站 2024-11：本體 A$4.50（−40%）、組合包 A$9.40（−30%）【論壇/自述】[OzBargain](https://ozbargain.com.au/node/873896)。
- DRG: Survivor 的「Heavy Duty Expansion」於 2026-03 宣布、預定 2026-04 推出；價格**查不到**【媒體】[GamingOnLinux](https://www.gamingonlinux.com/2026/03/deep-rock-galactic-survivor-heavy-duty-expansion-announced-for-april/)、[DekuDeals](https://www.dekudeals.com/items/deep-rock-galactic-survivor-heavy-duty-expansion?platform=all)。
- BALL x PIT 選擇 2026 年推出 3 個**免費**內容更新【官方（經媒體轉述），2025-12】[Gematsu](https://www.gematsu.com/2025/12/ball-x-pit-sales-top-one-million-three-free-content-updates-set-for-2026)。

### 【記憶，未查證】（無已查證 URL；可信度中高）
- Vampire Survivors 付費 DLC：Legacy of the Moonspell US$1.99（2022-12）、Tides of the Foscari US$1.99（2023-04）、Emergency Meeting US$2.49（2023-12）、Operation Guns US$2.49（2024-05）、Ode to Castlevania US$3.99（2024-10）；2025 年的 Emerald Diorama、Ante Chamber 為免費。
- Halls of Torment 有 DLC「The Boglands」（2025）；價格不記得 → 查不到。
- Steam 組合包機制：可設「Complete the Set」（已擁有的品項自動扣除），可與其他開發者合組（雙方都要在 Steamworks 同意），組合包折扣可與單品折扣疊加。

### 推論
- 【推論】DLC 價格通常是本體的 40%–80%（Brotato：3.99／4.99＝80%；Vampire Survivors 若記憶正確為 40%–80%）。DLC 的總營收上限受本體保有量限制，對銷量未過萬的小作品不值得優先投入。
- 【推論】原聲帶／贊助包對小作品的營收貢獻沒有數據可佐證；若音樂用授權素材包，還可能沒有販售原聲帶的權利。

### 缺口
- DLC 附購率（attach rate）：查不到。
- 原聲帶／supporter pack 的銷售佔比：查不到。
- 跨開發者組合包對倖存者類「特別有效」的說法：查不到出處，未能驗證。
- Roguelite 第 1 年對第 2 年以後的營收比例：查不到。

---

## 5. Early Access 還是直接 1.0

### 重點
已確認的只有各作品的 EA 時長與 1.0 時的價格動作；HTMAG／GameDiscoverCo 關於「EA 上市才是真正的上市」的數據、Valve 的 EA 規則原文，本次都沒能查證。Megabonk 與 BALL x PIT 兩個 2025 年最大的成功案例都不是 EA。

### 已確認事實（搜尋摘要；EA 起始日若標「記憶」則未查證）

| 遊戲 | EA 開始 | 1.0 | EA 時長 | 1.0 的價格動作 | 來源 |
|---|---|---|---|---|---|
| Vampire Survivors | 2021-12 | 2022 秋（【記憶】2022-10-20）| 約 10 個月 | 1.0 前一個月 +US$2 | [PCGamesN](https://www.pcgamesn.com/vampire-survivors/price-increase-steam) |
| Brotato | 2022-09 | 【記憶】2023-06 | 約 9 個月 | 未漲價 | [ComicBook](https://comicbook.com/gaming/news/steam-games-brotato-update-coop) |
| 20 Minutes Till Dawn | 【記憶】2022-06 | 2023-06-08 | 約 12 個月 | 某時點由 US$2.99 → US$4.99 | [TouchArcade](https://toucharcade.com/2023/06/06/20-minutes-till-dawn-1-0-update-release-date-iphone-android-pc-free/) |
| Halls of Torment | 【記憶】2023-05 | 2024-09-24 | 約 16 個月 | +US$1.67，−25% 上市折扣 | [Game Developer 新聞稿](https://www.gamedeveloper.com/press-release/halls-of-torment-will-release-its-1-0-version-on-steam-this-september-24) |
| DRG: Survivor | 【記憶】2024-02 | 2025-09-17 | 約 19 個月 | EA 中途 +US$3；1.0 −30% | [Mynewsdesk](https://www.mynewsdesk.com/uk/swipe-right/pressreleases/deep-rock-galactic-survivor-releases-into-1-dot-0-on-pc-and-xbox-today-3405039) |
| Soulstone Survivors | 2022-11 | 2025-06 | 約 31 個月 | 1.0 定價 US$14.99，−35% | [Notebookcheck](https://www.notebookcheck.net/New-hack-and-slash-roguelite-RPG-hits-Steam-with-21-000-Very-Positive-reviews-massive-skill-trees-and-35-launch-discount.1038942.0.html) |
| The Spell Brigade | 2024-09-16 | 2026-04-29 | 約 19 個月 | 1.0 小幅漲價（報導 US$12.99）| [Gematsu](https://www.gematsu.com/2026/03/co-op-bullet-heaven-roguelite-game-the-spell-brigade-launches-april-29-for-ps5-pc) |
| Death Must Die | 【記憶】2023-11 | 截至 2025-07 仍在 EA | >20 個月 | 預告隨大更新逐步漲價 | [Steam](https://store.steampowered.com/app/2334730/Death_Must_Die) |
| Megabonk | 無 EA（【記憶】）| 2025-09-18 | — | — | [SteamDB](https://steamdb.info/app/3405340) |
| BALL x PIT | 無 EA | 2025-10-15 | — | — | [Gematsu](https://www.gematsu.com/2025/12/ball-x-pit-sales-top-one-million-three-free-content-updates-set-for-2026) |

- Halls of Torment 1.0 當天玩家回流（俄文媒體標題：1.0 推出後 Steam 玩家重返）【媒體，2024-09】[rutab](https://rutab.net/b/video-games/2024/09/25/igroki-steam-vernulis-k-halls-of-torment-posle-vyhoda-versii-10.html)（搜尋摘要，只有標題）。

### 【記憶，未查證】（建議查證處：Steamworks Early Access 文件 partner.steamgames.com/doc/store/earlyaccess）
- Valve 的 EA 規則大意：不要對未來做具體承諾；沒有可玩版本不要上 EA；已經做完的遊戲不要上 EA；Steam 上的價格與上市時間不得劣於其他商店；EA 不是募資工具（可信度高，但條文原文未核對）。
- 2025-02 起，EA 遊戲若超過 12 個月沒有更新，商店頁會顯示「上次更新距今多久」的提示（可信度中高）。
- EA 上市與 1.0 上市各有一次曝光機會（1.0 可再次進入新品相關列表）（可信度中）。
- HTMAG 的主張是「EA 上市就是你真正的上市，1.0 很少賣得比 EA 首發好」；具體數據不記得 → 查不到。
- Steam 上架流程：付 Steam Direct 費用後至少等 30 天才能發售；商店頁需以「即將推出」公開至少 2 週（可信度高）。

### 推論
- 【推論】本類型成功作的 EA 多為 9–19 個月，並在 EA 期間持續加內容；兩人、每週 15–20 小時的團隊若進 EA，更新節奏會明顯慢於這些對照組，再加上「12 個月未更新」提示，被貼上棄坑標籤的風險較高。
- 【推論】直接 1.0（小而完整）在 2025 年有 Megabonk、BALL x PIT 兩個成功先例，但兩者的體量與行銷資源都不是本專案可比。
- 【推論】若選 EA：上市時內容量至少要讓玩家願意玩超過 2 小時（退款門檻），並且把 EA 時長控制在自己確定做得完的範圍；漲價應在 1.0 前 ≥30 天完成（否則 30 天漲價冷卻會擋掉 1.0 上市折扣），或先以舊價跑完 1.0 折扣、之後再漲。

### 缺口
- 1.0 首週營收相對於 EA 首週的中位數比例（HTMAG／GameDiscoverCo）：查不到。
- EA 上市時的內容量基準（角色數、關卡數、遊玩時數）：查不到。
- 小團隊 EA 因更新慢被負評轟炸的具體案例：查不到。

---

## 6. 淨收入瀑布：每 US$1 的 Steam 毛營收，台灣開發者實際拿到多少

> **本節沒有任何一項完成搜尋查證。** 下表的規則與比例全部是【記憶，未查證】或【推論】。非專業稅務意見；(d)(f) 兩項必須找會計師確認。

### 重點
在「美國沒有對台灣的所得稅協定、權利金扣繳 30%」的前提下，基準情境約為每 US$1 毛營收入帳 US$0.52（區間 0.47–0.58），尚未扣台灣所得稅。若《美台加速雙重課稅減免法》已生效且扣繳降到 10%，基準約 0.56；該法截至 2026-12 的狀態本次查不到。

### 瀑布各項（全部未查證）

| 項目 | 記憶中的規則 | 模型假設（低／基準／高）| 標記與建議查證處 |
|---|---|---|---|
| (b) 退款與拒付 | Steam 退款條件：購買 14 天內且遊玩未滿 2 小時；常見退款率約 8%–12%（可信度中）| 12%／9%／6% | 【記憶，未查證】store.steampowered.com/steam_refunds；GameDiscoverCo 的退款率調查 |
| (a) VAT／銷售稅／GST | Valve 代收代繳；歐盟、日本、韓國、澳洲、台灣等地為含稅價，美國銷售稅多為外加。佔扣退款後營收的比例，常見說法約 6%–12%（可信度中低）| 12%／9%／6% | 【記憶，未查證】Steamworks 銷售報表說明 |
| (c) Steam 抽成 | 30%（累計營收 US$1,000 萬以上 25%、US$5,000 萬以上 20%，與本專案無關）（可信度高）| 30% | 【記憶，未查證】Steam Distribution Agreement |
| (d) 美國扣繳稅 | 台美無所得稅協定 → 美國來源的權利金扣繳 30%，只針對「美國顧客銷售」對應的分潤；個人填 W-8BEN、公司填 W-8BEN-E，沒有協定可主張時兩者同為 30%（可信度中高）| 美國佔比 40%／30%／20% × 30% | 【記憶，未查證】Steamworks Tax FAQ；IRS Publication 515 |
| (e) 銀行電匯／換匯 | Valve 每月結算、次月底前付款、未達 US$100 遞延到下期；美元電匯，台灣端有匯入手續費與中間行扣款（金額依銀行而定）（可信度中）| 1.5%／0.7%／0.3% | 【記憶，未查證】Steamworks 付款文件；自己的銀行 |
| (g) Steam Direct 費用 | 每款 US$100；該款調整後毛營收達 US$1,000 之後退還（可信度高）| 一次性 | 【記憶，未查證】partner.steamgames.com/doc/gettingstarted/appfee |

### 美台稅務協定／減免法的狀態
- 【記憶，未查證】《United States–Taiwan Expedited Double-Tax Relief Act》：2024-01 曾併入 H.R.7024 在眾議院通過、但在參議院卡關；2025-01-15 以 H.R.33 再次在眾議院通過（423 比 1），之後送參議院。**我最後記得的狀態是尚未完成立法**（可信度中）。
- 【記憶，未查證】法案內容：對「合格台灣居民」把利息與權利金的扣繳率從 30% 降到 10%、股利降到 15%（或 10%）；需總統認定台灣提供對等待遇後才生效。
- **截至 2026-12 是否已立法、是否已生效、適用日期：查不到**（搜尋額度用盡）。建議查證處：congress.gov 的 H.R.33（第 119 屆國會）、美國財政部、台灣財政部新聞稿。
- 【推論】若扣繳率降到 10%，基準情境的入帳比例由約 0.524 升到約 0.558（+3.5 個百分點）。

### 台灣端稅務（簡述；全部【記憶，未查證】，必須由會計師確認）
- 個人海外所得：依《所得基本稅額條例》，同一申報戶全年海外所得達 NT$100 萬才計入基本所得額；基本所得額免稅額自 2024 年度起為 NT$750 萬（之前 NT$670 萬），超過部分稅率 20%，國外已納稅額可在限額內扣抵（可信度高）。
- 性質認定是關鍵且不確定：媒體長期報導國稅局把個人 YouTuber 從境外平台取得的分潤視為海外所得；Steam 分潤能否比照、或會被認定為營利所得／執行業務所得／權利金（中華民國來源所得，併入綜合所得稅 5%–40%），**我沒有查到針對 Steam 的官方解釋**（可信度低，務必確認）。
- 營業稅：2025-01-01 起起徵點為銷售貨物每月 NT$10 萬、銷售勞務每月 NT$5 萬（之前為 8 萬／4 萬）；經常性網路銷售達起徵點應辦稅籍登記（可信度中高）。在國內提供、國外使用的勞務可申請零稅率，但通常要先有稅籍登記與外匯證明（可信度中）。
- 是否需要設立行號或公司：Steamworks 允許個人名義簽約（可信度高）；公司的營利事業所得稅率 20%（可信度高）。該用個人、行號或公司，取決於預期營收與上述性質認定 → 請會計師判斷。
- 台灣玩家在 Steam 的消費，其 5% 營業稅由 Valve（境外電商）代繳（可信度中）。

### 常見的經驗法則
- 【記憶，未查證】開發者社群常說「扣掉退款、稅、Steam 30% 之後，約拿到毛營收的 55%–60%」；我記得 VG Insights、GameDiscoverCo 都用過類似係數，但本次無法給出網址與確切數字。
- 【推論】台灣開發者因 30% 美國扣繳，再少 5–6 個百分點 → 約 47%–58%，基準約 52%（未扣台灣所得稅）。

### 短局遊戲的退款風險
- 【記憶，未查證】Summer of '58 的開發者 2021-08 曾因遊戲全長不到 2 小時、退款率過高而宣布暫停開發（可信度中高）。
- 【推論】倖存者類單局 15–30 分鐘，玩家 2 小時內能玩 4–8 局，足以「玩夠再退」；對策是讓解鎖內容明顯超過 2 小時。

### 缺口
- 本節所有比例（退款率、VAT 佔比、美國營收佔比）的 2025–2026 實測數據：查不到。
- Valve 對台灣個人與公司實際的扣繳作法（開發者自述）：查不到。
- 台灣銀行美元匯入的實際費用：查不到。

---

## 7. 試算範例：毛營收 → 台灣開發者銀行入帳（【推論】；假設見第 6 節，均未查證）

假設 Steam 後台顯示的毛營收（含稅、未扣退款）為 US$10,000。

| 步驟 | 低 | 基準 | 高 |
|---|---|---|---|
| 毛營收 | 10,000 | 10,000 | 10,000 |
| − 退款（12%／9%／6%）| 8,800 | 9,100 | 9,400 |
| − VAT 等稅（12%／9%／6%）| 7,744 | 8,281 | 8,836 |
| − Steam 30% | 5,421 | 5,797 | 6,185 |
| − 美國扣繳（美國佔比 40%／30%／20% × 30%）| 4,770 | 5,275 | 5,814 |
| − 電匯與換匯（1.5%／0.7%／0.3%）| 4,699 | 5,238 | 5,797 |
| **入帳佔毛營收** | **47.0%** | **52.4%** | **58.0%** |
| 約合新台幣（×32.2）| NT$151,300 | NT$168,700 | NT$186,700 |
| 若扣繳率為 10%（減免法生效時）| 51.3% | 55.8% | 60.4% |
| 若完全沒有美國扣繳（對照用）| 53.4% | 57.6% | 61.7% |

- 公式：入帳比例 ＝ (1−退款率) × (1−稅率) × (1−0.30) × (1 − 美國佔比 × 扣繳率) × (1−匯費率)。
- Steam Direct 的 US$100 另計，毛營收過 US$1,000 後退回（【記憶，未查證】）。
- 營收很小時，固定的電匯手續費會吃掉更大比例（例如單月只領 US$100–200 時），模型的百分比會低估損耗。
- 以上尚未扣台灣所得稅。

---

## 8. 損益兩平模型（【推論】）

**公式**
- 每套淨入帳 ＝ 美國牌價 × 實收單價係數 × 入帳比例。
- 所需套數 ＝ 目標金額 ÷ 每套淨入帳。
- 實收單價係數（區域定價＋折扣）：低 0.45／基準 0.60／高 0.75（第 2 節推論，無實測數據）。
- 入帳比例：低 0.470／基準 0.524／高 0.580（第 7 節）。

**每套淨入帳**

| 美國牌價 | 低 | 基準 | 高 |
|---|---|---|---|
| US$4.99 | US$1.06（NT$34）| US$1.57（NT$50）| US$2.17（NT$70）|
| US$6.99 | US$1.48（NT$48）| US$2.20（NT$71）| US$3.04（NT$98）|
| US$9.99 | US$2.11（NT$68）| US$3.14（NT$101）| US$4.34（NT$140）|

**所需套數（低／基準／高情境）**

| 目標 | US$4.99 | US$6.99 | US$9.99 |
|---|---|---|---|
| 回收現金成本 US$700 | 664／447／323 | 474／319／231 | 332／223／162 |
| 回收現金成本 US$1,000 | 948／638／461 | 677／456／330 | 474／319／231 |
| 淨入帳 NT$50 萬（US$15,528）| 14,717／9,902／7,158 | 10,507／7,069／5,110 | 7,352／4,946／3,576 |
| 淨入帳 NT$100 萬（US$31,056）| 29,434／19,803／14,316 | 21,013／14,137／10,220 | 14,703／9,892／7,151 |
| 淨入帳 NT$300 萬（US$93,168）| 88,302／59,408／42,947 | 63,037／42,410／30,659 | 44,107／29,675／21,452 |

- 機會成本（選用）：【記憶，未查證】2026 年台灣基本工資時薪 NT$196。1,000–2,000 小時以基本工資計為 NT$19.6 萬–39.2 萬；基準情境下要回收這筆，US$4.99 需 3,882–7,763 套、US$6.99 需 2,771–5,542 套、US$9.99 需 1,939–3,878 套。
- 這張表假設不同定價的銷量相同，實際上定價越高銷量通常越低；價格彈性查不到，請勿直接用它比較三個價位的優劣。
- 若預算其實是 US$20,000–30,000：現金損益兩平套數約為上表「US$1,000」列的 20–30 倍（US$4.99 基準約 12,800–19,100 套），已超過「NT$50 萬淨入帳」的門檻，風險性質完全不同。

---

## 9. 在地化

> 本節沒有完成任何搜尋。以下除特別註明外皆為【記憶，未查證】或【推論】。

### 重點
團隊自己能做繁中、簡中、英文，這三種語言依記憶已覆蓋 Steam 使用者語言的大約六到七成；其餘語言在 NT$2–3 萬的預算下只買得起 0–1 種專業翻譯，且最新的語言佔比、各作品的國別營收、每字費率都沒能查證。

### 【記憶，未查證】
- Steam Hardware & Software Survey 的語言分布：英文與簡體中文各約佔三成上下（兩者逐月互有高低，簡中偶有異常跳動），俄文約 8%–9%，西班牙文、巴西葡文各約 4%，德文、日文、法文各約 2%–3%，韓文、波蘭文、土耳其文各約 1%–2%，繁體中文約 1%–1.5%（可信度中；**2026-11 的實際數字查不到**，請到 store.steampowered.com/hwsurvey 的 Language 分頁核對）。
- 2025-08 起 Steam 會依使用者語言顯示「該語言的評論分數」（評論夠多時），因此單一語言社群的負評會直接影響該語言使用者看到的評價（可信度中高）。
- 中文玩家因翻譯品質或缺中文而集中負評的案例：2025-09 的 Hollow Knight: Silksong 簡中翻譯爭議，簡中評論一度明顯偏負面，開發團隊承諾改善（可信度高）；更早有 NieR: Automata、Football Manager 等缺中文的案例（可信度中）。
- 專業遊戲翻譯費率的大致量級：每英文字 US$0.08–0.20（日文、韓文偏高，簡中、俄文、巴西葡文偏低）；機翻＋人工審校約 US$0.03–0.06；社群翻譯免費但品質與時程不可控（可信度低，**不是查到的報價**，請向供應商索取 2026 年費率卡）。
- Steam 規定：商店頁可單獨在地化；但「支援語言」只能勾遊戲內實際支援的語言（可信度高）。

### 推論
- 【推論】字數與成本量級：商店頁約 500 字、遊戲文本約 3,000–10,000 字。若以每字 US$0.10 計，5,000 字一種語言約 US$500（已吃掉總預算的 54%–80%）；每字 US$0.06 約 US$300；每字 US$0.03（機翻＋審校）約 US$150。
- 【推論】優先順序：(1) 英文、簡中、繁中自己做；(2) 把商店頁（約 500 字，每種語言約 US$15–100）翻成日文、韓文、俄文、西班牙文、巴西葡文、德文、法文，比翻遊戲全文便宜一個量級；(3) 遊戲內文本盡量少（圖示化、數值化），讓日後加語言的成本維持在每語言 US$100–300。
- 【推論】簡中由台灣團隊自轉時，要處理用語差異（不是只做繁簡字元轉換）；Silksong 的案例顯示簡中玩家對翻譯品質很敏感，而且會反映在評論分數上。
- 【推論】日文不建議用未審校的機翻上架；寧可只翻商店頁並標明遊戲內無日文。

### 缺口（全部查不到）
- 2026-11 Steam 語言調查的實際數字。
- Brotato、Vampire Survivors、Megabonk 等的國別營收／銷量分布（Gamalytic 或開發者說法），特別是中國佔比。
- HTMAG／GameDiscoverCo 對「只翻商店頁」與「翻遊戲本體」效果的數據。
- 各語言在地化投資報酬率的實證。
- 2025–2026 年在地化供應商費率卡。
- 可替代的自查方法（【推論】）：到同類作品的 Steam 商店頁看各語言評論數的比例，當作國別銷量的粗略代理。

---

## 10. 外包價格基準與 AI 生成內容政策

> 本節沒有完成任何搜尋。以下皆為【記憶，未查證】或【推論】。

### 重點
NT$2–3 萬（US$620–930）大約只夠「一張專業主視覺 capsule」加上素材包與免費音效；2025–2026 的實際行情、AI 揭露規定的現行條文、玩家對 AI 美術的反彈案例，本次都沒能查證。

### 【記憶，未查證】
- Steam capsule 主視覺委託：新手畫師約 US$100–400，專做 capsule 的知名畫師約 US$500–1,500 以上（可信度低到中，非報價）。
- 音樂：獨立作曲者常見每分鐘 US$100–500；授權音樂包每包約 US$10–50（可信度低）。
- 音效：Sonniss 每年釋出的 GDC 免費音效包可商用（可信度中高）。
- 像素美術素材包（itch.io 等）每包約 US$5–40；委託則依張數與動畫幀數計價（可信度低）。
- Steam 的 AI 揭露：2024-01 起，Steamworks 內容問卷要求揭露「預先生成」與「即時生成」的 AI 內容，揭露內容會顯示在商店頁；2026-01 Valve 修訂問卷文字，釐清重點是玩家會接觸到的內容（美術、音訊、文字、商店素材），不包含純粹提升效率的開發工具（可信度中高；條文原文未核對；建議查證處：partner.steamgames.com/doc/gettingstarted/contentsurvey）。
- 反彈案例：2025-12 Clair Obscur: Expedition 33 因使用生成式 AI 被 Indie Game Awards 撤銷獎項（可信度高）；2025 年 The Alters 被玩家發現未揭露的 AI 生成文字（可信度中高）；2025 年中有統計稱 Steam 上約 7% 的遊戲、當年新作約 20% 揭露使用生成式 AI（可信度中）。

### 推論
- 【推論】repo 內有 AI 美術提示詞檔，若最終成品含 AI 生成美術，就必須在 Steam 內容問卷揭露，商店頁會出現 AI 揭露區塊；部分玩家與策展人會因此不買或給負評，風險無法量化。
- 【推論】預算排序：capsule 主視覺（決定點擊率）＞ 預告片（可自己剪）＞ 音樂（授權包）＞ 音效（免費庫）＞ 在地化（先只做商店頁）。如果只能委託一項人工繪製的素材，選 capsule。
- 【推論】若預算是 US$20,000–30,000：可同時負擔專業 capsule、委託作曲、預告片剪輯與 5–8 種語言的專業翻譯，但損益兩平門檻同步升高（見第 8 節）。

### 缺口（全部查不到）
- 2025–2026 年 capsule 畫師、作曲、預告片剪輯的實際報價。
- 同規模小團隊的預算分配（開發者事後檢討）。
- Steam AI 揭露規定的現行條文與 2026 年是否再修訂。
- AI 美術對獨立遊戲評論與銷量影響的量化證據。

---

## 11. 第二輪補查結果（2026-12-08，全部為搜尋摘要）

### 11.1 美國扣繳與稅務
- 【媒體/官方】H.R.33：眾院 2025-01-15 通過（423:1）後交參院財委會；對應參院案多稱 S.199（來源間編號略有不一致，FAPA 另提的 S.4259 是別的法案）。一份 2026-09 的指南稱仍在參院財委會、2026-04 的指南稱尚未成為法律；美國商會 2026-11-17 呼籲參院年內通過。[USChamber](https://www.uschamber.com/taxes/u-s-chamber-others-urge-senate-passage-of-u-s-taiwan-double-tax-relief)、[taxesforexpats](https://www.taxesforexpats.com/country-guides/taiwan/us-taiwan-tax-treaty.html)、[RSM](https://rsmus.com/insights/tax-alerts/2025/house-passes-us-taiwan-double-tax-relief-act.html)、[LegiScan](https://legiscan.com/US/bill/HB33/2025)
- 【媒體】台灣財政部 2025 年稱法案仍在參院排審；2026-02 美台對等貿易協定被視為增加動能。台灣官員 2026-06 稱「差最後一步送總統簽名」。[工商時報](https://wantrich.chinatimes.com/news/20251016900259-420501)、[工商時報 2026-06](https://www.ctee.com.tw/news/20260617700108-430104)
- 法案內容（10% 等）本輪未取得原文 → 仍為【記憶，未查證】。
- 【官方】Steamworks Tax FAQ：預扣 0–30%；享協定須 W-8BEN＋TIN。W-8BEN 與 W-8BEN-E 對台灣個人／公司差異本輪查不到。IRS 說明：未提供 W-8BEN 可能被按 30% 或備用預扣。[Steamworks](https://partner.steamgames.com/doc/finance/taxfaq)、[IRS](https://www.irs.gov/node/41571)
- 【論壇/自述】PTT Foreign_Inv 有討論台美協定未生效與「填中國」之說，內容互相矛盾，不採用。
- 【官方/媒體】台灣海外所得 NT$100 萬、基本所得額免稅額 NT$750 萬（2024、2025 年度）；海外所得不會自動出現在國稅局清單、需自行申報；漏報可依稅捐稽徵法第 48 條之 1 自動補報。[eTax](https://www.etax.nat.gov.tw/etwmain/tax-info/understanding/tax-saving-manual/national/individual-income-tax/6xKrvGR)
- 【第三方】KPMG 通報 206：境內創作者對境外平台提供勞務，按境外觀眾比例適用零稅率；境內平台為 5%（核定課稅 1%）；財政部曾就虛擬遊戲商品發布營業稅函釋，內容未取得。僅為類比，非 Steam 解釋。以上均**非專業稅務意見**。

### 11.2 瀑布輸入
- Steam Direct 與付款：見第 0 節發現 7。【官方】
- 退款：GameDiscoverCo 2024 調查 150+ 開發者，平均 10.8%／中位 9.5%；直上 1.0 中位 8%（平均 10.3%）；EA 中位 12.4%（平均 12%）；<US$5 為 8%；評論 90–94%、95%+ 好評者退款 7.2%／7.4%；以單位計。短局個案 21%（2026，開發者自述）。
- 抽成階梯：搜尋摘要稱 30%→25%（US$1,000 萬）→20%（US$5,000 萬），來源間對門檻有分歧，且以單一產品累計；與本專案無關。
- 毛額保留比例的經驗法則 55–60%：出處為二手整理，未見 Valve 官方數字。

### 11.3 EA 與長尾
- 【第三方】GameDiscoverCo/HTMAG 論述轉述：EA 上市當作真正上市；EA 中遊戲平均好評 69%，一般上市 72%，1.0 為 75%（Zukowski 數字，經二手轉述）。1.0 仍有價值（第二次通知、New & Trending、重新定價、EA 評論延續）。反面：GameDiscoverCo 稱 95% 的 EA 遊戲在 1.0 後有小幅評論與銷售提升，另有個案 EA 單位數 50% 在 1.0 後一週賣出。[HTMAG](https://howtomarketagame.com/2023/08/21/estimating-early-access-success/)、[Game World Observer](https://gameworldobserver.com/2023/02/21/early-access-vs-full-launch-why-devs-should-treat-them-equally)、[Game Developer](https://www.gamedeveloper.com/game-platforms/nightmare-reaper-doing-a-1-0-steam-release-the-right-way)
- 【第三方估計】長尾：第 0 節發現 17；另有「首月營收常只佔終身營收約 25% 或更少」的 GameDiscoverCo 說法（口徑為終身）。[GameDiscoverCo](https://newsletter.gamediscover.co/p/what-long-tail-should-you-expect)
- 兩篇數據（2.46 倍與 20–21%）彼此口徑不同（全體遊戲對 EA 畢業遊戲），不可直接合併。

### 11.4 在地化與外包補充
- 【第三方】Steam Page Analyzer：簡中約佔 Steam 24–34%；僅 32% 的中國玩家能接受純英文；建議先做簡中、日、韓，次為巴葡、俄、西、土，再次德、法、繁中、波；可先上簡中商店頁加一行「遊戲內目前為英文」再量測。這是商業部落格，投報數字未獨立驗證。
- 【官方】Steam 完整商店頁／客戶端／API 在地化支援 30 種語言；其他語言可只標遊戲支援。
- 繁中在 Steam 調查的佔比：本輪查不到數字（記憶約 1–1.5%）。

### 11.5 AI
- 條文層級：2024-01 起要求揭露、2026-01 改寫（見第 0 節發現 21）；Valve 的 Tom Giardino 在 Steam Indie Connect 稱不想當工具守門人；Epic 的 Tim Sweeney 主張 Steam 應取消 AI 標籤（時間依來源為 11 月，年份未確認）。2026-01 之後 Valve 是否再修訂：查不到。
- 反彈與風險：第 0 節發現 22；另有 Vapor World（過場動畫替換成 AI）與發行商抱怨 AI 低品質作品塞滿審核佇列（2026-11）。AI 美術對小型獨立遊戲銷量的因果影響：查不到。

---

## 矛盾與不確定

0. **第二輪新增**：(i) H.R.33 的參院對應案編號 S.199 與 FAPA 提及的 S.4259 不一致，後者為另一法案；(ii) 簡中佔比 2026-02 的 54.6% 被稱為抽樣異常，2026-09 的 31.39% 與 2026-10 的跌幅（約 9.4 個百分點）都出自單月摘要，波動極大，不可當穩定值；(iii) 「Chinese 29–34% vs 熱門遊戲擁有者中國 8–11%」口徑不同（調查語言設定 vs 擁有者地理，且中國被低估）；(iv) GameDiscoverCo「首年為首週 2.46 倍」與「首週佔首年 22%–38%」的第三方換算並不一致，已採 2.46 倍；(v) 第一輪記憶中的「Clair Obscur 被撤獎」等反彈案例本輪未查證，已不納入摘要。
1. **最高折扣是 95% 還是 90%**：官方文件摘錄寫 95% [Steamworks](https://partner.steamgames.com/doc/marketing/discounts)（搜尋摘要）；2022 年媒體報導為 90% [NME](https://www.nme.com/news/steam-game-discounts-to-be-capped-at-90-per-cent-3165118)。應以官方現行文件為準；對本專案無實質影響。
2. **折扣冷卻 30 天還是 28 天**：2026 指南與官方摘錄為 30 天 [Steam Page Analyzer](https://www.steampageanalyzer.com/blog/steam-discount-rules-2026)；2022 年報導為 28 天 [PC Gamer](https://www.pcgamer.com/uk/valve-targets-dodgy-discounts-in-new-rules-for-steam-game-sales)。指南稱 28 天是 2023-01 之前的舊規則，但我沒查到 Valve 公告改動日期的原頁。
3. **上市折扣與季節特賣**：一份指南說黑色星期五不豁免折扣冷卻、冬特才豁免；另一份說上市折扣可豁免季節活動冷卻，官方頁面摘錄並不支持後者 [Steamworks 季節特賣](https://partner.steamgames.com/doc/marketing/discounts/seasonalsales)。保守做法：上市日離季節特賣 ≥30 天。
4. **Megabonk 上市價**：SteamDB 為 US$9.99、首發 −15%＝US$8.49 [SteamDB](https://steamdb.info/app/3405340)；有媒體寫「US$5.49 上市」（搜尋摘要未指明是哪一家，可能是地區價或誤植）。採信 SteamDB。
5. **The Spell Brigade 1.0 價格**：一則報導稱漲至 US$12.99，另一則把 US$12.99 寫成上市特價 [VPEsports](https://vpesports.com/featured-news/the-spell-brigade-exits-early-access)、[Niche Gamer](https://nichegamer.com/the-spell-brigade-leaves-early-access-this-month/)。現價未確認。
6. **Brotato 定價**：OzBargain 寫「原價 $7.50」是澳幣，與美價 US$4.99 不衝突（【推論】）；DLC「原價 $5.95」同為澳幣。
7. **區域定價的貨幣數**：Valve 用語是 35 種貨幣＋4 個區域群組 [PCGamesN](https://www.pcgamesn.com/steam/regional-pricing-tools-2026)；另有報導寫 37 種 [Technetbooks](https://www.technetbooks.com/2026/03/valve-steam-pricing-tools-for.html)。
8. **US$4.99 的台幣／日圓價**：工具標示的 Valve 2026-03 建議價為 NT$117、¥655 [Hushcrasher](https://hushcrasher.com/tools/steam-regional-pricing/by-currency)；實際上架遊戲為 NT$102、¥580 [SteamPeaks](https://steampeaks.com/app/3722600/last-term/price-history)。後者可能沿用 2022 年的舊建議價；兩者都不是 Valve 原始表格。
9. **價格趨勢方向**：類型內的熱門作上市價在上移（第 1 節），但 GameDiscoverCo 顯示 Steam 前 50 名新作的中位數在 2023–2025 下降 [GameDiscoverCo](https://newsletter.gamediscover.co/p/are-steam-game-prices-dropping-and)。兩者口徑不同，並不直接矛盾。
10. **美台減免法的現況**：我的記憶停在「眾議院通過、參議院未完成」，無法確認 2026 年是否有進展。這一項對淨收入的影響約 3–4 個百分點。
11. **Steam 分潤在台灣的所得性質**（海外所得或境內來源所得）：沒有查到官方解釋，是台灣端稅負最大的不確定來源。
12. **Halls of Torment 1.0 的漲價與折扣順序**：開發者新聞稿說 1.0 正式價 US$6.66 並有 −25% 上市折扣 [Game Developer 新聞稿](https://www.gamedeveloper.com/press-release/halls-of-torment-will-release-its-1-0-version-on-steam-this-september-24)；但 SteamDB 的最低紀錄是 2024-09-24 的 US$3.74（−25%），那是 US$4.99 的 75%，不是 US$6.66 的 75%（US$4.995）[SteamDB](https://steamdb.info/app/2218750)。【推論】可能是先以舊價打折、折扣結束後才漲到 US$6.66，這也符合「漲價後 30 天不能打折」的規則；未能開頁確認。
13. **Megabonk 的 US$7.49 特價年份**：Steam 頁面摘要只寫「促銷至 1/5」；我依 Notebookcheck「首次跌破 US$8」一文推定為 2025-12 的冬季特賣（【推論】）。

## 查不到的項目

**第二輪後仍未查到（2026-12-08）**：法案內容與生效日、Valve 對台灣的實際扣繳率、W-8BEN vs W-8BEN-E 差異、台灣對 Steam 分潤的所得性質與行號需求、VAT 佔比、台灣銀行電匯費、倖存者類國別營收、DLC 附購率與價格（Vampire Survivors 等）、折扣期銷量佔比、音樂／素材包／音效／預告片報價、機翻簡中／日文的評論受損案例、Valve EA 規則原文、繁中語言佔比。第二輪已補：退款率、Direct 費與付款、EA 對 1.0 論述、長尾倍數、語言調查（2026-09/10）、在地化費率、capsule 價格、AI 揭露與反彈。

**（以下為第一輪清單，其中已補者見上段）因搜尋額度用盡而完全未能查證**
- 美台《加速雙重課稅減免法》／美台租稅協議截至 2026-12 的立法與生效狀態、適用的權利金扣繳率與起算日。
- Valve 對台灣個人（W-8BEN）與公司（W-8BEN-E）的實際扣繳作法；Steam 付款門檻、時程、電匯費用的現行條文；Steam Direct 費用現行條款。
- 台灣財政部／國稅局對境外平台分潤的所得性質、營業稅零稅率、稅籍登記門檻的現行規定。
- 退款率、VAT 佔比、美國營收佔比的實測數據；「淨額約為毛額 50%–60%」經驗法則的出處。
- Steam 語言調查 2026-11 數字；各作品的國別營收分布；在地化費率；HTMAG／GameDiscoverCo 的在地化建議。
- Valve 的 EA 規則原文；EA 首發與 1.0 的銷售對比數據；EA 內容量基準。
- DLC 附購率、長尾營收曲線、折扣期銷量佔比、跨開發者組合包的效果。
- 外包報價；Steam AI 揭露規定的現行條文；AI 美術反彈的量化證據。

**有搜尋但查不到**
- Valve 官方區域建議價完整對照表；US$6.99 檔各幣別價格；RUB／CIS 區價格。
- DRG: Survivor、Soulstone Survivors 的 EA 起始價（搜尋未證實）；20 Minutes Till Dawn 漲價日期；Death Must Die 的 1.0 日期與漲價幅度；The Spell Brigade 現價；DRG: Survivor「Heavy Duty Expansion」價格。
- HTMAG 兩篇定價文章的內文論點。
- 無名團隊定價 ≥US$10 的倖存者類成敗數據；2026 年新熱門作清單。
- 2027 年秋季特賣日期（Valve 標 TBD）、2027 年其他 Next Fest 日期、是否有類型主題 Fest。

## 對本專案的含意（推論）

1. **定價**：2D、小體量、無名團隊的安全區間是 US$4.99–6.99。US$4.99 與 Brotato、Vampire Survivors、20 Minutes Till Dawn 同價；US$6.99 與 Death Must Die、Halls of Torment（US$6.66）同級。US$9.99 以上目前只有 3D／合作／IP 作品站得住。建議以 US$4.99–5.99 上市，內容擴充後再漲 US$1–2。
2. **區域價**：直接用 Valve 2026-03 的「多變數」建議價，手動確認 CNY（US$4.99 約 ¥22）與 TWD（約 NT$102–117）。
3. **折扣排程**：首發 −10%～−15%；上市日離季節特賣 ≥30 天；漲價要在目標特賣前 ≥30 天；第 1 年季節特賣 −20%～−25%，第 2 年起 −30%～−40%。以 2027 年來看，避開 3/18–25、6/24–7/8 前 30 天內上市。
4. **EA 或 1.0**：以這個團隊的工時，傾向「小而完整的 1.0」或「短 EA（6–9 個月、路線圖只承諾做得到的事）」。長 EA 需要的更新頻率超出產能。這一點缺少 HTMAG／GameDiscoverCo 數據支持，建議補查後再定案。
5. **收入預期（第二輪更新）**：每 US$1 毛營收約入帳 US$0.54（0.49–0.58，第 0 節表）；美台減免法截至 2026-11 未生效，不可把 10% 預扣當基準。以下為第一輪舊數字，僅供對照：每 US$1 毛營收約入帳 US$0.52（0.47–0.58）；每套 US$4.99 的遊戲平均約入帳 US$1.6（NT$50）。回收 US$700–1,000 現金成本約需 450–640 套；淨賺 NT$100 萬約需 2 萬套（US$4.99）或 1.4 萬套（US$6.99）。
6. **稅務待辦**：開賣前找會計師確認三件事：(1) Steam 分潤的所得性質與是否適用海外所得 NT$100 萬／NT$750 萬門檻；(2) 是否需要稅籍登記、能否適用零稅率；(3) 美台減免法是否已生效、W-8BEN 該怎麼填。
7. **在地化**：遊戲本體做英文、簡中、繁中；其餘語言先只翻商店頁；遊戲內文字量壓到最低。簡中要做用語在地化，不只是字元轉換。
8. **預算**：NT$2–3 萬優先給 capsule 主視覺，其餘用素材包與免費音效；若使用 AI 生成美術，必須在 Steam 揭露並接受部分玩家反感的風險。
9. **本筆記的可信度**：第 1–3 節可直接引用（仍是搜尋摘要等級）；第 4–10 節只能當成待查清單與模型骨架，數字不可直接寫進對外或決策文件。
