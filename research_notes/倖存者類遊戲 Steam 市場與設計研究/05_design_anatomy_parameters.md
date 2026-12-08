# 05 設計解剖與參數參考：survivors-like / bullet heaven（核心 vs 差異化）

## 0. 決策摘要（給報告撰寫者）

查證日期 2026-12-08；全部來自 WebSearch 摘要（未開原頁），WebFetch 不可用。標籤：【官方】【媒體】【玩家 wiki】【第三方估計】【論壇/自述】【推論】【記憶，未查證】。細節與完整 URL 見 §1、§9、§10。

### (a) 關鍵發現
1. Vampire Survivors（VS）EA 首發（2021-12）：7 角色、22 武器、12 PowerUp、1 關、23 成就，開發者自估完成度 60%；1.0（2022-10-20）加最終 Boss、結局、Greatest Jubilee 等。【媒體】https://www.pcgamer.com/vampire-survivors-will-get-9-more-characters-5-new-stages-and-16-new-weapons-before-release ｜ https://gamespot.com/articles/vampire-survivors-1-0-patch-notes-new-stage-and-modes/1100-6508498/
2. VS 價格 EA $2.99，2022-09-21 漲到 $4.99。【媒體】https://godisageek.com/2022/09/vampire-survivors-is-getting-a-small-price-increase/
3. Halls of Torment（HoT）EA 2023-05-24 商店頁：3+ 關、7+ 角色、11+ 技能、12+ Boss、30+ 怪；1.0（2024-09-24，EA 17 個月）：6 關、11 角色、25 blessings；價格 $4.99（1.0 後有 $6.66 之說，矛盾）。【官方（商店頁列表，搜尋摘要）／媒體】https://www.gamedeveloper.com/press-release/halls-of-torment-will-release-its-1-0-version-on-steam-this-september-24
4. HoT 團隊是德國 5 人工作室，從 Unity 轉 Godot，刻意縮小範圍、提高發行頻率以降低風險。【媒體】https://www.pieuvre.ca/?p=62650 ｜ https://godotengine.org/showcase/halls-of-torment/
5. Brotato：EA 2022-09 → 1.0 2023-06-28（約 10 個月）；20 波、波長 20–90 秒、波間商店；升級 4 選 1；6 武器槽；同場敵人上限 100；升級一局約 20 次（XP＝(Level+3)²，20 次共 4,310 XP）；Steam $4.99。【玩家 wiki／媒體】https://brotato.wiki.spellsandguns.com/Waves ｜ https://wiki.biligame.com/brotato/Enemies ｜ https://bloxodes.com/wiki/brotato/upgrades ｜ https://www.dekudeals.com/items/brotato?platform=all
6. Brotato 開發者官方設計意圖：「倖存者式怪潮＋自走棋式商店」；1.0 時 40+ 角色。【官方】https://www.gamespress.com/Brotato-10-Release
7. Deep Rock Galactic: Survivor（DRG:S）EA 2024-02-14 → 1.0 2025-09-17；單局 15–25 分；每 biome 5 個 hazard 等級、3 個 biome；武器 6／12／18 級 overclock；1.0 後定價 $12.99；團隊 5 名全職，CCO：「創新盡量壓低」。【媒體】https://steampulse.pages.dev/reviews/deep-rock-galactic-survivor ｜ https://www.pcgamesn.com/deep-rock-galactic-survivor/1-0-launch ｜ https://gamesradar.com/games/fps/deep-rock-galactic-roguelike-dev-says-innovation-for-innovations-sake-is-too-expensive-to-survive-were-a-studio-of-50-people-with-bills-to-pay
8. Megabonk（2025-09-18，單人約 1 年，無 EA）：起始 2 武器槽、上限 4，Tome 上限 4，額外槽位靠任務＋局外商店購買；關卡有時限（約 10 分鐘內找傳送門打 Boss）；兩週賣 100 萬；價格 $9.99（另有 $5.49、$8–10 之說）。【媒體／玩家 wiki】https://bloxodes.com/wiki/megabonk/weapons ｜ https://www.pcgamer.com/games/roguelike/megabonk-review ｜ https://www.gamesradar.com/games/roguelike/out-of-nowhere-roguelike-hit-megabonk-has-sold-1-million-copies-in-2-weeks-solo-creator-says-ill-be-eating-spaghetti-with-extra-sauce-tonight
9. BALL x PIT（無 EA，2025-10-15，$14.99）：升級 3 選 1；球 4＋被動 4；物品最高 3 級；Fusion 合併兩顆滿級球並空出一格；Evolution 需兩顆 3 級球＋Fusion Reactor；PC Gamer 80，估約 20 小時內容。【媒體】https://deltiasgaming.com/?p=381498 ｜ https://www.dekudeals.com/items/ball-x-pit ｜ https://www.pcgamer.com/games/roguelike/ball-x-pit-review
10. Vital Shell（單人，2026-01-07）：單局約 20 分鐘到關底 Boss；商店頁當時列前 2 關有 11 把可升級武器；唯一常見批評是內容少與 20 分鐘過長；Steam 壓倒性好評。【官方／媒體】https://store.steampowered.com/app/3741860/Vital_Shell ｜ https://www.fixgamingchannel.com/vital-shell-turns-gotw-38/ ｜ https://gamebrain.co/game/vital-shell
11. 升級選項數在所有查到的遊戲都是 3–4：VS 3（Luck 觸發第 4）、Brotato 4、HoT 4、HoloCure 4、BALL x PIT 3。【玩家 wiki／媒體】https://vampire-survivors.fandom.com/wiki/Level_up ｜ https://holocure.wiki.gg/wiki/Skill ｜ https://primagames.com/gaming/halls-of-torment-what-is-agony-mode
12. Reroll／Banish／Skip 都是「局外購買、有上限」：HoloCure Reroll 每買一次 +1、上限 10／局；Eliminate 每次升級限 1 次；VS 新版各最多 10；Megabonk 有限次數的 Refresh／Skip／banish。【玩家 wiki／媒體】https://holocure.wiki.gg/wiki/Skill ｜ https://gamepur.com/?p=354223 ｜ https://gamerblurb.com/articles/megabonk-difficulty-and-duration-guide
13. 武器「質變里程碑」普遍存在，且最高級別很低：BALL x PIT 3 級；HoloCure 7 級→Collab（空出一格）；VS 多為 8 級→進化；20MTD 20 級進化 3 選 1；DRG:S 6／12／18。【玩家 wiki／媒體】https://holocure.wiki.gg/wiki/Collab ｜ https://www.bluestacks.com/blog/game-guides/vampire-survivors/vps-items-guide-en.html ｜ https://20-minutes-till-dawn.fandom.com/wiki/Weapon_Evolutions ｜ https://deeprockgalactic.wiki.gg/wiki/Survivor:Overclocks
14. 單局長度群聚在 15–25 分鐘：VS 15／20／30、HoloCure 20、20MTD 20（可減半）、DRG:S 15–25、Vital Shell 20、Brotato 戰鬥約 17.5 分（推算）。【媒體／玩家 wiki／推論】https://www.wikiwand.com/en/articles/Vampire_Survivors ｜ https://brotato.wiki.spellsandguns.com/Waves
15. Luca Galante 只確認「博弈背景影響寶箱開啟演出」，並對 IGN 說不知道為何成功；原記憶「整體老虎機設計」未獲證實。【媒體】https://pcgamer.com/vampire-survivors-saved-its-creator-from-working-on-mobile-gambling-games ｜ https://www.pcgamesn.com/vampire-survivors/creator-roguelike-successful
16. 最接近本專案的混種 Monsters are Coming! Rock & Road：路線上 3 個安全區（採集小遊戲／買建築／休息）；評價 6–9.5，Steam Very Positive（928 則英文）；批評是「重複」，未見評論抱怨建造打斷戰鬥。單局分鐘數查不到。【媒體】https://www.thesixthaxis.com/2025/11/20/monsters-are-coming-rock-and-road-review/ ｜ https://opencritic.com/game/19705/-/reviews
17. 非戰鬥階段證據薄弱：Dome Keeper 為「挖礦／防守兩個截然不同階段」，Thronefall 為白天建造／夜晚守波；兩者的時限秒數本輪都查不到（原記憶「Thronefall 白天不限時」未證實）。【媒體】https://www.gamedeveloper.com/business/how-dome-keeper-focuses-on-systems-that-feed-into-one-another ｜ https://www.thesixthaxis.com/2023/08/03/thronefall-review/
18. 內容量是新作最常見的負評：Vital Shell（少數地圖、機體）、Soulstone EA（30 小時全解鎖、「此價偏少」）、BALL x PIT（約 20 小時）、Rock & Road（重複）。【媒體／論壇】https://gamebrain.co/game/vital-shell ｜ https://web.phenixxgaming.com/2023/09/13/soulstone-survivors-pc-early-access-review ｜ https://www.pcgamer.com/games/roguelike/ball-x-pit-review
19. 後期可讀性／效能是反覆出現的問題：VS 後期特效淹沒畫面，開發者加了特效可視度選項；Soulstone 有 FPS 掉落與為效能修改的機制。【論壇/自述】https://steamcommunity.com/app/1794680/discussions/0/3787002282763280888 ｜ https://steamcommunity.com/app/2066020/discussions/1/809101253321824919/
20. 供給與成功率：Steam 上 Bullet Heaven 標籤遊戲 2025 年 103 款、2026 年到 9/27 已 329 款（部分來自標籤改版）；進入 1,000 評論者約 13.1%；「不再是快速出貨的類型，需極高品質與鮮明鉤子」。【第三方估計】https://www.steampageanalyzer.com/niches/bullet-heaven ｜ https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/
21. 價格帶（有來源的）：$2.99→4.99（VS）、$4.99（Brotato、HoT、Lone Survivors）、$9.99（Megabonk）、$12.99（DRG:S 1.0）、$14.99（BALL x PIT、Soulstone 列價）。價格與預期時數的對應：查不到系統性資料。【媒體】見上各條 ｜ https://www.notebookcheck.net/New-hack-and-slash-roguelite-RPG-hits-Steam-with-21-000-Very-Positive-reviews-massive-skill-trees-and-35-launch-discount.1038942.0.html
22. HLTB 風格時數：Brotato 主線 6／主線＋支線 23／全完成 67.5 小時（Switch 2 頁）；HoT 各站矛盾（12 vs 23 小時主線）；Spell Brigade 玩家自報中位約 10 小時。【第三方估計】https://www.dekudeals.com/items/brotato?platform=all ｜ https://www.gamersunchained.com/game/playstation/halls-of-torment ｜ https://gamebrain.co/game/the-spell-brigade

### (b) 各遊戲參數對照（✗＝查不到；〔記〕＝【記憶，未查證】）
| 遊戲 | 單局長度與結構 | 升級選項 | Reroll／Banish／Skip | 武器槽／被動槽 | 最高級／進化 | 同場敵數 | 局外成長 | EA 首發→1.0 內容量 |
|---|---|---|---|---|---|---|---|---|
| Vampire Survivors | 15／20／30 分軟時限＋Reaper | 3（Luck 第 4） | 舊版 2／1／1 階；新版各 ≤10 | 6／6（來源不一，未證實）；被動可因場景拾取超過 | 武器多 8（少數 9）→進化 | 存活 ≥300 停止週期生成（原頁未確認）；寶石 >400 合併 | PowerUps | 7 角色／22 武器／1 關→1.0 加 5 關左右（計畫，未證實最終數） |
| Brotato | 20 波（20–90 秒）＋商店，戰鬥約 17.5 分 | 4 | 升級與商店可付費重抽；商店可鎖定 | 6／無上限〔記〕 | Tier I–IV 合成〔記〕 | 100 | 無永久數值〔記〕，Danger 0–5 | ✗→1.0：40+ 角色 |
| Halls of Torment | 約 30 分＋Boss | 4（評論稱 3 或 4） | ✗ | 技能槽 ✗／裝備 7–8 | trait III／VI 開放技能升級 | ✗ | Blessings〔記〕，Agony IV 或 V | 3+關 7+角色 12+Boss→6 關 11 角色 |
| DRG: Survivor | 15–25 分；5 關／sector，菁英收尾，30 秒撤離 | 數個（〔記〕3） | ✗ | 起始 1，5 級選第 2；上限 ✗ | 18 級；6／12／18 overclock | ✗ | 有；5 hazard×3 biome | ✗→1.0 加 6 類 Gear |
| HoloCure | Boss 於 20:00＋Endless | 4 | Reroll ≤10；Eliminate 每次 1；Hold | 6／6（版本差異） | 7 級→Collab→Super Collab | ✗ | 商店 | ✗ |
| 20 Minutes Till Dawn | 20 分（可減半） | ✗ | ✗ | 1 把槍 | 20 級進化 3 選 1；25 樹 100 升級 | ✗ | Runes | ✗ |
| Megabonk | 分關計時（約 10 分找傳送門）＋Boss；Tier 3 可選終局 | ✗ | 有限次 Refresh／Skip／banish | 武器 2→4／Tome 4 | ✗ | ✗ | 有（Silver Coins 購槽） | 無 EA；20 角色 |
| BALL x PIT | 分關＋大型 Boss；單局分鐘 ✗ | 3 | ✗ | 球 4／被動 4 | 3 級→Fusion／Evolution | ✗ | 基地建設〔記〕 | 無 EA；後續各更新 +8–11 球 |
| Vital Shell | 約 20 分到關底 Boss | ✗ | ✗ | 寶石插槽；細節 ✗ | ✗ | ✗ | ✗ | 無 EA；前 2 關 11 武器（商店頁） |
| Soulstone / Death Must Die / Spell Brigade | ✗ | ✗ | ✗ | ✗ | ✗ | ✗ | ✗ | Soulstone 1.0：22 角色；DMD EA：3 角色 6 God→6 角色 8 God；Spell Brigade：EA 2024-09，賣 100 萬 |

