# 分工：沙子軒的 AI 做什麼、凱昀的 Claude 做什麼（2026-12-27）

凱昀 12/27 試玩後給了一大批回饋，請兩邊的 AI 分開做，不要做一樣的事。

原則：**沙子軒的 AI 生圖和做聲音，凱昀的 Claude 寫程式和把圖接進遊戲。**

## 凱昀的 Claude 正在做（請不要動）

- 碰撞、爬上巨獸、砍樹進度條、換地圖時騎巨獸走過去、頭目屍體、結局
- 王城的程式：鳥、居民作息、天氣和季節、破敗到繁榮、進城堡見國王
- 戰車升級零件和損傷（立體模型）
- 介面（Issue #422 的五點）、logo、路線地圖、全螢幕黑邊
- 所以這些檔案請先不要改：`game.gd`、`sim.gd`、`logic/`、`view/`、`tests/`、`assets/voxel/`、`assets/town_hub/`、`assets/icon/`、`assets/coarse/`

## 沙子軒的 AI 請做（照順序）

| 順序 | 做什麼 | 要等什麼 |
|---|---|---|
| 1 | 王城往左右延伸：先做 `hub_left`、`hub_right` 並拼成 `hub_wide`（下面 A） | 不用等；拼好先給凱昀看 |
| 2 | 太陽、月亮（2 張，下面 D） | 不用等 |
| 3 | 城堡裡面（1 張，下面 E） | 不用等 |
| 4 | 新動作的聲音（下面 F） | 不用等 |
| 5 | 寬圖的空地版 `hub_wide_backdrop`（下面 A） | 凱昀看過 `hub_wide` |
| 6 | 冬天：先 `hub_wide_winter`，再空地版（下面 B） | 凱昀看過 `hub_wide` |
| 7 | 一開始破敗的王城 `hub_wide_ruined`（下面 C） | 凱昀看過 `hub_wide` |

- 圖放 `art_drafts/split_2026-12-27/source/`，聲音放 `art_drafts/split_2026-12-27/sound/`。
- 只放原圖和聲音檔，不要改 `assets/` 和程式；接進遊戲由凱昀的 Claude 做。
- 畫好的圖和 IMAGE 1 疊在一起看：沒有要改的東西，邊緣差超過 4 個像素就重生。另外放一張半透明疊圖在 `review/`。
- PR #408 裡的四張冬天、中午提示詞都不用生：冬天改用這份的寬圖，中午繼續由程式調光。
- 頭目的走路、招式、倒下 #420 已經生好了，不用再生。其他舊清單（#373、#396、#407、#415）照原本的 Issue，已經生好的不要再生。

## 每一張都要加在最後的共同規則

```
Realistic dark-fantasy pixel art, same finish as IMAGE 1: one uniform pixel size over the whole picture, crisp clusters, no blur, no soft glow, no bloom, no anti-aliasing, no scattered single-pixel noise, no text, no people or creatures besides the subject described. Not cute, not cartoon.
```

## A. 王城往左右延伸

全螢幕的寬螢幕左右會空出來，凱昀也想要城門左邊多一點、採石場推到最右邊、多一個巨獸休息的地方。左右各多畫 400 像素，拼起來是 **2385×992**。遊戲的鏡頭會左右移動，所以一般 16:9 的螢幕也看得到兩邊。

原圖是 `art_drafts/town_hub_v8_2026-12-15/source/hub_master_sunset.png`（1585×992，下面叫「原圖」）。A 的 IMAGE 1 是**先貼好的 1585×992 畫布**，空白的地方填純洋紅 #FF00FF。

拼接線在原圖的 x=1000：線的左邊用 `hub_left`，右邊用 `hub_right`。原圖裡的兩隻鳥、酒館的煙留著，新畫的地方不要加。

交三個檔：`hub_left.png`、`hub_right.png`、拼好的 `hub_wide.png`（2385×992）。

hub_left｜畫布左邊 400 像素是洋紅，右邊 1185 像素貼原圖的 x=0 到 1185
```
IMAGE 1 is a town picture whose left 400 pixels are flat magenta. Replace only the magenta area and keep the other 1185 pixels exactly as they are, to the pixel. Continue the hills, sky, sunset clouds, city wall and ground to the left without any visible seam. This is outside the city gate: the dirt road leaves the gate arch and curves away to the lower left edge. The city wall continues left and ends in a round corner tower partly hidden by trees. In front of the wall, beside the road, is a resting place for one enormous pack beast: a wide flat clearing of trampled earth and straw, a long low stone trough filled with water, a hay rack, two very thick wooden hitching posts with iron rings and heavy rope, and a simple open lean-to roof of dark timber. The clearing is empty: no animal. The clearing is at least 260 pixels wide so a huge animal fits. Same perspective, same horizon height, same light from the low sun.
```

