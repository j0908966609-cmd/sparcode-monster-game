# 主線的頭目：提示詞（2026-12-26）

凱昀 12/26 請 Claude 照主線提議，把頭目要的圖寫成提示詞給 Codex。

故事：王城陷落那一夜，先王的王冠碎成三塊，被三隻頭目帶走。集滿三塊，才找得到黑潮的源頭：坐在舊王座上、沒有逃走的先王，也就是最終頭目「空王」。完整的提議在 PR [#412](https://github.com/j0908966609-cmd/sparcode-monster-game/pull/412)，**主線要不要做還沒定案**（決策紀錄 D-070，提議中）。生圖不會改到遊戲；換進遊戲要等兩位都同意。

現在的三隻頭目和人放在一起：[bosses_now.png](story_bosses_2026-12-26/bosses_now.png)。

## 順序

1. **先生 2 張給凱昀看**：`boss_hollowking`（空王走路）、`crown_shards`（三塊碎片）。
2. 同意後，生空王其他 5 張、王冠 `crown_progress`。
3. 三隻舊頭目的招式和倒下 6 張不用等，隨時可以生。
4. 結局 2 張最後生。

## 生圖和轉換

- 一條一張圖，檔名用每條開頭的英文名。原圖放 `art_drafts/story_bosses_2026-12-26/source/<檔名>.png`。
- **只要放原圖，不用跑轉換程式**：轉換程式會把每一格各自放大到滿，站著和倒下會變成不一樣大。凱昀的 Claude 收到後用同一個比例轉。
- 遊戲裡一格像素是 2×2，提示詞裡的「blocks」是最後真正剩下的格數。縮到那個大小看一眼，看不出是什麼就重生。
- 有寫「請附…」的一定要附，用最近鄰放大 8 倍再附，不然造型會跑掉。
- 頭目不要可愛：身體大、頭小、輪廓銳利、陰影深。
- 只生圖，不要改 `assets/` 和程式。

## 一、最終頭目：空王（6 張）

boss_hollowking｜空王走路｜轉成 1024×128（8 格，每格 128×128） 像素｜生圖比例 用最寬的橫圖，8 格等寬排開

**第一張先生這個**，後面 5 張都照它畫。請附 `assets/v2/boss_hornking.png`（怪物的畫風、深淺）和 `assets/v2/hero_warrior.png`（人的身材比例；空王要比牠高大很多）。這兩張只看風格，不要照抄造型。

```
Final boss sprite of a giant undead king, the last king of a fallen kingdom, who never left his throne on the night the city fell and was swallowed by the dark tide. A tall gaunt body in heavy rusted slate-grey plate armor with worn dull-ochre trim, one shoulder plate broken. A long ragged cloak made of thick black tide: very dark indigo, its lower edge splitting into heavy blunt tentacle-like tongues that drag on the ground, with a few sickly teal cracks. The face is an empty black hollow inside a rusted helmet with two sickly teal eyes. On his head a broken old-gold crown, big and easy to read, with three of its points snapped off, so the outline of the crown is clearly jagged. In his right hand a long heavy royal greatsword with a chipped blade, its tip dragging on the ground. Imposing and sorrowful, slightly hunched, NOT cute, realistic proportions with a small head, about seven heads tall. Full body, facing right, the top of the head and the shoulders visible. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 8 poses of the same character side by side in 8 equal columns, with a clear magenta gap between neighbours. This is a smooth looping slow walk, read left to right: 1 contact (front foot just touching the ground), 2 down (body at its lowest), 3 passing, 4 up (body at its highest), 5 contact with the other foot in front, 6 down, 7 passing, 8 up, and then it loops back to 1. Each frame changes only a little from the one before; the cloak of dark tide trails and ripples a little behind him. The body stays at the same spot and the same size in every column, the feet are on the same line, the design and colors stay exactly the same in every column. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold angular shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 64 blocks wide and 64 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 3 to 5 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

boss_hollowking_charge｜空王第一段：拖劍衝撞｜轉成 512×128（4 格，每格 128×128） 像素｜生圖比例 用最寬的橫圖，4 格等寬排開

請附定案的 `boss_hollowking`。遊戲裡會先預告方向再直直衝過去，撞到戰車會暈。

```
The same giant hollow king as in the attached reference picture, facing right exactly like the reference. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 4 poses of the same subject side by side in 4 equal columns, with a clear magenta gap between neighbours. Read left to right: frame 1 leans back and lowers the greatsword behind him, front foot lifted; frame 2 crouches low, both hands on the sword, about to burst forward; frame 3 is the charge, the whole body stretched forward to the right, the sword held level in front of him, the cloak streaming back to the left; frame 4 is stunned, down on one knee, leaning on the sword stuck in the ground, head hanging, teal eyes dim. The feet or the lowest part of the body are on the same line in every column. The design, colors and size stay exactly the same in every column and exactly the same as in the attached reference: do not enlarge or shrink the body to fill a column, even when a pose is lower or wider. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold angular shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 64 blocks wide and 64 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 3 to 5 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

boss_hollowking_summon｜空王第二段：召喚｜轉成 512×128（4 格，每格 128×128） 像素｜生圖比例 用最寬的橫圖，4 格等寬排開

請附定案的 `boss_hollowking`。小怪由遊戲另外畫，圖裡不要有別的怪。

```
The same giant hollow king as in the attached reference picture, facing right exactly like the reference. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 4 poses of the same subject side by side in 4 equal columns, with a clear magenta gap between neighbours. Read left to right: frame 1 lifts the greatsword point-down with both hands; frame 2 drives the sword into the ground in front of him; frame 3 the cloak of dark tide spreads wide to both sides along the ground like a thick low puddle with a few teal cracks; frame 4 the cloak pulls back in and he starts to stand up. The feet or the lowest part of the body are on the same line in every column. The design, colors and size stay exactly the same in every column and exactly the same as in the attached reference: do not enlarge or shrink the body to fill a column, even when a pose is lower or wider. No other creatures. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold angular shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 64 blocks wide and 64 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 3 to 5 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

boss_hollowking_acid｜空王第三段：放出一圈酸液｜轉成 512×128（4 格，每格 128×128） 像素｜生圖比例 用最寬的橫圖，4 格等寬排開

請附定案的 `boss_hollowking`。酸液本身由遊戲畫，圖裡只要身體的動作。

```
The same giant hollow king as in the attached reference picture, facing right exactly like the reference. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 4 poses of the same subject side by side in 4 equal columns, with a clear magenta gap between neighbours. Read left to right: frame 1 drops the sword arm and hunches over, holding his chest; frame 2 curls up tighter, the teal cracks in the armor and cloak are at their widest; frame 3 throws both arms out and the head back, the cloak bursting open all around him; frame 4 sinks back, shoulders low, cloak settling. The feet or the lowest part of the body are on the same line in every column. The design, colors and size stay exactly the same in every column and exactly the same as in the attached reference: do not enlarge or shrink the body to fill a column, even when a pose is lower or wider. No projectiles, no rays, no rings. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold angular shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 64 blocks wide and 64 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 3 to 5 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

boss_hollowking_fall｜空王倒下，變回先王｜轉成 768×128（6 格，每格 128×128） 像素｜生圖比例 用最寬的橫圖，6 格等寬排開

請附定案的 `boss_hollowking`。這是整個遊戲最後一個打倒動作，放給玩家看完才進結局，不要血腥。

```
The same giant hollow king as in the attached reference picture, facing right exactly like the reference. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 6 poses of the same subject side by side in 6 equal columns, with a clear magenta gap between neighbours. Read left to right: frame 1 staggers, the sword slipping from his hand; frame 2 falls to both knees; frame 3 the black tide cloak drains away from his shoulders and crumbles into dull grey ash; frame 4 the helmet is gone, and under it is a tired old man with a short grey beard and closed eyes, still kneeling, in the same rusted armor, no teal light left anywhere; frame 5 he bows his head and holds the broken crown out in both hands; frame 6 only the empty rusted armor kneels there, with the old-gold crown lying in front of it. The feet or the lowest part of the body are on the same line in every column. The design, colors and size stay exactly the same in every column and exactly the same as in the attached reference: do not enlarge or shrink the body to fill a column, even when a pose is lower or wider. No blood. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold angular shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 64 blocks wide and 64 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 3 to 5 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

boss_hollowking_stages｜空王三段的頭和王冠｜轉成 192×64（3 格，每格 64×64） 像素｜生圖比例 3:1

請附定案的 `boss_hollowking`。血條旁邊的頭像，也給遊戲參考每一段看起來壞多少。

```
The same giant hollow king as in the attached reference picture, facing right exactly like the reference. Only the head, the crown and the top of the shoulders, seen from the same angle. Draw 3 versions side by side in 3 equal columns, with a clear magenta gap between neighbours. Left: as in the reference, crown broken but complete around the head, eyes dim. Middle: one more point of the crown is gone, the helmet is cracked, teal light in the crack. Right: half of the crown is gone, half of the helmet is broken away and shows only black hollow and one large teal eye. The head is at the same spot and the same size in all three columns. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold angular shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 32 blocks wide and 32 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 3 to 5 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

## 二、三隻守碎片的頭目：招式和倒下（6 張）

這三隻的走路圖已經在遊戲裡，**造型不要變**，每張都要附現在的圖。現在出招和倒下都沒有自己的動作，看起來像在平移。

角獸王的衝撞 `boss_hornking_charge` 提示詞在 [codex_prompts_mechanics_2026-12-25.md](codex_prompts_mechanics_2026-12-25.md) 第三節。那裡寫「先不要生」，是因為當時還沒有衝撞；衝撞已經進正式版了（仍是提議中），**現在可以生**。

boss_hornking_fall｜角獸王倒下｜轉成 480×96（5 格，每格 96×96） 像素｜生圖比例 用最寬的橫圖，5 格等寬排開

請附 `assets/v2/boss_hornking.png`。

```
The same huge horned beast king as in the attached reference picture, facing right exactly like the reference. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 5 poses of the same subject side by side in 5 equal columns, with a clear magenta gap between neighbours. Read left to right: frame 1 rears up in pain; frame 2 stumbles, front legs giving way; frame 3 falls onto its side, one horn cracked; frame 4 lies still, the teal cracks have gone dark; frame 5 the body has sunk into a low heap of black ash with the two horns sticking out. The feet or the lowest part of the body are on the same line in every column. The design, colors and size stay exactly the same in every column and exactly the same as in the attached reference: do not enlarge or shrink the body to fill a column, even when a pose is lower or wider. In the last frame a big old-gold broken crown piece with one point lies on the ground in front of the body, easy to read. No blood. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold angular shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 48 blocks wide and 48 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 3 to 5 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

boss_broodmother_birth｜深淵母巢生小怪｜轉成 512×128（4 格，每格 128×128） 像素｜生圖比例 用最寬的橫圖，4 格等寬排開

請附 `assets/v2/boss_broodmother.png`。小怪由遊戲另外畫。

```
The same huge nest-mother creature with many orange egg sacs as in the attached reference picture, facing right exactly like the reference. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 4 poses of the same subject side by side in 4 equal columns, with a clear magenta gap between neighbours. Read left to right: frame 1 pulls itself together, all egg sacs shrink a little; frame 2 the egg sacs on the back swell up big; frame 3 three of the sacs burst open at the top, the mouth wide open; frame 4 the opened sacs hang empty and wrinkled, the mouth half closed. The feet or the lowest part of the body are on the same line in every column. The design, colors and size stay exactly the same in every column and exactly the same as in the attached reference: do not enlarge or shrink the body to fill a column, even when a pose is lower or wider. No small creatures outside the body. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold angular shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 64 blocks wide and 64 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 3 to 5 large color areas; anything thinner than one block disappears. Keep the dusty rose mouth of the reference, but use no bright pink, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

boss_broodmother_fall｜深淵母巢倒下｜轉成 640×128（5 格，每格 128×128） 像素｜生圖比例 用最寬的橫圖，5 格等寬排開

請附 `assets/v2/boss_broodmother.png`。

```
The same huge nest-mother creature with many orange egg sacs as in the attached reference picture, facing right exactly like the reference. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 5 poses of the same subject side by side in 5 equal columns, with a clear magenta gap between neighbours. Read left to right: frame 1 twists upward with the mouth open; frame 2 several egg sacs burst; frame 3 the body sags, the head drops to the ground; frame 4 all sacs are flat and grey, the roots curl up; frame 5 only a low dry grey husk with curled roots is left. The feet or the lowest part of the body are on the same line in every column. The design, colors and size stay exactly the same in every column and exactly the same as in the attached reference: do not enlarge or shrink the body to fill a column, even when a pose is lower or wider. In the last frame a big old-gold broken crown piece with one point lies on the ground in front of the body, easy to read. No blood. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold angular shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 64 blocks wide and 64 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 3 to 5 large color areas; anything thinner than one block disappears. Keep the dusty rose mouth of the reference, but use no bright pink, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

boss_acidqueen_ring｜酸霧女王放酸液圈｜轉成 384×96（4 格，每格 96×96） 像素｜生圖比例 用最寬的橫圖，4 格等寬排開

請附 `assets/v2/boss_acidqueen.png`。酸液由遊戲另外畫。

```
The same tall insect queen with translucent wings and a green acid abdomen as in the attached reference picture, facing right exactly like the reference. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 4 poses of the same subject side by side in 4 equal columns, with a clear magenta gap between neighbours. Read left to right: frame 1 folds the wings and curls the abdomen under the body; frame 2 the green abdomen swells to its biggest; frame 3 the wings snap wide open and the abdomen squeezes empty, the body lifted high on the legs; frame 4 settles back, the abdomen small and pale. The feet or the lowest part of the body are on the same line in every column. The design, colors and size stay exactly the same in every column and exactly the same as in the attached reference: do not enlarge or shrink the body to fill a column, even when a pose is lower or wider. No projectiles, no rays, no rings. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold angular shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 48 blocks wide and 48 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 3 to 5 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

boss_acidqueen_fall｜酸霧女王倒下｜轉成 480×96（5 格，每格 96×96） 像素｜生圖比例 用最寬的橫圖，5 格等寬排開

請附 `assets/v2/boss_acidqueen.png`。

```
The same tall insect queen with translucent wings and a green acid abdomen as in the attached reference picture, facing right exactly like the reference. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 5 poses of the same subject side by side in 5 equal columns, with a clear magenta gap between neighbours. Read left to right: frame 1 is thrown back, wings spread; frame 2 the wings tear, the body tips over; frame 3 falls on its side, legs folding in; frame 4 lies still, legs curled, the abdomen has lost its green; frame 5 only a dry brown empty shell with two torn wings is left. The feet or the lowest part of the body are on the same line in every column. The design, colors and size stay exactly the same in every column and exactly the same as in the attached reference: do not enlarge or shrink the body to fill a column, even when a pose is lower or wider. In the last frame a big old-gold broken crown piece with one point lies on the ground in front of the body, easy to read. No blood. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold angular shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 48 blocks wide and 48 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 3 to 5 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

## 三、王冠（2 張）

crown_shards｜三塊王冠碎片｜轉成 96×32（3 格，每格 32×32） 像素｜生圖比例 3:1

打倒頭目後掉在地上的東西，也是選單裡的圖示。左到右：角獸王、深淵母巢、酸霧女王。

```
Three broken pieces of an old royal crown of worn dull gold with a wide plain band and three big points, each point with one simple stone: a dark horn-brown stone on the left point, an amber stone on the middle point, a moss-green stone on the right point. Draw the 3 pieces side by side in 3 equal columns, with a clear magenta gap between neighbours. Each piece is one third of the crown: one big point with its stone and a part of the band, with rough broken ends. Left column: the piece with the horn-brown stone; middle column: the amber stone; right column: the moss-green stone. All three are the same size and lie at a slight angle. Seen from the front and slightly from above. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold angular shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 16 blocks wide and 16 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 3 to 5 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

crown_progress｜王座廳的王冠：0～3 塊｜轉成 256×48（4 格，每格 64×48） 像素｜生圖比例 用橫圖，4 格等寬排開

放在王城，拿到一塊就換下一格。**先生 `crown_shards`，這張附著它生**，碎片要一樣。

```
The same crown as in the attached reference pieces, resting on a dark moss-green velvet cushion on a low grey stone stand. Draw 4 states side by side in 4 equal columns, with a clear magenta gap between neighbours. Left to right: 1 the empty cushion with only a faint round dent; 2 only the piece with the horn-brown stone stands on the cushion; 3 the horn-brown and the amber piece joined together, the right third missing; 4 the complete crown with all three points, the joins still visible as dark lines. The cushion and the stand are exactly the same and at the same spot in every column. Seen from the front and slightly from above. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold angular shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 32 blocks wide and 24 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 3 to 5 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

## 四、結局（2 張）

整張滿版的圖，沒有洋紅背景。遊戲會在圖的下方放字幕，下面四分之一留暗、留簡單，不要畫字。

ending_throne｜結局一：舊王座｜轉成 640×400 像素｜生圖比例 16:10

請附 `assets/town_hub/hub_backdrop.png`（王城的畫風）和定案的 `boss_hollowking`（盔甲和王冠要一樣）。

```
Full-screen story illustration in detailed pixel art. Inside the ruined throne hall of a fallen kingdom at the end of the night. Seen from the side: a tall broken stone throne in the middle, an empty rusted suit of armor sitting on it with its head bowed, dead dry black roots of the dark tide crumbling to grey ash on the steps. Through a big hole in the wall behind the throne the first pale gold light of dawn falls into the hall and onto an old-gold crown with three points that lies on the lowest step. Four small figures of tired survivors with a lantern stand at the left edge, seen from behind. Match the attached picture of the royal city for the pixel style, the colors, the buildings and the grey slate roofs. Quiet, sad and hopeful, not cute. Muted slate grey, moss green and dusty ochre, with the warm light only near the hole and the crown. The lower quarter of the picture is dark simple floor without important details. No text, no letters, no frame, no UI.
```

ending_dawn｜結局二：第一個沒有怪的早晨｜轉成 640×400 像素｜生圖比例 16:10

請附 `assets/town_hub/hub_backdrop.png`，城要是同一座。

```
Full-screen story illustration in detailed pixel art. The first morning after the dark tide has gone. The same royal city as in the attached picture stands on its hill in clear early daylight with a pale blue and soft gold sky, smoke rising from a few chimneys, repaired walls and an open gate. On the road in the foreground a wooden wagon pulled by a huge woolly beast comes home, seen from behind and small, with a few people walking next to it and others waving at the gate. The last thin strips of dark tide fade away at the far horizon. Match the attached picture of the royal city for the pixel style, the colors, the buildings and the grey slate roofs. Calm and hopeful, serious medieval people with normal adult proportions, not cute. The lower quarter of the picture is a dark simple grassy slope without important details. No text, no letters, no frame, no UI.
```
