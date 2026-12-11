# 王城遊戲內驗證

以真實main.tscn及王城素材在原生Godot視窗操作。畫面使用獨立測試存檔 `_hub_visual_review.cfg`，截圖中的999資源、國民8位及各級建築是測試資料。

- `town_max.png`：遊戲Viewport直接擷取的滿級畫面；`town_before_upgrade.png`：保留未滿級伐木場及Lv0工坊。
- `hover_*.png`：8個建築逐一實際移動滑鼠，確認輪廓及名稱。城牆與城門分開命中。
- `menu_*.png`：點開城門、酒館、鐵匠鋪與已解鎖收容所的原選單。
- `upgrade_before.png` → `upgrade_after.png`：實際點升伐木場Lv2→Lv3，木頭999→949，石頭999→974，水輪外觀即時換上。
- `keyboard_workshop_build.png` → `keyboard_workshop_built.png`：方向鍵巡覽後Enter開面板、再次Enter建造工坊Lv0→Lv1，木頭949→919、石頭974→954。
- `town_fallback.png`、`fallback_menu_smith.png`：在設定關掉素材圖後，色塊仍可點開原選單。
- `panel_*_max.png`：滿級成本與停用按鈕顯示。

自動場景測試另透過真實Viewport輸入路由驗證：滑鼠透明區域、四建築所有等級及成本、不足／滿級拒絕、收容所解鎖、鍵盤及手把方向鍵／左搖桿／A鍵、關素材圖備援。無頭模式實體視窗是64×64，滑鼠事件用viewport座標送入，避免套兩次縮放；桌面實測使用實際滑鼠與鍵盤。

手把是合成輸入事件測試，未接實體手把。雲端桌面音訊裝置不可用，實際開窗使用Godot的dummy audio fallback；音效呼叫沿用既有build/deny，沒有聲稱聽感驗證。

前景建築底部微調至原生y374並縮小底列，讓資源列不遮住實心像素；亮邊額外留一像素邊距，避免貼底輪廓被截。640×400原生位置與2倍遊戲座標維持一致。
