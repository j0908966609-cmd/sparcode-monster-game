# 巨獸背上（原型）

Godot 4.7.2 的 2D roguelite 塔防原型。

## 第一次安裝（Windows PowerShell）
```
winget install -e --id GodotEngine.GodotEngine
winget install -e --id Git.Git
git clone https://github.com/j0908966609-cmd/sparcode-monster-game.git
```
## 執行
雙擊 `開始遊戲.cmd`，或用 Godot 開啟 `project.godot` 後按 F5。

## 兩人協作規則
1. 開始改之前：`git pull`
2. 改完：`git add -A`、`git commit -m "改了什麼"`、`git push`
3. 兩人不要同時改同一個檔案（目前遊戲邏輯都在 `main.gd`），先講好。