### (c) CORE 與 DIFFERENTIATOR（證據）
CORE（有資料的遊戲都具備；【推論】建立在 §9 與 §2 的跨遊戲比對上）：
- 頻繁的隨機 3–4 選 1 升級：上表所有有數據者皆為 3–4；HoT「約每 30 秒一次」。
- 有終點且長度可預期的單局，多在 15–25 分；Brotato 以波次代替計時。
- 質變里程碑，且門檻很低（3／7／8／20 級）：見發現 13。
- 局外有東西可解鎖（貨幣或成就）；Brotato 是「只有解鎖」〔記〕，其餘多有永久數值。
- 可讀性與效能預算（上限、合併、特效可視度選項）：發現 19、§1.2。
DIFFERENTIATOR（有成功案例，非必要）：
- 操作：20MTD 手動瞄準；BALL x PIT 手動發球；Megabonk 3D 與跳躍；Vital Shell 加閃避。
- 單局骨架：Brotato 波次＋商店；DRG:S 任務＋採礦＋撤離；Megabonk 找傳送門；Rock & Road 路線＋安全區。
- 槽位玩法：BALL x PIT 與 HoloCure 的「合成空出一格」；Brotato 角色改槽數（1／6／12／0）。
- 美術／風格鉤子：Vital Shell PSX 機甲（How To Market A Game 指為成功主因之一）。
- 反例：永久數值（Brotato 無）、自動攻擊（20MTD 手動）、30 分鐘（多數 15–25）、即時暫停升級（Brotato 延後〔記〕）皆非必要。
找不到「拿掉某核心元素仍成功」的反例，也找不到系統性的負評統計。

### (d) 建議的預設參數範圍【推論】（依據 §7 並依第二輪證據修訂）
| 參數 | 範圍 | 變動說明 |
|---|---|---|
| 單局長度 | 12–20 分（原型約 14 分合理） | 加入 Vital Shell 20 分過長的抱怨；DRG:S 15–25 |
| 升級選項 | 3，可解鎖到 4 | 發現 11 |
| Reroll／Banish／Skip | 初始 0–1，局外解鎖到各 ≤10 | 發現 12 |
| 武器槽／被動槽 | 4／4–6；以局外解鎖延伸（Megabonk 2→4） | 原型 3 武器低於所有樣本 |
| 武器最高級 | 3–8；滿級後必須有質變 | 發現 13；原型 5 級在範圍內但缺質變 |
| 每局升級次數 | 計時制 40–80；波次＋商店制約 20 | Brotato 約 20；HoT 80–85 |
| 同場敵人／掉落物 | 常態 100–300，設上限並合併 | Brotato 100；VS 300／400 |
| 難度階梯 | 5–6 階（Danger 0–5、5 hazard） | 已有來源 |
| 非戰鬥階段 | 玩家可控長度或固定安全點，避免與升級暫停疊加 | Rock & Road 安全區；缺直接證據 |
| Demo 內容量 | 2–3 角色、8–12 武器、1 關、1–2 Boss | 弱證據（無 demo 資料） |
| EA 首發內容量 | 約 VS 的 7 角色／22 武器／1 關，或 HoT 的 7 角色／3 關 | 兩個有來源的先例 |
| 1.0 內容量 | 約 HoT 6 關 11 角色，或 Brotato 40+ 角色 | 兩個有來源的先例；價格應隨之上調（VS $2.99→4.99，HoT 4.99→6.66 之說） |
| 價格 | 小團隊 2D：$4.99 上下；混種且內容較多：$9.99–14.99 | 先例見發現 21，無內容量對價資料 |

### (e) 仍未驗證的 5 件最重要的事
1. 混種（survivors-like＋建造／塔防）中，限時白天或建造階段的最佳長度與玩家反應：Rock & Road 單局長度、Thronefall／Dome Keeper 時限皆查不到。
2. 各價格帶玩家期待的內容量與時數（無系統性資料；HLTB 只有零星第三方數字）。
3. Megabonk、BALL x PIT、Vital Shell、Soulstone、Death Must Die、The Spell Brigade 的升級選項數、單局分鐘數、槽位最高級等原頁參數。
4. 開發者談話的直接引語（Galante、Gervraud、Funday 設計理念）與 GDC／學術類分析：只找到轉述。
5. 兩人兼職（約 15–20 人時／週）要做出上表任一 EA 內容量需要多久：本檔沒有產能資料，屬【推論】缺口。

研究日期：2026-12-08。對象讀者：兩人兼職團隊與之後查閱本筆記的 AI agent。
只談機制；不建議沿用任何既有遊戲的名稱、角色、美術、音樂、關卡。

---

## 0b. 研究狀態與可信度（第一輪紀錄；第二輪結果見 §9–§10 與上方 §0）

**（第一輪紀錄）這份筆記的證據基礎比預期薄很多，請以「部分完成」看待。第二輪另用約 40 次搜尋補查，見 §9。**

- 本次 WebSearch 只成功 16 次。第 17 次起工具回傳「this turn's web search budget is used up (limit: 200 WebSearch calls per turn, shared by every agent in it)」，並明示不得繞過；因此之後沒有再查。
- WebFetch 試 1 次（vampire.survivors.wiki）即因網路政策失敗，依規定停止。
- 結果：
  - **有搜尋摘要支持的**：Vampire Survivors、Brotato、Halls of Torment、Deep Rock Galactic: Survivor、20 Minutes Till Dawn、HoloCure 的部分參數（見 §1.2–1.7，每列附 URL）。
  - **完全沒查到、只能寫記憶或「查不到」的**：Megabonk、BALL x PIT、The Spell Brigade、Soulstone Survivors、Death Must Die、2026 年新作；所有開發者談話／GDC／設計分析影片／學術論文；HowLongToBeat；EA 與 1.0 的內容量；Steam Deck 與無障礙選項；價格對內容量的期待。
- 所有數字若只在搜尋摘要看到、沒開原頁，標「（搜尋摘要）」。本檔所有帶 URL 的資料點都是這種情況。
- URL 一律照搜尋結果給的寫。有些摘要沒說某句話出自結果清單中的哪一頁，這種情況標「候選出處」並列出可能的頁面。`en.wikipedia.com` 這個網域也是搜尋結果原樣（一般是 en.wikipedia.org）。
- 標籤：【官方】【第三方估計】【媒體】【玩家 wiki】【論壇/自述】【推論】【記憶，未查證】。
  - 【記憶，未查證】＝模型訓練記憶，本次沒有任何來源驗證，**不可直接當事實引用**；要用之前請先補查（§8b 有建議查詢清單）。
  - 「查不到」＝沒查到，也沒有可靠記憶，不填數字。
- 三種內容分開寫：**已確認事實**（有 URL）／**記憶未查證**／**推論**。分析章節（§2–§6）大多是推論，已逐段標示。

---

## 1. 參數對照表

### 1.1 總覽矩陣（速查；明細與 URL 見 §1.2 起各遊戲表）

縮寫：〔W〕=【玩家 wiki】（搜尋摘要）｜〔媒〕=【媒體】（搜尋摘要）｜〔論〕=【論壇/自述】（搜尋摘要）｜〔記〕=【記憶，未查證】｜〔推〕=【推論】｜✗=查不到

**矩陣 A：單局結構與升級節奏**

| 遊戲 | 單局長度 | 結構／結束方式 | 局內暫停點 | 每次升級選項數 | Reroll / Banish / Skip |
|---|---|---|---|---|---|
| Vampire Survivors | 軟性時限 15／20／30 分（依關卡）〔媒〕 | 計時制；時限到清場並出 The Reaper〔媒〕 | 升級即時暫停〔記〕；無商店階段〔記〕 | 3，Luck 觸發第 4 個〔W〕 | 版本差異大：舊 Reroll 2／Skip 1；新 各最多 10〔W／媒，兩說並存〕 |
| Brotato | 20 波；波長 20→60 秒，第 20 波 90 秒〔W〕；戰鬥時間合計 1,050 秒＝17.5 分〔推〕 | 波次制；第 20 波結束（Boss 波〔記〕） | 每波之間一次商店（共 19 次〔推〕），不限時〔記〕；升級在波次結束後結算〔記〕 | 4（屬性升級）〔W〕 | 升級與商店皆可花材料重抽〔W：商店；記：升級〕；商店可鎖定〔W〕 |
| Halls of Torment | 約 30 分〔媒／論〕 | 計時制＋最終 Boss〔記〕 | 升級即時暫停；「約每 30 秒跳一次選單」〔媒〕 | 3 或 4〔媒〕 | ✗ |
| DRG: Survivor | ✗（〔記〕約 25–35 分） | 任務制 5 關；前 4 關各以菁英收尾，第 5 關打 Dreadnought；主目標後 30 秒內上 drop pod〔媒〕 | 關與關之間商店〔記〕；升級即時暫停〔記〕 | 「數個」〔媒〕（〔記〕3） | ✗（〔記〕花金礦重抽） |
| 20 Minutes Till Dawn | 20 分；可選減半模式（不計成就）〔媒／官方商店頁摘要〕 | 計時制，撐到時間到 | 升級即時暫停〔記〕 | ✗（〔記〕5，低信心） | ✗ |
| HoloCure | 最終 Boss 於 20:00 出現〔W〕 | 計時制＋Boss；另有 Endless〔W〕 | 升級即時暫停〔記〕 | ✗（〔記〕4） | ✗（〔記〕Reroll／Eliminate／Hold，由局外商店解鎖） |
| Soulstone Survivors | ✗ | 〔記〕擊殺數配額召喚 Boss，非計時 | ✗ | ✗ | ✗ |
| Death Must Die | ✗ | ✗ | ✗ | ✗（〔記〕3） | ✗ |
| Megabonk | ✗ | 〔記〕分關計時＋Boss 傳送門 | ✗ | ✗（〔記〕3） | ✗ |
| BALL x PIT | ✗ | 〔記〕分關、每關尾 Boss；關外有基地建設 | ✗ | ✗（〔記〕3） | ✗ |
| The Spell Brigade | ✗ | ✗ | ✗ | ✗ | ✗ |

**矩陣 B：Build 結構、操作、局外**

| 遊戲 | 武器槽 | 被動／道具槽 | 武器最高級與里程碑 | 瞄準 | Dash／主動技 | 局外永久數值 | 難度階梯 |
|---|---|---|---|---|---|---|---|
| Vampire Survivors | 6〔記〕 | 6〔媒〕（場景掉落可超過〔媒〕） | 8 級〔記〕→ 持有指定被動後開箱進化〔repo 既有筆記〕 | 全自動〔媒〕 | 無〔記〕 | 有（PowerUps）〔W〕 | Curse、Hyper／Hurry／Inverse〔記〕 |
| Brotato | 6（個別角色 1／12／0）〔W，Patch 1.0.0.3〕 | 無上限〔記〕 | Tier I–IV，兩把同階合成升階〔記〕 | 自動，可切手動〔記〕 | 無〔記〕 | **無永久數值，只有解鎖**〔記〕 | Danger 0–5〔W〕 |
| Halls of Torment | 角色主武器 1＋技能（槽數 ✗） | 裝備欄（數量 ✗） | 技能在 trait 第 III／VI 階開放升級〔論〕 | 自動／手動可切〔記〕 | ✗ | 有（Blessings）〔記〕 | Agony〔記〕 |
| DRG: Survivor | ✗（〔記〕4；第 2 把在 5 級解鎖〔媒〕） | 屬性升級無上限〔記〕 | 18 級；6／12 級選 balanced overclock，18 級選 unstable overclock〔W〕 | 自動〔記〕 | 無〔記〕 | 有〔記〕 | 各 biome 各自的 Hazard 等級〔媒〕（〔記〕1–5） |
| 20 Minutes Till Dawn | 1 把槍（選角＋選槍）〔記〕 | 升級樹，50+ 升級〔官方商店頁摘要〕 | 「20 級可進化、3 條進化路線」〔媒〕 | **手動瞄準＋手動換彈**〔媒〕 | ✗ | 有（Runes，用 Souls）〔媒〕 | 〔記〕Darkness 等級 |
| HoloCure | ✗（〔記〕6） | ✗（〔記〕6） | 基礎武器 7 級；兩把滿級武器＋Golden Anvil → Collab，並空出一格；Collab＋道具 → Super Collab〔W〕 | 自動，可鎖方向〔記〕 | 有角色 Special（冷卻）〔記〕 | 有（商店）〔記〕 | Stage／Hard Stage／Endless〔W〕 |
| Megabonk | ✗（〔記〕4，中等信心） | ✗（〔記〕Tome 4＋道具無上限，中等信心） | ✗ | 自動；3D 移動含跳躍／滑行〔記〕 | 跳躍滑行〔記〕 | 有〔記〕 | ✗ |
| BALL x PIT | ✗（〔記〕球 4，中等信心） | ✗（〔記〕被動 4，中等信心） | 〔記〕球 3 級 → Fusion／Evolution | 手動瞄準發射〔記〕 | ✗ | 有（基地建築）〔記〕 | ✗ |
| Soulstone Survivors | ✗（〔記〕主動技 6） | ✗ | ✗ | ✗ | 〔記〕有閃避 | 有（技能樹）〔記〕 | 〔記〕Curses |
| Death Must Die | ✗ | ✗ | ✗ | 〔記〕可切自動／手動攻擊 | 〔記〕有 dash | 〔記〕裝備掉落制 | ✗ |
| The Spell Brigade | ✗ | ✗ | ✗ | ✗ | ✗ | ✗ | ✗ |

### 1.2 Vampire Survivors（poncle）— 明細

