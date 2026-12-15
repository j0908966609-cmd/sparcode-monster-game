# 王城一覽 第八版：改成跟遊戲本體同一個風格（2026-12-15）

凱昀 12/15：城鎮（局外養成）跟遊戲本體風格不一致。第七版是黃昏紅天空、平視的一點透視、黑外框；遊戲本體是白天、俯視 3/4、棕外框。
像素粗細已在程式處理（`assets/coarse/make_coarse.py` 從原圖縮一半再 2×2），這份只管**視角和顏色**。

## 怎麼用

- 檔名、像素大小、格數都跟第七版（`art_drafts/town_hub_2026-12-12/codex_town_hub.md`）一樣，生好直接換掉 `art_drafts/town_hub_2026-12-12/source/` 的同名圖，不用改程式。
- 先生 `hub_master`，每次都附一張遊戲戰鬥畫面截圖當風格參考（例如 `assets/coarse/` 裡的樹、戰車那種感覺）。總圖凱昀看過、說可以，再生其他張，每張附 `hub_master` 當參考。
- 建築的位置要跟第七版差不多（`art_drafts/town_hub_2026-12-12/layout.json` 的底部中心），因為點擊範圍照那個算。位置要大改的話，要一起改 layout.json。
- 生好跑：`python art_drafts/town_hub_2026-12-12/tools/build.py`，再跑 `python assets/coarse/make_coarse.py`。

## 共用風格（這組全部一樣，每條都已經包含）

```
Art style shared by every image in this set (keep it identical, and match the attached in-game battle screenshot): top-down 3/4 view 2D pixel-art game art like the battle map, seen from above at about 45 degrees so roofs and the ground are both visible, warm clear afternoon daylight from the upper left, soft green grass, ochre dirt roads, warm brown timber, slate grey stone, muted moss and olive greens, chunky readable shapes, flat shading with three tones per material, crisp dark brown outlines (not black), a little dark purple and sickly teal only for things touched by the dark tide, no sunset, no red sky, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text, no characters or people.
```

## 視角（這組全部一樣）

```
Top-down 3/4 view like the battle map: the camera looks down at the town from above at about 45 degrees; the town square fills the image, the castle sits in the upper right on a low hill, the dirt road leaves the town through the gate on the left edge.
```

## 每張圖的提示詞

hub_master｜總圖（所有建築滿級）｜不轉，只給人看｜16:10

```
A game hub map of a whole small royal town in one image, 16:10, as large as possible. Top-down 3/4 view like the battle map: the camera looks down at the town from above at about 45 degrees. Upper right: a stone castle with several towers on a low grassy hill, drawn at the same scale as the houses, not tiny. Left edge: a stone town wall with battlements and a gate tower; the dirt road leaves the town through this gate. Ochre dirt roads wind between the buildings over green grass. Buildings, each standing clearly apart with a little empty ground around it so it can be cut out and clicked on its own, nothing overlapping: a blacksmith with a glowing forge and anvil in the lower middle, a two-storey tavern with a hanging sign without letters on the left, a small stone shelter with an arched door in the upper middle, a lumber yard with log piles on the right, a stone quarry with a wooden crane and stone blocks in the lower right, and a barn-like wagon workshop with a half-built armored wagon. A small stream with a stone bridge, a well, a few market stalls, a few small houses, sparse trees and broken fences as background. Keep the map sparse: few houses, small props. Art style shared by every image in this set (keep it identical, and match the attached in-game battle screenshot): top-down 3/4 view 2D pixel-art game art like the battle map, seen from above at about 45 degrees so roofs and the ground are both visible, warm clear afternoon daylight from the upper left, soft green grass, ochre dirt roads, warm brown timber, slate grey stone, muted moss and olive greens, chunky readable shapes, flat shading with three tones per material, crisp dark brown outlines (not black), a little dark purple and sickly teal only for things touched by the dark tide, no sunset, no red sky, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text, no characters or people. It will be shrunk to 640×400 pixels: keep shapes big and readable.
```

### 總圖通過後再生下面這些（每張都附上 `hub_master` 當參考圖）

hub_backdrop｜背景（不含可以點的東西）｜轉成 640×400 像素｜16:10

```
The exact same scene, camera and lighting as the reference image, but with every clickable thing removed: no town wall on the left horizon, no war wagon on the road, no blacksmith, tavern, shelter, lumber yard, quarry or workshop. Where they stood there is flat bare ground, mud and a few stones, so buildings can be placed on top later. Keep the castle on its hill, the road, the dead trees, the fences. Fill the whole canvas, no transparent or magenta areas. Art style shared by every image in this set (keep it identical, and match the attached in-game battle screenshot): top-down 3/4 view 2D pixel-art game art like the battle map, seen from above at about 45 degrees so roofs and the ground are both visible, warm clear afternoon daylight from the upper left, soft green grass, ochre dirt roads, warm brown timber, slate grey stone, muted moss and olive greens, chunky readable shapes, flat shading with three tones per material, crisp dark brown outlines (not black), a little dark purple and sickly teal only for things touched by the dark tide, no sunset, no red sky, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text, no characters or people. It will be shrunk to 640×400 pixels: keep shapes big and readable.
```

以下每條結尾都要加：`Art style shared by every image in this set (keep it identical, and match the attached in-game battle screenshot): top-down 3/4 view 2D pixel-art game art like the battle map, seen from above at about 45 degrees so roofs and the ground are both visible, warm clear afternoon daylight from the upper left, soft green grass, ochre dirt roads, warm brown timber, slate grey stone, muted moss and olive greens, chunky readable shapes, flat shading with three tones per material, crisp dark brown outlines (not black), a little dark purple and sickly teal only for things touched by the dark tide, no sunset, no red sky, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text, no characters or people. Drawn from exactly the same camera position, perspective and lighting as this building has in the reference image, the building alone, nothing else. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image. It will be shrunk to W×H pixels: every detail must still be at least one thirtieth of the image wide.`（W×H 換成那條的大小。）

hub_wall_lv0｜城牆 Lv0（還沒蓋）｜轉成 256×144 像素｜依第七版輪廓
```
The left-edge town wall position from the reference image, not built yet: a line of broken old foundation stones, a few wooden stakes and a rope, running diagonally toward the castle.
```
hub_wall_lv1｜城牆 Lv1｜轉成 256×144 像素｜依第七版輪廓
```
The left-edge town wall from the reference image at level 1: a simple sharpened wooden palisade running diagonally toward the castle.
```
hub_wall_lv2｜城牆 Lv2｜轉成 256×144 像素｜依第七版輪廓
```
The left-edge town wall from the reference image at level 2: a plain grey stone wall running diagonally toward the castle.
```
hub_wall_lv3｜城牆 Lv3｜轉成 256×144 像素｜依第七版輪廓
```
The left-edge town wall from the reference image at level 3: a thick stone wall with battlements and one small watch tower with a torch, running diagonally toward the castle.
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
