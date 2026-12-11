# 給 Codex 的像素圖提示詞（全部物件、武器、角色，2026-12-11）

**還沒放進遊戲。** 凱昀要用 Codex 生「真正的像素圖」。這份把之前給的物件提示詞（實際 44 個）原樣放進來（不用重寫），再補上遊戲裡其他所有要畫的東西。

## 每一張都要照做（貼給 Codex 時放在最前面）

```
Make real pixel art, not a painting shrunk down:
- The PNG is exactly the size written for that item (width × height in pixels). Draw every pixel at that size. Do not upscale, do not draw big and shrink.
- Transparent background. Every pixel is either fully opaque or fully transparent (no semi-transparent edges, no anti-aliasing, no blur, no gradients that smear).
- At most 32 colors per image. Muted earthy palette, the same palette across all images.
- Same camera for everything: high top-down 3/4 view, looking down at about 45 degrees. Light from the upper left. 1-pixel dark outline on objects and characters (not on ground tiles).
- Where a prompt says "plain white background", use a transparent background instead.
- For sprite sheets: frames in one horizontal row, left to right, no gaps, every frame the same size, feet on the same line.
- File name = the English name before the first "｜", plus .png.
```

## 尺寸和格子

- 1 格 = 32×32 像素。人大約 1 格寬、1.5 格高（32×48）。小屋約 3～4 格寬。
- 每條的格式：`英文檔名｜中文｜圖片寬×高｜種類｜佔幾格`。
  - 佔格 = 圖片在地圖上蓋住幾格，寬、高各除以 32 無條件進位。
  - 動畫圖的佔格是一格動畫的大小。
  - 44 個舊提示詞的佔格照原本寫的。
- 角色和怪都畫「朝右」：遊戲往左走時會左右翻。
- 武器在場上的圖一律朝右畫：遊戲會照飛的方向旋轉。

## 不用生的

- 戰車 Lv1～Lv5（PixelLab 已經生了像素圖）。
- 拉車的動物：設計還在等兩位確認 D-030／D-031。

## 一、之前的 44 個物件（原樣，不用重寫；之前說 45 個，實際數是 44 個）

### 45-一、建築

ruin_chapel｜128×144｜大建築｜佔 4×4 格
```
A ruined small stone chapel. High top-down 3/4 view, camera looking down at about 45 degrees: the large slate roof is clearly seen from above and fills the top two thirds of the building, half of the roof collapsed showing dark wooden beams inside; below the roof only the front wall is visible, facing the bottom of the image, with a pointed wooden door in the center; a cracked bell tower on the left seen from above; moss and ivy on grey stone, rubble at the base. No side walls visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated building centered with a small margin, nothing else in the image, plain white background.
```

ruin_hut｜112×96｜小建築｜佔 3×3 格
```
A small ruined wooden hut. High top-down 3/4 view, camera looking down at about 45 degrees: the thatched roof is clearly seen from above and fills the top two thirds of the hut, caved in on one side showing broken rafters; below the roof only the front wall is visible, facing the bottom of the image, with a plank door in the center and one small shuttered window; loose planks and weeds at the base. No side walls visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated building centered with a small margin, nothing else in the image, plain white background.
```

ruin_barn｜128×112｜中建築｜佔 4×3 格
```
A ruined wooden barn. High top-down 3/4 view, camera looking down at about 45 degrees: the wide wooden plank roof is clearly seen from above and fills the top two thirds of the barn, half collapsed with missing boards and exposed beams and hay visible inside; below the roof only the front wall is visible, facing the bottom of the image, with a large double barn door in the center, one door hanging off its hinge. No side walls visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated building centered with a small margin, nothing else in the image, plain white background.
```

ruin_burnt｜128×112｜中建築｜佔 4×3 格
```
A burnt-down village house. High top-down 3/4 view, camera looking down at about 45 degrees: the roof is burned away so we look down into the house from above and see charred black beams, ash and burnt debris on the floor inside the soot-blackened stone walls; the front wall faces the bottom of the image with an empty doorway; a thin wisp of grey smoke. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated building centered with a small margin, nothing else in the image, plain white background.
```

ruin_forge｜128×112｜中建築｜佔 4×3 格
```
A ruined blacksmith forge. High top-down 3/4 view, camera looking down at about 45 degrees: the wooden roof is clearly seen from above and fills the top two thirds, part of it fallen in so a rusty anvil and cold stone furnace are visible inside from above; a tall stone chimney on the right seen from above; the open front faces the bottom of the image, held up by two wooden posts; broken tools on the ground. No side walls visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated building centered with a small margin, nothing else in the image, plain white background.
```

ruin_gatehouse｜128×144｜大建築｜佔 4×4 格
```
A ruined stone gatehouse. High top-down 3/4 view, camera looking down at about 45 degrees: the tops of two square stone towers on the left and right and the wall walk between them are clearly seen from above, with crumbling battlements and moss in the stone joints; below, the front wall faces the bottom of the image with a wide arched gateway and a broken wooden gate in the center; fallen stones at the base. No side walls visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated building centered with a small margin, nothing else in the image, plain white background.
```

ruin_manor｜144×128｜大建築｜佔 5×4 格
```
A ruined stone manor house. High top-down 3/4 view, camera looking down at about 45 degrees: the large slate roof with two wings is clearly seen from above and fills the top two thirds of the building, one wing collapsed showing beams inside, a toppled chimney on top; below the roof only the wide front wall is visible, facing the bottom of the image, with a central double door, stone steps and a row of broken windows; ivy on the walls. No side walls visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated building centered with a small margin, nothing else in the image, plain white background.
```

ruin_twostory｜112×144｜大建築｜佔 4×4 格
```
A ruined two-story timber-framed house. High top-down 3/4 view, camera looking down at about 45 degrees: the steep shingle roof is clearly seen from above and fills the top half of the building, one corner collapsed showing broken floorboards inside, a sagging chimney on top; below the roof only the front wall is visible, facing the bottom of the image: an upper floor of white plaster and dark timber beams with two windows over a stone ground floor with a wooden door. No side walls visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated building centered with a small margin, nothing else in the image, plain white background.
```

ruin_windmill｜112×144｜大建築｜佔 3×4 格
```
A ruined stone windmill. High top-down 3/4 view, camera looking down at about 45 degrees: the cone-shaped wooden cap is clearly seen from above with missing shingles, four broken wooden sails spread out and seen from above, one sail snapped and hanging; below, the round stone tower with a small wooden door faces the bottom of the image; moss on the lower stones. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated building centered with a small margin, nothing else in the image, plain white background.
```

ruin_wall_arch｜96×80｜牆段｜佔 3×2 格
```
A crumbling section of old stone wall with a broken archway in the middle, running left to right. High top-down 3/4 view, camera looking down at about 45 degrees: the thick top surface of the wall is clearly seen from above, uneven and broken, with moss and weeds on top; the front face of the wall faces the bottom of the image; a few loose stones at the base. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

ruin_wall_window｜96×80｜牆段｜佔 3×2 格
```
A crumbling section of old stone wall with an empty window opening, running left to right. High top-down 3/4 view, camera looking down at about 45 degrees: the thick top surface of the wall is clearly seen from above with a broken uneven edge; the front face with the cracked window frame faces the bottom of the image; ivy hanging over one side, rubble at the base. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

