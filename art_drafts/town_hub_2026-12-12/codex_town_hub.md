# 給 Codex：局外養成畫面大改版「王城一覽」（2026-12-12）

子軒 12/12 提出，**還沒做**。這份是交給 Codex 的工作說明加生圖提示詞。決定本身記在 `docs/決策紀錄.md` 的 D-045（已確認）。

- 草稿圖：同資料夾的 `sketch.jpg`（子軒手畫）。**照這張的構圖做。**
- 氣氛參考：子軒給的 Darkest Dungeon 城鎮畫面。只參考「一張畫面就是整個城鎮、建築直接點」的做法和黃昏、陰暗的氣氛；**不照抄它的建築、角色、介面、配色和構圖**，那張圖有版權，所以不放進 repo。

### 總圖第二版：成員本輪回饋

第 1 版生成後，成員要求：**最重要是城堡離得近一點**；建築更密，加入民房，
木材廠旁加森林造景、採石場後加山，天空可有飛鳥。
第 2 版依此修訂，保存在 `source/hub_master_v2.png`；第 1 版保存在 `source/hub_master_v1.png`。
下方原始說明的「很遠的城堡」以較新的回饋為準，其他主要建築功能沿用。
新增民房先作裝飾，不新增建築功能或數值。兩位確認新版構圖後，才依總圖更新位置表並拆圖。

### 總圖第三版：最新成員回饋（優先於原始構圖）

- 城堡仍要近且清楚，但主體移到右上方；道路斜向彎曲，建築位置錯落，取消置中與左右對稱。
- 第二版太密、太複雜：減少民房、燈光和雜物，保留安靜的開放地面與主要建築入口。
- 城牆開一個清楚的出城門口；後續點這個入口開原本 `gate` 頁，不再點路中央戰車。
- 移除路中央獨立戰車。工坊內的半成品車只是建築內容，不是出征點。
- 保留木材廠旁適量森林、採石場後的山體及少量飛鳥。

第 3 版保存在 `source/hub_master_v3.png`，前兩版與來源資料均保留。
下方原始提示詞、位置表與 `hub_wagon` 項目僅保留歷史參考；新版構圖兩位確認後，
需依此更新背景、城牆／出城入口的拆圖與位置表。此階段還沒有改遊戲互動或建築數值。

### 總圖第四版：目前最新回饋

第 3 版太稀疏；民房不用像第 2 版那麼密，但仍要形成合理的住家區。
在主要建築之間沿道路、小巷與平坦地面補回適量民房，保持入口與路線可通行。
城堡保持右上方，只稍微後退縮小，避免太貼近住家；不回到第一版的遠方小剪影。
保留不對稱配置、斜向道路、左側出城門、較少燈光與中央道路無戰車。
第 4 版保存在 `source/hub_master_v4.png`，前三版均保留。

### 總圖第五版：地景一致與城鎮功能布局

成員指出門洞裡外的景觀不一致，並授權保留城堡位置、其餘房屋全部重新安排。
第 5 版保存在 `source/hub_master_v5.png`：右上城堡位置保留；城門接主街與小市集、住宅沿街成塊、
工坊留作業與運輸空間、水輪接連續下流水道，採石場避開城堡基礎。
門洞只顯示同一片山坡、樹林與道路的延續，不新增一組山峰或地平線。
公共井與攤位目前是造景，不新增功能。布局推論和官方資料無法連線核對的限制記錄在
`layout_rationale_v5.md`。構圖仍待兩位確認後再拆圖與實作。

### 總圖第六版：保留配置，只微調細節

成員表示「這個配置是 OK 的」，本輪只調整屋頂與自然造景。
將紅色屋頂統一改為現有灰色石板色；城堡、塔樓、民房與小型屋蓋都沿用同一灰色系，
天空、旗幟與火光不去色。牆根、路緣、石縫和空地邊緣增加適量雜草、灌木、小樹與石頭，
不堵住出城門、建築入口、道路與工坊作業空間，不讓場景變雜亂。
第 6 版保存在 `source/hub_master_v6.png`，前五版保留。此項記錄本輪成員的配置認可與細節回饋，
不代替工作流程要求的兩位成員最終確認；本輪未拆圖、轉像素或修改遊戲。

