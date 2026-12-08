# 巨獸背上（原型）

Godot 4.7.2 的 2D roguelite 塔防原型。

故事背景「黑潮紀元」：黑潮每晚吞沒大地，倖存的人住在巨獸背上不斷遷徙。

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
## 執行
雙擊 `開始遊戲.cmd`，或用 Godot 開啟 `project.godot` 後按 F5。

## 操作
- 開局按 1/2/3 選角色，WASD 移動，空白鍵放技能
- 站在樹或石頭旁不動就會採集
- 白天靠近堡壘按 E 上甲板建造（時間暫停）：走到格子按 1 箭塔、2 砲塔、3 商人屋、4 弓手屋、5 兵營，F 升級主堡
- 商人屋旁按 Z/X/C 交易；走下樓梯或按 E 回地面
- 結束後按 R 重來

## 兩人協作規則
1. 開始改之前：`git pull`
2. 改完：`git add -A`、`git commit -m "改了什麼"`、`git push`
3. 兩人不要同時改同一個檔案（目前遊戲邏輯都在 `main.gd`），先講好。