ruin_wall_barrels｜96×64｜牆段｜佔 3×2 格
```
A broken low stone wall running left to right with two old wooden barrels and a small crate in front of it. High top-down 3/4 view, camera looking down at about 45 degrees: the top of the wall and the round lids of the barrels are clearly seen from above; one barrel cracked; the front of the wall faces the bottom of the image. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object group centered with a small margin, nothing else in the image, plain white background.
```

house_small｜112×96｜小建築｜佔 3×3 格
```
A small intact wooden cottage. High top-down 3/4 view, camera looking down at about 45 degrees: the thick thatched roof is clearly seen from above and fills the top two thirds of the cottage, with a small stone chimney on top; below the roof only the front wall is visible, facing the bottom of the image, with a wooden door in the center, one window with a warm glow on each side and a wooden step. No side walls visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated building centered with a small margin, nothing else in the image, plain white background.
```

house_stone｜128×112｜中建築｜佔 4×3 格
```
A small intact stone house. High top-down 3/4 view, camera looking down at about 45 degrees: the dark wooden shingle roof is clearly seen from above and fills the top two thirds of the house, a stone chimney on the right of the roof; below the roof only the grey fieldstone front wall is visible, facing the bottom of the image, with an arched wooden door in the center, two small windows and a lantern beside the door. No side walls visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated building centered with a small margin, nothing else in the image, plain white background.
```

well｜64×80｜小設施｜佔 2×2 格
```
An old round stone well. High top-down 3/4 view, camera looking down at about 45 degrees: the small wooden roof on two posts is clearly seen from above, and under it the round dark opening of the well is visible from above; a rope and wooden bucket hang from the crank; the front of the stone ring faces the bottom of the image; moss on the stones. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

### 45-二、樹木、植物、石頭

tree_round｜112×128｜大樹｜佔 3×4 格
```
A big old oak tree. High top-down 3/4 view, camera looking down at about 45 degrees: the wide round canopy made of many clustered leaf clumps is clearly seen from above and covers most of the image, lighter green on top and darker underneath; only the lower part of the thick brown trunk and its spreading roots are visible below the canopy. Dark fantasy wilderness setting, muted earthy greens, soft light from the upper left, 1-pixel dark outline. Single isolated tree centered with a small margin, nothing else in the image, plain white background.
```

tree_pine｜64×112｜高樹｜佔 2×4 格
```
A tall dark green pine tree. High top-down 3/4 view, camera looking down at about 45 degrees: layered drooping branches seen from slightly above, getting narrower toward the pointed top, lighter green on the top surfaces of the branches; a short brown trunk visible at the base. Dark fantasy wilderness setting, muted earthy greens, soft light from the upper left, 1-pixel dark outline. Single isolated tree centered with a small margin, nothing else in the image, plain white background.
```

tree_dead｜80×112｜枯樹｜佔 3×4 格
```
A dead leafless tree. High top-down 3/4 view, camera looking down at about 45 degrees: bare crooked branches spread outward and are seen from above, a twisted grey-brown trunk with cracked bark and a hollow, roots at the base. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated tree centered with a small margin, nothing else in the image, plain white background.
```

stump｜48×48｜小物件｜佔 2×2 格
```
A cut tree stump. High top-down 3/4 view, camera looking down at about 45 degrees: the flat top with visible growth rings is clearly seen from above, the bark side faces the bottom of the image, thick roots spread into the ground, a little moss on one side. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

log_fallen｜80×48｜中物件｜佔 3×2 格
```
A fallen mossy log lying horizontally on the ground. High top-down 3/4 view, camera looking down at about 45 degrees: the top of the log is clearly seen from above with patches of green moss and a small mushroom; rough brown bark; one broken jagged end and one cut end showing rings. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

bush_round｜64×56｜灌木｜佔 2×2 格
```
A round dense green bush made of many small leaf clusters. High top-down 3/4 view, camera looking down at about 45 degrees: the rounded top is clearly seen from above, lighter green on top and darker at the bottom edge. Dark fantasy wilderness setting, muted earthy greens, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

bush_berry｜64×56｜灌木｜佔 2×2 格
```
A round green bush dotted with small clusters of red berries. High top-down 3/4 view, camera looking down at about 45 degrees: the rounded leafy top is clearly seen from above, lighter green on top and darker at the bottom edge. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

grass_tuft｜32×32｜地面小物｜佔 1×1 格
```
A small tuft of tall wild grass. High top-down 3/4 view, camera looking down at about 45 degrees: blades fanning outward and upward, seen from above, green with lighter tips, a few blades bending. Dark fantasy wilderness setting, muted earthy greens, soft light from the upper left. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

flowers_red｜32×32｜地面小物｜佔 1×1 格
```
A small patch of red wildflowers. High top-down 3/4 view, camera looking down at about 45 degrees: five or six round red blossoms clearly seen from above among green leaves and stems. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

flowers_yellow｜32×32｜地面小物｜佔 1×1 格
```
A small patch of yellow wildflowers. High top-down 3/4 view, camera looking down at about 45 degrees: five or six round yellow blossoms clearly seen from above among green leaves and stems. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

mushrooms｜32×32｜地面小物｜佔 1×1 格
```
A small cluster of three brown forest mushrooms of different sizes. High top-down 3/4 view, camera looking down at about 45 degrees: the round spotted caps are clearly seen from above, short pale stems below. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

reeds｜32×48｜地面小物｜佔 1×2 格
```
A clump of tall water reeds and cattails. High top-down 3/4 view, camera looking down at about 45 degrees: thin green leaves spreading outward, seen from above, brown cattail seed heads on top. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

rocks_small｜32×32｜地面小物｜佔 1×1 格
```
Three small grey stones of different sizes grouped together. High top-down 3/4 view, camera looking down at about 45 degrees: their rounded tops are clearly seen from above, a little moss on one. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

rock_big｜64×56｜中物件｜佔 2×2 格
```
A large grey boulder. High top-down 3/4 view, camera looking down at about 45 degrees: the rough cracked top surface is clearly seen from above with patches of green moss, the front side faces the bottom of the image, a few small pebbles at its base. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

### 45-三、光源

campfire_lit｜48×48｜光源｜佔 1×1 格
```
A campfire. High top-down 3/4 view, camera looking down at about 45 degrees: a ring of grey stones clearly seen from above with crossed burning logs inside, bright orange and yellow flames rising from the middle, glowing embers. Dark fantasy wilderness setting, muted earthy colors with bright warm flames, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

campfire_out｜48×48｜地面小物｜佔 1×1 格
```
An unlit campfire. High top-down 3/4 view, camera looking down at about 45 degrees: a ring of grey stones clearly seen from above with charred black logs and grey ash inside, no flames. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

brazier｜32×48｜光源｜佔 1×1 格
```
An iron brazier. High top-down 3/4 view, camera looking down at about 45 degrees: the round metal bowl is seen from above, filled with glowing coals and bright orange flames, standing on three short legs. Dark fantasy wilderness setting, muted earthy colors with bright warm flames, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

torch_stand｜16×48｜光源｜佔 1×1 格
```
A tall thin standing wooden torch planted in the ground. High top-down 3/4 view, camera looking down at about 45 degrees: the cloth-wrapped top with a bright orange flame is seen from slightly above, a thin wooden pole below. Dark fantasy wilderness setting, muted earthy colors with a bright warm flame, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

lantern_post｜32×64｜光源｜佔 1×2 格
```
A wooden lantern post. High top-down 3/4 view, camera looking down at about 45 degrees: the top of the post and its short arm are seen from above, an iron lantern hanging from the arm glowing warm yellow. Dark fantasy wilderness setting, muted earthy colors with a warm glow, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

candles｜32×32｜光源｜佔 1×1 格
```
A cluster of four melted white candles of different heights on a flat stone. High top-down 3/4 view, camera looking down at about 45 degrees: the tops of the candles and the stone are seen from above, wax dripping down, small bright flames. Dark fantasy wilderness setting, muted earthy colors with small warm flames, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