### 總圖第七版：生產細節、溪流連續與尺度

最新回饋要求採石場等作業區更豐富，修正溪流中途消失，以及棚子、物件間比例不協調。
保持主要配置與灰色屋頂，將生產細節集中在各自工作區：採石切面、材料堆、起重／切石工具、
小工棚、手推車，木材場與車坊則補分類材料、工作台與車輪架，不把雜物散滿道路。
溪流要能一路從上游林地、水輪、石橋追到工坊外側、採石場邊的小橋與畫面右下方出口。
以一般門高作美術尺度參照，檢查同一景深的攤棚、井、工棚、石材與手工具大小，再依遠近縮小。
目前 `source/hub_master.png` 為第 7 版，前六版保留；仍是總圖細節確認階段，尚未接入遊戲。

### 第七版定稿與執行紀錄（優先於下方歷史說明）

成員在本輪明確表示「這版可以直接完成後續工作」，構圖確認完成，開始拆圖與程式接線。
以 `source/hub_master_v7.png` 為共同參考；出征點採左側城門，取消 `hub_wagon`。
城堡保持右上方，只作背景；各建築位置、大小以 `layout.json` 為準（640×400、底部中間座標）。
城門獨立於可升級城牆，Lv0 仍能出城；水道及橋留在背景，所有屋頂採灰色。
本清單實際是 **23 張**（含背景），原文「26張」是加總筆誤。12個新增顏色僅用黃昏紅橘紫與暖黃。
以下舊版構圖、原始表格和提示詞保留歷史脈絡；執行用各張實際提示另存 `source/*.json`。

---

## 一、要做成什麼樣子（給 Codex 讀）

現在的王城（`view/town.gd`）是國王左右走、走到建築前按 W。改成：

1. **一張畫面就是整個王城**，不用走動、鏡頭不動。畫面 1280×800。
2. **構圖照草稿**（單點透視，像站在城外大路上往裡看）：
   - **遠景正中間：城堡**，在很遠的小山丘上，是一條大路的盡頭。只是背景，不能點。
   - **左邊地平線：城牆**，從左邊斜斜往城堡延伸。是可以升級的「城牆」。
   - **中間：一條大路**，從畫面最下方往城堡收窄。路上停著**出征用的戰車**（草稿裡路中間的小圓頂），點它 = 原本的「城門」頁（出征）。
   - **左邊近景：房子**：鐵匠鋪（最近、最大）、酒館（中間）、收容所（較遠）。
   - **右邊近景（草稿寫「其它」）**：戰車工坊（最近、最大）、採石場（中間，子軒說的「礦場」就是這個）、伐木場（較遠）。
3. **滑鼠直接點建築**：
   - 移到建築上：建築外圍亮一圈邊、旁邊出現名字。判定用轉好的像素圖透明度（點到透明的地方不算）。
   - 點酒館、鐵匠鋪、收容所、戰車 → 打開原本的選單頁（`shop`、`smith`、`shelter`、`gate`），內容不改。
   - 點伐木場、採石場、戰車工坊、城牆 → 右側出現一個面板：目前等級、效果（`D.TOWN_BUILDS[id].note`）、下一級要多少木頭和石頭、「蓋」或「升級」按鈕。錢不夠按鈕變灰、按了有拒絕音效。升級後建築的圖馬上換成下一級。
   - 收容所沒開放時（`shut()`）畫成釘了木板的樣子，點了顯示「在野外救回第一個人之後開放」。
4. **鍵盤和手把一樣能用**（兩人同機玩，不能只有滑鼠）：←→／A D／搖桿在建築之間依序切換（左邊由近到遠 → 戰車 → 右邊由遠到近），W／E／Enter／空白／手把 A 確定，Esc 開選單。被選中的建築和滑鼠移上去的效果一樣。
5. **畫面最下面一條資源列**：獸骨、木頭、石頭、救回的國民數，正中間一個大的「出征」按鈕（= 點戰車）。左上保留標題「王城」和一句世界觀。不要做右側英雄名單。
6. **一點點動態**（程式畫，不另外生圖）：窗戶的火光微微閃、煙囪冒煙、天上的雲慢慢飄。不要多。
7. 設定裡「素材圖」關掉時：照同一份位置表畫色塊和名字，照樣能點、能升級。

