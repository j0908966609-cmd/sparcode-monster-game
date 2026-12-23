# 還要生的圖：總清單＋提示詞（2026-12-23）

凱昀 12/23：把所有要生的圖（要重生的、缺的）都列出來。**以這份的清單為準**，散在各份提示詞檔裡、已經生好的不要再生。

清單怎麼來的：凱昀的 Claude 把遊戲用到的 V2 圖照遊戲裡的大小看過一遍，再查程式裡還有哪些東西是用程式畫的、或還在用 Kenney、Gemini 的圖。「看不清楚」是 Claude 看圖的判斷，凱昀覺得原本的就好可以劃掉。

## 一、總清單

| 狀態 | 項目 | 提示詞在哪 |
|---|---|---|
| **可以生** | 這份的 17 張（先生第二、三節，第四節最後） | 這份 |
| **可以生** | 王城專用的人 11 個（Issue #337） | `codex_prompts_town_people_2026-12-19.md` |
| **可以生** | 王城修圖（城門、城牆、採石場、工坊、伐木場）。PR #280 說做了 10 張，但那個 PR 裡沒看到檔案；已經做好的話放上來就好，不用重做 | `codex_prompts_town_fix_2026-12-15.md` |
| 生圖中，不要重複 | 側面巨獸 6 隻（PR #371） | `codex_prompts_beasts_2026-12-20.md` |
| 先不要生 | 王城動畫（旗子、爐火、煙、溪水、鳥）：等王城修圖驗收完 | `codex_prompts_town_anim_2026-12-15.md` 的 B |
| 生好了，等凱昀看 | 新版介面 25 張（PR #343）、王城俯瞰圖（PR #342） | 不用再生 |
| 生好了，等接進遊戲 | 新戰車、採集動作、樹倒石碎、樹樁（PR #341、#344） | 不用再生 |

這次沒列：怪和頭目的攻擊、受傷、倒地動作，和 Steam 商店的宣傳圖。現在沒有也能玩，要做再另外寫。

## 生圖和轉換

- 一條一張圖，檔名用每條開頭的英文名。原圖放 `art_drafts/codex_missing_2026-12-23/source/<檔名>.png`。
- 轉換（大小照這份）：

```
python3 art_drafts/codex_convert.py art_drafts/codex_missing_2026-12-23/source art_drafts/codex_missing_2026-12-23/pixel --prompts art_drafts/codex_prompts_missing_2026-12-23.md
```

- **這次要更簡單、更大塊**：遊戲會把大部分的圖再合併成 2×2 一格，32×32 的怪實際只剩 16×16 格。上一版細節太多，合併後就糊了。每條提示詞裡的「blocks」是最後真正剩下的格數，轉完請照那個大小看一眼，看不出是什麼就重生。
- **不要用粉紅、淡紫色**：上一版飛蝠的翅膀是淡紫色，轉換後被換成亮粉紅。
- 多格的圖，格子之間要留洋紅空隙；每格的主體一樣大，因為轉換時每格會各自裁切、縮放。
- 只生圖、不改程式。換進遊戲由凱昀的 Claude 處理。

## 二、要重生的（9 張，取代同名的舊圖）

重生怪物時可以附 `assets/v2/` 的同名舊圖當參考，但只參考是哪一隻，造型照提示詞改。

enemy_charger｜衝鋒者（重生，8 格）｜轉成 256×32（8 格，每格 32×32） 像素｜生圖比例 用最寬的橫圖，8 格等寬排開

為什麼：整隻糊成一團，看不出角。

```
Monster sprite of a stocky charging beast whose single forward horn is enormous, as long as half its body, bone-white and pointing right. Heavy shoulders, small hindquarters, very dark indigo hide, one teal eye. A creature of the dark tide. The top of its back is visible, it moves to the right. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 8 poses of the same character side by side in 8 equal columns, with a clear magenta gap between neighbours. This is a smooth looping cycle, read left to right: frames 1 to 8 are evenly spaced moments of one full running step, the thick legs clearly swap places. Frame 8 leads straight back into frame 1. The body stays at the same spot and the same size in every column, the feet are on the same line, and the design, colors and size stay exactly the same in every column. In each column the creature fills its cell with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each creature ends up only 16 blocks wide and 16 blocks tall, every block one single flat color. Design for that: one big clear silhouette, 3 large color areas, one oversized feature that tells it apart from every other monster, thick stubby limbs; anything thinner than one sixteenth of a column disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

enemy_thief｜竊食蟲（重生，8 格）｜轉成 256×32（8 格，每格 32×32） 像素｜生圖比例 用最寬的橫圖，8 格等寬排開

為什麼：看不出是什麼。

```
Monster sprite of a small sneaky rat-like bug that steals food. Its oversized feature is a pair of huge round pale-ochre ears; round dark brown body, two thick grabbing arms held out in front, one big teal eye. A creature of the dark tide. The top of its back is visible, it moves to the right. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 8 poses of the same character side by side in 8 equal columns, with a clear magenta gap between neighbours. This is a smooth looping cycle, read left to right: frames 1 to 8 are evenly spaced moments of one full running step, the thick legs clearly swap places. Frame 8 leads straight back into frame 1. The body stays at the same spot and the same size in every column, the feet are on the same line, and the design, colors and size stay exactly the same in every column. In each column the creature fills its cell with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each creature ends up only 16 blocks wide and 16 blocks tall, every block one single flat color. Design for that: one big clear silhouette, 3 large color areas, one oversized feature that tells it apart from every other monster, thick stubby limbs; anything thinner than one sixteenth of a column disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