### 45-四、雜物、資源

amphora_broken｜32×32｜地面小物｜佔 1×1 格
```
A small broken clay jar lying on its side on the ground. High top-down 3/4 view, camera looking down at about 45 degrees: the jar and its broken rim are seen from above, a few clay shards beside it. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

pillar_broken｜64×40｜中物件｜佔 2×1 格
```
A fallen broken stone pillar lying horizontally on the ground. High top-down 3/4 view, camera looking down at about 45 degrees: the top of the pillar is clearly seen from above, cracked into two pieces, a carved capital at one end, moss in the cracks. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

barrels｜48×48｜小物件｜佔 1×1 格
```
Two old wooden barrels with dark iron bands standing side by side. High top-down 3/4 view, camera looking down at about 45 degrees: the round wooden lids are clearly seen from above, the curved sides face the bottom of the image, one barrel slightly taller. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object group centered with a small margin, nothing else in the image, plain white background.
```

crates｜48×48｜小物件｜佔 1×1 格
```
A stack of three old wooden crates, two on the bottom and one on top. High top-down 3/4 view, camera looking down at about 45 degrees: the top faces of the crates are clearly seen from above, the front faces toward the bottom of the image, worn planks with nails, one crate with a broken corner. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object group centered with a small margin, nothing else in the image, plain white background.
```

cart_broken｜80×56｜中物件｜佔 3×2 格
```
A broken wooden farm cart. High top-down 3/4 view, camera looking down at about 45 degrees: the empty cart bed with cracked side boards is clearly seen from above, tilted to one side because one wheel is missing, the other wheel intact, a broken handle resting on the ground. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

fence_broken｜64×40｜中物件｜佔 2×1 格
```
A short section of broken wooden fence running left to right. High top-down 3/4 view, camera looking down at about 45 degrees: the tops of three posts and two rails are seen from above, the front faces the bottom of the image, one rail snapped and hanging down. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

signpost｜32×48｜小物件｜佔 1×2 格
```
An old wooden signpost with two blank arrow-shaped boards pointing left and right. High top-down 3/4 view, camera looking down at about 45 degrees: the tops of the boards and the post are seen from above, a weathered post planted in the ground. No text on the boards. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

ore_node｜48×40｜資源｜佔 2×1 格
```
A grey rock outcrop with shiny orange-brown iron ore veins. High top-down 3/4 view, camera looking down at about 45 degrees: the top of the rock is clearly seen from above with the ore veins running across it, a few small loose ore chunks at the base. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

herb｜32×32｜資源｜佔 1×1 格
```
A small healing herb plant. High top-down 3/4 view, camera looking down at about 45 degrees: broad green leaves spreading outward seen from above, a few softly glowing pale blue flower buds in the middle. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left. Single isolated object centered with a small margin, nothing else in the image, plain white background.
```

## 二、補齊的物件（遊戲和示範地圖有用到、45 個裡沒有的）

grass_s｜小草叢｜32×32｜地面小物｜佔 1×1 格
```
A small tuft of short green grass blades. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

grass_big｜大草叢｜48×48｜地面小物｜佔 2×2 格
```
A thick clump of tall wild grass with a few seed heads. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

grass_tall｜高草｜48×48｜地面小物｜佔 2×2 格
```
A tall clump of long swaying grass, slightly yellow at the tips. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

grass_weeds｜雜草｜48×48｜地面小物｜佔 2×2 格
```
A messy patch of mixed weeds and broad leaves. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

grass_flower｜開花草叢｜32×32｜地面小物｜佔 1×1 格
```
A small grass tuft with three tiny white flowers. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

grass_low｜矮草片｜32×32｜地面小物｜佔 1×1 格
```
A low flat patch of short grass hugging the ground. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

grass_patch｜草片｜48×48｜地面小物｜佔 2×2 格
```
A wider low patch of grass and clover hugging the ground. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

bush_leafy｜葉灌木｜48×48｜灌木｜佔 2×2 格
```
A leafy round green bush with layered broad leaves. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

bush_big｜大灌木｜48×48｜灌木｜佔 2×2 格
```
A large dense dark green bush. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

bush_wide｜寬灌木｜64×48｜灌木｜佔 2×2 格
```
A wide low hedge-like bush, wider than tall. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

daisies｜雛菊｜32×32｜地面小物｜佔 1×1 格
```
A small cluster of white daisies with yellow centers. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

wildflowers｜野花｜32×32｜地面小物｜佔 1×1 格
```
A small cluster of mixed purple, white and yellow wildflowers. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

clover｜三葉草｜32×32｜地面小物｜佔 1×1 格
```
A low patch of clover leaves with two tiny pink flowers. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

lavender｜薰衣草｜32×32｜地面小物｜佔 1×1 格
```
A small clump of lavender stalks with purple flower spikes. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

lilypad｜睡蓮葉｜32×32｜水上小物｜佔 1×1 格
```
Two round floating lily pads with one small pink water lily, lying flat on water. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

stones_s｜小石堆｜32×32｜地面小物｜佔 1×1 格
```
Three small grey stones half sunk in the ground. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

stones_m｜中石堆｜32×32｜地面小物｜佔 1×1 格
```
A few medium grey stones with moss on top. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

mossy_rock｜青苔石｜48×32｜中物件｜佔 2×1 格
```
A medium boulder covered with green moss on its top. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

tree_m｜中樹｜112×112｜大樹｜佔 4×4 格
```
A medium round leafy tree with a thick trunk and a full green canopy. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

tree_l｜大樹｜144×128｜大樹｜佔 5×4 格
```
A large old broad leafy tree with a wide dense canopy and thick roots. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

tree_tall｜高瘦樹｜64×96｜高樹｜佔 2×3 格
```
A tall narrow leafy tree with an oval canopy. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

tree_s｜小樹｜64×80｜中樹｜佔 2×3 格
```
A young small leafy tree with a thin trunk. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

beast_bones｜巨獸骸骨｜112×80｜地標｜佔 4×3 格
```
The huge skeleton of a giant horned beast lying on the ground: ribs, spine and a horned skull, grass growing between the bones. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

camp_abandoned｜廢棄營地｜64×64｜地標｜佔 2×2 格
```
An abandoned camp: a torn canvas tent, a cold fire pit ringed with stones and a bedroll. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

shrine｜路邊神龕｜32×48｜地標｜佔 1×2 格
```
A small stone roadside shrine with a little roof and a worn offering bowl. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

statue_broken｜斷掉的雕像｜32×48｜地標｜佔 1×2 格
```
A broken stone statue of a robed figure, the head missing, cracks and moss. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

graves｜墓地｜64×48｜地標｜佔 2×2 格
```
A small graveyard: three weathered tombstones and a wooden grave marker. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

scarecrow｜稻草人｜32×48｜地標｜佔 1×2 格
```
A tattered scarecrow on a wooden cross with a straw hat. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

woodpile｜柴堆｜48×32｜資源｜佔 2×1 格
```
A neat pile of chopped firewood logs, cut ends facing the viewer. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

stone_node｜可以敲的石頭｜80×64｜資源｜佔 3×2 格
```
A large grey rock outcrop that can be mined, with visible cracks. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