| 參數 | 數值 | 標籤 | 來源 |
|---|---|---|---|
| 單局時限 | 軟性時限 15、20 或 30 分鐘，依關卡而定 | 【媒體】（Wikipedia 鏡像，搜尋摘要） | https://www.wikiwand.com/en/articles/Vampire_Survivors |
| 結束方式 | 時限到時清除全場敵人，生成極強的 The Reaper | 【媒體】（搜尋摘要） | https://www.wikiwand.com/en/articles/Vampire_Survivors |
| XP 曲線 | 1→2 級需 5 XP；之後每級所需 +10，直到 20 級（2→3 級為 15）；21–40 級每級 +13；41 級起每級 +16 | 【玩家 wiki】（搜尋摘要，版本未標） | https://vampire.survivors.wiki/w/Level_up |
| 20／40 級門檻 | 20 級額外多 600 XP、40 級額外多 2,400 XP；這兩級會得到 +100% Growth 直到升下一級 | 【玩家 wiki】（搜尋摘要，版本未標） | https://vampire-survivors.fandom.com/wiki/Level_up |
| 升到 20 級累計 XP | 1,805（＝Σ(5+10(n−1))，n=1..19） | 【推論】（依上列 wiki 增量自行加總，未含一次性門檻） | 同上兩列 |
| 每次升級選項數 | 通常 3 或 4 個不重複選項（武器與被動）；第 4 個取決於 Luck | 【玩家 wiki】（搜尋摘要） | https://vampire-survivors.fandom.com/wiki/Level_up |
| Luck 來源 | PowerUp 每階 +10%（最多 +30%）；Clover 被動每級 +10%（5 級共 +50%） | 【媒體】（搜尋摘要；摘要未指明出自哪一頁，候選如右） | https://gamerant.com/vampire-survivors-luck-effects-stat/ |
| Reroll／Skip／Banish（舊版） | Reroll 最多 2 階、每階 +1 次；Skip 1 階；Banish 每階 1 次，移除一個選項直到本局結束 | 【玩家 wiki】（舊修訂版 oldid=5168，搜尋摘要） | https://vampire-survivors.fandom.com/wiki/PowerUp?oldid=5168 |
| Reroll／Skip／Banish（新版指南） | Reroll 每階 2 次（最多 10 次）；Skip 每階 2 次（最多 10 次）；Banish 最多 10 次 | 【媒體】（搜尋摘要，版本未標） | https://gamepur.com/?p=354223 |
| Skip 效果 | 放棄這次選項，換成額外經驗 | 【媒體】（搜尋摘要；摘要未指明頁面，候選出處如右） | https://altema.jp/vampiresurvivors/skip |
| 滿裝限制 | 道具欄全滿時 Skip 與 Reroll 不可用 | 【玩家 wiki】（搜尋摘要；摘要只說出自 wiki，候選頁面如右） | https://vampire-survivors.fandom.com/wiki/Level_up ｜ https://vampire-survivors.fandom.com/wiki/PowerUp?oldid=5168 |
| 被動道具槽 | 6 個；滿 6 個後升級不再給新被動，但仍可從場景撿到 | 【媒體】（搜尋摘要） | https://primagames.com/gaming/vampire-survivors-passive-item-guide |
| 武器槽 | 6 | 【記憶，未查證】（本次搜尋未能確認） | 建議查證：https://vampire.survivors.wiki/w/Level_up |
| 武器／被動最高級 | 武器多為 8 級、被動多為 5 級 | 【記憶，未查證】；repo 既有筆記 `玩法研究.md` 記「通常 8」並引右列 | https://vampire.survivors.wiki/w/Evolution |
| 填滿所有槽位所需升級數 | 6×8＋6×5＝78 次 | 【推論】（建立在上列未查證參數上） | — |
| 滿裝後的升級選項 | 0.8.0 版起，全部滿級後升級改給金幣或烤雞 | 【論壇/自述】（TV Tropes，搜尋摘要） | https://www.tvtropes.org/pmwiki/pmwiki.php/VideoGame/VampireSurvivors |
| 進化 | 武器滿級＋持有指定被動 → 開寶箱後變成進化武器；寶箱含 1、3 或 5 個獎勵 | repo 既有筆記所引【玩家 wiki】（本次未重查） | https://vampire.survivors.wiki/w/Evolution |
| 同時存活敵人門檻 | 存活敵人 ≥300 時停止週期性生成，只有 Boss 與地圖事件敵人還會出現 | 【玩家 wiki】（搜尋摘要；摘要未指明頁面，結果清單中的 wiki 連結如右，實際出處頁待確認） | https://vampire-survivors.fandom.com/wiki/Debuff_resistance |
| 地面經驗寶石上限 | 地面超過 400 顆時不再掉新寶石，之後的經驗累積進單一紅色寶石 | 【論壇/自述】（Steam 討論串引用 wiki，搜尋摘要） | https://steamcommunity.com/app/1794680/discussions/0/3717188244455231479/?ctp=3 |
| 「500 個怪物 sprite 硬上限」 | 某 Twinfinite 頁面的說法；搜尋工具判定該頁內容混亂、不可靠 | 【媒體】（不採用，僅記錄） | https://twinfinite.net/2022/10/vampire-survivors-evolution-chart/ |
| 局外成長 | PowerUps 分階購買，項目含 Reroll／Skip／Banish、Luck 等；用金幣購買一事出自 repo 既有筆記所引的 https://vampire.survivors.wiki/w/PowerUps （本次未重查） | 【玩家 wiki】（搜尋摘要） | https://vampire-survivors.fandom.com/wiki/PowerUp?oldid=5168 |
| Arcana | 22 張，每局最多選 3 張 | 【記憶，未查證】 | — |
| 模式 | Hyper、Hurry（時鐘加倍，30 分關變 15 分）、Inverse、Endless | 【記憶，未查證】 | — |
| 操作 | 只控制移動；無瞄準、無 dash、無主動技 | 【記憶，未查證】（「不同於 VS，角色不會自動攻擊」一句間接佐證 VS 為自動攻擊，見右） | https://en.wikipedia.com/wiki/20_Minutes_Till_Dawn |
| 合作 | 本機 1–4 人（v1.6，2023-08） | 【記憶，未查證】 | — |
| EA／1.0 日期 | Steam EA 2021-12-17；1.0 於 2022-10-20 | 【記憶，未查證】 | — |
| EA／1.0／現在內容量 | 查不到 | — | — |
| 每局大約升到幾級 | 查不到 | — | — |

### 1.3 Brotato（Blobfish）— 明細

| 參數 | 數值 | 標籤 | 來源 |
|---|---|---|---|
| 波次數與波長 | 第 1 波 20 秒，每波 +5 秒直到 60 秒；表格列第 9–19 波為 60 秒、第 20 波 90 秒 | 【玩家 wiki】（搜尋摘要；頁面內文與表格對第 20 波的寫法不一致，表格較具體） | https://brotato.wiki.spellsandguns.com/Waves |
| 整局戰鬥秒數 | 20+25+…+55（8 波＝300 秒）＋60×11＋90＝1,050 秒＝17.5 分 | 【推論】（依上列 wiki 數字加總；不含商店停留時間） | 同上 |
| 商店 | 每次最多 4 件隨機商品；可鎖定商品，重抽時保留 | 【玩家 wiki】（搜尋摘要） | https://brotato.wiki.spellsandguns.com/Shop |
| 商店稀有度解鎖節奏 | 第 1 次商店只有 Tier 1；第 2–3 波商店到 Tier 2；第 4–7 波到 Tier 3；第 8 波起四階全開 | 【媒體】（攻略，搜尋摘要） | https://gameplay.tips/guides/brotato-useful-tips-for-the-shop.html |
| 每次升級選項數 | 4 個永久屬性加成選 1 | 【玩家 wiki】（第三方 wiki，搜尋摘要；候選出處如右） | https://bloxodes.com/wiki/brotato/upgrades |
| XP 公式 | 升級所需 XP＝(Level+3)²；第 1 次 16、第 2 次 25、第 10 次 169、第 20 次 529 | 【玩家 wiki】（搜尋摘要） | https://brotato.wiki.spellsandguns.com/Experience |
| 升 20 次累計 XP | Σk²（k=4..23）＝4,310 | 【推論】（依上列公式計算） | 同上 |
| 武器槽 | 多數角色 6 把；One Armed 1 把、Multitasker 12 把、Bull 不能用武器 | 【玩家 wiki】（頁面標 Patch 1.0.0.3，搜尋摘要） | https://brotato.wiki.spellsandguns.com/Weapons |
| 難度階梯 | Danger 0–5；遊戲檔案內有 Danger 6–10 的圖示 | 【玩家 wiki】（搜尋摘要） | https://brotato.wiki.spellsandguns.com/Dangers |
| 1.0 改版 | Patch 1.0.0.3 讓遊戲離開 EA（EA 約 10 個月）；該版新增 5 個菁英、6 名角色、7 把武器、6 件道具、12 個挑戰（是新增量，不是總量） | 【玩家 wiki】（搜尋摘要） | https://brotato.wiki.spellsandguns.com/Patch_1.0.0.3 |
| 目前內容量（第三方） | Patch 1.1.6：66 武器、59 角色、68 道具（2026-03） | 【第三方估計】（tier list 站，搜尋摘要；「68 道具」與記憶中的「數百件道具」不符，見 §8a） | https://rogueranker.com/brotato-tier-list/ |
| 道具槽 | 無上限 | 【記憶，未查證】 | — |
| 屬性數 | 16 項主要屬性（Max HP、HP Regen、Life Steal、Damage、Melee／Ranged／Elemental Damage、Attack Speed、Crit、Engineering、Range、Armor、Dodge、Speed、Luck、Harvesting） | 【記憶，未查證】 | 建議查證：https://brotato.wiki.spellsandguns.com/Stats |
| 升級時機 | 升級與箱子在波次結束後才結算，戰鬥中不暫停 | 【記憶，未查證】 | — |
| 局外成長 | 沒有永久數值加成；只有成就式解鎖（角色、武器、道具）與 Danger 等級 | 【記憶，未查證】 | — |
| 同場敵人上限 | 約 100 隻 | 【記憶，未查證】（低信心） | — |
| 1.0 角色數 | 44 | 【記憶，未查證】 | — |
| 引擎／團隊 | Godot 3，單人開發 | 【記憶，未查證】 | — |
| 無障礙 | 敵人血量／傷害／速度滑桿 | 【記憶，未查證】 | — |
| 合作 | 本機最多 4 人（1.1，2024-10） | 【記憶，未查證】 | — |
| EA 首發內容量、HLTB | 查不到 | — | — |

### 1.4 Halls of Torment（Chasing Carrots）— 明細

| 參數 | 數值 | 標籤 | 來源 |
|---|---|---|---|
| 單局長度 | 一則討論提到局末的「30 分鐘計時器」；評論稱「可以快速打一場 30 分鐘」「開局前要確定有 25 分鐘空檔」 | 【論壇/自述】＋【媒體】（搜尋摘要；評論句未指明出自哪一篇，候選如右） | https://steamcommunity.com/app/2218750/discussions/0/3803903751086779801 ｜ https://www.pcgamer.com/games/action/halls-of-torment-review ｜ https://www.godisageek.com/reviews/halls-of-torment-review |
| 升級節奏與選項數 | 「大約每 30 秒跳出一個類似 Hades 的介面，從 3 或 4 個增益中選一個」 | 【媒體】（搜尋摘要；出處為右列評論之一） | https://www.thexboxhub.com/halls-of-torment-review/ ｜ https://www.pushsquare.com/reviews/ps5/halls-of-torment ｜ https://www.gamespew.com/2025/10/halls-of-torment-review/ |
| 每局等級 | 玩家估計：選 3 個技能時，攻擊類 trait 約在 80–85 級點滿 | 【論壇/自述】（搜尋摘要） | https://steamcommunity.com/app/2218750/discussions/0/3803903751086779801 |
| 平均升級間隔 | 30 分 ÷ 80–85 級 ≈ 21–23 秒／級 | 【推論】（由上兩列相除；與「約每 30 秒」同一量級） | — |
| 技能取得 | 技能來自 Scroll of Mastery，由菁英敵人掉落；地圖上的卷軸或擊敗 Boss 後也可取得（Boss 還可能給裝備） | 【媒體】（攻略，搜尋摘要；摘要未指明頁面，候選出處如右） | https://gamertweak.com/all-ability-upgrades-halls-of-torment ｜ https://www.gamezebo.com/walkthroughs/halls-of-torment-ability-upgrades/ ｜ https://www.gamepressure.com/S013-amp.asp?ID=22387 |
| 技能升級里程碑 | 選到 trait 第 III 階後第一次、第 VI 階後第二次開放技能升級 | 【論壇/自述】（搜尋摘要） | https://steamcommunity.com/app/2218750/discussions/0/3803903751086779801 |
| 評價 | PC Gamer 90/100；OpenCritic 頂尖評論平均 84、94% 推薦 | 【媒體】（搜尋摘要，2026-12 查） | https://www.pcgamer.com/games/action/halls-of-torment-review ｜ https://opencritic.com/game/17345/halls-of-torment/reviews |
| Boss 難度抱怨 | The Xbox Hub：Forgotten Viaduct 的騎士與九頭蛇 Boss 是最常終結他們那一局的 | 【媒體】（搜尋摘要） | https://www.thexboxhub.com/halls-of-torment-review/ |
| 裝備取回 | 每局可經由井送回 1 件裝備永久保留，之後向 Wellkeeper 購買 | 【記憶，未查證】 | 建議查證：hallsoftorment.wiki.gg |
| 瞄準 | 可切自動／手動 | 【記憶，未查證】 | — |
| 引擎 | Godot 4 | 【記憶，未查證】 | — |
| 內容量 | EA 首發約 7 角色、3 關；1.0 約 11 角色、6 關、約 500 個任務 | 【記憶，未查證】（低信心） | — |
| 技能槽數、裝備欄數、同屏敵數、HLTB | 查不到 | — | — |

### 1.5 Deep Rock Galactic: Survivor（Funday Games）— 明細