enemy_pod｜爆囊蟲（重生，8 格）｜轉成 256×32（8 格，每格 32×32） 像素｜生圖比例 用最寬的橫圖，8 格等寬排開

為什麼：和治療者、爬行者分不出來。

```
Monster sprite of a low bug that carries acid. Its oversized feature is a cluster of exactly three big round bright yellow-green acid sacs on its back, taking up more than half of the body; very dark brown legs and head below. A creature of the dark tide. The top of its back is visible, it moves to the right. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 8 poses of the same character side by side in 8 equal columns, with a clear magenta gap between neighbours. This is a smooth looping cycle, read left to right: frames 1 to 8 are evenly spaced moments of one full crawl step, and the three sacs wobble a little. Frame 8 leads straight back into frame 1. The body stays at the same spot and the same size in every column, the feet are on the same line, and the design, colors and size stay exactly the same in every column. In each column the creature fills its cell with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each creature ends up only 16 blocks wide and 16 blocks tall, every block one single flat color. Design for that: one big clear silhouette, 3 large color areas, one oversized feature that tells it apart from every other monster, thick stubby limbs; anything thinner than one sixteenth of a column disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

enemy_bat｜飛蝠（重生，8 格）｜轉成 256×32（8 格，每格 32×32） 像素｜生圖比例 用最寬的橫圖，8 格等寬排開

為什麼：只看得到一邊翅膀，翅膀變成亮粉紅。

```
Monster sprite of a bat-like flyer seen from above and slightly behind, BOTH wings fully visible and spread wide to the left and right of the body. Its oversized feature is the pair of broad scalloped slate-grey wings without holes; small round very dark indigo body, two teal eyes. A creature of the dark tide. The top of its back is visible, it moves to the right. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 8 poses of the same character side by side in 8 equal columns, with a clear magenta gap between neighbours. This is a smooth looping cycle, read left to right: frames 1 to 8 are one full wing beat: wings up, level, down, level again. The wing tips reach the same width in every column. Frame 8 leads straight back into frame 1. The body stays at the same spot and the same size in every column, the feet are on the same line, and the design, colors and size stay exactly the same in every column. In each column the creature fills its cell with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each creature ends up only 16 blocks wide and 16 blocks tall, every block one single flat color. Design for that: one big clear silhouette, 3 large color areas, one oversized feature that tells it apart from every other monster, thick stubby limbs; anything thinner than one sixteenth of a column disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

enemy_healer｜治療者（重生，8 格）｜轉成 256×32（8 格，每格 32×32） 像素｜生圖比例 用最寬的橫圖，8 格等寬排開

為什麼：身體太細，和爆囊蟲分不出來。

```
Monster sprite of a hunched robed creature that heals others. Its oversized feature is one single big round bright teal-green orb carried on its back, as large as its head and body together; thick bone-colored ragged robe, dark face. A creature of the dark tide. The top of its back is visible, it moves to the right. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 8 poses of the same character side by side in 8 equal columns, with a clear magenta gap between neighbours. This is a smooth looping cycle, read left to right: frames 1 to 8 are evenly spaced moments of one slow shuffling step, the robe hem sways. Frame 8 leads straight back into frame 1. The body stays at the same spot and the same size in every column, the feet are on the same line, and the design, colors and size stay exactly the same in every column. In each column the creature fills its cell with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each creature ends up only 16 blocks wide and 16 blocks tall, every block one single flat color. Design for that: one big clear silhouette, 3 large color areas, one oversized feature that tells it apart from every other monster, thick stubby limbs; anything thinner than one sixteenth of a column disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

corrupt_totem｜黑潮圖騰（重生）｜轉成 16×32 像素｜生圖比例 1:2

為什麼：碎成幾塊，看不出是圖騰。

```
A dark tide totem: one thick straight black wooden post with one large bone-white animal skull on top and one wide dark indigo cloth band around the middle. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: the picture ends up only 8 blocks wide and 16 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one 16th of the image disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

berry_basket｜莓果籃（重生）｜轉成 16×16 像素｜生圖比例 1:1

為什麼：只剩一團紅點。

