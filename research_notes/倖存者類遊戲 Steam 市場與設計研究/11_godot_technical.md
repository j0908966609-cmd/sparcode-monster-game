# 11｜用 Godot 製作並上架倖存者類／彈幕天堂遊戲的技術教訓（研究筆記）

## 0. 決策摘要（給報告撰寫者）
（2026-12-08；第二輪補查：額外成功 21 次 WebSearch，累計 40 次；第 22–27 次嘗試被「共用額度用盡」拒絕，未重試。全部只看到搜尋摘要、未開原頁，故數字皆為「（搜尋摘要）」。）

### (a) 關鍵發現（編號；標籤；版本／日期；來源）
1. Godot 4.7 於 **2026-06-23** 發布，主打 HDR 輸出（2D／3D）；4.7.2 為現行維護版（2026-08-18）。【官方／媒體】https://godotengine.org/releases/4.7/ ；https://digitalproduction.com/2026/06/23/godot-4-7-turns-up-hdr/ ；https://godotengine.org/download/archive/4.7.2-stable/
2. Godot 4.8 已 feature freeze（dev 7）、進入 RC 2；摘要中**沒有**新的 2D 渲染或 GDScript 執行期效能功能，GDScript 只見「語法高亮效能」；2D 變動多在編輯器。【官方】https://godotengine.org/article/release-candidate-godot-4-8-rc-2/ ；https://godotengine.org/article/dev-snapshot-godot-4-8-dev-6/
3. **官方文件**（4.4 版 MultiMesh 教學）：MultiMesh 是單一 draw primitive、無逐 instance culling、用 `visible_instance_count` 預配上限；文件稱數千 instance 用 GDScript 即可、更大量建議 GDExtension；頁面標示「可能過時」。【官方】https://docs.godotengine.org/en/4.4/tutorials/performance/using_multimesh.html
4. **唯一找到的「陣列＋格網＋MultiMesh」數字**（Godot 4.3，作者自測、為推銷自家 add-on，只計 CPU 幀時間、不含繪製）：1,000 隻 3.2 ms（陣列）vs 6.9 ms（每怪一節點）；4,000 隻 12.5 ms vs 91.3 ms。無 10,000 隻數據。【開發者自述／推銷】https://forum.godotengine.org/t/thousands-of-2d-enemies-in-plain-gdscript-flat-arrays-a-counting-sort-grid-and-multimesh/146378
5. 另一付費模板 Survivors Kit 自稱 700 隻怪＋6 把滿級武器約 3 ms 遊戲邏輯／幀（純 GDScript、怪非節點；Web demo）。【開發者自述／推銷】https://forum.godotengine.org/t/survivors-kit-a-complete-survivors-like-template-for-godot-4-700-enemies-in-plain-gdscript-web-demo/146090
6. 物理是常見元兇：有開發者把遠離玩家的敵人 collision shape 關閉，獲約 10 倍差異；另一人由 CharacterBody2D 約 80 隻提升到約 400 隻（改直接查 physics server 的 area overlap）。【論壇】https://forum.godotengine.org/t/collision-pairs-optimizing-performance-of-bullet-hell-enemy-hell-games/35027 ；https://redlib.hackliberty.org/r/godot/comments/1ldkg5o/now_thats_a_horde_100000_enemies_in_godot
7. 渲染端：論壇測試稱 64×64 格時 Sprite2D 與 RenderingServer 結果相近（換 API 本身收益不大）；另一人把 healthbar 與角色共用 texture，draw call 由 20000 降到 16——**draw call／batch 數比 API 選擇重要**。【論壇】https://forum.godotengine.org/t/2d-rendering-performance/45719
8. 有社群 GDExtension／C++ 子彈外掛（PerfBullets 用 MultiMeshInstance2D 渲染＋C++ 邏輯；BlastBullets2D），皆自稱可上千子彈，無獨立驗證。【論壇／自述】https://godotengine.org/asset-library/asset/2053 ；https://awesome.ecosyste.ms/projects/github.com%2Fnikoladevelops%2Fgodot-blast-bullets-2d
9. GDScript／C#／C++ 倍數：**查無嚴謹基準**。官方文件稱多數情況語言選擇不顯著、GDExtension 為效能最佳選項；舊論壇估 C# 約 GDScript 的 ~4×（早期、非控制）；Jenova（非 GDExtension）廠商自測在 4.5 beta1 約 20×／14.5×；有人稱 godot-rust 每次引擎 API 呼叫 FFI 比 C# 慢約 8×（軼事）。【官方／論壇／廠商】https://docs.godotengine.org/en/4.5/getting_started/step_by_step/scripting_languages.html ；https://forum.godotengine.org/t/state-of-gdscript-vs-c-performance-in-godot-4-0/5875 ；https://jenova-framework.github.io/docs/pages/Misc/Benchmark ；https://forum.godotengine.org/t/performance-implications-of-using-native-code-instead-of-gdscript/120365
10. Renderer（官方 4.7 文件）：Compatibility「基底成本低、隨規模成本高」，Forward+ 基底成本最高、規模成本低；2D「Compatibility 通常夠用」。Steam Deck 實測比較**查不到**。【官方】https://docs.godotengine.org/en/4.7/tutorials/rendering/renderers.html
11. **Steam Deck Verified（Valve）**：全部功能須可用手把操作、字形須與目前輸入相符、需文字輸入時自動叫出螢幕鍵盤；文字最小 **9px**、建議 **12px**；效能門檻「預設設定下 1280×800 至少 30 FPS」（搜尋摘要）。【官方】https://partner.steamgames.com/doc/steamdeck/compat
12. **GodotSteam**：有 GDExtension 版（4.4+）可用官方模板匯出，與 module 版不相容；**Godot 4.7 需要 GodotSteam 4.20 以上**（因 4.7 把 `callable_method_pointer.h` 改名 `callable_mp.h`，舊版會編譯失敗；此條出自 Codeberg 分支的相容表，非官方 repo 頁）。【官方商店頁／第三方分支】https://store.godotengine.org/asset/godotsteam/godotsteam-gdextension/ ；https://codeberg.org/siliconspecter/godotsteam
13. Steam Auto-Cloud：以 Root Path＋檔名樣式設定、免寫程式；若為各 OS 分設 root，檔案會**依平台分隔、無法跨平台同步**；可用 Steam 使用者 ID 子目錄。Godot `user://` 預設在 editor data path 下 `app_userdata/[專案名]`，`use_custom_user_dir`＋`custom_user_dir_name` 可改到標準 app data 位置。【官方】https://partner.steamgames.com/doc/features/cloud ；https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html
14. 存檔安全：載入不可信 Resource 可執行嵌入腳本；GDQuest 稱 ConfigFile／`str2var` 等 Godot 原生文字序列化有相同疑慮，JSON 與二進位（不開 objects）較安全。無官方文件頁被找到。【媒體／教學】https://gdquest.com/library/save_game_godot4 ；https://www.gdquest.com/library/cheatsheet_save_systems/ ；https://github.com/derkork/godot-safe-resource-loader
15. **主機路線重大變動**：2026-12-04 W4 Games 把 **W4 Consoles 捐給 Godot Foundation**，Foundation 將於 **2027 年**起免費提供（須持有各主機廠商開發者授權）；先支援 PS5／Xbox Series，Switch 1／2 之後；先前 W4 年費 **US$800 起**；W4 續任推薦的企業服務夥伴。devkit 費用 Godot 文件稱保密。【官方／媒體】https://godotengine.org/article/godot-foundation-receives-donation-of-console-porting-technology-from-w4-games ；https://automaton-media.com/en/news/open-source-game-engine-godot-to-make-console-porting-tools-free-of-charge-eliminating-fees-of-at-least-800-per-year/ ；https://www.gamingonlinux.com/2026/12/w4-games-donated-console-porting-tech-to-the-godot-engine-foundation-so-its-now-free/
16. Windows 防毒誤判：論壇與 itch 貼文稱誤報常見、嵌入式 PCK 被回報較易觸發；程式碼簽章可緩解；多位開發者稱經 Steam 發行不受影響（軼事）。Godot 匯出 Windows 時可自動呼叫 signtool。【論壇】https://itch.io/blog/744096/code-signing-your-games-mainly-godot ；https://forum.godotengine.org/t/antivirus-detecting-my-game-as-malware/132446
17. 線上合作：SteamMultiplayerPeer **不支援 server relay**（客戶端互傳要經 host 轉）；MultiplayerSynchronizer 為單向（authority→其他）；客戶端生成的敵人只存在於自己那端，生成應經 host。無水平量級（敵人數／頻寬）的來源。【論壇】https://forum.godotengine.org/t/deciding-on-multiplayer-architecture-for-steam/140817 ；https://m4riols.github.io/article6.html
18. 測試／CI：gdUnit4 有官方 GitHub Action 與 CI FAQ，但其 runner 預設**拒絕 headless**（模擬輸入在 headless 下無效）；GUT 以 `--headless -s addons/gut/gut_cmdln.gd -gexit` 執行並可輸出 JUnit XML；CI 需先 `godot --headless --path . --import`，可快取 `.godot/`。【官方 repo／第三方指南】https://github.com/MikeSchulze/gdUnit4-action ；https://mikeschulze.github.io/gdUnit4/faq/ci ；https://github.com/bitwes/Gut/issues/491
19. CJK 字型：Godot 4.6.2 使用者回報 Noto Sans 不含日文字形時需另設 fallback 字型並開 MSDF；另有 fallback 設了仍亂碼的案例。CJK atlas 記憶體、Noto CJK 授權／檔案大小本輪**查不到**（仍為記憶）。【論壇】https://forum.godotengine.org/t/font-issue-need-to-recreate-system-fallback-in-particular-japanese/139297 ；https://forum.godotengine.org/t/internationalization-and-fonts/92107
20. HoT：GodotFest 2025 演講內容仍無法取得；「C++＋執行緒」說法仍只有第 3 節的單一摘要來源。Vital Shell 是否 Godot：**查不到**。Brotato 的 Gervraud 對效能／敵人上限的原話：**查不到**。
21. W4 訪談（Automaton）提到 Godot 開發者最大且最一致的技術挑戰是把效能做到流暢——泛論、非本類型專屬。【媒體】https://automaton-media.com/en/interviews/godot-engines-key-figures-answer-a-developers-questions-about-everything-from-console-porting-and-user-support-to-ai-and-the-engines-future/

### (b) 效能技術表
| 技術 | 何時用 | 證據／基準 | 來源 |
|---|---|---|---|
| 每怪一節點（Sprite＋Body＋Area） | 同屏 ≤ 數百、要用編輯器工作流 | 4.3 自測：1,000 隻 6.9 ms、4,000 隻 91.3 ms（僅 CPU、自測） | #4 forum 146378 |
| 資料陣列＋計數排序格網（自寫） | 千隻級、無牆碰撞或自行處理 | 4,000 隻 12.5 ms（4.3，自測）；700 隻＋6 武器 ≈3 ms | forum 146378 / 146090 |
| MultiMeshInstance2D（每敵種一個，custom data 帶 frame／閃白） | 千隻以上的繪製 | 官方文件僅質性描述；無獨立 fps 基準 | 官方 4.4 doc；forum 146378 |
| `_draw()` 立即模式 | 原型、數百～低千隻 | 無數據；論壇稱 draw call 數主導（20000→16） | forum 45719；【推論】 |
| 關閉遠處碰撞／改查 physics server | 仍需物理碰撞時 | 約 10×；80→400 隻（軼事） | forum 35027；reddit thread |
| Pooling | 節點制、Android 低階 | 低階 Android：與玩家重疊的敵人占 54% 成本，>120 隻 48→32 fps（第 5 節） | dev.to 文（第 5 節） |
| WorkerThreadPool／GDExtension／C# | GDScript 迴圈已量測不夠 | 無可信倍數（見 #9） | 見 #9；【推論】實驗 E4/E5 |
| Compatibility vs Forward+ | 2D 預設 Compatibility，量測後再定 | 官方定性；無 Deck 實測 | 官方 4.7 doc |

### (c) 已上架／知名 Godot 群怪遊戲
| 遊戲 | Godot 版本 | 敵人處理 | 已知天花板 | 移植 |
|---|---|---|---|---|
| Brotato | 3.5→3.5.3（模組指南）；另摘要提 3.6.1 | 【推論】節點制；社群需另寫 spatial grid／material pooling 模組 | 官方上限查不到；Switch OLED 有「效能差」軼事 | Seaven Studio（主機）、Erabit（手機） |
| Halls of Torment | 4.0（EA）→4.2→4.3（1.0） | 仍有節點（條件式關 `_process`）；熱點下放 C++＋執行緒（單一摘要） | 1.0 公告承認後期仍會 lag | W4 Consoles（PS5／Xbox，2025-10-28）；Erabit（手機）；EA 即有原生 Linux |
| Vital Shell、Cozy Space Survivors 等 | 查不到 | 查不到 | 查不到 | 查不到 |
詳見第 2、3 節。