| 參數 | 數值 | 標籤 | 來源 |
|---|---|---|---|
| 單局結構 | Elimination 模式每次 dive 有 5 關；第 5 關唯一目標是引出並擊敗 Dreadnought | 【媒體】（評論，搜尋摘要；摘要未指明是哪一篇，候選出處如右） | https://www.pcgamer.com/games/roguelike/deep-rock-galactic-survivor-review ｜ https://game8.co/articles/reviews/deep-rock-galactic-survivor-review ｜ https://www.ginx.tv/en/survivor-review |
| 關卡收尾 | 前 4 關各以一隻菁英收尾；完成主目標後 drop pod 降落，有 30 秒登艙時間 | 【媒體】（搜尋摘要） | https://www.pcgamer.com/games/roguelike/deep-rock-galactic-survivor-review ｜ https://www.ginx.tv/en/survivor-review |
| 反拖延設計 | 菁英或 Dreadnought 出現後，敵人持續變強，逼玩家盡快擊殺 | 【媒體】（Ginx，搜尋摘要） | https://www.ginx.tv/en/survivor-review |
| 武器等級里程碑 | 武器 6 級與 12 級可選 balanced overclock，18 級可選強力的 unstable overclock | 【玩家 wiki】（搜尋摘要） | https://deeprockgalactic.wiki.gg/wiki/Survivor:Overclocks |
| 武器等級不保留 | 武器等級不跨局保留 | 【媒體】（搜尋摘要） | https://destructoid.com/deep-rock-galactic-survivor-weapon-level-explained |
| 第 2 把武器 | 角色 5 級時選第 2 把武器 | 【媒體】（攻略，搜尋摘要） | https://techraptor.net/gaming/guides/deep-rock-galactic-survivor-guide |
| 升級選項 | 每次升級從「數個」升級中選 1；有的升級一次加 3 級武器等級（如 Paint Job） | 【媒體】（攻略，搜尋摘要） | https://techraptor.net/gaming/guides/deep-rock-galactic-survivor-guide |
| 難度階梯 | 每個 biome 有自己的 hazard 等級，完成該 biome 的目標後逐級開放 | 【媒體】（搜尋摘要；候選出處如右） | https://techraptor.net/gaming/guides/deep-rock-galactic-survivor-guide |
| 較短的模式 | Weapon Mastery：3 關的 dive，只能用該武器，不開其他武器槽（2024-06「Masteries」更新） | 【媒體】（搜尋摘要） | https://patchtracker.gg/deep-rock-galactic-survivor/update-03-masteries ｜ https://godisageek.com/2024/06/deep-rock-galactic-survivor-adds-more-content-in-masteries-update/ |
| 評價 | PC Gamer 90；Game8 86 | 【媒體】（搜尋摘要） | https://www.pcgamer.com/games/roguelike/deep-rock-galactic-survivor-review ｜ https://game8.co/articles/reviews/deep-rock-galactic-survivor-review |
| 負面意見 | Twinfinite（EA 時期評論）：Boss 可以被取巧打法破解，列出平衡問題 | 【媒體】（搜尋摘要） | https://twinfinite.net/reviews/deep-rock-galactic-survivor-review/ |
| 1.0 時間 | 2025-09（多篇 1.0 評論日期為 2025-09-17 至 09-22） | 【媒體】（搜尋摘要） | https://xboxera.com/2025/09/17/deep-rock-galactic-survivor-review |
| 武器槽、選項數 | 4 把武器、每次 3 選 1 | 【記憶，未查證】 | 建議查證：https://deeprockgalactic.wiki.gg/wiki/Survivor:Equipment |
| 單局分鐘數 | 約 25–35 分 | 【記憶，未查證】（低信心） | — |
| 差異化 | 可破壞地形＋邊打邊採礦；礦物是關間商店與局外升級的貨幣 | 【記憶，未查證】 | — |
| 內容量、HLTB、同屏敵數 | 查不到 | — | — |

### 1.6 20 Minutes Till Dawn（flanne／Erabit）— 明細

| 參數 | 數值 | 標籤 | 來源 |
|---|---|---|---|
| 單局長度 | 20 分鐘生存；可選把時間減半的模式，但不計成就 | 【媒體】（搜尋摘要；出處為 Wikipedia 或商店頁，候選如右） | https://en.wikipedia.com/wiki/20_Minutes_Till_Dawn ｜ https://store.steampowered.com/app/1966900 |
| 操作 | 不同於 Vampire Survivors，角色不會自動攻擊或自動換彈；玩家控制移動、瞄準、戰鬥 | 【媒體】（Wikipedia，搜尋摘要） | https://en.wikipedia.com/wiki/20_Minutes_Till_Dawn |
| 升級數量 | 超過 50 種升級 | 【官方】（商店頁文字，搜尋摘要；摘要未指明頁面，候選為 Steam 或 Epic 商店頁） | https://store.steampowered.com/app/1966900 ｜ https://store.epicgames.com/p/20-minutes-till-dawn-be3305 |
| 局外成長 | 用 Souls 解鎖 Runes | 【媒體】（搜尋摘要） | https://en.wikipedia.com/wiki/20_Minutes_Till_Dawn |
| 武器進化 | 「達到 20 級可進化武器，有 3 條進化路線」（摘要未說清是角色等級或武器等級） | 【媒體】（TouchArcade，2023-09，搜尋摘要） | https://toucharcade.com/2023/09/25/20-minutes-till-dawn-mobile-weapon-evolutions-update-1-0-download-now-available-premium-android-iphone/ |
| 1.0 日期 | 2023-06-08（iOS／Android／PC 同步） | 【媒體】（搜尋摘要） | https://toucharcade.com/2023/06/06/20-minutes-till-dawn-1-0-update-release-date-iphone-android-pc-free/ |
| 評價 | Softpedia 7.5/10（稱讚角色多樣與幾個很酷的 build，批評核心循環不會演變）；OpenCritic 頂尖評論平均 77、50% 推薦 | 【媒體】（搜尋摘要） | https://www.softpedia.com/reviews/games/pc/20-minutes-till-dawn-review-537336.shtml ｜ https://opencritic.com/game/13483/20-minutes-till-dawn |
| 負面意見 1 | Steam 負評：「簡單到可笑，解鎖幾個升級後幾乎不可能輸」 | 【論壇/自述】（單一玩家評論，搜尋摘要） | https://steamcommunity.com/id/Whyhelloder/recommended/1966900 |
| 負面意見 2 | Switch 版評論（7.5）：不同角色打起來節拍感覺都一樣 | 【媒體】（搜尋摘要） | https://waytoomany.games/2023/12/30/review-20-minutes-till-dawn-switch/ |
| 每次升級選項數 | 查不到（記憶中為 5 選 1，低信心） | 【記憶，未查證】 | — |
| 內容量、HLTB | 查不到 | — | — |

### 1.7 HoloCure（Kay Yu，免費同人遊戲）— 明細

| 參數 | 數值 | 標籤 | 來源 |
|---|---|---|---|
| 單局結構 | 關卡最終 Boss 在 20:00 出現，擊敗後關卡結束並解鎖下一關；另有 Endless 模式 | 【玩家 wiki】（搜尋摘要） | https://holocure.wiki.gg/wiki/Stage |
| Boss 血量範例 | Stage 1 最終 Boss（Smol Ame）25,000 HP，20:00 出現 | 【玩家 wiki】（搜尋摘要） | https://holocure.wiki.gg/wiki/Stage_1 |
| 升級選項內容 | 升級時可能出現新武器、道具、屬性加成（StatUp）、消耗品 | 【玩家 wiki】（搜尋摘要） | https://holocure.wiki.gg/wiki/Weapon |
| Collab | 兩把滿級基礎武器＋Golden Anvil 合成；兩把可合成的武器升到 7 級後 Golden Anvil 才開始掉落 | 【玩家 wiki】（搜尋摘要） | https://holocure.wiki.gg/wiki/Collab |
| Collab 的槽位效果 | 合成後空出一個武器槽，可再拿一把；用掉的武器不再出現在升級選項 | 【玩家 wiki】＋【媒體】（搜尋摘要） | https://holocure.wiki.gg/wiki/Collab ｜ https://www.gfinityesports.com/article/holocure-collabs |
| Super Collab | Collab 武器再加一件指定道具 | 【媒體】（搜尋摘要） | https://www.gfinityesports.com/article/holocure-collabs |
| Stamps | 每把武器最多裝 3 個 stamp（0.6 版加入 HUD 顯示） | 【媒體】＋【玩家 wiki】（搜尋摘要） | https://www.gamezebo.com/walkthroughs/holocure-stamps/ ｜ https://holocure.wiki.gg/wiki/Update_0.6_Release_Patch/undocumented |
| UX 細節 | 0.6 版把 collab 清單加進升級選單 | 【玩家 wiki】（搜尋摘要） | https://holocure.wiki.gg/wiki/Update_0.6_Release_Patch/undocumented |
| 槽位與選項數 | 6 武器＋6 道具；每次升級 4 選 1 | 【記憶，未查證】 | 建議查證：https://holocure.wiki.gg/wiki/Weapon |
| 主動技 | 每個角色有一個冷卻制 Special | 【記憶，未查證】 | — |
| 非戰鬥支線 | Holo House（釣魚、種田等），在局外 | 【記憶，未查證】 | — |
| Reroll／Eliminate／Hold 次數、內容量 | 查不到 | — | — |

### 1.8 沒有搜尋到的遊戲（全部為記憶，使用前必須補查）

| 遊戲 | 記得的設計要點 | 標籤 |
|---|---|---|
| Megabonk（2025-09） | 3D 第三人稱 survivors-like；自動攻擊，但有跳躍／滑行等移動技巧；地圖上有寶箱（用金幣開）與神龕；分關計時、Boss 傳送門；武器 4＋Tome 4＋道具無上限；3 選 1；單人開發；售價約 US$9.99 | 【記憶，未查證】（槽位數中等信心，其餘數字低信心） |
| BALL x PIT（2025-10） | 打磚塊＋survivors 升級＋局外基地建設；手動瞄準發球；球 4 槽＋被動 4 槽；球 3 級後可 Fusion（兩球合一）或 Evolution（特定組合變新球）；3 選 1；每關尾 Boss；基地建築解鎖角色與加成；售價約 US$14.99 | 【記憶，未查證】（槽位數中等信心） |
| The Spell Brigade | 1–4 人線上合作、法術有友軍傷害、地圖任務目標 | 【記憶，未查證】（低信心；參數全部查不到） |
| Soulstone Survivors | 不計時，靠擊殺數填滿量條召喚 Boss，打夠 Boss 開傳送門；6 個主動技；Curses 疊加難度；常見批評是特效太多看不清與後期掉幀，開發者加了特效透明度選項 | 【記憶，未查證】 |
| Death Must Die | Hades 式神祇祝福（3 選 1，有稀有度）；有 dash；可切自動／按住攻擊；局外是 Diablo 式隨機詞綴裝備 | 【記憶，未查證】 |
| Monsters are Coming! Rock & Road（2025-11） | 英雄自動攻擊＋採集資源＋在一座**會移動的城市**上蓋塔防守；與本專案的「移動堡壘」假設最接近 | 【記憶，未查證】（參數與評價查不到；強烈建議另行查證） |
| Thronefall（1.0：2024-10） | 白天在固定地塊上蓋建築（**不限時，玩家自己按鍵開始夜晚**），夜晚守波次，英雄自動攻擊近敵；每關約 10–15 分 | 【記憶，未查證】 |
| Dome Keeper（2022-09） | 兩波之間下去挖礦，**限時**（要在下一波前回到基地）；Godot 製作 | 【記憶，未查證】 |
| Vampire Crawlers | poncle 的衍生作，2026 年已有攻略文章（只確認存在，內容未查） | 【媒體】（搜尋結果標題）https://www.videogameschronicle.com/guide/vampire-crawlers-all-stats-effects-explained/ |

### 1.9 內容量：EA 首發 vs 1.0 vs 現在

| 遊戲 | EA 首發 | 1.0 | 現在 | 標籤與來源 |
|---|---|---|---|---|
| Brotato | 查不到 | 1.0.0.3 當版新增 6 角色、7 武器、6 道具、5 菁英、12 挑戰（總量查不到；記憶中角色共 44） | 66 武器、59 角色、68 道具（Patch 1.1.6，2026-03） | 【玩家 wiki】https://brotato.wiki.spellsandguns.com/Patch_1.0.0.3 ｜【第三方估計】https://rogueranker.com/brotato-tier-list/ ｜44 角色為【記憶，未查證】 |
| 20 Minutes Till Dawn | 查不到 | 商店頁稱 50+ 升級；角色與武器數查不到 | 查不到 | 【官方】（搜尋摘要）https://store.steampowered.com/app/1966900 |
| Halls of Torment | 約 7 角色、3 關 | 約 11 角色、6 關、約 500 任務 | 查不到 | 【記憶，未查證】（低信心） |
| Vampire Survivors、DRG: Survivor、HoloCure、Soulstone、Death Must Die、Megabonk、BALL x PIT、The Spell Brigade | 查不到 | 查不到 | 查不到 | — |

這一題基本上沒有答到。原因是搜尋額度在查到內容量之前就用完。

### 1.10 Session UX 慣例

| 項目 | 已確認 | 記憶未查證 |
|---|---|---|
| 操作 | 20MTD 是手動瞄準＋手動換彈，被明確拿來與 VS 的自動攻擊對比【媒體】https://en.wikipedia.com/wiki/20_Minutes_Till_Dawn | VS 單手即可玩（只移動）；Brotato、HoT、Death Must Die 提供自動／手動切換；Megabonk 是 3D 雙類比；BALL x PIT 手動瞄準 |
| 合作 | 查不到 | VS 本機 4 人（2023）；Brotato 本機 4 人（2024）；The Spell Brigade 以線上合作為賣點 |
| 無障礙 | 查不到 | Brotato 有敵人血量／傷害／速度滑桿；VS 可關閃光特效與傷害數字；Soulstone 有特效透明度 |
| Steam Deck | 查不到 | VS 為 Verified；其餘查不到 |
| 傷害數字、畫面震動開關 | 查不到 | — |

---

## 2. CORE：哪些元素不可少

### 重點
在有資料的 6 款遊戲裡，四件事沒有例外：**（1）頻繁的「隨機 N 選 1」升級、（2）有明確終點且長度固定的單局、（3）武器升到某一級會發生質變的里程碑、（4）可選的難度階梯**。「自動攻擊」「永久數值成長」「30 分鐘」都有成功的反例，不算不可少。
這個結論的樣本只有 6 款，而且沒有任何開發者談話或負評統計支持，屬於【推論】。

### 已確認事實（跨遊戲不變量）

| 元素 | VS | Brotato | HoT | DRG:S | 20MTD | HoloCure |
|---|---|---|---|---|---|---|
| 隨機 N 選 1 升級 | 3–4【玩家 wiki】https://vampire-survivors.fandom.com/wiki/Level_up | 4【玩家 wiki】https://bloxodes.com/wiki/brotato/upgrades | 3–4【媒體】（候選出處，見 §1.4）https://www.thexboxhub.com/halls-of-torment-review/ | 「數個選 1」【媒體】https://techraptor.net/gaming/guides/deep-rock-galactic-survivor-guide | 有升級選擇，數量查不到 | 有，選項含武器／道具／屬性／消耗品【玩家 wiki】https://holocure.wiki.gg/wiki/Weapon |
| 固定長度、有終點 | 15／20／30 分＋Reaper【媒體】https://www.wikiwand.com/en/articles/Vampire_Survivors | 20 波【玩家 wiki】https://brotato.wiki.spellsandguns.com/Waves | 約 30 分【媒體】https://www.pcgamer.com/games/action/halls-of-torment-review | 5 關＋Dreadnought【媒體】https://www.pcgamer.com/games/roguelike/deep-rock-galactic-survivor-review | 20 分（可減半）【媒體】https://en.wikipedia.com/wiki/20_Minutes_Till_Dawn | 20:00 Boss【玩家 wiki】https://holocure.wiki.gg/wiki/Stage |
| 武器質變里程碑 | 進化（repo 既有筆記引 https://vampire.survivors.wiki/w/Evolution） | 同階合成升階【記憶，未查證】 | trait III／VI 階開放技能升級【論壇/自述】https://steamcommunity.com/app/2218750/discussions/0/3803903751086779801 | 6／12／18 級 overclock【玩家 wiki】https://deeprockgalactic.wiki.gg/wiki/Survivor:Overclocks | 進化、3 條路線【媒體】https://toucharcade.com/2023/09/25/20-minutes-till-dawn-mobile-weapon-evolutions-update-1-0-download-now-available-premium-android-iphone/ | 7 級 → Collab → Super Collab【玩家 wiki】https://holocure.wiki.gg/wiki/Collab |
| 難度階梯 | 【記憶，未查證】 | Danger 0–5【玩家 wiki】https://brotato.wiki.spellsandguns.com/Dangers | 【記憶，未查證】 | 各 biome 的 hazard【媒體】https://techraptor.net/gaming/guides/deep-rock-galactic-survivor-guide | 【記憶，未查證】 | Hard Stage、Endless【玩家 wiki】https://holocure.wiki.gg/wiki/Stage |