**不改的東西**：建築的價格、效果、等級上限（`data.gd` 的 `TOWN_BUILDS`）、`logic/meta.gd` 的升級邏輯、各選單頁的內容。不改玩法和數值。

---

## 二、生圖流程（照專案原本的做法：Codex 先生一般圖，再用專案的程式轉成像素）

### 1. 先只生一張總圖，給兩位成員看

先生 `hub_master`（全部建築都滿級的完整畫面），**放進 PR、停下來，等子軒和凱昀說可以再往下做**。構圖錯了後面全部要重來，所以這張先確認。

### 2. 總圖通過後，生背景和每棟建築

- 背景 `hub_backdrop`：同一張畫面，但把所有可以點的東西（建築、城牆、戰車）拿掉，那些位置是空地或泥地。不透明。
- 每棟建築每一級各一張，洋紅底（#FF00FF），**生圖時把 `hub_master` 當參考圖附上**，照它在總圖裡的位置、角度、大小、光線畫，才會和背景接得起來。
- 「Lv0」是還沒蓋的空地：幾根木樁、繩子、一點建材。

### 3. 轉成像素

用 `art_drafts/codex_convert.py`，這次要先小改它（預設行為不能變，原本 v2 的 209 項照樣能轉）：

- 加參數 `--prompts <md 檔>`：從指定的提示詞檔讀大小。不給就照舊讀 `codex_prompts_v2_2026-12-11.md`。這份檔的每條格式和 v2 一樣，程式可以直接讀。
- 加參數 `--extra-palette <json>`：在原本的調色盤後面多加幾色。這次用 `art_drafts/town_hub_2026-12-12/palette_hub.json`（Codex 自己建，**最多 24 色**，只放黃昏天空的暗紅、橘、深紫和窗戶火光的暖黃；其他顏色一律用原本那組，畫風才會和遊戲其他地方一樣）。
- 檔名 `hub_backdrop` 和 `ground_*` 一樣不去背、整張填滿。
- 執行：`python3 art_drafts/codex_convert.py <Codex 圖資料夾> art_drafts/town_hub_2026-12-12/pixel --prompts art_drafts/town_hub_2026-12-12/codex_town_hub.md --extra-palette art_drafts/town_hub_2026-12-12/palette_hub.json`
- 原本的檢查（大小、沒有半透明、沒有調色盤以外的顏色）照舊要過。

### 4. 像素大小怎麼算（這次例外）

這張是有遠近的風景，不套「1 格 32 像素 = 1.6 公尺」的規則。改成：

- **整個畫面用 640×400 像素畫，遊戲裡放大 2 倍**（最近鄰、不模糊）變成 1280×800。背景和每棟建築都在這個 640×400 的座標裡，所以整張畫面每個像素一樣粗。
- 下面「位置」是建築**底部中間**在 640×400 裡的座標。是起點，看了 `hub_master` 之後可以照總圖調整，調完把表更新。
- 位置表放 `data.gd`（只放資料：id、位置、圖檔前綴、幾級），`view/town.gd` 讀它。

| 建築 | id | 圖檔 | 每張大小 | 底部中間位置 | 幾張 |
|---|---|---|---|---|---|
| 城牆 | 城牆 | `hub_wall_lv0～3` | 256×144 | (128, 310) | 4 |
| 收容所 | 收容所 | `hub_shelter / hub_shelter_shut` | 96×88 | (247, 226) | 2 |
| 伐木場 | 伐木場 | `hub_lumberyard_lv0～3` | 192×120 | (526, 249) | 4 |
| 酒館 | 酒館 | `hub_tavern` | 128×104 | (189, 299) | 1 |
| 城門 | 城門 | `hub_gate` | 112×128 | (72, 312) | 1 |
| 戰車工坊 | 戰車工坊 | `hub_workshop_lv0～4` | 128×104 | (396, 326) | 5 |
| 鐵匠鋪 | 鐵匠鋪 | `hub_smith` | 176×120 | (251, 377) | 1 |
| 採石場 | 採石場 | `hub_quarry_lv0～3` | 176×144 | (548, 387) | 4 |
（戰車工坊價格有 4 級，所以 Lv0～Lv4 共 5 張；其他照 `TOWN_BUILDS` 的價格數量 +1。）

