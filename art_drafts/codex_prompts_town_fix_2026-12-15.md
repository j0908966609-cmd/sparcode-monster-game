# 王城拆圖（#273）接不起來的地方：給 Codex 的修圖提示詞（2026-12-15）

凱昀 12/15 驗收 #273 後，發現有些地方接不起來：城門口的路、城牆和城門，以及幾棟建築升級前後的樣子。請你的 Codex 用 image_gen 局部編輯修掉，做法跟 #273 修採石場 Lv2、收容所時一樣。修完一樣跑 `tools/build.py` 重產像素圖和預覽。

- 座標都用**原生 640×400 的畫面座標**，就是 `layout.json` 和 `preview_*.png` 縮回一半的座標。每一張圖的位置和大小照 `layout.json`，不要改。
- 參考圖放在 `art_drafts/town_fix_2026-12-15/`：
  - `gate_now.png`：#273 現在的城門。左邊是拼起來的樣子，中間是城門後面的背景，右邊是城門單獨的圖。
  - `gate_road_fixed_walls_now.png`：凱昀的 Claude 先用程式試修。拱門裡透出背景，路就接起來了。左到右是城牆 Lv0～Lv3，可以看到牆還是接不上。
- 修完請在 #273 貼新的 `preview_lv0.png`、`preview_max.png` 和各級對照圖，凱昀會再驗收。

## 1. 城門 `hub_gate`：拱門裡要看得到後面真的那條路

現在拱門裡自己畫了一片很暗的森林和一條路，跟背景對不起來。改成**拱門的開口整塊透明**：原圖裡塗成洋紅色，轉換後就是透明的，背景那條路會從拱門裡穿過去。`gate_road_fixed_walls_now.png` 的拱門就是想要的樣子。

```
Edit this gate image: make the whole opening under the stone arch empty, filled with the same flat pure magenta (#FF00FF) as the background, from the inner edge of the arch stones down to the bottom of the image. Do not paint any road, trees, sky or shadow inside the arch. Keep the towers, arch stones, banners, battlements, colors and size exactly the same.
```

## 2. 城牆 `hub_wall_lv0`～`hub_wall_lv3`：牆要從城門右塔接出去，四級走同一條線

現在的問題：
- 牆從畫面最左邊開始，在城門左邊凸出一截。
- 四級的高低不一樣：Lv2、Lv3 的牆頂比城門的牆高約 30 像素，所以接不起來。
- Lv2 的石頭比城門亮、偏黃，牆垛也比城門的大。

要的樣子，用畫面座標說明（牆的畫布在畫面 x 0～256、y 166～310）：
- **左端**：躲在城門右塔後面，從畫面 x 118 開始。x 118 左邊完全不要畫，城門左邊不能露出任何一截牆。
- **在 x 124（城門右塔的右緣）**：牆頂大約在 y 228，城門兩塔之間的牆頂是 y 235，右塔頂是 y 223，所以牆頂要夾在這兩個高度之間。牆腳大約在 y 262。
- **往右上斜**：到畫布右緣（x 255）時，牆頂大約在 y 172。這樣從酒館屋頂上方看得到牆垛，牆厚大約 30 像素。
- **四級都走同一條線**，只換材料，升級時牆不會跳上跳下：
  - Lv0：倒塌的石頭和木樁。
  - Lv1：木柵欄。
  - Lv2：石牆。
  - Lv3：石牆再加一座小塔，小塔放在牆的中段（x 180～220），不要放在城門後面。
- Lv2、Lv3 的石頭顏色、石塊大小、牆垛大小都跟城門一樣。
- `placement_A.json` 裡城牆四級都有「上移 20 像素」（offset）。照上面的座標畫好後，這個上移拿掉。

```
Redraw this town wall segment on the same canvas size. The wall must start behind the right tower of the town gate (left end at x = 118 of 256, nothing at all to the left of it) and run diagonally up to the right edge: at the left end the top of the battlements is at about y = 62 of 144 and the foot at about y = 96; at the right edge the top is at about y = 6 and the foot at about y = 40. The wall is about 30 pixels thick everywhere. Use exactly the same stone color, block size and battlement size as the gate in the reference image (warm grey-tan stone, dark brown outline), not brighter or yellower. Keep the same art style and light from the upper left. Solid flat pure magenta background (#FF00FF) everywhere else.
```

（座標寫的是 256×144 畫布裡的位置。Lv0 改成 “a broken line of fallen stones and wooden stakes along this path”，Lv1 改成 “a wooden palisade along this path”，Lv3 加上 “one small stone watchtower in the middle of the wall at x = 180 to 220”。）

## 3. 採石場 `hub_quarry_lv0`、`lv1`：跟 Lv2、Lv3 用同一面岩壁

現在 Lv0、Lv1 是圓圓的大石頭，Lv2 起變成一層一層的山壁，升級時整面石頭都換掉了。請照 #273 做 Lv2 的方法，**從 Lv3 的原圖編輯**：
- 岩壁的形狀、位置、大小都不動。
- Lv0：拿掉起重機、棚子、石塊堆、推車，只留岩壁和前面一圈繩子圍欄。
- Lv1：跟 Lv0 一樣，再加地上幾塊切好的石塊和一把十字鎬，大小照 Lv3 的石塊。

```
Edit this quarry image: keep the rock cliff exactly the same shape, size and position. Remove the crane, the shed, the stacked stone blocks and the cart. [Lv0: add only a simple rope fence on short wooden posts in front of the cliff.] [Lv1: add a rope fence, three or four cut stone blocks on the ground and one pickaxe leaning on a block, at the same scale as the blocks in the original.] Same art style, colors and lighting.
```

## 4. 採石場 `hub_quarry_lv3`：讓出東邊小橋的橋頭

現在左下角的石塊堆蓋住了溪上東邊那座小木橋的橋頭。左下角那塊（圖裡 x 0～40、y 100～144，畫面大約 x 460～500、y 330～374）要空出來，石塊堆往右或往上移。

```
Edit this quarry image: keep everything the same, but leave the bottom-left corner (left 40 pixels, bottom 44 pixels) completely empty, filled with flat pure magenta (#FF00FF). Move the stone blocks that were there a little to the right so the pile still looks full.
```

## 5. 戰車工坊 `hub_workshop_lv4`：從 Lv3 長出來，不要突然變城堡

現在 Lv4 跟 Lv3 落差太大，變成另一棟像城堡的建築，也比鐵匠鋪大。請**從 Lv3 的原圖編輯**：同一棟房子、同一個位置，佔的大小最多比 Lv3 多一成，再加上升級的東西，例如二樓、小吊臂、旗子、包鐵的大門。

```
Edit this workshop image (level 3) into level 4: the same building in the same place and at almost the same size (at most 10 percent bigger), upgraded with a small second floor, a small wooden crane arm, iron-banded big doors and two small banners. Do not turn it into a castle. Same art style, colors and lighting.
```

## 6. 伐木場 `hub_lumberyard_lv1`：從 Lv0 長出來

現在 Lv1 只剩鋸木架和幾根木頭，看起來比 Lv0 那塊圍起來的空地還空。請**從 Lv0 的原圖編輯**：留著 Lv0 的空地、繩子圍欄和樹樁，加上鋸木架、一小堆木頭、一把斧頭插在樹樁上。

```
Edit this lumberyard image (level 0) into level 1: keep the cleared ground, the rope fence and the stumps exactly as they are, and add a sawhorse with a log on it, a small pile of cut logs and an axe stuck in one stump. Same art style, colors and lighting.
```

（凱昀的 Claude 寫的）