其他已確認、與「回饋節奏」有關的事實：
- HoT 的評論者把節奏描述成「大約每 30 秒跳一次選單」【媒體】https://www.thexboxhub.com/halls-of-torment-review/ （出處為同一批評論之一，見 §1.4）。
- VS 在 20 級與 40 級各給一次 +100% Growth 直到升下一級【玩家 wiki】https://vampire-survivors.fandom.com/wiki/Level_up 。這是把「升級變慢」的門檻和「下一級加速」綁在一起的設計。
- VS 在所有東西滿級後，升級改給金幣或烤雞（0.8.0）【論壇/自述】https://www.tvtropes.org/pmwiki/pmwiki.php/VideoGame/VampireSurvivors 。也就是不讓任何一次升級落空。
- repo 既有筆記引用的兩篇分析把 VS 的吸引力歸因於「幾秒一次的回饋」與賭博心理式的獎勵呈現（本次未重查）：https://mechanicsofmagic.com/2024/05/22/critical-play-vampire-survivors/ ｜ https://www.port.ac.uk/news-events-and-blogs/blogs/popular-culture/vampire-survivors-how-developers-used-gambling-psychology-to-create-a-bafta-winning-game

### 記憶未查證
- Luca Galante 曾在博弈／老虎機產業工作，並說過寶箱開啟的演出借用了那邊的經驗；原型受手機遊戲 Magic Survival 啟發【記憶，未查證】。本次沒有查到任何他的訪談或演講原文，**不要引用為直接引語**。
- Thomas Gervraud（Brotato）、Chasing Carrots（HoT）、Funday Games（DRG:S）的談話內容：查不到。

### 推論
- **升級池總量大約等於一局預期的升級次數。** VS 填滿 6+6 槽要 78 次升級（未查證參數）；HoT 玩家說攻擊 trait 在 80–85 級點滿【論壇/自述】https://steamcommunity.com/app/2218750/discussions/0/3803903751086779801 。兩者都是「一局快結束時剛好接近滿裝」。【推論】
- **XP 曲線的形狀決定每局幾級。** VS 每級所需 XP 是線性遞增（+10／+13／+16）【玩家 wiki】https://vampire.survivors.wiki/w/Level_up ，所以 30 分鐘能升幾十級；Brotato 每級所需是 (Level+3)² 的二次式【玩家 wiki】https://brotato.wiki.spellsandguns.com/Experience ，升 20 次就要 4,310 XP，所以一局級數少得多，成長主力改由商店承擔。【推論】
- **核心是「頻繁的小決策＋指數成長＋明確終點」，不是特定的 30 分鐘或 6+6。** 六款的單局長度從約 17.5 分鐘戰鬥（Brotato）到 30 分鐘不等，選項數 3–4，但上表四項都在。【推論】

### 反例（主動找的否證）
- **自動攻擊不是必要條件**：20MTD 是手動瞄準＋手動換彈【媒體】https://en.wikipedia.com/wiki/20_Minutes_Till_Dawn ，仍被媒體與評分站歸在這個類型並拿到 OpenCritic 77【媒體】https://opencritic.com/game/13483/20-minutes-till-dawn 。它的商業成績本次沒查到。
- **連續計時不是必要條件**：Brotato 用 20–90 秒的短波次加商店【玩家 wiki】https://brotato.wiki.spellsandguns.com/Waves ；DRG:S 用 5 關任務制【媒體】https://www.pcgamer.com/games/roguelike/deep-rock-galactic-survivor-review 。
- **永久數值成長不是必要條件**：Brotato 沒有永久數值，只有解鎖【記憶，未查證】。這點若查證屬實，是最強的反例。
- **戰鬥中即時暫停升級不是必要條件**：Brotato 把升級延到波次結束【記憶，未查證】。

### 缺口
- 沒有任何「拿掉某元素後玩家說不好玩」的負評統計。
- 沒有開發者談話、GDC、Game Maker's Toolkit、Design Doc、學術論文的任何一筆來源。

---

## 3. DIFFERENTIATORS：每款改了什麼

### 重點
已確認的差異化手法有三類：改操作（20MTD 手動瞄準）、改單局骨架（Brotato 波次＋商店、DRG:S 任務＋撤離）、改 build 的質變方式（HoloCure 合成、DRG:S overclock）。玩家是否買單，本次只有評分層級的證據，沒有銷量層級的（銷量由其他研究員負責）。

### 已確認事實

| 遊戲 | 改了什麼 | 評價證據 |
|---|---|---|
| Brotato | 短波次＋每波商店；升級只給屬性（4 選 1），武器與道具從商店買；角色本身就是規則修改器（One Armed 只能拿 1 把、Multitasker 12 把、Bull 不能用武器）【玩家 wiki】https://brotato.wiki.spellsandguns.com/Weapons | 查不到評分；1.1.6 版仍在更新【第三方估計】https://rogueranker.com/brotato-tier-list/ |
| DRG: Survivor | 5 關任務制、菁英收尾、30 秒撤離；武器 18 級三段 overclock【媒體】https://www.pcgamer.com/games/roguelike/deep-rock-galactic-survivor-review ｜【玩家 wiki】https://deeprockgalactic.wiki.gg/wiki/Survivor:Overclocks | PC Gamer 90、Game8 86【媒體】https://game8.co/articles/reviews/deep-rock-galactic-survivor-review |
| Halls of Torment | Diablo 式的 build 思考；技能由菁英掉落卷軸取得，不走升級選單【媒體】https://www.pcgamer.com/games/action/halls-of-torment-review ｜ https://gamertweak.com/all-ability-upgrades-halls-of-torment | PC Gamer 90；OpenCritic 84、94% 推薦【媒體】https://opencritic.com/game/17345/halls-of-torment/reviews |
| 20 Minutes Till Dawn | 手動瞄準與換彈；可把單局減半【媒體】https://en.wikipedia.com/wiki/20_Minutes_Till_Dawn | OpenCritic 77、僅 50% 推薦；批評是核心循環不演變、不同角色節拍相同【媒體】https://opencritic.com/game/13483/20-minutes-till-dawn ｜ https://www.softpedia.com/reviews/games/pc/20-minutes-till-dawn-review-537336.shtml ｜ https://waytoomany.games/2023/12/30/review-20-minutes-till-dawn-switch/ |
| HoloCure | 合成後空出武器槽、三層合成（基礎 → Collab → Super Collab）、每把武器 3 個 stamp【玩家 wiki】https://holocure.wiki.gg/wiki/Collab | 查不到評分 |

### 記憶未查證
- DRG:S 的可破壞地形與採礦、Megabonk 的 3D 移動、BALL x PIT 的打磚塊物理與基地建設、The Spell Brigade 的合作與友軍傷害、Death Must Die 的神祇祝福與裝備掉落：全部【記憶，未查證】，評價與銷量查不到。

### 推論
- 評分最高的兩款（DRG:S、HoT 都是 PC Gamer 90）改的是「單局骨架」或「build 深度」，核心四項都保留。只改操作、核心循環沒有新層次的 20MTD，媒體評分明顯較低。樣本太小，只能當假設。【推論】
- Brotato 的角色差異做在「規則」而不是「數值」（槽數 1／6／12／0）。這種做法每個角色的美術與程式成本低，重玩價值高，適合小團隊。【推論】

### 缺口
- 「玩家是否獎勵這個差異化」需要銷量與評論數，本檔沒有。
- 2026 年新作完全沒查。

---

## 4. 已知的設計失敗模式

### 重點
本次只查到三條有來源的失敗訊號：局外成長把難度壓平、核心循環不演變、Boss 可被取巧。其他常被提到的問題（前 5 分鐘太慢、後期掉幀、站樁打法等）這次都沒有找到來源，列在記憶區。

### 已確認事實

| 失敗模式 | 證據 | 標籤與來源 |
|---|---|---|
| 局外成長讓遊戲失去挑戰 | 20MTD 負評：「解鎖幾個升級後幾乎不可能輸」 | 【論壇/自述】（單一評論）https://steamcommunity.com/id/Whyhelloder/recommended/1966900 |
| 核心循環不演變、角色之間沒有差別 | Softpedia：核心循環不會演變；WayTooManyGames：不同角色的節拍感覺一樣 | 【媒體】https://www.softpedia.com/reviews/games/pc/20-minutes-till-dawn-review-537336.shtml ｜ https://waytoomany.games/2023/12/30/review-20-minutes-till-dawn-switch/ |
| Boss 可被取巧、平衡問題 | Twinfinite 對 DRG:S（EA 時期）的缺點列表 | 【媒體】https://twinfinite.net/reviews/deep-rock-galactic-survivor-review/ |
| Boss 難度尖峰 | The Xbox Hub：HoT 某關兩隻 Boss 最常終結他們的局 | 【媒體】https://www.thexboxhub.com/halls-of-torment-review/ |
| 單局要一整段不被打斷的時間 | HoT 評論者：開局前要確定有 25 分鐘空檔 | 【媒體】（出處為 §1.4 所列評論之一）https://www.godisageek.com/reviews/halls-of-torment-review |

已確認的「對策」：
- 敵人數量上限：VS 存活 ≥300 時停止週期性生成【玩家 wiki】https://vampire-survivors.fandom.com/wiki/Debuff_resistance （頁面待確認）；地面寶石 >400 時合併成紅寶石【論壇/自述】https://steamcommunity.com/app/1794680/discussions/0/3717188244455231479/?ctp=3 。兩者都兼顧效能與畫面可讀性。
- 反拖延：DRG:S 在菁英／Boss 出現後讓敵人持續變強【媒體】https://www.ginx.tv/en/survivor-review 。
- 縮短單局：20MTD 有減半模式【媒體】https://en.wikipedia.com/wiki/20_Minutes_Till_Dawn ；DRG:S 有 3 關的 Mastery dive【媒體】https://patchtracker.gg/deep-rock-galactic-survivor/update-03-masteries ；VS 有 15 與 20 分鐘的關卡【媒體】https://www.wikiwand.com/en/articles/Vampire_Survivors 。
- 不讓升級落空：VS 0.8.0 起滿裝後改給金幣／烤雞【論壇/自述】https://www.tvtropes.org/pmwiki/pmwiki.php/VideoGame/VampireSurvivors 。
- 把資訊放進選單：HoloCure 0.6 把 collab 清單加進升級選單【玩家 wiki】https://holocure.wiki.gg/wiki/Update_0.6_Release_Patch/undocumented 。

### 記憶未查證（常見說法，本次沒有來源）
- 前 5 分鐘太慢、爽感來得太晚。
- 可行 build 太少，或有一套壓倒性最佳解。
- 局外成長變成必要的農。
- 後期特效太多看不清、掉幀（Soulstone Survivors 常被這樣批評）。
- 站著不動就能贏的打法。VS 靠撿寶石、撿寶箱讓玩家移動；DRG:S 靠採礦與任務目標。

### 缺口
- 沒有系統性的負評統計，也沒有任何一篇專門談失敗模式的分析文。上表每條都只有一兩個來源，不能代表整體玩家意見。

---

## 5. 加入非戰鬥階段後，節奏會怎樣

### 重點
本次唯一有數字的案例是 Brotato：戰鬥段 20–60 秒（末波 90 秒），每段之後進一次不限時的商店，全局 19 次中斷，這個節奏是被市場接受的。更長或限時的建造階段（Thronefall、Dome Keeper、Monsters are Coming! Rock & Road）這次沒有查到任何資料。

### 已確認事實
- Brotato：第 1 波 20 秒，每波 +5 秒到 60 秒，第 20 波 90 秒；波與波之間進商店，商店最多 4 件商品、可鎖定【玩家 wiki】https://brotato.wiki.spellsandguns.com/Waves ｜ https://brotato.wiki.spellsandguns.com/Shop 。
- Brotato 的商店內容隨波次逐步開放稀有度（第 1 次只有 Tier 1，第 8 波起全開）【媒體】https://gameplay.tips/guides/brotato-useful-tips-for-the-shop.html 。也就是早期商店的決策很少、很快，後期才變複雜。
- DRG:S 用關卡切段：5 關，每關以菁英收尾再撤離，30 秒登艙【媒體】https://www.pcgamer.com/games/roguelike/deep-rock-galactic-survivor-review 。
- VS、HoT、HoloCure、20MTD 的單局內沒有查到任何獨立的非戰鬥階段；它們的「暫停」只有升級選單。HoT 約每 30 秒一次【媒體】（候選出處，見 §1.4）https://www.thexboxhub.com/halls-of-torment-review/ 。

### 記憶未查證
- Brotato 的商店不限時，而且升級與箱子都延到這時才結算，所以戰鬥段完全不被打斷。
- DRG:S 的採礦發生在戰鬥當中，不是獨立階段；關與關之間有不限時商店。
- Thronefall 的白天不限時，由玩家自己觸發夜晚；建築只能蓋在固定地塊。
- Dome Keeper 的採礦階段限時，壓力來自「下一波前要回來」。
- Monsters are Coming! Rock & Road 是移動城市＋採集＋塔防＋自動攻擊；評價與節奏相關評論查不到。

### 推論
- **被接受的中斷有兩個共同點：玩家自己控制長度，以及中斷時做的事就是 build 決策本身。** Brotato 的商店兩者都符合。【推論】
- **本專案原型的 45 秒白天／40 秒夜晚，切換頻率與 Brotato 的波長（20–60 秒）同一量級，所以「切換太頻繁」本身不是問題。** 差別在於原型的白天是限時的即時採集，不是不限時的選單。這比較接近記憶中的 Dome Keeper，而不是 Brotato。哪一種比較好，本次沒有證據。【推論】
- **雙重暫停的風險。** 原型同時有「隨時跳出的升級三選一」和「上甲板建造（時間暫停）」。若平均 20–30 秒升一級，再加上每 85 秒一輪晝夜，玩家每分鐘會被打斷 3–4 次。HoT 的「約每 30 秒一次」是有來源的可接受上限參考值，超過多少會出問題則沒有證據。【推論】