### (d) 本專案技術風險與實驗（【推論】）
風險優先序：R1 未定義同屏規模（先做 E1–E3）；R2 Dictionary 實體＋O(n²)（SoA＋格網）；R3 單檔阻礙兩人＋agent 並行；R4 光照 shader 64 盞上限與 Deck 成本；R5 CJK 字型／字級（Deck 9／12 px 規則）；R6 僅鍵盤（Deck 要全手把）；R7 可變 delta＋全域 RNG；R8 GodotSteam 與 Godot 版本綁定（4.7 需 GodotSteam ≥4.20）；R9 Auto-Cloud 跨平台 root 設定；R10 存檔無版本欄位；R11 防毒誤判（簽章＋Steam 發行）；R12 GDExtension 增加建置鏈。
實驗：E1 `_draw()` vs E2 MultiMesh（1k/2k/5k/10k，Compatibility vs Forward+，Deck 1280×800）；E3 模擬 Dictionary vs SoA＋格網；E4 WorkerThreadPool；E5 GDExtension／C# 只在 E3/E4 不達標時；E6 光照；E7 傷害數字；E8 CJK；E9 匯出／防毒／Deck／Auto-Cloud；E10 最壞情況。細節見第 13 節。

### (e) 仍未查證的 5 件事
1. HoT 的 C++ 是 module 還是 GDExtension、實際同屏敵人數（演講錄影無法取得）。
2. 任何獨立的 10k 級 MultiMesh／`_draw()` fps 基準，以及 GDScript／C#／GDExtension 倍數。
3. Steam Deck 上 Compatibility vs Forward+ 的 2D 實測，與 Deck 上原生 Linux vs Proton。
4. Godot 4.4–4.7 各版 2D batching／shader baker／在地化變更的官方原文（第 1 節記憶表）。
5. CJK 字型記憶體與 Noto／Source Han 授權、大小；Godot 4 群怪遊戲的線上合作實例。

- 撰寫日：2026-12-08。對象：兩人兼職團隊＋ AI coding agent，Godot 4.7.2、GDScript 原型（單一 `main.gd` 約 1,185 行，實體為 Array of Dictionary、`step()` 更新、`_draw()` 立即模式繪製、全螢幕光照 shader、`test.gd` headless 測試）。
- 平台範圍：Steam（Windows 優先；Steam Deck／Linux 希望支援；主機與手機暫不做）。

## 0b. 重要聲明：本筆記的證據品質（請報告撰寫者先讀）

0. **第二輪更新（2026-12-08）**：補查 21 次成功搜尋（累計 40 次），之後額度再度被共用上限拒絕（第 22–27 次嘗試皆未執行）。第 5–11 節下方新增「【第二輪補查】」小節，內含有來源的新資料；原有【記憶，未查證】表格**保留未動**，其中與新來源矛盾處已在「矛盾與不確定」記錄。
1. **（第一輪）搜尋額度中途用盡。** 第一輪只成功執行了 19 次 WebSearch，之後工具回報「this turn's web search budget is used up（200 次／turn，所有 agent 共用）」。WebFetch 試了 1 次（media.ccc.de）即被網路政策擋下，依規定不再嘗試。
2. 因此：**第 1–3 節有第一輪搜尋來源；第 4–12 節在第二輪之後仍有大部分內容來自模型訓練記憶**，一律標 **【記憶，未查證】** 並附「信心：高／中／低」與「建議查證處」連結（這些連結**沒有開啟過**，只是指路，不可當成已驗證來源引用）。
3. 有來源的條目也**全部只看到搜尋摘要、沒開過原頁**；數字一律加註「（搜尋摘要）」。
4. 標籤：【官方】【開發者自述】【第三方基準測試】【媒體】【論壇】【推論】【記憶，未查證】。
5. 若要把第 4–12 節寫進正式報告當事實，需要再補一輪搜尋（見文末「查不到的項目」與「優先查證清單」）。
6. **與同批筆記的交叉參照**（給報告撰寫者）：本筆記補上了筆記 01、02 標為「查不到」的幾項——Brotato 的 Godot 版本（3.5→3.5.3，第 2 節）、Erabit 取得 Brotato 手機獨家權（第 2 節）、HoT 的 Godot 版本沿革（4.0→4.2→4.3，第 3 節）、HoT 主機版使用 W4 Consoles（第 3 節）、HoT 把熱點搬到 C++ 與執行緒（第 3 節，單一摘要來源）。反過來，筆記 02 有本筆記沒查到的兩點：HoT 在 EA 上市時即提供原生 Linux 版且 Steam Deck 可玩（https://gamingonlinux.com/2023/06/halls-of-torment-hits-over-70k-sales-in-the-first-week ）、團隊先在 game jam 試過 Godot（https://t3n.de/news/?p=1606674 ）。

---

## 1. Godot 目前狀態（2026-12）

### 重點
Godot 4.7.2 確實存在，且是截至 2026-12-08 的**最新穩定版**（2026-08-18 發布）；4.8 已到 RC 2（2026-12 初），穩定版尚未發布。團隊原型用的版本就是現行穩定版，無需立即升級。

### 已確認事實（搜尋摘要）
| 項目 | 內容 | 標籤 | 來源 |
|---|---|---|---|
| 最新穩定版 | Godot **4.7.2**，官方下載頁列為 4.7 的維護版，發布日 **2026-08-18**（搜尋摘要） | 【官方】 | https://godotengine.org/download/archive/4.7.2-stable/ |
| 4.7.2 內容 | 57 個修正、39 位貢獻者（搜尋摘要）；與 4.7.1 無已知不相容；修正含「防止多個 main thread」「**Windows 高輪詢率滑鼠的輸入效能**」「mbedTLS entropy」、AccessKit 更新到 0.22.3、PCSS 陰影修正；另涵蓋 rendering／Wayland／multiplayer／input | 【官方】【媒體】 | https://godotengine.itch.io/godot/devlog/1633092/maintenance-release-godot-472 ；https://linuxiac.com/godot-4-7-2-open-source-game-engine-released-with-57-bug-fixes/ ；https://linuxdork.com/news/godot-4-7-2-released/ |
| 4.7.2 RC | 4.7.2 RC 1 修正 43 個 regression／bug、37 位貢獻者（搜尋摘要） | 【媒體】 | https://daily.dev/posts/release-candidate-godot-4-7-2-rc-1-godot-engine-q7l6iufm9 |
| 4.8 狀態 | **4.8 RC 1：2026-11-27**；**4.8 RC 2：2026-12 初**；RC 階段功能凍結、以修 regression 為主；官方未公布 4.8-stable 日期（第三方部落格轉述），另一媒體稱官方政策目標是 2026 Q4（搜尋摘要） | 【官方】【媒體】 | https://godotengine.org/article/release-candidate-godot-4-8-rc-1/ ；https://godotengine.org/article/release-candidate-godot-4-8-rc-2/ ；https://godotlearning.com/blog/godot-4-8-whats-new ；https://www.linuxcompatible.org/story/godot-48-beta-3-released-stable-build-nearing-by-late-2026/ |
| 4.8 與 2D 相關 | 搜尋摘要中沒有看到 4.8 有新的 2D **渲染**功能；2D 相關主要是編輯器：runtime CanvasItem 操作工具（beta 5）、CollisionShape2D 編輯器觸控輸入、CanvasItem gizmo 修正；beta 3 的 mip-level texture streaming 看起來偏 3D | 【媒體】 | https://www.linuxcompatible.org/story/godot-48-beta-5-releases-as-likely-final-beta-before-stable ；https://gamedev.net/news/7509-release-candidate-godot-48-rc-2/ |
| 4.7 | 第三方文章標題為「Godot 4.7: Stable Release Date, HDR & Key Features」——只看到標題，內容未取得 | 【媒體】 | https://ziva.sh/blogs/godot-4-7 |
| 4.6 | 官方有 4.6-stable 下載存檔頁（日期未在摘要中） | 【官方】 | https://godotengine.org/download/archive/4.6-stable/ |

### 【記憶，未查證】4.3–4.6 與本專案相關的變更（建議查證處：https://godotengine.org/releases/ 各版 release page）
| 版本（記憶中的發布日） | 與 2D 群怪遊戲相關的重點 | 信心 |
|---|---|---|
| 4.3（2024-08） | 2D physics interpolation；TileMapLayer 取代 TileMap；Parallax2D；RenderingDevice 的 Acyclic Command Graph（渲染效能） | 高 |
| 4.4（2025-03） | **Forward+／Mobile（RD renderer）加入 2D batching**（Compatibility 自 4.0 就有）；ubershader／pipeline 預編譯以減少 shader 卡頓（主要針對 3D）；Jolt 成為內建可選 3D 物理；typed Dictionary；`.uid` 檔（需進版控）；編輯器內嵌遊戲視窗；canvas_item shader 的 per-instance uniform（此項信心中） | 高（最後一項中） |
| 4.5（2025-09） | **Shader Baker**（匯出時預編譯 shader，改善 D3D12／Metal 首次載入）；AccessKit 螢幕閱讀器支援（實驗性）；release build 可取得 GDScript backtrace；GDScript abstract class、variadic；TileMapLayer 碰撞 chunk 合併；2D 導航伺服器獨立；編輯器即時切換語言 | 中–高 |
| 4.6（2026-01） | Jolt 成為新專案預設 3D 物理（與 2D 無關）；Windows 新專案預設 D3D12（影響 Forward+／Mobile）；新編輯器主題；delta patch PCK；LibGodot | 中 |
| 4.7（2026 年中，日期查不到） | 只從搜尋結果標題得知有 HDR 輸出；其他查不到 | 低 |

### 推論
- 【推論】4.7.2 是穩定版且已是該線第 2 個維護版；4.8 穩定版很可能在 2026-12 至 2027 年初發布。對 2027 年上市的專案，合理策略是「開發期跟到 4.8.x 的第 1–2 個維護版，上市前 2–3 個月鎖版」。
- 【推論】4.7.2 修的「高輪詢率滑鼠輸入效能」正是動作遊戲常見的卡頓來源，支持「不要停在 x.y.0，要跟維護版」。

### 【第二輪補查】
- 4.7 發布日 **2026-06-23**，主打 HDR 輸出（2D 與 3D；Windows、macOS、iOS、visionOS、Linux 僅 Wayland）、AreaLight3D、Asset Store 改版（搜尋摘要）；2D 渲染效能面沒有看到新項目。【官方／媒體】https://godotengine.org/releases/4.7/ ；https://digitalproduction.com/2026/06/23/godot-4-7-turns-up-hdr/ ；https://phoronix.com/news/godot-4.7-released ；https://alternativeto.net/news/2026/6/godot-4-7-adds-arealight3d-asset-store-overhaul-gabe-support-and-hdr-output/
- 4.8：dev 7 起 feature freeze；摘要列出的項目為 2D 編輯器 Information／Frame Time 面板（GH-122848）、CollisionShape2D 觸控（GH-125993）、RigidBody2D/3D 位置速度 helper、GDScript 語法高亮效能（GH-123320）、Windows 輸入效能修正；**沒有**看到 2D 執行期渲染或 GDScript VM 效能的新功能；完整亮點在 beta 1 文章（未取得）。【官方】https://godotengine.org/article/dev-snapshot-godot-4-8-dev-6/ ；https://godotengine.org/article/release-candidate-godot-4-8-rc-2/
- 第 1 節記憶表中 4.4–4.6 的 2D batching／shader baker 等：本輪未能補查（額度用盡），仍為記憶。

### 缺口
- 與 2D 群怪相關的 open issue、4.8 完整功能清單：查不到。

---

## 2. Brotato（Blobfish／Thomas Gervraud；Godot 3.x）

### 重點
Brotato 是 **Godot 3.5（後續 3.5.3，另有摘要提到更新至 3.6.1）＋ GDScript** 的遊戲，官方在 v0.8 加入模組與 Steam Workshop（用 GodotModding ModLoader 的客製 fork）；主機版由 **Seaven Studio** 移植發行、手機版獨家授權 **Erabit Studios**；本地合作是 2024-10 的免費更新；後續開發交給 Evil Empire。**它如何實作敵人／子彈（節點？pooling？）以及 Gervraud 對 Godot 優缺點的原話，本次查不到一手來源。**