crystal_node｜綠晶簇｜32×48｜資源｜佔 1×2 格
```
A cluster of pale green glowing crystals growing out of rock. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

haystack｜乾草堆｜48×48｜地標｜佔 2×2 格
```
A round haystack, slightly collapsed on one side. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

berry_basket｜莓果籃｜16×16｜地面小物｜佔 1×1 格
```
A small woven basket full of red berries. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

gold_node｜金礦石｜48×32｜資源｜佔 2×1 格
```
A rock with glinting gold ore veins. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

cage｜牢籠｜48×64｜設施｜佔 2×2 格
```
An iron cage with vertical bars and a padlocked door, big enough to hold one person, empty inside so a person sprite can be drawn behind it. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

chest｜寶箱｜32×32｜道具｜佔 1×1 格
```
A small wooden treasure chest with iron bands, closed. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```


## 三、暗潮侵蝕（黑潮的東西：深紫、黑、發著病態的青綠光）

corrupt_tree｜侵蝕的樹｜64×80｜地標｜佔 2×3 格
```
A dead tree corrupted by a dark tide: black twisted bark, dripping dark purple ooze, faint sickly teal glow in the cracks. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

corrupt_crystal｜侵蝕水晶｜32×32｜地標｜佔 1×1 格
```
A cluster of dark purple crystals with a sickly teal glow. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

corrupt_rock｜侵蝕的石頭｜48×32｜地標｜佔 2×1 格
```
A rock half swallowed by black tar-like ooze with purple veins. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

corrupt_bush｜侵蝕的灌木｜32×32｜地標｜佔 1×1 格
```
A withered black bush with purple thorns. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

corrupt_totem｜黑潮圖騰｜16×32｜地標｜佔 1×1 格
```
A small crooked totem of bone and black wood wrapped in purple rags. High top-down 3/4 view, camera looking down at about 45 degrees, the top surfaces are clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

corrupt_pool｜黑泥池｜48×32｜地面｜佔 2×1 格
```
A small pool of bubbling black ooze with a purple sheen, flat on the ground. High top-down 3/4 view, camera looking down at about 45 degrees, so the round shape on the ground looks like a wide oval. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```


## 四、地面圖塊（1 格 32×32；要能無縫拼接）

ground_plains｜王國平原草地 ×4 種｜32×32｜地面｜佔 1×1 格
```
Top-down short green grass ground texture, natural variation, a few tiny blades. Make 4 variants in one row (128×32), each tile seamless with itself and with the others. Muted earthy colors, soft light from the upper left, no outline. The tile must repeat seamlessly on all four sides, no visible border or frame, fully opaque.
```

ground_swamp｜黑潮沼澤地面 ×4 種｜32×32｜地面｜佔 1×1 格
```
Top-down damp dark teal-green swamp grass ground with small wet dark patches. Make 4 variants in one row (128×32). Muted earthy colors, soft light from the upper left, no outline. The tile must repeat seamlessly on all four sides, no visible border or frame, fully opaque.
```

ground_ash｜灰燼荒原地面 ×4 種｜32×32｜地面｜佔 1×1 格
```
Top-down grey-black scorched earth with ash and a few tiny glowing embers. Make 4 variants in one row (128×32). Muted earthy colors, soft light from the upper left, no outline. The tile must repeat seamlessly on all four sides, no visible border or frame, fully opaque.
```

road_dirt｜戰車走的泥土路｜32×64｜地面｜佔 1×2 格
```
A horizontal dirt road segment seen from straight above: packed brown earth with two wheel ruts in the middle, small pebbles, the top and bottom edges blend into short grass with an irregular natural border. Muted earthy colors, soft light from the upper left, no outline. The tile must repeat seamlessly left and right, no visible border or frame, fully opaque.
```

river_v｜直的河｜96×32｜地面｜佔 3×1 格
```
A vertical river segment seen from above: clear blue water flowing down the middle with soft ripples, muddy banks and short grass on the left and right edges. Muted earthy colors, soft light from the upper left, no outline. The tile must repeat seamlessly top and bottom, no visible border or frame, fully opaque.
```

bridge｜木橋｜112×64｜地面｜佔 4×2 格
```
A wooden plank bridge running left to right across a river, planks laid across the direction of travel, low rails on the top and bottom edges. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

pond｜小水塘｜96×80｜地面｜佔 3×3 格
```
A small natural pond with muddy edges, reeds on one side and a few ripples. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

mud_pool｜黑潮泥沼｜96×96｜地面｜佔 3×3 格
```
A sunken pool of thick dark mud with ripples and floating green duckweed, the upper edge in shadow and the lower edge catching light. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

ash_vent｜火裂縫｜96×64｜地面｜佔 3×2 格
```
A jagged crack in scorched black ground, deep red-orange glow inside the crack. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```


## 五、王城的建築（每張 3 個等級，橫排；建築正面朝下）

town_lumberyard｜伐木場｜384×112（3 格動畫，每格 128×112）｜王城建築｜佔 4×4 格
```
A building for a frontier royal town, a lumber yard: a sawhorse, stacked logs and a small open shed; level 2 adds a saw pit and more logs, level 3 adds a water-powered saw building. High top-down 3/4 view, camera looking down at about 45 degrees: roofs and tops are seen from above, only the front faces the bottom of the image, no side walls visible. Muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background. Sprite sheet: 3 frames in one horizontal row, left to right: level 1, level 2, level 3. Each frame is exactly 128×112 pixels, the whole image is 384×112; same size and same feet position in every frame, no gaps or lines between frames.
```

town_quarry｜採石場｜384×112（3 格動畫，每格 128×112）｜王城建築｜佔 4×4 格
```
A building for a frontier royal town, a stone quarry: a shallow cut in a rock face with stone blocks; level 2 adds a wooden crane, level 3 adds a big stone yard and a cart. High top-down 3/4 view, camera looking down at about 45 degrees: roofs and tops are seen from above, only the front faces the bottom of the image, no side walls visible. Muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background. Sprite sheet: 3 frames in one horizontal row, left to right: level 1, level 2, level 3. Each frame is exactly 128×112 pixels, the whole image is 384×112; same size and same feet position in every frame, no gaps or lines between frames.
```

town_workshop｜戰車工坊｜432×128（3 格動畫，每格 144×128）｜王城建築｜佔 5×4 格
```
A building for a frontier royal town, a wagon workshop: an open timber shed with a wagon wheel and tools; level 2 is a bigger shed with a forge, level 3 a large barn-like workshop with a half-built armored wagon inside. High top-down 3/4 view, camera looking down at about 45 degrees: roofs and tops are seen from above, only the front faces the bottom of the image, no side walls visible. Muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background. Sprite sheet: 3 frames in one horizontal row, left to right: level 1, level 2, level 3. Each frame is exactly 144×128 pixels, the whole image is 432×128; same size and same feet position in every frame, no gaps or lines between frames.
```

town_wall｜城牆｜384×96（3 格動畫，每格 128×96）｜王城建築｜佔 4×3 格
```
A building for a frontier royal town, a section of town wall running left to right: level 1 wooden palisade, level 2 stone wall, level 3 thick stone wall with battlements and a small tower. High top-down 3/4 view, camera looking down at about 45 degrees: roofs and tops are seen from above, only the front faces the bottom of the image, no side walls visible. Muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background. Sprite sheet: 3 frames in one horizontal row, left to right: level 1, level 2, level 3. Each frame is exactly 128×96 pixels, the whole image is 384×96; same size and same feet position in every frame, no gaps or lines between frames.
```


## 六、掉在地上的道具和資源圖示

pickup_meat｜烤肉（回血）｜16×16｜道具｜佔 1×1 格
```
A roasted meat drumstick. Tiny 16×16 game pickup, seen from above at about 45 degrees, chunky readable silhouette, 1-pixel dark outline, transparent background.
```

pickup_magnet｜磁石（吸道具）｜16×16｜道具｜佔 1×1 格
```
A red and silver horseshoe magnet. Tiny 16×16 game pickup, seen from above at about 45 degrees, chunky readable silhouette, 1-pixel dark outline, transparent background.
```

pickup_shockwave｜震波（清怪）｜16×16｜道具｜佔 1×1 格
```
A round black bomb with a lit fuse. Tiny 16×16 game pickup, seen from above at about 45 degrees, chunky readable silhouette, 1-pixel dark outline, transparent background.
```

pickup_hourglass｜沙漏（定住怪）｜16×16｜道具｜佔 1×1 格
```
A small brass hourglass with blue sand. Tiny 16×16 game pickup, seen from above at about 45 degrees, chunky readable silhouette, 1-pixel dark outline, transparent background.
```

orb_nutrient｜養分｜16×16｜道具｜佔 1×1 格
```
A small glowing green droplet-shaped orb. Tiny 16×16 game pickup, seen from above at about 45 degrees, chunky readable silhouette, 1-pixel dark outline, transparent background.
```

orb_xp｜經驗｜16×16｜道具｜佔 1×1 格
```
A small blue flame-shaped gem. Tiny 16×16 game pickup, seen from above at about 45 degrees, chunky readable silhouette, 1-pixel dark outline, transparent background.
```

icon_bone｜獸骨（局外貨幣）｜16×16｜道具｜佔 1×1 格
```
A single white beast bone. Tiny 16×16 game pickup, seen from above at about 45 degrees, chunky readable silhouette, 1-pixel dark outline, transparent background.
```

icon_wood｜木頭｜16×16｜道具｜佔 1×1 格
```
Two short chopped logs. Tiny 16×16 game pickup, seen from above at about 45 degrees, chunky readable silhouette, 1-pixel dark outline, transparent background.
```

icon_stone｜石頭｜16×16｜道具｜佔 1×1 格
```
Two grey stone blocks. Tiny 16×16 game pickup, seen from above at about 45 degrees, chunky readable silhouette, 1-pixel dark outline, transparent background.
```

icon_nutrient_pack｜養分包｜16×16｜道具｜佔 1×1 格
```
A small cloth sack glowing green at the opening. Tiny 16×16 game pickup, seen from above at about 45 degrees, chunky readable silhouette, 1-pixel dark outline, transparent background.
```


## 七、武器（每把兩張：武器欄圖示＋在場上的樣子；場上的會被遊戲旋轉的，一律朝右畫）

### 飛刀 → 進化：千刃

icon_knife｜飛刀 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
A throwing knife. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_knife｜飛刀 場上｜16×16｜武器特效｜佔 1×1 格
```
A single steel throwing knife flying to the right. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