### 缺口
- 沒有任何一篇評論或分析直接討論「建造階段多長會讓 survivors-like 玩家流失」。這是本專案最需要的證據，目前是空的。

---

## 6. 價格與內容量的期待

### 重點
**查不到。** 這一題沒有任何搜尋結果。以下只有記憶中的價格帶，沒有「玩家期待幾小時」的資料。

### 記憶未查證

| 價格帶 | 記得的例子 | 記得的共同點 |
|---|---|---|
| US$3–5 | Vampire Survivors（EA 2.99 → 4.99）、Brotato 4.99、20 Minutes Till Dawn（EA 2.99 → 4.99）、Halls of Torment（EA 4.99） | 2D、小團隊或個人、以「便宜到不用考慮」為賣點 |
| US$8–10 | DRG: Survivor（EA 9.99）、Megabonk 9.99、Soulstone Survivors（EA） | 3D 或既有 IP 或製作規格較高 |
| US$13–15 | BALL x PIT 14.99、Thronefall | 有發行商、玩法混種、完成度高 |
| 免費 | HoloCure | 同人作品 |

全部【記憶，未查證】，各價格的時點也未確認。

### 推論
- US$3–5 帶的四款都是這個類型最早的一批，定價錨點由它們設下。新作若定在 US$8 以上，記憶中的例子都帶有 3D、IP、合作或明顯的玩法混種其中之一。本專案若主打「塔防／建造混種」，定價有理由高於 US$5，但需要其他研究員的銷量資料佐證。【推論，證據薄弱】

### 缺口
- 每個價格帶的預期遊玩時數、退款率、評論中提到「不值這個價」的比例：查不到。
- HowLongToBeat 的任何數字：查不到。

---

## 7. 建議的預設參數範圍【推論】

整張表都是推論。「依據」欄標明它建立在已確認資料（✔）還是未查證記憶（◐）上。內容量三列的證據最弱。

| 參數 | 建議範圍 | 依據 |
|---|---|---|
| 單局長度 | 15–20 分鐘為主，上限 30 分鐘；提供一個減半模式 | ✔ VS 15／20／30、HoloCure 20、20MTD 20 可減半、Brotato 戰鬥 17.5 分、HoT 約 30 |
| 單局終點 | 明確的 Boss 或撤離，不要只是「時間到」 | ✔ VS Reaper、HoloCure 20:00 Boss、DRG:S Dreadnought＋撤離 |
| 局內分段 | 3–5 個可感知的節點（菁英、Boss、關卡切換） | ✔ DRG:S 5 關每關菁英收尾；◐ VS 每隔數分鐘的寶箱 Boss |
| 每次升級選項數 | 3 個起跳，可用屬性或局外解鎖加到 4 | ✔ VS 3–4、Brotato 4、HoT 3–4 |
| Reroll／Banish／Skip | 初始 0–1 次，靠局外解鎖慢慢加；上限個位數到 10 | ✔ VS 舊版 2／1、新版各 10（兩說並存） |
| 第一次升級 | 開局 30 秒內 | ✔ VS 第一級只要 5 XP；Brotato 第一級 16 XP 而第 1 波只有 20 秒。秒數本身是推論 |
| 平均升級間隔 | 計時制 20–30 秒；波次＋商店制可以更長 | ✔ HoT「約每 30 秒」與 80–85 級／30 分；Brotato 二次式曲線 |
| 每局升級次數 | 計時制 40–80 次；波次＋商店制 15–30 次 | ✔ HoT 80–85；◐ Brotato 級數為記憶 |
| XP 曲線 | 每級所需線性遞增（計時制）；或二次式（若成長主力在商店） | ✔ VS +10／+13／+16；Brotato (Level+3)² |
| 武器槽 | 4–6 | ✔ Brotato 6；◐ VS 6、DRG:S 4、HoloCure 6 |
| 被動／道具槽 | 4–6，或走商店制時不設上限 | ✔ VS 被動 6；◐ Brotato 無上限 |
| 武器最高級 | 5–8 級，滿級後要有一次質變 | ✔ HoloCure 7 級後合成、DRG:S 6／12／18；◐ VS 8 |
| 升級池總量 | 約等於一局預期升級次數，滿了之後給金幣或回血 | ✔ VS 0.8.0 的滿裝替代選項；HoT 80–85 級點滿；◐ VS 78 次 |
| 可選項目數 ÷ 槽位數 | 試玩版至少 2 倍，EA 至少 3–4 倍 | 沒有直接證據；由「每局不該拿到全部東西」推得 |
| 同屏敵人 | 以 200–300 為常態設計，壓力測試到 500 以上 | ✔ VS 的 300 門檻；◐ Brotato 約 100 |
| 地面掉落物上限 | 設上限並合併超出的部分 | ✔ VS 寶石 400 上限＋紅寶石 |
| 難度階梯 | 5–6 階，通關後逐階解鎖 | ✔ Brotato Danger 0–5、DRG:S 各 biome hazard |
| 局外成長 | 以成就式解鎖為主；永久數值可以很少或沒有 | ✔ VS 有 PowerUps；◐ Brotato 無永久數值 |
| 試玩版內容量 | 2–3 角色、8–12 武器、8–12 被動、1 關、1–2 Boss、3–5 個質變組合 | 證據薄弱：內容量幾乎都查不到 |
| EA 首發內容量 | 6–10 角色、20–30 武器、15–20 被動、2–3 關 | 證據薄弱：只有 HoT「約 7 角色、3 關」的低信心記憶 |
| 1.0 內容量 | 查不到足夠資料，不給範圍 | Brotato 現況 59 角色／66 武器是 1.0 之後三年多的累積，不能當 1.0 目標 |

---

## 8. 收尾

### (a) 矛盾與不確定

1. **VS 的 Reroll／Skip／Banish 次數**：舊版 wiki 修訂寫 Reroll 2 階、Skip 1 階（https://vampire-survivors.fandom.com/wiki/PowerUp?oldid=5168 ）；較新的攻略寫各最多 10 次（https://gamepur.com/?p=354223 ）。應是版本差異，兩者都沒標版本號。
2. **VS 的 XP 曲線**：vampire.survivors.wiki 給的是每級增量（+10／+13／+16），Fandom 給的是 20／40 級的一次性門檻（+600／+2,400）。兩者可能同時成立，也可能是同一件事的不同寫法，沒開原頁無法判斷。§1.2 的「升到 20 級累計 1,805 XP」只用了前者。
3. **VS 的敵人上限**：wiki 說 300 是「停止週期性生成」的門檻，不是硬上限；Twinfinite 某頁說有 500 sprite 硬上限，但該頁被搜尋工具判為不可靠。300 門檻的實際出處頁也沒確認。
4. **Brotato 第 20 波長度**：wiki 內文說波長增加到 60 秒為止，表格卻列第 20 波 90 秒（https://brotato.wiki.spellsandguns.com/Waves ）。本檔採表格值。
5. **Brotato 道具數**：rogueranker 寫 1.1.6 版 68 道具（https://rogueranker.com/brotato-tier-list/ ），與記憶中的「數百件道具」差很多。可能該站只算 tier list 收錄的項目。
6. **DRG:S 的關數**：一個來源說 dive 有 3 關，評論說 5 關。3 關的說法可能指本傳 Deep Rock Galactic 的 Deep Dive，或指 Survivor 的 Mastery dive（https://patchtracker.gg/deep-rock-galactic-survivor/update-03-masteries ）。本檔採評論的 5 關（Elimination 模式）。
7. **HoT 的選項數**：只有評論的「3 或 4 個」，不知道基礎值是哪個、什麼條件變 4。
8. **20MTD 的「20 級可進化」**：摘要沒說是角色等級還是武器等級。
9. **HoloCure 的 Collab 數量**：一個來源說 8 種，另一個談 0.7 版又新增 2 個 Collab 與 1 個 Super Collab。版本不同，本檔不採用數字。
10. **一則 itch.io 留言稱「每級所需 XP 為 8n²」**（https://itch.io/post/10422513 ），不確定在講哪款遊戲，不採用。
11. **升級該即時暫停還是延後結算**：repo 既有筆記 `玩法研究.md` 建議「隨時升級，不只天亮」，這是 VS／HoT 的做法；Brotato 則延到波次結束（記憶未查證）。兩種都有成功案例，本檔沒有證據判定哪個適合混種玩法。
12. **一篇 GamesRadar 文章**標題說某款新 roguelike「已有 2 萬則 Steam 評論」（https://gamesradar.com/this-new-roguelike-has-enough-hordes-to-rival-vampire-survivors-and-its-already-got-20000-steam-reviews ）。它出現在 20 Minutes Till Dawn 的搜尋結果裡，但標題沒寫是哪款遊戲，本檔不採用。
13. **本檔所有【記憶，未查證】項目**都可能有錯，尤其是 Megabonk、BALL x PIT 的槽位數與所有日期、價格。

### (b) 查不到的項目

沒有查到的原因幾乎都是搜尋額度用完，不是資料不存在。補查時建議的查詢如下（依對本專案的重要性排序）。

| 優先 | 查不到的項目 | 建議查詢 |
|---|---|---|
| 1 | 混種遊戲的節奏評價：Monsters are Coming! Rock & Road、Thronefall、Dome Keeper 的建造／採集階段長度與相關評論 | `Monsters are Coming Rock & Road review pacing gathering building`；`Thronefall day phase no timer design`；`Dome Keeper wave timer seconds mining` |
| 2 | 開發者談話：Luca Galante、Thomas Gervraud、Chasing Carrots、Funday Games | `Luca Galante interview slot machine Vampire Survivors design`；`Brotato developer interview Thomas Gervraud design waves shop`；`Halls of Torment Godot showcase interview`；`Funday Games Deep Rock Galactic Survivor design talk mining` |
| 3 | EA 首發與 1.0 的內容量（角色、武器、被動、關卡、Boss、成就），11 款全部 | `"Early Access" launch content characters weapons stages` 加遊戲名；Steam 商店頁的「What is the current state of the Early Access version」段落 |
| 4 | Megabonk、BALL x PIT、The Spell Brigade、Soulstone Survivors、Death Must Die 的全部參數 | 各遊戲 wiki 的 Weapons／Level up／Stages 頁 |
| 5 | HowLongToBeat 的主線／全完成時數，11 款全部 | `howlongtobeat` 加遊戲名 |
| 6 | 每局大約升幾級、早中晚期的升級間隔秒數（VS、DRG:S、HoloCure、Megabonk） | `Vampire Survivors typical level at 30 minutes`；`Deep Rock Galactic Survivor level at stage 5` |
| 7 | 同屏敵人的常態值與上限、效能相關的開發者說明（尤其 Godot 製作的 Brotato 與 HoT） | `Halls of Torment Godot performance enemies on screen`；`Brotato max enemies cap wiki` |
| 8 | 設計分析：GDC、Game Developer、Game Maker's Toolkit、Design Doc、Adam Millard、學術論文 | `Vampire Survivors design analysis GDC`；`survivors-like genre academic paper reward schedule` |
| 9 | 失敗模式的負評統計（前段太慢、農度、可讀性、站樁） | `survivors-like negative reviews slow start grind`；個別低評價作品的 Steam 評論 |
| 10 | 價格對內容量的期待 | `survivors-like price expectations hours content $4.99 vs $9.99 reviews` |
| 11 | UX：Steam Deck 驗證狀態、合作模式、無障礙選項、傷害數字與震動開關 | Steam 商店頁與各遊戲設定選單截圖 |
| 12 | 2026 年新出的熱門作 | `best survivors-like 2026 Steam`、`bullet heaven 2026 new release` |
| 13 | DRG:S 單局分鐘數、武器槽數、選項數的來源 | `Deep Rock Galactic Survivor wiki weapon slots level 5 15 25` |
| 14 | HoT 的技能槽數、裝備欄數、Wellkeeper 規則 | `Halls of Torment wiki Wellkeeper retrieve item per run` |

另外：WebFetch 對 vampire.survivors.wiki 回報無法解析。若之後要讀 wiki 原頁，需要在 session 的網路設定中允許該網域；本次依指示沒有嘗試更改設定。

### (c) 對本專案的含意（推論）

以下全部是【推論】，而且建立在一份證據不足的筆記上。優先級最高的不是照做，而是先補查 §8b 的第 1 項。

1. **原型最缺的是「選擇壓力」，不是系統數量。** 3 把武器×5 級＋4 個被動，其中「治療」是一次性效果。玩家每局都會拿到全部東西，升級三選一沒有取捨。有資料的六款都讓可選項目遠多於槽位（Brotato 目前 66 把武器配 6 個槽）。在加新系統之前，先把武器加到 8 把以上並設 4 個槽，會比較接近類型的基本體驗。
2. **單局長度在範圍內。** 10 天 ×（45＋40 秒）＝850 秒，約 14 分鐘，落在 Brotato 的 17.5 分鐘戰鬥與 20MTD 減半模式的 10 分鐘之間。不需要為了「像 VS」而拉到 30 分鐘。
3. **晝夜切換頻率不是問題，但白天「限時」是未驗證的賭注。** Brotato 的戰鬥段也只有 20–60 秒，但它的中斷不限時。原型的白天是限時採集，沒有查到這種設計在 survivors-like 玩家身上的反應。建議做一個白天不限時（或可提前結束）的變體一起測。
4. **注意暫停疊加。** 升級三選一、上甲板建造、晝夜切換三種中斷同時存在。可測的做法有兩種：照 VS／HoT 即時升級；或照 Brotato（未查證）把升級集中到一個時點，例如天亮。HoT 的「約每 30 秒一次」可當即時升級的參考上限。
5. **第 10 天要有明確的高潮。** 有資料的遊戲都以 Boss 或撤離收尾。原型目前是「撐到第 10 天就贏」，建議在最後一夜放 Boss，並在中途放 1–2 個菁英夜當節點。
6. **武器滿級要有質變。** 原型的武器上限是 5 級，沒有進化或合成。六款裡每一款都有某種里程碑。做 3–5 個「武器滿級＋某條件 → 變形」就能補上，成本比加新武器低。
7. **局外成長可以很省。** 若 Brotato 沒有永久數值這點查證屬實，兩人兼職團隊可以只做成就式解鎖加 5 階難度，不必做一棵要平衡的永久升級樹。20MTD 的負評也顯示永久數值容易把難度壓平。
8. **及早訂效能預算。** VS 以 300 隻存活敵人為生成門檻，並把地面寶石限制在 400 顆。原型用 `Array` 存怪物與寶石，建議現在就設同類上限並在 Godot 4 裡測 300 隻以上，而不是等內容做完才發現掉幀。
9. **內容量目標先不要定。** 本檔的內容量資料幾乎是空的。依每週 15–20 人時估算，§7 的 EA 內容量範圍可能已經超出產能，需要等補查後再和產能一起評估。
10. **混種本身仍是未驗證假設。** 本檔沒有找到任何支持或反對「survivors-like＋塔防／建造」的設計證據。最接近的對照（Monsters are Coming! Rock & Road、Thronefall、Dome Keeper）全部只有未查證的記憶。