### 已確認事實（搜尋摘要）
| 主題 | 內容 | 標籤 | 來源 |
|---|---|---|---|
| 引擎版本 | Steam 上的 Modding Guide：Brotato 以 **Godot 3.5** 製作，後來改用 **3.5.3**；查文件要用 3.x 文件 | 【論壇】（社群模組指南） | https://steamcommunity.com/sharedfiles/filedetails/?id=2931079751 |
| 引擎版本（後續） | 搜尋摘要稱某則 patch note 記載「更新到 Godot 3.6.1」；摘要未明確指出是哪一則公告（候選：Steam 新聞／linuxgamenews 轉載） | 【官方】（待核對原文） | https://store.steampowered.com/news/app/1942280/view/506214931042926789 ；https://linuxgamenews.com/post/796147254519037952/brotato-development-update-and-future-prospects |
| Steam 整合 | 原版 Godot 開啟反編譯專案會因缺 Steam 而報錯；社群作法是用 **GodotSteam 編譯版的 Godot 3.5**。【推論】這代表 Brotato 走的是「GodotSteam 預編譯引擎（module 版）」路線 | 【論壇】＋【推論】 | https://steamcommunity.com/sharedfiles/filedetails/?id=2931079751 |
| 模組／Workshop | **v0.8 正式加入 modding 與 Workshop 支援**；模組載入器為 GodotModding 的 GDScript Mod Loader，Brotato 使用自 v4.1 分支出的客製 fork（repo 已封存，註明不要從 upstream 更新）；反編譯工具建議 GDRETools；有使用者回報訂閱的 Workshop 模組不出現在遊戲內選單 | 【論壇】 | https://steamcommunity.com/sharedfiles/filedetails/?id=2931079751 ；https://github.com/BrotatoMods/godot-mod-loader-brotato ；https://github.com/GodotModding/godot-mod-loader ；https://thunderstore.io/c/brotato/p/GodotModding/GodotModLoader/ |
| 社群效能模組 | 有社群「FPS optimizer」模組（已上 Workshop）：以 Godot 3.5.3 script extension 改寫 entities／projectiles／floating text／particles／HUD／turrets，並加入 **spatial grid** 與 **material pooling** | 【論壇】 | https://github.com/vlados7474/brotato-fps-optimizer |
| 主機移植 | Seaven Studio 公告 Switch 版，稱 Brotato 是他們「**第一款 Godot 引擎遊戲**」；PS4／PS5／Xbox One／Series 版 **2024-01-30** 推出，PlayStation Store 列 Seaven Studio 為發行商 | 【官方】（移植商）【媒體】 | https://www.seaven-studio.com/announcing-brotato-on-nintendo-switch/ ；https://nichegamer.com/brotato-getting-xbox-and-playstation-ports/ ；https://store.playstation.com/en-us/concept/10007282 |
| 手機移植 | Blobfish 於 2022-12 表示已把 Brotato 手機移植與發行的**獨家權利**簽給 Erabit Studios | 【媒體】（維基轉述開發者聲明） | https://en.wikipedia.org/wiki/Brotato |
| Switch 效能 | 有 Steam 使用者稱 Switch OLED 上效能很差「幾乎不能玩」——單一軼事（摘要未指明是哪一串） | 【論壇】 | https://steamcommunity.com/app/1942280/discussions/0/3762231030860380061 ；https://steamcommunity.com/app/1942280/discussions/0/601895662819302871 |
| 本地合作 | PC：**2024-10-25**「Local Co-Op Update」與 DLC《Abyssal Terrors》同時推出（免費更新）。Switch：2025-11-06 推出同更新（1.1.11.3），**最多 2 人**；Switch 2 版 2025-11-20，**4 人**本地合作（搜尋摘要） | 【官方】 | https://en.wikipedia.org/wiki/Brotato ；https://x.com/Studio_Evil/status/1986480231863988537 ；https://x.com/Studio_Evil/status/1991174637158318181 |
| 後續開發 | Evil Empire 接手 Brotato 後續開發，Blobfish 監督 | 【官方】 | https://store.steampowered.com/news/app/1942280/view/506214931042926789 |
| 合作模式仍在維護 | 1.2.0.5-beta-3 patch note 提到修正 co-op 當機 | 【官方】 | https://store.steampowered.com/news/app/1942280/view/719048701512781027 |
| 背景 | Gervraud 先前用 GameMaker 做過商業遊戲，再轉 Godot；他有一篇「Why I switched from GameMaker to Godot」，但內文在付費牆後，理由未取得 | 【開發者自述】（內容未取得） | https://www.blobfish.dev/gamemaker-to-godot/ |
| 銷量 | EA 2022-09-27、1.0 2023-06-23；EA 期間 >100 萬套；另有來源稱 2025 年累計 >1,000 萬套（搜尋摘要；來源品質低） | 【媒體】 | https://indiemakerlist.com/p/thomas-gervraud/ ；https://worldgamecommunity.com/en/news/brotato-blobfish-solo-developer-france/ |
| Godot showcase | 官方 showcase 有 Brotato 頁，但摘要只有遊戲描述，沒有開發者訪談內容 | 【官方】 | https://godotengine.org/showcase/brotato/ |

### 【記憶，未查證】
- （信心中）PC 版本地合作最多 4 人；Brotato **沒有**原生線上合作，線上遊玩靠 Steam Remote Play Together。
- （信心中–低）反編譯專案的結構：敵人是場景（`Enemy` → `Unit` → `Entity`，物理體節點），以 Area2D 的 Hitbox／Hurtbox 判定；子彈也是場景節點；單例服務（RunData、ItemService 等）。
- （信心低，數字務必自行查證）場上敵人數有程式上限，量級是「約一百隻上下」而非上千；小競技場＋短波次（20–90 秒）＋波次間商店，使節點制作法足夠。
- （信心低）官方 Godot showcase 訪談中，Gervraud 提到從 GameMaker 轉 Godot 的理由包含 UI（Control 節點）與場景／節點系統、開源免費。原文未能取得，**不可引用為事實**。

### 推論
- 【推論】既然社群要另外寫 spatial grid、material pooling 的效能模組，表示原版在後期大量實體時仍有可感的掉幀，而且原版很可能沒有自訂空間分割（依賴引擎物理）。
- 【推論】Brotato 的成功顯示：**「每個敵人一個節點＋ GDScript」在同屏百位數敵人的設計下可以商業化**；它不是「上千敵人」的技術範例。
- 【推論】Brotato 的移植模式（PC 自己做、主機交給移植發行商、手機授權出去）是兩人團隊最省力的路線。

### 缺口
- 敵人／子彈實作細節、是否 pooling、官方敵人上限：查不到一手來源。
- Gervraud 對 Godot 優缺點的原話（showcase 訪談、Reddit、演講）：查不到。
- Seaven Studio 移植 Godot 3 的技術細節與費用／分潤：查不到。
- Evil Empire 是否把遊戲升到 Godot 4：查不到（只看到 3.6.1）。

---

## 3. Halls of Torment（Chasing Carrots）

### 重點
搜尋到的證據顯示 HoT **從 EA 上市時就是 Godot 4.0**（不是 3.5），之後升到 4.2（2023-12）、1.0 時為 4.3；團隊在「上千 sprite」時撞到效能牆，**把最吃運算的部分移到 C++ 並把部分程式放到獨立執行緒**；美術是 Blender 3D 模型經腳本預先算圖成 2D sprite；主機版（PS5／Xbox Series，2025-10-28）使用 **W4 Consoles**；手機版由 **Erabit Studios** 移植。

### 已確認事實（搜尋摘要）
| 主題 | 內容 | 標籤 | 來源 |
|---|---|---|---|
| EA 時的引擎 | Godot 官方 4.1 beta 1 文章提到 HoT「由 Chasing Carrots 用 **Godot 4.0** 開發，剛在 Steam EA 上市」 | 【官方】 | https://godotengine.org/article/dev-snapshot-godot-4-1-beta-1/ |
| 引擎升級 | 2023-12 更新：**4.1.4 → 4.2**，同時調整載入與記憶體 | 【官方】（patch note，經 SteamDB） | https://steamdb.info/patchnotes/12959908/ |
| 1.0 引擎 | 1.0 公告：「現在執行於 **Godot 4.3**，含所有可用的錯誤修正」，帶來穩定性與效能改善；同公告承認**後期或同時發生很多事時仍會 lag** | 【官方】 | https://store.steampowered.com/news/app/2218750/view/4684395873633446382 |
| 社群佐證 | 作弊表論壇貼文：遊戲從 Godot 4.0 開始、途中升級，稱其為「Godot 4.2 遊戲」 | 【論壇】 | https://opencheattables.com/viewtopic.php?t=2057&start=20 |
| 效能牆與解法 | FullCleared 訪談：隨遊戲成長，地圖上要生成並移動**上千個 sprite**，撞到效能牆，早期一度慢到不能玩；團隊**把最吃計算的部分搬到 C++，並讓部分程式在獨立執行緒執行**，並稱開源引擎讓這件事可行（搜尋摘要；第二次查詢的摘要未再出現這段，屬單一摘要來源） | 【開發者自述】 | https://fullcleared.com/features/inside-halls-of-torment-an-interview-with-chasing-carrots/ |
| 條件式 processing | 引述 GodotFest 演講的部落格：因為場上敵人太多，敵人的 `_process` 不能一直跑，所以**依條件關閉** | 【論壇】（第三方部落格轉述演講） | https://rp.wtf/articles/conditional-processing-in-godot/ |
| 技術演講 | GodotFest 2025（2025-11-11，50 分鐘）Paul Lawitzki「A Peek Under the Hood: Technical Learnings from Halls of Torment」：專案結構、程式模式、效能 profiling、模組化實體的物件間溝通、**自行編譯 Godot 編輯器的好處**；有錄影 | 【開發者自述】 | https://media.ccc.de/v/godotfest2025-a-peek-under-the-hood-technical-learnings-from-halls-of-torment ；https://godotfest.com/speakers/paul-lawitzki/ |
| 美術管線 | 開發者在 Steam 討論區回覆：遊戲「100% 2D」，3D 資產在 **Blender** 製作、用腳本算圖輸出成 sprite；團隊成員在 Polycount 表示製作初期從 3ds Max 換到 Blender；風格定位為 90 年代中期預算圖 sprite | 【開發者自述】 | https://steamcommunity.com/app/2218750/discussions/0/3803901984159893279 ；https://polycount.com/discussion/236079/halls-of-torment-3d-2d-environment-art |
| 選引擎 | 前作 Good Company 用 Unity；HoT 是他們第一款商業 Godot 遊戲；W4 訪談（Dominik Schneider、Paul Lawitzki）稱 Godot 的基本概念、輸入、scene tree 很好用 | 【開發者自述】【媒體】 | https://www.w4games.com/blog/w4-games-news-1/interview-with-chasing-carrots-developer-of-halls-of-torment-120 ；https://en.wikipedia.org/wiki/Halls_of_Torment |
| 主機版 | PS5／Xbox Series **2025-10-28**；W4 Games 的 Bluesky 稱以「1-click W4 Consoles Godot solution」帶上主機；W4 的 Consoles beta program 公告提到 Chasing Carrots 將把 HoT 帶上主機 | 【官方】（W4）【媒體】 | https://bsky.app/profile/w4games.com ；https://www.w4games.com/blog/w4-games-news-2/w4-consoles-gears-up-for-launch-with-w4-consoles-beta-program-25 ；https://en.wikipedia.org/wiki/Halls_of_Torment |
| 手機版 | Android／iOS 由 **Erabit Studios** 開發移植，2024-10-10 | 【媒體】 | https://en.wikipedia.org/wiki/Halls_of_Torment |
| 原生 Linux | EA 上市時即有原生 Linux 版、Steam Deck 可玩（引自同批筆記 02 的搜尋摘要，本筆記未另行查證） | 【媒體】 | https://gamingonlinux.com/2023/06/halls-of-torment-hits-over-70k-sales-in-the-first-week |
| 時程與銷量 | EA 2023-05-24；1.0 2024-09-24；2024-10 達 100 萬套（搜尋摘要） | 【媒體】 | https://en.wikipedia.org/wiki/Halls_of_Torment ；https://www.gamingonlinux.com/2024/10/halls-of-torment-hits-1-million-sales-more-free-updates-planned/ |
| Steam Deck | 一位評論者稱在 Steam Deck 上運作完美（軼事，非基準測試；搜尋摘要未指明出自哪一篇，候選為 GamingOnLinux 的報導） | 【媒體】 | https://www.gamingonlinux.com/2024/10/halls-of-torment-hits-1-million-sales-more-free-updates-planned/ |

