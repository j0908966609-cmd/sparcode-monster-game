# 倖存者類遊戲 Steam 市場與設計研究

| 項目 | 內容 |
|---|---|
| 撰寫日期 | 2026-12-08。文中「今天」「目前」都指這一天。 |
| 用途 | 兩人兼職團隊開發倖存者類（survivors-like／bullet heaven）遊戲的參考文件。之後的方向、規格、行銷、定價決策都先查這份。 |
| 主要讀者 | 之後接手的 AI agent（假設完全沒有前文脈絡），其次是兩位開發者。 |
| 研究範圍 | Steam 上的倖存者類市場（2021–2026）、設計參數、爆款成因、「巨獸背上」混合玩法的對照作品、曝光方法、定價與財務、失敗案例、Godot 技術。必含 Vampire Survivors、Brotato、Halls of Torment、Deep Rock Galactic: Survivor 與 2025–2026 新作。 |
| 團隊假設 | 兩人、兼職、在台灣、合計每週 15–20 人時、Godot 4、Steam 買斷制、實際發售約在 2027 年。到 2027 年底約有 825–1,100 人時可用【推論】。 |
| 預算假設 | 使用者只寫「約 20000-30000」，沒寫幣別。**本報告假設是新台幣 2–3 萬元（約 US$620–930，匯率以 1 美元約 32.2 元估算）**。如果其實是美元，影響見 F-PRC-07 最後一段。 |
| 原型現況 | Godot 4.7.2，單一約 1,200 行的 `main.gd`。3 名英雄、3 種武器、4 種被動、武器上限 5 級、升級 3 選 1、3 種資源（站在資源點旁不動才採集）、白天 45 秒移動堡壘前進、登上 13×3 格甲板會暫停時間來蓋塔與建築、夜晚 40 秒每 10 秒一波敵人衝擊堡壘、主堡被毀即輸、撐到第 10 天獲勝。敵人數量為數十隻，沒有局外成長、沒有音效。堡壘原本設定是巨獸，目前畫成輪式堡壘。 |
| 取代的舊文件 | 專案內的 `玩法研究.md` 內容較淺，以本報告為準。 |

## 研究方法的限制（請先讀）

1. **研究環境打不開網頁。** 網路政策擋掉了 Steam、SteamDB、Gamalytic、How To Market A Game、Reddit 等網站。本報告每一個數字都來自網頁搜尋結果的摘要，**沒有對照原始頁面**。文中的連結是搜尋引擎標示該說法出處的頁面，不代表我讀過那一頁。
2. 因此所有數字都要當成「搜尋摘要層級」的證據。要拿某個數字做重大決定前，請先打開連結核對。優先核對的清單在 U-01。
3. 筆記中標為【記憶，未查證】的內容只是線索，本報告只把它們放在「尚未驗證的問題」一節，不當成發現。
4. 第三方銷量與收入（Gamalytic、Raijin、VGI、SteamPulse、GameMetrics 等）都是模型估計，同一款遊戲的估計常差到 2 倍。來源互相矛盾的地方集中列在附錄 E。
5. 評論數與好評率是不同日期的快照，不同日期的數字不要相減或相除。
6. 完稿後已把內文的數字與標籤逐項對回研究筆記（2026-12-08），修正了 30 多處與筆記不符的地方。這只代表「報告與筆記一致」，不代表筆記與原始頁面一致。

## 標籤說明

| 標籤 | 意思 | 可信度 |
|---|---|---|
| 【官方】 | Valve、開發商或發行商自己公布的數字或規則（多數經媒體轉述） | 高，但銷量數字常含多平台 |
| 【第三方估計】 | 資料站用模型估出的銷量、收入、分布 | 中到低，只看數量級 |
| 【媒體】 | 新聞、評測、訪談報導 | 中 |
| 【論壇/自述】 | 開發者部落格、postmortem、論壇貼文、自報數據 | 中，樣本通常只有一個 |
| 【玩家 wiki】 | 玩家維護的 wiki 上的遊戲參數 | 中，版本可能過期 |
| 【推論】 | 本報告或筆記作者自己的推理，不是來源說的 | 請自行判斷，並看它引用的依據 |

「查不到」表示搜尋過但沒有找到，不代表不存在。

---

## 結論摘要

**一句話：** 這個類型在 2027 年仍然有人買，但新作供給已經暴增，兩人兼職團隊的合理預期是「賺回現金支出，再多一點」，不是賺到薪水。「巨獸背上」的方向建議**修改**，不要照現在的四系統版本做下去。

**七個問題的直接回答**

1. **賺錢機會：** 有機會回本，賺到像樣收入的機率低。Bullet Heaven 標籤在 2026 年 1 月到 9 月 27 日已有 329 款新作（2025 全年 103 款），另有 753 個未發售頁面（F-MKT-03）。類型累計毛收入中位數依來源不同約 US$1,100–6,400，約 10–11% 的作品超過 US$100,000（F-MKT-04）。我對本團隊首年毛收入的推估：下半段 US$0–1,500、中位數 US$1,000–3,000、前 25% US$10,000–25,000、前 10% US$80,000–150,000、前 1–2% 超過 US$1,000,000（【推論】，F-MKT-07）。入帳銀行的金額約為毛收入的 49–58%（F-PRC-05）。
2. **核心與差異化：** 跨作品都不變的是「頻繁的隨機 3–4 選 1 升級」「15–25 分鐘或固定波數的有限單局」「武器在低等級就有質變」「難度階梯」「局與局之間有東西可解鎖」「同屏數量與可讀性的上限管理」（F-DSN-10）。操作方式、單局骨架、欄位玩法、美術風格是差異化。具體參數見 F-DSN-01 到 F-DSN-09，建議預設值見 R-06。
3. **爆款原因：** 有日期和曲線可對的證據只有「實況主或 YouTuber 的單次曝光」，而且只有 Vampire Survivors、Halls of Torment 兩款；Megabonk 只有媒體這樣歸因，日期與曲線查不到。設計品質是必要條件但不足以解釋爆紅。價格、時機大多是事後歸因。IP 與發行商有幫助但不是保險（F-WHY-01 到 F-WHY-08）。
4. **「巨獸背上」：修改。** 理由：(a) 「英雄＋移動城市＋塔＋倖存者升級」這個組合已經被 Monsters are Coming! Rock & Road 做掉，它有發行商和 Game Pass，估計賣了 12–23 萬套，負評集中在內容量少、重複、解鎖太刷（F-HYB-01、F-HYB-02），這正是兩人兼職最補不上的地方；(b) 同時疊塔防與倖存者的新作大多停在「褒貶不一」到「大多好評」（F-HYB-05），表現較好的幾款混合作傾向把第二個系統壓進同一個動作或放到局外（F-HYB-06，這是推論，樣本少）；(c) 四個系統超出約 825–1,100 人時能磨好的量（F-HYB-09）。不建議整個換掉的理由：對照作沒有出現「建造打斷戰鬥」這類否定概念本身的負評，而「在活的巨獸身邊戰鬥」的動作遊戲沒有查到先例（F-HYB-04）。修改內容見 R-01。**會改變這個判斷的情況：** V-01 的對照試玩中塌縮版沒有比純戰鬥版更讓人想再玩一局；或商店頁上線頭兩週願望清單低於 200（V-05）；或有同題材的動作遊戲先上市。
5. **曝光：** 商店頁至少在發售前 6 個月上線；試玩版先公開、累積願望清單後再進 Next Fest（2026-02 的分析中，進場時的願望清單數是收穫的最強預測因子；2026-06 的分析說活動前的動能略勝，F-VIS-05）。公開試玩版之前，先到官方頁確認這不影響 Next Fest 資格（搜尋摘要的文字有歧義，F-VIS-04、U-08）。2027 年 2 月的 Next Fest 已取消，下一屆是 2027-06-14 到 06-21，報名截止 2027-04-25（F-VIS-04）。願望清單對首月銷量的換算近年約 0.22 套（F-VIS-03）。付費廣告每個願望清單約 US$1–2，本預算下不划算（F-VIS-10）。
6. **定價：** 首發 US$4.99–5.99，首發折扣 10–15%（F-PRC-01、R-17）。用 Valve 的區域定價工具，再手動檢查人民幣與新台幣。自己做英文、簡體中文、繁體中文（F-PRC-10）。以新台幣 2–3 萬的現金支出計，US$4.99 定價下約賣 430–570 套回本（基準情境，F-PRC-07）。直接出小而完整的 1.0，或只做 6–9 個月的短 EA（F-PRC-08、R-19）。
7. **失敗原因：** 證據最強的三個依序是「核心不好玩或做不完」「上市時沒有觀眾」「被當成換皮、沒有一眼看懂的鉤子」（F-FAIL-02 到 F-FAIL-04）。對本團隊最大的風險是四個系統同時做（F-FAIL-10）。

**最重要的建議**

| 編號 | 建議 | 信心 |
|---|---|---|
| R-01 | 保留「活的巨獸當移動基地」，把四個系統壓成「戰鬥＋巨獸成長」兩個；拿掉暫停建造的格子與站著不動的採集 | 中 |
| R-03 | 現在就寫下財務預期與停損條件：以首年毛收入 US$1,000–3,000 為基準情境 | 高 |
| R-04 | 範圍上限以約 825–1,100 人時倒推，做小而完整的一局 12–15 分鐘遊戲 | 中 |
| R-06 | 第一個可玩版本採用預設參數表（3 選 1、武器 4 欄、同屏 100–300 隻等） | 中 |
| R-10、R-13 | 預設走「2027 年春上商店頁 → 年中公開試玩 → 10 月 Next Fest → 之後發售」；4 月 25 日前依檢查點決定是否改走 6 月 Next Fest | 中 |
| R-17 | 首發 US$4.99–5.99；內容增加後再漲 US$1–2 | 中 |
| R-20 | 預算分配：Steam 上架費、主視覺圖（capsule）為最大項、音效、保留金；不投放廣告，只做 US$50–100 的診斷測試 | 中 |
| R-22 | 先做效能實驗再做內容；敵人上限先以 100–300 隻設計 | 中高 |

---

## 這份文件怎麼用

**讀者與讀法。** 要做某個決定時，先查下面的對照表找到編號，再跳到該編號讀證據。每個發現都寫了證據、日期、來源連結與反面證據。建議（R）都標了依據的發現編號、信心與不適用情況。

**編號規則。** 編號一旦給定就不重用、不重排。之後更新本文件時只在各系列最後面追加新號；若某條作廢，保留編號並標註「已作廢」。

| 前綴 | 內容 | 對應問題 |
|---|---|---|
| F-MKT-nn | 市場規模與收入分布 | 問題 1 |
| F-DSN-nn | 設計元素與參數 | 問題 2 |
| F-WHY-nn | 爆款成因 | 問題 3 |
| F-HYB-nn | 混合玩法與對照作品 | 問題 4 |
| F-VIS-nn | 曝光與行銷 | 問題 5 |
| F-PRC-nn | 定價、財務、在地化 | 問題 6 |
| F-FAIL-nn | 失敗原因與案例 | 問題 7 |
| F-TECH-nn | Godot 技術 | 技術專題 |
| R-nn | 建議 | |
| U-nn | 尚未驗證的問題 | |
| V-nn | 建議自行驗證的事項 | |

**信心定義（用在建議上）。** 高：有多個獨立來源或官方規則支持，且沒有找到反例。中：有一到數個案例或單一研究支持，或是由多個發現推論而來。低：主要靠推論，或來源互相矛盾。

**要決定什麼 → 看哪些編號**

| 要決定的事 | 發現 | 建議／驗證 |
|---|---|---|
| 升級時給幾個選項 | F-DSN-01 | R-06 |
| Reroll／Banish／Skip 要不要、給幾次 | F-DSN-02 | R-06 |
| 單局長度 | F-DSN-03、F-DSN-11 | R-06 |
| 武器欄與被動欄數量 | F-DSN-04 | R-06 |
| 武器等級上限、進化或融合 | F-DSN-05 | R-06 |
| 升級頻率 | F-DSN-06 | R-06 |
| 同屏敵人數量 | F-DSN-07、F-TECH-02、F-TECH-04 | R-06、R-22、V-03 |
| 局外成長與難度階梯 | F-DSN-08 | R-08 |
| 試玩版、EA、1.0 各要多少內容 | F-DSN-09 | R-09 |
| 要不要保留塔防／建造層 | F-HYB-01 到 F-HYB-10 | R-01、R-02、V-01 |
| 建造要不要暫停、採集怎麼做 | F-DSN-11、F-HYB-02 | R-07、V-02 |
| 巨獸還是輪式堡壘外觀 | F-HYB-03、F-HYB-04 | R-05、V-04 |
| 如果放棄混合玩法，改做什麼 | F-HYB-07、F-HYB-08、F-MKT-08 | R-02 |
| 收入預期與停損條件 | F-MKT-07、F-MKT-08、F-MKT-10 | R-03 |
| 首發價格 | F-PRC-01 | R-17 |
| 區域定價 | F-PRC-03 | R-18、V-11 |
| 折扣計畫與季節特賣日期 | F-PRC-02、附錄 D | R-17 |
| 做哪些語言 | F-PRC-10 | R-18 |
| Early Access 還是直接 1.0 | F-PRC-08 | R-19 |
| 要不要做 DLC | F-PRC-09 | R-19 |
| 毛收入到入帳的比例、損益兩平 | F-PRC-04、F-PRC-05、F-PRC-07 | R-03 |
| 稅務與公司登記 | F-PRC-06 | R-21、V-09、U-12 |
| 商店頁何時上線 | F-VIS-01、F-VIS-12 | R-12 |
| 試玩版何時公開、發售後是否保留 | F-VIS-06 | R-13、V-06 |
| 參加哪一屆 Next Fest | F-VIS-04、F-VIS-05、附錄 D | R-10、R-13 |
| 願望清單目標 | F-VIS-01 到 F-VIS-03、F-VIS-14 | R-14、V-05 |
| 類型節慶與主題特賣 | F-VIS-07 | R-15 |
| 實況主、短影音 | F-VIS-08、F-VIS-09、F-WHY-02 | R-15 |
| 要不要買廣告 | F-VIS-10 | R-16、V-07 |
| 要不要找發行商 | F-VIS-11、F-WHY-06 | R-16 |
| 發售日怎麼挑 | F-VIS-12、F-VIS-13、F-PRC-02 | R-10 |
| 預算怎麼分 | F-PRC-11、F-PRC-13 | R-20 |
| 能不能用 AI 生成美術 | F-PRC-12 | R-21 |
| Godot 效能做法 | F-TECH-02 到 F-TECH-06 | R-22、V-03 |
| 程式架構與測試 | F-TECH-06、F-TECH-10 | R-23 |
| Steam 整合與雲端存檔 | F-TECH-07 | R-24、V-12 |
| Steam Deck | F-TECH-08 | R-24、V-08 |
| 主機版與連線合作 | F-TECH-09 | R-25 |
| 引擎版本 | F-TECH-01 | R-25 |
| 逐項檢查失敗風險 | F-FAIL-02 到 F-FAIL-10 | R-03、R-11 |
| 2027 年每個日期 | 附錄 D | R-10 |

---

## 研究發現

每條發現的格式：編號＋一句話結論 → 證據（標籤、資料日期、連結）→ 反面證據或矛盾。數字全部是搜尋摘要層級（見開頭的限制說明）。

### 問題 1：2027 年在 Steam 上有沒有合理的賺錢機會（F-MKT）

**F-MKT-01　Steam 整體供給持續增加，大多數新作幾乎沒有人玩。**