icon_knife_evo｜千刃 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
An upgraded, more ornate and glowing version of a throwing knife, with a golden trim. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_knife_evo｜千刃 場上｜32×32｜武器特效｜佔 1×1 格
```
Five glowing steel knives in a fan, flying to the right. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

### 旋斧 → 進化：風暴斧

icon_axe｜旋斧 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
A spinning hand axe. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_axe｜旋斧 場上｜32×32｜武器特效｜佔 1×1 格
```
A hand axe seen from above, blade facing out, as if spinning. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

icon_axe_evo｜風暴斧 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
An upgraded, more ornate and glowing version of a spinning hand axe, with a golden trim. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_axe_evo｜風暴斧 場上｜48×48｜武器特效｜佔 2×2 格
```
A larger axe crackling with storm wind. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

### 落雷 → 進化：雷暴

icon_thunder｜落雷 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
A lightning strike. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_thunder｜落雷 場上｜32×96｜武器特效｜佔 1×3 格
```
A bright vertical lightning bolt striking down from the top, small burst where it hits the ground at the bottom. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

icon_thunder_evo｜雷暴 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
An upgraded, more ornate and glowing version of a lightning strike, with a golden trim. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_thunder_evo｜雷暴 場上｜48×112｜武器特效｜佔 2×4 格
```
A thick lightning strike with a crackling explosion at the bottom. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

### 火環 → 進化：烈焰環

icon_firering｜火環 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
A ring of fire. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_firering｜火環 場上｜128×96｜武器特效｜佔 4×3 格
```
A thin ring of flames lying flat on the ground, seen from above at 45 degrees so it is a wide oval, empty in the middle. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

icon_firering_evo｜烈焰環 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
An upgraded, more ornate and glowing version of a ring of fire, with a golden trim. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_firering_evo｜烈焰環 場上｜128×96｜武器特效｜佔 4×3 格
```
A ring of roaring tall flames lying on the ground, wide oval. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

### 長矛 → 進化：三叉戟

icon_spear｜長矛 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
A spear. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_spear｜長矛 場上｜64×16｜武器特效｜佔 2×1 格
```
A long spear thrusting to the right, motion lines behind it. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

icon_spear_evo｜三叉戟 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
An upgraded, more ornate and glowing version of a spear, with a golden trim. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_spear_evo｜三叉戟 場上｜64×24｜武器特效｜佔 2×1 格
```
A trident thrusting to the right with sea-green energy. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

### 連鎖閃電 → 進化：萬雷鏈

icon_chain｜連鎖閃電 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
A chain lightning. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_chain｜連鎖閃電 場上｜64×24｜武器特效｜佔 2×1 格
```
A jagged horizontal electric arc from left to right, bright blue-white core. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

icon_chain_evo｜萬雷鏈 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
An upgraded, more ornate and glowing version of a chain lightning, with a golden trim. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_chain_evo｜萬雷鏈 場上｜64×32｜武器特效｜佔 2×1 格
```
A thick crackling chain of lightning from left to right. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

### 毒池 → 進化：瘴氣沼

icon_poison｜毒池 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
A poison pool. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_poison｜毒池 場上｜64×48｜武器特效｜佔 2×2 格
```
A puddle of bubbling green poison lying flat on the ground. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

icon_poison_evo｜瘴氣沼 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
An upgraded, more ornate and glowing version of a poison pool, with a golden trim. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_poison_evo｜瘴氣沼 場上｜96×64｜武器特效｜佔 3×2 格
```
A large toxic swamp puddle with rising green fumes. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

### 寒霜 → 進化：冰封

icon_frost｜寒霜 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
A frost burst. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_frost｜寒霜 場上｜128×96｜武器特效｜佔 4×3 格
```
A ring of frost and ice shards spreading on the ground, a wide oval seen from above. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

icon_frost_evo｜冰封 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
An upgraded, more ornate and glowing version of a frost burst, with a golden trim. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_frost_evo｜冰封 場上｜128×96｜武器特效｜佔 4×3 格
```
A large ring of ice spikes on the ground, wide oval. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

### 迴旋鏢 → 進化：雙月刃

icon_boomerang｜迴旋鏢 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
A boomerang. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_boomerang｜迴旋鏢 場上｜32×32｜武器特效｜佔 1×1 格
```
A curved wooden boomerang. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

icon_boomerang_evo｜雙月刃 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
An upgraded, more ornate and glowing version of a boomerang, with a golden trim. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_boomerang_evo｜雙月刃 場上｜32×32｜武器特效｜佔 1×1 格
```
Two crescent blades spinning, silver and pale blue. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

### 血鐮 → 進化：血月鐮

icon_scythe｜血鐮 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
A blood scythe slash. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_scythe｜血鐮 場上｜64×48｜武器特效｜佔 2×2 格
```
A red crescent slash arc sweeping to the right. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

