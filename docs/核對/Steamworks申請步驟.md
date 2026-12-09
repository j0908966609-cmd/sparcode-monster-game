# Steamworks 申請步驟（給成員一照著做）

查詢日期：**2026-12-09**。
讀者：成員一（Steamworks 簽約人，台灣個人身分、尚未登記工作室，用 Mac）。
依據：`docs/立案/立案結論.md` §6、§7、§8（D-009、D-014）。上架費、抽成、退款、稅務、Next Fest 已在 `docs/核對/Steam規則核對.md` 核對，這裡只引用，不重複。

**這件事只能成員一本人做。** 申請過程要填身分、銀行、稅務資料並付款，AI 不會也不能代辦。AI 能做的只有：解釋官方文件、幫忙檢查你「打算怎麼填」的邏輯（不含真實資料）。

本文件不是法律或稅務建議。D-014 已決定不諮詢會計師，所以稅務相關的地方只寫官方頁面查得到的內容。

## 這次查詢的限制（很重要）

這次工作環境**打不開** `partner.steamgames.com`、`irs.gov`（網路設定沒有放行這些網域），所以**沒有一頁是直接讀到全文的**。本文件的新內容都來自搜尋工具對官方頁面的摘要。因此標記比平常保守：

| 標記 | 意思 |
|---|---|
| **已確認** | `Steam規則核對.md` 已經在官方頁面讀到的（直接引用那份文件） |
| **推測（搜尋摘要）** | 搜尋工具指向官方頁面並給出摘要或摘句，但我沒有親眼讀到頁面全文。摘句是搜尋工具給的，可能不是逐字原文 |
| **推測** | 官方沒有直接這樣寫，是推出來的，或只有媒體轉述 |
| **未查到** | 搜尋過，沒有找到官方寫法 |

**開始申請前，請成員一自己打開每一步附的官方連結看一次**（用瀏覽器登入 Steam 後就能看）。和本文件不一樣的地方以官方頁面為準。

---

## 1. 結論

| 問題 | 答案 |
|---|---|
| 現在就可以開始申請嗎？ | **可以，而且建議現在就做。** 官方流程沒有要求先有公司或先有遊戲成品；個人可以用「獨資（Sole Proprietorship）」的形式簽約（推測（搜尋摘要））。立案結論 §8 也把「申請 Steamworks」排在原型階段。 |
| 整個流程大概幾天？ | 自己動手填的時間約 1–2 小時。之後等審核：官方寫法有兩種，稅務與銀行資料驗證「2–7 個工作天」（已確認），另一頁寫整個文件流程「15–30 天」、稅號驗證最長 30 天（推測（搜尋摘要））。**抓 1–4 週**比較保險。 |
| 付費後多久才能發售？ | 官方有等待期，但**這次查到兩個數字：30 天（`Steam規則核對.md` 記為已確認）和 21 天（這次搜尋摘要顯示的英文版寫法）**。以較長的 30 天規劃。對本專案沒有影響：12 月或 1 月付費，7 月底才發售。 |
| 哪一步最容易卡住？ | **名字不一致。** 簽約用的法定姓名、銀行戶名、稅務問卷上的名字，三個要完全一樣（已確認銀行戶名要和法律名稱一致）。第二容易卡的是銀行帳戶收不了美元電匯。 |
| 要花多少錢？ | Steam Direct 上架費 US$100（已確認，不能退款，產品調整後毛收入達 US$1,000 後回收）。銀行收美元電匯的手續費另計（未查到，問銀行）。 |

### 開始前先準備好

- [ ] **一個自己的 Steam 帳號**，已開 Steam Guard 手機驗證器、綁定手機號碼（理由見步驟 1）。建議用平常自己的帳號或另開一個專門用的，之後不能隨便換人。
- [ ] **護照或其他有英文姓名的身分證件**。法定姓名的英文拼法以護照為準（推測：官方只說要法定姓名、不能用暱稱；用護照拼法是為了和銀行英文戶名對得上）。
- [ ] **一個自己名下、能收美元電匯（SWIFT）的銀行帳戶**。先打電話或到網銀確認：英文戶名怎麼寫、SWIFT 代碼、分行英文名稱與地址、收美元匯入匯款要不要先開外幣帳戶、手續費多少。
- [ ] **稅號（TIN）**。W-8BEN 需要外國或美國的稅號（已確認）。台灣個人要填什麼號碼，官方沒寫（未查到，見步驟 6）。
- [ ] **一張可以付 US$100 的付款方式**（信用卡等 Steam 支援的付款方式；不能用 Steam 錢包餘額——推測（搜尋摘要））。
- [ ] **英文地址**（和證件或銀行資料一致的寫法）。
- [ ] 和成員二確認：這筆 US$100 依立案結論 §7 兩人平分、記在共用試算表。