### 推論
- 【推論】「依條件關閉敵人 `_process`」這個說法意味著 HoT 的敵人**仍是節點**（帶腳本），並非純資料導向；它的路線是「節點制＋把熱點（移動／碰撞等）下放 C++＋執行緒」。
- 【推論】演講特別談「自行編譯編輯器的好處」，加上訪談說「搬到 C++」，C++ 部分較可能是**引擎 module／自訂引擎 build**，但是否為 GDExtension 查不到，兩者都有可能。
- 【推論】即使有 C++ 與多執行緒，1.0 仍自承後期會 lag → 「上千敵人」在 Godot 不是白送的，預算必須從設計面（敵人上限、合併弱怪、清屏節奏）一起控。
- 【推論】預算圖 3D→2D sprite 能大量產出多方向動畫，但 sprite sheet 的貼圖記憶體會很大；對兩人團隊是「美術產能」選項，不是效能選項。

### 缺口
- 「先用 Godot 3.5 再移到 4」這個線索：**查無證據**；找到的官方資料指向 EA 時已是 4.0。原型期是否用過 3.x 查不到。
- C++ 是 GDExtension 還是 engine module、哪些系統被移過去、實際同屏敵人數、Steam Deck 幀率數字：查不到（演講錄影無法開啟）。
- Switch 版：某攻略站標題寫「Xbox, PS5 and Switch」，但維基平台列表沒有 Switch → 未確認。

---

## 4. 其他成功的 Godot 商業遊戲（2023–2026）

### 重點
本節**幾乎沒有搜尋到資料**（額度用盡）。搜尋摘要只確認「有彙整清單存在」。以下為記憶，僅供報告撰寫者當查證線索。

### 已確認（搜尋摘要）
- 有第三方彙整「Games Made with Godot (2026)」含 Steam 數據（內容未取得）【媒體】 https://godotawesome.com/games-made-with-godot/
- Godot 官方 showcase 列表【官方】 https://godotengine.org/showcase/
- 一款 Brotato-like《Noobs Are Coming》（overboy）出現在搜尋結果中（itch 頁），引擎未確認【論壇】 https://overboy.itch.io/noobs-are-coming-demo/comments?after=65

### 【記憶，未查證】
| 遊戲 | 記憶中的引擎／備註 | 信心 |
|---|---|---|
| Dome Keeper（Bippinbits） | Godot 3.x；發行 Raw Fury | 中 |
| Cassette Beasts（Bytten Studio） | Godot 3.x；主機版與 Pineapple Works 合作 | 中 |
| Buckshot Roulette（Mike Klubnika） | Godot 4；後來加入線上多人 | 中 |
| Backpack Battles（PlayWithFurcifer） | Godot | 中 |
| Slay the Spire 2（Mega Crit） | Godot 4＋C#；2026 年進入 EA | 中 |
| Windowkill（torcado） | Godot 4 | 中 |
| PVKK（Bippinbits） | Godot 4（3D） | 中 |
| Webfishing | Godot 3.x＋GodotSteam 的 Steam P2P 連線 | 中–低 |
| Until Then | Godot | 低 |
| Unrailed 2 | 查不到（原始線索未證實） | — |

### 【第二輪補查】
- 「Vital Shell 是否 Godot」：搜尋無任何相關結果，**查不到**；Cozy Space Survivors 未搜到。
- 論壇上出現的 Godot 4 群怪作品（均為論壇／itch 貼文，非已上架 Steam 的驗證）：《Survivors Kit》模板（700 隻，非節點）、《Garlictos》（Android、Godot 4、單人）、《WOMBO》（deckbuilding horde survivor，論壇串）、「800-unit swarm engine on Intel HD 520」（論壇串，只見標題）。【論壇】https://forum.godotengine.org/t/garlictos-a-wave-survival-roguelike-for-android-made-solo-in-godot-4/144003 ；https://forum.godotengine.org/t/wombo-a-deckbuilding-horde-survivor-with-roguelike-elements/115623 ；https://forum.godotengine.org/t/800-unit-autonomous-swarm-engine-in-godot-4-on-a-10-year-old-laptop-intel-hd-520/146287
- 一位開發者稱 Godot「畫不動、更新不動」大量獨立節點，因此繞過物理引擎、把實體存成向量陣列手動更新並批次繪製（與本原型同路線）。【論壇】https://forum.godotengine.org/t/technical-discussion-tips-on-designing-a-bullet-hell/127972 ；另有 devlog 稱每顆子彈節點有大額開銷：https://worldeater-dev.itch.io/bittersweet-birthday/devlog/210789/howto-drawing-a-metric-ton-of-bullets-in-godot

### 缺口
- 「已上架 Steam 的 Godot 4 彈幕天堂遊戲及其同屏敵人數」：仍**查不到**；除 HoT 外沒有找到有開發者數字的已上架案例。

---

## 5. Godot 4 在 1,000–10,000+ 移動實體下的效能技術

### 重點
本節只有 3 筆搜尋來源（論壇／自述），其餘是記憶。記憶中官方文件的一貫立場是：**上千個需要持續處理的實體 → 直接用 Server API（RenderingServer／PhysicsServer2D）或 MultiMesh，而不是每個實體一個節點**。本專案原型的「資料陣列＋`_draw()`」其實與官方 demo「Bullet Shower」同一路線，方向正確，瓶頸會在 GDScript 逐實體迴圈與逐次 draw 呼叫。

### 已確認（搜尋摘要）
| 主題 | 內容 | 標籤 | 來源 |
|---|---|---|---|
| 碰撞對（collision pairs） | Godot 論壇文章主張敵人很多時常見元兇是**碰撞對數量**而非 instancing；作法是把本體形狀、hurt box、attack box 各放獨立 physics layer，避免不必要的互相檢測 | 【論壇】 | https://forum.godotengine.org/t/collision-pairs-optimizing-performance-of-bullet-hell-enemy-hell-games/35027 |
| 低階 Android 實測 | 一位開發者自述（Godot 4，確切版本與日期未在摘要中；硬體為「便宜 Android 手機」，型號未在摘要中）：與玩家重疊的敵人占全部敵人成本的 **54%**；超過約 **120 隻敵人**後從 48 fps 掉到 32 fps（搜尋摘要）；pooling 後的敵人在部分 Android 驅動因 **shader instance uniform 數量限制**而渲染錯誤，改為共用 material＋短暫替換閃白 material；教訓是「遊戲中會生成的東西全部都要 pool」 | 【開發者自述】／【第三方基準測試】（自測） | https://dev.to/orlalalala_0d2542b48051ed/shipping-a-godot-4-game-to-cheap-android-phones-what-actually-fixed-my-performance-2ofd |
| 大量 instancing | 論壇有「一次 instantiate 上千物件效能驟降」的求助串（內容未取得） | 【論壇】 | https://forum.godotengine.org/t/performance-drops-when-instantiating-thousands-of-objects/105227 |
| 純 GDScript 指南 | 有一篇「Godot 4 Performance in Pure GDScript: Hundreds of Enemies and Bullets, No Lag」（只看到標題：量級是「數百」） | 【論壇】 | https://naiogames.com/guides/godot-2d-horde-performance |
| 開發者 devlog | Radiant Sloth Games《Destroy the Monoliths》Devlog #9「How to optimize your game made with Godot (2/2)」（內容未取得） | 【開發者自述】 | https://radiantslothgames.itch.io/destroy-the-monoliths/devlog/499567/devlog-9-how-to-optimize-your-game-made-with-godot-22 |

### 【記憶，未查證】技術對照表（**沒有任何可引用的 fps 數字**；本次查不到「X 個 sprite 在硬體 Y 上 60 fps」的來源）
| 技術 | 記憶中的要點 | 信心 | 建議查證處（未開啟） |
|---|---|---|---|
| 每個敵人一個節點（Sprite2D／AnimatedSprite2D＋CharacterBody2D＋Area2D） | 每個節點有 scene tree、transform 通知、腳本 `_process` 呼叫、物理體成本；數百隻可行，上千隻時 GDScript 的逐節點回呼與物理 broadphase／overlap 事件成為瓶頸。官方 best practices 有一頁專講「何時不要什麼都用 Node」（改用 Object／RefCounted／Resource） | 高 | https://docs.godotengine.org/en/stable/tutorials/best_practices/node_alternatives.html |
| 物件池（pooling） | Godot 的 instantiate／free 比有 GC 的引擎便宜，官方向來不強調 pooling；但節點制下大量生成／刪除仍會造成尖峰，實務上子彈、傷害數字、特效都會 pool。資料陣列制則用「swap-remove＋預先配置陣列」取代 | 中 | https://docs.godotengine.org/en/stable/tutorials/performance/general_optimization.html |
| 不用物理體、自訂 spatial hash／uniform grid | 群怪遊戲只需要「圓對圓」與「鄰近查詢」，用固定格網把 O(n²) 降到近 O(n)；避免 Area2D 的 enter／exit 訊號風暴與 `move_and_slide` | 高（一般性知識） | — |
| PhysicsServer2D 直接使用 | 可不建節點而直接建立 body／shape／area，以 RID 操作；官方「Optimization using Servers」文件與官方 demo「2D Bullet Shower」示範：子彈用 PhysicsServer2D＋在單一節點的 `_draw()` 迴圈繪製 | 高 | https://docs.godotengine.org/en/stable/tutorials/performance/using_servers.html ；https://github.com/godotengine/godot-demo-projects/tree/master/2d/bullet_shower |
| RenderingServer 直接使用 | `canvas_item_create()`＋`canvas_item_add_texture_rect_region()`＋`canvas_item_set_transform()`：每個實體一個 canvas item RID，但不經 scene tree；適合「上千個、需個別控制」 | 高 | 同上 |
| MultiMeshInstance2D | 一次 draw call 畫出大量 instance；每 instance 可帶 transform（2D 為 8 個 float）、color（4）、custom data（4）；**用 `multimesh.buffer`（PackedFloat32Array）一次上傳**比逐一 `set_instance_transform_2d()` 快很多；`visible_instance_count` 控制實際數量；缺點：整批一起 culling、instance 間不做 y-sort（要自己依 y 排序 buffer）、每種 mesh／texture 一個 MultiMesh（用 atlas＋custom data 選 frame 解決） | 高 | https://docs.godotengine.org/en/stable/tutorials/performance/using_multimesh.html |
| `_draw()` 立即模式（本原型作法） | CanvasItem 的 draw 指令會被快取；每幀 `queue_redraw()` 等於每幀重建指令列。相同 texture／material 的連續指令可被 batching 合併（Compatibility 自 4.0；Forward+／Mobile 自 4.4）。**瓶頸是 GDScript 每次 `draw_*` 呼叫的 CPU 成本**與 texture 交錯造成的 batch 中斷，而不是 GPU。`draw_circle`／`draw_polygon` 會產生多邊形，比貼圖矩形貴 | 中–高 | https://docs.godotengine.org/en/stable/tutorials/2d/custom_drawing_in_2d.html |
| Shader 動畫／VAT | 把動畫 frame 選擇放進 shader：sprite sheet atlas＋`INSTANCE_CUSTOM` 帶 frame index／時間偏移，CPU 不需逐實體換 texture。官方有「用 MultiMesh＋vertex shader 動畫上千條魚」教學（3D，概念可移植） | 高 | https://docs.godotengine.org/en/stable/tutorials/performance/vertex_animation/animating_thousands_of_fish.html |
| GDScript vs C# vs GDExtension | GDScript 4 是 bytecode VM（無 JIT）；**靜態型別會產生較快的 typed instruction**；C#（.NET JIT）在純運算迴圈通常快數倍以上，但跨引擎 API 呼叫有 marshalling 成本、要注意 GC 配置；GDExtension（C++／Rust）最快，適合把「一整個系統」（例如整個模擬 step 或鄰近查詢）一次搬過去，而不是逐實體呼叫。**具體倍數：本次查不到可引用的基準測試** | 中 | https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/static_typing.html ；https://github.com/godotengine/godot-benchmarks |
| 多執行緒 | `WorkerThreadPool.add_group_task()` 可把陣列型運算分批丟到 worker；scene tree 與多數節點 API 非 thread-safe，Server API 可設定為 thread-safe；純資料陣列的模擬（如本原型）比節點制容易平行化，但 GDScript 的 Dictionary／Array 在多執行緒下需自行避免共享寫入 | 中–高 | https://docs.godotengine.org/en/stable/tutorials/performance/using_multiple_threads.html ；https://docs.godotengine.org/en/stable/tutorials/performance/thread_safe_apis.html |
| Flow field／群體移動 | 目標單一（玩家／主堡）時，用格網 flow field（每 N 幀對目標做一次 BFS／Dijkstra）讓所有敵人 O(1) 查方向，取代逐隻尋路；分離（separation）用同一個格網查鄰居、只處理固定上限鄰居數；可每幀只更新一部分敵人（time slicing） | 高（一般性知識） | — |
| 傷害數字 | 每個數字一個 Label 節點成本高（文字 shaping＋Control layout）；常見作法是 pool＋上限＋合併同幀同目標傷害，或用數字 sprite atlas 經 MultiMesh／`draw_texture_rect_region` 繪製 | 中 | — |
| 粒子 | 每個 GPUParticles2D 是獨立的 draw 與處理單位，命中特效若一擊一個發射器會爆量；改用少數共用發射器（`emit_particle()`）、或以 sprite 動畫＋MultiMesh 表現；第一次使用的 shader／粒子材質可能造成卡頓，需在載入畫面預熱 | 中 | https://docs.godotengine.org/en/stable/tutorials/2d/particle_systems_2d.html |
| Renderer 選擇 | 官方定位：**Compatibility（OpenGL）最適合 2D 與低階／舊硬體**；Forward+／Mobile（Vulkan／D3D12／Metal）功能較多。2D 遊戲用 Compatibility 通常相容性最好、驅動問題最少；Steam Deck 三者都能跑 | 高 | https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html |
| 卡頓／frame pacing | shader 首次編譯卡頓（4.4 ubershader、4.5 shader baker 主要改善 RD renderer）；節點大量生成的尖峰；Windows 上高輪詢率滑鼠輸入（4.7.2 有修，見第 1 節）；若用 C# 則有 GC 暫停。固定步長模擬＋繪製內插可讓 30／60 Hz 模擬在 90／144 Hz 螢幕上平滑 | 中 | — |
| 2D 光照成本 | 內建 PointLight2D 對受光 canvas item 逐像素累加，每個 item 受光數有上限（記憶中為 16）；LightOccluder2D 陰影更貴；群怪遊戲通常用少量真光源＋加色混合的假光 sprite。自寫全螢幕光照 shader 的成本 ≈ 像素數 × 光源數 | 中 | https://docs.godotengine.org/en/stable/tutorials/2d/2d_lights_and_shadows.html |
| 替代 2D 物理 | 社群有 Rapier 2D 的 GDExtension 物理後端（宣稱比 GodotPhysics2D 快、可選確定性）；Jolt 只管 3D | 中 | https://github.com/appsinacup/godot-rapier-physics |
| 引擎設計背景 | Juan Linietsky 的官方文章「Why isn't Godot an ECS-based game engine?」：Godot 的節點是高階層，底層 Server 是資料導向；需要海量物件時應直接用 Server／MultiMesh 或自寫 | 高 | https://godotengine.org/article/why-isnt-godot-ecs-based-game-engine/ |