---

## 三、每張圖的提示詞

格式和 v2 一樣：`英文檔名｜中文｜轉成 W×H 像素｜生圖比例`。每條都已經包含下面的共用風格，不用另外貼。

共用風格（這組全部一樣）：

```
Art style shared by every image in this set (keep it identical): dark-fantasy hand-painted 2D game art of a ruined frontier kingdom at dusk, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), thick crisp near-black outlines, heavy dark silhouettes, muted earthy palette (warm brown, slate grey, dusty ochre, moss green) under a deep crimson-orange sunset sky, warm amber light glowing from windows and doors, a little dark purple and sickly teal only for things touched by the dark tide, the sunset light comes from behind the castle in the far center so buildings have a warm rim light on the edges facing the center and dark fronts, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text, no characters or people.
```

透視（這組全部一樣）：

```
One-point perspective: the viewer stands on a wide dirt road outside the town at about two meters height, looking straight down the road; the road runs from the bottom center of the image to a castle on a distant hill at the vanishing point in the upper center.
```

### 先生這一張（不轉像素，給成員確認構圖）

hub_master｜總圖（所有建築滿級）｜不轉，只給人看｜16:10

```
A wide game hub scene of a whole small royal town in one image, 16:10, as large as possible. One-point perspective: the viewer stands on a wide dirt road outside the town at about two meters height, looking straight down the road; the road runs from the bottom center of the image to a castle on a distant hill at the vanishing point in the upper center. Far center: a tall dark castle with several towers on a hill, small because it is very far away, silhouetted against the sunset. Left horizon: a long stone town wall with battlements and a small tower, running diagonally from the left edge toward the castle. Middle of the road, in the lower half: a parked armored war wagon, ready to leave. Left side of the road, from near to far: a large blacksmith with a glowing forge and anvil at the bottom left corner, a two-storey tavern with lit windows and a hanging sign without letters, a small stone shelter with an arched door. Right side of the road, from far to near: a lumber yard with log piles and a water-powered saw, a stone quarry with a wooden crane and stone blocks, and at the bottom right corner a large barn-like wagon workshop with a half-built armored wagon inside. Every building stands clearly apart with a little empty ground around it, so each one can be cut out and clicked on its own; nothing overlaps another building. Dead trees and broken fences between buildings, low fog near the castle. Art style shared by every image in this set (keep it identical): dark-fantasy hand-painted 2D game art of a ruined frontier kingdom at dusk, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), thick crisp near-black outlines, heavy dark silhouettes, muted earthy palette (warm brown, slate grey, dusty ochre, moss green) under a deep crimson-orange sunset sky, warm amber light glowing from windows and doors, a little dark purple and sickly teal only for things touched by the dark tide, the sunset light comes from behind the castle in the far center so buildings have a warm rim light on the edges facing the center and dark fronts, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text, no characters or people. It will be shrunk to 640×400 pixels: keep shapes big and readable.
```

### 總圖通過後再生下面這些（每張都附上 `hub_master` 當參考圖）

hub_backdrop｜背景（不含可以點的東西）｜轉成 640×400 像素｜16:10

```
The exact same scene, camera and lighting as the reference image, but with every clickable thing removed: no town wall on the left horizon, no war wagon on the road, no blacksmith, tavern, shelter, lumber yard, quarry or workshop. Where they stood there is flat bare ground, mud and a few stones, so buildings can be placed on top later. Keep the castle on the distant hill, the sunset sky, the road, the dead trees, the fences and the fog. Fill the whole canvas, no transparent or magenta areas. [共用風格] It will be shrunk to 640×400 pixels: keep shapes big and readable.
```

以下每條結尾都要加：`[共用風格] Drawn from exactly the same camera position, perspective and lighting as this building has in the reference image, the building alone, nothing else. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image. It will be shrunk to W×H pixels: every detail must still be at least one thirtieth of the image wide.`（W×H 換成那條的大小。Codex 實際下提示詞時把 `[共用風格]` 換成上面那段英文。）