---

## 9. 第二輪補查結果（2026-12-08，WebSearch 約 25 次；以下全為搜尋摘要，未開原頁）

標籤沿用 §0。URL 為搜尋結果原樣。

### 9.1 新作參數

| 遊戲 | 參數 | 標籤 | 來源 |
|---|---|---|---|
| Megabonk | 起始 2 武器槽、最多 4；Tome 最多 4；額外槽位要完成任務後用 Silver Coins 在商店購買。任務門檻各來源不同（武器第 3 槽 25 任務、第 4 槽 35 或 45；Tome 槽 35／55／60），屬版本差異 | 【媒體】＋【玩家 wiki】（搜尋摘要） | https://bloxodes.com/wiki/megabonk/weapons ｜ https://gamerblurb.com/articles/megabonk-more-slots-guide-how-extra-weapon-slots-work ｜ https://selphie1999gaming.com/game-guides/megabonk/heres-how-to-unlock-weapon-and-tome-slots-in-megabonk/ ｜ https://www.destructoid.com/how-to-get-more-weapon-slots-and-tome-slots-in-megabonk/ |
| Megabonk | 每關有時限；PC Gamer 稱約 10 分鐘內要找到傳送門並召喚 Boss；擊敗關卡 Boss 開傳送門到下一關；Tier 3 可選擇打最終 Boss 結束或繼續刷分；局外成長含可用次數有限的 banish／skip／reroll | 【媒體】（搜尋摘要） | https://www.pcgamer.com/games/roguelike/megabonk-review ｜ https://www.destructoid.com/how-to-go-to-the-next-stage-in-megabonk/ ｜ https://gamerblurb.com/articles/megabonk-difficulty-and-duration-guide |
| Megabonk | 2025-09-18 發售；兩週賣 100 萬份；Steam 同時在線峰值 102,000+（另一報導 117,336）；價格各報導為 $9.99（另有 $5.49、$8–10 的說法，矛盾）；23,000 則評論 92%（2025 年 10 月初）；單人開發約 1 年；角色 20 名（某報導，時點不明）。沒有 EA 階段的記載 | 【媒體】（搜尋摘要） | https://www.gamesradar.com/games/roguelike/out-of-nowhere-roguelike-hit-megabonk-has-sold-1-million-copies-in-2-weeks-solo-creator-says-ill-be-eating-spaghetti-with-extra-sauce-tonight ｜ https://www.notebookcheck.net/Vampire-Survivors-esque-indie-reverse-bullet-hell-game-Megabonk-sells-1-million-copies-in-just-two-weeks.1132354.0.html ｜ https://www.pcgamesn.com/megabonk/steam-player-count-hades-2 |
| BALL x PIT | 每次升級 3 個隨機選項（被動或球）；物品最高 3 級；球 4 槽＋被動 4 槽（共 8）；Fission 隨機升一級（滿槽後不出現）；Fusion 合併兩顆滿級球並空出一格；Evolution 需兩顆 3 級相容球＋Fusion Reactor；進化數量各來源不一（42 球進化 vs 8 被動進化）。角色可改槽位配比（Ballbearer：球槽×2、無被動；Hoary Hoarder：球槽 2、被動槽×2） | 【媒體】（搜尋摘要） | https://deltiasgaming.com/?p=381498 ｜ https://digitalphablet.com/passive-evolution-all-about-balls/ ｜ https://www.dexerto.com/wikis/ball-x-pit/best-the-ballbearer-build/ ｜ https://www.pcgamesn.com/ball-x-pit/evolutions-tier-list |
| BALL x PIT | 無 EA，2025-10-15 全平台發售；定價 $14.99；PC Gamer 80／100，估約 20 小時內容後解鎖用盡；後續免費更新每次加 8–11 顆球與新角色；基地建設細節與單局長度查不到 | 【媒體】（搜尋摘要） | https://www.dekudeals.com/items/ball-x-pit ｜ https://www.pcgamer.com/games/roguelike/ball-x-pit-review |
| Soulstone Survivors | 1.0 於 2025-06-17（PC／PS5／Xbox）；列價 $14.99，首發折扣 35% 到 $9.74；1.0 有 22 名角色；EA 評論：「30 小時內解鎖所有東西」「以此價格內容偏少」；技能槽、單局長度、Boss 配額機制查不到 | 【媒體】（搜尋摘要） | https://www.notebookcheck.net/New-hack-and-slash-roguelite-RPG-hits-Steam-with-21-000-Very-Positive-reviews-massive-skill-trees-and-35-launch-discount.1038942.0.html ｜ https://xboxera.com/2025/06/25/soulstone-survivors-review ｜ https://web.phenixxgaming.com/2023/09/13/soulstone-survivors-pc-early-access-review |
| Death Must Die | EA 2023-11（11/14 或 11/15，兩說）；EA 預告描述 3 角色、6 位 God、每位 10+ 技能；較新描述 6 角色（各有天賦樹）、8 位 God、2 區域。單局長度、選項數查不到 | 【媒體】（搜尋摘要） | https://www.gematsu.com/games/death-must-die ｜ https://store.steampowered.com/app/2334730 |
| Vital Shell | 單人開發（MarvinWizard），2026-01-07 發售；單局約 20 分鐘打到關底 Boss（商店頁「fast runs, 20 minutes to reach the level's boss」）；商店頁當時列 5 關中前 2 關有 11 把可升級武器、14 個解鎖物；武器靠寶石插槽產生協同；加了閃避；Steam「壓倒性好評」1,643～1,824 則；唯一常見負評是內容有限（少數地圖、機體、敵人）；第三方估營收約 $19 萬（未驗證） | 【官方】＋【媒體】（搜尋摘要） | https://store.steampowered.com/app/3741860/Vital_Shell ｜ https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/ ｜ https://gamebrain.co/game/vital-shell ｜ https://www.fixgamingchannel.com/vital-shell-turns-gotw-38/ |
| The Spell Brigade | EA 2024-09-16；EA 期間賣出超過 100 萬份；1.0 預定 2026-04-29（PS5／PC）；社群指南稱 7 元素、10 種雙元素組合、3 個完成領域＋1 個製作中；玩家自報時數中位數約 10 小時（gamebrain）；槽位、單局長度查不到 | 【媒體】＋【第三方估計】 | https://massivelyop.com/2024/09/18/bullet-heaven-co-op-game-the-spell-brigade-is-now-available-in-early-access/ ｜ https://www.gematsu.com/2026/03/co-op-bullet-heaven-roguelite-game-the-spell-brigade-launches-april-29-for-ps5-pc ｜ https://gamebrain.co/game/the-spell-brigade |
| Monsters are Coming! Rock & Road | 2025-11 發售；媒體稱其為「自動戰鬥＋塔防」混種、移動城市；OpenCritic 評分 6–9.5；Steam 英文 Very Positive（928 則）；一則 7.5 分評論稱「短時間玩很強，但重複太多」；另一則稱適合短而高強度的單局 | 【媒體】（搜尋摘要） | https://www.thesixthaxis.com/2025/11/20/monsters-are-coming-rock-and-road-review/ ｜ https://opencritic.com/game/19705/-/reviews ｜ https://www.pcgamer.com/games/roguelike/this-brilliantly-strategic-roguelike-challenges-you-to-build-a-whole-city-on-wheels-and-keep-it-one-step-ahead-of-an-unending-horde-of-monsters |

### 9.2 已涵蓋遊戲的補強

| 遊戲 | 新資訊 | 標籤 | 來源 |
|---|---|---|---|
| Vampire Survivors | EA 首發內容（開發者後來自述）：7 角色、22 武器、12 PowerUp、1 關、23 成就，開發者估完成度 60%。EA 後路線圖：再加 9 角色、16 武器與進化、2 個 PowerUp、5 關、2 個新機制。1.0 於 2022-10-20 離開 EA，加入真正的最終 Boss 與結局、Greatest Jubilee、Inverse Mode、11 種語言 | 【媒體】（搜尋摘要） | https://www.pcgamer.com/vampire-survivors-will-get-9-more-characters-5-new-stages-and-16-new-weapons-before-release ｜ https://www.pcgamer.com/one-of-the-surprise-indie-hits-of-the-year-leaves-early-access-with-a-major-update ｜ https://gamespot.com/articles/vampire-survivors-1-0-patch-notes-new-stage-and-modes/1100-6508498/ |
| Vampire Survivors | 多數武器最高 8 級（Silver Wind、King Bible 為 8；Greatest Jubilee 為 9）；進化需武器滿級＋配對被動；槽位 6 武器 6 被動各來源說法不一（有的說共用 6），仍未驗證；一說場景拾取可使被動超過 6 | 【媒體】（搜尋摘要，來源不一致） | https://www.bluestacks.com/blog/game-guides/vampire-survivors/vps-items-guide-en.html ｜ https://primagames.com/gaming/vampire-survivors-passive-item-guide |
| Halls of Torment | EA 2023-05-24、1.0 2024-09-24（EA 17 個月）。EA 商店頁列：3+ 關、7+ 角色、11+ 技能、12+ Boss、30+ 怪物；1.0 列：6 關、11 角色與 marks、25 blessings；1.0 加最後一關 The Vault、Shrine of Torment、第 5 階 traits。價格 $4.99 → 1.0 漲到 $6.66（一則來源說仍 $4.99）。升級為「4 選 1」（攻略）；裝備欄 7（GamesRadar）或 8（Fantasywarden）個，兩說；Agony 依擊殺速度動態增加敵數、血量與 XP，上限 IV 或 V（Steam 玩家兩說） | 【官方】（商店頁列表，搜尋摘要）＋【媒體】＋【論壇/自述】 | https://www.gamedeveloper.com/press-release/halls-of-torment-will-release-its-1-0-version-on-steam-this-september-24 ｜ https://gamesradar.com/halls-of-torment-items-tier-list ｜ https://primagames.com/gaming/halls-of-torment-what-is-agony-mode ｜ https://steamcommunity.com/app/2218750/discussions/0/4346618033170500747 |
| DRG: Survivor | EA 2024-02-14（不是 2023）；1.0 2025-09-17（PC＋Xbox＋Game Pass）；EA 期間超過 100 萬玩家；1.0 加 6 類 Gear、Lethal Operations、mutators、Mastery；1.0 後定價 $12.99（首週 30% 折扣 $9.09）；每個 biome 5 個 hazard 等級；1.0 起每種任務為 5 個 sector＋gate；3 個 biome；單局分鐘數仍查不到；武器等級每局重置 | 【媒體】（搜尋摘要） | https://www.pcgamesn.com/deep-rock-galactic-survivor/1-0-launch ｜ https://www.gamesradar.com/games/roguelike/1-year-and-1-million-players-later-deep-rock-galactic-survivor-goes-1-0-in-september-plus-the-roguelike-rogue-cores-alpha-is-starting-soon-in-a-massive-day-for-dwarf-enthusiasts ｜ https://www.g2a.com/news/latest/deep-rock-galactic-survivor-1-0-adds-gear-system-and-after-hours-dlc/ ｜ https://deeprockgalactic.wiki.gg/wiki/Survivor:Equipment |
| Brotato | EA 2022-09、1.0 2023-06-28（約 10 個月）；1.0 新聞稿：波長 20–90 秒，玩家撿材料換經驗並在波間進商店；開發者目標是「倖存者式的怪潮＋自走棋式商店」；1.0 時角色 40+；EA 期間賣超過 100 萬份（Wikipedia）；Steam 定價 $4.99；HLTB（Switch 2 頁）主線 6 小時、主線＋支線 23 小時、全完成 67.5 小時 | 【官方】（新聞稿）＋【媒體】＋【第三方估計】 | https://www.gamespress.com/Brotato-10-Release ｜ https://en.wikipedia.com/wiki/Brotato ｜ https://www.dekudeals.com/items/brotato?platform=all ｜ https://www.gamesradar.com/one-of-the-highest-rated-roguelikes-of-all-time-is-now-officially-out-and-its-only-gotten-better |

### 9.3 開發者與分析（Priority 4）

| 來源 | 內容 | 標籤 |
|---|---|---|
| Luca Galante 訪談（PC Gamer、Game Informer 轉述） | 他過去做手機老虎機軟體；他說博弈背景主要影響的是寶箱開啟的演出（音效與動畫），不是整體設計；他也對 IGN 說「不知道為什麼這麼成功」。https://pcgamer.com/vampire-survivors-saved-its-creator-from-working-on-mobile-gambling-games ｜ https://www.thexboxhub.com/the-treasure-chest-trick-behind-vampire-survivors/ ｜ https://www.pcgamesn.com/vampire-survivors/creator-roguelike-successful | 【媒體】（搜尋摘要）。**修正 §2 記憶：「老虎機感」只確認到寶箱演出，不能擴大成整個遊戲的設計哲學。** |
| Galante 義大利文訪談（multiplayer.it） | 他想做一款「與玩家溝通、但把部分玩法自動化、更輕更即時」的遊戲。https://multiplayer.it/articoli/vampire-survivors-intervista.html | 【媒體】（搜尋摘要，轉述） |
| Brotato 1.0 新聞稿 | 見 §9.2；是開發者官方的「怪潮＋商店」設計意圖。https://www.gamespress.com/Brotato-10-Release | 【官方】 |
| Game Developer：Dome Keeper 訪談 | 標題談「系統彼此餵養」，描述遊戲分成挖礦與防守兩個截然不同的階段。https://www.gamedeveloper.com/business/how-dome-keeper-focuses-on-systems-that-feed-into-one-another | 【媒體】（僅標題與一句摘要） |
| How To Market A Game（Chris Zukowski）2026-05-19 | Vital Shell 顯示 bullet heaven 對小團隊仍可行，但「不再是快速出貨就賺錢的類型」；成功靠鮮明鉤子（PSX 機甲）、貼合氣氛的膠囊圖、被讚的配樂；賣點是發售後而非發售前行銷。https://howtomarketagame.com/2026/05/19/2026-state-of-bullet-heavens-how-vital-shell-succeeded/ | 【第三方估計】（僅開頭，搜尋摘要） |
| Epic Games Store 專文 | 稱此類型「即使失敗的一局也不是浪費時間」，因為會累積貨幣解鎖角色；適合短時段。https://store.epicgames.com/news/vampire-survivors-built-genre-autoshooter-bullet-heaven | 【媒體】（搜尋摘要） |