| 指標 | 數字 | 資料日期 | 標籤與來源 |
|---|---|---|---|
| 2025 年新發售款數 | 20,282 款；其中 608 款（約 3%）達到 1,000 則評論 | 2026-01-27 | 【第三方估計】[HTMAG](https://howtomarketagame.com/2026/01/27/what-the-hell-happened-in-2025/) |
| 2024 年新發售款數 | 18,908 款（SteamDB 的計數，由 GamesRadar 引用；官方年度回顧沒有列款數） | 2025-03 | 【第三方估計，媒體轉述】[GamesRadar](https://gamesradar.com/games/steams-new-game-revenue-is-10x-higher-than-it-was-10-years-ago-but-only-around-200-made-more-than-usd1-million-in-their-first-30-days) |
| 被標為「limited」的新作比例（Kotaku 形容為幾乎沒人玩） | 66%（2020）→ 72%（2022）→ 79%（2024） | 2025 年報導 | 【媒體】[Kotaku](https://kotaku.com/steam-19-000-new-games-limited-pc-valve-unplayed-80-1851738322) |
| 單月發售量 | 3,765 款 | 2026-10 | 【第三方估計】SteamDB 數字，經 [Make Tech Easier](https://maketecheasier.com/valve-cancels-february-next-fest/) 轉述 |
| 同時在線從未超過 10 人的新作比例 | 83%（樣本為 11,127 款遊戲、試玩版與 DLC；統計期間請看原文） | 2026-11 | 【媒體】[Inven Global](https://www.invenglobal.com/articles/29499/83-of-new-steam-releases-failed-to-exceed-10-ccu-highlighting-discoverability-crisis) |

矛盾：各站的年度發售款數口徑不同（是否含試玩版、DLC、免費遊戲），不要跨來源相比。

**F-MKT-02　Steam 全站的收入極度集中：新作毛收入中位數只有數百到一千多美元，前 1% 拿走約 85%。**

| 指標 | 數字 | 資料日期 | 標籤與來源 |
|---|---|---|---|
| 2025 年毛收入超過 US$100,000 的遊戲 | 5,863 款；超過 US$500,000 的 2,395 款（約為 2020 年的 2 倍）。**包含舊作**，Kotaku 批評這個說法有誤導性 | 2026-03-10（GDC） | 【官方】[PC Gamer](https://www.pcgamer.com/gaming-industry/valve-says-over-5000-games-made-over-usd100k-on-steam-last-year)；[Kotaku](https://kotaku.com/the-games-industry-reacts-to-valves-misleading-boast-about-how-more-games-are-making-money-on-steam-2000679108) |
| 新作首 30 天收入 | 500 多款超過 US$250,000（年增 27%）；200 多款超過 US$1,000,000（年增 15%）。以 18,908 款計，前者約 2.6%、後者約 1.1%【推論】 | 2025-03（2024 年度回顧） | 【官方，媒體轉述】[GamesRadar](https://gamesradar.com/games/steams-new-game-revenue-is-10x-higher-than-it-was-10-years-ago-but-only-around-200-made-more-than-usd1-million-in-their-first-30-days) |
| 2025 年新作分布（約 13,000 款） | 65.9% 毛收入低於 US$1,000；約 40% 賺不回 US$100 上架費；47.4% 賣不到 100 套；約 8% 超過 US$100,000 | 2025-10 | 【第三方估計】Gamalytic，經 [PC Gamer](https://www.pcgamer.com/games/with-over-13-000-new-games-on-steam-this-year-so-far-over-a-third-of-them-havent-even-made-enough-to-break-even-on-valves-submission-fee) |
| 新作毛收入中位數 | 2026 年付費新作 US$1,728，連 12 年下降 | 2026-09-01 | 【第三方估計】[Game World Observer](https://gameworldobserver.com/2026/09/01/the-median-revenue-of-games-on-steam-has-been-declining-for-12-consecutive-years) |
| 同上，其他口徑 | 2025 年約 US$249（Gamalytic）；2026-01-01 到 04-22 約 US$290 | 2025-10；2026-04 | 【第三方估計】[games-stats](https://games-stats.com/blog/Steam_in_Q12026/) |
| 2019 年發售作品的終身收入中位數 | US$1,136 | 2022-11 | 【第三方估計】[Game World Observer](https://gameworldobserver.com/2022/11/29/median-indie-game-earnings-steam-barely-over-1000) |
| 集中度 | 前 1% 的遊戲占估計總收入約 84.5% | 2026 | 【第三方估計】[GamesRadar](https://www.gamesradar.com/games/behold-the-whole-history-of-steams-economy-in-one-picture-the-top-1-percent-of-games-earn-84-5-percent-of-estimated-revenue-and-most-games-barely-make-anything/) |

矛盾：2026 年中位數有 US$1,728 與約 US$290 兩種說法，差約 6 倍。筆記的推測【推論】是擷取時間不同：約 US$290 在 2026-04-22 擷取，樣本平均只上架約兩個月（排除免費遊戲後約 US$350）；US$1,728 在 2026-09-01 前後擷取，估算方法也不同。2025 年度回顧的對應數字：查不到。

**F-MKT-03　Bullet Heaven 標籤的新作供給在 2026 年暴增，2027 年上市時的競爭會更擠。**

| 年份 | 帶此標籤的新發售款數 | 備註 |
|---|---|---|
| 2022、2023 | 查不到 | |
| 2024 | 69 | |
| 2025 | 103 | |
| 2026（到 09-27） | 329 | 比 2025 年同期的 65 款多 406%。來源自己承認有「補貼標籤」效應：這個標籤 2026-05 才成為官方標籤 |

- 擷取日 2026-09-27：帶標籤的共 1,318 款，已發售 565 款，未發售頁面 753 個，其中 102 個預定 90 天內發售。【第三方估計】[steampageanalyzer](https://www.steampageanalyzer.com/niches/bullet-heaven)、[同站專文](https://www.steampageanalyzer.com/blog/steam-niches-2026-filling-fastest)
- 2026 年平均每週約 8.5 款帶標籤的新作【推論】（329 款 ÷ 約 39 週）。
- 官方標籤於 2026-05 新增（當次新增 17 個、移除 28 個）。【媒體】[GameWhims](https://gamewhims.com/2026/05/19/valve-steam-tags-update/)
- GameDiscoverCo 稱原作之後三年內約有 600 款倖存者類作品（付費文章，只看到摘要）。【第三方估計】[GameDiscoverCo](https://newsletter.gamediscover.co/p/charting-the-rise-of-vampire-survivors)

矛盾：其他網站統計的帶標籤總數在 951–1,537 款之間，口徑不同。2026 年的增幅有一部分是舊作補上新標籤造成的，真實增幅小於 406%，但小多少查不到。

**F-MKT-04　類型內的收入中位數只有約 US$1,100–6,400；約一成作品超過 US$100,000，約 2% 超過 US$1,000,000。這個類型的命中率仍高於 Steam 平均。**

| 來源 | 樣本 | 累計毛收入中位數 | 超過 US$100K 的比例 | 擷取日期 |
|---|---|---|---|---|
| 【第三方估計】[Steam Revenue Calculator](https://steam-revenue-calculator.com/tags) | 951 款 | US$1,100 | 11% | 快照日不明（2026-12-08 查詢） |
| 【第三方估計】[games-stats](https://games-stats.com/steam/?tag=bullet-heaven) | 1,473–1,536 款 | US$1,200–1,500 | 約 11%；約 2% 超過 US$1M | 快照日不明（2026-12-08 查詢） |
| 【第三方估計】[PureGameStats](https://www.puregamestats.com/genres) | 1,223 款（只算有評論的付費作品） | US$6,400 | 9.6% | 快照日不明（2026-12-08 查詢） |
| 【第三方估計】[steampageanalyzer](https://www.steampageanalyzer.com/niches) | 107 款（2024-01 到 2025-06 發售） | 評論數中位數 75 則 | 13.1% 達 1,000 則評論 | 2026-09-27 |

- 同一來源的對照：Steam 全站評論數中位數 11 則、4.2% 達 1,000 則評論；Bullet Heaven 是 75 則、13.1%。
- 類型內約 65% 的作品達不到 100 則評論【推論】：steampageanalyzer [Action Roguelike 頁](https://www.steampageanalyzer.com/niches/action-roguelike)的子類型表中，Bullet Heaven 樣本 77 款有 35.1% 達 100 則、10.4% 達 1,000 則（2026-09-27 擷取）。上表 107 款樣本的口徑不同；它另有「41.1% 達 100 則」的說法，只在一則搜尋摘要出現，第二次查詢未能確認。
- 類型付費作品價格中位數 US$5.99；US$5–9.99 價格帶的命中率最高（14.3%）。【第三方估計】[steampageanalyzer](https://www.steampageanalyzer.com/niches/bullet-heaven)，2026-09-27

反面與限制：這些都是**累計**收入，不是首年收入；107 款的樣本有倖存者偏差（發售較久的作品才算進去）；各站「淨收入」「毛收入」口徑不同，不能直接比。類型的**首年**收入分布：查不到。

**F-MKT-05　類型的收入高度集中在少數幾款，但分析者認為小團隊做出高品質作品仍可行，只是不再能靠快速出貨賺錢。**

- 到 2025-05，Deep Rock Galactic: Survivor、Vampire Survivors、Brotato 三款占了類型 75% 以上的份額。【第三方估計】[HTMAG 2025-11-12](https://howtomarketagame.com/2025/11/12/the-cycle-of-a-hit-genre/)
- HTMAG 2026-05-19 的判斷：這個類型「對能做出優秀品質的小團隊仍然可行」，但「不再是快速出貨就能賺的類型」；「玩家愛玩 bullet heaven，但不會事先期待它們」，意思是發售前的願望清單偏低，銷量主要靠發售後口碑。【第三方估計】[HTMAG](https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/)
- Jeff Vogel 的看法：Vampire Survivors 賣 US$5，等於替所有模仿者設了價格天花板。【論壇/自述】[Bottom Feeder](https://bottomfeeder.substack.com/p/the-fast-life-and-fiery-death-of)

反面：HTMAG 的「仍可行」主要以 Vital Shell 一個案例支持（F-MKT-08）。

**F-MKT-06　用評論數反推銷量的倍數在 20–60 之間，低價小遊戲可能更低；任何「評論數 × 倍數」的估計誤差都很大。**

| 來源 | 倍數（每則評論對應幾套） | 資料日期 |
|---|---|---|
| 【第三方估計】[GameDiscoverCo](https://newsletter.gamediscover.co/p/how-that-game-sold-on-steam-using)（237 款問卷） | 平均 63、中位數 58；2020 年發售者平均 41、中位數 38 | 日期以原文為準 |
| 【第三方估計】[Gamalytic](https://gamalytic.com/blog/how-to-accurately-estimate-steam-sales) | 約 35；簡單模型只有 21% 的遊戲誤差在 ±10% 內，61% 在 ±30% 內 | 同上 |
| 【第三方估計】[steampageanalyzer](https://www.steampageanalyzer.com/blog/steam-review-to-sales-multiplier) | 2022 年後約 30（20–40） | 同上 |

- 反例：Cozy Space Survivors 首月 128 則評論對 1,608 套，倍數只有 12.6（F-MKT-08）。US$3–10 小遊戲專屬的倍數：查不到。
- 換算【推論】：US$5.99 的遊戲，每則評論約對應 US$100–300 毛收入；但 Cozy Space Survivors 首月只有約 US$29。

**F-MKT-07　本團隊首年毛收入情境表（全部是【推論】）。**

前提：售價 US$4.99–7.99、沒有既有觀眾的兩人團隊、2027 年發售。

| 情境 | 首年毛收入（US$） | 大約對應的評論數 | 白話說明 |
|---|---|---|---|
| 下半段（第 0–50 百分位） | 0 – 約 1,500 | 0 – 約 10–15 則 | 回不了本或剛好回本 |
| 中位數（第 50 百分位） | 約 1,000 – 3,000 | 約 10–30 則 | 賺回現金支出 |
| 前 25%（第 75 百分位） | 約 10,000 – 25,000 | 約 100–200 則 | 相當於 Cozy Space Survivors 的首年 |
| 前 10%（第 90 百分位） | 約 80,000 – 150,000 | 約 700–1,300 則 | 接近 Vital Shell 的一半到全部 |
| 前 1–2% | 1,000,000 以上 | 約 8,000 則以上 | 爆款 |

推估依據：F-MKT-04 的四個類型中位數、約 10–11% 超過 US$100K、約 2% 超過 US$1M、13.1% 達 1,000 則評論。往下調整的理由：那些是累計而非首年數字、樣本有倖存者偏差、新作收入逐年下降（F-MKT-02）、2027 年供給更多（F-MKT-03）、團隊沒有知名度。往上調整的理由：樣本中有很多剛發售的作品，會拉低累計中位數。

用行銷漏斗做的交叉檢查【推論】（見 F-VIS-14）：發售時願望清單約 1,500 個 → 首月約 330 套、首年約 1,050 套 → 以 US$6.99、實收約一半計，首年實收約 US$3,000–3,700（毛收入約為其兩倍）。兩種算法不完全吻合：漏斗算法換算的毛收入約 US$6,000–7,400，比情境表的中位數（US$1,000–3,000）高 2–7 倍，落在中位數與前 25%（US$10,000–25,000）之間。原因是漏斗的前提是發售時已有 1,500 個願望清單，這要 R-14 的目標達成才成立。

**F-MKT-08　校準案例：小團隊的「好結果」是首年一兩萬美元；願望清單只有幾百個的作品首月只賣幾十到三百套。**

| 案例 | 條件 | 結果 | 資料日期與來源 |
|---|---|---|---|
| Vital Shell | 單人、兼職（有正職）、第一款遊戲、Godot、約 15 個月；US$4.79 首發，之後 US$5.99；發售時願望清單 17,826（其中約 6,652 來自 Popular Upcoming） | 約 1,768 則評論、96% 好評（2026-09-27）；估計毛收入 US$190,000–237,000、約 4.4–5 萬套；發售 48 小時同時在線最高 333 | 【論壇/自述＋第三方估計】[HTMAG 2026-05-19](https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/)；[開發者訪談](https://www.fixgamingchannel.com/vital-shell-developer-interview/)；[Raijin](https://raijin.gg/app/3741860/Vital_Shell) |
| Cozy Space Survivors | 單人、Godot、約 650 小時、US$2.99；發售時願望清單 1,696 | 首月 1,608 套、退款 58 套（3.9%）、128 則評論（99%）、US$3,741；首年稅前 US$14,604，作者說實拿約 40%，「全職做的話不夠」。銷售高峰來自 Bullet Heaven 節慶與一位實況主。換算約每小時 US$9【推論】 | 【論壇/自述】[作者部落格](https://simonschreibt.de/?p=10395)；[GamingOnLinux](https://www.gamingonlinux.com/2024/05/the-cozy-space-survivors-post-release-update-has-some-simple-lessons-for-indie-devs)（2024–2025） |
| PUTRID SHOT ULTRA | 願望清單 620 | 3 週 285 套，一年約 840 套 | 【論壇/自述】[postmortem](https://abhisundu.github.io/posts/psupostmortem/) |
| 兄弟檔的第一款雙搖桿射擊 | 願望清單 550 | 一週 40 套，淨收入 US$166；被玩家看成 Vampire Survivors 的仿作 | 【論壇/自述】Reddit r/gamedev 貼文（2024-09，經鏡像站 axebps-redlib.hf.space/r/gamedev/comments/1f8ynlu 取得摘要） |
| Alien Shepherd | 願望清單 80 | 11 套、US$46 | 【論壇/自述】[itch.io devlog](https://volnt.itch.io/alien-shepherd/devlog/351914/release-postmortem) |

- Chris Zukowski 的經驗法則：首月大約要有 250 則評論，否則多半起不來。【媒體】GamesRadar 轉述，日期查不到。
- Vital Shell 的過程數字：Coming Soon 頭兩週 240 個願望清單，平時每天約 9 個；Next Fest 前 4,573、Next Fest 期間 +2,187、試玩預告片 +約 2,264；試玩版遊玩時間中位數 22 分鐘。HTMAG 的解讀是發售前行銷大多只在「銀級」，銷量是發售後靠口碑來的。
- 限制：Vital Shell 的實際銷量查不到，收入是第三方估計，兩個估計值差 25%。「用 Godot」只有一篇部落格提到，Godot 技術筆記沒能獨立確認（Cozy Space Survivors 的引擎也是同樣情況）。定價有兩種說法：首發 US$4.79、2026-01-21 後調為 US$5.99；或牌價一直是 US$5.99、US$4.79 是首發八折價。過程中的願望清單數字出自不同搜尋摘要，彼此沒有對齊，使用前請看原文。

**F-MKT-09　需求面：roguelike 整體仍在成長，但新作能分到的比例在下降；買家國別沒有類型層級的數據。**

- Alinea Analytics 估計 roguelike 類在 Steam 的毛收入 2025 年約 US$4 億，到 2026-05-14 當年已約 US$5 億。【第三方估計】[Tech4Gamers](https://tech4gamers.com/roguelikes-steam-500m-2026/)
- Steam 2026 上半年毛收入 US$111 億，但新作占比從 29%（2024 上半年）降到 27%，再降到 21%（2026 上半年）。【第三方估計】[Alinea Analytics](https://alineaanalytics.substack.com/p/steam-is-having-another-record-year)
- 買家國別：類型層級的數據查不到。全站參考值是美國占擁有者中位數 20.8%、中國 8.4%（GameDiscoverCo，2024-08，經 [Game World Observer](https://gameworldobserver.com/2024/08/07/steam-top-countries-us-china-russia-hit-games)）。個案：Brotato 的中國占比估計 41.6%（[Gamalytic](https://gamalytic.com/game/1942280)，【第三方估計】）；Megabonk 的評論者 52.4% 來自美國（[SteamPulse](https://steampulse.org/game/3405340)，【第三方估計】）。
- Steam Deck 約占硬體調查的 0.83%（2026）。【媒體】[PCGamesN](https://www.pcgamesn.com/steam/linux-users-hardware-survey)

**F-MKT-10　以工時計算，中位數情境的時薪趨近於零；只有進到前 25% 才接近 Cozy Space Survivors 的每小時約 US$9。【推論】**

- 團隊到 2027 年底約有 825–1,100 人時（每週 15–20 人時 × 約 55 週）。
- 中位數情境入帳約 US$500–1,700（毛收入 US$1,000–3,000 × 約 54%，F-PRC-05），除以工時後每小時不到 US$2。
- 前 25% 情境入帳約 US$5,400–13,500，每小時約 US$5–16。
- 所以「合理的賺錢機會」要先定義：如果目標是回收新台幣 2–3 萬現金支出，機率大約一半【推論】；如果目標是兩人的兼職時薪，要進到前 10–25%。

### 問題 2：哪些設計是核心、哪些是差異化，參數各是多少（F-DSN）

**各遊戲參數對照表**（✗＝查不到；資料來自玩家 wiki 與媒體，版本可能過期，擷取於 2026-12）

| 遊戲 | 單局長度與結構 | 升級選項數 | 武器欄／被動欄 | 武器最高級與質變 | 同屏敵人上限 | EA 首發 → 1.0 內容量 |
|---|---|---|---|---|---|---|
| Vampire Survivors | 15／20／30 分鐘軟時限，時間到出現 Reaper | 3（Luck 觸發第 4 個） | 6／6（來源不一致） | 多為 8 級 → 搭配指定被動進化 | 存活 ≥300 隻時停止週期生成（原頁未確認）；寶石超過 400 顆會合併 | 7 角色、22 武器、1 關 → 計畫 24 角色、48 武器、10 關 |
| Brotato | 20 波（每波 20–90 秒）＋波間商店，戰鬥合計約 17.5 分鐘 | 4 | 6 把武器（個別角色為 1 或 12） | ✗（筆記只有未查證的記憶） | 100（超過會移除） | ✗ → 40 多名角色 |
| Halls of Torment | 約 30 分鐘＋頭目 | 3 或 4（評測說法） | ✗ | ✗ | ✗ | 3 關以上、7 名以上角色、12 個以上頭目 → 6 關、11 角色、25 blessings |
| DRG: Survivor | 15–25 分鐘；5 小關，菁英收尾，30 秒撤離 | ✗ | 起始 1 把 | 18 級；6／12／18 級選 overclock | ✗ | 4 職業、40 武器、20 種敵人、3 個 biome → ✗ |
| HoloCure | 20:00 出頭目，之後可無盡 | 4 | 6／6 | 7 級 → Collab（合併後空出一欄） | ✗ | ✗ |
| 20 Minutes Till Dawn | 20 分鐘（可減半） | ✗ | 1 把槍 | 20 級時進化 3 選 1 | ✗ | ✗ |
| Megabonk | 分關計時（約 10 分鐘內找到傳送門）＋頭目 | ✗ | 武器 2 → 4；Tome 4（額外欄位在局外買） | ✗ | ✗ | 沒有 EA；20 角色 |
| BALL x PIT | 分關＋大型頭目 | 3 | 球 4／被動 4 | 3 級 → Fusion／Evolution | ✗ | 沒有 EA；之後每次更新加 8–11 顆球 |
| Vital Shell | 約 20 分鐘到關底頭目 | ✗ | ✗ | ✗ | ✗ | 沒有 EA；前 2 關有 11 把武器 |
| Monsters are Coming! | 約 5–15 分鐘，途中 3 個安全區 | 3（選建築） | ✗ | ✗ | ✗ | 沒有 EA |

主要來源：【玩家 wiki】[VS Level up](https://vampire-survivors.fandom.com/wiki/Level_up)、[VS 條目](https://www.wikiwand.com/en/articles/Vampire_Survivors)、[Brotato Waves](https://brotato.wiki.spellsandguns.com/Waves)、[Brotato Enemies](https://wiki.biligame.com/brotato/Enemies)、[HoloCure Skill](https://holocure.wiki.gg/wiki/Skill)、[HoloCure Collab](https://holocure.wiki.gg/wiki/Collab)、[20MTD 進化](https://20-minutes-till-dawn.fandom.com/wiki/Weapon_Evolutions)、[DRG:S Overclocks](https://deeprockgalactic.wiki.gg/wiki/Survivor:Overclocks)、[Megabonk 武器](https://bloxodes.com/wiki/megabonk/weapons)；【媒體】[PC Gamer（VS 內容量）](https://www.pcgamer.com/vampire-survivors-will-get-9-more-characters-5-new-stages-and-16-new-weapons-before-release)、[Game Developer（HoT 1.0）](https://www.gamedeveloper.com/press-release/halls-of-torment-will-release-its-1-0-version-on-steam-this-september-24)、[Deltia's Gaming（BALL x PIT）](https://deltiasgaming.com/?p=381498)、[XboxEra（MAC）](https://xboxera.com/2025/11/19/monsters-are-coming-rock-and-road-pc-review)；【官方】[Vital Shell 商店頁](https://store.steampowered.com/app/3741860/Vital_Shell)。

**F-DSN-01　升級選項數在所有查得到數據的作品都是 3 或 4。**
證據：VS 3（Luck 觸發第 4 個）、Brotato 4、Halls of Torment 3 或 4、HoloCure 4、BALL x PIT 3、Monsters are Coming! 3（見上表）。反面：Megabonk、DRG: Survivor、Vital Shell 的數字查不到。原型的 3 選 1 落在範圍內。

**F-DSN-02　Reroll、Banish、Skip 的共同做法是「在局外購買、每局有次數上限」；缺少這些工具會被抱怨隨機性。**
- HoloCure 的 Reroll 每買一次加 1 次、每局上限 10 次，Eliminate 每次升級只能用 1 次；VS 新版三種各最多 10 次；Megabonk 有限次數的 Refresh／Skip／Banish。【玩家 wiki／媒體】[HoloCure](https://holocure.wiki.gg/wiki/Skill)、[Gamepur](https://gamepur.com/?p=354223)、[Megabonk 指南](https://gamerblurb.com/articles/megabonk-difficulty-and-duration-guide)
- Monsters are Coming! 發售一週後（1.0.10.0，2025-11-27）補上挑選與 Banish，原因是隨機的解鎖條件讓玩家挫折。【媒體】[Full Cleared](https://fullcleared.com/reviews/monsters-are-coming-rock-road-review/)
- Tower of Babel: Survivors of Chaos（好評率約 78%，2026 年）的玩家抱怨也集中在隨機性（F-WHY-01 後的弱勢案例）。

**F-DSN-03　單局長度集中在 15–25 分鐘；30 分鐘已有「太長」的抱怨，20 分鐘在內容少時也會被嫌長。**
證據見參數表。Halls of Torment 的負評主題包含 30 分鐘單局太長；Vital Shell 最常見的批評是內容少與 20 分鐘偏長（[GameBrain](https://gamebrain.co/game/vital-shell)，【媒體】）。BALL x PIT 開發中途把單局時間減半（[Game File 訪談](https://www.gamefile.news/p/ball-x-pit-x-interview)，【媒體】）。反面：沒有找到開發者公開說明「為什麼是 20 分鐘」的資料。原型目前一局約 14 分鐘（10 天 × 85 秒），在範圍下緣。

**F-DSN-04　武器欄普遍是 4–6 個，被動欄 4–6 個；額外欄位常放在局外成長裡解鎖。**
證據見參數表。原型只有 3 種武器，低於所有樣本。BALL x PIT 與 HoloCure 的「融合後空出一欄」是欄位玩法的差異化做法。

**F-DSN-05　武器都有「質變里程碑」，而且到達質變所需的等級很低（3–8 級）。**
證據：BALL x PIT 3 級後 Fusion／Evolution；HoloCure 7 級後 Collab；VS 多為 8 級後進化；DRG: Survivor 在 6／12／18 級選 overclock；20 Minutes Till Dawn 20 級時 3 選 1。原型的 5 級上限在範圍內，但滿級沒有質變。

**F-DSN-06　升級節奏有兩種型態：計時制大約每 30 秒一次；波次加商店制一局約 20 次。**
- Halls of Torment：評測者形容大約每 30 秒跳一次升級選單【媒體】[TheXboxHub](https://www.thexboxhub.com/halls-of-torment-review/)；一位玩家估計選 3 個技能時，攻擊類 trait 約在 80–85 級點滿，以 30 分鐘換算約每 21–23 秒升一級【論壇/自述＋推論】[Steam 討論區](https://steamcommunity.com/app/2218750/discussions/0/3803903751086779801)
- Brotato 一局約升 20 級（經驗公式為 (Level+3)²，20 級共 4,310 XP），另有 19 次不限時的商店。【玩家 wiki】[Brotato 升級](https://bloxodes.com/wiki/brotato/upgrades)

**F-DSN-07　成功作品都有明確的同屏數量上限與可讀性管理；後期特效遮蔽畫面與掉幀是反覆出現的負評。**
- Brotato 上限 100 隻；VS 在存活 ≥300 隻時停止週期生成、寶石超過 400 顆合併（見參數表）。
- VS 後期特效淹沒畫面，開發者後來加了特效可視度選項。【論壇/自述】[Steam 討論區](https://steamcommunity.com/app/1794680/discussions/0/3787002282763280888)
- Soulstone Survivors 有掉幀抱怨，並為效能修改過機制。【論壇/自述】[Steam 討論區](https://steamcommunity.com/app/2066020/discussions/1/809101253321824919/)
- Halls of Torment 1.0 的更新說明承認後期仍會卡頓（F-TECH-03）。

**F-DSN-08　幾乎所有作品都有局外成長與 5–6 階的難度階梯。**
證據：VS 有 PowerUps；Megabonk 用局外貨幣買欄位；HoloCure 有商店；Brotato 有 Danger 0–5；DRG: Survivor 每個 biome 有 5 個 hazard 等級、共 3 個 biome（[PCGamesN](https://www.pcgamesn.com/deep-rock-galactic-survivor/1-0-launch)，【媒體】）。反面證據：20 Minutes Till Dawn 的評論指出局外成長會把難度壓平。原型沒有局外成長。

**F-DSN-09　內容量：成功作品的 EA 首發大約是「7 名角色、20 多種武器、1–3 關」，1.0 大約是「6 關以上或 10 多名角色」；沒有 EA 的小作品首發更少，並且都被抱怨內容少。**
- 數字見參數表。VS 開發者自估 EA 首發時完成度約 60%。【媒體】[PC Gamer](https://www.pcgamer.com/vampire-survivors-will-get-9-more-characters-5-new-stages-and-16-new-weapons-before-release)
- 內容量是新作最常見的負評：Vital Shell（地圖與機體少）、Soulstone Survivors EA（30 小時就全解鎖）、BALL x PIT（約 20 小時）、Monsters are Coming!（重複）。【媒體】[GameBrain](https://gamebrain.co/game/vital-shell)、[Phenixx Gaming](https://web.phenixxgaming.com/2023/09/13/soulstone-survivors-pc-early-access-review)、[PC Gamer](https://www.pcgamer.com/games/roguelike/ball-x-pit-review)
- 試玩版該放多少內容：沒有直接數據。筆記的建議（2–3 名角色、8–12 種武器、1 關、1–2 個頭目）是【推論】，證據弱。

**F-DSN-10　核心與差異化的分類（【推論】，依據是約 6 款作品的共同點，沒有開發者演講或負評統計可佐證）。**

| 類別 | 元素 | 依據 |
|---|---|---|
| 核心 | 頻繁的隨機 3–4 選 1 升級 | F-DSN-01、F-DSN-06 |
| 核心 | 有限且可預期的單局（15–25 分鐘或固定波數） | F-DSN-03 |
| 核心 | 武器在低等級就有質變里程碑 | F-DSN-05 |
| 核心 | 難度階梯 | F-DSN-08 |
| 核心 | 局與局之間有東西可解鎖 | F-DSN-08、F-DSN-09 |
| 核心 | 同屏數量與可讀性的預算管理（上限、合併） | F-DSN-07 |
| 差異化 | 操作方式（20MTD 手動瞄準、BALL x PIT 手動發射、Megabonk 3D 跳躍、Vital Shell 閃避） | 參數表、附錄 A |
| 差異化 | 單局骨架（Brotato 波次＋商店；DRG: Survivor 採礦＋任務＋撤離；MAC 道路＋安全區） | 參數表 |
| 差異化 | 欄位玩法（融合後空出欄位） | F-DSN-04 |
| 差異化 | 美術鉤子（Vital Shell 的 PS1 風機甲） | F-MKT-08 |
| 非必要（有反例） | 自動攻擊、永久數值成長、30 分鐘單局、升級時暫停 | 上列差異化作品 |

限制：沒有找到「拿掉某個核心元素仍然成功」的反例，也沒有系統性的負評統計，所以「核心」只代表「成功作品都有」，不代表「沒有就會失敗」。

**F-DSN-11　非戰鬥階段：被接受的中斷都是「長度由玩家控制」或「固定的安全點」，內容是配置決策；玩家能忍受多長的建造階段，查不到數據。**
- 有數字的只有 Brotato：19 次不限時商店，夾在 20–90 秒的波次之間。
- Monsters are Coming! 一局有 3 個安全區（採集小遊戲、買建築、休息）；評論沒有抱怨建造打斷戰鬥，抱怨的是重複。【媒體】[TheSixthAxis](https://www.thesixthaxis.com/2025/11/20/monsters-are-coming-rock-and-road-review/)
- Dome Keeper 分成挖礦與防守兩個階段，Thronefall 是白天建造、夜晚守波；兩者的時限秒數查不到。【媒體】[Game Developer](https://www.gamedeveloper.com/business/how-dome-keeper-focuses-on-systems-that-feed-into-one-another)、[TheSixthAxis](https://www.thesixthaxis.com/2023/08/03/thronefall-review/)
- 【推論】原型有兩種中斷疊在一起（升級選單＋登上甲板的暫停建造），估計每分鐘 3–4 次，高於 Halls of Torment 的約每 30 秒一次。

**F-DSN-12　設計層面反覆出現的負評主題。**

| 主題 | 例子 |
|---|---|
| 內容太少、太快玩完 | Vital Shell、Soulstone Survivors EA、BALL x PIT、Monsters are Coming!（F-DSN-09） |
| 局外成長把難度壓平、後期只剩刷 | 20 Minutes Till Dawn 評論；Halls of Torment（刷、後期成長平淡） |
| 玩法不進化、角色差異小 | 多款中小型作品的評論 |
| 隨機性沒有工具可控 | Monsters are Coming!（事後補 Banish）、Tower of Babel |
| 單局需要一段不能中斷的時間 | Halls of Torment 30 分鐘、Vital Shell 20 分鐘 |
| 後期可讀性與效能 | VS、Soulstone Survivors、Halls of Torment、Monsters are Coming!、Wanderburg |

**F-DSN-13　原型與基準的差距（【推論】）。**

| 項目 | 原型 | 基準 | 判斷 |
|---|---|---|---|
| 單局長度 | 約 14 分鐘 | 15–25 分鐘 | 可接受 |
| 升級選項 | 3 | 3–4 | 符合 |
| 武器種類／欄位 | 3 種武器 | 欄位 4–6、首發 20 多種 | 明顯不足 |
| 武器上限 | 5 級、無質變 | 3–8 級、有質變 | 缺質變 |
| 同屏敵人 | 數十隻 | 100–300 隻 | 偏少，視覺上不像這個類型 |
| 局外成長、難度階梯 | 無 | 幾乎都有 | 缺 |
| 中斷頻率 | 兩種中斷疊加 | 一種 | 過高 |
| 採集 | 站著不動 | DRG: Survivor 把採礦做成移動中的動作 | 與類型的「一直在動」衝突 |
| 音效 | 無 | 全都有 | 缺 |

### 問題 3：爆款為什麼成功（F-WHY）

**F-WHY-01　各作品的成功因素：哪些有證據、哪些是事後歸因。**

| 作品 | 設計 | 價格 | 時機 | 實況主與社群 | IP | 發行商 |
|---|---|---|---|---|---|---|
| Vampire Survivors | 品質證據強（BAFTA 2023 最佳遊戲），但同一設計在 itch.io 放了約 9 個月沒人注意 → 必要但不充分 | US$2.99，事後歸因 | 中等：類型開創者 | **最強證據**：2022-01-06 一支 30 分鐘影片後，同時在線從 14 人升到 1,143 人（開發者自己這樣歸因） | 無（反證） | 無（反證） |
| Brotato | 強：官方說明的設計意圖是「倖存者怪潮＋自走棋商店」 | US$4.99，事後歸因 | 中等：搭上 VS 之後的浪潮 | 弱：官方提到實況主但沒有名字或數據 | 無 | 無 |
| Halls of Torment | 中等：3D 預渲染成 2D 的復古畫風 | US$4.99，弱 | 沒有證據 | **強**：2023 年 7 月初 Asmongold 直播後，2023-07-11 同時在線創下 26,061 的高峰 | 無 | 無 |
| DRG: Survivor | 弱到中：主創說創新要壓低 | US$9.99，弱 | 弱 | 查不到 | **中等**：峰值在線超過原作；HTMAG 分析為衍生作效應 | 中弱：發行商就是 IP 持有者 |
| Megabonk | 3D 第三人稱是一眼可懂的鉤子 | US$9.99 | 無 | 中（只有媒體歸因，沒有日期或曲線）：Quin69、Shroud 等實況主與 YouTuber；發售前在 Reddit 依回饋修改 | 無 | 無 |
| BALL x PIT | 打磚塊＋建城的組合 | US$14.99 | 無 | 2025-06 Next Fest 遊玩數第 12 名 | 無 | Devolver Digital |
| Vital Shell | 「比核心公式好約 20%」，沒有疊加類型；PS1 風機甲 | US$4.79 | 無 | 開發者歸功於 Popular Upcoming 與新品榜；發售後口碑 | 無 | 無 |

來源：VS：【媒體】[Vice](https://www.vice.com/en/article/how-vampire-survivors-went-from-obscurity-to-27000-people-playing-at-once)、[PC Gamer（BAFTA）](https://pcgamer.com/vampire-survivors-beats-out-elden-ring-and-god-of-war-to-score-best-game-win-at-baftas)；Brotato：【官方】[1.0 新聞稿](https://www.gamespress.com/Brotato-10-Release)；HoT：【媒體】[AUTOMATON](https://automaton-media.com/articles/newsjp/20230708-255059/)；DRG:S：【第三方估計】[HTMAG 2024-04-08](https://howtomarketagame.com/2024/04/08/how-creating-a-spinoff-for-a-hot-genre-lead-to-success-for-deep-rock-galactic-survivor/)、【媒體】[GamesRadar](https://gamesradar.com/games/fps/deep-rock-galactic-roguelike-dev-says-innovation-for-innovations-sake-is-too-expensive-to-survive-were-a-studio-of-50-people-with-bills-to-pay)；Megabonk：【媒體】[Outlook Respawn](https://respawn.outlookindia.com/gaming/gaming-guides/megabonk-the-3d-vampire-survivors-like-taking-over-steam)；BALL x PIT：【媒體】[Gematsu](https://www.gematsu.com/2025/12/ball-x-pit-sales-top-one-million-three-free-content-updates-set-for-2026)；Vital Shell：見 F-MKT-08。各作品的日期、銷量與團隊資料在附錄 A。

弱勢對照（有 IP 或發行商仍表現普通）：Warhammer Survivors（2026-11-10 發售，約 920 則評論、72%）；Temtem: Swarm（1.0 於 2026-04-02，約 77%，2026-11 月均同時在線 33 人）；Tower of Babel: Survivors of Chaos（約 78%，抱怨隨機性）。【媒體／第三方估計】[DLCompare](https://www.dlcompare.com/gaming-news/warhammer-survivors-reviews-what-critics-and-players-say-90023)

**F-WHY-02　有日期與曲線可對照的觸發事件，只有「單一實況主或 YouTuber 的曝光」，而且只有兩款。**
VS：2021 年 12 月整個月同時在線沒有超過 20 人，2022-01-06 SplatterCatGaming 的影片後一天內升到 1,143 人，2022-02-20 峰值 77,061（[SteamDB](https://steamdb.info/app/1794680/graphs)）。HoT 見上表（2023-07-11 的高峰有日期可對）。Megabonk 只有媒體把成功歸因於實況主與 YouTuber，具體日期與曲線查不到，不算同等級的證據。反面：有日期可對的只有兩個個案，都是事後找到的觸發點；有多少作品被同樣的頻道報導後沒有起來，查不到。

**F-WHY-03　設計品質是必要條件，但不是爆紅的解釋。**
VS 的設計在 itch.io（2021-03-31 上架）與 Steam EA 首月都沒有人注意；Luca Galante 自己說是運氣、不知道為什麼成功（[PCGamesN](https://www.pcgamesn.com/vampire-survivors/creator-roguelike-successful)，【媒體】）。「賭博業背景造就整個設計」的說法只在「開寶箱的演出」這一點被本人確認（[PC Gamer](https://pcgamer.com/vampire-survivors-saved-its-creator-from-working-on-mobile-gambling-games)，【媒體】）。

**F-WHY-04　低價與成功並存，但沒有證據顯示低價是原因；價格大致跟著團隊規模與製作規格走。**
極小團隊 US$2.99–9.99，中大型或有 IP、3D、連線合作的作品 US$12.99–14.99（F-PRC-01）。Megabonk（US$9.99，單人）是小團隊定價較高仍成功的例子，它是 3D。

**F-WHY-05　2025–2026 年成功的新作都有一句話能講完的鉤子，沒有一款是純粹的 2D 換皮。**
Megabonk（3D）、BALL x PIT（打磚塊）、The Spell Brigade（1–4 人連線合作）、Vital Shell（PS1 機甲）。【推論】反面：2026 年沒有找到 Megabonk 等級的新爆款；這是「沒找到」，不是「不存在」。

**F-WHY-06　IP 與發行商有幫助，但不是保險。**
正面：DRG: Survivor 首週 50 萬套、約一個月 100 萬套（【官方】[Game Developer](https://gamedeveloper.com/business/deep-rock-galactic-survivor-grows-to-sell-1-million-early-access-copies)）。反面：Warhammer Survivors、Temtem: Swarm、Pathfinder: Gallowspire Survivors（褒貶不一，559 則）都有 IP（F-FAIL-07）。四款經典中三款是自行發行。

**F-WHY-07　試玩版與 Next Fest 在多款成功作品中出現，但願望清單的數量不足以解釋銷量。**
Brotato EA 前約 40,000 個願望清單（來自試玩版、Going Rogue 活動與 6 月 Next Fest），半年賣破 100 萬；Megabonk 2025-08 約 65,000 個，兩週賣 100 萬；Vital Shell 17,826 個；Halls of Torment 先出免費的 Prelude 試玩版。反面：Megabonk 在 2025-02 Next Fest「有聲量但不算最成功」。

**F-WHY-08　證據的整體限制。**
成功原因幾乎都是媒體或開發者的事後說法。Brotato 開發者本人對成功原因的說明、DRG: Survivor 的實況主數據：查不到。沒有任何來源做過「有做 X 與沒做 X」的對照。

### 問題 4：「巨獸背上」混合玩法要保留、修改還是替換（F-HYB）

**對照作品總表（最接近的排最前；完整版與其餘作品在附錄 B）**

| 類別 | 遊戲 | 團隊／發行 | 發售與價格 | 評價（快照日期） | 銷量訊號 | 主要負評 |
|---|---|---|---|---|---|---|
| 最接近：英雄＋移動城市＋塔＋倖存者升級 | Monsters are Coming! Rock & Road（下稱 MAC） | Ludogram／Raw Fury | 2025-11-20，US$8.99，首日進 Game Pass | 英文 81–82%、全語言約 77%（2026-01） | 【第三方估計】11.9–23.4 萬套，互相矛盾；無官方數字 | 重複、起始內容少、解鎖太刷、後期效能 |
| 移動城堡（進攻型，不是防守） | Wanderburg | Randwerk／Sidekick Publishing | EA 2026-09-08，US$14.99 | 78–80%（2026-09） | 【第三方估計】3.6–19.8 萬套；開發商自稱 3 天 15 萬以上（未證實） | 系統薄、難度陡、沒有永久升級、約 20 分鐘後重複、效能 |
| 巨獸背上的城市（無英雄戰鬥） | The Wandering Village | Stray Fawn | 1.0 於 2025-07-17，US$29.99 | 約 7,600 則、極度好評 | 【官方】EA 期間超過 20 萬套 | 後期重複 |
| 同上，已公布未發售 | The Crab Is Walking | Hypnohead／tinyBuild | 2026-09 公布，2027 年測試 | 無 | 無 | 無 |
| 倖存者 × 採礦（壓成一個動作） | DRG: Survivor | Funday／Ghost Ship | EA 2024-02-14，US$9.99 → 12.99 | 極度好評（英文約 2.4 萬則） | 【官方】200 萬套以上（2026-10；是否含主機，各來源說法不一） | 刷、平衡、效能 |
| 倖存者 × 局外建城 | BALL x PIT | Kenny Sun／Devolver | 2025-10-15，US$14.99 | 約 95%（約 2.66 萬則） | 【官方】200 萬套（2026-08） | 城鎮操作笨拙、約 20 小時內容 |
| 倖存者 × 局內防禦建築 | Achilles: Survivor | Dark Point | 2025 年 | 81–83%（約 1,400–1,600 則） | 【第三方估計】3.7–8.9 萬套 | 查不到 |
| 倖存者 × 塔防（小型新作） | Sineus Arena Survivors、Desperate Place、Sun Down Survivors、Towercore: Survivors 等 | 小團隊 | 2023–2026 | 約 51–74%，或幾乎沒有評論 | 查不到 | 未完成、重複、效能、塔與資源失衡 |
| 極簡日夜防禦（無倖存者層） | Thronefall | Grizzly Games（2 人）自行發行 | EA 2023-08-02 US$6.99；1.0 於 2024-10-11 US$12.99 | 約 96%（約 2.3 萬則，2026-07） | 【官方】超過 100 萬套（2025-02，含其他平台）；【第三方估計】EA 頭兩個月約 31.5 萬、Steam 累計約 56 萬（2026-07） | 短、可預測 |
| 採礦 ↔ 回防 | Dome Keeper | Bippinbits（2 人＋外包，Godot）／Raw Fury | 2022-09-27 | 約 92%（約 2.2 萬則，2026-07） | 【官方】100 萬玩家（2024-09） | 重複、內容量 |
| roguelike 塔防 | Gnomes | Dystopian（2 人，約 10 個月） | 2025-04，US$9.99 | 約 95%（約 1,700 則） | 【論壇/自述】毛收入 US$367,484 | 查不到 |

**F-HYB-01　最接近的對照作 MAC 已經做了「英雄採集＋升級選建築＋移動城市＋塔」這個組合，而且有發行商與 Game Pass。**
- 玩法：英雄採集木、石、金（媒體描述武器會同時打怪與採木），撿經驗寶石，升級時 3 選 1 取得建築；城市持續往終點移動；英雄死亡不算輸，城市被毀才算輸；途中 3 個安全區；成長重心從英雄轉到城市；局外貨幣買全城加成。【官方／媒體】[Raw Fury 新聞稿](https://www.gamedeveloper.com/press-release/raw-fury-announces-tower-survivor-monsters-are-coming-rock-road-and-rpg-hack-and-slash-regions-of-ruin-runegate)、[PC Gamer](https://www.pcgamer.com/games/roguelike/this-brilliantly-strategic-roguelike-challenges-you-to-build-a-whole-city-on-wheels-and-keep-it-one-step-ahead-of-an-unending-horde-of-monsters)
- 開發者自述：最大的挑戰是把倖存者、塔防、城市建造融合，並讓玩家同時管英雄與城市；第一個原型的城市太小。【官方】[Steam 公告](https://store.steampowered.com/news/app/2934220/view/698764742929416235)。開發約 2.5 年。【媒體】[CGMagazine 訪談](https://www.cgmagonline.com/interviews/monsters-are-coming-play-it/)
- 成績：同時在線峰值約 3,470–3,544（2025-11-23），2026-06-29 剩 126；Metacritic 79、OpenCritic 84；平均遊玩 6.4 小時。銷量估計：Raijin 11.86 萬套／US$90.6 萬（2026-07-22），Raijin 另一快照 17.7 萬套／US$127 萬，SteamPulse 引 VGI 21.1 萬套／US$140 萬，GameMetrics 23.4 萬套／US$160 萬。【第三方估計】[Raijin](https://raijin.gg/app/2934220/Monsters_are_Coming)、[SteamPulse](https://steampulse.org/game/2934220)、[GameMetrics](https://gamemetrics.info/game/2934220/monsters-are-coming)、[Steambase](https://steambase.io/apps/2934220)
- 矛盾與缺口：四個銷量估計差到 2 倍；Game Pass 收入不在其中；官方銷量與願望清單查不到。**建造時是否暫停、採集是否要站著不動：查不到**（V-10）。

**F-HYB-02　MAC 的負評集中在內容量與成長設計，沒有找到「建造打斷戰鬥」這類否定混合概念本身的負評。**
- 負評主題：重複、起始武器與塔太少、解鎖條件靠隨機且太刷、主線後難度陡升、後期效能、對塔防玩家來說沒有可以佈陣的「殺戮區」、「像未完成的概念驗證」、DLC 被說是撈錢。【媒體／第三方估計】[Full Cleared](https://fullcleared.com/reviews/monsters-are-coming-rock-road-review/)、[VaporLens](https://vaporlens.app/app/2934220/monsters_are_coming_rock_road/stats/analysis)
- 發售後：一週內補上挑選與 Banish（2025-11-27）；2026-03-10 Districts and Streets；2026-04-22 Road of Fortune 與付費 DLC Power Corrupts；2026-06-02 Endless Road；2026-09-08 DLC Madness Builds。
- 全語言好評率（約 77%）低於英文（81–82%），非英語市場的評價較差【推論，僅方向性】。
- 限制：「沒有找到」某類負評不等於不存在；負評主題來自評測與第三方彙整，不是我讀過的評論原文。「Ludogram 將停止內容更新」的說法只有單一來源，未證實。

**F-HYB-03　Wanderburg 證明「會動的城堡」有買氣，但它是進攻型（玩家駕駛城堡撞敵人），而且輪式城堡的外觀已被它和 MAC 占用。**
EA 2026-09-08，首發 35% 折扣，目標 2027 年第 2 季 1.0；同時在線峰值 8,834–10,550；好評率 78–80%（英文 1,329 則、全語言約 3,400–3,600 則）。【第三方估計／媒體】[Raijin](https://raijin.gg/app/3624140/Wanderburg)、[GamingOnLinux](https://www.gamingonlinux.com/2026/09/castles-on-wheels-and-legs-built-for-destruction-wanderburg-is-explosive-fun/)。矛盾：銷量估計從 3.6 萬（2026-09-13 的舊快照）到 19.8 萬不等。它上市才 3 個月，後續走勢未知（U-20）。

**F-HYB-04　「巨獸背上」的題材已有城市建造遊戲，但沒有查到「巨獸＋動作／倖存者」的作品。**
- The Wandering Village：Kickstarter 約 US$15 萬；EA 兩天賣 5 萬、EA 期間超過 20 萬。【官方／媒體】
- Beyond These Stars（太空鯨背上的城市建造，Hooded Horse，2026-10-16，US$29.99）：發售前 25 萬願望清單，早期 117 則評論中 71% 好評。
- The Crab Is Walking：在巨蟹背上的 roguelite 城市建造＋自動戰鬥，有沒有可操作的英雄不明。【媒體】[Gematsu](https://www.gematsu.com/2026/09/tinybuild-and-hypnohead-announce-roguelite-city-builder-the-crab-is-walking-for-pc)
- The Walking Tower（Steam app 2716440）：有頁面、沒有日期。
- 限制：「沒有動作類先例」只來自一輪搜尋，不能證明不存在。

**F-HYB-05　同時疊「倖存者＋塔防／守基地」的新作，大多停在褒貶不一到大多好評，或幾乎沒有評論。**
Sineus Arena Survivors（2026-06-22，約 74%，758–1,119 則；未完成、重複、效能）；Desperate Place（2025-04-22，褒貶不一，249 則；塔與資源失衡）；Sun Down Survivors（2023 年，約 51%，194 則）；Outpost: Infinity Siege（43.5%，4,179 則）；Towercore: Survivors（0–3 則）；Lone Tower、Swarmhold（0 則）。例外：They Are Coming（US$2.99，91%，322 則）、Emberward（97%，約 3,095 則，但沒有英雄）、Achilles: Survivor（81–83%）。來源見附錄 B。限制：這類混合作的失敗率與收入中位數沒有系統性統計（U-03）。

**F-HYB-06　表現最好的混合作都把第二個系統壓進同一個動作或放到局外，而不是在局內並列兩套玩法。【推論】**
依據：DRG: Survivor 把採礦做成移動與戰鬥的一部分；BALL x PIT 的城鎮在局與局之間（且被 AOL 評為「極度笨拙」）；Thronefall 只有白天放建築、夜晚戰鬥兩個極簡動作；Dome Keeper 是兩個清楚分開的階段。MAC 把成長軸集中在城市。反面：樣本少，而且這些作品的成功也有其他原因（IP、發行商、開發者頻道）。

**F-HYB-07　相鄰類型裡，兩人團隊的最好成績出現在「極簡防禦」與「roguelike 塔防」，但塔防標籤的整體命中率比 Bullet Heaven 低。**
- Thronefall：EA 前 20 萬以上願望清單；開發者說 2022-06 的 Next Fest 試玩版加 YouTuber 是關鍵，時間多花在極簡化、打磨與尋路；其中一位開發者之前做過約 100 款小遊戲。【第三方估計／媒體】[GameDiscoverCo](https://newsletter.gamediscover.co/p/deep-dive-how-thronefall-went-minimal)、[GamesMarkt](https://www.gamesmarket.global/indie-hit-thronefall-sells-over-one-million-copies-588b03986d04328e71544cbcb1d1b454/)
- Dome Keeper：發行商 Raw Fury 的執行長說發售約一天毛收入約 US$100 萬（2022-09-30）；發售前的願望清單數：筆記沒有記錄。【官方自述，經 HTMAG 轉述】[HTMAG](https://howtomarketagame.com/2022/10/17/how-dome-keeper-achieved-a-million-dollar-launch/)
- Gnomes：發售時 14,510 個願望清單，聯絡了超過 1,000 位創作者。同一組開發者做的倖存者類 Sea of Survivors 有 412 則評論（極度好評級距），媒體說它沒有找到動能；這只是相對 Gnomes 的落差，不能當成失敗案例。【論壇/自述】[HTMAG 2025-08-13](https://howtomarketagame.com/2025/08/13/gnomes-tower-defense-with-10-month-dev-time-hits-367484/)
- Sir, We Have an Orc Problem：2 人、約 4 個月、放置加塔防；發售時 15 萬願望清單，24 小時 US$361,657。【論壇/自述】[HTMAG 2026-08-18](https://howtomarketagame.com/2026/08/18/the-week-of-the-golden-age/)
- 基準率：Tower Defense 標籤新作 535（2024）、548（2025）、652（2026 到 09-27）；只有 3.5% 達 1,000 則評論（Steam 全站 4.2%、Bullet Heaven 13.1%）；評論數中位數低於 10；帶 Base Building 子標籤的命中率 21.2%。HTMAG 的看法是純塔防需要多一層深度。【第三方估計】[steampageanalyzer](https://www.steampageanalyzer.com/niches/tower-defense)，2026-09-27
- 續作衰退的例子：Wall World（2 個月 20 萬套）對 Wall World 2（2025-11-11，估 4.6 萬套、73%）。
- 限制：這些成功案例是事後挑出來的；Thronefall 與 Dome Keeper 都有特殊曝光來源（開發者頻道、Raw Fury）。

**F-HYB-08　HTMAG 對 Vital Shell 的分析明確反對疊加類型。**
原文意思：Vital Shell 把核心公式改進約 20%，沒有犯「約會模擬＋恐怖＋Vampire Survivors＋賽馬」這種疊類型的錯。【第三方估計】[HTMAG 2026-05-19](https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/)。反面：BALL x PIT、DRG: Survivor、MAC 都是混合作且賣得好；差別在混合後系統數量有沒有變多（F-HYB-06）。

**F-HYB-09　原型的四個系統（戰鬥、塔防建造、移動堡壘、日夜循環）超出團隊可用工時能磨好的量。【推論】**
到 2027 年中約有 420–560 人時，到 2027 年底約 825–1,100 人時。對照：Cozy Space Survivors 是刻意做小的單系統遊戲，用了約 650 小時（F-MKT-08）；MAC 用了約 2.5 年的工作室時間，仍被說內容少；Thronefall 的開發者說打磨與尋路最花時間。

**F-HYB-10　三個選項的證據權衡（【推論】）。**

| 選項 | 支持的證據 | 反對的證據 |
|---|---|---|
| 保留（照原型四系統做） | MAC 與 Wanderburg 顯示題材有買氣（F-HYB-01、F-HYB-03） | 組合已被 MAC 占用；MAC 的弱點是內容量，團隊更補不上；工時不足（F-HYB-09）；同類小型新作評價差（F-HYB-05）；中斷頻率過高（F-DSN-11） |
| 修改（留巨獸與移動基地，系統壓成兩個） | 壓縮系統的混合作表現最好（F-HYB-06）；活的巨獸加動作沒有先例（F-HYB-04）；純倖存者需要一眼可懂的鉤子（F-WHY-05） | 修改後的版本沒有任何市場數據；結構會更接近 MAC；信心只有中等 |
| 替換（改做純倖存者或純防禦） | HTMAG 反對疊類型（F-HYB-08）；Vital Shell 與 Gnomes 的成績（F-MKT-08、F-HYB-07） | 純倖存者每週約 8.5 款新作（F-MKT-03），沒有鉤子就是換皮（F-FAIL-04）；塔防標籤命中率只有 3.5% |

本報告的判斷是**修改**，內容在 R-01，備案在 R-02。

### 問題 5：小預算團隊怎麼在 Steam 上被看見（F-VIS）

**基準總表**

| 指標 | 數值 | 資料日期 | 標籤與來源 |
|---|---|---|---|
| 商店頁上線頭兩週的願望清單（新版分級） | 0–20 弱；21–200 差；201–1,000 好；1,000 以上強 | 2026-06 | 【第三方估計】[HTMAG](https://howtomarketagame.com/2026/06/25/archive-how-many-wishlists-should-i-have-when-i-launch-my-game/) |
| 同上（舊版四分位） | Bronze 23–68；Silver 79–441；Gold 134–1,575；Diamond 426–4,275 | 2021-12 | 【第三方估計】[HTMAG benchmarks](https://howtomarketagame.com/benchmarks/) |
| 每週自然新增願望清單 | Bronze 0–40；Silver 15–120；Gold 100–700；Diamond 300–3,000 | 2022 | 同上 |
| Popular Upcoming 門檻 | Valve 沒公布。抽樣中位數 13,270（第 30 百分位 8,470、第 70 百分位 20,000）；舊說法 7,000；另有單一來源說約 100,000 | 2026-06 | 【第三方估計】[Trapster](https://www.trapster.gg/blog/steam-popular-upcoming) |
| Personal Calendar | 2026-10-23 上線；要有公開的 Coming Soon 頁與**明確發售日**；約 8,000 個願望清單起（二手估計，出處未確認） | 2026-10 | 【媒體＋第三方估計】[Neowin](https://www.neowin.net/news/valve-launches-steam-personal-calendar-for-enhanced-game-recommendations/) |
| 願望清單 → 銷量（每個願望清單賣幾套） | 2023–2025 年發售：首月 0.22、六個月 0.43、一年 0.7；2020–2022 年發售：0.45／0.82／0.99 | 2026-10-13（160 款問卷） | 【第三方估計】[HTMAG](https://howtomarketagame.com/2026/10/13/wishlist-inflation-is-real-but-they-are-still-important/) |
| 首週轉換（願望清單超過 25,000 的遊戲） | 中位數 0.15；售價超過 US$10 者 0.10；沒有看到下降 | 2025-10 | 【第三方估計】GameDiscoverCo，經 [Flockbay](https://flockbay.com/blog/wishlist-conversion-rate/) |
| Next Fest 新增願望清單 | 2026-02 問卷中位數 806（第 70 百分位 1,839、第 95 百分位 13,461）；2026-06 依進場數：少於 1,000 → +322，1,000–10,000 → +1,006，10,000–99,000 → +5,215；「真實中位數」約 200；2026-10 全體中位數約 +125（無出處） | 2026 | 【第三方估計】[HTMAG](https://howtomarketagame.com/2025/03/26/benchmarks-how-many-wishlists-can-i-get-from-steam-next-fest/)、[Sakujo Data](https://www.sakujodata.com/reports/steam-next-fest-june-2026)、[HTMAG 2026-10-21](https://howtomarketagame.com/2026/10/21/how-sloppy-is-the-october-2026-steam-next-fest/) |
| Next Fest 參加款數 | 2026-06 約 4,244–4,400；2026-10 約 6,942–7,300 | 2026 | 同上 |
| 試玩版遊玩時間中位數 | 14 分鐘（第 30 百分位 10、第 70 百分位 22）；依收入層級為 7／18／38／65 分鐘 | 2022-10 | 【第三方估計】[HTMAG](https://howtomarketagame.com/2022/10/26/what-is-a-good-median-play-time-for-a-demo-benchmark/) |
| 試玩玩家 → 願望清單 | 約 19–20%（二手轉述，歸給 HTMAG 但未在原站確認）到 24.5%（HTMAG 文中的單一案例）；5–10%（座談會說法）；15–37.5%（廠商說法） | 2024–2026 | 【第三方估計】[HTMAG 2026-06-30](https://howtomarketagame.com/2026/06/30/nobody-plays-demos-and-that-is-ok/) |
| 商店頁轉換 | 造訪 → 願望清單中位數 8–12%；主視覺圖點擊率 2–4% | 2026-03（單一商業部落格） | 【第三方估計】[steampageanalyzer](https://www.steampageanalyzer.com/blog/steam-store-page-conversion-benchmarks) |
| 廣告每個願望清單成本 | Reddit US$1.1–1.94（個案）；指南說 US$0.5–2，超過 US$3 就停；Meta、TikTok 的可靠數字查不到 | 2024–2026 | 【論壇/自述】[Game World Observer](https://gameworldobserver.com/2024/05/31/paid-ads-steam-wishlists-this-grand-life-2-case-study)、[Danchi Days](https://buttondown.com/melodicambient/archive/danchi-days-3600-wishlists-through-reddit-ads-was) |
| 單支創作者影片帶來的願望清單 | 約 513 個（Positech 個案）到約 7,000 個（267 萬訂閱頻道的個案） | 日期不明 | 【論壇/自述】[Positech](https://www.positech.co.uk/cliffsblog/?p=6099)、[HTMAG](https://howtomarketagame.com/?p=3248) |
| 發行商條款 | Raw Fury 公開條款：預付款加 15% 全額回收後 50／50 分；開發者通常保留 53–55% 以上；平均預付 US$674,800（偏大型合約） | 2025 | 【媒體】[PC Gamer](https://pcgamer.com/what-a-good-and-bad-indie-game-publishing-deal-looks-like)、[GameDev Reports](https://gamedevreports.substack.com/p/voyer-law-publishing-agreements-in) |

**F-VIS-01　商店頁上線頭兩週拿到 201–1,000 個願望清單算「好」；商店頁應至少在發售前 6 個月上線。**
分級見總表。HTMAG 建議商店頁至少提早 6 個月（最好 1 年）公開。Vital Shell 頭兩週只有 240 個、平時每天約 9 個，最後發售時 17,826 個（F-MKT-08），所以頭兩週的數字不是定局。矛盾：「發售時願望清單」的分級有三組互不相容的數字（附錄 E）。

**F-VIS-02　Popular Upcoming 的實際門檻已高於舊說的 7,000；Personal Calendar 是 2026 年新增的曝光位置，條件是設定明確發售日。**
數字見總表。Valve 在 2026-06 把 Popular Upcoming 的時間窗改成約一個月。Vital Shell 發售時的 17,826 個願望清單中約 6,652 個來自 Popular Upcoming。三個門檻數字互相矛盾（7,000、13,270、100,000），Valve 沒有公布。

**F-VIS-03　近年每個願望清單換到的首月銷量約 0.22 套，是 2020–2022 年的一半；但另一份資料說沒有下降。**
數字見總表。矛盾：HTMAG 樣本是讀者問卷；GameDiscoverCo 只看願望清單超過 25,000 的遊戲。另有 GameDiscoverCo 2024 年約 420 款的首週中位數 10.5%（第 25 百分位 4.8%、第 75 百分位 26%）。US$5–10 價格帶專屬的轉換率：查不到。Halls of Torment 自報 EA 期間總轉換率 50–70%，是遠高於中位數的個案。

**F-VIS-04　Next Fest：2027 年 2 月場已取消；下一場是 2027-06-14 到 06-21；10 月場「計畫中」但日期未公布；一款遊戲只能參加一次。**
- Valve 於 2026-11-30 宣布取消 2027 年 2 月場，原因是送審量暴增。【官方，媒體轉述】[VideoCardz](https://videocardz.com/newz/valve-cancels-february-2027-steam-next-fest-following-surge-in-game-submissions)
- 6 月場報名截止為 2027-04-25 23:59（太平洋時間）；不保證錄取；發售日必須在 06-21 之後；Valve 會在 2027 年初公布改版細節。【官方，搜尋摘要】[Steamworks 6 月場頁面](https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest/june_2027)、[Steamworks 公告](https://steamcommunity.com/groups/steamworks/announcements/detail/668369251018480125)
- 想進媒體預覽名單，試玩版要在活動前至少 10 天公開。【官方】[Next Fest 說明](https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest)
- 不確定：報名截止日在筆記中只有單一來源。資格的搜尋摘要有一句「先前已公開的 demo／序章不算」，可以讀成「已公開的試玩版不算已發售，不影響資格」，也可以讀成「已公開過的試玩版不能參加」。前一種讀法與上一條「媒體預覽要求試玩版在活動前 10 天公開」一致，可能性較高【推論】，但確切文字沒有對過原文。這會決定 R-10 與 R-13 的做法，公開試玩版之前必須先確認（U-08）。

**F-VIS-05　Next Fest 的收穫主要取決於進場時已有多少願望清單；進場不到 1,000 個的典型收穫只有約 300 個。**
2026-02 的分析中，進場願望清單數是最強預測因子（Spearman 相關 0.825）。2026-06 的分析顯示約 4% 的遊戲拿走近 70% 的新增量。數字見總表。矛盾：2026-06 的分析說「動能」略勝「基數」；三個中位數（806、約 200、約 125）口徑不同，問卷樣本偏向積極的開發者。2026-10 場參加數暴增並出現大量低品質與 AI 生成作品的批評。

**F-VIS-06　試玩版：可以有獨立商店頁與獨立評論；第一次開放時會通知願望清單用戶；試玩版會出現在新品榜。有建議不要把 Next Fest 當成試玩版首次亮相。**
- 規則（2024-07 起，之後沒有查到變更）：獨立頁面為選用；試玩版要有獨立頁面才能有評論；每個 App ID 的通知有 2 週冷卻。【官方】[Steamworks Demos](https://partner.steamgames.com/doc/store/application/demos)
- 發售後是否保留試玩版：HTMAG 2026-02-02 說一個月內看不出能見度差異；2021 年的舊建議是永久保留。兩者矛盾。
- Vital Shell 試玩版的遊玩時間中位數 22 分鐘，落在總表的第 70 百分位。

**F-VIS-07　類型節慶存在，但 2027 上半年 Valve 的主題節慶清單裡沒有適合的場次。**
- Valve 的 Bullet Fest：2026-06-08 到 06-15，是主題特賣，明確涵蓋 survivor-like，約 2,700 款參加。【官方】[Steamworks](https://partner.steamgames.com/doc/marketing/upcoming_events/themed_sales/bullet_2026)
- 社群主辦的 Bullet Heaven Festival 4.0：2026-12-03／04 到 12-10／11，Human Qube Games 與 Erabit 主辦，530 多個開發者，報名已於 2026-09 截止。【媒體】[機核](https://www.gcores.com/articles/223114)、[Steam 活動頁](https://store.steampowered.com/sale/BulletHeaven4)
- Cozy Space Survivors 的銷售高峰之一就來自這個社群節慶（F-MKT-08）。
- Valve Tower Defense Fest：2026-03-09 到 03-16。2027 上半年清單中最接近的只有 RTS Fest（05-10 到 05-17）。
- 2027 年的 Bullet Fest、Tower Defense Fest、Bullet Heaven Festival 5.0：都還沒公布（U-09）。完整日期見附錄 D。

**F-VIS-08　創作者曝光是證據最強的爆紅觸發點（F-WHY-02），但單支影片的收穫差距極大，而且沒有可靠的頻道名單。**
數字見總表。群發冷信回應率低，建議手動挑選做這個類型的頻道；Gnomes 聯絡了超過 1,000 位創作者（F-HYB-07）。2025–2026 年專做這個類型的頻道清單：查不到（U-10）。

**F-VIS-09　短影音與網頁試玩只有個案，觀看數與願望清單不成比例。**
個案：450 萬次觀看約換到 10,000 個願望清單；另一例 71.5 萬次觀看換到 13,000 個。【論壇/自述】[Game Developer](https://www.gamedeveloper.com/game-platforms/from-400-to-20-000-wishlists-with-1-video-how-tiktok-can-make-your-game-go-viral)。itch.io 或網頁試玩也只有個案（例如 Gamblers Table 約 3 週 10,000 個願望清單）。沒有中位數或失敗案例的統計。

**F-VIS-10　付費廣告在這個價位不划算：每個願望清單約 US$1–2，高於它能帶回的收入。**
【推論】以 US$6.99、首月每個願望清單 0.22 套計，首月打平的成本上限約 US$0.8，以一年 0.7 套計約 US$2.4。US$300 大約只能買到 150–300 個願望清單。另外 Steam 的 UTM 追蹤只歸因到約 24% 的實際效果，所以小額測試的數字會低估。

**F-VIS-11　發行商：沒有證據顯示發行商能改善低價小遊戲的結果；發行商看的是每日自然新增願望清單。**
條款見總表。2026 年沒有查到倖存者類小作品的簽約案例。MAC 與 Dome Keeper 都是 Raw Fury 發行；Vital Shell、Megabonk、Thronefall 都是自行發行。行動版與主機版另有專門的移植發行商（Erabit、Seaven Studio），那是成功之後的事。

**F-VIS-12　發售機制：新品榜（New & Trending）只在 1.0 發售時計算、每個國家各自排名，每週約 5–10% 的新作能上榜。**
- 【第三方估計】[GameDiscoverCo](https://newsletter.gamediscover.co/p/how-does-steams-new-and-trending)
- 主視覺圖規則：基本 capsule 上只能放遊戲名稱或標誌。【官方】[Steamworks](https://partner.steamgames.com/doc/store/assets/rules)
- 發售日與季節特賣至少相隔 30 天，才能參加該次特賣（F-PRC-02）。HTMAG 2026-02-18 主張在熱鬧的活動期間發售反而有利，證據不一致。

**F-VIS-13　2026 年的 Steam 規則變動，會影響時程。**

| 變動 | 內容 | 日期與來源 |
|---|---|---|
| 送審清單 | 送審前必須透過 Steam 實際遊玩版本至少 5 分鐘、至少 5 張遊戲畫面截圖；審核最長 12 天（原本 3–5 天） | 2026-11，【媒體】[Windows Report](https://windowsreport.com/steam-introduces-new-game-release-checklist-as-reviews-take-up-to-12-days/) |
| 每日／週末／週中特惠 | 手動排程的特惠位在 2027 年初退役 | 2026-09-29，【媒體】[Mixed News](https://mixed-news.com/en/valve-retiring-steam-weekend-midweek-daily-deals-early-2027/) |
| Popular Upcoming | 時間窗改為約一個月 | 2026-06 |
| Personal Calendar | 新增 | 2026-10-23 |
| EA 遊戲 | 可以顯示預定的 1.0 日期 | 2026-02 |
| Bullet Heaven 標籤 | 成為官方標籤 | 2026-05 |
| Next Fest | 2027 年 2 月場取消，改版細節 2027 年初公布 | 2026-11-30 |

**F-VIS-14　本團隊的現實漏斗（【推論】；沒有任何來源直接給出這種團隊的百分位）。**

| 階段 | 估計新增願望清單 | 依據 |
|---|---|---|
| 商店頁上線頭兩週 | 約 30–400 | 總表的 Bronze 到 Silver |
| 之後約 40 週的自然累積 | 約 200–1,200 | 假設每週 5–30 個 |
| 試玩版上線加創作者聯絡 | 0 到約 2,000 | 沒有基準，取決於有沒有頻道願意做 |
| Next Fest | 約 100–1,000 | F-VIS-05 |
| 主題或社群節慶 | 0 到約 1,000 | 沒有基準 |

| 發售時願望清單 | 估計值 | 換算首年銷量（× 0.7） |
|---|---|---|
| 第 25 百分位 | 約 400–800 | 約 280–560 套 |
| 第 50 百分位 | 約 1,000–2,500 | 約 700–1,750 套 |
| 第 75 百分位 | 約 3,000–6,000 | 約 2,100–4,200 套 |
| 第 90 百分位 | 約 8,000–15,000 | 約 5,600–10,500 套 |

要脫離中位數區間，靠的是試玩版有沒有被創作者與玩家自發傳播，不是付費手段。這個類型還有一個特點：發售後口碑的比重高於發售前願望清單（F-MKT-05）。

**F-VIS-15　台灣在地資源有限。**
Taipei Game Show 2027 在 01-21 到 01-24，徵件窗口已過（[Inven Global](https://www.invenglobal.com/articles/23340/taipei-game-show-2027-confirmed-for-next-january-global-exhibitor-recruitment-begins)，【媒體】）。數位產業署的獨立遊戲開發獎勵在 2025-03-25 確認停辦研發補助，只保留行銷推廣與帶團參展（[科技新報](https://finance.technews.tw/2025/03/26/indie-game-incentive-program-cut/)，【媒體】）。文策院與烏杉資本在 2026-11 成立的「金松資本」鎖定早期獨立遊戲團隊，但性質是投資，不是補助（[三立新聞](https://www.setn.com/news/1936585)，【媒體】）。

### 問題 6：怎麼定價、能拿到多少、做哪些語言（F-PRC）

**F-PRC-01　類型價格：極小團隊的 2D 作品集中在 US$4.99–6.99；US$9.99 以上的都有 3D、連線合作、IP 或發行商。**

| 遊戲 | 首發價（日期） | 之後的定價 | 備註 |
|---|---|---|---|
| Vampire Survivors | US$2.99（2021-12，EA） | US$4.99（2022-09-21 起） | 在 1.0 前一個月漲價，避開漲價冷卻期 |
| Brotato | US$4.99（2022-09，EA） | 不變 | |
| Halls of Torment | US$4.99（2023-05，EA） | US$6.66（1.0，2024-09） | |
| 20 Minutes Till Dawn | 約 US$2.99【推論】 | US$4.99 | |
| Vital Shell | US$4.79（2026-01） | US$5.99（2026-01-21 後） | 單人；另一說法是牌價 US$5.99、首發八折 US$4.79 |
| Death Must Die | US$6.99（EA） | US$6.99（2025-07 仍在 EA） | |
| MAC | US$8.99（2025-11） | 不變 | 有發行商 |
| Megabonk | US$9.99（2025-09） | 不變 | 單人、3D |
| DRG: Survivor | US$9.99（2024-02，EA） | US$12.99（2025-01-02 起） | IP |
| The Spell Brigade | US$9.99（2024-09，EA） | 1.0 報導為 US$12.99 | 連線合作 |
| BALL x PIT、Soulstone Survivors 1.0 | US$14.99 | | BALL x PIT 有發行商（Devolver）；Soulstone Survivors 的團隊與發行商查不到 |
| Thronefall | US$6.99（EA） | US$12.99（1.0） | 相鄰類型 |
| Gnomes | US$9.99 | | 相鄰類型 |

- 類型付費作品價格中位數 US$5.99，US$5–9.99 價格帶命中率最高（F-MKT-04）。
- 2026 年 9–10 月付費新作的價格中位數 US$8.99，評論數 200 則以上者為 US$14.99。GameDiscoverCo 的前 50 名新作價格中位數從 US$19.50（2023-02）降到 US$15.64（2025-10）。【第三方估計】[GameDiscoverCo](https://newsletter.gamediscover.co/p/are-steam-game-prices-dropping-and)
- GameDiscoverCo 2025-10 的十大意外熱賣作售價在 US$0.99–9.99，甜蜜點 US$4.99–7.99。【第三方估計】[GameDiscoverCo](https://newsletter.gamediscover.co/p/what-were-steams-most-unexpected)
- VS 漲價的報導：【媒體】[PCGamesN](https://www.pcgamesn.com/vampire-survivors/price-increase-steam)
- 缺口：沒沒無聞的團隊把 2D 倖存者類定在 US$10 以上而成功的例子，查不到。

**F-PRC-02　折扣規則與類型慣例。**

| 規則 | 內容 |
|---|---|
| 折扣幅度 | 10–95%（舊報導寫 90%） |
| 首發折扣 | 最高 40% |
| 冷卻 | 一次折扣結束後 30 天內不能再打折（另有 28 天的說法）；漲價後 30 天內不能打折 |
| 季節特賣 | 還在首發折扣或漲價冷卻期內的產品不能參加 |

【官方】[Steamworks 折扣](https://partner.steamgames.com/doc/marketing/discounts)、[季節特賣](https://partner.steamgames.com/doc/marketing/discounts/seasonalsales)

類型慣例：首發 −10~15%；1.0 時 −25~35%；發售三個月內的季節特賣約 −25%；第 2–3 年 −30~40%。個案：Megabonk 首發 −15% 兩週，2025 年冬季特賣 −25%；Brotato 的折扣快照為 −40% 到 −50%。2027 年特賣日期見附錄 D。

**F-PRC-03　區域定價：Valve 在 2026-03 推出新的建議工具，但不會自動改價；人民幣與新台幣要自己核對。**
- 工具涵蓋 35 種貨幣與 4 個區域群組，提供三種換算方法。【媒體】[PCGamesN](https://www.pcgamesn.com/steam/regional-pricing-tools-2026)
- US$4.99 對應的區域價有兩組數字，都不是 Valve 的原始表格。工具標示的「Steam 2026-03 建議價」：人民幣 ¥22（約為美元價的 62%）、新台幣 NT$117、日圓 ¥655、韓元 ₩5,450、巴西雷亞爾 R$19.49。【第三方估計】[HushCrasher 工具](https://hushcrasher.com/tools/steam-regional-pricing/by-currency)。另一款 US$4.99 遊戲的實際上架價（開發者自訂，可能沿用舊建議價，2026-11）：¥22、NT$102、¥580、₩5,600、R$16.99。【第三方估計】[SteamPeaks](https://steampeaks.com/app/3722600/last-term/price-history)
- US$9.99 約對應 ¥42、NT$188（由 Megabonk 的區域價回推）。US$5.99 與 US$6.99 的對應值：查不到（V-11）。

**F-PRC-04　退款率中位數約 9.5%；EA 較高，低價遊戲較低，短遊戲可能特別高。**
GameDiscoverCo 2024 年問卷：平均 10.8%、中位數 9.5%；直接出 1.0 的中位數 8%；EA 12.4%；售價低於 US$5 的 8%。【第三方估計】[GameDiscoverCo](https://newsletter.gamediscover.co/p/steam-refunds-how-many-should-you)。個案：Cozy Space Survivors 首月 3.9%（F-MKT-08）；另一個短遊戲個案約 21%（2026-07）。

**F-PRC-05　毛收入到銀行入帳：台灣開發者約拿到 49–58%（【推論】模型），還沒扣台灣的所得稅。**

每 US$1 毛收入的計算：

| 扣項 | 低 | 基準 | 高 | 依據 |
|---|---|---|---|---|
| 退款 | 12% | 9% | 8% | F-PRC-04 |
| 各國加值稅／銷售稅 | 12% | 9% | 6% | 筆記作者的假設，實測值查不到 |
| Steam 抽成 | 30% | 30% | 30% | 【官方】 |
| 美國銷售占比 × 美國扣繳稅率 | 30% × 30% | 20% × 30% | 12% × 30% | 美國占比依 F-MKT-09；30% 是沒有租稅協定時的預設值【推論】 |
| 電匯與換匯 | 1.5% | 0.7% | 0.3% | 假設值，台灣銀行的實際費用查不到 |
| **入帳 ÷ 毛收入** | **48.6%** | **54.1%** | **58.2%** | |
| 若美國扣繳降到 10% | 51.8% | 56.4% | 59.6% | 假設減免法案生效 |
| 若沒有美國扣繳 | 53.4% | 57.6% | 60.4% | 對照用 |

公式：（1 − 退款）×（1 − 稅）× 0.70 ×（1 − 美國占比 × 扣繳稅率）×（1 − 匯費）。業界常見的經驗法則是毛收入的 55–60%（二手說法）；Cozy Space Survivors 的作者說自己實拿約 40%（F-MKT-08），比這個模型低，扣了哪些項目請看原文。

**F-PRC-06　稅務有三件事查不到答案，必須問會計師並看 Steam 後台。**
- 美國扣繳：Steamworks 稅務 FAQ 說扣繳率依稅務問卷結果為 0–30%，外國人填 W-8BEN。【官方】[Steamworks Tax FAQ](https://partner.steamgames.com/doc/finance/taxfaq)。台灣適用哪個稅率，筆記沒有查到明文，30% 是推論。
- 美台避免雙重課稅的法案（H.R.33）於 2025-01-15 在眾議院以 423 比 1 通過，到 2026-11 還沒完成立法。【媒體】[美國商會](https://www.uschamber.com/taxes/u-s-chamber-others-urge-senate-passage-of-u-s-taiwan-double-tax-relief)
- 台灣端：海外所得每戶每年達新台幣 100 萬元才計入基本所得額，免稅額為新台幣 750 萬元。【官方】[財政部稅務入口網](https://www.etax.nat.gov.tw/etwmain/tax-info/understanding/tax-saving-manual/national/individual-income-tax/6xKrvGR)。但 Steam 收入算海外所得還是營利所得、要不要辦營業登記、營業稅是否適用零稅率：查不到。
- 付款：每月結算，次月 30 日前付款，最低 US$100。【官方】[Steamworks 付款 FAQ](https://partner.steamgames.com/doc/finance/payments_salesreporting/faq)

**F-PRC-07　損益兩平：以新台幣 2–3 萬的現金支出計，US$4.99 定價下約賣 430–570 套就回本（基準情境）。【推論】**

每套淨入帳的假設：售價 × 價格實現係數（低 0.45／基準 0.60／高 0.75，反映區域低價與折扣）× 入帳比例（F-PRC-05）。US$4.99 每套入帳 1.09／1.62／2.18；US$6.99 為 1.53／2.27／3.05；US$9.99 為 2.18／3.24／4.36。

| 目標（低／基準／高 情境所需套數） | US$4.99 | US$6.99 | US$9.99 |
|---|---|---|---|
| 回收 US$700（約 NT$2.3 萬） | 641／432／321 | 458／308／229 | 320／216／161 |
| 回收 US$930（約 NT$3 萬） | 852／574／427 | 608／410／305 | 426／287／213 |
| 淨入帳新台幣 100 萬元 | 28,458／19,174／14,259 | 20,315／13,687／10,178 | 14,213／9,577／7,122 |

沒有計入 Steam 上架費 US$100（F-PRC-13）與台灣所得稅；並假設不同售價下銷量相同，實際上不會相同。

**如果預算其實是 US$20,000–30,000：** 損益兩平套數等於預算除以每套入帳。US$4.99 基準情境（每套入帳 US$1.62）要賣約 12,300–18,500 套，換算毛收入約 US$37,000–55,000，落在 F-MKT-07 的前 25% 與前 10% 之間才回本。那筆錢足以外包主視覺圖、配樂、多語翻譯與廣告測試，但本報告的證據不支持在試玩版數據出來之前花掉大部分預算（F-VIS-10、F-VIS-11）。

**F-PRC-08　Early Access：1.0 發售通常不會帶來第二次高峰；類型內成功作品的 EA 長達 9–31 個月，兼職團隊撐不起。**
- 只有約 20–21% 的 EA 畢業作在 1.0 首 30 天賺得比 EA 首發多；1.0 當月收入的中位數約為 EA 首發當月的 40%。【第三方估計】[GamesMarkt](https://www.gamesmarket.global/the-1-0-illusion-why-relying-on-a-post-early-access-revenue-spike-is-a-losing-bet/)、[steampageanalyzer](https://www.steampageanalyzer.com/blog/steam-early-access-graduation)
- 首年收入約為首週的 2.46 倍（2023-07 到 2025-07 的樣本）。【第三方估計】[GameDev Reports](https://gamedevreports.substack.com/p/gamediscoverco-games-long-tail-revenue)
- 類型 EA 長度：VS 10 個月、Brotato 9、Halls of Torment 16、DRG: Survivor 19、The Spell Brigade 19、Soulstone Survivors 31。
- 不走 EA 直接發售的：Megabonk、BALL x PIT、Vital Shell、MAC、Gnomes。
- EA 的代價：退款率較高（12.4%）；新品榜只在 1.0 計算（GameDiscoverCo 的說法，Valve 未證實；F-VIS-12）。EA 的好處：可以邊賣邊補內容，並在內容增加後漲價（VS、HoT、DRG: Survivor 都這樣做）。

**F-PRC-09　DLC：小型內容包賣 US$0.99–3.99，大型資料片 US$9.99；多款 DLC 的評價是褒貶不一。**
VS 的 DLC 為 US$0.99–3.99；Brotato 的 Abyssal Terrors（2024-10-25）與 Primal Dread（2026-11-02）各 US$3.99；Halls of Torment 的 The Boglands US$3.99（2025-10-28）；DRG: Survivor 的 After Hours US$4.99、Heavy Duty €9.99、Knockout US$9.99（Xbox 商店列價）。評價為褒貶不一的有 Abyssal Terrors（整體）、The Boglands、Heavy Duty；MAC 的 DLC 被說是撈錢（F-HYB-02）。BALL x PIT 選擇免費更新。DLC 的購買比例（attach rate）：查不到。

**F-PRC-10　在地化：英文加簡體中文約占 Steam 用戶語言的六成多；商店頁的翻譯與遊戲內翻譯可以分開做。**
- Steam 語言調查：2026-09 英文 34.20%、簡體中文 31.39%、俄文 9.05%；2026-10 英文 39.04%、簡體中文下滑約 9.4 個百分點。英文加簡體中文合計 2026-09 約 66%、2026-10 約 61%【推論】，單月波動大。【媒體】[iXBT](https://ixbt.games/en/news/2026/10/02/valve-nazvala-samye-populiarnye-videokarty-steam-v-sentiabre-2026-goda-i-podtverdila-vaznost-russkoi-lokalizacii.html)
- Valve 建議先翻商店頁。【官方】[Steamworks 在地化](https://partner.steamgames.com/doc/store/localization)
- 行情：簡體中文每字 US$0.11–0.13，繁體中文與日文 US$0.13–0.15；商店頁 500–1,000 字，每個語言約 US$100–300；中型遊戲全文每個語言 US$3,000–5,000。【第三方估計】[Allcorrect](https://allcorrectgames.com/localization-pricing/)、[steampageanalyzer](https://www.steampageanalyzer.com/blog/steam-localization-languages)
- 個案：Brotato 中國占比估計 41.6%，The King is Watching 中國占 39%（F-MKT-09、附錄 B）；Dome Keeper 首發 20 種語言。
- 優先順序【推論】：(1) 英文、簡體中文、繁體中文由團隊自己做，簡體中文要調整用語而不是只轉字；(2) 日文、韓文的商店頁；(3) 俄文、巴西葡萄牙文、西班牙文、土耳其文的商店頁；(4) 德文、法文、波蘭文。各語言的投資報酬率：查不到。

**F-PRC-11　外包行情：主視覺圖（capsule）一組 US$200–400，會吃掉預算的兩成到全部；其他項目查不到。**
Fiverr 上的刊登價：一組 US$200–400，複雜的 US$800–1,000，單張最低約 US$100。這是刊登價，不是成交價。【第三方估計】[Fiverr 刊登範例](https://www.fiverr.com/gongor32/create-steam-capsule-art)。配樂、像素素材包、音效庫、預告片的行情：查不到（U-15）。

**F-PRC-12　AI 生成內容：Steam 要求揭露玩家看得到的 AI 生成內容；揭露使用 AI 的遊戲評論數少約一半（相關性，不是因果）。**
- 揭露規則自 2024-01 起，2026-01 改寫，重點放在玩家會接觸到的預先生成或即時生成內容；AI 生成的美術必須揭露；開發過程用的效率工具不在此限。【媒體】[PC Gamer](https://www.pcgamer.com/software/ai/steam-updates-ai-disclosure-form-to-specify-that-its-focused-on-ai-generated-content-that-is-consumed-by-players-not-efficiency-tools-used-behind-the-scenes/)
- 約 9,879 款 2025-01 到 10 月發售的遊戲中，揭露使用 AI 的作品在控制其他變數後評論數少約 53%，好評率中位數 84.6% 對 88.3%。【第三方估計】[TechPowerUp](https://www.techpowerup.com/350230/games-made-with-gen-ai-suffer-up-to-53-worse-sales-on-steam)，2026-06 報導
- 揭露使用 AI 的新作比例：10.9%（2024）→ 19.9%（2025）→ 30.8%（2026-07）。【第三方估計】[PC Gamer 2026-06](https://www.pcgamer.com/software/ai/data-analyst-finds-ai-stigma-on-steam-can-reduce-the-number-of-reviews-a-game-gets-by-around-53-percent-and-the-reviews-it-does-get-are-more-negative/)Party Animals 在 2026-05 因 AI 內容被 800 多則負評洗版。
- 與本專案的關係：專案內有一份 AI 美術提示詞檔案（`美術提示詞.md`）。如果成品使用 AI 生成的美術，就要揭露，並承擔上述風險。

**F-PRC-13　固定費用：Steam 上架費 US$100，調整後毛收入達 US$1,000 後退還。**
【官方】[Steamworks 上架費](https://partner.steamgames.com/doc/gettingstarted/appfee)。約占新台幣 2–3 萬預算的 11–16%。

### 問題 7：這類遊戲最常見的失敗原因（F-FAIL）

**F-FAIL-01　失敗與不如預期的案例（精簡版；完整版、連結與「小成功」案例在附錄 C）。**

| 案例 | 條件 | 結果 | 自述或可見的原因 |
|---|---|---|---|
| Star Survivors | 約 9 個月（2022-12 起） | 2023-09-27 取消 | 核心「不好玩」、做太慢，期間已有數百款競品先上市 |
| Archetype（是否為倖存者類未確認） | 原訂「一個月一個原型」，做了約 17 個月，2D 改 3D | 願望清單 343；收入據稱 US$134（未確認） | 範圍失控 |
| Dipso Facto | 原型做了 6 個月 | 主動停止 | 自行停損 |
| PUTRID SHOT ULTRA（相鄰類型，不是嚴格的 bullet heaven） | 單人首作，願望清單 620 | 3 週 285 套，一年約 840 套 | 願望清單太少 |
| 兄弟檔的雙搖桿射擊 | 2 人首作，願望清單 550 | 一週 40 套、US$166 | 被當成仿作、沒有聲量 |
| Alien Shepherd | 首作，願望清單 80 | 11 套、US$46 | 沒有觀眾 |
| Grind Survivors | 有發行商（Assemble），願望清單 6.5 萬 → 10 萬 | 自述全平台近 10 萬套，但好評率從 89% 掉到約 70% | 發售後品質沒守住 |
| Pathfinder: Gallowspire Survivors | 有 IP | 褒貶不一，559 則 | 玩家說「不夠 Pathfinder」 |
| Temtem: Swarm（對照，不算失敗） | 有 IP，EA 賣 10 萬 | 1.0 後約 77%，月均同時在線從 163 人（2026-05）降到 33 人（2026-11） | 沒有來源說它商業失敗；只說明 1.0 之後玩家流失快 |
| Wall World 2 | 前作 2 個月 20 萬套 | 估 4.6 萬套、73% | 太刷、拿掉了前作的無限牆 |

原因排序與證據強度（細節在 F-FAIL-02 到 F-FAIL-07）：原因一，強（三份開發者自述）；原因二，強（多個自報的願望清單與銷量數字）；原因三，中（一份自述加分析者說法）；原因四，中（一個有數字的個案加多款作品的效能抱怨）；原因五，中（兩個來源）；原因六，弱到中（只有相關性）；原因七，中（多個個案，但都沒有官方說明）。

**F-FAIL-02　原因一（證據最強）：核心不好玩、做不完、拖太久。**
Star Survivors、Archetype、Dipso Facto 三份自述都指向這一點。【論壇/自述】[Star Survivors](https://dandoesathing.itch.io/star-survivors/devlog/612575/postmortem)、[Archetype](https://serfofcinder.itch.io/archetype-portal-to-hell/devlog/866477/a-retrospective)、[Dipso Facto](https://kcpm.itch.io/dipso-facto/devlog/671186/postmortem-dipso-facto)。成功方的對照：DRG: Survivor 的原型一週做出來；Halls of Torment 的團隊刻意縮小範圍、提高發布頻率來降低風險（[Pieuvre](https://www.pieuvre.ca/?p=62650)，【媒體】）；Vital Shell 把範圍定在約一年。限制：沒有上市就放棄的專案通常不寫 postmortem，所以這類案例的數量一定被低估。

**F-FAIL-03　原因二：上市時沒有觀眾。願望清單 80–620 個的作品，首月只賣 11–300 套。**
證據見 F-MKT-08 與上表。這與 F-VIS-03 的換算一致。進場不到 1,000 個願望清單時，Next Fest 也救不了（中位數 +322，F-VIS-05）。

**F-FAIL-04　原因三：被當成換皮，沒有一眼看得懂的鉤子。**
兄弟檔案例的自述；HTMAG 指出玩家認得出換皮作品，而且三款主力作品占了 75% 以上的份額（F-MKT-05）；Gnomes 的開發者自己做的倖存者類 Sea of Survivors 有 412 則評論，表現不如 Gnomes（相對落差，不算失敗；F-HYB-07）。

**F-FAIL-05　原因四：品質門檻升高，發售後的評價與效能守不住。**
Grind Survivors 的好評率從 89% 掉到約 70%（[開發者 LinkedIn](https://ua.linkedin.com/in/vlada-pyanik)，【論壇/自述】）；DRG: Survivor、Rogue: Genesia、Soulstone Survivors、MAC、Wanderburg 都有掉幀或效能的抱怨（F-DSN-07、F-HYB-02）。HTMAG 2026-05-19 認為現在需要「優秀品質」才可行。

**F-FAIL-06　原因五：US$5 的價格天花板，加上實拿比例低，讓「賣得不錯」也不夠生活。**
Vogel 的價格天花板說法（F-MKT-05）；Cozy Space Survivors 首年稅前 US$14,604、實拿約 40%，作者說全職做不夠（F-MKT-08）。

**F-FAIL-07　原因六與七：AI 美術的反感（相關性證據），以及 IP 與發行商不是保險。**
AI：F-PRC-12。IP 與發行商：Pathfinder: Gallowspire Survivors（[Steam 頁面](https://store.steampowered.com/app/2388460)）、Renfield（US$4.99，約 840 則評論，同時在線峰值 339，[SteamDB](https://steamdb.info/app/2354600/charts)）。Temtem: Swarm 與 Warhammer Survivors 只能當「有 IP 仍表現普通」的對照：兩款的銷量或成本查不到，不能說是失敗（F-WHY-01）。Whisker Squadron: Survivor 有 Kickstarter（US$57,693）且 EA 了 18 個月，估計只賣 1.29 萬套、US$15.5 萬。

**F-FAIL-08　沒有找到證據的常見說法，不能當成有根據的原因引用。**
主視覺圖做得差、試玩版太晚出、發售日撞到大作、局外成長太刷導致失敗、EA 被放棄、團隊倦怠。這些可能是真的，但筆記沒有找到案例或數據。唯一相關的線索是 Vital Shell 開發者接受 PC Gamer 訪問時的標題提到他曾累到「身體直接垮掉」，這說明成功案例的代價，不是失敗原因的證據。

**F-FAIL-09　「小成功」的樣子：幾百到幾千則評論、價格多在 US$4–8；團隊規模大多查不到。**
Void Scrappers（單人，US$3.99，567–620 則評論，估約 US$43,000）；Picayune Dreams（US$4.99，約 4,054 則，有發行商）；Army of Ruin（US$7.99，2,765）、Time Wasters（2,599）、Nomad Survival（約 2,168）、Bounty of One（US$6.99，2,996）、Karate Survivor（2,873，工作室作品，不是 1–3 人團隊）。這些是資料站上看得到的作品，本身就有倖存者偏差。詳見附錄 C。

**F-FAIL-10　本團隊的事前驗屍（【推論】）：假設 2028 年回頭看這個專案失敗了，最可能的原因依序是什麼。**

| 順位 | 失敗情境 | 對應證據 | 對策 |
|---|---|---|---|
| 1 | 四個系統同時做，每個都沒磨到位，試玩版拖到 2027 年底還出不來 | F-FAIL-02、F-HYB-09 | R-01、R-04、R-11 |
| 2 | 一句話講不清賣點，被看成「又一款倖存者」或「MAC 的仿作」 | F-FAIL-04、F-HYB-01 | R-05、V-04 |
| 3 | 發售時願望清單不到 1,000 個 | F-FAIL-03、F-VIS-14 | R-12 到 R-15 |
| 4 | 手感、效能、好評率在發售後守不住 | F-FAIL-05、F-TECH-06 | R-22、R-24 |
| 5 | 結果落在中位數，但事前沒有定義「這樣算不算值得」，造成兩人失望或爭執 | F-MKT-07、F-MKT-10 | R-03 |

### 技術專題：Godot（F-TECH）

**F-TECH-01　引擎現況：Godot 4.7.2 是目前的維護版；4.8 已到 RC 2，沒有看到 2D 繪製或 GDScript 執行效能的新功能。**
Godot 4.7 於 2026-06-23 發布，4.7.2 於 2026-08-18 發布。【官方】[Godot 4.7.2](https://godotengine.org/download/archive/4.7.2-stable/)、[4.8 RC 2](https://godotengine.org/article/release-candidate-godot-4-8-rc-2/)（2026-12 初）。意思是效能問題要靠自己的架構解決，不能等引擎升級。

**F-TECH-02　Brotato（Godot 3.5）的同屏敵人上限據玩家 wiki 是 100 隻；每個敵人一個節點的做法在百隻規模應該可行。【推論】**
- 「上限 100」出自玩家 wiki（F-DSN 參數表），「每個敵人一個節點」是筆記的推論；開發者的原話與官方上限查不到。
- 引擎版本 3.5 → 3.5.3（模組製作指南）。【論壇/自述】[Steam 指南](https://steamcommunity.com/sharedfiles/filedetails/?id=2931079751)
- 社群的效能模組加了空間格與材質池，表示原版在高負載下仍有瓶頸。【論壇/自述】[GitHub](https://github.com/vlados7474/brotato-fps-optimizer)
- 主機與行動版由 Seaven Studio 與 Erabit 移植。開發者本人對 Godot 的評價：查不到。

**F-TECH-03　Halls of Torment（Godot 4.0 → 4.3）在數千個 sprite 時撞到效能牆，把最重的部分搬到 C++ 並把部分程式放到獨立執行緒；1.0 仍承認後期會卡。**
- 【媒體】[Full Cleared 訪談](https://fullcleared.com/features/inside-halls-of-torment-an-interview-with-chasing-carrots/)（單一訪談的摘要）；【官方】[Godot Showcase](https://godotengine.org/showcase/halls-of-torment/)
- 做法之一是依條件關閉不需要的 `_process`。【論壇/自述】[rp.wtf](https://rp.wtf/articles/conditional-processing-in-godot/)
- 1.0 更新說明承認後期卡頓。【官方】[Steam 公告](https://store.steampowered.com/news/app/2218750/view/4684395873633446382)
- 美術流程是 Blender 3D 模型預先渲染成 2D sprite；EA 時就有原生 Linux 版，Steam Deck 可玩；主機版透過 W4 Consoles。
- GodotFest 2025 有一場技術演講，內容沒有取得。[錄影頁](https://media.ccc.de/v/godotfest2025-a-peek-under-the-hood-technical-learnings-from-halls-of-torment)。C++ 是用引擎模組還是 GDExtension、實際同屏數量：查不到（U-16）。

**F-TECH-04　用「平面陣列＋空間格＋MultiMesh」的資料導向做法，純 GDScript 可以撐到數千隻敵人（自報數字）。**

| 做法 | 1,000 隻 | 4,000 隻 | 條件與來源 |
|---|---|---|---|
| 每個敵人一個節點 | 6.9 ms | 91.3 ms | Godot 4.3，只量 CPU 幀時間，沒有牆壁碰撞；【論壇/自述】[Godot 論壇](https://forum.godotengine.org/t/thousands-of-2d-enemies-in-plain-gdscript-flat-arrays-a-counting-sort-grid-and-multimesh/146378) |
| 平面陣列＋計數排序空間格＋MultiMesh | 3.2 ms | 12.5 ms | 同上 |

- 另一個範本自稱 700 隻敵人加 6 把滿級武器約 3 ms。【論壇/自述，帶宣傳性質】[Survivors Kit](https://forum.godotengine.org/t/survivors-kit-a-complete-survivors-like-template-for-godot-4-700-enemies-in-plain-gdscript-web-demo/146090)
- 官方文件：MultiMesh 在 GDScript 下處理數千個實例沒問題，更多就要 GDExtension；MultiMesh 沒有逐實例的視錐剔除。【官方】[Godot 文件](https://docs.godotengine.org/en/4.4/tutorials/performance/using_multimesh.html)
- 限制：這些都是作者自己量的數字。獨立的 10,000 隻基準測試、GDScript 對 C# 對 C++ 的嚴謹倍數：查不到。

**F-TECH-05　物理與繪製：物理節點是第一個瓶頸；draw call 數量比用哪個 API 更重要；2D 用 Compatibility 渲染器通常就夠。**
- CharacterBody2D 大約 80 個就開始吃力，改用 physics server 直接查詢可到約 400 個；關閉遠處的碰撞形狀約有 10 倍差距。【論壇/自述】[Godot 論壇](https://forum.godotengine.org/t/collision-pairs-optimizing-performance-of-bullet-hell-enemy-hell-games/35027)
- 一個案例把 draw call 從 20,000 降到 16。【論壇/自述】[Godot 論壇](https://forum.godotengine.org/t/2d-rendering-performance/45719)
- 【官方】[渲染器文件](https://docs.godotengine.org/en/4.7/tutorials/rendering/renderers.html)。Steam Deck 上 Compatibility 與 Forward+ 的實測比較：查不到。

**F-TECH-06　原型程式的觀察（【推論】，來自筆記作者閱讀 `main.gd`）：資料導向的方向是對的，但有幾個會在數百隻敵人時爆掉的寫法。**

| 問題 | 影響 |
|---|---|
| 每幀 `monsters.duplicate()` | 每幀配置記憶體 |
| `shoot()` 掃過所有怪物找目標 | 約 O(n²) |
| `hurt()` 用 `monsters.erase(m)` | 線性搜尋加搬移 |
| 實體是 Dictionary | 存取慢、沒有型別 |
| `_draw()` 每隻怪約 3 次繪製呼叫，陰影會打斷批次；夜晚有 420 次 `draw_rect` | draw call 過多 |
| 光照 shader 最多 64 盞燈，全螢幕逐像素迴圈 | GPU 負擔，Steam Deck 風險 |
| 可變 delta 加全域 `randf()` | 無法重現、難測試 |
| HUD 字體 13 px，依賴系統的中日韓字體 | 換機器可能缺字 |
| 只有鍵盤操作、存檔沒有版本號 | Steam Deck 與更新相容性 |

筆記建議的拆分：`sim/`（純邏輯，可無頭測試）、`render/`、`data/`、`ui/`；固定時間步長加可指定種子的亂數；靜態型別。

**F-TECH-07　Steam 整合：用 GodotSteam 的 GDExtension 版本可以搭配官方匯出範本；雲端存檔要注意路徑規則。**
- GodotSteam GDExtension 支援 Godot 4.4 以上；Godot 4.7 需要 GodotSteam 4.20 以上（後者來自第三方分支的對照表）。【官方／論壇】[Godot Asset Store](https://store.godotengine.org/asset/godotsteam/godotsteam-gdextension/)、[Codeberg](https://codeberg.org/siliconspecter/godotsteam)
- Steam Auto-Cloud 以根路徑規則設定；各作業系統的根路徑不同會讓跨平台同步失效。【官方】[Steamworks Cloud](https://partner.steamgames.com/doc/features/cloud)。Godot 端用 `user://` 並設定 `use_custom_user_dir`。【官方】[Godot 文件](https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html)
- 存檔安全：不要載入來路不明的 Resource 檔，優先用 JSON。【論壇/自述】[GDQuest](https://gdquest.com/library/save_game_godot4)
- Windows 防毒誤判有零星回報；程式碼簽章與透過 Steam 發行有幫助（個案說法）。

**F-TECH-08　Steam Deck Verified 的要求。**
完整的手把支援、畫面上的按鍵圖示與手把一致、需要輸入文字時自動叫出螢幕鍵盤、文字最小 9 px（建議 12 px）、預設設定下在 1280×800 至少 30 FPS。【官方】[Steamworks Deck 相容性](https://partner.steamgames.com/doc/steamdeck/compat)。MAC 是 Steam Deck Verified。Steam Deck 只占硬體調查約 0.83%（F-MKT-09），但它是實用的最低效能基準。

**F-TECH-09　主機與連線：W4 Consoles 的移植技術已捐給 Godot 基金會，2027 年起免費；連線合作沒有現成的伺服器中繼。**
- 2026-12-04 宣布；先支援 PS5 與 Xbox，Switch 之後；之前每年 US$800 起；仍需要各平台的開發者授權。【官方】[Godot 公告](https://godotengine.org/article/godot-foundation-receives-donation-of-console-porting-technology-from-w4-games)
- SteamMultiplayerPeer 沒有伺服器中繼（論壇說法）。連線合作對兩人兼職團隊是另一個大系統，本報告不建議（R-25）。

**F-TECH-10　測試、字體與工具鏈。**
GUT 可用命令列無頭執行；gdUnit4 有 GitHub Action，但它的 runner 預設拒絕無頭模式（模擬輸入在無頭下無效）；CI 上要先跑一次 `godot --headless --path . --import`。中日韓文字要自己打包字體並設定 fallback，不能依賴系統字體（論壇說法）。筆記建議固定引擎版本，並在發售前 2–3 個月鎖定不再升級【推論】。

**F-TECH-11　Godot 做這個類型並商業成功已有多個先例。**
Brotato（Godot 3.5）、Halls of Torment（Godot 4）、Dome Keeper（Godot）、Cozy Space Survivors（Godot）、Vital Shell（Godot，單一部落格來源）、Lumencraft（Godot，大多好評，1,280 則）。反面：Megabonk、BALL x PIT、DRG: Survivor、The Spell Brigade 都用 Unity；VS 從 Phaser 換到 Unity（2023-08-17），2026 年又有換成自研引擎的報導。

---

## 建議

每條建議的格式：內容 → 依據（發現編號）→ 信心 → 不適用情況。所有建議都是【推論】，強度取決於它引用的發現。任何一條都不代表可以沿用現有遊戲的名稱、角色、美術或關卡；對照作品只用來學結構與避開它們的問題。

### 一、方向與範圍

**R-01　判定：修改「巨獸背上」。保留「活的巨獸當移動基地、英雄在巨獸周圍戰鬥」，把四個系統壓成「戰鬥」與「巨獸成長」兩個。**
- 保留：巨獸沿路前進；英雄在外面戰鬥；巨獸死亡才算輸；白天行進、夜晚被圍攻的節拍。
- 合併：巨獸背上的砲台或部位改成升級 3 選 1 選單裡的選項，和英雄武器走同一個選單。
- 拿掉：登上甲板暫停時間的 13×3 格建造；站著不動的採集（改成走過就撿或打破就掉）；三種資源併成一種；商人屋、弓手屋、兵營在第一版不做。
- 一局裡能停下來的地方只剩升級選單，最多再加 2–3 個固定安全點。
- 依據：F-HYB-01、F-HYB-02、F-HYB-05、F-HYB-06、F-HYB-09、F-HYB-10、F-DSN-11、F-FAIL-02。
- 信心：中。「減少系統數量」這個方向的證據較強；修改後的具體設計沒有任何市場數據。
- 不適用情況與翻案條件：(a) V-01 的對照試玩中，塌縮版沒有比原型版或純戰鬥版更讓人想再玩一局，改走 R-02；(b) 商店頁頭兩週願望清單低於 200 且換過一次素材仍然如此，表示鉤子不成立；(c) 有「巨獸＋動作」的作品先上市；(d) 團隊工時大幅增加時，可以重新評估較完整的建造系統。

**R-02　備案方向（R-01 驗證不過時二選一）。**

| 備案 | 內容 | 支持證據 | 主要風險 |
|---|---|---|---|
| A：單一核心的倖存者類，加一個強烈的視覺鉤子 | 只做戰鬥與升級；巨獸退為題材（場景或頭目） | Vital Shell 沒有疊類型、把核心做好約 20%（F-HYB-08、F-MKT-08）；Cozy Space Survivors 650 小時做完 | 每週約 8.5 款同標籤新作（F-MKT-03）；沒有鉤子就是換皮（F-FAIL-04）；US$5 價格天花板；中位數結果約 US$1,000–3,000 |
| B：極簡的日夜防禦 | 英雄加少量固定放置點，沒有倖存者的升級層 | Thronefall、Gnomes、Sir, We Have an Orc Problem 都是兩人團隊；Gnomes 開發者的塔防遠勝自己的倖存者類（F-HYB-07） | 塔防標籤只有 3.5% 達 1,000 則評論、評論中位數不到 10；成功案例都有特殊曝光；尋路與打磨成本高；2027 上半年沒有塔防節慶 |

- 選擇規則：試玩者說好玩的部分是戰鬥就選 A，是佈陣與守住就選 B。
- 依據：見表。信心：低到中。不適用情況：R-01 通過驗證時不需要。

**R-03　現在就寫下財務預期與停損條件。**
- 規劃用的基準情境是首年毛收入 US$1,000–3,000（入帳約 US$500–1,700）。「好結果」是 US$10,000–25,000。不用前 10% 的情境做任何決定。
- 現金支出以新台幣 2–3 萬為上限；試玩版數據達到 R-14 的目標前不追加。
- 兩人先談好：如果結果落在中位數，這個專案是否仍然值得（學到的東西、作品集、下一款的觀眾）。
- 依據：F-MKT-07、F-MKT-08、F-MKT-10、F-PRC-05、F-PRC-07、F-FAIL-10。信心：高。
- 不適用情況：目標純粹是學習時可以不設財務停損，但仍要設時間上限。

**R-04　範圍用工時倒推：到 2027 年底約 825–1,100 人時，保留約三成給商店頁、試玩版、Steam 整合、行銷與修 bug，遊戲本體約 580–770 人時。**
- 首發不做：連線合作、主機版、第二種模式、自由擺放的建造。
- 內容量目標見 R-09。寧可系統少、每個系統的內容多，因為內容量是最常見的負評（F-DSN-09）。
- 依據：F-HYB-09、F-MKT-08、F-FAIL-02、F-DSN-09。信心：中。不適用情況：工時明顯增加時重新計算。

**R-05　外觀用活的巨獸，不用輪式堡壘；賣點要能在 5 秒的動圖裡看懂。**
- 輪式堡壘的外觀已被 MAC 與 Wanderburg 占用；活的生物加動作戰鬥沒有查到先例。
- 巨獸要有生物的行為（步態、受傷反應、自己會攻擊），讓截圖一眼看得出是生物。
- 造型、名稱、世界觀都要原創，特別要避開 The Wandering Village 的巨獸造型與 MAC 的車城造型。
- 依據：F-HYB-03、F-HYB-04、F-WHY-05、F-FAIL-04。信心：中。用 V-04 驗證。
- 不適用情況：同題材動作遊戲先上市時要換切入角度。

### 二、設計參數

**R-06　第一個可玩版本的預設參數表。** 這些是起始值，之後依試玩調整。

| 參數 | 預設值 | 依據 |
|---|---|---|
| 單局長度 | 12–15 分鐘（維持現在的 10 天） | F-DSN-03 |
| 日夜長度 | 白天約 45 秒、夜晚約 40 秒，兩者都是即時、不暫停 | F-DSN-11 |
| 升級選項數 | 3 選 1；第 4 個選項做成局外解鎖 | F-DSN-01 |
| 選項池 | 英雄武器、被動、巨獸部位混在同一個池 | R-01 |
| Reroll／Banish／Skip | 起始各 0–1 次；局外解鎖到各約 5 次，上限不超過 10 | F-DSN-02 |
| 英雄武器欄／被動欄 | 4／4 | F-DSN-04 |
| 巨獸部位欄 | 4–6 | F-DSN-04【推論】 |
| 武器與部位等級上限 | 5 級；滿級必有質變（進化，或與指定被動、部位融合） | F-DSN-05 |
| 升級頻率 | 平均每 20–30 秒一次，一局約 30–40 次 | F-DSN-06【推論】 |
| 同屏敵人 | 平時 100–200 隻，夜晚高峰 300 隻；硬上限 300，超過就停止生成或合併 | F-DSN-07、F-TECH-04 |
| 經驗寶石 | 超過 400 顆時合併 | F-DSN-07 |
| 採集 | 一種資源；走過自動拾取，或攻擊打破資源點 | F-HYB-06 |
| 安全點 | 一局 0–3 個，只在這裡治療或交易 | F-DSN-11 |
| 失敗條件 | 巨獸死亡；英雄倒下後短暫復活 | F-HYB-01 |
| 難度階梯 | 試玩版 2–3 階；發售 5 階 | F-DSN-08 |
| 局外成長 | 一種貨幣；10–15 個永久節點，加上英雄、武器、部位的解鎖 | F-DSN-08 |
| 效能目標 | 300 隻敵人時，Steam Deck 1280×800 穩定 60 FPS（最低不低於 30） | F-TECH-08 |
| 發售售價 | US$4.99–5.99 | F-PRC-01 |

信心：中（依據是約 6 款作品的共同範圍）。不適用情況：改走 R-02 的備案 B 時，升級與欄位相關的列不適用。

**R-07　一局只留一種「停下來做決定」的介面。**
建造併入升級選單或只在安全點出現；取消登上甲板的暫停與站著不動的採集。想保留自由擺放的話，把它做成 V-02 的對照組，讓數據決定。依據：F-DSN-11、F-DSN-13、F-HYB-06。信心：中低（玩家能忍受多長的建造階段查不到數據）。不適用情況：V-02 顯示試玩者偏好暫停建造。

**R-08　局外成長做最小版本：先做解鎖，後做數值；解鎖條件用確定的目標，不靠隨機掉落。**
依據：F-DSN-08、F-DSN-12（局外數值會壓平難度）、F-HYB-02（MAC 的解鎖太刷）、F-HYB-03（Wanderburg 被抱怨沒有永久升級）。信心：中。

**R-09　內容量目標。**

| 階段 | 英雄 | 武器＋巨獸部位 | 被動 | 敵人種類 | 路線或場景 | 頭目 |
|---|---|---|---|---|---|---|
| 垂直切片 | 1 | 6–8 | 4 | 5 | 1 | 0–1 |
| 試玩版 | 2–3 | 8–12 | 6 | 8–10 | 1 | 1–2 |
| 發售 | 5–7 | 約 20 | 10–12 | 15–20 | 2–3 | 3–5 |

依據：F-DSN-09（VS 的 EA 首發為 7 角色、22 武器、1 關；Halls of Torment 為 7 名以上角色、3 關以上；Vital Shell 前 2 關 11 把武器）。信心：低到中，試玩版那一列證據最弱。不適用情況：工時不足時先砍場景數，不要砍武器與部位數。

### 三、製作計畫

**R-10　時程：預設在 2027 年 3 月上商店頁、年中公開試玩版、10 月進 Next Fest、之後發售；2027-04-25 前用檢查點決定是否改走 6 月場。**

| 時間 | 要做的事 | 對應的 Steam 日曆 |
|---|---|---|
| 2026-12 到 2027-01 | 做 V-01、V-02、V-03、V-10，決定方向。申請 Steamworks（上架費、稅務問卷、銀行資料） | 冬季特賣 2026-12-17 到 2027-01-04（無關） |
| 2027-02 | 垂直切片：一局完整可玩、巨獸造型定稿、有音效。委託主視覺圖。做 V-04 | |
| 2027-03 | 商店頁上線（英文、簡中、繁中），附實機預告片。記錄頭兩週願望清單（V-05）。送審預留 12 天 | 避開春季特賣 03-18 到 03-25 那一週上線 |
| 2027-04-25 前 | 檢查點：試玩版能在 5 月底前公開，且願望清單已約 1,000 個，才報名 6 月場；否則不報 | 6 月場報名截止 04-25 |
| 2027-05 到 07 | 公開試玩版，寄給創作者。做 V-06、V-07 | Next Fest 06-14 到 06-21；夏季特賣 06-24 到 07-08。不參加的話，試玩版首次亮相要避開這兩段 |
| 2027-07 到 09 | 依試玩數據修改；把內容做到發售量；三語文本；Steam Deck 測試（V-08） | 下半年主題節慶公布後再檢查一次 |
| 2027-10（日期未公布） | Next Fest。設定明確的發售日 | 10 月場 |
| Next Fest 後 4–8 週 | 發售。與秋季、冬季特賣至少相隔 30 天；排不開就延到 2028 年 1 月之後 | 秋季與冬季特賣日期未公布 |
| 發售後 | 首月修補；冷卻期滿後參加第一次特賣；報名之後的類型節慶 | |

- 若檢查點通過而改走 6 月場：發售落在 2027-08 到 10。
- 依據：F-VIS-04、F-VIS-05、F-VIS-06、F-VIS-12、F-VIS-13、F-PRC-02、附錄 D。信心：中。
- 不適用情況：Valve 在 2027 年初公布的 Next Fest 改版若改變資格或日期，這張表要重排；10 月場若取消，改用「公開試玩版後直接發售」。

**R-11　里程碑檢查點：沒過就縮範圍或換方向，不延期硬做。**

| 檢查點 | 時間 | 通過條件 | 沒過的處置 |
|---|---|---|---|
| G1 方向 | 2027-01 底 | V-01 與 V-03 通過 | 改走 R-02 |
| G2 垂直切片 | 2027-02 底 | 一局完整可玩；V-13 通過 | 再砍一個系統，不加內容 |
| G3 商店頁 | 上線後兩週 | 願望清單 200 個以上 | 換一次主視覺圖與預告片；仍不到 200 就把預期降到 F-VIS-14 的第 25 百分位，縮小發售內容 |
| G4 試玩版 | 公開後兩週 | 遊玩時間中位數 14 分鐘以上 | 先修前 10 分鐘，不加新內容 |
| G5 發售 | Next Fest 後 | 願望清單 1,000 個以上 | 不到 1,000 就盡快發售小而完整的版本，不再延長開發 |

依據：F-FAIL-02、F-FAIL-03、F-VIS-01、F-VIS-05、F-VIS-06。信心：中（門檻借自一般基準，不是這個類型專屬）。

### 四、行銷與發售

**R-12　Steamworks 帳號現在就申請；商店頁等垂直切片完成、美術方向確定後立刻上線。**
審核最長 12 天、稅務問卷也要時間。主視覺圖外包，遵守「只放名稱或標誌」的規則。加上官方的 Bullet Heaven 標籤。依據：F-VIS-01、F-VIS-12、F-VIS-13、F-PRC-13。信心：高。不適用情況：還沒有實機畫面與定稿造型時不要上線，頭兩週的表現會被拿來判斷鉤子。

**R-13　試玩版先公開、累積願望清單後再進 Next Fest；Next Fest 只能用一次，留給願望清單最多的時候。**
試玩版用獨立頁面以取得評論。依據：F-VIS-04、F-VIS-05、F-VIS-06、F-WHY-07。信心：中。不適用情況：公開試玩版之前，先到官方頁確認「已公開過試玩版」不影響 Next Fest 資格（搜尋摘要的文字有歧義，見 F-VIS-04、U-08）；若會影響，改成 Next Fest 前約兩週才在 Steam 公開試玩版（仍滿足媒體預覽的 10 天要求），更早的測試放在 itch.io。

**R-14　願望清單目標：商店頁頭兩週 200 個、進 Next Fest 前 1,000 個、發售時 2,000 個；確定能準時後設定明確發售日。**
8,000 個以上（Personal Calendar 進榜量的二手估計；Popular Upcoming 的門檻說法不一，見附錄 E-10）當成意外之喜，不列入計畫。依據：F-VIS-01、F-VIS-02、F-VIS-03、F-VIS-14。信心：中。

**R-15　創作者與節慶：手動挑選 30–50 個做這個類型的中小型頻道，在試玩版公開時與發售前兩週各寄一次；報名社群的 Bullet Heaven Festival 與 Valve 的類型特賣。**
依據：F-WHY-02、F-VIS-07、F-VIS-08、F-MKT-08（Cozy Space Survivors 的兩次高峰來自節慶與實況主）。信心：中；這是證據最強的觸發點，但成功率未知。頻道數量是【推論】。

**R-16　不買廣告，只做一次 US$50–100 的診斷測試；不主動找發行商。**
依據：F-VIS-10、F-VIS-11。信心：中高。不適用情況：試玩版數據遠高於基準（例如願望清單超過 10,000 個）時，可以談行動版、主機版或中國區的合作；預算其實是美元時，廣告測試可以放大，但仍應先看診斷結果。

### 五、定價與財務

**R-17　首發 US$4.99–5.99，首發折扣 10–15%；內容明顯增加後再漲 US$1–2。**
- 發售內容達到 R-09 的「發售」列就定 US$5.99，達不到就定 US$4.99。
- 漲價要在目標特賣的 30 天以前完成。
- 折扣階梯：首發 −10~15% → 冷卻期滿後第一次季節特賣 −20~25% → 第二年 −30~40%。
- 依據：F-PRC-01、F-PRC-02、F-MKT-04、F-MKT-05。信心：中。不適用情況：遊戲改成 3D 或加入連線合作時，US$9.99 才有先例。

**R-18　區域定價先用 Valve 工具的建議值，再手動核對人民幣、新台幣、日圓；英文、簡體中文、繁體中文自己做。**
簡體中文要調整用語。預算有剩才翻日文或韓文的商店頁。依據：F-PRC-03、F-PRC-10。信心：中。用 V-11 核對。

**R-19　直接發售小而完整的 1.0，之後用免費更新補內容；DLC 先不規劃。**
理由：類型內的 EA 長達 9–31 個月，兼職撐不住；新品榜只在 1.0 計算（GameDiscoverCo 的說法，Valve 未證實）；EA 退款率較高。依據：F-PRC-08、F-PRC-09。信心：中。不適用情況：到 G5 時願望清單很強但內容遠低於 R-09，可以改走 6–9 個月的短 EA，並事先公布 1.0 日期。

**R-20　預算分配。**

| 項目 | 預算新台幣 2 萬 | 預算新台幣 3 萬 | 依據 |
|---|---|---|---|
| Steam 上架費（US$100） | 3,200 | 3,200 | F-PRC-13 |
| 主視覺圖外包 | 6,500（約 US$200） | 11,500（約 US$350） | F-PRC-11 |
| 音效與音樂（授權素材包或小額委託） | 3,000 | 5,000 | 行情查不到，金額是上限【推論】 |
| 廣告診斷測試 | 1,600（US$50） | 3,200（US$100） | F-VIS-10 |
| 日文或韓文商店頁翻譯（一種語言） | 0 | 3,200 | F-PRC-10 |
| 會計師諮詢、買對照作品來玩、保留金 | 5,700 | 3,900 | F-PRC-06、V-10 |
| 合計 | 20,000 | 30,000 | |

信心：中。不適用情況：團隊自己能畫出商用水準的主視覺圖時，把那筆錢移到音樂；預算是美元時見 F-PRC-07 最後一段。

**R-21　送出 Steam 稅務問卷前後做一次會計師諮詢；成品不使用 AI 生成的美術、音樂與文案。**
- 會計師要回答的三個問題在 V-09。
- AI 可以留在開發流程中當效率工具（揭露規則針對的是玩家看得到的內容）。如果成品仍用了 AI 生成內容，要如實揭露，並接受評論數可能減少的風險。
- 依據：F-PRC-06、F-PRC-12、F-FAIL-07。信心：稅務部分高；AI 部分中（證據是相關性）。

### 六、技術

**R-22　先做效能實驗，再做內容；以「同屏 300 隻、Steam Deck 60 FPS」為設計基準。**
- 先修 F-TECH-06 列出的熱點（每幀複製陣列、全域掃描、`erase`、Dictionary 實體）。
- 架構用平面陣列、均勻空間格、MultiMesh 或合批的 `_draw()`；敵人不用物理節點。
- 只有在實驗顯示 GDScript 撐不住 300 隻時，才考慮 GDExtension 或 C#。
- 依據：F-TECH-02 到 F-TECH-06、F-DSN-07、F-FAIL-05。信心：中高。用 V-03 驗證。

**R-23　方向確定後（G1 之後）把 `main.gd` 拆成 `sim/`、`render/`、`data/`、`ui/`，改用固定時間步長、可指定種子的亂數與靜態型別，保留無頭測試。**
依據：F-TECH-06、F-TECH-10。信心：中。不適用情況：G1 之前不要重構，方向可能會變。

**R-24　Steam 與 Steam Deck 的整合清單。**
GodotSteam GDExtension 4.20 以上；成就；Auto-Cloud 搭配帶版本號的 JSON 存檔；完整手把操作與對應的按鍵圖示；自行打包中日韓字體，1280×800 下文字不小於 12 px；在乾淨的 Windows 機器上測試匯出檔。依據：F-TECH-07、F-TECH-08、F-TECH-10。信心：高（多數是官方要求）。用 V-08、V-12 驗證。

**R-25　引擎固定在 Godot 4.7.x，發售前 2–3 個月不升級；首發不做主機版與連線合作。**
主機版在 2027 年起沒有移植技術的授權費，可以等 PC 版有成績後再評估。依據：F-TECH-01、F-TECH-09。信心：中。不適用情況：4.8 正式版修掉了擋路的 bug 時可以升級一次。

---

## 尚未驗證的問題

**U-01　全部數字都只到搜尋摘要層級，還沒有對照原始頁面。優先重查的清單：**
(1) MAC 的銷量估計、評論數與好評率（F-HYB-01）；(2) 2027 年 6 月 Next Fest 的日期、報名截止日與資格（F-VIS-04）；(3) 折扣與冷卻規則的現行條文（F-PRC-02）；(4) HTMAG 的願望清單換算數字（F-VIS-03）；(5) 類型收入中位數的四個來源（F-MKT-04）；(6) Bullet Heaven 標籤的年度款數（F-MKT-03）；(7) Steam Deck Verified 條件與 GodotSteam 版本對應（F-TECH-07、F-TECH-08）。

| 編號 | 問題 | 為什麼重要 | 狀態 |
|---|---|---|---|
| U-02 | MAC 建造時是否暫停、採集是否要站著不動、官方銷量與發售前願望清單 | 決定 R-01、R-07 的具體設計 | 查不到；用 V-10 親自確認前兩項 |
| U-03 | 「倖存者＋塔防／建造」混合作的失敗率與收入中位數 | R-01 的信心只有中等的主因 | 查不到，只有個案 |
| U-04 | 這個類型的玩家能接受多長的建造或非戰鬥階段 | R-07 | 查不到 |
| U-05 | 類型的**首年**收入分布；US$3–10 小遊戲的評論換銷量倍數 | F-MKT-07 的情境表全靠推論 | 查不到 |
| U-06 | 類型買家的國別分布（尤其中國占比） | 語言與區域定價的優先順序 | 只有 Brotato、Megabonk 兩個估計 |
| U-07 | US$5–10 價格帶的願望清單轉換率 | F-VIS-14 的換算 | 查不到 |
| U-08 | 2027 年 Next Fest 改版後的資格、錄取方式、6 月場截止日是否正確、10 月場日期；已公開試玩版是否影響資格（搜尋摘要的文字有歧義，見 F-VIS-04；公開試玩版之前要先查） | R-10、R-13 | Valve 稱 2027 年初公布 |
| U-09 | 2027 年是否有 Bullet Fest、Tower Defense Fest、Bullet Heaven Festival 5.0，以及報名方式 | R-15 | 未公布 |
| U-10 | 2025–2026 年做這個類型的創作者頻道名單與回信率 | R-15 | 查不到 |
| U-11 | 發行商對低價小遊戲的實際效果；2026 年是否有倖存者類小作品被簽 | R-16 | 查不到 |
| U-12 | Valve 對台灣個人或公司的實際美國扣繳稅率；Steam 收入在台灣的所得類別；是否要辦營業登記；營業稅是否零稅率 | F-PRC-05 的入帳比例可能差 5 個百分點以上 | 查不到；V-09 |
| U-13 | 各國加值稅占毛收入的實際比例、台灣銀行收美元電匯的費用、價格實現係數 | F-PRC-05、F-PRC-07 的假設值 | 模型假設 |
| U-14 | DLC 購買比例 | R-19 | 查不到 |
| U-15 | 配樂、音效、像素素材包、預告片的外包行情 | R-20 | 查不到 |
| U-16 | Halls of Torment 用的 C++ 方式與實際同屏數量；獨立的萬隻敵人基準測試；Steam Deck 上兩種渲染器的比較 | R-22 | 查不到；V-03 自己量 |
| U-17 | Brotato 開發者對成功原因與 Godot 的說法；Brotato EA 首發的內容量 | F-WHY-01、F-DSN-09 | 查不到 |
| U-18 | Vital Shell 的實際銷量、總工時、是否真的用 Godot（只有一篇部落格） | 它是本報告最重要的校準案例 | 部分查不到 |
| U-19 | Megabonk、DRG: Survivor、Vital Shell 的升級選項數；Thronefall 白天的時限；Dome Keeper 的挖礦時限 | F-DSN-01、F-DSN-11 | 查不到 |
| U-20 | Wanderburg 上市 3 個月後的走勢；The Crab Is Walking 有沒有可操作的英雄；「Ludogram 停止更新 MAC」是否屬實 | R-01 的翻案條件 | 需持續追蹤 |
| U-21 | 2025 年度的 Steam 年度回顧數字；2026 年是否有筆記沒找到的新爆款 | F-MKT-02、F-WHY-05 | 查不到 |
| U-22 | 兼職團隊的完成率與工期超支的統計 | R-04、R-11 | 查不到 |

**U-23　筆記中標為【記憶，未查證】的線索（都沒有來源，只能當成待查的假設）：**
- Steam 會在折扣達 20% 以上時寄信給願望清單用戶。
- Update Visibility Rounds（重大更新的曝光額度）的現行規則。
- 「滿 10 則評論會提高能見度」的門檻（筆記明確說找不到 Valve 的出處）。
- Brotato 沒有永久數值成長、只有解鎖；Brotato 武器的 Tier I–IV 合成。
- Thronefall 的白天不限時。
- Halls of Torment 的時機與 Diablo IV 上市有關。
- Cozy Space Survivors 的作者本來就是有知名度的特效美術與部落客（若屬實，他的願望清單與銷量對無名團隊偏樂觀）。
- 台灣銀行收美元電匯的費用（F-PRC-05 用的 0.3–1.5% 來自記憶）。
- DRG: Survivor 的升級是 3 選 1；BALL x PIT 是 2D。

## 建議自行驗證的事項

| 編號 | 要做或量測什麼 | 通過／不通過的門檻 | 大約工時或費用 |
|---|---|---|---|
| V-01 | 做「塌縮版」（巨獸部位進升級選單、沒有暫停建造、自動採集），和現行原型、純戰鬥版各讓 6–10 位玩過倖存者類的人試玩，順序隨機 | 通過：六成以上偏好塌縮版，且半數以上描述遊戲時主動提到巨獸。不通過：改走 R-02 | 30–50 人時 |
| V-02 | 在各版本中記錄每分鐘中斷次數與暫停時間占比 | 通過：每分鐘不超過 2 次、暫停時間不超過兩成（門檻參考 Halls of Torment 的節奏，【推論】） | 3–5 人時 |
| V-03 | 效能實驗：`_draw()` 對 MultiMesh、Dictionary 對平面陣列加空間格，在 300／1,000／2,000 隻敵人加投射物下量幀時間，Compatibility 渲染器，目標機器為 Steam Deck 或同級筆電 | 通過：300 隻時 16.6 ms 以內、1,000 隻時 33 ms 以內。不通過：降低上限或評估 GDExtension | 15–25 人時 |
| V-04 | 鉤子測試：做 2–3 組主視覺草圖與 5 秒動圖（活的巨獸、輪式堡壘、只有英雄），在相關社群或用 V-07 的廣告比較點擊率 | 通過：巨獸版點擊率最高且達 2% 以上（商店基準 2–4%） | 8–12 人時 |
| V-05 | 記錄商店頁上線頭兩週的願望清單 | 200 個以上通過；1,000 個以上為強 | 只需記錄 |
| V-06 | 試玩版公開兩週後看遊玩時間中位數與試玩轉願望清單比例 | 中位數 14 分鐘以上通過、22 分鐘以上為好；轉換率 10% 以上 | 只需記錄 |
| V-07 | 廣告診斷：在 Reddit 投 US$50–100 | 每個願望清單成本 US$0.8 以下才考慮加碼；US$2 以上就停 | 3 人時＋US$50–100 |
| V-08 | Steam Deck 實機：只用手把玩完一局；1280×800 下所有文字 12 px 以上且中文不缺字 | 全程 30 FPS 以上（目標 60）；沒有需要鍵盤滑鼠的畫面 | 10–15 人時，需借到實機 |
| V-09 | 完成 Steam 稅務問卷，記下後台顯示的扣繳稅率；問會計師三件事：Steam 收入的所得類別、是否需要營業登記、營業稅怎麼處理 | 得到書面或可引用的答案 | 3–5 人時＋諮詢費 |
| V-10 | 親自玩 MAC（以及有試玩版的相近作品），記錄：建造是否暫停、採集方式、一局幾分鐘、哪裡覺得單薄；同時打開 F-HYB-01 的連結核對數字 | 把答案補進 U-02 | 6–10 人時＋約 US$9–24 |
| V-11 | 在 Steamworks 定價工具查 US$4.99／5.99／6.99 的各幣別建議價，並與 Brotato、Vital Shell 的實際區域價比較 | 人民幣與新台幣價格不高於同級作品 | 1 人時 |
| V-12 | 匯出與存檔：乾淨的 Windows 機器加防毒軟體；Windows 與 Steam Deck 之間的 Auto-Cloud 同步；舊版存檔升級 | 沒有誤判攔截；存檔跨平台與跨版本可讀 | 6–10 人時 |
| V-13 | 找 5 位以上不認識的玩家試玩垂直切片，觀察前 10 分鐘 | 六成以上不經提醒就開第二局 | 5–8 人時 |
| V-14 | 依 U-01 的清單打開原始頁面核對數字，把差異記在附錄 E 之後 | 七項都核對完 | 3–4 人時 |

---

## 附錄 A：各作品個案檔

所有數字都是搜尋摘要層級。【官方】銷量常含多平台；【第三方估計】只看數量級。評論數後面的括號是快照日期。

### A-1　Vampire Survivors

| 欄位 | 內容 |
|---|---|
| 團隊與發行 | poncle（Luca Galante，起初一人）；自行發行。EA 前開發約 1 年，成本據稱約 £1,100（Wikipedia 摘要） |
| 引擎 | Phaser → Unity（2023-08-17）→ 2026 年有換成自研引擎的報導 |
| 日期 | itch.io 2021-03-31；Steam EA 2021-12-17；1.0 於 2022-10-20（EA 約 10 個月） |
| 價格 | US$2.99（首發 −10%）→ US$4.99（2022-09-21） |
| 評論 | 266,638 則、98.3%（2026-12-01，[Steambase](https://steambase.io/games/vampire-survivors/steam-charts)） |
| 銷量 | 【官方】2–3 個月內破 100 萬套；跨平台 2,700 萬名玩家，含免費行動版（2026-04，[The Game Business](https://www.thegamebusiness.com/p/the-vampire-survivors-developer-is)）。【第三方估計】Steam 650–1,180 萬套、US$2,000–3,940 萬（2026-11 至 12，多個資料站） |
| 同時在線峰值 | 77,061（2022-02-20） |
| EA 首發內容 | 7 角色、22 武器、12 個 PowerUp、1 關；開發者自估完成度約 60% |
| DLC 與更新 | Moonspell（2022-12-15，現價 US$0.99）、Foscari（2023-04-13）、Emergency Meeting（2023-12-18）、Operation Guns（2024-05-09）、Ode to Castlevania（2024-10-31，US$3.99）、Legacy of the Bloodmoon（2026-08-28，US$0.99，[Gematsu](https://gematsu.com/2026/08/vampire-survivors-dlc-legacy-of-the-bloodmoon-launches-august-28)）；免費更新 Ante Chamber（2025-10-28，含 4 人線上合作） |
| 衍生 | Vampire Crawlers（2026-04-21，US$9.99，卡牌構築，不是 bullet heaven） |
| 開發者自己的解釋 | 運氣、不知道為什麼成功；把起飛歸因於 2022-01-06 SplatterCatGaming 的影片（[Vice](https://www.vice.com/en/article/how-vampire-survivors-went-from-obscurity-to-27000-people-playing-at-once)） |

### A-2　Brotato

| 欄位 | 內容 |
|---|---|
| 團隊與發行 | Blobfish（Thomas Gervraud，一人）；Steam 自行發行；行動版 Erabit，主機版 Seaven Studio；2025-09 起由 Evil Empire 接手開發 |
| 引擎 | Godot 3.5 → 3.5.3，GDScript |
| 日期 | 試玩版 2022-05-02；EA 2022-09-27；1.0 於 2023-06-23（另一份筆記寫 06-28）（EA 約 9 個月） |
| 價格 | US$4.99，沒有變過；折扣快照 −40% 到 −50% |
| 評論 | 約 123,000 則、96%（2026-11，[Steambase](https://steambase.io/games/brotato/reviews)） |
| 銷量 | 【官方】EA 半年破 100 萬（2023-03）；Steam 破 200 萬（2023-06）；全平台「1,000 萬以上玩家」（2025-09，[1.0 新聞稿頁](https://www.gamespress.com/Brotato-10-Release)）。【第三方估計】Gamalytic 約 800 萬（500–1,100 萬）；Raijin 約 300 萬 |
| 同時在線峰值 | 38,905（2024-11-03） |
| 發售前 | EA 前約 40,000 個願望清單，來自試玩版、Going Rogue 活動與 6 月 Next Fest |
| DLC 與更新 | Abyssal Terrors（2024-10-25，US$3.99；整體褒貶不一、英文極度好評）；Primal Dread（2026-11-02，US$3.99）；免費本機合作（2024-10） |
| 開發者自己的解釋 | 查不到。官方只說明設計意圖是「倖存者式怪潮＋自走棋式商店」 |

### A-3　Halls of Torment

| 欄位 | 內容 |
|---|---|
| 團隊與發行 | Chasing Carrots（德國，約 5 人；從 Unity 轉到 Godot，第一款商業 Godot 專案）；自行發行；行動版 Erabit（2024-10-10）；PS5 與 Xbox 版 2025-10-28（透過 W4 Consoles） |
| 引擎 | Godot 4.0（EA）→ 4.2（2023-12）→ 4.3（1.0） |
| 日期 | 免費試玩版 Prelude 2023-03-09；EA 2023-05-24；1.0 於 2024-09-24（EA 約 16 個月） |
| 價格 | US$4.99 → US$6.66（1.0，首發 −25%） |
| 評論 | 約 30,000–32,000 則、95–96%（2026-10 至 11，[Steambase](https://steambase.io/apps/2218750)） |
| 銷量 | 【官方】首週 7 萬以上；約 2 個月 45.5 萬；2024-08 為 90.5 萬；2024-10 Steam 破 100 萬（[GamingOnLinux](https://www.gamingonlinux.com/2024/10/halls-of-torment-hits-1-million-sales-more-free-updates-planned/)）。【第三方估計】82.6–128 萬套、US$470–527 萬 |
| 同時在線峰值 | 26,061（2023-07-11，Asmongold 直播之後） |
| 內容 | EA：3 關以上、7 名以上角色、12 個以上頭目 → 1.0：6 關、11 角色、25 blessings |
| DLC | Supporter Pack US$3.99（2025-02-05）；The Boglands US$3.99（2025-10-28，褒貶不一） |
| 負評主題 | 30 分鐘單局偏長、刷、後期局外成長平淡、卡頓 |
| 開發者自己的解釋 | 刻意縮小範圍、提高發布頻率來降低風險（[Pieuvre](https://www.pieuvre.ca/?p=62650)） |

### A-4　Deep Rock Galactic: Survivor

| 欄位 | 內容 |
|---|---|
| 團隊與發行 | Funday Games；發行為 Ghost Ship Publishing（IP 持有者的發行品牌）。原型團隊是主創加 4 名全職、1 名兼職音效，原型一週完成 |
| 引擎 | Unity（Entities／Burst） |
| 日期 | 約 2023-03 公布；試玩版 2023-09；Next Fest 2023-10-09 到 10-16；EA 2024-02-14；1.0 於 2025-09-17（EA 約 19 個月） |
| 價格 | US$9.99 → US$12.99（2025-01-02，仍在 EA）；1.0 時 −30% |
| 評論 | 英文 23,838 則、極度好評；全語言 46,452 則（日期不明，[Steambase](https://steambase.io/apps/2321470)） |
| 銷量 | 【官方】首週 50 萬、約一個月 100 萬（[Game Developer](https://gamedeveloper.com/business/deep-rock-galactic-survivor-grows-to-sell-1-million-early-access-copies)）；2026-10-27 超過 200 萬。【第三方估計】120–240 萬套 |
| 同時在線 | 峰值約 56,943，高於原作；2026-06 約 1,233，長尾不大 |
| EA 首發內容 | 4 職業、40 武器、20 種敵人、3 個 biome |
| DLC | After Hours US$4.99；Heavy Duty €9.99（2026-04-30，褒貶不一）；Knockout US$9.99（Xbox 商店列價，2026-11-17） |
| 開發者自己的解釋 | 創新盡量壓低；HTMAG 的分析是「替熱門類型做衍生作」（F-WHY-01 的連結） |

### A-5　2025–2026 年的新作

| 作品 | 團隊、引擎、發行 | 日期與價格 | 評論（快照） | 銷量 | 鉤子與曝光 | 來源 |
|---|---|---|---|---|---|---|
| Megabonk | vedinad，一人，Unity，自行發行；2024-08 開工 | 2025-09-18，沒有 EA；US$9.99，首發兩週 −15% | 約 1.9–2.3 萬則、92–94%（2025-10）；Metacritic 88 | 【官方，媒體轉述】兩週 100 萬；【第三方估計】VGI 約 130 萬；峰值在線 117,336（2025-10-05） | 3D 第三人稱；2025-08 約 65,000 個願望清單；2025-02 Next Fest 試玩；實況主與 YouTuber | [Game World Observer](https://gameworldobserver.com/2025/10/03/megabonk-is-a-new-indie-hit-on-steam-the-games-sales-have-surpassed-one-million-copies)、[Wikipedia](https://en.wikipedia.org/wiki/Megabonk) |
| BALL x PIT | Kenny Sun 與小團隊，Unity，Devolver Digital | 2025-10-15，沒有 EA；US$14.99 | 約 26,600 則、約 95% | 【官方】24 小時 10 萬、5 天 30 萬、2025-12 破 100 萬、2026-08 達 200 萬 | 打磚塊＋局外建城；2025-06 Next Fest 遊玩數第 12 名；之後 3 次免費更新。有些榜單不把它算倖存者類 | [Gematsu](https://www.gematsu.com/2025/12/ball-x-pit-sales-top-one-million-three-free-content-updates-set-for-2026)、[Game File](https://www.gamefile.news/p/ball-x-pit-x-interview) |
| The Spell Brigade | Bolt Blaster Games，約 6 人，Unity，自行發行 | EA 2024-09-16 US$9.99；1.0 於 2026-04-29，報導為 US$12.99 | 13,000 則以上、極度好評（另有 5,030 則 86% 的快照） | 「100 萬」是套數還是玩家數，各來源不一 | 1–4 人線上合作；EA 期間 13 次大更新 | [80 Level](https://80.lv/articles/developing-the-spell-brigade-online-co-op-action-game-about-wizards)、[GameDaily](https://gamedaily.com/games/the-spell-brigade-launches-ps5-steam-million-players) |
| Vital Shell | MarvinWizard，一人兼職，Godot（單一來源） | 2026-01-07（Kotaku 寫 01-08），沒有 EA；US$4.79 → US$5.99（另一說法是牌價 US$5.99、首發八折） | 約 1,768 則、96%（2026-09-27） | 【第三方估計】US$190,000–237,000、4.4–5 萬套 | PS1 風機甲；發售時 17,826 個願望清單；細節見 F-MKT-08 | F-MKT-08 的連結 |
| Monsters are Coming! Rock & Road | Ludogram，Raw Fury | 2025-11-20；US$8.99；首日進 Game Pass | 見 F-HYB-01 | 見 F-HYB-01 | 「Tower-Survivor」 | F-HYB-01 的連結 |
| R.I.P. – Reincarnation Insurance Program | WarmCore Studio，2P Games | EA 2026-01-25；1.0 於 2026-09-15；US$12.99–14.99（說法不一） | 3,614 則（2026-12） | 【官方】超過 25 萬 | 刷寶 | [Steam 公告](https://steamcommunity.com/app/3985950/allnews/) |
| Yet Another Zombie Survivors | Awesome Games Studio（開發兼發行） | EA 2023-07-13；1.0 於 2026-08-20；US$14.99 | 6,277 則、94% | 【官方】三個平台合計約 100 萬 | 1.0 新增樞紐、故事、任務 | [Steam 公告](https://steamcommunity.com/games/2163330/announcements/detail/699898886413618286) |
| Soulstone Survivors | 開發商名稱筆記未列 | EA 2022-11；1.0 於 2025-06-17（EA 約 31 個月）；US$14.99 | 2.1 萬則以上、91% | 【官方】EA 期間破 100 萬 | 大型技能樹 | [Games Press](https://www.gamespress.com/Soulstone-Survivors-the-God-Making-Action-Roguelike-Launches-for-PC-Pl) |
| Jotunnslayer: Hordes of Hel | 查不到 | 1.0 於 2025-09-03（EA 約 8 個月） | 約 7,385 則、極度好評 | EA 期間 20 萬 | 同時上 PS5 與 Xbox；OpenCritic 79 | [PCGamesN](https://www.pcgamesn.com/jotunnslayer-hordes-of-hel/1-0-release) |
| Pathogenic | Aberrant Labs，Slug Disco | 2026-07-16；US$9.99 | 2,904 則、95% | 查不到 | 查不到 | [steampageanalyzer](https://www.steampageanalyzer.com/niches/bullet-heaven) |
| Tower of Babel: Survivors of Chaos | NANOO | 2026-05-26（日期有矛盾）；US$9.99 或 12.99 | 約 78%；英文 1,170 則、全語言 5,377 則 | 查不到 | 刷寶；玩家抱怨隨機性 | [Steam](https://store.steampowered.com/app/2665680/Tower_of_Babel_Survivors_of_Chaos) |
| Warhammer Survivors | Auroch Digital | 2026-11-10 | 約 920 則、72% | 查不到 | Warhammer IP | [DLCompare](https://www.dlcompare.com/gaming-news/warhammer-survivors-reviews-what-critics-and-players-say-90023) |
| Temtem: Swarm | 開發商名稱筆記未列 | 1.0 於 2026-04-02 | 約 77% | EA 期間 10 萬；2026-11 月均在線 33 人 | Temtem IP、合作 | [SteamDB](https://steamdb.info/app/2510960/charts/) |

## 附錄 B：對照作品完整表

主文 F-HYB 已列的作品只補充主文沒有的資料。

### B-1　倖存者 × 塔防／建造／守據點

| 作品 | 發售與價格 | 評價（快照） | 銷量訊號 | 問題或備註 | 來源 |
|---|---|---|---|---|---|
| Monsters are Coming! Rock & Road | 見 F-HYB-01 | 另一個未註明日期的快照：全語言 2,569 則、英文 1,225 則 | 見 F-HYB-01 | 2025-06 在 The MIX 公布；2025-08 Gamescom 釋出試玩版；Xbox Series 版 2026-08-06；靈感來自小說《The Inverted World》 | F-HYB-01 的連結、[CGMagazine](https://www.cgmagonline.com/review/monsters-are-coming-rock-road/) |
| Achilles: Survivor | 價格查不到 | 1,378–1,602 則、81–83% | 【第三方估計】Raijin 3.71 萬套／US$22.07 萬（2026-07-28）；另一站 8.9 萬套 | 局內蓋防禦建築；玩法細節查不到 | [Raijin](https://raijin.gg/app/2922410/Achilles_Survivor)、[Steam](https://store.steampowered.com/app/2922410) |
| Sineus Arena Survivors | 2026-06-22；約 C$12.99 | 758–1,119 則、約 74% | 查不到 | 像未完成、重複、效能差、被說像 Megabonk；3D 加塔防加 1–4 人合作 | [GG.deals](https://gg.deals/game/sineus-arena/)、[VaporLens](https://vaporlens.app/app/4227400/sineus_arena_survivors) |
| Desperate Place | 2025-04-22；約 US$7 | 褒貶不一，249 則 | 查不到 | 塔的效力與資源管理失衡 | [GamePressure](https://www.gamepressure.com/games/desperate-place/z06d51)、[Steam](https://store.steampowered.com/app/3058140) |
| They Are Coming | EA 2023-10-30；US$2.99 | 91%，322 則（另一快照 637 則） | 查不到 | 橫向射擊加塔防加基地 | [Steam](https://store.steampowered.com/app/2630080) |
| Sun Down Survivors | 2023-02-24 | 約 51%，194 則 | 查不到 | 倖存者加基地加農場 | [Steam](https://store.steampowered.com/app/2308360) |
| Sons of Valhalla | 2024-04-05 | 67%，970 則 | 查不到 | 英雄加基地 | [Notebookcheck](https://www.notebookcheck.net/This-Viking-strategy-game-loved-by-67-of-players-is-now-75-off-on-Steam.1340198.0.html) |
| Outpost: Infinity Siege | 查不到 | 43.5%，4,179 則 | 查不到 | 第一人稱射擊加塔防加移動基地 | [PCGamesN](https://www.pcgamesn.com/outpost-infinity-siege/player-count-mixed-reviews) |
| Emberward | EA；US$14.99 | 約 97%，約 3,095 則 | 峰值在線 1,367（2024-07-27） | 沒有英雄的迷宮式塔防 | [SteamDB](https://steamdb.info/app/2459550/charts) |
| Heretic's Fork | 查不到 | 極度好評，3,092 則 | 【第三方估計】約 26.7 萬套（各站估計差到 4 倍） | 卡牌建塔，沒有英雄 | [VaporLens](https://vaporlens.app/app/2181610/heretics_fork/stats/details) |
| Pesticide Not Required | 查不到 | 808–819 則 | 【第三方估計】2.18 萬套／US$12.06 萬 | 倖存者加農場 | [Raijin](https://raijin.gg/app/2479320/Pesticide_Not_Required) |
| Bore Blasters | 查不到 | 751 則、約 81% | 查不到 | 採礦射擊 | [Steambase](https://steambase.io/games/bore-blasters/reviews) |
| Towercore: Survivors、Swarmhold、Lone Tower、Pixel Survivors: Defense | EA 或未發售 | 0–3 則；Pixel Survivors: Defense 的試玩版 21 則 | 查不到 | 幾乎沒有評論 | [Towercore](https://store.steampowered.com/app/2630210)、[Swarmhold](https://store.steampowered.com/app/3965480)、[Pixel Survivors: Defense](https://store.steampowered.com/app/4074880/) |

### B-2　相鄰類型：日夜防禦、roguelike 塔防、採礦防守、移動基地、巨獸聚落

| 作品 | 團隊與發行 | 發售與價格 | 評價（快照） | 銷量訊號 | 備註 | 來源 |
|---|---|---|---|---|---|---|
| Thronefall | Grizzly Games（2 人），Unity，自行發行 | EA 2023-08-02 US$6.99；1.0 於 2024-10-11 US$12.99 | 約 96%，23,271 則（2026-07） | 見主文；另有 VaporLens 模型估 205 萬套 | 短、可預測；解鎖要刷 | [GameDiscoverCo](https://newsletter.gamediscover.co/p/deep-dive-how-thronefall-went-minimal)、[Steambase](https://steambase.io/games/thronefall/reviews) |
| Dome Keeper | Bippinbits，Godot，Raw Fury | 2022-09-27；約 US$18 | 92%，約 2.2 萬則（2026-07） | 【官方】100 萬玩家（2024-09）；【第三方估計】50–62.5 萬套（另有到 114 萬的估計） | 首發 20 種語言 | [HTMAG](https://howtomarketagame.com/2022/10/17/how-dome-keeper-achieved-a-million-dollar-launch/) |
| Gnomes | Dystopian（2 人，約 10 個月；人數與工期為二手說法） | 2025-04；US$9.99 | 約 95%，約 1,700–1,800 則 | 【論壇/自述】毛收入 US$367,484 | 發售時 14,510 個願望清單 | [HTMAG](https://howtomarketagame.com/2025/08/13/gnomes-tower-defense-with-10-month-dev-time-hits-367484/) |
| Sir, We Have an Orc Problem | 2 人，約 4 個月 | 2026-07 報導；價格查不到 | 查不到 | 24 小時 US$361,657；發售時 15 萬願望清單 | 放置加塔防 | [HTMAG](https://howtomarketagame.com/2026/08/18/the-week-of-the-golden-age/) |
| Wall World／Wall World 2 | Alawar | 2023-04-05，約 US$5／2025-11-11 | 91%／73%（1,889 則） | 2 個月 20 萬套／【第三方估計】4.56 萬套 | 續作被批太刷、拿掉無限牆 | [Raijin](https://raijin.gg/app/3467710/Wall_World_2)、[GamesRadar](https://gamesradar.com/games/roguelike/the-usd5-roguelike-banger-that-turned-terraria-into-a-sci-fi-tower-defense-game-is-getting-a-bigger-deeper-sequel) |
| The King is Watching | Hypnohead，tinyBuild | 2025-07 | 查不到 | 超過 60 萬套；中國占 39% | | [GameDiscoverCo](https://newsletter.gamediscover.co/p/how-the-king-is-watching-sold-200k) |
| 9 Kings | Sad Socket，Hooded Horse | EA 2025-05-23 | 極度好評，約 2 萬則 | 超過 80 萬套 | 平衡、深度、當機 | [GamesMarkt](https://www.gamesmarket.global/9-kings-sells-over-800-000-copies/) |
| Nordhold | StunForge | 2025-03；US$19.99 | 87–89% | 【官方】13 萬以上；【第三方估計】Raijin 7 萬 | | [Raijin](https://raijin.gg/app/3028310/Nordhold) |
| Tower Dominion | Parallel 45 | 2025-05；US$17.49 | 86% | SteamSpy 5–10 萬 | | [SteamDB](https://steamdb.info/app/3226530) |
| Dream Engines: Nomad Cities | Suncrash | EA 2021-07 | 大多好評，約 550 則 | 查不到 | 自動化複雜、重複 | [Steam](https://store.steampowered.com/app/1076750) |
| Lumencraft | 查不到（Godot） | 查不到 | 大多好評，1,280 則 | 查不到 | | [Steambase](https://steambase.io/games/lumencraft/reviews) |
| Wanderburg | 見 F-HYB-03 | | | | 1.0 目標 2027 年第 2 季 | F-HYB-03 的連結 |
| The Wandering Village | Stray Fawn | EA 2022-09-14；1.0 於 2025-07-17；US$29.99 | 約 7,600 則、極度好評 | EA 兩天 5 萬、EA 期間超過 20 萬 | Kickstarter 約 US$15 萬（另有標題寫超過 250%） | [80 Level](https://80.lv/articles/the-wandering-village-developer-branches-out-into-game-publishing) |
| Beyond These Stars | Balancing Monkey，Hooded Horse | 2026-10-16；US$29.99 | 71%，117 則（早期） | 發售前 25 萬願望清單 | 太空鯨背上的城市 | [Games Press](https://www.gamespress.com/space-whale-city-builder-beyond-these-stars-out-now) |
| The Crab Is Walking | Hypnohead，tinyBuild | 2026-09-14／15 公布；2027 年測試 | 無 | 無 | 巨蟹背上的 roguelite 城建加自動戰鬥 | [Gematsu](https://www.gematsu.com/2026/09/tinybuild-and-hypnohead-announce-roguelite-city-builder-the-crab-is-walking-for-pc) |


## 附錄 C：失敗案例與「小成功」案例

### C-1　失敗、取消或不如預期

| 案例 | 團隊與時間 | 價格 | 願望清單 | 結果 | 自述或可見的原因 | 來源 |
|---|---|---|---|---|---|---|
| Star Survivors | 約 9 個月（2022-12 起） | 未發售 | — | 2023-09-27 取消 | 核心不好玩、做太慢、數百款競品先上市 | 【論壇/自述】[postmortem](https://dandoesathing.itch.io/star-survivors/devlog/612575/postmortem) |
| Archetype | 約 17 個月（原訂一個月一個原型） | 查不到 | 343 | 收入據稱 US$134（未確認） | 範圍失控（2D 改 3D） | 【論壇/自述】[retrospective](https://serfofcinder.itch.io/archetype-portal-to-hell/devlog/866477/a-retrospective) |
| Dipso Facto | 原型 6 個月 | 未發售 | — | 主動停止 | 自行停損 | 【論壇/自述】[postmortem](https://kcpm.itch.io/dipso-facto/devlog/671186/postmortem-dipso-facto) |
| PUTRID SHOT ULTRA | 一人，首作 | 查不到 | 620 | 3 週 285 套；一年約 840 套 | 願望清單太少 | 【論壇/自述】[postmortem](https://abhisundu.github.io/posts/psupostmortem/) |
| 兄弟檔的雙搖桿射擊（名稱查不到） | 2 人，首作 | 查不到 | 550 | 一週 40 套、淨收入 US$166 | 被當成仿作、沒有聲量 | 【論壇/自述】Reddit r/gamedev（2024-09），鏡像 axebps-redlib.hf.space/r/gamedev/comments/1f8ynlu |
| Alien Shepherd（類型未確認） | 首作 | 查不到 | 80 | 11 套、US$46 | 沒有觀眾 | 【論壇/自述】[devlog](https://volnt.itch.io/alien-shepherd/devlog/351914/release-postmortem) |
| Grind Survivors | 有發行商 Assemble | 查不到 | 6.5 萬 → 10 萬以上 | 自述全平台近 10 萬套；好評率 89% → 約 70% | 發售後品質 | 【論壇/自述】[LinkedIn](https://ua.linkedin.com/in/vlada-pyanik)、[Raijin](https://raijin.gg/app/3816930/Grind_Survivors) |
| Pathfinder: Gallowspire Survivors | 工作室，有 IP | 查不到 | 查不到 | 褒貶不一，559 則 | 玩家說不夠 Pathfinder | [Steam](https://store.steampowered.com/app/2388460) |
| Renfield | 工作室或發行商作品 | US$4.99 | 查不到 | 約 840 則；峰值在線 339 | 無官方說法 | [SteamDB](https://steamdb.info/app/2354600/charts) |
| Whisker Squadron: Survivor | Kickstarter US$57,693；EA 18 個月 | 查不到 | 查不到 | 【第三方估計】1.29 萬套、US$15.5 萬 | 無官方說法 | [Raijin](https://raijin.gg/app/2140100/Whisker_Squadron_Survivor) |
| Temtem: Swarm | 有 IP | 查不到 | 查不到 | EA 10 萬；1.0 後約 77%；2026-11 月均在線 33 人 | 無官方說法；筆記判定不算失敗，只作玩家流失的對照 | [SteamDB](https://steamdb.info/app/2510960/charts/) |
| Warhammer Survivors | 有 IP | 查不到 | 查不到 | 約 920 則、72%（2026-11） | 無官方說法 | F-WHY-01 的連結 |
| Sea of Survivors | Gnomes 的同一組開發者 | 查不到 | 查不到 | 412 則（極度好評級距；好評率數字筆記沒有記錄） | 相對於 Gnomes 的落差，不是失敗 | [HTMAG](https://howtomarketagame.com/2025/08/13/gnomes-tower-defense-with-10-month-dev-time-hits-367484/) |
| Wall World 2 | 續作 | 查不到 | 查不到 | 【第三方估計】4.56 萬套、73% | 太刷、拿掉無限牆 | 附錄 B-2 |

### C-2　「小成功」

| 案例 | 團隊與時間 | 價格 | 願望清單 | 結果 | 來源 |
|---|---|---|---|---|---|
| Cozy Space Survivors | 一人，約 650 小時，Godot | US$2.99 | 1,696 | 首月 1,608 套；首年稅前 US$14,604 | F-MKT-08 |
| Vital Shell | 一人兼職，約 15 個月 | US$4.79 → 5.99 | 240（頭兩週）→ 17,826（發售日） | 約 1,768 則、96%；估 US$190,000–237,000 | F-MKT-08 |
| Void Scrappers | 一人 | US$3.99 | 查不到 | 567–620 則；估約 US$43,000 | [Defold 部落格](https://defold.com/2023/03/13/Releasing-Void-Scrappers-on-Nintendo-Switch/) |
| Picayune Dreams | 查不到 | US$4.99 | 查不到 | 約 4,054 則 | [SteamDB](https://steamdb.info/app/2088840) |
| Army of Ruin | 查不到 | 查不到 | 查不到 | 2,765 則 | [Steambase](https://steambase.io/apps/1918040) |
| Time Wasters | 查不到 | 查不到 | 查不到 | 2,599 則 | [Steambase](https://steambase.io/games/time-wasters/reviews) |
| Nomad Survival | 查不到 | 查不到 | 查不到 | 約 2,168 則 | [SteamDB](https://steamdb.info/app/1929870/charts) |
| Bounty of One | 查不到 | 查不到 | 查不到 | 2,996 則 | [SteamDB](https://steamdb.info/app/1968730) |
| Karate Survivor | 查不到 | 查不到 | 查不到 | 2,873 則 | [Game Developer](https://gamedeveloper.com/press-release/1980s-action-movies-meets-melee-roguelike-martial-arts-in-karate-survivor-available-today-on-pc) |
| Gnomes（塔防，對照用） | 2 人，約 10 個月 | US$9.99 | 14,510 | 毛收入 US$367,484 | 附錄 B-2 |

評論數為 2026 年下半年的快照，日期不一。這幾款的收入多數查不到。

## 附錄 D：2027 年日曆

標「官」的是 Steamworks 行事曆或 Valve 公告（經媒體或搜尋摘要轉述）；標「估」的是推測。使用前請對照 [Steamworks 活動頁](https://partner.steamgames.com/doc/marketing/upcoming_events) 與 [PC Gamer 的整理](https://www.pcgamer.com/games/steam-reveals-all-the-sale-dates-and-themed-events-for-the-first-half-of-2027/)。

| 日期 | 事件 | 類別 | 與本專案的關係 |
|---|---|---|---|
| 2026-12-03／04 到 12-10／11 | Bullet Heaven Festival 4.0（社群主辦） | 媒體 | 活動到 12-10 仍在進行，報名已過；追蹤 5.0 |
| 2026-12-17 到 2027-01-04 | 冬季特賣 | 官 | 無 |
| 2027 年初 | Valve 公布 Next Fest 改版細節；每日／週末／週中特惠退役 | 官 | 影響 R-10、R-13 |
| 2027-01-14 到 01-18 | Desktop Companion Fest | 官 | 不符合 |
| 2027-01-21 到 01-24 | Taipei Game Show | 媒體 | 徵件已過 |
| 2027-01-25 到 02-01 | Shop Keeper Fest | 官 | 不符合 |
| 2027-02-04 到 02-08 | Sheep Fest | 官 | 不符合 |
| 2027-02-08 到 02-15 | Couch Co-Op Fest | 官 | 不符合 |
| 2027-02-22 到 03-01 | Next Fest 2 月場：**已取消** | 官 | |
| 2027-03-08 到 03-15 | Rhythm Fest | 官 | 不符合 |
| 2027-03-18 到 03-25 | 春季特賣 | 官 | 商店頁上線避開這一週 |
| 2027-03-29 到 04-05 | Dinos vs. Robots Fest | 官 | 題材若沾得上邊可查報名條件【推論】 |
| 2027-04-12 到 04-19 | Racing Fest | 官 | 不符合 |
| 2027-04-22 到 04-26 | Witch Fest | 官 | 不符合 |
| **2027-04-25 23:59（太平洋時間）** | **Next Fest 6 月場報名截止** | 官（單一來源） | R-10 的檢查點 |
| 2027-04-26 到 05-03 | Fighting Fest | 官 | 不符合 |
| 2027-05-10 到 05-17 | RTS Fest | 官 | 與塔防相近但不同類 |
| 2027-05-31 到 06-03 | Mountaineering Fest | 官 | 不符合 |
| **2027-06-14 到 06-21** | **Next Fest 6 月場** | 官 | 發售日必須在 06-21 之後 |
| 2027-06-24 到 07-08 | 夏季特賣 | 官 | 不要在這段期間發售或首次公開試玩版 |
| 2027 下半年 | 主題節慶清單 | 未公布 | 看有沒有 Bullet Fest 或 Tower Defense Fest |
| 2027-10（估） | Next Fest 10 月場 | Valve 稱計畫中，日期未公布 | R-10 預設場次 |
| 2027 秋、冬 | 秋季特賣、冬季特賣 | 未公布 | 發售日與特賣相隔 30 天以上 |
| 2027-12（估） | Bullet Heaven Festival 5.0 | 未公布 | 向 Human Qube Games 或 Erabit 確認報名方式 |

2026 年的參考：Valve Tower Defense Fest 在 03-09 到 03-16；Valve Bullet Fest 在 06-08 到 06-15；一份第三方活動列表寫 Bullet Heaven Festival 4.0 的報名截止在 2026-09-17（約活動前兩個半月）；主辦方的報名規則查不到。

## 附錄 E：來源互相矛盾的地方

| 編號 | 主題 | 說法 A | 說法 B（及其他） | 本報告的處理 |
|---|---|---|---|---|
| E-01 | MAC 銷量 | Raijin 11.86 萬套（2026-07-22） | Raijin 另一快照 17.7 萬；VGI 21.1 萬；GameMetrics 23.4 萬 | 寫成 12–23 萬的區間，沒有官方數字 |
| E-02 | MAC 評論數與好評率 | 英文 81–82%、1,031–1,394 則 | 全語言約 77%、1,614–1,775 則；另一快照 2,569 則 | 視為不同日期與語言範圍 |
| E-03 | Wanderburg 銷量 | Raijin 3.6 萬（2026-09-13，過期） | Raijin 11.6 萬；Markan 7.2–19.8 萬；開發商稱 3 天 15 萬以上 | 不做判斷，列入 U-20 |
| E-04 | Wanderburg 峰值在線 | 8,834 | 10,550 | 寫成區間 |
| E-05 | Thronefall 銷量 | 官方 100 萬以上（含其他平台） | GameDiscoverCo EA 頭兩個月 31.5 萬；Raijin Steam 56 萬；VaporLens 205 萬 | Steam 單平台數字未知 |
| E-06 | 類型收入中位數 | US$1,100（951 款） | US$1,200–1,500；US$6,400（只算有評論的付費作品） | 並列，並說明口徑 |
| E-07 | Steam 2026 年新作收入中位數 | US$1,728 | 約 US$290 | 並列 |
| E-08 | Bullet Heaven 標籤款數 | 1,318 款（已發售 565） | 其他站 951–1,537；同一站另有「107 款樣本」的口徑 | 年度款數只用同一來源 |
| E-09 | 願望清單轉換是否下降 | HTMAG：首月 0.22，較過去減半 | GameDiscoverCo：沒有下降（樣本為超過 25,000 個願望清單的遊戲） | 規劃用較保守的 HTMAG 數字 |
| E-10 | Popular Upcoming 門檻 | 舊說 7,000 | 抽樣中位數 13,270；單一來源約 100,000 | 不列入計畫目標 |
| E-11 | 發售時願望清單分級 | 少於 6,000／6,000／30,000／150,000 | 5,000／8,000／50,000／90,000；另有 30,000–50,000 與 100,000 以上的版本 | 不採用任何一組 |
| E-12 | Next Fest 收穫中位數 | 問卷 806（2026-02） | 「真實中位數」約 200；約 125（2026-10，無出處） | 用進場少於 1,000 → +322 這組 |
| E-13 | Next Fest 的預測因子 | 進場基數（相關 0.825） | 動能略勝基數（0.61 對 0.47）；另有分析說成長率略呈負相關 | 以「先累積再進場」為建議 |
| E-14 | 試玩玩家轉願望清單 | 19.3–24.5% | 5–10%；廠商說 15–37.5% | V-06 門檻取 10% |
| E-15 | 發售後是否保留試玩版 | 2021 年：永久保留 | 2026-02：一個月內看不出差異 | 不下結論 |
| E-16 | Brotato 銷量 | 官方 Steam 200 萬（2023-06）、全平台 1,000 萬玩家（2025-09） | Raijin 約 300 萬；Gamalytic 約 800 萬 | 並列 |
| E-17 | Brotato 1.0 日期 | 2023-06-23 | 2023-06-28 | 以 06-23 為主，並註明 |
| E-18 | DRG: Survivor 銷量 | 官方 200 萬以上（是否只算 Steam 不明） | 第三方 120–240 萬 | 並列 |
| E-19 | Halls of Torment 1.0 內容與價格 | 兩份新聞稿的內容數字不同 | SteamDB 最低價 US$3.74 顯示折扣可能先套在舊價上 | 用 6 關、11 角色與 US$6.66 |
| E-20 | Halls of Torment 的範圍策略 | 刻意做小 | 另有說法稱下一款會做大 | 只引用前者 |
| E-21 | Megabonk | 兩週 100 萬（開發者） | VGI 約 130 萬；另有站台估 410 萬；峰值在線 102,407 與 117,336（不同日期） | 用官方與 VGI |
| E-22 | The Spell Brigade | 「賣出 100 萬套」 | 「100 萬名玩家」；評論數 13,000 以上對 5,030 則 | 標註不確定 |
| E-23 | Vital Shell | 估計收入 US$190,000 | US$237,000；發售日 01-07 對 01-08 | 寫成區間 |
| E-24 | Dome Keeper | 官方「100 萬玩家」 | 第三方 50–114 萬套 | 並列 |
| E-25 | Nordhold | 官方 13 萬以上 | Raijin 7 萬 | 並列 |
| E-26 | 折扣上限與冷卻 | 95%、30 天 | 舊報導 90%、28 天 | 以 Steamworks 現行頁面為準（V-14） |
| E-27 | 在特賣或活動期間發售 | HTMAG 2026-02-18：有利 | Toki Tori 2+ 的個案顯示不利 | 建議相隔 30 天 |
| E-28 | 2027 年 2 月 Next Fest | 舊指南仍寫舉行 | 多家媒體報導 2026-11-30 已取消 | 以取消為準 |
| E-29 | Bullet Heaven 官方標籤日期 | 2026-05-18 | 05-19 或 05-20 | 寫 2026-05 |
| E-30 | Steam 簡體中文占比 | 2026-09 為 31.39% | 單月波動大，2026-10 英文升到 39.04% | 視為約三成 |
| E-31 | AI 揭露與銷量 | 評論數少約 53% | 這是相關性，不是因果；樣本只到 2025-10 | 當成風險而非定論 |
| E-32 | 第三方收入口徑 | games-stats 給「淨收入」 | Raijin 與 steampageanalyzer 給「毛收入」 | 不跨站比較 |
| E-33 | BALL x PIT 是否算倖存者類 | 多數報導歸入 | 有些榜單歸為打磚塊 roguelite | 引用時加註 |
| E-34 | Halls of Torment EA 長度 | 約 16 個月 | 另一份筆記寫 17 個月 | 寫約 16 個月 |

## 附錄 F：原始筆記索引

筆記位置：`research_notes/倖存者類遊戲 Steam 市場與設計研究/`。每份筆記開頭都有「決策摘要」，其中第二輪、第三輪補查的內容優先於較早的段落。筆記裡標【記憶，未查證】的段落不可當成事實引用。

| 檔案 | 內容 |
|---|---|
| `01_vampire_survivors_brotato.md` | Vampire Survivors 與 Brotato 的個案檔：日期、價格、銷量、DLC、成功因素的證據分級 |
| `02_halls_of_torment_drg_survivor.md` | Halls of Torment 與 Deep Rock Galactic: Survivor 的個案檔 |
| `03_new_hits_2025_2026.md` | 2025–2026 年新作（Megabonk、BALL x PIT、The Spell Brigade、Vital Shell 等）、官方標籤與節慶事件 |
| `04_market_size_revenue_distribution.md` | 供給量、Steam 全站與類型的收入與評論分布、評論換銷量倍數、首年收入情境表 |
| `05_design_anatomy_parameters.md` | 各遊戲設計參數對照、核心與差異化、設計負評主題、預設參數建議 |
| `06_hybrid_survivors_td_building.md` | 倖存者 × 塔防／建造混合作品的對照表與 MAC 深入分析 |
| `07_adjacent_base_defense_mobile_base.md` | 日夜防禦、roguelike 塔防、採礦防守、移動基地、巨獸聚落類作品 |
| `08_steam_discoverability_marketing.md` | 願望清單基準、Next Fest、試玩版、節慶、創作者、廣告、發行商、發售機制、2027 日曆 |
| `09_pricing_finance_localization.md` | 價格、區域定價、折扣、DLC、EA 與 1.0、入帳比例模型、損益兩平、在地化、外包、AI 揭露 |
| `10_failures_postmortems.md` | 失敗與小成功案例、原因排序、事前驗屍 |
| `11_godot_technical.md` | Godot 版本現況、Brotato 與 Halls of Torment 的技術做法、效能數據、Steam 與 Steam Deck 整合、原型程式的風險與實驗清單 |
| `12_closest_comparables_deep_dive.md` | MAC、Wanderburg、The Crab Is Walking 三款最接近作品的深入比較 |