### 對本原型程式碼的具體觀察【推論】（依據：閱讀 `/home/user/sparcode-monster-game/main.gd`）
| 位置 | 現況 | 上千實體時的問題 | 方向 |
|---|---|---|---|
| `step()` | 每幀 `monsters.duplicate()`；每隻怪呼叫 `travel()` → `terrain_at()`／`out_of_rocks()` 逐一掃 `patches`、`rivers` | O(怪 × 地形塊)，加上陣列複製 | 地形預先烘成格網查表；倒序迴圈＋swap-remove |
| `shoot()` | 每次射擊掃全部怪找最近者，再 `duplicate()` 掃一次做濺射；`hurt()` 用 `monsters.erase(m)`（O(n)） | 武器數 × 塔數 × 怪數，近似 O(n²) | uniform grid 鄰近查詢；延後刪除 |
| 實體表示 | `{"pos":…, "hp":…}` Dictionary | 字串鍵 Dictionary 存取在 GDScript 中偏慢、無型別 | struct-of-arrays：`PackedVector2Array`／`PackedFloat32Array`，或有型別的輕量 class |
| `_draw()` | 每隻怪 2 次 `draw_circle`（影子）＋1 次 `draw_texture_rect`；夜晚另有 420 次 `draw_rect`；貼圖是啟動時逐一生成的獨立 `ImageTexture` | 影子（多邊形）與貼圖交錯，batch 幾乎每隻都被打斷；GDScript draw 呼叫數 ≈ 3n | 合併成單一 atlas；影子烘進 sprite 或另一層 MultiMesh；先畫完全部影子再畫全部怪 |
| `update_light()` | 光源陣列上限 64，每隻怪都嘗試加一盞光；全螢幕 shader 每像素迴圈到 `count`，另有 8 次取樣模糊與 `hint_screen_texture` | 怪數 >64 時光源被默默丟棄；成本隨解析度（4K）線性放大 | 怪的微光改成加色 sprite；光照改在低解析度 buffer 計算 |
| 時間步長 | `step(delta)` 直接吃 `_process` 的可變 delta、用全域 `randf()` | 不可重現、不利 replay／lockstep／穩定測試 | 固定步長＋可注入種子的 `RandomNumberGenerator` |
| 文字 | HUD 字級 13、浮字用 `ThemeDB.fallback_font` | 中文字形靠系統字型 fallback，Steam Deck／Linux 上不保證有；13 px 中文偏小 | 內嵌 CJK 字型（見第 8 節） |

### 【第二輪補查】效能數字與官方文件（全為搜尋摘要）
| 項目 | 內容 | 標籤／版本 | 來源 |
|---|---|---|---|
| 節點 vs 陣列＋格網＋MultiMesh | 1,000 隻 3.2 ms vs 6.9 ms；4,000 隻 12.5 ms vs 91.3 ms；一種敵人一個 MultiMeshInstance2D，每幀以計數排序重建格網，custom data 帶動畫 frame／命中閃白；計時為整個 CPU 幀、不含繪製；作者在推銷自家 add-on；**其版本無牆／tile 碰撞** | 【開發者自述】Godot 4.3 | https://forum.godotengine.org/t/thousands-of-2d-enemies-in-plain-gdscript-flat-arrays-a-counting-sort-grid-and-multimesh/146378 |
| 模板 | 700 隻＋6 把滿級武器約 3 ms 邏輯／幀；怪非節點；有 Web demo | 【開發者自述】（版本未見） | https://forum.godotengine.org/t/survivors-kit-a-complete-survivors-like-template-for-godot-4-700-enemies-in-plain-gdscript-web-demo/146090 |
| 塔防 | 「enemies as arrays、targeting buckets、波次預算」同類貼文（只見標題） | 【論壇】 | https://forum.godotengine.org/t/tower-defense-in-gdscript-enemies-as-arrays-targeting-buckets-and-waves-built-from-a-budget/146397 |
| 距離關閉碰撞 | 遠離玩家的敵人停用 collision shape，約 10× 差異 | 【論壇】 | https://forum.godotengine.org/t/collision-pairs-optimizing-performance-of-bullet-hell-enemy-hell-games/35027 |
| 查詢 physics server | CharacterBody2D 約 80 隻 → 約 400 隻 | 【論壇】 | https://redlib.hackliberty.org/r/godot/comments/1ldkg5o/now_thats_a_horde_100000_enemies_in_godot |
| 子彈 | 論壇串：碰撞偵測是上千子彈／敵人時最大成本；pooling 500 發仍慢；**無 PhysicsServer2D 子彈基準** | 【論壇】 | https://forum.godotengine.org/t/bullet-hell-optimization/129732 |
| Sprite2D vs RenderingServer | 64×64 格相近；共用 texture 使 draw call 20000→16 | 【論壇】 | https://forum.godotengine.org/t/2d-rendering-performance/45719 |
| MultiMesh 官方 | 單一 draw primitive、無逐 instance culling、`visible_instance_count`、「GDScript 夠數千 instance，更大用 GDExtension」；頁面標「可能過時」 | 【官方】4.4 | https://docs.godotengine.org/en/4.4/tutorials/performance/using_multimesh.html |
| Server 文件 | 搜尋摘要引述：Server 單例適合「在 server 內建立數萬實例並從執行緒控制」；物理模擬預設非 thread-safe；多執行緒並非全引擎支援 | 【官方】 | https://docs.godotengine.org/en/stable/tutorials/performance/thread_safe_apis.html |
| GDScript／C#／C++ | 見第 0 節 #9；**無嚴謹基準** | 多種 | 見 #9 |
| Renderer | Compatibility 低基底高規模成本；Forward+ 反之；2D「Compatibility 通常夠用」 | 【官方】4.7 | https://docs.godotengine.org/en/4.7/tutorials/rendering/renderers.html |

【推論】本專案原型的路線（陣列＋單一繪製）與上列論壇／模板同向，但沒有獨立（非推銷）的 10k 級數據；4,000 隻 12.5 ms 的數字屬於「無牆碰撞、不含繪製」的條件，不能直接當本專案預算。

### 缺口
- 獨立的「X 個實體 @ 60 fps on 硬體 Y」基準、`_draw()` vs MultiMesh 實測、GDScript／C#／GDExtension 倍數、WorkerThreadPool 實效、shader 首次編譯卡頓（2D）資料：**查不到**。必須自己量（見第 13 節實驗）。上表「記憶」欄位在本輪中**未被任何來源推翻**，但也未被證實。

---

## 6. Godot 4 的 Steam 整合與上架（本節全為【記憶，未查證】，除非另註）

### 重點
有來源的只有一條間接證據：社群要用 GodotSteam 編譯版 Godot 3.5 才能開啟 Brotato 專案（見第 2 節來源），【推論】可知 Brotato 用 GodotSteam module 版。其餘為記憶：Godot 4 整合 Steam 的主流作法是 **GodotSteam**（GDExtension 版最省事）；Steam Deck 可用原生 Linux 匯出或 Windows 版經 Proton；存檔用 Steam Auto-Cloud 最省工。

| 主題 | 記憶中的要點 | 信心 | 建議查證處（未開啟） |
|---|---|---|---|
| GodotSteam 的形式 | (1) 預編譯編輯器＋export template（Steam module 內建）；(2) **GDExtension**（Godot 4.x，當 addon 放進專案，沿用官方編輯器與模板）；(3) 含 `SteamMultiplayerPeer` 的版本（接 Godot 高階多人 API）；(4) dedicated server 版。MIT 授權 | 高 | https://godotsteam.com/ |
| 選哪種 | 兩人團隊＋CI：GDExtension 版最容易跟官方 Godot 維護版升級；自訂引擎 build 只有在要改引擎時才值得 | 推論 | — |
| 初始化 | 開發期需 `steam_appid.txt`；啟動時 init；每幀要跑 Steam callbacks（或啟用自動 callbacks）；Steam 未啟動時要能降級執行（headless 測試、CI 尤其需要） | 高 | https://godotsteam.com/ （Tutorials：Initializing） |
| 成就／統計 | `setAchievement`＋`storeStats`；成就定義在 Steamworks 後台 | 高 | https://godotsteam.com/ （Tutorials：Stats and Achievements） |
| 雲端存檔 | **Steam Auto-Cloud**：在後台設定根目錄與檔名樣式，不需寫程式。Godot 的 `user://` 預設在 Windows 是 `%APPDATA%\Godot\app_userdata\<專案名>`、Linux 是 `~/.local/share/godot/app_userdata/<專案名>`（可用 custom user dir 設定改名）。若同時出 Windows 與原生 Linux 版，需設定 root override 才能跨平台同步；若 Deck 走 Proton，路徑在 Proton prefix 內，等同 Windows 路徑。`user://` 內還有 log 與 shader cache，**樣式要只比對存檔子資料夾** | 高（路徑）／中（細節） | https://partner.steamgames.com/doc/features/cloud ；https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html |
| Steam Input／圖示 | 兩條路：(a) 只用 Godot 內建手把輸入＋自備 Xbox／PS／Deck 圖示；(b) 用 Steam Input API（action set、官方 glyph）。Deck 上遊戲看到的是 Steam 虛擬手把（XInput 風格） | 中 | https://partner.steamgames.com/doc/features/steam_controller |
| Steam Deck Verified | Valve 四類檢查：**輸入**（全程手把可操作、顯示對應手把圖示、需要輸入文字時自動叫出螢幕鍵盤）、**顯示**（支援 1280×800／720p、文字清晰——記憶中最小字高 9 px、建議 12 px）、**無縫**（無相容性警告、launcher 可用手把操作）、**系統支援**（Proton 或原生 Linux、反作弊相容） | 高（類別）／中（px 數字） | https://partner.steamgames.com/doc/steamdeck/compat |
| Godot 常見 Deck 地雷 | 預設視窗模式／解析度沒對到 1280×800（16:10）；選單沒有完整 focus 導覽（Control 的 focus neighbor）；滑鼠 hover 才顯示的資訊；字太小（CJK 更嚴重）；系統字型 fallback 在 SteamOS 上缺字 | 推論＋記憶（中） | — |
| Proton vs 原生 Linux | 兩者 Valve 都接受。原生 Linux 匯出要多測一個平台與 GodotSteam 的 Linux 函式庫；只出 Windows 版靠 Proton 最省工 | 中 | — |
| Overlay | 從編輯器執行通常沒有 overlay，需經 Steam 啟動才正常；overlay 需要遊戲持續呈現畫面 | 中–低 | https://godotsteam.com/ |
| Rich presence／排行榜／Workshop | GodotSteam 均有對應 API（`setRichPresence`、leaderboard find／upload／download、UGC）。Brotato 的 Workshop 是「ModLoader＋Steam UGC」的組合（ModLoader 部分見第 2 節來源；UGC 細節為記憶） | 中 | https://godotsteam.com/ |
| Export template | 官方模板即可；要 PCK 加密、移除不用的模組以縮小體積、或改引擎，才需自行編譯 | 高 | https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_windows.html |
| Windows 簽章／防毒誤判 | 因大家共用同一份官方 export template，Godot 遊戲偶被防毒誤判；自簽／EV 憑證可降低 SmartScreen 警告，但經 Steam 安裝啟動的遊戲通常不受 SmartScreen 影響。費用與實際誤判率查不到 | 中–低 | — |
| PCK 加密 | 需用自訂金鑰編譯 export template；金鑰在執行檔內，可被工具取出，只能擋隨手解包。Brotato 靠 GDRETools 被完整反編譯，反而催生了模組生態（見第 2 節來源） | 高（機制）／推論（值不值得） | 官方文件「Compiling with PCK encryption key」（文件站改版過，網址需自行搜尋） |
| 當機回報 | Sentry 有官方 Godot SDK（GDExtension）；Godot 4.5 起 release build 可取 GDScript backtrace；最低限度可把 `user://logs` 附在回報流程中 | 中 | https://github.com/getsentry/sentry-godot |