hub_right｜畫布左邊 1185 像素貼原圖的 x=400 到 1585，右邊 400 像素是洋紅。IMAGE 2 是原圖，看採石場長什麼樣子
```
IMAGE 1 is a town picture whose right 400 pixels are flat magenta. IMAGE 2 is the full original town. Do two things.
1. Move the quarry work yard (wooden crane with hanging block, open tool shed, stacks of cut blocks, handcart, loose blocks and the pale stone floor under them, all in the lower right) 400 pixels to the right, same size and same design, so that it ends at the new right edge, with stepped cut rock faces behind it. Fill the place where the yard was with a gentle grassy slope, a few natural rocks, low bushes, and a dirt cart track that leads from the small wooden bridge to the quarry.
2. Replace the magenta area so that the castle hill, forest, rocks and sky continue to the right edge without any visible seam.
Everything else stays exactly as it is, to the pixel: the castle, the forest, the lumber mill, the water wheel, the rock wall directly below the water wheel, the stream, both bridges and all houses. Same perspective and same light.
```

hub_wide_backdrop｜空地版。遊戲用它加上單棟建築的圖，組出還沒升級的樣子。左、右兩張用 `hub_backdrop.png` 貼畫布，座標和拼接線同上；IMAGE 2 都是拼好的 `hub_wide.png`，只看位置。

左邊：
```
IMAGE 1 is a town picture with empty building plots; its left 400 pixels are flat magenta. IMAGE 2 is the finished wide town, for layout only. Replace only the magenta area. Paint the same sky, distant hills, road and beast resting place (clearing, trough, hay rack, hitching posts, open lean-to) as in IMAGE 2. Do not paint the city wall or the corner tower: where they stand in IMAGE 2, paint trees and grass that join the existing left edge of the town without a visible seam. Everything else stays exactly as it is, to the pixel.
```

右邊：
```
IMAGE 1 is a town picture with empty building plots; its right 400 pixels are flat magenta. IMAGE 2 is the finished wide town, for layout only. Move the empty quarry plot (the bare earth in the lower right) 400 pixels to the right, so it lies exactly under the quarry in IMAGE 2. Where the plot was, paint the same grassy slope, rocks, bushes and cart track as in IMAGE 2. Replace the magenta area so the hills, rocks, forest and sky continue as in IMAGE 2. Do not draw any building, crane, shed, wall or block pile. Everything else stays exactly as it is, to the pixel.
```

## B. 冬天的王城

凱昀看了現在的冬天覺得：整棟房子都變白、山和天空融在一起、雪一點一點太顆粒、河應該結冰。

冬天、破敗都用拼好的 `hub_wide.png` 當 IMAGE 1，輸出也是 2385×992。工具一次畫不了這麼寬，就分左右兩張（各 1585×992，中間重疊 785 像素），先畫左邊，再把左邊畫好的重疊部分貼進右邊的畫布一起給，拼接線同樣在原圖的 x=1000。

空地版 `hub_wide_backdrop_winter` 用同一段提示詞，IMAGE 1 改成 `hub_wide_backdrop.png`，再附冬天那張當 IMAGE 2，兩張除了空地以外要一模一樣，提示詞最後再加這一句：`Do not add any object that is not in IMAGE 1. The empty building plots stay empty.`

hub_wide_winter｜2385×992
```
Edit IMAGE 1 into midwinter. Keep the same camera and framing, and keep every building, tree, road, wall and rock in exactly the same place with the same outline. Change only the season.
Snow lies only on surfaces that face up: roof tops, battlement tops, wall tops, fence tops, the upper side of rocks and log piles, and the ground. Snow on each roof is one smooth continuous blanket with a clean thick edge at the eaves; the walls, doors, windows, beams, chimneys and everything under the eaves keep their original stone and wood colours with no snow at all. Trees carry snow only on the top of the crown; the lower half of the crown, the branches and the trunk stay dark and bare of snow. The stream and the mill race are frozen: flat blue-grey ice with a few long cracks and snow along the banks, icicles on the stopped water wheel. The distant mountains stay clearly readable: dark blue-grey rock with sharp ridges, snow only on the peaks and upper slopes, and every mountain layer has a different value, clearly darker than the sky behind it. The dirt roads are trodden brown earth with clean snow banks on both sides. Snow is off-white with pale blue shadow shapes in large calm areas, never pure white, with no speckles and no dotted texture. The sky, the sun and the light direction stay as in IMAGE 1. Remove the chimney smoke and the birds.
```

