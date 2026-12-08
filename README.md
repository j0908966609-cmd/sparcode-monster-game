# 巨獸背上（原型）

Godot 4.7.2 的 2D roguelite 塔防原型。

故事背景「黑潮紀元」：黑潮每晚吞沒大地，倖存的人住在巨獸背上不斷遷徙。

## 第一次安裝（Windows PowerShell）
```
winget install -e --id GodotEngine.GodotEngine
winget install -e --id Git.Git
git clone https://github.com/j0908966609-cmd/sparcode-monster-game.git
```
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
- 白天靠近巨獸按 E 上龜背建造（時間暫停）：走到格子按 1 箭塔、2 砲塔、3 商人屋、4 弓手屋、5 兵營，F 升級主堡
- 商人屋旁按 Z/X/C 交易；走下樓梯或按 E 回地面
- 結束後按 R 重來

## 兩人協作規則
1. 開始改之前：`git pull`
2. 改完：`git add -A`、`git commit -m "改了什麼"`、`git push`
3. 兩人不要同時改同一個檔案（目前遊戲邏輯都在 `main.gd`），先講好。
