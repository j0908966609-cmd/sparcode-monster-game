# 巨獸背上（暫定）

兩人兼職開發的 Steam 遊戲專案。

## 目前狀態：原型製作中

第一版原型可以玩了：全部用色塊代替美術，素材包到位後再換。

### 怎麼玩
- Mac：雙擊 `開始遊戲.command`
- Windows：雙擊 `開始遊戲.cmd`
- 兩人都要用 Godot 4.7.2

### 操作
- WASD 移動，武器自動攻擊
- 白天靠近發光的晶簇會敲碎它，撿到的養分回到巨獸身邊自動存進去
- 走到巨獸背上的圓圈（塔位），按 1 蓋箭塔、2 蓋砲塔；已經有塔時按 1 或 2 升級
- 升級時按 1、2、3 選一個
- 戰鬥中按 Esc 暫停；主選單和暫停選單都能進「設定」調音量、切全螢幕
- 撐過 5 個夜晚就贏，巨獸倒下就輸，結束後按 Enter 回主選單
- 一局結束會拿到獸骨（看撐過幾天、殺了多少怪），在主選單的「養成」用滑鼠（或方向鍵加 Enter）買永久強化，下一局開始生效；進度存在本機

### 測試
```
godot --headless --path . -s tests/run_tests.gd
```
（Mac 把 `godot` 換成 `/Applications/Godot.app/Contents/MacOS/Godot`；Windows 換成 Godot 的 console 執行檔路徑）

每個 PR 在 GitHub 上也會自動跑一次（`.github/workflows/test.yml`），紅燈不要合併。

### 一起改程式
兩人都可以改任何功能，流程見 [`docs/協作流程.md`](docs/協作流程.md)（裡面也有每個檔案放什麼）。
誰在做什麼、有沒有衝突、合併了什麼：雙擊 `看進度.command`（Mac）或 `看進度.cmd`（Windows）打開進度網頁。
網頁上可以直接試玩 main 最新的版本（瀏覽器開，不用裝 Godot）。
找不到檔案時，Mac 按 `⌘ + 空白鍵` 搜尋「看進度」；Windows 在開始功能表搜尋「看進度」。

## 規劃文件

- **規劃依據：** [`docs/立案/立案結論.md`](docs/立案/立案結論.md)（一頁企劃、玩法、內容量、美術、分工、預算、時程）
- **已確認的決定：** [`docs/決策紀錄.md`](docs/決策紀錄.md)
- 立案收尾的待辦列在立案結論 §9。
- **參考文件**（保留，但都還**沒有**經兩人逐條確認）：
  - `reports/倖存者類遊戲 Steam 市場與設計研究.md`：市場調研與競品分析。數字只到搜尋摘要層級，未核對原始頁面。
  - `research_notes/`：上面報告的原始筆記。
- **已封存**：立案前的原型、佔位美術、美術提示詞、製作企劃書 v1（寫在立案之前，已作廢）、舊的決策紀錄與 Agent 規則。保存在標籤 `archive/prototype-v0`（提交 `301bd35`）。需要參考時：
  ```
  git fetch origin --tags
  git checkout archive/prototype-v0
  ```
  看完用 `git checkout main` 回來。

## 給 AI Agent

先讀 `AGENTS.md`。