---

## 2. 逐步清單

除非另外寫，**每一步都是成員一做**。

### 步驟 0：準備（開始填之前）

| 項目 | 內容 |
|---|---|
| 誰做 | 成員一 |
| 要多久 | 半天到數天（看銀行回覆速度） |
| 花費 | 0（若要新開外幣帳戶，依銀行規定） |
| 要準備 | 上面「開始前先準備好」的清單 |
| 官方連結 | [Onboarding](https://partner.steamgames.com/doc/gettingstarted/onboarding)、[Onboarding FAQ](https://partner.steamgames.com/doc/gettingstarted/faq) |

把三個地方要用的名字先寫在紙上（不要貼給 AI、不要放 GitHub），確認一字不差：
1. 簽約時填的法定姓名（Legal Name／Company Name）
2. 銀行帳戶的英文戶名
3. 稅務問卷上的姓名

### 步驟 1：Steam 帳號與安全設定

| 項目 | 內容 |
|---|---|
| 要多久 | 10–20 分鐘 |
| 花費 | 0 |
| 要準備 | 手機（裝 Steam 手機 App）、手機號碼 |
| 官方連結 | [Steam Direct 入口](https://partner.steamgames.com/steamdirect)、[Managing Your Steamworks Account](https://partner.steamgames.com/doc/gettingstarted/managing_users) |

- 用要當簽約人的那個 Steam 帳號登入 `partner.steamgames.com`。
- 開啟 Steam Guard 手機驗證器，並在帳號綁定手機號碼。
  - 官方「申請時就必須有 Steam Guard」的寫法：**未查到**。
  - 但之後一定會用到（推測，來源是 2023 年 10 月的多家媒體轉述 Valve 公告，例如 [PC Gamer](https://www.pcgamer.com/steam-malware-attack-new-security)）：已發售遊戲要把新版本設到預設分支、或管理員要加新使用者時，Steam 會傳簡訊驗證碼；沒有手機號碼就做不了。**加成員二進來（步驟 9）就會用到**，所以現在先設好。
- 帳號是不是「受限帳號」（沒在 Steam 消費滿 US$5）會不會擋住申請：**未查到**。付了 US$100 上架費之後是否就解除受限也未查到。

### 步驟 2：填公司／個人資料（法定名稱）

| 項目 | 內容 |
|---|---|
| 要多久 | 10–15 分鐘 |
| 花費 | 0 |
| 要準備 | 護照英文姓名、英文地址 |
| 官方連結 | [Onboarding](https://partner.steamgames.com/doc/gettingstarted/onboarding)、[Onboarding FAQ](https://partner.steamgames.com/doc/gettingstarted/faq) |

以個人名義簽約的填法（都是推測（搜尋摘要），來源是上面兩頁）：
- **公司形式（Company Form）選「Sole Proprietorship」（獨資／個人）**。
- **公司名稱（Legal Company Name）填自己的法定姓名（名＋姓）**，不要填 SparCode。官方 FAQ 的摘句：「Do not enter an alias or nickname during the onboarding process.」；公司名稱不能用 DBA 或「friendly name」。
- 這個名字要和銀行文件、美國國稅局（IRS）稅務文件上的名字一致。
- 摘句：「it's OK to onboard as an individual, but your bank account will need to be under the same name you provided for Legal Company Name」。

「SparCode」放哪裡：
- 商店頁顯示的開發者／發行者名稱是之後在商店頁設定裡另外填的，和法定名稱是分開的（推測：官方另有[開發者與發行者首頁](https://partner.steamgames.com/doc/store/creator_homepage)文件；「商店顯示名稱可以不同於法定名稱」這句話本身未查到，登入後台後確認）。D-009 決定顯示 SparCode。
- Steamworks 合作夥伴帳號本身也可能有一個「顯示用的夥伴名稱」欄位：**未查到**，要看後台。

### 步驟 3：數位簽署文件

| 項目 | 內容 |
|---|---|
| 要多久 | 20–40 分鐘（建議把條款讀完） |
| 花費 | 0 |
| 要準備 | 無 |
| 官方連結 | [Onboarding](https://partner.steamgames.com/doc/gettingstarted/onboarding) |

- 要在線上簽兩份文件：**保密協議（NDA）**和 **Steam 發行協議（Steam Distribution Agreement，SDA）**（推測（搜尋摘要）：這兩份文件的名稱出現在官方頁的其他語言版本，英文版摘要沒有列出名稱）。
- 簽的人就是法律上的簽約人，之後這個帳號會有「Actual Authority」（實質授權）：只有它能看和改銀行、稅務資料，簽法律文件，發起或接受遊戲轉移。這個權限只有 Valve 能給，別人給不了（推測（搜尋摘要），[Managing Your Steamworks Account](https://partner.steamgames.com/doc/gettingstarted/managing_users)）。
- NDA 的實際意義：後台的銷售數字、合約內容不能公開。**所以銷售報表不要放進 GitHub、不要貼給 AI**（推測；NDA 條文本身要登入後才看得到，見 §6）。
- 立案結論 §7：著作權兩人共有、收入 50/50，但 Steam 上只有成員一是簽約人。兩人之間的約定寫在合作協議裡（不放 GitHub）。

### 步驟 4：付 Steam Direct 上架費

| 項目 | 內容 |
|---|---|
| 要多久 | 5 分鐘 |
| 花費 | **US$100**（或等值貨幣）——已確認 |
| 要準備 | 付款方式 |
| 官方連結 | [Steam Direct Fee](https://partner.steamgames.com/doc/gettingstarted/appfee) |

- 不能退款；產品調整後毛收入達 US$1,000 後，在之後的付款中回收（已確認，見 `Steam規則核對.md` §4）。
- 不能用 Steam 錢包餘額付（推測（搜尋摘要））。
- 付完會拿到一個「app credit」（建立 App 的額度），綁在**付款的那個 Steam 帳號**上，只有那個人能啟用（推測（搜尋摘要））。所以要用簽約人自己的帳號付。
- **付款這一刻開始算「發售前等待期」**（30 天或 21 天，見 §1）。所以越早付越好。
- 先付費還是先填銀行稅務：官方摘要把順序寫成「簽文件 → 付費 → 銀行、稅務、身分驗證」。實際畫面順序以後台為準。
- 記帳：付款後把金額、日期記到共用試算表（立案結論 §7）。

### 步驟 5：銀行資料

| 項目 | 內容 |
|---|---|
| 要多久 | 填 10 分鐘；資料要先向銀行問好 |
| 花費 | 0（之後每次收款的匯入手續費由銀行收，金額未查到） |
| 要準備 | 英文戶名、帳號、SWIFT 代碼、銀行（分行）英文名稱與地址 |
| 官方連結 | [Reporting and Payments FAQ](https://partner.steamgames.com/doc/finance/payments_salesreporting/faq)、[Reporting and Payments](https://partner.steamgames.com/doc/finance/payments_salesreporting) |

官方對非美國銀行的要求（都是推測（搜尋摘要），來源是上面的付款 FAQ）：
- **只付美元。** 摘句：「We pay in US Dollars only. Your account needs to be able to accept payment via SWIFT wire transfer in USD.」
- **戶名要和簽約時填的名字一樣。** 不接受聯名帳戶；不接受用縮寫代替名字（後兩點來自 Steam 工作坊的[付款資料 FAQ](https://steamcommunity.com/workshop/workshoppaymentinfofaq/)，不是 Steamworks 夥伴頁，僅供參考）。
- **不能是「for further credit／for further benefit」帳戶**（也就是錢先進別人的帳戶再轉給你的那種）。摘句：「We cannot process payments that require additional instructions to complete.」
- 帳號、SWIFT、IBAN 欄位**不要有空格和連字號**。
- 「銀行所在國家」填**分行所在的國家**，不是銀行總部的國家。
- IBAN 主要是歐洲用的。台灣的銀行沒有 IBAN（推測：一般常識，官方只寫「typically used in Europe」）；台灣帳戶 IBAN 欄位該留空還是怎麼填，**未查到**，看後台欄位說明。
- 中轉銀行（intermediary／correspondent bank）資料：工作坊 FAQ 說填收款銀行自己的資料就好，不需要中轉銀行。Steamworks 夥伴頁怎麼寫**未查到**。

向銀行要問的事（官方沒寫，要成員一自己問）：
1. 我的帳戶能不能收國外匯入的美元電匯？要不要先開外幣（美元）帳戶？
2. 英文戶名的正式寫法是什麼？（要和護照、簽約名字一致）
3. SWIFT 代碼、分行英文名稱與地址。
4. 每筆匯入手續費多少？（影響立案結論 §2 的「實際入帳」）
5. 第一次收到國外匯款時要不要臨櫃或線上申報匯款性質？

付款規則（已確認，見 `Steam規則核對.md` §2）：每月付款，銷售次月 30 日前付；累積滿 US$100 才付。

### 步驟 6：稅務問卷

| 項目 | 內容 |
|---|---|
| 要多久 | 填 5–10 分鐘（推測（搜尋摘要））；驗證 2–7 個工作天（已確認），新發的稅號最長可能要 30 天（推測（搜尋摘要）） |
| 花費 | 0 |
| 要準備 | 法定姓名、地址、稅號（TIN） |
| 官方連結 | [Taxes FAQ](https://partner.steamgames.com/doc/finance/taxfaq)、[IRS：Form W-8BEN 說明](https://www.irs.gov/instructions/iw8ben)、[IRS：美國所得稅協定清單](https://irs.gov/businesses/international-businesses/united-states-income-tax-treaties-a-to-z) |

**以下不是稅務建議。** 問卷每一題請依自己的真實情況回答。

- 問卷由第三方服務進行（摘要寫的是 Lilaham 公司的 TaxIdentity——推測（搜尋摘要））。依回答產生 W-9（美國人）或 W-8BEN（非美國個人）。
- **非美國稅務居民的個人填 W-8BEN，需要外國或美國的稅號**（已確認）。Valve 的稅務 FAQ 沒有提到 W-8BEN-E（那是給公司的；已確認沒提）。
- **問卷上的名字要和步驟 2 的名字一樣**（推測（搜尋摘要）：「The tax interview needs to be in the same name as the name provided in Company Information」）。
- 稅號由 IRS 驗證，不會立刻顯示結果（推測（搜尋摘要））。
- 銀行和稅務資料有效之前不能發售遊戲（推測（搜尋摘要））。

**台灣沒有美國所得稅協定，會怎樣：**

| 項目 | 內容 | 狀態 |
|---|---|---|
| 收入類別 | Valve 把分成款歸類為權利金（royalty） | 已確認（`Steam規則核對.md` §5） |
| 扣繳範圍 | 只對美國來源的銷售扣繳 | 已確認（同上） |
| 沒有協定時的稅率 | Valve 稅務 FAQ：沒有租稅協定時扣 30% | 已確認（同上） |
| 台灣在不在協定清單 | 不在 | 已確認（同上，2026-12-09） |
| IRS 的一般規定 | W-8BEN 說明：外國人從美國來源取得的權利金等所得，適用 30% 稅率，除非協定另有較低稅率 | 推測（搜尋摘要） |
| 台灣開發者實際扣多少 | 由上面推出：美國來源收入的 30%。實際數字以填完問卷後後台顯示的為準 | 推測 |
| 問卷裡「主張協定優惠」那一部分 | 台灣沒有協定，所以沒有協定優惠可以主張。問卷會不會自動跳過這部分 | 未查到（要看問卷畫面） |
| 台灣個人的稅號填什麼（身分證字號能不能當外國稅號） | Valve 與 IRS 頁面都沒有寫台灣 | **未查到** |
| W-8BEN 的欄位 | 2021 年 10 月版：外國稅號填在 6a；另有 6b「FTIN not legally required」勾選框 | 推測（搜尋摘要）；現在是不是還用這一版未查到 |
| 之後稅率變低會不會退之前扣的稅 | Valve 不會退（摘句：「Valve does not refund withholding taxes when there is a rate change triggered by providing a TIN」） | 推測（搜尋摘要） |
| 美台避免雙重課稅法案 | 截至 2026-12-09 尚未立法 | 已確認（`Steam規則核對.md` §5） |
| 台灣端怎麼報稅、收入轉給成員二怎麼處理 | 不在這次範圍；D-014 決定遇到時再處理 | 未查到 |

稅號這題卡住時：先看問卷畫面上對「Foreign TIN」的說明文字；還是不確定就寫信問 Steamworks 客服，不要亂填。

### 步驟 7：身分驗證

| 項目 | 內容 |
|---|---|
| 要多久 | 未查到（算在整體 2–7 個工作天或 15–30 天裡） |
| 花費 | 0 |
| 要準備 | 有效身分證件（建議護照） |
| 官方連結 | [Onboarding](https://partner.steamgames.com/doc/gettingstarted/onboarding) |

- 官方流程裡有身分驗證這一步，需要簽約人的有效身分證明（推測（搜尋摘要）；這句來自官方頁的德文版）。
- 接受哪些證件、怎麼上傳、要不要自拍或視訊：**未查到**。
- 審核過程中可能被要求補文件（推測（搜尋摘要）：「you may be asked to provide additional documentation」）。
- **證件只上傳到 Steamworks 官方頁面。** 不要寄給任何自稱 Valve 的信件，不要貼給 AI。

### 步驟 8：等審核

| 項目 | 內容 |
|---|---|
| 誰做 | Valve 與第三方驗證服務；成員一只要留意信箱 |
| 要多久 | 2–7 個工作天（已確認）到 15–30 天（推測（搜尋摘要），來自較舊的 Steam Direct 頁） |
| 花費 | 0 |

- 留意 Steam 帳號綁定的信箱（含垃圾信匣）。
- 被退件最常見的原因應該是名字對不上（推測）。照通知修正後重新送出。
- 這段時間不影響寫遊戲。

### 步驟 9：拿到 App ID 之後才能做的事

| 項目 | 內容 |
|---|---|
| 誰做 | 成員一建立 App；之後商店頁的圖由成員二準備（立案結論 §6） |
| 要多久 | 建立 App 幾分鐘 |
| 花費 | 0（已含在 US$100 裡） |
| 官方連結 | [Applications](https://partner.steamgames.com/doc/store/application)、[Uploading to Steam](https://partner.steamgames.com/doc/sdk/uploading)、[Release Process](https://partner.steamgames.com/doc/store/releasing) |

- 在 Steamworks 首頁「Create new app」用掉 app credit，得到 App ID（推測（搜尋摘要））。
- 有了 App ID 才能做：
  - **商店頁**：開始填資料、上傳素材、送審。規格見 `docs/核對/Steam商店頁素材規格.md`。送審要在希望上線日的 7 個工作天前（已確認）。
  - **上傳 build**：用 SteamPipe／steamcmd。上傳的帳號要有「Edit App Metadata」和「Publish App Changes To Steam」權限；官方建議另開一個只有這兩個權限的上傳專用帳號（推測（搜尋摘要））。Mac 上怎麼跑上傳工具這次沒查（未查到）。
  - **Steam 輸入、Remote Play Together 測試**：`docs/核對/多人與Mac發行核對.md` 推測沒接 Steamworks SDK 時，要把 build 上傳到 Steam、從 Steam 啟動才能測。所以 D-019（提議中）的實測要等這一步。
  - **試玩版**：是另一個 App ID，連到本體（已確認，見商店頁素材規格）。
- 發售前還有的官方門檻：付費後等待期（30 或 21 天）；Coming Soon 頁至少公開兩週（已確認）；build 與商店頁要通過審查，官方估 1–5 天（推測（搜尋摘要））。

---

## 3. 之後從個人轉成工作室（公司）

立案結論 §9：是否登記工作室「有收入後再評估」。官方的處理方式：

| 問題 | 官方寫法 | 狀態 |
|---|---|---|
| 能不能把個人帳號直接改成公司？ | 找不到「原地改名」的做法。FAQ 提到法定名稱改變時，Valve 會請你用新名字**重新申請一個新的合作夥伴帳號**，並重新填銀行與稅務資料（這句來自 FAQ 的其他語言版本） | 推測（搜尋摘要） |
| 遊戲能不能搬過去？ | 可以。官方的「Transferring Applications」工具就是為這種情況設的，摘句：「if an individual forms a corporation and needs to move the game to be distributed under the new corporation」 | 推測（搜尋摘要） |
| 怎麼搬 | 全程在 Steamworks 網站上：轉出方發起 → 接收方同意 → 轉出方再確認 → Valve 審核（通常 2–7 個工作天）。預設生效日是發起後 7 天，新帳號從生效日開始收款 | 推測（搜尋摘要） |
| 誰能發起 | 有 Actual Authority 的人（也就是成員一） | 推測（搜尋摘要） |
| 新公司帳號要做什麼 | 要是一個完整申請完成的合作夥伴帳號：重新簽文件、填銀行與稅務（公司要填的稅表會不同）、付一次 Steam Direct 費（US$100，會得到一個 app credit） | 推測（搜尋摘要）；公司稅表細節未查到 |
| 搬過去後什麼不變 | 商店頁、評論、社群內容都保留 | 推測（搜尋摘要） |
| 什麼會變 | Publisher Web API 金鑰不會跟著過去，要重建；新帳號預設只看得到轉移生效日前兩週起的 UTM 流量資料 | 推測（搜尋摘要） |
| 已發售的遊戲轉過去後要不要重等等待期 | 摘要說轉過去的舊遊戲不受新的等待期限制 | 推測（搜尋摘要） |
| 轉移前的銷售報表、稅務文件留在哪個帳號 | — | 未查到 |

官方連結：[Transferring Applications](https://partner.steamgames.com/doc/gettingstarted/managing_apps/transfer)

對本專案的意思：**現在用個人名義申請不會把路走死**，之後成立公司可以把遊戲搬過去，代價是再跑一次申請流程、再付 US$100、等審核。要不要轉、什麼時候轉，由兩位成員決定。

---

## 4. 把成員二加進來

D-009：成員二用自己的 Steam 帳號登入，查看所有報表。

| 項目 | 內容 |
|---|---|
| 誰做 | 成員一發邀請；成員二用自己的 Steam 帳號接受；成員一再確認 |
| 什麼時候 | 成員一的合作夥伴帳號審核通過之後 |
| 要多久 | 兩邊各 5 分鐘；邀請確認有 7 天期限 |
| 花費 | 0 |
| 要準備 | 成員二的 email；成員二的 Steam 帳號先開好 Steam Guard 手機驗證器並綁手機；成員一的手機（加人時會收簡訊驗證碼——推測，媒體轉述） |
| 官方連結 | [Managing Your Steamworks Account](https://partner.steamgames.com/doc/gettingstarted/managing_users) |

流程（推測（搜尋摘要））：
1. 成員一在 Steamworks 的 Users & Permissions →「Add/Manage Users」頁面輸入成員二的 email 發邀請。這個 email 不必和成員二 Steam 帳號的 email 相同。
2. 成員二收信，用**自己的** Steam 帳號登入接受。用 Windows 或 Mac 都一樣，全部在瀏覽器裡做。
3. 管理員（成員一）要在 7 天內核准或拒絕這個確認。
4. 加人時選的權限會套用到「Everyone」群組裡的所有 App。只想讓某人看部分 App 時才需要另開群組；本專案只有一款遊戲（加試玩版），用 Everyone 即可。

**不要共用帳號密碼。** 每個人用自己的 Steam 帳號，這是官方設計的用法。

權限建議（權限名稱與說明是推測（搜尋摘要）；完整清單要看後台，見 §6）：

| 權限 | 作用 | 成員二要不要 |
|---|---|---|
| View Financials（夥伴層級） | 看整個合作夥伴帳號所有 App 的財務資料 | **要**（D-009：成員二查看所有報表） |
| Edit App Metadata | 上傳 depot、測試 Steamworks 功能、設定成就等；也是該 App 的 Steam 社群管理員 | **要**（成員二負責商店頁的圖、截圖、預告片，也要上傳 build 測試） |
| Publish App Changes To Steam | 發布「Technical Tools > Edit Steamworks Settings」裡的變更 | 建議要（兩人都寫程式、都可能上傳 build） |
| 編輯商店頁、行銷相關的權限 | 名稱未查到 | 建議要（成員二負責商店頁的圖） |
| Administrator／Manage Users | 管理使用者與權限。管理員只能給出自己有的權限 | 由兩人決定。給了的話，成員二也能加人、改權限 |
| Actual Authority | 看和改銀行、稅務資料，簽法律文件，轉移 App | **給不了**：只有 Valve 能指定，只屬於簽約人 |

- 成員二即使有全部一般權限，也看不到、改不了成員一的銀行和稅務資料。
- 「Receive Steamworks Communication」是另一個權限，決定誰收 Valve 的通知信（推測（搜尋摘要），[說明頁](https://partner.steamgames.com/doc/gettingstarted/managing_users/communication)）。建議兩人都勾，免得漏掉審核或活動通知。

---

## 5. 安全提醒

- **不要把這些東西貼給任何 AI（包括 Claude）、不要放進 GitHub、不要貼在聊天群組：** Steam 密碼、Steam Guard 驗證碼或備用碼、銀行帳號、身分證字號、護照或身分證照片、稅號、Steamworks 的 API 金鑰。
- 這個專案的 GitHub 會被兩個人和各自的 AI 讀取。合作協議、記帳試算表、銷售報表都不放進來（立案結論 §7）。
- 想請 AI 幫忙看某個欄位怎麼填：只描述欄位名稱和你的疑問，不要貼實際內容。截圖前先把個資遮掉。
- 只在 `partner.steamgames.com`、`store.steampowered.com`、`steamcommunity.com` 輸入 Steam 帳密。收到「Valve 要你重新驗證帳號」的信，不要點信裡的連結，自己打網址進後台看。
- 上傳 build 用的帳號另外開一個、只給必要權限（官方建議，見步驟 9）。之後如果要讓 CI 或 AI 幫忙上傳 build，只用這個帳號，而且帳密存在環境的 secret 設定裡，不貼在聊天。
- AI 不會幫你登入 Steamworks、不會幫你填表或付款。有任何工具或訊息說可以代辦，先當成詐騙。

---

## 6. 沒查到、要登入 Steamworks 後台或再查的事

**要登入後才看得到：**
- NDA 與 Steam 發行協議（SDA）的全文與版本。簽之前請自己讀完。
- 申請表每一步的實際欄位、順序（先付費還是先填銀行稅務）。
- 身分驗證接受哪些證件、怎麼上傳。
- 銀行表單對台灣帳戶的欄位要求（IBAN 欄位怎麼處理、要不要中轉銀行、地址格式）。
- 稅務問卷的實際題目；台灣個人的外國稅號該填什麼；問卷結果顯示的扣繳率。
- 完整的使用者權限清單與每個權限的說明（特別是商店頁編輯相關權限的名稱）。
- 合作夥伴帳號有沒有另一個「顯示名稱」欄位；商店頁的開發者名稱在哪裡填 SparCode。
- 抽成百分比（`Steam規則核對.md` 記為：官方文件頁沒寫數字，只有媒體轉述；合約裡應該有）。

**這次沒查到、之後可以再查：**
- **付費後等待期到底是 30 天還是 21 天。** `Steam規則核對.md` 記 30 天（已確認）；這次搜尋摘要顯示英文版 Onboarding 頁寫 21 天、法文版寫 30 天。可能是官方最近改了，也可能是搜尋摘要有誤。請成員一打開 [Onboarding](https://partner.steamgames.com/doc/gettingstarted/onboarding) 看一眼，再決定要不要更新 `Steam規則核對.md`。本專案的時程兩種都不受影響。
- 申請時是否強制要求 Steam Guard 手機驗證器、受限帳號能不能申請。
- 台灣的銀行收美元電匯的手續費、是否需要外幣帳戶（問銀行）。
- Mac 上用 steamcmd／SteamPipe 上傳 build 的步驟。
- 公司帳號要填的稅表（W-8BEN-E）與公司形式的要求（登記工作室時再查）。
- 台灣端的所得申報、收入分給成員二的方式（D-014：遇到時再處理）。

**這次打不開的網站：** `partner.steamgames.com`、`irs.gov`（工作環境的網路設定沒有放行）。要讓 AI 直接讀全文、把「推測（搜尋摘要）」升級成「已確認」，需要在工作環境的網路設定放行這兩個網域後重查一次。
