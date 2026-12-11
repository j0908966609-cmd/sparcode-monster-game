# 王城像素素材

來源：`art_drafts/town_hub_2026-12-12/`，成員核准第七版總圖後使用OpenAI image_gen逐張生成一般圖，再由專案`codex_convert.py`去洋紅背景、縮至原生尺寸、限制色盤及二元透明度。

本資料夾23張PNG逐位等同草稿`pixel/`成品；原圖、實際提示詞、參考圖SHA256、轉換尺寸與成品SHA256記於草稿source JSON及manifest.json。640×400全景座標，遊戲以最近鄰繪製。額外12色僅用於黃昏與燈光。

位置、等級與巡覽順序讀data.gd的TOWN_HUB_LAYOUT；造景與橋溪在背景，城堡不能點。建築價格及效果沿用TOWN_BUILDS，素材本身不更改玩法。

權利依repo根目錄LICENSE；Steam的AI素材揭露沿用立案結論。
