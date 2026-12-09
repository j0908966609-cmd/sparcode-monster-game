# 多人（Remote Play Together）與 Mac 發行：官方資料核對

- 查詢日期：2026-12-09（下面每一條的連結都是這天查的）
- 目的：替 D-019（提議中）和立案結論 §9「macOS 版可能要簽署公證、約 US$99/年，未查證」補上官方資料。**只陳述事實與風險，不代替成員決定 D-019。**
- 分類：
  - **已確認**：官方頁面上有寫，附原文重點。
  - **推測**：官方沒有直接寫，是從官方資料推出來的，或來源不是官方。實作前要自己測。
  - **未查到**：找過官方來源，沒有寫，或頁面打不開。
- Godot 文件：docs.godotengine.org 的 `stable` 目前是 4.7 系列（側欄已有「Upgrading from Godot 4.6 to Godot 4.7」）。因為網站頁面太長、工具讀不完，內容是對照官方文件原始檔 `godotengine/godot-docs` 的 `4.7` 分支、和引擎 `godotengine/godot` 的 `4.7` 分支的類別說明核對的（網站就是用這兩份產生的）。專案用 Godot 4.7.2（D-015）。

---

## 1. Steam Remote Play Together

### 已確認

| # | 事實 | 官方來源（2026-12-09） |
|---|---|---|
| 1-1 | 只有主機要擁有並安裝遊戲，其他人透過串流連進來：「Only the host needs to own and install the game」 | [Steamworks：Steam Remote Play](https://partner.steamgames.com/doc/features/remoteplay) |
| 1-2 | 商店頁列了「Local Multiplayer」「Local Co-op」或「Shared/Split Screen」功能的遊戲，**會自動開啟** Remote Play Together；開發者也可以自己開或關 | 同上 |
| 1-3 | 商店頁標籤：在合作夥伴網站 Store Page admin 的 **Basic Info** 區勾選對應的功能方塊（手機、平板、電視、Remote Play Together），勾了才會出現在相關的搜尋 | 同上 |
| 1-4 | **不需要整合 SDK**：玩家可以從 Steam 疊加介面（overlay）邀請朋友。想在遊戲內做邀請按鈕，才需要用 `ISteamRemotePlay::BSendRemotePlayTogetherInvite` | 同上；[ISteamRemotePlay 介面](https://partner.steamgames.com/doc/api/ISteamRemotePlay) |
| 1-5 | Steam 疊加介面不需要遊戲做任何事，會自動掛在從 Steam 啟動的遊戲上；支援 DirectX、OpenGL、Metal、Vulkan；軟體算圖的遊戲沒有 overlay；macOS 10.15 起要在建置加 entitlements | [Steamworks：Steam Overlay](https://partner.steamgames.com/doc/features/overlay) |
| 1-6 | 人數：「up to four players — or even more with fast connections」（最多 4 人，網路快可以更多） | [Steam 商店：Remote Play 介紹頁](https://store.steampowered.com/remoteplay) |
| 1-7 | 輸入：每個人用自己的手把；主機可以分享或限制鍵盤滑鼠（「You can share — or limit access to — the keyboard and mouse」） | 同上 |
| 1-8 | 訪客可以用手機或平板（Steam Chat app → Steam Link app）加入；頁面寫有「cross-platform play」，遊戲本身不支援訪客的系統也可以 | 同上 |
| 1-9 | 不支援 VR | 同上 |
| 1-10 | API 預設把遠端玩家的鍵盤滑鼠**合併到本機輸入**；要分開讀取，要呼叫 `BEnableRemotePlayTogetherDirectInput` 再用 `GetInput`（這是 Steamworks SDK 的功能） | [ISteamRemotePlay 介面](https://partner.steamgames.com/doc/api/ISteamRemotePlay) |

### 推測

- **鍵盤分兩人會互相干擾**（依 1-7、1-10 推測）：遠端訪客的鍵盤預設會變成主機鍵盤的按鍵。如果同螢幕設計是「P1 用 WASD、P2 用方向鍵」，遠端訪客按 WASD 就會動到 P1。比較穩的做法是遠端訪客用手把，或主機在 Remote Play 視窗限制訪客的鍵盤。要實測。
- **遠端訪客的手把在遊戲裡看起來是一般手把**：官方頁只寫「每個人用自己的手把」，沒寫遊戲端收到的是什麼裝置。推測遊戲只要支援「多個手把各控制一個玩家」就能用。要實測。
- **Godot 不接 Steamworks SDK 也能用 Remote Play Together**（依 1-4、1-5 推測）：從 Steam 啟動時 overlay 會自動掛上，邀請從 overlay 或好友清單發。遊戲內邀請按鈕、分開讀取遠端鍵盤，需要 SDK；Godot 官方沒有內建 Steamworks，要用第三方擴充（例如 GodotSteam，這次沒有核對）。另外 overlay 頁說開發中測試時要先呼叫 `SteamAPI_Init`，所以**沒接 SDK 時，可能要上傳到 Steam、從 Steam 啟動才能測**。
- 社群回報（**不是官方**）：Steam 社群的 Remote Play 群組有使用者回報 Mac 當主機的問題（[2018 年 Mojave 不能當主機](https://steamcommunity.com/groups/homestream/discussions/0/1743352529782198260)、[2022 年 M1 Mac 當 Remote Play Together 主機時訪客卡住](https://steamcommunity.com/groups/homestream/discussions/1/3198118671858905314)）。年代很舊，不能代表現在，只表示 Mac 主機要實測。

### 未查到

- **Mac 能不能當 Remote Play Together 主機**：官方 Steamworks 頁和商店頁都沒寫主機要什麼系統。Steam 客服 FAQ（help.steampowered.com）頁面在這次的工具裡讀不到內容，沒有核對。
- **Steam Deck 當主機**：商店頁沒提 Steam Deck。
- **延遲、畫質、頻寬的數字**：商店頁只寫「within milliseconds using a fast internet connection」，沒有數字或建議頻寬。
- Steamworks 頁本身沒寫人數上限；「最多 4 人」只出現在商店介紹頁。

---

## 2. Godot 4 的本地多人輸入

### 已確認

| # | 事實 | 官方來源（2026-12-09） |
|---|---|---|
| 2-1 | 每個輸入事件都有 `InputEvent.device`（裝置編號），可以用來分辨是哪個手把 | [InputEvent 類別](https://docs.godotengine.org/en/stable/classes/class_inputevent.html) |
| 2-2 | **Godot 4.7 起**，鍵盤和滑鼠的裝置編號從 `0` 改成 `InputEvent.DEVICE_ID_KEYBOARD`（16）和 `DEVICE_ID_MOUSE`（32），原因是「some joypads may use 0 as their ID」。也就是 4.7 起鍵盤不會再和第一個手把撞編號 | [升級到 Godot 4.7：Input](https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.7.html)；[InputEvent 類別](https://docs.godotengine.org/en/stable/classes/class_inputevent.html) |
| 2-3 | `Input.get_connected_joypads()` 回傳目前所有手把的編號；**重開遊戲後順序不保證相同**（「Joypads are registered in the order they are discovered」）。手把插拔會發出 `joy_connection_changed(device, connected)` 訊號 | [Input 類別](https://docs.godotengine.org/en/stable/classes/class_input.html) |
| 2-4 | 可以直接讀指定手把：`Input.get_joy_axis(device, axis)`；`get_joy_info(device)` 在 Windows／Linux／macOS 會帶 `steam_input_index`（如果是 Steam Input 裝置） | 同上 |
| 2-5 | 建議用「輸入動作」（Project Settings 的 Input Map）而不是寫死按鍵，這樣鍵盤和手把可以共用同一段程式；也可以用 `InputMap` 在程式裡新增動作和綁定 | [控制器、手把與搖桿](https://docs.godotengine.org/en/stable/tutorials/inputs/controllers_gamepads_joysticks.html)；[使用 InputEvent：InputMap](https://docs.godotengine.org/en/stable/tutorials/inputs/inputevent.html) |
| 2-6 | Godot 4.5 起，Windows／macOS／Linux 的手把支援改用 SDL 3 | [控制器、手把與搖桿](https://docs.godotengine.org/en/stable/tutorials/inputs/controllers_gamepads_joysticks.html) |
| 2-7 | **Windows 上同時最多 4 個手把**（XInput 的限制），多的會被忽略 | 同上（Troubleshooting） |
| 2-8 | 手把輸入連沒有焦點的視窗都收得到；可以用 `ignore_joypad_on_unfocused_application` 關掉 | 同上（Window focus） |
| 2-9 | 手把搖桿要設死區（預設 0.5，可每個動作調整；`get_vector()` 第 5 個參數） | 同上（Dead zone） |
| 2-10 | Godot 官方範例專案「Split Screen Input」示範本地多人：多個 Viewport 共用同一個世界、所有分割畫面共用同一組動作、**依手把裝置編號和專用鍵盤按鍵把輸入分給不同玩家**、每個玩家可調按鍵，使用 Compatibility 渲染器 | [godot-demo-projects：split_screen_input](https://github.com/godotengine/godot-demo-projects/tree/master/viewport/split_screen_input) |

### 官方做法摘要（依上表整理）

1. 把移動、蓋塔等操作改成 Input Map 動作，不寫死按鍵。
2. 每個玩家綁一個「裝置」：手把用 `device` 編號分；鍵盤兩人分用時，用不同的按鍵分（例如 P1 WASD、P2 方向鍵），因為兩人共用同一個鍵盤裝置編號。
3. 監聽 `joy_connection_changed` 處理中途插拔；不要假設手把編號固定。
4. 同螢幕（不分割畫面）的話只要一個鏡頭；分割畫面才需要範例裡的多個 Viewport。

### 推測

- 官方文件**沒有本地多人的專章**，上面的做法是從類別說明和官方範例專案整理的。
- 本專案現況（2026-12-09 的 `main`）：`game.gd` 直接讀 WASD／方向鍵和 1～4 數字鍵，沒有用 Input Map，也沒有手把支援；而且 WASD 和方向鍵目前都控制同一隻英雄。做 2 人要先把輸入改成「每個玩家一組動作＋綁定裝置」，並加手把支援。

### 未查到

- Godot 官方文件沒寫 Steam Remote Play Together 遠端訪客的手把在 Godot 裡會怎麼出現（編號、名稱）。

---

## 3. macOS：Steam 上架、簽署與公證

### 已確認

| # | 事實 | 官方來源（2026-12-09） |
|---|---|---|
| 3-1 | **Steam 要求新的 macOS 應用程式要 64 位元並經 Apple 公證**：「Starting October 14th, 2019 Steam will require all new macOS Applications to be 64-bit and notarized by Apple.」公證後要在 Steamworks 勾「App Bundles Are Notarized」，並勾「macOS -> 64 Bit Binaries Included」 | [Steamworks：平台（macOS）](https://partner.steamgames.com/doc/store/application/platforms) |
| 3-2 | 同一頁：macOS 10.15 要加 `com.apple.security.cs.disable-library-validation` 和 `com.apple.security.cs.allow-dyld-environment-variables` 兩個 entitlement；Steam 目前不相容 `com.apple.security.app-sandbox` | 同上 |
| 3-3 | 公證的前提是用 **Developer ID** 憑證簽署（不能用 ad hoc 或開發用憑證），並開啟 Hardened Runtime、加安全時間戳記；macOS 10.15 起，2019/6/1 之後建置、用 Developer ID 發布的軟體都必須公證。Mac App Store 的軟體不用另外公證 | [Apple：Notarizing macOS software before distribution](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution) |
| 3-4 | **Developer ID 憑證只發給 Apple Developer Program（或 Enterprise Program）的成員** | [Apple：Developer ID certificate](https://developer.apple.com/help/glossary/developer-id-certificate/)；[Apple：Distributing software on macOS](https://developer.apple.com/macos/distribution/) |
| 3-5 | **Apple Developer Program 年費**：「99 USD per membership year, or in local currency where available」 | [Apple：Membership Details](https://developer.apple.com/programs/whats-included/) |
| 3-6 | Godot 匯出 macOS 的簽署公證流程：**要公證就一定要有 Apple Developer ID 憑證**。在 Mac 上匯出：裝 Xcode 指令列工具，Codesign 選 `Xcode codesign` 並填憑證名稱；Notarization 選 `Xcode notarytool`、**關掉 Debugging entitlement**、填 Apple ID＋App 專用密碼或 App Store Connect API 金鑰；完成後 staple。在 Windows／Linux 匯出：用 `rcodesign`，簽署要 PKCS #12 憑證檔，公證要 App Store Connect API 金鑰 | [Godot：Exporting for macOS](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_macos.html) |
| 3-7 | 沒有 Developer ID 憑證時，Godot 可以選 `Built-in (ad-hoc only)` 簽署、公證選 Disabled；但「沒有簽署和公證的匯出，如果從未知來源下載，會被 Gatekeeper 擋下」，玩家要手動到系統設定「強制打開」或下指令 | 同上；[Godot：Running Godot apps on macOS](https://docs.godotengine.org/en/stable/tutorials/export/running_on_macos.html) |
| 3-8 | Godot 匯出的 macOS 是 Universal 2（Intel＋Apple Silicon 同一個檔）；**在 Windows 匯出的 `.app` 會少執行權限、在 Mac 上跑不起來**，匯出成 `.zip` 則沒有這個問題 | [Godot：Exporting for macOS](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_macos.html) |
| 3-9 | 使用 GDExtension 擴充（例如 Steamworks 的第三方擴充）或 ad hoc 簽署時，要開 `Disable Library Validation` entitlement | 同上 |

結論鏈（每一環都有官方來源）：Steam 上架 Mac 版要公證（3-1）→ 公證要 Developer ID 簽署（3-3）→ Developer ID 只發給 Apple Developer Program 成員（3-4）→ 年費 US$99（3-5）。**所以立案結論 §9 那句「可能要、約 US$99/年」可以改成「要」與「US$99/年」**（改不改由成員決定，本文件不改立案結論）。

### 推測

- **替代方案：先不出 Mac 版**。Steamworks 的平台頁是以勾選「Supported Operating Systems」的方式標平台，推測可以先只勾 Windows、之後再加 Mac。但官方頁沒有寫「發售後再加平台」的流程或限制，要實際在 Steamworks 後台確認。不出 Mac 版會和 D-015「發售也上架兩個平台」不同，要另外決定。
- **只用 ad hoc 簽署上架 Mac 版不符合 3-1 的規定**，不是可行的替代。
- 年費以新台幣計價要看 Apple 在台灣的當地價格（未查到）。粗看 US$99 和 D-008 估的「必要支出約新台幣 3,000–5,000 元」差不多大，會吃掉一部分預算，**而且是每年都要付**（只要還想更新 Mac 版）。
- Steamworks 平台頁寫「officially supports Intel Mac, OS X version 10.11」、沒提 Apple Silicon，看起來是舊內容；Godot 匯出的 Universal 2 檔已包含 Apple Silicon，影響應該不大，但頁面內容可能沒更新。

### 未查到

- Apple 的報名頁（[Become a member](https://developer.apple.com/programs/enroll/)）這次讀取失敗，沒核對「個人／組織」報名條件（例如組織需不需要 D-U-N-S 編號、個人帳號在 Mac 版上顯示誰的名字）和費用減免。因為 D-009 是「工作室登記前由成員一當 Steamworks 簽約人」，Apple 帳號用個人還是組織名義，報名前要再查。
- Steam 有沒有其他 Mac 版審查項目（例如商店頁 Mac 系統需求的格式），這次沒查。

---

## 4. Steam Deck 相容性

### 已確認

| # | 事實 | 官方來源（2026-12-09） |
|---|---|---|
| 4-1 | 分類：Verified（全部通過）、Playable（能玩但玩家要手動調整）、Unsupported、Unknown（還沒審） | [Steamworks：Steam Deck 相容性審查](https://partner.steamgames.com/doc/steamdeck/compat) |
| 4-2 | Verified 的輸入要求：必須支援 Steam Deck 的實體控制；**預設的手把設定要能玩到所有內容**；**玩家不用改任何遊戲內設定**就能用手把 | 同上 |
| 4-3 | 畫面上的按鍵圖示要和正在用的輸入一致（Deck、Steam 控制器或 Xbox 圖示）；不是正在用鍵盤滑鼠時不要顯示鍵盤滑鼠圖示；官方「強烈建議」用 SteamInput API 自動顯示正確圖示 | 同上 |
| 4-4 | 要輸入文字時，要嘛用 Steamworks API 開螢幕鍵盤，要嘛自己做只用手把就能輸入的介面 | 同上 |
| 4-5 | 畫面：要跑在 Deck 支援的解析度，建議 1280x800（優先）或 1280x720；**最小字在 1280x800 下不能小於 9 像素高** | 同上 |
| 4-6 | 效能：預設設定在 Deck 上 800p 要有 30fps | 同上 |
| 4-7 | 沒有原生 Linux 版的遊戲用 Proton 跑 | 同上 |
| 4-8 | 審查：符合條件的可能自動審；也可以在 app 頁的 Technical Tools 用「Steam Hardware Compatibility Review」申請（開放範圍逐步擴大）；**要先通過一般的建置審查** | 同上 |
| 4-9 | 同一頁也列了 Steam Machine 的要求（要支援 Steam Controller 輸入，1080p 30fps） | 同上 |

### 推測

- Verified 只要求「單人用 Deck 實體控制能玩完全部內容」；同螢幕 2 人時，第二人要接外接手把或藍牙手把（推測，頁面沒寫）。
- 現在的操作是鍵盤（WASD、數字鍵、Esc），**要拿 Verified 一定要先做完整手把支援和手把圖示**；這份工作和同螢幕 2 人要做的「多手把輸入」大部分重疊。

### 未查到

- 相容性審查頁**沒有提到本地多人、多個手把、外接手把或 Remote Play**。

---

## 對 D-019 的影響

以下只列事實與風險，D-019 要不要確認、範圍怎麼定，由兩位成員決定。

**Remote Play Together 本身的工作量**
- 依官方資料，Steam 端幾乎不用寫程式：商店頁勾「Local Co-op」等功能就會自動開啟 Remote Play Together，邀請從 Steam 疊加介面發，**只有主機要買遊戲**（1-1～1-4）。
- 真正的工作量在「同螢幕 2 人」本身：專案目前只有一隻英雄、寫死的鍵盤按鍵、沒有手把支援（§2 推測）。要改成每個玩家一組 Input Map 動作、依手把 `device` 編號分玩家、處理手把插拔（2-1～2-5、2-10）。Godot 4.7 起鍵盤不再和第一個手把撞編號（2-2），對「一人鍵盤、一人手把」有利。
- 遊戲內邀請按鈕、分開讀取遠端訪客的鍵盤，需要 Steamworks SDK，Godot 要靠第三方擴充（1-10、§1 推測）；不做這兩件事就不需要。

**限制與風險**
- **遠端訪客的鍵盤預設會併入主機鍵盤**（1-10）。如果 2 人設計依賴「同一個鍵盤分兩半」，遠端時會互相干擾；遠端玩法實際上比較依賴手把（§1 推測）。
- **4 人上限**：Remote Play Together 商店頁寫最多 4 人（網路快可以更多）（1-6）；Godot 在 Windows 同時最多 4 個手把（2-7）。D-019「程式架構預留到 4 人」剛好在這兩個上限內；4 人都用手把時已經到 Windows 的上限，多接的第 5 個手把會被忽略。
- **Mac 當主機未查到官方說法**，社群有舊的問題回報（§1 推測）。成員一用 Mac，若由 Mac 開房，要實測；或預設由 Windows 開房。
- **延遲、畫質沒有官方數字**（§1 未查到）。這是串流，主機的上傳頻寬會影響訪客畫面；倖存者類畫面怪物多、動作快，畫質和延遲要實測（推測）。
- **測試**：沒接 Steamworks SDK 時，可能要把建置上傳到 Steam、從 Steam 啟動才能測 Remote Play Together（§1 推測），不能只在 Godot 編輯器裡測。
- **和 Steam Deck 的關係**：Deck Verified 本來就要求完整手把支援與正確的手把圖示（4-2、4-3）。同螢幕多人要做的多手把輸入和 Deck 要做的手把支援大部分重疊，但手把圖示、UI 能只用手把操作（例如城鎮點建築）是另外的工作。

**Mac 版（立案結論 §9）**
- 依官方資料，**Steam 上架 Mac 版必須經 Apple 公證**，因此必須加入 Apple Developer Program，**每年 US$99**（3-1～3-5）。這不是 D-019 的範圍，但會影響 D-008 預算與 D-015 雙平台的決定。
- 匯出公證版要關掉 Debugging entitlement、開 Hardened Runtime；若之後用 Steamworks 第三方擴充，還要開 Disable Library Validation（3-2、3-6、3-9）。從 Windows 匯出 Mac 版時要用 `.zip`，`.app` 會跑不起來（3-8）。