icon_scythe_evo｜血月鐮 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
An upgraded, more ornate and glowing version of a blood scythe slash, with a golden trim. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_scythe_evo｜血月鐮 場上｜96×72｜武器特效｜佔 3×3 格
```
A full circle of red slash arcs, wide oval on the ground. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

### 隕石 → 進化：流星雨

icon_meteor｜隕石 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
A meteor. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_meteor｜隕石 場上｜48×64｜武器特效｜佔 2×2 格
```
A burning rock falling down-right with a flame trail behind it. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

icon_meteor_evo｜流星雨 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
An upgraded, more ornate and glowing version of a meteor, with a golden trim. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_meteor_evo｜流星雨 場上｜64×64｜武器特效｜佔 2×2 格
```
Three burning rocks falling down-right with flame trails. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

### 聖光 → 進化：天使庇護

icon_holy｜聖光 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
A holy light. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_holy｜聖光 場上｜128×96｜武器特效｜佔 4×3 格
```
A circle of warm golden light on the ground with a soft pillar of light rising, a wide oval seen from above. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

icon_holy_evo｜天使庇護 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
An upgraded, more ornate and glowing version of a holy light, with a golden trim. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_holy_evo｜天使庇護 場上｜128×96｜武器特效｜佔 4×3 格
```
A wide golden circle with feather-shaped light rising from it, wide oval. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

### 十字弩 → 進化：八方弩

icon_crossbow｜十字弩 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
A crossbow bolt. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_crossbow｜十字弩 場上｜32×16｜武器特效｜佔 1×1 格
```
A short crossbow bolt flying to the right. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

icon_crossbow_evo｜八方弩 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
An upgraded, more ornate and glowing version of a crossbow bolt, with a golden trim. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_crossbow_evo｜八方弩 場上｜48×48｜武器特效｜佔 2×2 格
```
A burst of eight short bolts flying out in eight directions. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

### 震地錘 → 進化：地裂

icon_hammer｜震地錘 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
A ground slam. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_hammer｜震地錘 場上｜96×64｜武器特效｜佔 3×2 格
```
Cracks and flying dirt bursting out from a point on the ground, a wide oval seen from above. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

icon_hammer_evo｜地裂 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
An upgraded, more ornate and glowing version of a ground slam, with a golden trim. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_hammer_evo｜地裂 場上｜128×80｜武器特效｜佔 4×3 格
```
A large deep crack splitting the ground with rocks flying. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

### 旋風 → 進化：龍捲

icon_whirlwind｜旋風 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
A whirlwind. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_whirlwind｜旋風 場上｜48×64｜武器特效｜佔 2×2 格
```
A small whirlwind tornado of grey wind with leaves caught in it, standing on the ground. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```

icon_whirlwind_evo｜龍捲 圖示｜32×32｜武器欄圖示｜佔 1×1 格
```
An upgraded, more ornate and glowing version of a whirlwind, with a golden trim. Game inventory icon, the item lies diagonally from bottom-left to top-right, seen from above at about 45 degrees like the rest of the game, chunky readable shapes, muted colors with one bright accent, 1-pixel dark outline, centered, transparent background.
```

fx_whirlwind_evo｜龍捲 場上｜64×96｜武器特效｜佔 2×3 格
```
A tall twisting tornado. High top-down 3/4 view, camera looking down at about 45 degrees. Dark fantasy setting, muted earthy colors, soft light from the upper left. Nothing else in the image, transparent background.
```


## 八、戰車上的塔（每種兩張：一般、進化；塔腳底對齊圖的下緣中央）

tower_arrow｜箭塔｜32×48｜塔｜佔 1×2 格
```
A small defense tower mounted on a wagon deck: a wooden archer tower with an arrow slit and a mounted bow. High top-down 3/4 view, camera looking down at about 45 degrees, the top of the tower is clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

tower_arrow_evo｜連弩塔｜32×48｜塔｜佔 1×2 格
```
The upgraded version of a wooden archer tower with an arrow slit and a mounted bow: a double repeating crossbow on top, more ornate, gold trim. High top-down 3/4 view, camera looking down at about 45 degrees, the top of the tower is clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

tower_cannon｜砲塔｜32×48｜塔｜佔 1×2 格
```
A small defense tower mounted on a wagon deck: a small stone turret with a black cannon. High top-down 3/4 view, camera looking down at about 45 degrees, the top of the tower is clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

tower_cannon_evo｜震地砲｜32×48｜塔｜佔 1×2 格
```
The upgraded version of a small stone turret with a black cannon: a heavier mortar with metal bands, more ornate, gold trim. High top-down 3/4 view, camera looking down at about 45 degrees, the top of the tower is clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

tower_frost｜冰霜塔｜32×48｜塔｜佔 1×2 格
```
A small defense tower mounted on a wagon deck: a pale stone tower topped with a blue ice crystal. High top-down 3/4 view, camera looking down at about 45 degrees, the top of the tower is clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

tower_frost_evo｜永凍塔｜32×48｜塔｜佔 1×2 格
```
The upgraded version of a pale stone tower topped with a blue ice crystal: a large glowing ice crystal and frost spikes, more ornate, gold trim. High top-down 3/4 view, camera looking down at about 45 degrees, the top of the tower is clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

tower_lightning｜雷塔｜32×48｜塔｜佔 1×2 格
```
A small defense tower mounted on a wagon deck: a tower with a copper coil and lightning rod. High top-down 3/4 view, camera looking down at about 45 degrees, the top of the tower is clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

tower_lightning_evo｜雷暴塔｜32×48｜塔｜佔 1×2 格
```
The upgraded version of a tower with a copper coil and lightning rod: crackling arcs around a bigger coil, more ornate, gold trim. High top-down 3/4 view, camera looking down at about 45 degrees, the top of the tower is clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

tower_poison｜毒霧塔｜32×48｜塔｜佔 1×2 格
```
A small defense tower mounted on a wagon deck: a tower with a bubbling green cauldron on top. High top-down 3/4 view, camera looking down at about 45 degrees, the top of the tower is clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

tower_poison_evo｜瘟疫塔｜32×48｜塔｜佔 1×2 格
```
The upgraded version of a tower with a bubbling green cauldron on top: overflowing green fumes and skulls, more ornate, gold trim. High top-down 3/4 view, camera looking down at about 45 degrees, the top of the tower is clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

tower_repair｜修補塔｜32×48｜塔｜佔 1×2 格
```
A small defense tower mounted on a wagon deck: a small wooden tower with a hammer and a healing green lantern. High top-down 3/4 view, camera looking down at about 45 degrees, the top of the tower is clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```

tower_repair_evo｜聖泉塔｜32×48｜塔｜佔 1×2 格
```
The upgraded version of a small wooden tower with a hammer and a healing green lantern: a holy fountain of golden water on top, more ornate, gold trim. High top-down 3/4 view, camera looking down at about 45 degrees, the top of the tower is clearly visible. Dark fantasy wilderness setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline. Single isolated object centered with a small margin, nothing else in the image, transparent background.
```


## 九、英雄（每張 6 格：站著、走路 4 格、倒地）

hero_hunter｜獵人｜192×48（6 格動畫，每格 32×48）｜英雄｜佔 1×2 格
```
Character sprite of a nimble hunter in a green hooded cloak and leather armor, a bandolier of throwing knives across the chest. High top-down 3/4 view, camera looking down at about 45 degrees: the top of the head and the shoulders are visible, the body faces right. Sprite sheet: 6 frames in one horizontal row, left to right: standing idle, walk 1, walk 2, walk 3, walk 4, knocked down lying on the ground. Each frame is exactly 32×48 pixels, the whole image is 192×48; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