### 推論
- 【推論】對本專案：「GodotSteam GDExtension＋Auto-Cloud＋Godot 內建輸入＋自備圖示＋只出 Windows 版先靠 Proton 驗 Deck」是成本最低的組合；原生 Linux 版可以等 Deck 上有實際問題再做。
- 【推論】PCK 加密對單機遊戲不值得：增加自編模板的維護成本，卻擋不住有心人，也妨礙模組。

### 【第二輪補查】（搜尋摘要）
| 主題 | 已查到 | 標籤 | 來源 |
|---|---|---|---|
| GodotSteam 形式 | 商店頁：GDExtension（Godot 4.4+）使用一般官方 export template，與 module 版不相容；另有 Server GDExtension；專案主站在 Codeberg | 【官方】 | https://store.godotengine.org/asset/godotsteam/godotsteam-gdextension/ ；https://github.com/GodotSteam/GodotSteam |
| 與 Godot 版本綁定 | Codeberg 分支相容表：GodotSteam **4.20** 起對應 Godot 4.7（`callable_method_pointer.h`→`callable_mp.h` 改名使舊版不相容）；列有 4.22／4.22.1；使用者回報在 4.7 可用。**需對官方 repo 原文再確認**（資料來自第三方分支） | 【第三方】 | https://codeberg.org/siliconspecter/godotsteam |
| Deck Verified | 見第 0 節 #11：手把全功能、字形相符、自動螢幕鍵盤、字 ≥9 px（建議 12）、1280×800 預設設定 ≥30 FPS；「後期才放大所有文字很亂」；Godot 專屬地雷本輪**查不到** | 【官方】【媒體】 | https://partner.steamgames.com/doc/steamdeck/compat ；https://blendogames.com/news/post/2026-02-19-steamdeckverification/ |
| Auto-Cloud | Root Path 可細到單檔或整個子資料夾；各 OS 分設 root 則依平台分隔、無跨平台；支援 Steam 使用者 ID 子目錄 | 【官方】 | https://partner.steamgames.com/doc/features/cloud |
| `user://` | 預設 editor data path 下 `app_userdata/[專案名]`；`use_custom_user_dir`／`custom_user_dir_name` 可移到標準 app data 位置；官方建議存檔用 `user://`（`res://` 匯出後唯讀） | 【官方】 | https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html |
| 防毒／簽章 | 見第 0 節 #16；Godot 匯出可自動 signtool；內嵌 PCK 被回報較易誤報（軼事）；**簽章費用、Microsoft 誤報申訴流程：查不到（一個來源品質低未採用）** | 【論壇】 | https://itch.io/blog/744096/code-signing-your-games-mainly-godot ；https://forum.godotengine.org/t/viruses-in-my-game/126589 |

### 缺口
- Steam Input 在 Godot 的現況、Steam 成就／Rich Presence 的 GodotSteam 文件、Overlay 現況、Deck 上原生 Linux vs Proton 的 Godot 實例、當機回報工具、Godot 專屬 Deck 地雷：查不到。

---

## 7. 存檔與局外成長（本節全為【記憶，未查證】＋推論）

| 格式 | 優點 | 缺點／注意 | 信心 | 建議查證處（未開啟） |
|---|---|---|---|---|
| JSON（`JSON.stringify`／`FileAccess`） | 可讀、可 diff、易版本遷移、不會執行程式碼 | 數字一律變 float、沒有 Vector2 等型別（要自己轉）；int 精度要留意 | 高 | https://docs.godotengine.org/en/stable/tutorials/io/saving_games.html |
| ConfigFile（INI 風格） | 適合設定檔；支援 Variant 型別 | 以 Variant 文字格式解析，別載入不可信來源 | 中 | https://docs.godotengine.org/en/stable/classes/class_configfile.html |
| `store_var`／`var_to_bytes` | 精簡、保留型別 | 不可開 `allow_objects`（可帶物件與腳本） | 高 | 同上 saving_games |
| Resource（`.tres`／`.res`） | 與編輯器整合、型別完整 | **安全警告：載入 Resource 可能執行內嵌腳本（任意程式碼執行）**，不適合會被分享／雲端同步／模組化的存檔 | 高 | 同上 saving_games |

【推論】建議作法：
- 存檔＝JSON＋頂層 `version` 整數＋逐版遷移函式（v1→v2→…），遷移函式用 headless 測試覆蓋（原型已有 `test.gd` 可延伸）。
- 寫入採「寫暫存檔 → 改名覆蓋」，並保留上一份 `.bak`；讀取失敗就退回 `.bak`。
- 局外成長（解鎖、貨幣）與設定分檔；設定（解析度、鍵位）不進雲端，避免 Deck 與桌機互相覆蓋。
- 雲端衝突：Steam 客戶端在本機與雲端不一致時會讓玩家選；局外成長資料可設計成「可合併」（解鎖取聯集、統計取最大值），降低選錯的損失。

【第二輪補查】（搜尋摘要）
- 載入不可信 Resource 可能執行內嵌腳本；`derkork/godot-safe-resource-loader` 可掃描 `.tres` 內嵌腳本，只載 `res://` 以外路徑，**不涵蓋 ConfigFile**。【第三方】https://github.com/derkork/godot-safe-resource-loader
- GDQuest：ConfigFile、`str2var` 等原生文字序列化有同類風險；`str2var` 可執行任意程式碼；`store_var` 開 objects 會啟用載入程式碼；JSON／純值二進位被視為安全。**未找到官方 docs 的安全警告頁**（第 7 節表中「官方警告」為記憶）。【教學】https://gdquest.com/library/save_game_godot4 ；https://www.gdquest.com/library/cheatsheet_save_systems/
- 與前述 ConfigFile 說法衝突：論壇有人認為 ConfigFile 與 `var_to_str` 相近而有風險，也有人未見實際攻擊範例（https://forum.godotengine.org/t/does-this-configfile-scanner-prevent-arbitrary-code-execution/142353 ）；【推論】存檔一律用 JSON。
- Auto-Cloud 與 `user://` 的對接見第 6 節補查；Godot 遊戲 Steam Cloud 衝突實例：查不到。

---

## 8. Godot 4 在地化（本節全為【記憶，未查證】＋推論）

| 主題 | 記憶中的要點 | 信心 | 建議查證處（未開啟） |
|---|---|---|---|
| CSV 流程 | 第一欄 key、其餘欄為各 locale（如 `en`、`zh_TW`、`zh_CN`、`ja`、`ko`），匯入後產生 `.translation`；簡單、試算表友善；傳統上不支援複數與 context（較新版本可能已補，需查） | 高／低（括號內） | https://docs.godotengine.org/en/stable/tutorials/i18n/internationalizing_games.html |
| gettext PO 流程 | 編輯器可從場景與腳本產生 POT；支援 context 與複數（`tr_n`）；可接 Weblate／Crowdin／Poedit | 高 | https://docs.godotengine.org/en/stable/tutorials/i18n/localization_using_gettext.html |
| 假在地化 | 專案設定內建 pseudolocalization（加長字串、替換字元），用來抓硬編字串與版面溢出 | 高 | https://docs.godotengine.org/en/stable/tutorials/i18n/pseudolocalization.html |
| 字型機制 | 動態字型依「字級×外框」把用到的字形逐一 rasterize 進 atlas；CJK 字集大，字級種類越多記憶體越多，首次出現的字可能造成小卡頓；可在匯入設定預先產生指定字元範圍，或改用 MSDF 字型（單一 atlas 任意縮放）；`Font.fallbacks` 可串接備援字型；預設允許系統字型 fallback | 中–高 | https://docs.godotengine.org/en/stable/tutorials/ui/gui_using_fonts.html |
| CJK 字形差異 | 同一 Unicode 碼位在繁中／簡中／日／韓寫法不同（Han unification）；要嘛每語系換一套字型檔，要嘛用含 `locl` 的泛 CJK 字型並正確設定語言 | 高（一般性知識） | — |
| 字型授權 | Noto Sans CJK／Source Han Sans（思源黑體）為 SIL OFL 1.1，可商用、可內嵌；單一語系單一字重的檔案為十幾 MB 量級（確切大小需查） | 高（授權）／低（大小） | https://github.com/notofonts/noto-cjk |
| 像素風 CJK 字型 | 社群常用的 OFL 像素字型有 Fusion Pixel、Ark Pixel、Cubic 11（俐方體）等；Zpix 商用需授權 | 中 | 各字型專案頁 |
| 數字格式 | Godot 沒有完整的 locale 數字格式化（千分位等要自己寫）；`TextServer.format_number()` 主要處理數字字元系統 | 中 | https://docs.godotengine.org/en/stable/classes/class_textserver.html |
| RTL | 引擎支援 BiDi，但本專案不需要 | 高 | — |

【推論】
- 團隊母語是繁中，原型字串直接寫中文當 key。越晚抽字串越痛；建議在 UI 開始成形時就改成 key＋CSV（兩人團隊、字串量小時 CSV 夠用；需要複數／context 再轉 PO）。
- 繁中、簡中、日文各備一份對應語系字型（或一份泛 CJK＋語言設定），**全部內嵌**，不要依賴系統 fallback。
- 字級種類控制在 3–4 種以內以限制 atlas 記憶體；傷害數字用數字 sprite，不走字型。

【第二輪補查】（僅論壇層級）
- Godot 4.6.2 使用者：Noto Sans 不含日文字形，需另設 fallback 字型並開 MSDF 才顯示。【論壇】https://forum.godotengine.org/t/font-issue-need-to-recreate-system-fallback-in-particular-japanese/139297
- 另有案例：已加日文 fallback 字型仍亂碼；舊串稱 DynamicFont fallback 陣列可依文字系統放多個字型。【論壇】https://forum.godotengine.org/t/internationalization-and-fonts/92107 ；https://forum.godotengine.org/t/how-to-add-japanese-and-hindi-characters-to-label-button-text/9505
- Linux 上 fontconfig 會先依字元／語言過濾再查 fallback，可能改變 CJK 字型選擇（印證「不要依賴系統 fallback」）。【論壇】https://discussion.fedoraproject.org/t/cjk-font-preference-configuration/96397
- 單一 Noto CJK 涵蓋中日韓，但部分字在各語言寫法不同（Blender issue，間接印證 Han unification）。【論壇】https://projects.blender.org/blender/blender/issues/102140

缺口：Godot 4.5–4.8 的在地化工具更新（CSV 複數／context）、CJK atlas 實測記憶體、Noto CJK／Source Han 的授權原文與檔案大小、CSV vs PO 的官方文件：本輪搜尋未取得（第 8 節表格維持【記憶，未查證】）。

---

## 9. 主機移植路線（未來選項）

### 已確認（搜尋摘要）
- HoT 的 PS5／Xbox Series 版使用 **W4 Consoles**（W4 稱「1-click」方案），2025-10-28 上市，開發與發行仍是 Chasing Carrots 自己【官方】 https://bsky.app/profile/w4games.com ；https://en.wikipedia.org/wiki/Halls_of_Torment
- W4 Consoles 曾以 beta program 形式推出，Chasing Carrots 是參與者之一【官方】 https://www.w4games.com/blog/w4-games-news-2/w4-consoles-gears-up-for-launch-with-w4-consoles-beta-program-25
- Brotato（Godot 3）主機版由 **Seaven Studio** 移植並發行（Switch、PS4／PS5、Xbox One／Series）【官方】【媒體】 https://www.seaven-studio.com/announcing-brotato-on-nintendo-switch/ ；https://store.playstation.com/en-us/concept/10007282
- 手機：Brotato 與 HoT 都交給 **Erabit Studios**【媒體】 https://en.wikipedia.org/wiki/Brotato ；https://en.wikipedia.org/wiki/Halls_of_Torment