GDC 演講、學術論文、Game Maker's Toolkit 或 Design Doc 的影片：查不到。

### 9.4 失敗模式（新證據）

- 慢熱／教學不足、升級說明不清：Picayune Dreams、Survivor Mercs 的摘要（https://vaporlens.app/app/2088840/picayune_dreams.md ｜ https://www.tech-gaming.com/survivor-mercs/ ）【論壇/自述／第三方彙整，弱】。
- 局外成長過於拖沓：Army of Ruin、Grind Survivors 的評論摘要（https://vaporlens.app/app/1918040/army_of_ruin.md ｜ https://lordsofgaming.net/2026/03/grind-survivors-review-hellishly-good-but-not-quite-s-tier ）【論壇/自述，弱】。
- 內容少：Vital Shell（少數地圖、機體、敵人）、Soulstone EA（30 小時全解鎖）、BALL x PIT（約 20 小時）。見 §9.1。
- 單局時限太長：Fix Gaming 對 Vital Shell 的唯一抱怨是 Boss 前 20 分鐘的時限（https://www.fixgamingchannel.com/vital-shell-turns-gotw-38/ ）【媒體】。
- 重複：Rock & Road 的 7.5 分評論「短時間很強，但重複太多」（見 §9.1）。

### 9.5 第二輪後半（約 40 次搜尋累計）：記憶項目的查證結果

| 項目 | 結果 | 標籤 | 來源 |
|---|---|---|---|
| Brotato 同場敵人上限 | 原記憶「約 100」得到支持：wiki（biligame 鏡像）寫波次最多 100 隻同場；超過時隨機移除一隻且不掉素材 | 【玩家 wiki】（搜尋摘要） | https://wiki.biligame.com/brotato/Enemies ｜ https://brotato.wiki.spellsandguns.com/Enemies |
| Brotato 每局升級次數 | 一篇指南稱「通常只升約 20 級」；XP 公式與 4,310 累計 XP 再度確認；Mutant 因每級所需 XP 少而升更多次；升級選擇共用一個重抽價格；商店重抽首價＝波數＋max(1, 向下取整(0.5×波數))，第 1 波 2、第 19 波 28；買下 4 件商品後該次重抽免費；第 10／15／20 級的升級 100% 出 Tier 3 | 【玩家 wiki】（搜尋摘要） | https://bloxodes.com/wiki/brotato/upgrades ｜ https://brotato.wiki.spellsandguns.com/Shop ｜ https://brotato.wiki.spellsandguns.com/Upgrades |
| HoloCure 槽位與選項 | 升級畫面 4 個隨機選項，並有 Reroll／Eliminate／Hold（解鎖後）；6 個武器槽（含起始武器；另一來源說 5，矛盾，可能是舊版）；被動 6 個（單一來源）；Reroll 每買一次 +1、上限 10／局，可在同一次升級重複用；Eliminate 每次升級只能用一次、不能用於屬性升級與消耗品 | 【玩家 wiki】（搜尋摘要，版本 0.6／0.7 並存） | https://holocure.wiki.gg/wiki/Weapon ｜ https://holocure.wiki.gg/wiki/Skill |
| 20 Minutes Till Dawn | 武器 20 級可進化，從 3 條中選 1（需先到 20 級才看得到）；共 25 條升級樹、100 個升級，每條樹分三階，只需一個二階即可解鎖三階；每次升級選項數仍查不到 | 【玩家 wiki】（搜尋摘要） | https://20-minutes-till-dawn.fandom.com/wiki/Weapon_Evolutions ｜ https://20-minutes-till-dawn.fandom.com/wiki/Upgrades |
| DRG: Survivor 單局長度 | 評論稱 15–25 分鐘；另一評論稱從未超過 25 分；多數單局在 20 分鐘撤離點結束或被淹沒。（另一個不可靠網站稱每關約 5–7 分，不採用）；開發者說法：必須採礦、完成擊殺配額、30 秒內撤離；團隊只有 5 名全職；CCO 說「創新盡量壓低，因為我們有 50 人公司要養」 | 【媒體】（搜尋摘要） | https://steampulse.pages.dev/reviews/deep-rock-galactic-survivor ｜ https://gamesradar.com/games/fps/deep-rock-galactic-roguelike-dev-says-innovation-for-innovations-sake-is-too-expensive-to-survive-were-a-studio-of-50-people-with-bills-to-pay |
| VS 價格史 | EA $2.99；2022-09-21 漲到 $4.99；1.0 於 2022-10-20 | 【媒體】（搜尋摘要） | https://godisageek.com/2022/09/vampire-survivors-is-getting-a-small-price-increase/ ｜ https://www.pcgamesn.com/vampire-survivors/price-increase-steam |
| VS 敵人與寶石 | wiki：約每分鐘一波；寶石超過 400 顆合併為紅寶石。「500 sprite 上限」仍不可靠；「300 停止生成」本輪未能再確認 | 【玩家 wiki】（搜尋摘要） | https://vampire-survivors.fandom.com/wiki/Debuff_resistance |
| VS 特效可讀性 | 玩家抱怨後期武器特效淹沒畫面；開發者後來加入特效可視度選項（帶來效能提升） | 【論壇/自述】（搜尋摘要） | https://steamcommunity.com/app/1794680/discussions/0/3787002282763280888 |
| Soulstone Survivors 後期 | 某 Bone Pillar 機制造成 FPS 下降，開發者承認；晚期 Infinite Portal 縮放為了效能被改，玩家說不好玩；有人引為「後期視覺雜訊過量」的例子 | 【論壇/自述】（搜尋摘要） | https://steamcommunity.com/app/2066020/discussions/1/809101253321824919/ ｜ https://forum.lastepoch.com/t/keeping-performance-in-check-with-projectile-rich-builds/77401 |
| Monsters are Coming! Rock & Road 節奏 | 路線上有 3 個「安全區」：可玩短暫的採集生存小遊戲、買建築或治療、或單純休息；定位為 roguelite＋bullet heaven＋塔防＋城市建造；評論稱「短時間很強、重複太多」；單局分鐘數查不到；價格約 $9（某評論標題） | 【媒體】（搜尋摘要） | https://www.thesixthaxis.com/2025/11/20/monsters-are-coming-rock-and-road-review/ ｜ https://www.neonlightsmedia.com/blog/monsters-are-coming-rock-and-road-review-tower-defense-roguelite ｜ https://opencritic.com/game/19705/- |
| Thronefall | 每張地圖分白天（建造）與夜晚（守波）；夜前會顯示各方向敵人種類與數量；失敗可從該天重開；**白天是否有計時器本輪查不到**（原記憶「不限時」未證實） | 【媒體】（搜尋摘要） | https://www.thesixthaxis.com/2023/08/03/thronefall-review/ ｜ https://pcgamer.com/this-smart-yet-simple-kingdom-survival-game-might-be-my-next-strategy-fix |
| Dome Keeper | 兩個截然不同的階段（挖礦、防守）；挖礦時限秒數查不到；Steam 討論稱波次難度隨已挖資源與帶入的裝置上升 | 【媒體】＋【論壇/自述】（搜尋摘要） | https://www.gamedeveloper.com/business/how-dome-keeper-focuses-on-systems-that-feed-into-one-another ｜ https://steamcommunity.com/app/1637320/discussions/0/5704402939715471022 |
| Chasing Carrots（HoT） | 德國 5 人工作室（非單人）；從 Unity 轉 Godot；最大影響來源是 Vampire Survivors，而讓他們想做這類遊戲的是 20 Minutes Till Dawn；目標是縮小範圍、提高發行頻率以降低財務風險 | 【媒體】（搜尋摘要，訪談轉述） | https://www.pieuvre.ca/?p=62650 ｜ https://www.w4games.com/blog/w4-games-news-1/interview-with-chasing-carrots-developer-of-halls-of-torment-120 ｜ https://godotengine.org/showcase/halls-of-torment/ |
| HoT 時數 | 第三方站互相矛盾：主線約 12 小時／全完成約 46 小時（Gamers Unchained）vs 主線約 23 小時（Gamescrobbler）；HLTB 原頁沒看到 | 【第三方估計】（互相矛盾） | https://www.gamersunchained.com/game/playstation/halls-of-torment ｜ https://www.gamescrobbler.com/games/halls-of-torment |
| 類型供給與成功率 | Steam Page Analyzer：2025 年發售 103 款 Bullet Heaven 標籤遊戲（2024：69），2026 年到 9/27 已 329 款（部分原因是 2026-05 標籤改版才出現此標籤）；進入 1,000 評論的比例 13.1%（Steam 平均的 3.1 倍）；某 Substack 估類型 2025 年營收約 $4 億、2026 上半年近 $5 億，集中在頂端 | 【第三方估計】（單一站，搜尋摘要） | https://www.steampageanalyzer.com/niches/bullet-heaven ｜ https://recognizingpatterns.substack.com/p/the-roguelite-cull-hasnt-happened |
| 價格對內容量 | 沒有系統性資料；零星：Lone Survivors $4.99；有玩家說 $5.99 的 VS-like 偏貴；DRG:S 評論「就這價格很值」；Steam 退款門檻為 2 小時遊玩（二手文章，需查官方） | 【論壇/自述】（零星） | https://www.dekudeals.com/items/lone-survivors ｜ https://itch.io/post/10703240 ｜ https://www.cheatcc.com/?p=211797 |
| Megabonk 升級選項數 | 本輪仍查不到；有「Refresh（重抽，次數有限）」與「Skip」；Luck Tome 提升後續升級品質；Toggler 可在開局前停用不想要的武器／Tome／道具以收窄池；每解鎖新物就加入池而稀釋好物 | 【媒體】（搜尋摘要） | https://progameguides.com/megabonk/megabonk-beginners-guide-how-to-farm-silver-unlock-extra-slots/ ｜ https://gurugamer.com/pc-console/megabonk-complete-weapon-and-tome-upgrades-guide-25658 |

---

## 10. 收尾（第二輪後修訂）

### 10a. 矛盾與不確定（新增，補充 §8a）

14. Megabonk 價格：$9.99／$5.49／$8–10 三說（§9.1）。
15. Megabonk 槽位解鎖任務數：武器第 4 槽 35 或 45、Tome 槽 35／55／60，應為版本差異。
16. DRG:S EA 日期：搜尋出 2024-02-14，與 §1.5 內「2024-06 Masteries 更新」相容；先前提示中的 2023 年說法不採用。
17. HoloCure 武器槽：6 vs 5（版本差異可能）。
18. HoT 裝備欄：7 vs 8；Agony 上限：IV vs V。
19. HoT EA 價格：$4.99；1.0 後「漲到 $6.66」與「仍 $4.99」兩說。
20. Galante「老虎機」：僅確認寶箱演出受影響，與 §2 原記憶（整體設計借鏡）不同。
21. VS 武器／被動槽：「共用 6」vs「各 6」仍未解決。
22. BALL x PIT 進化數：42 vs 8（前者指球進化，後者指被動進化，可能不矛盾）。

### 10b. 查不到的項目（更新）

- 第二輪（共約 40 次搜尋）後仍查不到：Megabonk 與 BALL x PIT 的單局分鐘數與每次升級選項數（BALL x PIT 的 3 已查到）；Soulstone、Death Must Die、The Spell Brigade 的槽位與單局長度；各遊戲的升級間隔秒數、每局升級數（除 Brotato 約 20 與 HoT 80–85）；VS 敵人 300 門檻的原頁；Thronefall／Dome Keeper 的時限秒數；GDC、學術論文、GMTK／Design Doc 類來源；系統性的失敗模式統計；HLTB 原頁；EA 到 1.0 的 Brotato 首發內容量；DRG:S EA 首發內容量；Megabonk 與 BALL x PIT 的成就與關卡數。
- 約 8 次搜尋額度未用（設定上限 48，實際使用約 40），因主要缺口需要的是可直接開頁的來源而非更多摘要。

### 10c. 對本專案的含意（第二輪補充，推論）

1. **原型單局約 14 分鐘落在證據範圍內**：Vital Shell 以 20 分鐘為單局，唯一常見抱怨正是 20 分鐘太長（Fix Gaming）；DRG:S 15–25 分；Brotato 戰鬥約 17.5 分。14 分鐘不是風險。【推論，依 §9.1、§9.5】
2. **槽位 4×4 或 6×6 皆有先例**：Megabonk 起始 2 武器槽、最多 4，並把額外槽位做成局外購買；BALL x PIT 球 4＋被動 4；HoloCure 6＋6；Brotato 6。原型「3 武器」遠少於所有樣本。【推論】
3. **最接近的混種對照是 Rock & Road**：它用路線上的 3 個安全區放置建造與採集小遊戲，而不是在戰鬥中穿插；評論的主要批評是重複，而不是中斷。這對「晝夜切換」是弱的正面訊號（評論無人抱怨建造打斷戰鬥），但沒有直接數據。【推論，證據薄弱】
4. **小團隊的成功案例都以「單一鮮明鉤子＋收斂內容量」勝出**：Vital Shell 單人、EA 未走；Megabonk 單人 1 年；HoT 5 人且刻意縮小範圍；DRG:S CCO 說創新要壓低。同時 Vital Shell 與 Soulstone 的主要負評都是內容量少。需要在「鉤子」與「內容量」之間取捨。【推論】
5. **供給暴增**：Bullet Heaven 標籤遊戲 2025 年 103 款、2026 年前 9 個月 329 款（含標籤改版因素）；只有約 13% 達 1,000 評論。【第三方估計】意味著單靠「又一款 survivors-like」風險高，混種才是賣點，但混種本身未驗證。