hub_wall_lv0｜城牆 Lv0（還沒蓋）｜轉成 256×144 像素｜依第七版輪廓
```
The left-horizon town wall position from the reference image, not built yet: a line of broken old foundation stones, a few wooden stakes and a rope, running diagonally toward the castle.
```
hub_wall_lv1｜城牆 Lv1｜轉成 256×144 像素｜依第七版輪廓
```
The left-horizon town wall from the reference image at level 1: a simple sharpened wooden palisade running diagonally toward the castle.
```
hub_wall_lv2｜城牆 Lv2｜轉成 256×144 像素｜依第七版輪廓
```
The left-horizon town wall from the reference image at level 2: a plain grey stone wall running diagonally toward the castle.
```
hub_wall_lv3｜城牆 Lv3｜轉成 256×144 像素｜依第七版輪廓
```
The left-horizon town wall from the reference image at level 3: a thick stone wall with battlements and one small watch tower with a torch, running diagonally toward the castle.
```
hub_gate｜出城門（獨立於城牆等級）｜轉成 112×128 像素｜依第七版輪廓
```
The armored war wagon parked in the middle of the road from the reference image, seen from behind and a little above, a lantern hanging on it, ready to leave.
```
hub_smith｜鐵匠鋪｜轉成 176×120 像素｜依第七版輪廓
```
The blacksmith at the bottom left corner of the reference image: a timber and stone building with an open front, a glowing orange forge, an anvil and a rack of weapons, a chimney with a red glow.
```
hub_tavern｜酒館｜轉成 128×104 像素｜依第七版輪廓
```
The two-storey tavern on the left side of the road from the reference image, warm lit windows, a hanging wooden sign with a mug shape and no letters, a barrel by the door.
```
hub_shelter_shut｜收容所（還沒開放）｜轉成 96×88 像素｜依第七版輪廓
```
The small stone shelter with an arched door on the left side of the road from the reference image, closed and abandoned: the door and windows boarded up with planks, no light inside.
```
hub_shelter｜收容所（開放）｜轉成 96×88 像素｜依第七版輪廓
```
The small stone shelter with an arched door on the left side of the road from the reference image, open and lived in: door open with warm light inside, a small cooking fire and bedrolls in front.
```
hub_workshop_lv0｜戰車工坊 Lv0（還沒蓋）｜轉成 128×104 像素｜依第七版輪廓
```
The wagon workshop position at the bottom right corner of the reference image, not built yet: an empty muddy plot with wooden stakes, a rope, a broken wagon wheel and a small pile of planks.
```
hub_workshop_lv1｜戰車工坊 Lv1｜轉成 128×104 像素｜依第七版輪廓
```
The wagon workshop at the bottom right corner of the reference image at level 1: a small open timber shed with a wagon wheel and tools.
```
hub_workshop_lv2｜戰車工坊 Lv2｜轉成 128×104 像素｜依第七版輪廓
```
The wagon workshop at the bottom right corner of the reference image at level 2: a bigger timber shed with a small forge and a wagon frame.
```
hub_workshop_lv3｜戰車工坊 Lv3｜轉成 128×104 像素｜依第七版輪廓
```
The wagon workshop at the bottom right corner of the reference image at level 3: a barn-like workshop with a stone base, a forge and a half-built armored wagon inside.
```
hub_workshop_lv4｜戰車工坊 Lv4｜轉成 128×104 像素｜依第七版輪廓
```
The wagon workshop at the bottom right corner of the reference image at level 4: a large fortified workshop with iron-banded doors, a crane, banners without symbols, and a finished armored wagon inside.
```
hub_quarry_lv0｜採石場 Lv0（還沒蓋）｜轉成 176×144 像素｜依第七版輪廓
```
The stone quarry position on the right side of the road from the reference image, not built yet: a bare rock outcrop with wooden stakes and a rope.
```
hub_quarry_lv1｜採石場 Lv1｜轉成 176×144 像素｜依第七版輪廓
```
The stone quarry on the right side of the road from the reference image at level 1: a shallow cut in a rock face with a few stone blocks and a pickaxe.
```
hub_quarry_lv2｜採石場 Lv2｜轉成 176×144 像素｜依第七版輪廓
```
The stone quarry on the right side of the road from the reference image at level 2: a deeper cut with a wooden crane lifting a stone block.
```
hub_quarry_lv3｜採石場 Lv3｜轉成 176×144 像素｜依第七版輪廓
```
The stone quarry on the right side of the road from the reference image at level 3: a big stepped quarry with a wooden crane, a stone yard and a loaded cart, a lantern on a post.
```
hub_lumberyard_lv0｜伐木場 Lv0（還沒蓋）｜轉成 192×120 像素｜依第七版輪廓
```
The lumber yard position on the right side of the road from the reference image, not built yet: tree stumps, wooden stakes and a rope.
```
hub_lumberyard_lv1｜伐木場 Lv1｜轉成 192×120 像素｜依第七版輪廓
```
The lumber yard on the right side of the road from the reference image at level 1: a sawhorse, a small pile of logs and an axe in a stump.
```
hub_lumberyard_lv2｜伐木場 Lv2｜轉成 192×120 像素｜依第七版輪廓
```
The lumber yard on the right side of the road from the reference image at level 2: a small open shed, a saw pit and bigger log piles.
```
hub_lumberyard_lv3｜伐木場 Lv3｜轉成 192×120 像素｜依第七版輪廓
```
The lumber yard on the right side of the road from the reference image at level 3: a water-powered saw building with a wheel, stacked planks and log piles.
```