## C. 一開始破敗的王城

遊戲一開始王城是破的，救回來的人越多越熱鬧。中間的階段由程式一棟一棟換，所以破的和好的位置要對得上。

hub_wide_ruined｜IMAGE 1：`hub_wide.png`｜2385×992
```
Edit IMAGE 1 into the same town after years of neglect and an old attack. Keep the same camera and framing, and keep every building, road, wall and tree in exactly the same place with the same footprint. Roofs have large holes with broken rafters and missing slates, walls are cracked with fallen stones at the foot, windows are dark and some are boarded with planks, doors hang open, the market stalls have torn canvas, the smithy furnace is cold, the water wheel has broken paddles, the crane has a snapped rope, fences are broken, weeds grow through the paving, the red banners on the city gate are torn and faded. The city wall has two collapsed battlements. The castle still stands but has one broken tower roof and no banners. No fire, no lit windows, no bodies, no skeletons. The beast resting place outside the gate is overgrown, with a collapsed lean-to. Remove the chimney smoke and the birds. Damage only removes parts: nothing extends outside the original outline of each building.
```

## D. 太陽和月亮

程式會讓它們沿著弧線從左邊升起、到最高、從右邊落下，所以只要生圓盤，不用畫位置。IMAGE 1 是原圖，只看畫風。每張都是純洋紅 #FF00FF 背景、圖在正中間、四周留白。

hub_sun_disc｜一橫列 3 個，由左到右：剛升起、正午、快落下
```
Three versions of the same sun disc in one horizontal row, equal size, equal spacing, flat #FF00FF background. Left: just above the horizon, deep orange, slightly darker at the lower edge. Middle: high noon, pale warm yellow. Right: setting, red-orange with two thin dark cloud bands crossing the lower part. Flat stepped shading in four or five colours, hard pixel edge, no rays, no halo, no face.
```

hub_moon_disc｜一橫列 5 個：眉月、上弦、滿月、下弦、殘月
```
Five phases of the same moon in one horizontal row, equal size, equal spacing, flat #FF00FF background, from left to right: thin waxing crescent, first quarter, full moon, last quarter, thin waning crescent. Pale bone-white with blue-grey seas and a few craters that stay in the same position in every phase. The dark side is not drawn. Hard pixel edge, no halo, no face.
```

## E. 城堡裡面

城堡要變成講故事的地方：玩家進去見國王。破敗的王國，不是華麗的宮殿。

國王的人物圖**先不要生**：主線提議裡的先王就是最終頭目空王，坐在王座上的這位是誰，要等兩位成員決定。

throne_room｜IMAGE 1：原圖（看石頭顏色和畫風）｜1585×992
```
Interior of the grey stone castle in IMAGE 1, seen straight on from the entrance with a slight view from above. A long hall: a worn dark red carpet leads to a raised stone dais with a tall plain wooden throne, empty. Two rows of thick stone columns, iron braziers with low fire, tall narrow windows with pale evening light, faded torn banners in the same dark red. One corner of the roof is broken and rubble lies below it. The middle of the floor is open so characters can stand there. Heavy, quiet, worn. Same stone colours as the castle in IMAGE 1.
```

## F. 新動作的聲音

用不花錢的做法（程式合成，或可商用的免費素材並附出處）；要花錢的工具先問沙子軒。每個給一個 `.ogg`，單聲道，聲音小一點、不要刺耳。`assets/` 裡已經有的聲音不要重做。清單：

- 爬梯子、踩上木甲板（各 1 個，短）
- 巨獸起步走、長路上的腳步（循環，約 4 秒）
- 戰車受損：木頭裂開（小、中、大各 1 個）
- 王城：雨、雪天的風、水車轉動、市場人聲（各 1 個循環，約 10 秒）
- 進城堡大門、王座廳的環境聲（循環，約 10 秒）

（由 Claude 撰寫）
