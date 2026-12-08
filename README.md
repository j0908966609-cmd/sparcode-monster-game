# 巨獸背上（原型）

Godot 4.7.2 的 2D roguelite 塔防原型。

故事背景「黑潮紀元」：黑潮每晚吞沒大地，倖存的人住在巨獸背上不斷遷徙。

## 製作企劃書（開工前先讀）
- [`docs/製作企劃書.md`](docs/製作企劃書.md)：製作流程、分工、協作方式、機制、美術與音效規格。接下來兩週要做的事在第 12 節。
- [`docs/決策紀錄.md`](docs/決策紀錄.md)：已確認與提議中的決策。
- [`AGENTS.md`](AGENTS.md)：AI Agent 的工作規則（Claude Code 會透過 `CLAUDE.md` 自動讀取）。

## 研發參考文件（做設計、定價、行銷決策前先查）
- 主報告：[`reports/倖存者類遊戲 Steam 市場與設計研究.md`](reports/倖存者類遊戲%20Steam%20市場與設計研究.md)（2026-12-08）。開頭有結論摘要與「要決定什麼 → 看哪些編號」對照表；引用時用報告裡的固定編號（F-…、R-…、U-…、V-…）。
- 原始研究筆記：`research_notes/倖存者類遊戲 Steam 市場與設計研究/`（12 份，每份開頭有決策摘要）。
- 報告的數字都來自搜尋結果摘要，沒有對照原始頁面；拿數字做重大決定前請先開連結核對。
- 報告對目前原型的判斷是「修改」（見 R-01）：這是建議，程式碼尚未依此調整。

## 第一次安裝（Windows PowerShell）
```
winget install -e --id GodotEngine.GodotEngine
winget install -e --id Git.Git
git clone https://github.com/j0908966609-cmd/sparcode-monster-game.git
```
安裝後打開 Godot 確認版本是 4.7.x；若 winget 裝到更新的版本，改從 Godot 官網的舊版下載頁安裝 4.7.2（兩人必須同版本，見決策紀錄 D-005）。

## 第一次安裝（Mac 終端機）
```
brew install --cask godot
xcode-select --install
git clone https://github.com/j0908966609-cmd/sparcode-monster-game.git
```
## 執行
Windows 雙擊 `開始遊戲.cmd`，Mac 雙擊 `開始遊戲.command`。
也可以用 Godot 開啟 `project.godot` 後按 F5（Mac 是 ⌘B）。

## 操作
- 開局按 1/2/3 選角色，WASD 移動，空白鍵放技能
- 站在樹或石頭旁不動就會採集
- 白天靠近堡壘按 E 上甲板建造（時間暫停）：走到格子按 1 箭塔、2 砲塔、3 商人屋、4 弓手屋、5 兵營，F 升級主堡
- 商人屋旁按 Z/X/C 交易；走下樓梯或按 E 回地面
- 結束後按 R 重來

## 兩人協作規則
改用企劃書第 9 節的流程：每個任務開分支（`a/…` 或 `b/…`）、開 Pull Request，由另一位成員執行遊戲後合併，不直接推到 `main`。G1 之前 `main.gd` 只由企劃書 8.2 指定的人修改。