---

## 四、交給 Codex 的工作順序

照 `AGENTS.md` 和 `docs/協作流程.md`（從最新 `main` 開分支、先開 Draft PR 認領、PR 第一段寫「白話說明」、改到畫面要寫清楚）。分兩個 PR：

**PR A：美術（`art_drafts/town_hub_2026-12-12/`）**
1. 生 `hub_master`，放進 `art_drafts/town_hub_2026-12-12/source/`，開 Draft PR，**停下來等兩位成員確認構圖**。
2. 通過後生其他 26 張（放 `source/`），建 `palette_hub.json`，改 `codex_convert.py`（加 `--prompts`、`--extra-palette`、`hub_backdrop` 不去背），轉到 `pixel/`。
3. 用轉好的圖照位置表拼一張全部滿級的 `pixel/preview_max.png` 和一張全部 Lv0 的 `pixel/preview_lv0.png`（放大 2 倍），確認建築和背景接得起來、沒有互相蓋住。不對就調位置表或重生那一張。
4. 確認原本 v2 的轉換沒有被改壞（拿 v2 已有的一兩張圖再轉一次，結果要一樣）。

**PR B：程式（PR A 合併後）**
1. 把轉好的圖搬到 `assets/` 的王城資料夾，位置表放 `data.gd`。
2. 改寫 `view/town.gd` 成上面「一、」說的畫面：拿掉國王走動，改成點建築、鍵盤手把切換、右側升級面板、下方資源列和出征按鈕。`game.gd` 只改和進出王城有關的部分。
3. `logic/`、`sim.gd` 不用動；升級照舊呼叫 `Meta.build()`、`Meta.build_cost()`。
4. 測試：`tests/run_tests.gd` 加檢查「`TOWN_BUILDS` 每一棟和四個選單建築在位置表裡都有、每棟的圖張數 = 價格數 + 1」。`tests/test_scene.gd` 照按鈕上的字找按鈕，改了字要一起改。跑到 `failed: 0`、模擬指紋不變。
5. 實際開遊戲截圖：滑鼠移到每棟建築、點開每個選單、升級一棟、鍵盤和手把切換，都要正常。截圖放 PR。

**注意**
- 正在做、會碰到相近東西的 PR：#155（凱昀，野外地面美術，`view/draw.gd`）、#171、#191（子軒，`art_drafts/` 其他資料夾）。這次只動 `art_drafts/town_hub_2026-12-12/`、`codex_convert.py`、`view/town.gd`、`data.gd` 新增的位置表、`game.gd` 和王城有關的地方，不要碰它們的檔案。
- 舊的 v2 提示詞裡 `town_lumberyard` 等四張（俯視版的王城建築）這次不用了，不要刪，留著。

## 五、等子軒確認的地方（Claude 先照這樣假設）

1. 草稿路中間的小圓頂當成「出征的戰車」，點它出征。
2. 遠方的城堡只是背景，不能點。
3. 「礦場」就是現在的採石場，不另外加新建築。
4. 拿掉國王走動（D-025 裡「可以走動的王城」那部分），D-045 已確認。