```
A small round woven basket: a plain light brown bowl in the lower half and one single smooth heap of red berries in the upper half, no handle. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: the picture ends up only 8 blocks wide and 8 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one 8th of the image disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

fx_knife｜飛刀 場上（重生，格子從 16 改 32）｜轉成 32×32 像素｜生圖比例 1:1

為什麼：太小，遊戲裡放大後一格像素是別人的兩倍粗。

```
A single steel throwing knife flying exactly to the right, perfectly horizontal, the point at the right edge: a broad light grey blade taking two thirds of the length and a thick brown handle. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: the picture ends up only 16 blocks wide and 16 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one 16th of the image disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

fx_holy｜聖光 場上（重生）｜轉成 128×96 像素｜生圖比例 4:3

為什麼：畫成一個金色圓柱，遊戲只好借用進化版的圖。

```
A magic circle of warm golden light lying flat on the ground, a wide oval seen from above: one thick bright golden outer ring and eight short broad rays pointing inward from it. The center is empty and shows the flat magenta background. It is completely flat: no pillar, no cylinder, no walls, no dome. (The empty center is the one place where the background may show.) High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: the picture ends up only 64 blocks wide and 48 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one 64th of the image disappears. Never use pink, mauve, violet or magenta anywhere on the object. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

## 三、缺的（5 張，現在用程式畫或用別的素材包）

shot_poison_flask｜毒霧塔丟出去的毒瓶｜轉成 16×16 像素｜生圖比例 1:1

為什麼：現在用 Kenney 素材包的瓶子，風格不同；`shot_poison` 是落地後的毒灘，不是這張。

```
A round glass flask filled with bright yellow-green poison, tilted a little, with a short thick neck and a brown cork. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: the picture ends up only 16 blocks wide and 16 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one 16th of the image disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

shot_siege_rock｜攻城蟲丟的石頭｜轉成 12×12 像素｜生圖比例 1:1

為什麼：現在是程式畫的圓。

```
A single rough round boulder in warm grey-brown stone, with one light facet at the upper left and one dark facet at the lower right. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: the picture ends up only 12 blocks wide and 12 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one 12th of the image disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

shot_acid｜吐酸者、酸霧女王的酸液｜轉成 8×8 像素｜生圖比例 1:1

為什麼：現在是程式畫的圓。

```
A single round blob of bright yellow-green acid with one pale highlight at the upper left. Perfectly round, no tail, no drips. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: the picture ends up only 8 blocks wide and 8 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one 8th of the image disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

burrow_mound｜鑽地蟲在地下時的土堆｜轉成 48×32 像素｜生圖比例 3:2

為什麼：現在是程式畫的三個橢圓；抖動由程式做，所以只要一張。

```
A low wide mound of freshly dug brown earth pushed up from below, with a few big clods on top and one dark crack in the middle. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: the picture ends up only 24 blocks wide and 16 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one 24th of the image disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

fx_vent_fire｜火裂縫噴出來的火（8 格）｜轉成 512×48（8 格，每格 64×48） 像素｜生圖比例 用最寬的橫圖，8 格等寬排開

為什麼：現在是程式畫的三角形。

```
Animation strip of a row of flames bursting out of a crack in the ground. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 8 frames side by side in 8 equal columns, with a clear magenta gap between neighbours. In every column the bottom is the same flat bed of glowing orange embers: exactly the same width, the same position and nearly as wide as the column. Five broad flame tongues rise from it, orange outside and pale yellow inside. This is a smooth loop, read left to right: the tongues grow, lean, split and shrink, with a clearly different flame shape in every frame, and frame 8 leads straight back into frame 1. The flames are never taller than two thirds of the ember bed's width. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each frame ends up only 32 blocks wide and 24 blocks tall, every block one single flat color. Use thick rounded flame tongues; no loose sparks, no smoke. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

## 四、可以最後生（3 張，風格統一用）

amphora｜完整的陶罐｜轉成 32×32 像素｜生圖比例 1:1

為什麼：現在只有 Gemini 畫的，沒有棕色外框。

```
An intact clay amphora standing upright: a fat round terracotta body, a short neck, two thick handles, one ochre band around the belly. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: the picture ends up only 16 blocks wide and 16 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one 16th of the image disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

poppies｜罌粟花叢｜轉成 32×32 像素｜生圖比例 1:1

為什麼：現在只有 Gemini 畫的，沒有棕色外框。

```
A small clump of three big red poppies with dark centers over a low tuft of moss green leaves. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: the picture ends up only 16 blocks wide and 16 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one 16th of the image disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

buttercups｜毛茛花叢｜轉成 32×32 像素｜生圖比例 1:1

為什麼：現在只有 Gemini 畫的，沒有棕色外框。

```
A small clump of five round bright yellow buttercups over a low tuft of moss green leaves. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: the picture ends up only 16 blocks wide and 16 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one 16th of the image disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```