hero_warrior｜鬥士｜192×48（6 格動畫，每格 32×48）｜英雄｜佔 1×2 格
```
Character sprite of a sturdy warrior in heavy dented plate and fur, a big hand axe in one hand. High top-down 3/4 view, camera looking down at about 45 degrees: the top of the head and the shoulders are visible, the body faces right. Sprite sheet: 6 frames in one horizontal row, left to right: standing idle, walk 1, walk 2, walk 3, walk 4, knocked down lying on the ground. Each frame is exactly 32×48 pixels, the whole image is 192×48; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

hero_warlock｜術士｜192×48（6 格動畫，每格 32×48）｜英雄｜佔 1×2 格
```
Character sprite of a thin warlock in a dark blue robe with a hood, holding a staff with a crackling lightning crystal. High top-down 3/4 view, camera looking down at about 45 degrees: the top of the head and the shoulders are visible, the body faces right. Sprite sheet: 6 frames in one horizontal row, left to right: standing idle, walk 1, walk 2, walk 3, walk 4, knocked down lying on the ground. Each frame is exactly 32×48 pixels, the whole image is 192×48; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

hero_engineer｜工兵｜192×48（6 格動畫，每格 32×48）｜英雄｜佔 1×2 格
```
Character sprite of an engineer with brass goggles on the forehead, a leather apron with tools, a crossbow on the back. High top-down 3/4 view, camera looking down at about 45 degrees: the top of the head and the shoulders are visible, the body faces right. Sprite sheet: 6 frames in one horizontal row, left to right: standing idle, walk 1, walk 2, walk 3, walk 4, knocked down lying on the ground. Each frame is exactly 32×48 pixels, the whole image is 192×48; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```


## 十、救回來的人（每張 4 格走路）

npc_trapper｜獵戶｜128×48（4 格動畫，每格 32×48）｜人物｜佔 1×2 格
```
Character sprite of a bearded trapper in fur clothes with a bow. High top-down 3/4 view, camera looking down at about 45 degrees: the top of the head and the shoulders are visible, the body faces right. Sprite sheet: 4 frames in one horizontal row, left to right: walk 1, walk 2, walk 3, walk 4. Each frame is exactly 32×48 pixels, the whole image is 128×48; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

npc_herbalist｜藥師｜128×48（4 格動畫，每格 32×48）｜人物｜佔 1×2 格
```
Character sprite of an old white-haired herbalist with a satchel of herbs. High top-down 3/4 view, camera looking down at about 45 degrees: the top of the head and the shoulders are visible, the body faces right. Sprite sheet: 4 frames in one horizontal row, left to right: walk 1, walk 2, walk 3, walk 4. Each frame is exactly 32×48 pixels, the whole image is 128×48; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

npc_veteran｜老兵｜128×48（4 格動畫，每格 32×48）｜人物｜佔 1×2 格
```
Character sprite of a grey-helmeted veteran soldier with a scarred shield. High top-down 3/4 view, camera looking down at about 45 degrees: the top of the head and the shoulders are visible, the body faces right. Sprite sheet: 4 frames in one horizontal row, left to right: walk 1, walk 2, walk 3, walk 4. Each frame is exactly 32×48 pixels, the whole image is 128×48; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

npc_wanderer｜遊民｜128×48（4 格動畫，每格 32×48）｜人物｜佔 1×2 格
```
Character sprite of a wanderer in a ragged brown hooded cloak. High top-down 3/4 view, camera looking down at about 45 degrees: the top of the head and the shoulders are visible, the body faces right. Sprite sheet: 4 frames in one horizontal row, left to right: walk 1, walk 2, walk 3, walk 4. Each frame is exactly 32×48 pixels, the whole image is 128×48; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

npc_soldier｜士兵｜128×48（4 格動畫，每格 32×48）｜人物｜佔 1×2 格
```
Character sprite of a young soldier in a simple helmet and tabard with a spear. High top-down 3/4 view, camera looking down at about 45 degrees: the top of the head and the shoulders are visible, the body faces right. Sprite sheet: 4 frames in one horizontal row, left to right: walk 1, walk 2, walk 3, walk 4. Each frame is exactly 32×48 pixels, the whole image is 128×48; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

npc_villager｜國民｜128×48（4 格動畫，每格 32×48）｜人物｜佔 1×2 格
```
Character sprite of a plain villager in simple linen clothes. High top-down 3/4 view, camera looking down at about 45 degrees: the top of the head and the shoulders are visible, the body faces right. Sprite sheet: 4 frames in one horizontal row, left to right: walk 1, walk 2, walk 3, walk 4. Each frame is exactly 32×48 pixels, the whole image is 128×48; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```


## 十一、黑潮的怪（每張 4 格移動動畫，朝右；大小照遊戲裡的碰撞大小）

enemy_crawler｜爬行者｜128×32（4 格動畫，每格 32×32）｜怪｜佔 1×1 格
```
Monster sprite of a small dark beetle-like crawler with many legs and a sickly teal glow on its back, a creature of the dark tide: black and dark purple body, sickly teal glow. High top-down 3/4 view, camera looking down at about 45 degrees: the top of its back is visible, it moves to the right. Sprite sheet: 4 frames in one horizontal row, left to right: move 1, move 2, move 3, move 4. Each frame is exactly 32×32 pixels, the whole image is 128×32; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

enemy_armored｜重甲｜256×64（4 格動畫，每格 64×64）｜怪｜佔 2×2 格
```
Monster sprite of a hulking armored brute covered in black chitin plates, slow and heavy, a creature of the dark tide: black and dark purple body, sickly teal glow. High top-down 3/4 view, camera looking down at about 45 degrees: the top of its back is visible, it moves to the right. Sprite sheet: 4 frames in one horizontal row, left to right: move 1, move 2, move 3, move 4. Each frame is exactly 64×64 pixels, the whole image is 256×64; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

enemy_charger｜衝鋒者｜128×32（4 格動畫，每格 32×32）｜怪｜佔 1×1 格
```
Monster sprite of a lean beast with a sharp forward horn, built to charge in a straight line, a creature of the dark tide: black and dark purple body, sickly teal glow. High top-down 3/4 view, camera looking down at about 45 degrees: the top of its back is visible, it moves to the right. Sprite sheet: 4 frames in one horizontal row, left to right: move 1, move 2, move 3, move 4. Each frame is exactly 32×32 pixels, the whole image is 128×32; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

enemy_spitter｜吐酸者｜128×32（4 格動畫，每格 32×32）｜怪｜佔 1×1 格
```
Monster sprite of a bloated slug-like creature with a swollen acid sac and a wide mouth, a creature of the dark tide: black and dark purple body, sickly teal glow. High top-down 3/4 view, camera looking down at about 45 degrees: the top of its back is visible, it moves to the right. Sprite sheet: 4 frames in one horizontal row, left to right: move 1, move 2, move 3, move 4. Each frame is exactly 32×32 pixels, the whole image is 128×32; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

enemy_splitter｜分裂者｜192×48（4 格動畫，每格 48×48）｜怪｜佔 2×2 格
```
Monster sprite of a lumpy creature visibly made of two crawlers fused together, a creature of the dark tide: black and dark purple body, sickly teal glow. High top-down 3/4 view, camera looking down at about 45 degrees: the top of its back is visible, it moves to the right. Sprite sheet: 4 frames in one horizontal row, left to right: move 1, move 2, move 3, move 4. Each frame is exactly 48×48 pixels, the whole image is 192×48; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