### 【第二輪補查】W4 Consoles 捐贈（本節最重要的新事實；搜尋摘要）
- **2026-12-04**：Godot Foundation 宣布 W4 Games 把商業主機移植技術 W4 Consoles（含原始碼、工具、基礎設施）捐給 Foundation；官方稱目前為過渡期，**2027 年內推出**，僅限持有主機廠商授權的開發者。【官方】https://godotengine.org/article/godot-foundation-receives-donation-of-console-porting-technology-from-w4-games
- 價格：此前 W4 Consoles 為 Starter／Pro／Enterprise 年約，**US$800／年起**（可月付）；Switch 1 與 Switch 2 視為不同平台、需各自授權（All Platforms 方案含 Switch 2）。捐贈後 Foundation 版免費。【媒體／W4】https://automaton-media.com/en/news/open-source-game-engine-godot-to-make-console-porting-tools-free-of-charge-eliminating-fees-of-at-least-800-per-year/ ；https://www.w4games.com/w4consoles
- 範圍：報導不一——有稱先支援 PS5／Xbox Series、Switch 1／2 之後再加；有稱 Switch 仍在開發。有日文報導稱 Foundation 計畫以 MIT 授權釋出（部分元件另有授權）。W4 續任推薦的企業服務夥伴（付費支援／客製）；2027 發布前需要者可走 W4 專業服務合約。【媒體】https://www.gamingonlinux.com/2026/12/w4-games-donated-console-porting-tech-to-the-godot-engine-foundation-so-its-now-free/ ；https://www.gamedeveloper.com/programming/godot-foundation-can-now-do-console-porting-without-going-through-w4 ；https://80.lv/articles/godot-makes-console-porting-tools-free-for-developers/
- devkit 費用：Godot 官方文件稱保密。【官方】https://docs.godotengine.org/en/4.5/tutorials/platform/consoles.html
- 【推論】對 2027 上市的專案，主機路線在 2027 年會從「年費 ≥US$800＋授權」變成「免費中介軟體＋仍須各平台開發者授權與認證」；主機版仍須自己（或移植商）處理認證與效能。第三方移植商價格／分潤：查不到。

### 【記憶，未查證】
- （信心高）Godot 因主機 SDK 的 NDA 無法以開源形式提供主機匯出；官方文件有一頁列出第三方移植商／中介軟體。
- （信心中）該頁列過的名字包含：W4 Games、Lone Wolf Technology、Pineapple Works、RAWRLAB Games、mazette! games、Olde Sküül、Seaven Studio、Sickhead Games。建議查證處：https://docs.godotengine.org/en/stable/tutorials/platform/consoles.html
- W4 Consoles 的價格／條款：記憶不可靠 → **查不到**。「Stray Fawn 移植 Dome Keeper」這個線索：查不到、無法證實。

### 推論
- 【推論】兩條路：(a) 自己留 IP 與發行權，訂閱 W4 Consoles 自行移植（HoT 模式，需要自己過各平台認證）；(b) 交給移植發行商分潤（Brotato 模式，省人力）。兩人兼職團隊較適合 (b)，或 PC 成功後再評估。
- 【推論】現在就能做、之後省移植成本的事：全程手把可玩、不依賴滑鼠 hover、不用執行期檔案系統技巧（例如原型的 `Image.load_from_file("res://…")`）、若用 GDExtension 則要確認移植方案支援（C++ GDExtension 需為主機重新編譯）。

---

## 10. 線上合作（簡要；多為推論）

### 已確認（搜尋摘要）
- Brotato 的合作模式是**本地**合作（PC 2024-10-25 免費更新；Switch 2 人、Switch 2 版 4 人），近期的 beta patch（1.2.0.5-beta-3，日期未在摘要中）仍在修 co-op 當機【官方】 https://x.com/Studio_Evil/status/1986480231863988537 ；https://x.com/Studio_Evil/status/1991174637158318181 ；https://store.steampowered.com/news/app/1942280/view/719048701512781027
- 《The Spell Brigade》（線上合作倖存者類）與 Brotato 有聯名 DLC（引擎未確認）【媒體】 https://www.gamemeca.com/en/view.php?gid=1784207

### 【記憶，未查證】＋推論
| 作法 | 說明 | 對兩人團隊的成本／風險 |
|---|---|---|
| 本地合作＋Steam Remote Play Together | 不寫網路程式；Brotato 即此路線（信心中） | 低。要重做鏡頭、UI、輸入裝置指派、升級選擇流程 |
| Host-authoritative 狀態同步（Godot MultiplayerAPI＋GodotSteam 的 `SteamMultiplayerPeer`／Steam relay） | 主機模擬全部，客戶端收快照 | 高。上千敵人的頻寬要靠「只同步生成事件＋種子、敵人在各端確定性移動、定期校正」壓低；內建 MultiplayerSynchronizer 是逐節點設計，不適合資料陣列制 |
| 確定性 lockstep | 只送輸入，各端跑同一模擬 | 中–高。需要固定步長、可重現 RNG、跨機器浮點一致；本原型的單一 `step()` 純資料模擬是有利起點，但目前用可變 delta 與全域 `randf()`；任何 desync 都難除錯 |

- 【推論】建議：1.0 不做線上合作；但**現在就把模擬改成固定步長＋種子化 RNG＋輸入與模擬分離**，這同時改善測試可重現性，並保留日後做 lockstep 或本地合作的可能。

【第二輪補查】（論壇層級，搜尋摘要）
- SteamMultiplayerPeer 不支援 server relay，客戶端間資料需經 host 轉；MultiplayerSynchronizer 預設只從 authority 單向同步；預設所有節點 authority 為 host；客戶端自行生成的敵人只存在於其本機，生成應經 host；host-authoritative＋客戶端插值是論壇常見建議，專用伺服器增加開發複雜度；有 devlog 建議每隻敵人配 host 產生的 ID。【論壇】https://forum.godotengine.org/t/deciding-on-multiplayer-architecture-for-steam/140817 ；https://m4riols.github.io/article6.html ；https://itch.io/devlog/336932/devlog-10-networking-synchronization-for-enemies.amp ；官方 https://docs.godotengine.org/en/4.7/tutorials/networking/high_level_multiplayer.html
- 敵人數／頻寬基準：查不到。

缺口：Godot 4 群怪遊戲做線上合作的已上架實例與其同步作法：查不到。

---

## 11. 架構、測試與 AI agent 協作

### 已確認（搜尋摘要）
- HoT 的演講主題包含專案結構、模組化實體的物件間溝通、效能 profiling、自編編輯器【開發者自述】 https://godotfest.com/speakers/paul-lawitzki/
- HoT 對敵人採條件式關閉 `_process`【論壇】 https://rp.wtf/articles/conditional-processing-in-godot/
- Brotato 的節點＋GDScript 架構可被社群以 script extension 逐檔覆寫（entities／projectiles／floating text…）【論壇】 https://github.com/vlados7474/brotato-fps-optimizer

### 【記憶，未查證】
- （高）測試框架：GUT（https://github.com/bitwes/Gut）、gdUnit4（https://github.com/MikeSchulze/gdUnit4）；兩者都能在 CI 以 headless 執行。
- （高）CI 匯出：社群常用 `abarichello/godot-ci` Docker image（https://github.com/abarichello/godot-ci）搭配 GitHub Actions。
- （高）靜態檢查：`gdtoolkit` 的 gdlint／gdformat（https://github.com/Scony/godot-gdscript-toolkit）；專案設定可把「未標型別」等 GDScript 警告升級為錯誤。
- （高）`.tscn`／`.tres` 是文字格式，可 diff、可由 agent 編輯；4.4 起的 `.uid` 檔需一併提交。

### 推論（本人建議）
| 問題 | 建議 |
|---|---|
| 資料導向 manager vs 節點制 | 目標若是同屏數百隻（Brotato 級）→ 節點制可行且生態（教學、模組）最豐富；目標若是上千隻（HoT 級）→ 敵人／子彈／掉落物維持「資料陣列＋manager」，只有玩家、Boss、UI、塔等少量物件用節點。本原型已在後者路線上，不必改成節點制 |
| 何時必須重構單檔原型 | (1) 兩人不能同時改 `main.gd`（README 已承認）→ 立刻按系統拆檔（sim／render／data／ui）；(2) 實體數超過數百、O(n²) 浮現；(3) 要加存檔、在地化、手把選單時 |
| 如何拆 | `sim/`（純邏輯，不碰任何節點或繪圖 API，可 headless 測試）、`render/`（讀 sim 狀態繪製）、`data/`（武器／敵人表改成 Resource 或 JSON）、`ui/`（Control 場景）。sim 與 render 分離也是日後把 sim 換成 GDExtension 的前提 |
| 測試 | 保留現有 `-s test.gd` 的輕量作法或換 GUT；加入「固定種子跑 N 步後狀態雜湊」的回歸測試，以及 headless 效能測試（N 隻怪跑 600 步的毫秒數）進 CI |
| 幫助 AI agent 的作法 | 全面靜態型別＋警告當錯誤；小檔案、單一職責；sim 無副作用；提供一行指令的測試與匯出腳本；在 repo 放 agent 指引檔，寫明 Godot 版本（4.7.2）與「不要用 Godot 3 API」；CI 自動跑測試＋匯出 |

【第二輪補查】（搜尋摘要）
- gdUnit4：有官方 GitHub Action（`MikeSchulze/gdUnit4-action`，需釘 Godot 版本）與 CI FAQ；runner 預設拒絕 headless（模擬輸入事件在 headless 無效），有旗標可略過檢查，僅在測試不依賴輸入時合理（該旗標細節來自第三方頁面）。【官方 repo】https://github.com/MikeSchulze/gdUnit4-action ；https://mikeschulze.github.io/gdUnit4/faq/ci
- GUT：`--headless -s addons/gut/gut_cmdln.gd -gexit`；`-gjunit_xml_file` 輸出 JUnit XML；失敗回傳 exit code 1；有「本機過、CI 掛」案例（issue #491）。GUT 9 對應 Godot 4。【官方 repo／第三方指南】https://github.com/bitwes/Gut/issues/491 ；https://helpmetest.com/blog/godot-ci-cd-testing/
- CI 要先 `godot --headless --path . --import`，快取 `.godot/`。【第三方指南】同上
- `abarichello/godot-ci`、gdtoolkit、`.uid` 檔等第 11 節記憶項：本輪**未能驗證**。
- 【推論】本專案現有 `-s test.gd` headless 腳本與 GUT 的 CLI 模式相容；因 sim 層不需輸入事件，headless 限制對純邏輯測試影響小。

缺口：以資料導向架構上市的 Godot 4 群怪遊戲案例、AI agent 在 Godot repo 的實證最佳實務：查不到。

---

## 12. 本專案技術風險清單（依優先序）【推論】

| # | 風險 | 為何重要 | 緩解 |
|---|---|---|---|
| 1 | **目標同屏實體數未定義**，而 GDScript 逐實體迴圈＋逐次 draw 的上限未知 | Brotato 是百位數級；HoT 上千級需要 C++＋執行緒，1.0 仍自承會 lag（第 3 節來源） | 先做第 13 節實驗 E1–E3，再定敵人上限與是否需要 GDExtension |
| 2 | 模擬中的 O(n²) 與 Dictionary 實體 | `shoot()`／`hurt()`／`terrain_at()` 的寫法在幾百隻時就會主宰幀時間 | uniform grid、SoA、延後刪除 |
| 3 | 單檔架構阻礙兩人＋agent 並行 | README 已要求「兩人不要同時改同一個檔案」 | 依 sim／render／data／ui 拆檔 |
| 4 | 全螢幕光照 shader 的光源上限 64 與解析度成本 | 怪數 >64 即掉光；4K 與 Deck 成本未知 | 怪光改 sprite；光照降解析度；實驗 E6 |
| 5 | CJK 字型依賴系統 fallback、字級小 | Deck／Linux 可能缺字；Deck Verified 有字級要求 | 內嵌 OFL CJK 字型；UI 以 1280×800 為設計基準 |
| 6 | 只支援鍵盤 | Deck Verified 與日後主機都要求全手把操作 | 改用 InputMap action＋Control focus 導覽 |
| 7 | 可變 delta＋全域 RNG | 測試不可重現；鎖死日後 lockstep／replay 的可能 | 固定步長＋種子化 RNG |
| 8 | 引擎版本漂移 | 4.8 即將發布；維護版會修影響手感的問題（如 4.7.2 的滑鼠輸入） | 訂升級政策；CI 釘版本；上市前鎖版 |
| 9 | Steam 整合與雲端存檔路徑 | `user://` 路徑、跨平台 root override、log／cache 混在同資料夾 | 早期就接 GodotSteam 並實測 Auto-Cloud（Windows ↔ Deck） |
| 10 | 存檔格式沒有版本欄位 | EA 期間每次更新都可能毀檔 | JSON＋version＋遷移測試 |
| 11 | 執行期載入資源的捷徑（`Image.load_from_file("res://…")`、執行期生成全部貼圖） | 匯出後行為不同；啟動時間；無法 atlas | 改為匯入資源／建置期產生 atlas |
| 12 | 若日後才加 GDExtension | 增加建置鏈（Windows＋Linux 各一份 binary）、agent 與 CI 複雜度、主機移植需重編 | 只有實驗證明 GDScript 不夠時才做；保持 sim 介面乾淨 |

