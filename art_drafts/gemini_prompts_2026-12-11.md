# 給 Gemini 的提示詞（2026-12-11）

凱昀把每段整段貼給 Gemini，一次一張。畫好的圖交給 Claude，Claude 會轉成 32×32、拼進示範地圖。

- 提示詞不寫任何其他遊戲的名字，也不附其他遊戲的圖當參考。
- AI 生成的圖上架 Steam 要揭露；Gemini 的商用條款還沒查。

每段最後都要接上「共同風格」那一段。

## 共同風格（每段都要接在最後）

```
Style: soft, detailed, high-quality pixel art with smooth shading and a muted natural palette, light from the top-left. Camera: straight top-down orthographic view looking down at the ground, no isometric angle, no perspective. Pixel size: chunky pixels matching a 32x32 tile grid, the same pixel size in every cell. Background and grid lines: solid flat magenta #FF00FF. No text, no labels, no numbers, no watermark.
```

## 1. 河流變化款（淺灘、小島、橋）

```
A pixel art tile sheet of river tiles, arranged as a grid of 4 columns x 3 rows of square cells, separated by thin solid magenta lines. Every cell is completely filled edge to edge with grass, dirt bank and water (no magenta inside cells).
The river runs through the exact center of every cell. Rows 1 and 2: the river flows top to bottom (vertical). Row 3: the river flows left to right (horizontal).
Most important rule: in every cell, where the river touches the cell edges, the water is exactly the middle 40% of the cell, the dirt bank continues out to the middle 72%, and the rest is grass. The edges must be identical in every cell so the cells connect seamlessly. Keep the banks straight, not wavy.
Cells: 1 plain river, 2 shallow ford with stepping stones, 3 small grassy island in the middle, 4 simple wooden plank bridge across, 5 reeds and lily pads along the banks, 6 a few mossy rocks in the water, 7 plain river with small pebbles on the banks, 8 fallen log lying along one bank, 9 horizontal plain river, 10 horizontal shallow ford, 11 horizontal wooden bridge, 12 horizontal river with reeds and lily pads.
```

## 2. 泥土路變化款（只要直路）

```
A pixel art tile sheet of straight dirt road tiles for a cart road, arranged as a grid of 4 columns x 3 rows of square cells, separated by thin solid magenta lines. Every cell is completely filled edge to edge with grass and road (no magenta inside cells).
Rows 1 and 2: the road runs left to right (horizontal). Row 3: the road runs top to bottom (vertical). No crossroads, no T-junctions, no corners.
Most important rule: the road runs through the exact center of every cell, and where it touches the cell edges it is exactly the middle 40% of the cell wide, identical in every cell, so the cells connect seamlessly. Variations stay inside the cell and do not change the road width at the edges.
Cells: 1 plain packed dirt, 2 deep wheel ruts, 3 loose gravel, 4 a muddy puddle, 5 a short section of old worn flagstones, 6 grass tufts growing in the middle strip, 7 scattered small stones and a broken plank, 8 dry cracked dirt, 9 vertical plain dirt, 10 vertical wheel ruts, 11 vertical puddle, 12 vertical gravel.
```

## 3. 湖岸、小水塘

```
A pixel art tile sheet of lake shore tiles, arranged as a grid of 4 columns x 4 rows of square cells, separated by thin solid magenta lines. Every cell is completely filled edge to edge (no magenta inside cells). Water is calm blue lake water, the shore is a narrow strip of dirt and pebbles, outside is grass.
Row 1: outer corner with water at bottom-right, straight shore with water at the bottom, outer corner with water at bottom-left, open lake water only.
Row 2: straight shore with water on the right, lake water with lily pads, straight shore with water on the left, lake water with reeds.
Row 3: outer corner with water at top-right, straight shore with water at the top, outer corner with water at top-left, a small complete round pond surrounded by grass.
Row 4: inner corners (grass in one corner, water everywhere else): grass at top-left, grass at top-right, grass at bottom-left, grass at bottom-right.
Most important rule: every straight shore crosses the cell edge exactly at the middle of the cell, with the same shore width in every cell, so the cells connect seamlessly. Keep the shoreline smooth, not wavy.
```

## 4. 廢墟石板地（貼片）

```
A pixel art sheet of ground patches, arranged as a grid of 4 columns x 3 rows of square cells, separated by thin solid magenta lines. Every cell is completely filled edge to edge (no magenta inside cells).
Each cell shows an irregular patch of old ruined stone floor in the middle, surrounded by grass. The outer edge of every cell is plain grass only, so the patches can be placed on a grass field.
Cells: 1 square flagstones, 2 cracked flagstones, 3 mossy flagstones, 4 grass growing between stones, 5 broken floor with missing stones, 6 small round stone plaza, 7 cobblestones, 8 old floor with scattered rubble, 9 floor with a fallen column piece, 10 stone steps, 11 old floor with fallen leaves, 12 a tiny patch of only a few loose stones.
```

## 5. 光源（營火、火把、燈籠）

```
A pixel art sheet of separate light-source objects on a solid magenta #FF00FF background, each object separated by magenta space, nothing touching. Seen from a front-facing top-down view, like objects standing on the ground.
Objects: 1 lit campfire with crossed logs and a ring of stones, 2 the same campfire unlit (just logs and ash), 3 tall standing wooden torch, 4 wall-mounted torch, 5 hanging lantern on a wooden post, 6 small oil lamp on a stone, 7 iron brazier with fire, 8 a cluster of candles on a rock.
Do not paint any glow, light halo or shadow on the background; only the objects themselves. Size: small objects, a campfire is about one 32x32 tile wide.
```