enemy_bomber｜自爆蟲｜128×32（4 格動畫，每格 32×32）｜怪｜佔 1×1 格
```
Monster sprite of a small bug with a glowing orange swollen abdomen about to burst, a creature of the dark tide: black and dark purple body, sickly teal glow. High top-down 3/4 view, camera looking down at about 45 degrees: the top of its back is visible, it moves to the right. Sprite sheet: 4 frames in one horizontal row, left to right: move 1, move 2, move 3, move 4. Each frame is exactly 32×32 pixels, the whole image is 128×32; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

enemy_healer｜治療者｜128×32（4 格動畫，每格 32×32）｜怪｜佔 1×1 格
```
Monster sprite of a thin hunched creature with a glowing green orb on its back, a creature of the dark tide: black and dark purple body, sickly teal glow. High top-down 3/4 view, camera looking down at about 45 degrees: the top of its back is visible, it moves to the right. Sprite sheet: 4 frames in one horizontal row, left to right: move 1, move 2, move 3, move 4. Each frame is exactly 32×32 pixels, the whole image is 128×32; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

enemy_bat｜飛蝠｜128×32（4 格動畫，每格 32×32）｜怪｜佔 1×1 格
```
Monster sprite of a dark leathery bat-like flyer with tattered wings, hovering above its shadow, a creature of the dark tide: black and dark purple body, sickly teal glow. High top-down 3/4 view, camera looking down at about 45 degrees: the top of its back is visible, it moves to the right. Sprite sheet: 4 frames in one horizontal row, left to right: move 1, move 2, move 3, move 4. Each frame is exactly 32×32 pixels, the whole image is 128×32; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

enemy_burrower｜鑽地蟲｜192×48（4 格動畫，每格 48×48）｜怪｜佔 2×2 格
```
Monster sprite of a segmented worm with a drill-like head, half out of a hole in the ground, a creature of the dark tide: black and dark purple body, sickly teal glow. High top-down 3/4 view, camera looking down at about 45 degrees: the top of its back is visible, it moves to the right. Sprite sheet: 4 frames in one horizontal row, left to right: move 1, move 2, move 3, move 4. Each frame is exactly 48×48 pixels, the whole image is 192×48; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

enemy_siege｜攻城蟲｜192×48（4 格動畫，每格 48×48）｜怪｜佔 2×2 格
```
Monster sprite of a big bug that carries rocks on its back to throw, a creature of the dark tide: black and dark purple body, sickly teal glow. High top-down 3/4 view, camera looking down at about 45 degrees: the top of its back is visible, it moves to the right. Sprite sheet: 4 frames in one horizontal row, left to right: move 1, move 2, move 3, move 4. Each frame is exactly 48×48 pixels, the whole image is 192×48; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

enemy_horned｜角獸｜192×48（4 格動畫，每格 48×48）｜怪｜佔 2×2 格
```
Monster sprite of a smaller horned beast, a juvenile of the horned beast king, a creature of the dark tide: black and dark purple body, sickly teal glow. High top-down 3/4 view, camera looking down at about 45 degrees: the top of its back is visible, it moves to the right. Sprite sheet: 4 frames in one horizontal row, left to right: move 1, move 2, move 3, move 4. Each frame is exactly 48×48 pixels, the whole image is 192×48; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

enemy_thief｜竊食蟲｜128×32（4 格動畫，每格 32×32）｜怪｜佔 1×1 格
```
Monster sprite of a quick small rat-like bug with long fingers that steals glowing food, a creature of the dark tide: black and dark purple body, sickly teal glow. High top-down 3/4 view, camera looking down at about 45 degrees: the top of its back is visible, it moves to the right. Sprite sheet: 4 frames in one horizontal row, left to right: move 1, move 2, move 3, move 4. Each frame is exactly 32×32 pixels, the whole image is 128×32; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

enemy_pod｜爆囊蟲｜128×32（4 格動畫，每格 32×32）｜怪｜佔 1×1 格
```
Monster sprite of a bug covered in pulsing acid pods, a creature of the dark tide: black and dark purple body, sickly teal glow. High top-down 3/4 view, camera looking down at about 45 degrees: the top of its back is visible, it moves to the right. Sprite sheet: 4 frames in one horizontal row, left to right: move 1, move 2, move 3, move 4. Each frame is exactly 32×32 pixels, the whole image is 128×32; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

enemy_shell｜鐵殼蟲｜192×48（4 格動畫，每格 48×48）｜怪｜佔 2×2 格
```
Monster sprite of a beetle with a thick riveted iron-like shell, a creature of the dark tide: black and dark purple body, sickly teal glow. High top-down 3/4 view, camera looking down at about 45 degrees: the top of its back is visible, it moves to the right. Sprite sheet: 4 frames in one horizontal row, left to right: move 1, move 2, move 3, move 4. Each frame is exactly 48×48 pixels, the whole image is 192×48; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

enemy_kidnapper｜擄人怪｜256×64（4 格動畫，每格 64×64）｜怪｜佔 2×2 格
```
Monster sprite of a tall gaunt creature carrying a captured old herbalist over its shoulder, a creature of the dark tide: black and dark purple body, sickly teal glow. High top-down 3/4 view, camera looking down at about 45 degrees: the top of its back is visible, it moves to the right. Sprite sheet: 4 frames in one horizontal row, left to right: move 1, move 2, move 3, move 4. Each frame is exactly 64×64 pixels, the whole image is 256×64; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```


## 十二、頭目（每張 4 格）

boss_hornking｜角獸王｜384×96（4 格動畫，每格 96×96）｜頭目｜佔 3×3 格
```
Boss monster sprite of a huge horned beast king with massive curved horns, black hide and glowing teal cracks, a creature of the dark tide. High top-down 3/4 view, camera looking down at about 45 degrees: the top of its body is visible, it faces right. Sprite sheet: 4 frames in one horizontal row, left to right: idle or move 1, 2, 3, 4. Each frame is exactly 96×96 pixels, the whole image is 384×96; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

boss_broodmother｜深淵母巢｜512×128（4 格動畫，每格 128×128）｜頭目｜佔 4×4 格
```
Boss monster sprite of a huge pulsing nest-mother creature rooted in the ground, many egg sacs, small crawlers emerging, a creature of the dark tide. High top-down 3/4 view, camera looking down at about 45 degrees: the top of its body is visible, it faces right. Sprite sheet: 4 frames in one horizontal row, left to right: idle or move 1, 2, 3, 4. Each frame is exactly 128×128 pixels, the whole image is 512×128; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```

boss_acidqueen｜酸霧女王｜384×96（4 格動畫，每格 96×96）｜頭目｜佔 3×3 格
```
Boss monster sprite of a tall insect queen with translucent wings and a glowing green acid abdomen, a creature of the dark tide. High top-down 3/4 view, camera looking down at about 45 degrees: the top of its body is visible, it faces right. Sprite sheet: 4 frames in one horizontal row, left to right: idle or move 1, 2, 3, 4. Each frame is exactly 96×96 pixels, the whole image is 384×96; same size and same feet position in every frame, no gaps or lines between frames. Dark fantasy setting, muted earthy colors, soft light from the upper left, 1-pixel dark outline, transparent background, nothing else in the image.
```