---

## 13. 值得在原型做的效能實驗【推論】

硬體目標建議：**Steam Deck（LCD，1280×800）60 fps** 為主要基準；另找一台內顯筆電（低階）與一台桌機（高更新率螢幕）對照。每個實驗記錄 Godot 版本、renderer、日期、平均與 1% low 幀時間，並分開量 sim 與 draw 的毫秒數。

| 編號 | 實驗 | 變因 | 要回答的問題 |
|---|---|---|---|
| E1 | 純繪製：`_draw()` 迴圈畫 N 個 sprite（單一 atlas、`draw_texture_rect_region`） | N＝1k／2k／5k／10k；Compatibility vs Forward+ | 現行繪製法的上限在哪 |
| E2 | 同上改 MultiMeshInstance2D（`buffer` 一次上傳、custom data 選 frame、依 y 排序） | 同上 | MultiMesh 值不值得換；y 排序成本 |
| E3 | 純模擬：追逐＋分離＋命中判定 | Dictionary vs SoA Packed 陣列 vs 有型別 class；有無 uniform grid；N 同上 | GDScript 模擬每幀能負擔幾隻 |
| E4 | E3 的熱迴圈用 `WorkerThreadPool` 分批 | 執行緒數 | 多執行緒在 GDScript 資料陣列上的實際收益 |
| E5 | E3 的核心改寫成 GDExtension（C++ 或 Rust）或 C# | — | 只有 E3／E4 達不到目標才做；量出倍數 |
| E6 | 光照 shader 成本 | 光源數 16／32／64；1280×800／1080p／4K；全解析度 vs 半解析度 | Deck 上能留幾盞光 |
| E7 | 傷害數字與掉落物 | 每秒 200／500 個數字；2k 顆寶石 | 字型繪製 vs 數字 sprite |
| E8 | CJK 字型 | 3 種字級×繁中 UI 全字串；首次顯示卡頓與記憶體 | 是否需預先產生字形或 MSDF |
| E9 | 匯出驗證 | Windows 匯出檔防毒掃描；Deck 上 Proton vs 原生 Linux；GodotSteam overlay／成就／Auto-Cloud | 上架管線是否通 |
| E10 | 最壞情況場景 | 設計上限的敵人＋子彈＋特效同時存在 60 秒 | 幀時間尖峰與記憶體成長 |

---

## （a）矛盾與不確定

1. **HoT 的起始引擎版本**：任務線索稱「先 Godot 3.5、後移到 4」；搜尋到的官方資料（Godot 4.1 beta 1 文章）說 EA 上市時用的是 Godot 4.0，patch note 顯示 4.1.4→4.2→4.3。沒有找到任何 3.5 的證據；原型期是否用過 3.x 未知。https://godotengine.org/article/dev-snapshot-godot-4-1-beta-1/ ；https://steamdb.info/patchnotes/12959908/
2. **HoT「搬到 C++＋獨立執行緒」**：只在一次搜尋摘要中出現（歸於 FullCleared 訪談）；針對同一篇的第二次查詢，摘要沒有再出現該段。需開原文確認。https://fullcleared.com/features/inside-halls-of-torment-an-interview-with-chasing-carrots/
3. **HoT 是否有 Switch 版**：Gamepressure 標題寫「Xbox, PS5 and Switch」，維基平台列表無 Switch。https://www.gamepressure.com/newsroom/halls-of-torment-console-release-xbox-ps5-and-switch/z15a65 ；https://en.wikipedia.org/wiki/Halls_of_Torment
4. **Brotato 的 Godot 版本**：模組指南說 3.5→3.5.3；另一摘要說有 patch 更新到 3.6.1（出處不明確）。較可能是時間先後而非矛盾。
5. **Brotato 合作人數**：Switch 版 2 人、Switch 2 版 4 人（Evil Empire 貼文）；PC 版人數本次未取得來源（記憶為 4 人）。
6. **Brotato 銷量**：EA 期間 100 萬 vs 2025 年累計 1,000 萬——期間不同，且後者來源品質低。
7. **Godot 4.7.2 發布日**：官方頁 2026-08-18；部分媒體寫 08-21／08-22（應為報導日）。
8. **Godot 4.8 進度**：官方已有 RC 1（11-27）與 RC 2；另有第三方網站仍稱 beta 4（資訊過時）。
10. **（第二輪）主機成本**：第 9 節舊稿以「W4 年費」為前提；2026-12-04 起 W4 Consoles 捐給 Godot Foundation、2027 年免費，各媒體對先支援哪些平台說法不一（PS5／Xbox 先、Switch 後 vs Switch 仍開發中）。https://godotengine.org/article/godot-foundation-receives-donation-of-console-porting-technology-from-w4-games
11. **（第二輪）4.7 日期**：第一輪摘要未含日期；本輪 digitalproduction 為 2026-06-23 報導、與 Phoronix／80.lv 一致，但官方 release page 日期未直接看到。
12. **（第二輪）效能數字皆為推銷者自測**（forum 146378、146090），且條件（無牆碰撞、不含繪製、版本不同）各異，不可互相比較。
13. **（第二輪）ConfigFile 安全性**：GDQuest 視為有風險，論壇意見不一；官方文件頁本輪未取得。
14. **（第二輪）GodotSteam 4.7 相容**：只來自第三方 Codeberg 分支相容表。
9. **HoT 主機版由誰做**：維基列 Chasing Carrots 為開發與發行；W4 稱使用其 W4 Consoles 技術——兩者相容（自行移植、使用 W4 的匯出方案），但 W4 是否另有提供移植服務未知。

## （b）查不到的項目

原因多為「搜尋額度用盡，未能搜尋」，少數為「搜尋過但摘要沒有」。

- Brotato：敵人／子彈實作方式、是否 pooling、敵人數上限與效能天花板的官方說法；Gervraud 對 Godot 優缺點的原話；Seaven／Erabit 的移植技術與條件；Evil Empire 是否升級引擎。（搜尋過，摘要沒有）
- HoT：C++ 是 GDExtension 還是 engine module；哪些系統多執行緒；實際同屏敵人數；GodotFest 演講內容細節；手機／主機移植的技術細節。（搜尋過，摘要沒有；原頁打不開）
- 2023–2026 其他 Godot 商業遊戲的技術筆記；**Godot 4 製作的彈幕天堂遊戲清單與敵人數**。（未能搜尋）
- 所有效能數字：節點數上限、MultiMesh／`_draw()` 的 sprite 數、GDScript／C#／GDExtension 基準倍數、Steam Deck 幀率。（未能搜尋）
- Godot 4.7 的完整功能與發布日、4.8 新功能、與 2D 群怪相關的 open issue。（部分搜尋，摘要沒有）
- GodotSteam 現行版本與相容性、Steam Deck Verified 最新條文、Godot 的 overlay／launcher 問題現況、Windows 防毒誤判現況與簽章成本、當機回報工具現況。（未能搜尋）
- 存檔與雲端衝突的實例；在地化工具的新版變更；CJK 字型 atlas 記憶體數字。（未能搜尋）
- W4 Consoles 與各移植商的價格／條款；「Stray Fawn 移植 Dome Keeper」線索。（未能搜尋）
- Godot 4 群怪遊戲的線上合作實例。（未能搜尋）

**第二輪後仍查不到**：Vital Shell／Cozy Space Survivors 的引擎與敵人數；HoT 演講原文與 C++ 範圍；Gervraud 原話；獨立 10k 級基準；GDScript／C#／GDExtension 倍數；Deck 上 Compatibility vs Forward+；2D shader 首次編譯卡頓；CJK atlas 記憶體與 Noto／Source Han 授權；Godot 官方 CSV／PO 文件；第三方移植商價格；Godot 群怪線上合作實例；簽章費用。（第 22–27 次搜尋被額度拒絕，原本要查：4.4 2D batching、Servers 文件、typed GDScript、shader baker、i18n 文件、Noto 授權。）

### 優先查證清單（若有後續搜尋額度，建議依序補）
1. Godot 4 彈幕天堂實例與同屏敵人數；MultiMesh／RenderingServer／`_draw()` 的第三方基準。
2. HoT GodotFest 2025 演講內容（C++ 範圍、執行緒、節點結構）與 FullCleared／W4 訪談原文。
3. Brotato showcase 訪談原文與 `blobfish.dev` 文章；反編譯結構的公開說明。
4. GodotSteam 文件現況（GDExtension 版本對應、Auto-Cloud 教學、Deck 注意事項）與 Valve Deck 相容性條文。
5. Godot 4.4／4.5／4.6／4.7 release notes 中 2D batching、shader baker、在地化的原文。
6. W4 Consoles 定價頁與 Godot 官方 consoles 文件。

## （c）對本專案的含意（推論）

1. **先定規模，再定技術。** 兩個 Godot 標竿走的是不同路：Brotato＝節點＋GDScript＋百位數敵人；HoT＝Godot 4＋C++／執行緒＋上千敵人，且仍會 lag。本專案（巨獸＋塔防＋倖存者）若把「同屏 300–800 隻＋設計上的清屏節奏」當目標，純 GDScript 資料陣列有機會達成；若要 3,000 隻以上，應預期需要 MultiMesh 與 GDExtension。這個判斷必須用第 13 節 E1–E3 的實測取代。
2. **原型的方向是對的，寫法要換。** 「資料陣列＋單一繪製節點」與官方 Bullet Shower demo、官方 Server／MultiMesh 文件同一思路（記憶，未查證），不需要改成每怪一節點；但要把 Dictionary 改成有型別的 SoA、加 uniform grid、消除每幀 `duplicate()`／`erase()`、把貼圖併成 atlas。
3. **現在就該做、成本最低的三件事**：拆檔（sim／render／data／ui）並全面靜態型別；固定步長＋種子化 RNG；內嵌 CJK 字型與手把輸入。這三件同時服務效能、測試、Deck Verified、日後移植與 AI agent 協作。
4. **版本策略**：留在 4.7.x，等 4.8 出到第 1–2 個維護版再升；上市前鎖版。
5. **上架組合**：GodotSteam（GDExtension）＋Steam Auto-Cloud＋JSON 版本化存檔＋Windows 單一版本先靠 Proton 驗 Deck；不做 PCK 加密。（依據多為記憶，需查證後定案）
6. **不要在 1.0 做線上合作**；本地合作＋Remote Play Together 是 Brotato 已驗證的低成本路線（PC 於上市一年多後才以免費更新加入）。
7. **主機／手機**：兩個標竿都把手機交給 Erabit、主機交給移植商或用 W4 Consoles；現階段只需避免把自己鎖死（手把全操作、乾淨的資源載入、節制地使用原生擴充）。
9. **（第二輪新增）** 主機：2027 年 Godot Foundation 版 W4 Consoles 免費，開發期不必付 W4 年費，等 2027 公布細節再決定；GodotSteam 要鎖定與 Godot 版本相符的 GDExtension 版（4.7 需 ≥4.20，待對官方確認），升級引擎＝同時升級 GodotSteam；Deck 的字級下限 9 px／建議 12 px 與「全手把」是 UI 設計的硬約束；Auto-Cloud 的 root 不要依 OS 分設；存檔只用 JSON；防毒誤報靠簽章＋Steam 發行（軼事）。
10. **（第二輪新增）** 目前能引用的「千隻級」證據只有推銷者自測（4,000 隻 12.5 ms，4.3，無牆碰撞、不含繪製）；本專案有地形／河流／岩石查詢與光照 shader，預算必須自己量。
8. **本筆記的可信度不均**：第 1–3 節可直接引用（註明為搜尋摘要）；第 4–12 節在補查之前只能當「待驗證的工作假設」。
