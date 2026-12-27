# 巨獸、戰車、採集與樹樁

[開啟美術驗收頁](preview/index.html) · [四位角色畫風對照](preview/hero_style.png) · [轉檔清單與雜湊](manifest.json)

依巨獸、戰車、採集與樹樁提示詞製作的本機草稿。[#274](https://github.com/j0908966609-cmd/sparcode-monster-game/pull/274) · [#275](https://github.com/j0908966609-cmd/sparcode-monster-game/issues/275) · [#280](https://github.com/j0908966609-cmd/sparcode-monster-game/pull/280)

| 素材 | 數量 | PNG 單格與動作 |
| --- | ---: | --- |
| 巨獸 | 6 | 256×192，8 格向右行走。每隻背一間木屋，牽引繩朝左 |
| 戰車 | 5 | 304×128 靜態。Lv1 左側 7 塔座，Lv2–Lv5 各 8 座；右側是空貨台與牽引桿 |
| 英雄採集 | 4 | 32×48，前 6 格砍樹、後 6 格挖石。獵人和工程師用鬥士與術士作畫風參考 |
| 松樹倒下、大石頭碎掉 | 2 | 64×112、80×64，各 8 格 |
| 木屑、碎石 | 2 | 16×16，各 6 格 |
| 八種樹樁 | 8 | [獨立草稿目錄](../codex_stumps_2026-12-15/README.md)，各 1 格 |

`source/` 保存生圖原稿，`provenance/` 保存實際提示詞、參考圖、定位與 SHA-256。`pixel/` 為固定色盤與透明背景的水平像素圖。`preview/` 包含逐格 PNG 和 18 段 GIF。王城 A 沿用原工作區的本機版本。遊戲內切換與資產接線待後續驗收。

從 repo 根目錄執行

```sh
python3 art_drafts/codex_beast_wagon_2026-12-15/tools/build.py
python3 art_drafts/codex_beast_wagon_2026-12-15/tools/build.py --check
```

`--check` 核對規格、色盤、參考圖雜湊、每格像素與 GIF 播放順序。合成檔以整數倍率預覽。

遊戲內複驗時，請對照採集擊中姿勢與原待機圖的身高落差。松樹倒下第一格可見高度為 87 px，原松樹為 112 px。兩者在 Godot 裡的切換仍待驗收。

#280 的版本也合在這裡：依成員指示執行新的生圖提示詞，由夥伴接入遊戲。
