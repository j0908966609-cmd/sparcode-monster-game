# PixelLab 提示詞（重生 codex_native_2026-12-11 的 209 項）

由 `tools/build_prompts.py` 從 `../../codex_native_2026-12-11/manifest.json` 產生，不要手改；
要改規則就改程式再跑一次。原本的 `codex_native_2026-12-11/prompts.md` 不動（它的檢查程式會讀它）。

## 共同規則（修掉舊提示詞的三個矛盾）

- 風格：`docs/評估/PixelLab實測計畫.md` §0 的字串，原樣接在每條後面：

  ```
  top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
  ```

- 鏡頭：全部「從上方 3/4 俯視」。人物、怪、頭目再加「身體朝右」（遊戲往左走時翻轉）。
- 背景：全部透明（舊 44 條寫的白底一律改透明）。只有地面圖塊不透明、無外框。
- 地面：舊標頭寫 32×32、內文要 128×32 四格 → 一次生 128×32 四格，再切成 4 張 32×32。
- 動畫：先生第 1 格，再用 `animate_image` 生 4 格移動；英雄多一張倒地（以站姿做 img2img）。
  王城建築 3 個等級：等級 2、3 用等級 1 做 img2img，外觀才連貫。
- 光從左上、不畫地面陰影（陰影由遊戲畫）。提示詞不寫任何其他遊戲名稱，不拿其他遊戲的圖當參考。
- 戰車 Lv1～5 和拉車動物不在這份裡（已另外生成／還沒定案）。

## 預估額度：249 次（不含重生）

- object：89 項，89 次
- icon：41 項，41 次
- ground：3 項，3 次
- ground_strip：2 項，2 次
- town：4 項，12 次
- fx：30 項，30 次
- tower：12 項，12 次
- hero：4 項，12 次
- npc：6 項，12 次
- enemy：15 項，30 次
- boss：3 項，6 次

## object

### ruin_chapel.png｜128×144｜大建築｜佔 4×4 格｜1 次
```
A ruined small stone chapel. the large slate roof is clearly seen from above and fills the top two thirds of the building, half of the roof collapsed showing dark wooden beams inside; below the roof only the front wall is visible, facing the bottom of the image, with a pointed wooden door in the center; a cracked bell tower on the left seen from above; moss and ivy on grey stone, rubble at the base, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### ruin_hut.png｜112×96｜小建築｜佔 3×3 格｜1 次
```
A small ruined wooden hut. the thatched roof is clearly seen from above and fills the top two thirds of the hut, caved in on one side showing broken rafters; below the roof only the front wall is visible, facing the bottom of the image, with a plank door in the center and one small shuttered window; loose planks and weeds at the base, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### ruin_barn.png｜128×112｜中建築｜佔 4×3 格｜1 次
```
A ruined wooden barn. the wide wooden plank roof is clearly seen from above and fills the top two thirds of the barn, half collapsed with missing boards and exposed beams and hay visible inside; below the roof only the front wall is visible, facing the bottom of the image, with a large double barn door in the center, one door hanging off its hinge, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### ruin_burnt.png｜128×112｜中建築｜佔 4×3 格｜1 次
```
A burnt-down village house. the roof is burned away so we look down into the house from above and see charred black beams, ash and burnt debris on the floor inside the soot-blackened stone walls; the front wall faces the bottom of the image with an empty doorway; a thin wisp of grey smoke, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### ruin_forge.png｜128×112｜中建築｜佔 4×3 格｜1 次
```
A ruined blacksmith forge. the wooden roof is clearly seen from above and fills the top two thirds, part of it fallen in so a rusty anvil and cold stone furnace are visible inside from above; a tall stone chimney on the right seen from above; the open front faces the bottom of the image, held up by two wooden posts; broken tools on the ground, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### ruin_gatehouse.png｜128×144｜大建築｜佔 4×4 格｜1 次
```
A ruined stone gatehouse. the tops of two square stone towers on the left and right and the wall walk between them are clearly seen from above, with crumbling battlements and moss in the stone joints; below, the front wall faces the bottom of the image with a wide arched gateway and a broken wooden gate in the center; fallen stones at the base, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### ruin_manor.png｜144×128｜大建築｜佔 5×4 格｜1 次
```
A ruined stone manor house. the large slate roof with two wings is clearly seen from above and fills the top two thirds of the building, one wing collapsed showing beams inside, a toppled chimney on top; below the roof only the wide front wall is visible, facing the bottom of the image, with a central double door, stone steps and a row of broken windows; ivy on the walls, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### ruin_twostory.png｜112×144｜大建築｜佔 4×4 格｜1 次
```
A ruined two-story timber-framed house. the steep shingle roof is clearly seen from above and fills the top half of the building, one corner collapsed showing broken floorboards inside, a sagging chimney on top; below the roof only the front wall is visible, facing the bottom of the image: an upper floor of white plaster and dark timber beams with two windows over a stone ground floor with a wooden door, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### ruin_windmill.png｜112×144｜大建築｜佔 3×4 格｜1 次
```
A ruined stone windmill. the cone-shaped wooden cap is clearly seen from above with missing shingles, four broken wooden sails spread out and seen from above, one sail snapped and hanging; below, the round stone tower with a small wooden door faces the bottom of the image; moss on the lower stones, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### ruin_wall_arch.png｜96×80｜牆段｜佔 3×2 格｜1 次
```
A crumbling section of old stone wall with a broken archway in the middle, running left to right. the thick top surface of the wall is clearly seen from above, uneven and broken, with moss and weeds on top; the front face of the wall faces the bottom of the image; a few loose stones at the base, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### ruin_wall_window.png｜96×80｜牆段｜佔 3×2 格｜1 次
```
A crumbling section of old stone wall with an empty window opening, running left to right. the thick top surface of the wall is clearly seen from above with a broken uneven edge; the front face with the cracked window frame faces the bottom of the image; ivy hanging over one side, rubble at the base, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### ruin_wall_barrels.png｜96×64｜牆段｜佔 3×2 格｜1 次
```
A broken low stone wall running left to right with two old wooden barrels and a small crate in front of it. the top of the wall and the round lids of the barrels are clearly seen from above; one barrel cracked; the front of the wall faces the bottom of the image, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### house_small.png｜112×96｜小建築｜佔 3×3 格｜1 次
```
A small intact wooden cottage. the thick thatched roof is clearly seen from above and fills the top two thirds of the cottage, with a small stone chimney on top; below the roof only the front wall is visible, facing the bottom of the image, with a wooden door in the center, one window with a warm glow on each side and a wooden step, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### house_stone.png｜128×112｜中建築｜佔 4×3 格｜1 次
```
A small intact stone house. the dark wooden shingle roof is clearly seen from above and fills the top two thirds of the house, a stone chimney on the right of the roof; below the roof only the grey fieldstone front wall is visible, facing the bottom of the image, with an arched wooden door in the center, two small windows and a lantern beside the door, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### well.png｜64×80｜小設施｜佔 2×2 格｜1 次
```
An old round stone well. the small wooden roof on two posts is clearly seen from above, and under it the round dark opening of the well is visible from above; a rope and wooden bucket hang from the crank; the front of the stone ring faces the bottom of the image; moss on the stones, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### tree_round.png｜112×128｜大樹｜佔 3×4 格｜1 次
```
A big old oak tree. the wide round canopy made of many clustered leaf clumps is clearly seen from above and covers most of the image, lighter green on top and darker underneath; only the lower part of the thick brown trunk and its spreading roots are visible below the canopy, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### tree_pine.png｜64×112｜高樹｜佔 2×4 格｜1 次
```
A tall dark green pine tree. layered drooping branches seen from slightly above, getting narrower toward the pointed top, lighter green on the top surfaces of the branches; a short brown trunk visible at the base, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### tree_dead.png｜80×112｜枯樹｜佔 3×4 格｜1 次
```
A dead leafless tree. bare crooked branches spread outward and are seen from above, a twisted grey-brown trunk with cracked bark and a hollow, roots at the base, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### stump.png｜48×48｜小物件｜佔 2×2 格｜1 次
```
A cut tree stump. the flat top with visible growth rings is clearly seen from above, the bark side faces the bottom of the image, thick roots spread into the ground, a little moss on one side, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### log_fallen.png｜80×48｜中物件｜佔 3×2 格｜1 次
```
A fallen mossy log lying horizontally on the ground. the top of the log is clearly seen from above with patches of green moss and a small mushroom; rough brown bark; one broken jagged end and one cut end showing rings, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### bush_round.png｜64×56｜灌木｜佔 2×2 格｜1 次
```
A round dense green bush made of many small leaf clusters. the rounded top is clearly seen from above, lighter green on top and darker at the bottom edge, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### bush_berry.png｜64×56｜灌木｜佔 2×2 格｜1 次
```
A round green bush dotted with small clusters of red berries. the rounded leafy top is clearly seen from above, lighter green on top and darker at the bottom edge, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### grass_tuft.png｜32×32｜地面小物｜佔 1×1 格｜1 次
```
A small tuft of tall wild grass. blades fanning outward and upward, seen from above, green with lighter tips, a few blades bending, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### flowers_red.png｜32×32｜地面小物｜佔 1×1 格｜1 次
```
A small patch of red wildflowers. five or six round red blossoms clearly seen from above among green leaves and stems, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### flowers_yellow.png｜32×32｜地面小物｜佔 1×1 格｜1 次
```
A small patch of yellow wildflowers. five or six round yellow blossoms clearly seen from above among green leaves and stems, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### mushrooms.png｜32×32｜地面小物｜佔 1×1 格｜1 次
```
A small cluster of three brown forest mushrooms of different sizes. the round spotted caps are clearly seen from above, short pale stems below, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### reeds.png｜32×48｜地面小物｜佔 1×2 格｜1 次
```
A clump of tall water reeds and cattails. thin green leaves spreading outward, seen from above, brown cattail seed heads on top, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### rocks_small.png｜32×32｜地面小物｜佔 1×1 格｜1 次
```
Three small grey stones of different sizes grouped together. their rounded tops are clearly seen from above, a little moss on one, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### rock_big.png｜64×56｜中物件｜佔 2×2 格｜1 次
```
A large grey boulder. the rough cracked top surface is clearly seen from above with patches of green moss, the front side faces the bottom of the image, a few small pebbles at its base, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### campfire_lit.png｜48×48｜光源｜佔 1×1 格｜1 次
```
A campfire. a ring of grey stones clearly seen from above with crossed burning logs inside, bright orange and yellow flames rising from the middle, glowing embers, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### campfire_out.png｜48×48｜地面小物｜佔 1×1 格｜1 次
```
An unlit campfire. a ring of grey stones clearly seen from above with charred black logs and grey ash inside, no flames, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### brazier.png｜32×48｜光源｜佔 1×1 格｜1 次
```
An iron brazier. the round metal bowl is seen from above, filled with glowing coals and bright orange flames, standing on three short legs, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### torch_stand.png｜16×48｜光源｜佔 1×1 格｜1 次
```
A tall thin standing wooden torch planted in the ground. the cloth-wrapped top with a bright orange flame is seen from slightly above, a thin wooden pole below, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### lantern_post.png｜32×64｜光源｜佔 1×2 格｜1 次
```
A wooden lantern post. the top of the post and its short arm are seen from above, an iron lantern hanging from the arm glowing warm yellow, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### candles.png｜32×32｜光源｜佔 1×1 格｜1 次
```
A cluster of four melted white candles of different heights on a flat stone. the tops of the candles and the stone are seen from above, wax dripping down, small bright flames, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### amphora_broken.png｜32×32｜地面小物｜佔 1×1 格｜1 次
```
A small broken clay jar lying on its side on the ground. the jar and its broken rim are seen from above, a few clay shards beside it, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### pillar_broken.png｜64×40｜中物件｜佔 2×1 格｜1 次
```
A fallen broken stone pillar lying horizontally on the ground. the top of the pillar is clearly seen from above, cracked into two pieces, a carved capital at one end, moss in the cracks, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### barrels.png｜48×48｜小物件｜佔 1×1 格｜1 次
```
Two old wooden barrels with dark iron bands standing side by side. the round wooden lids are clearly seen from above, the curved sides face the bottom of the image, one barrel slightly taller, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### crates.png｜48×48｜小物件｜佔 1×1 格｜1 次
```
A stack of three old wooden crates, two on the bottom and one on top. the top faces of the crates are clearly seen from above, the front faces toward the bottom of the image, worn planks with nails, one crate with a broken corner, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### cart_broken.png｜80×56｜中物件｜佔 3×2 格｜1 次
```
A broken wooden farm cart. the empty cart bed with cracked side boards is clearly seen from above, tilted to one side because one wheel is missing, the other wheel intact, a broken handle resting on the ground, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fence_broken.png｜64×40｜中物件｜佔 2×1 格｜1 次
```
A short section of broken wooden fence running left to right. the tops of three posts and two rails are seen from above, the front faces the bottom of the image, one rail snapped and hanging down, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### signpost.png｜32×48｜小物件｜佔 1×2 格｜1 次
```
An old wooden signpost with two blank arrow-shaped boards pointing left and right. the tops of the boards and the post are seen from above, a weathered post planted in the ground. No text on the boards, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### ore_node.png｜48×40｜資源｜佔 2×1 格｜1 次
```
A grey rock outcrop with shiny orange-brown iron ore veins. the top of the rock is clearly seen from above with the ore veins running across it, a few small loose ore chunks at the base, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### herb.png｜32×32｜資源｜佔 1×1 格｜1 次
```
A small healing herb plant. broad green leaves spreading outward seen from above, a few softly glowing pale blue flower buds in the middle, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### grass_s.png｜小草叢｜32×32｜地面小物｜佔 1×1 格｜1 次
```
A small tuft of short green grass blades, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### grass_big.png｜大草叢｜48×48｜地面小物｜佔 2×2 格｜1 次
```
A thick clump of tall wild grass with a few seed heads, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### grass_tall.png｜高草｜48×48｜地面小物｜佔 2×2 格｜1 次
```
A tall clump of long swaying grass, slightly yellow at the tips, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### grass_weeds.png｜雜草｜48×48｜地面小物｜佔 2×2 格｜1 次
```
A messy patch of mixed weeds and broad leaves, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### grass_flower.png｜開花草叢｜32×32｜地面小物｜佔 1×1 格｜1 次
```
A small grass tuft with three tiny white flowers, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### grass_low.png｜矮草片｜32×32｜地面小物｜佔 1×1 格｜1 次
```
A low flat patch of short grass hugging the ground, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### grass_patch.png｜草片｜48×48｜地面小物｜佔 2×2 格｜1 次
```
A wider low patch of grass and clover hugging the ground, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### bush_leafy.png｜葉灌木｜48×48｜灌木｜佔 2×2 格｜1 次
```
A leafy round green bush with layered broad leaves, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### bush_big.png｜大灌木｜48×48｜灌木｜佔 2×2 格｜1 次
```
A large dense dark green bush, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### bush_wide.png｜寬灌木｜64×48｜灌木｜佔 2×2 格｜1 次
```
A wide low hedge-like bush, wider than tall, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### daisies.png｜雛菊｜32×32｜地面小物｜佔 1×1 格｜1 次
```
A small cluster of white daisies with yellow centers, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### wildflowers.png｜野花｜32×32｜地面小物｜佔 1×1 格｜1 次
```
A small cluster of mixed purple, white and yellow wildflowers, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### clover.png｜三葉草｜32×32｜地面小物｜佔 1×1 格｜1 次
```
A low patch of clover leaves with two tiny pink flowers, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### lavender.png｜薰衣草｜32×32｜地面小物｜佔 1×1 格｜1 次
```
A small clump of lavender stalks with purple flower spikes, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### lilypad.png｜睡蓮葉｜32×32｜水上小物｜佔 1×1 格｜1 次
```
Two round floating lily pads with one small pink water lily, lying flat on water, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### stones_s.png｜小石堆｜32×32｜地面小物｜佔 1×1 格｜1 次
```
Three small grey stones half sunk in the ground, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### stones_m.png｜中石堆｜32×32｜地面小物｜佔 1×1 格｜1 次
```
A few medium grey stones with moss on top, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### mossy_rock.png｜青苔石｜48×32｜中物件｜佔 2×1 格｜1 次
```
A medium boulder covered with green moss on its top, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### tree_m.png｜中樹｜112×112｜大樹｜佔 4×4 格｜1 次
```
A medium round leafy tree with a thick trunk and a full green canopy, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### tree_l.png｜大樹｜144×128｜大樹｜佔 5×4 格｜1 次
```
A large old broad leafy tree with a wide dense canopy and thick roots, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### tree_tall.png｜高瘦樹｜64×96｜高樹｜佔 2×3 格｜1 次
```
A tall narrow leafy tree with an oval canopy, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### tree_s.png｜小樹｜64×80｜中樹｜佔 2×3 格｜1 次
```
A young small leafy tree with a thin trunk, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### beast_bones.png｜巨獸骸骨｜112×80｜地標｜佔 4×3 格｜1 次
```
The huge skeleton of a giant horned beast lying on the ground: ribs, spine and a horned skull, grass growing between the bones, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### camp_abandoned.png｜廢棄營地｜64×64｜地標｜佔 2×2 格｜1 次
```
An abandoned camp: a torn canvas tent, a cold fire pit ringed with stones and a bedroll, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### shrine.png｜路邊神龕｜32×48｜地標｜佔 1×2 格｜1 次
```
A small stone roadside shrine with a little roof and a worn offering bowl, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### statue_broken.png｜斷掉的雕像｜32×48｜地標｜佔 1×2 格｜1 次
```
A broken stone statue of a robed figure, the head missing, cracks and moss, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### graves.png｜墓地｜64×48｜地標｜佔 2×2 格｜1 次
```
A small graveyard: three weathered tombstones and a wooden grave marker, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### scarecrow.png｜稻草人｜32×48｜地標｜佔 1×2 格｜1 次
```
A tattered scarecrow on a wooden cross with a straw hat, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### woodpile.png｜柴堆｜48×32｜資源｜佔 2×1 格｜1 次
```
A neat pile of chopped firewood logs, cut ends facing the viewer, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### stone_node.png｜可以敲的石頭｜80×64｜資源｜佔 3×2 格｜1 次
```
A large grey rock outcrop that can be mined, with visible cracks, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### crystal_node.png｜綠晶簇｜32×48｜資源｜佔 1×2 格｜1 次
```
A cluster of pale green glowing crystals growing out of rock, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### haystack.png｜乾草堆｜48×48｜地標｜佔 2×2 格｜1 次
```
A round haystack, slightly collapsed on one side, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### gold_node.png｜金礦石｜48×32｜資源｜佔 2×1 格｜1 次
```
A rock with glinting gold ore veins, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### cage.png｜牢籠｜48×64｜設施｜佔 2×2 格｜1 次
```
An iron cage with vertical bars and a padlocked door, big enough to hold one person, empty inside so a person sprite can be drawn behind it, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### chest.png｜寶箱｜32×32｜道具｜佔 1×1 格｜1 次
```
A small wooden treasure chest with iron bands, closed, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### corrupt_tree.png｜侵蝕的樹｜64×80｜地標｜佔 2×3 格｜1 次
```
A dead tree corrupted by a dark tide: black twisted bark, dripping dark purple ooze, faint sickly teal glow in the cracks, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### corrupt_crystal.png｜侵蝕水晶｜32×32｜地標｜佔 1×1 格｜1 次
```
A cluster of dark purple crystals with a sickly teal glow, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### corrupt_rock.png｜侵蝕的石頭｜48×32｜地標｜佔 2×1 格｜1 次
```
A rock half swallowed by black tar-like ooze with purple veins, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### corrupt_bush.png｜侵蝕的灌木｜32×32｜地標｜佔 1×1 格｜1 次
```
A withered black bush with purple thorns, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### corrupt_totem.png｜黑潮圖騰｜16×32｜地標｜佔 1×1 格｜1 次
```
A small crooked totem of bone and black wood wrapped in purple rags, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### corrupt_pool.png｜黑泥池｜48×32｜地面｜佔 2×1 格｜1 次
```
A small pool of bubbling black ooze with a purple sheen, flat on the ground. High top-down 3/4 view, camera looking down at about 45 degrees, so the round shape on the ground looks like a wide oval, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### bridge.png｜木橋｜112×64｜地面｜佔 4×2 格｜1 次
```
A wooden plank bridge running left to right across a river, planks laid across the direction of travel, low rails on the top and bottom edges, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### pond.png｜小水塘｜96×80｜地面｜佔 3×3 格｜1 次
```
A small natural pond with muddy edges, reeds on one side and a few ripples, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### mud_pool.png｜黑潮泥沼｜96×96｜地面｜佔 3×3 格｜1 次
```
A sunken pool of thick dark mud with ripples and floating green duckweed, the upper edge in shadow and the lower edge catching light, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### ash_vent.png｜火裂縫｜96×64｜地面｜佔 3×2 格｜1 次
```
A jagged crack in scorched black ground, deep red-orange glow inside the crack, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

## icon

### berry_basket.png｜莓果籃｜16×16｜地面小物｜佔 1×1 格｜1 次
```
A small woven basket full of red berries, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### pickup_meat.png｜烤肉（回血）｜16×16｜道具｜佔 1×1 格｜1 次
```
A roasted meat drumstick, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### pickup_magnet.png｜磁石（吸道具）｜16×16｜道具｜佔 1×1 格｜1 次
```
A red and silver horseshoe magnet, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### pickup_shockwave.png｜震波（清怪）｜16×16｜道具｜佔 1×1 格｜1 次
```
A round black bomb with a lit fuse, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### pickup_hourglass.png｜沙漏（定住怪）｜16×16｜道具｜佔 1×1 格｜1 次
```
A small brass hourglass with blue sand, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### orb_nutrient.png｜養分｜16×16｜道具｜佔 1×1 格｜1 次
```
A small glowing green droplet-shaped orb, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### orb_xp.png｜經驗｜16×16｜道具｜佔 1×1 格｜1 次
```
A small blue flame-shaped gem, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_bone.png｜獸骨（局外貨幣）｜16×16｜道具｜佔 1×1 格｜1 次
```
A single white beast bone, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_wood.png｜木頭｜16×16｜道具｜佔 1×1 格｜1 次
```
Two short chopped logs, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_stone.png｜石頭｜16×16｜道具｜佔 1×1 格｜1 次
```
Two grey stone blocks, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_nutrient_pack.png｜養分包｜16×16｜道具｜佔 1×1 格｜1 次
```
A small cloth sack glowing green at the opening, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_knife.png｜飛刀 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
A throwing knife, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_knife_evo.png｜千刃 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
An upgraded, more ornate and glowing version of a throwing knife, with a golden trim, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_axe.png｜旋斧 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
A spinning hand axe, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_axe_evo.png｜風暴斧 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
An upgraded, more ornate and glowing version of a spinning hand axe, with a golden trim, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_thunder.png｜落雷 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
A lightning strike, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_thunder_evo.png｜雷暴 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
An upgraded, more ornate and glowing version of a lightning strike, with a golden trim, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_firering.png｜火環 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
A ring of fire, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_firering_evo.png｜烈焰環 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
An upgraded, more ornate and glowing version of a ring of fire, with a golden trim, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_spear.png｜長矛 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
A spear, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_spear_evo.png｜三叉戟 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
An upgraded, more ornate and glowing version of a spear, with a golden trim, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_chain.png｜連鎖閃電 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
A chain lightning, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_chain_evo.png｜萬雷鏈 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
An upgraded, more ornate and glowing version of a chain lightning, with a golden trim, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_poison.png｜毒池 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
A poison pool, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_poison_evo.png｜瘴氣沼 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
An upgraded, more ornate and glowing version of a poison pool, with a golden trim, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_frost.png｜寒霜 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
A frost burst, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_frost_evo.png｜冰封 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
An upgraded, more ornate and glowing version of a frost burst, with a golden trim, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_boomerang.png｜迴旋鏢 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
A boomerang, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_boomerang_evo.png｜雙月刃 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
An upgraded, more ornate and glowing version of a boomerang, with a golden trim, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_scythe.png｜血鐮 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
A blood scythe slash, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_scythe_evo.png｜血月鐮 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
An upgraded, more ornate and glowing version of a blood scythe slash, with a golden trim, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_meteor.png｜隕石 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
A meteor, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_meteor_evo.png｜流星雨 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
An upgraded, more ornate and glowing version of a meteor, with a golden trim, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_holy.png｜聖光 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
A holy light, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_holy_evo.png｜天使庇護 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
An upgraded, more ornate and glowing version of a holy light, with a golden trim, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_crossbow.png｜十字弩 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
A crossbow bolt, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_crossbow_evo.png｜八方弩 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
An upgraded, more ornate and glowing version of a crossbow bolt, with a golden trim, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_hammer.png｜震地錘 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
A ground slam, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_hammer_evo.png｜地裂 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
An upgraded, more ornate and glowing version of a ground slam, with a golden trim, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_whirlwind.png｜旋風 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
A whirlwind, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### icon_whirlwind_evo.png｜龍捲 圖示｜32×32｜武器欄圖示｜佔 1×1 格｜1 次
```
An upgraded, more ornate and glowing version of a whirlwind, with a golden trim, game item icon, the item lies diagonally, chunky readable shape, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

## ground

### ground_plains.png｜王國平原草地 ×4 種｜32×32｜地面｜佔 1×1 格｜1 次
- 排法：一次生 128×32 四格，再切成 4 張 32×32；接縫不合時用 pixelart_workbench（免費）修
```
Top-down short green grass ground texture, natural variation, a few tiny blades. Four different variants of the same ground tile side by side, each 32x32 and tiling with the others, seen from straight above, detailed pixel art, rich material detail, clear light and shadow with light coming from the top-left, warm saturated colors, no outline, fully opaque, seamless tileable texture with no border
```

### ground_swamp.png｜黑潮沼澤地面 ×4 種｜32×32｜地面｜佔 1×1 格｜1 次
- 排法：一次生 128×32 四格，再切成 4 張 32×32；接縫不合時用 pixelart_workbench（免費）修
```
Top-down damp dark teal-green swamp grass ground with small wet dark patches. Four different variants of the same ground tile side by side, each 32x32 and tiling with the others, seen from straight above, detailed pixel art, rich material detail, clear light and shadow with light coming from the top-left, warm saturated colors, no outline, fully opaque, seamless tileable texture with no border
```

### ground_ash.png｜灰燼荒原地面 ×4 種｜32×32｜地面｜佔 1×1 格｜1 次
- 排法：一次生 128×32 四格，再切成 4 張 32×32；接縫不合時用 pixelart_workbench（免費）修
```
Top-down grey-black scorched earth with ash and a few tiny glowing embers. Four different variants of the same ground tile side by side, each 32x32 and tiling with the others, seen from straight above, detailed pixel art, rich material detail, clear light and shadow with light coming from the top-left, warm saturated colors, no outline, fully opaque, seamless tileable texture with no border
```

## ground_strip

### road_dirt.png｜戰車走的泥土路｜32×64｜地面｜佔 1×2 格｜1 次
```
A horizontal dirt road segment seen from straight above: packed brown earth with two wheel ruts in the middle, small pebbles, the top and bottom edges blend into short grass with an irregular natural border, seen from straight above, detailed pixel art, rich material detail, clear light and shadow with light coming from the top-left, warm saturated colors, no outline, fully opaque, seamless tileable texture with no border
```

### river_v.png｜直的河｜96×32｜地面｜佔 3×1 格｜1 次
```
A vertical river segment seen from above: clear blue water flowing down the middle with soft ripples, muddy banks and short grass on the left and right edges, seen from straight above, detailed pixel art, rich material detail, clear light and shadow with light coming from the top-left, warm saturated colors, no outline, fully opaque, seamless tileable texture with no border
```

## town

### town_lumberyard.png｜伐木場｜384×112（3 格動畫，每格 128×112）｜王城建築｜佔 4×4 格｜3 次
- 排法：3 格橫排：等級 1、2、3；等級 2、3 以等級 1 做 img2img，外觀才會連貫
```
A building for a frontier royal town, a lumber yard: a sawhorse, stacked logs and a small open shed; level 2 adds a saw pit and more logs, level 3 adds a water-powered saw building. roofs and tops are seen from above, only the front faces the bottom of the image, no side walls visible, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### town_quarry.png｜採石場｜384×112（3 格動畫，每格 128×112）｜王城建築｜佔 4×4 格｜3 次
- 排法：3 格橫排：等級 1、2、3；等級 2、3 以等級 1 做 img2img，外觀才會連貫
```
A building for a frontier royal town, a stone quarry: a shallow cut in a rock face with stone blocks; level 2 adds a wooden crane, level 3 adds a big stone yard and a cart. roofs and tops are seen from above, only the front faces the bottom of the image, no side walls visible, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### town_workshop.png｜戰車工坊｜432×128（3 格動畫，每格 144×128）｜王城建築｜佔 5×4 格｜3 次
- 排法：3 格橫排：等級 1、2、3；等級 2、3 以等級 1 做 img2img，外觀才會連貫
```
A building for a frontier royal town, a wagon workshop: an open timber shed with a wagon wheel and tools; level 2 is a bigger shed with a forge, level 3 a large barn-like workshop with a half-built armored wagon inside. roofs and tops are seen from above, only the front faces the bottom of the image, no side walls visible, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### town_wall.png｜城牆｜384×96（3 格動畫，每格 128×96）｜王城建築｜佔 4×3 格｜3 次
- 排法：3 格橫排：等級 1、2、3；等級 2、3 以等級 1 做 img2img，外觀才會連貫
```
A building for a frontier royal town, a section of town wall running left to right: level 1 wooden palisade, level 2 stone wall, level 3 thick stone wall with battlements and a small tower. roofs and tops are seen from above, only the front faces the bottom of the image, no side walls visible, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

## fx

### fx_knife.png｜飛刀 場上｜16×16｜武器特效｜佔 1×1 格｜1 次
```
A single steel throwing knife flying to the right, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_knife_evo.png｜千刃 場上｜32×32｜武器特效｜佔 1×1 格｜1 次
```
Five glowing steel knives in a fan, flying to the right, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_axe.png｜旋斧 場上｜32×32｜武器特效｜佔 1×1 格｜1 次
```
A hand axe seen from above, blade facing out, as if spinning, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_axe_evo.png｜風暴斧 場上｜48×48｜武器特效｜佔 2×2 格｜1 次
```
A larger axe crackling with storm wind, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_thunder.png｜落雷 場上｜32×96｜武器特效｜佔 1×3 格｜1 次
```
A bright vertical lightning bolt striking down from the top, small burst where it hits the ground at the bottom, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_thunder_evo.png｜雷暴 場上｜48×112｜武器特效｜佔 2×4 格｜1 次
```
A thick lightning strike with a crackling explosion at the bottom, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_firering.png｜火環 場上｜128×96｜武器特效｜佔 4×3 格｜1 次
```
A thin ring of flames lying flat on the ground, seen from above at 45 degrees so it is a wide oval, empty in the middle, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_firering_evo.png｜烈焰環 場上｜128×96｜武器特效｜佔 4×3 格｜1 次
```
A ring of roaring tall flames lying on the ground, wide oval, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_spear.png｜長矛 場上｜64×16｜武器特效｜佔 2×1 格｜1 次
```
A long spear thrusting to the right, motion lines behind it, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_spear_evo.png｜三叉戟 場上｜64×24｜武器特效｜佔 2×1 格｜1 次
```
A trident thrusting to the right with sea-green energy, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_chain.png｜連鎖閃電 場上｜64×24｜武器特效｜佔 2×1 格｜1 次
```
A jagged horizontal electric arc from left to right, bright blue-white core, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_chain_evo.png｜萬雷鏈 場上｜64×32｜武器特效｜佔 2×1 格｜1 次
```
A thick crackling chain of lightning from left to right, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_poison.png｜毒池 場上｜64×48｜武器特效｜佔 2×2 格｜1 次
```
A puddle of bubbling green poison lying flat on the ground, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_poison_evo.png｜瘴氣沼 場上｜96×64｜武器特效｜佔 3×2 格｜1 次
```
A large toxic swamp puddle with rising green fumes, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_frost.png｜寒霜 場上｜128×96｜武器特效｜佔 4×3 格｜1 次
```
A ring of frost and ice shards spreading on the ground, a wide oval seen from above, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_frost_evo.png｜冰封 場上｜128×96｜武器特效｜佔 4×3 格｜1 次
```
A large ring of ice spikes on the ground, wide oval, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_boomerang.png｜迴旋鏢 場上｜32×32｜武器特效｜佔 1×1 格｜1 次
```
A curved wooden boomerang, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_boomerang_evo.png｜雙月刃 場上｜32×32｜武器特效｜佔 1×1 格｜1 次
```
Two crescent blades spinning, silver and pale blue, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_scythe.png｜血鐮 場上｜64×48｜武器特效｜佔 2×2 格｜1 次
```
A red crescent slash arc sweeping to the right, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_scythe_evo.png｜血月鐮 場上｜96×72｜武器特效｜佔 3×3 格｜1 次
```
A full circle of red slash arcs, wide oval on the ground, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_meteor.png｜隕石 場上｜48×64｜武器特效｜佔 2×2 格｜1 次
```
A burning rock falling down-right with a flame trail behind it, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_meteor_evo.png｜流星雨 場上｜64×64｜武器特效｜佔 2×2 格｜1 次
```
Three burning rocks falling down-right with flame trails, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_holy.png｜聖光 場上｜128×96｜武器特效｜佔 4×3 格｜1 次
```
A circle of warm golden light on the ground with a soft pillar of light rising, a wide oval seen from above, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_holy_evo.png｜天使庇護 場上｜128×96｜武器特效｜佔 4×3 格｜1 次
```
A wide golden circle with feather-shaped light rising from it, wide oval, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_crossbow.png｜十字弩 場上｜32×16｜武器特效｜佔 1×1 格｜1 次
```
A short crossbow bolt flying to the right, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_crossbow_evo.png｜八方弩 場上｜48×48｜武器特效｜佔 2×2 格｜1 次
```
A burst of eight short bolts flying out in eight directions, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_hammer.png｜震地錘 場上｜96×64｜武器特效｜佔 3×2 格｜1 次
```
Cracks and flying dirt bursting out from a point on the ground, a wide oval seen from above, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_hammer_evo.png｜地裂 場上｜128×80｜武器特效｜佔 4×3 格｜1 次
```
A large deep crack splitting the ground with rocks flying, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_whirlwind.png｜旋風 場上｜48×64｜武器特效｜佔 2×2 格｜1 次
```
A small whirlwind tornado of grey wind with leaves caught in it, standing on the ground, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### fx_whirlwind_evo.png｜龍捲 場上｜64×96｜武器特效｜佔 2×3 格｜1 次
```
A tall twisting tornado, game weapon projectile or effect sprite, pointing to the right, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

## tower

### tower_arrow.png｜箭塔｜32×48｜塔｜佔 1×2 格｜1 次
```
A small defense tower mounted on a wagon deck: a wooden archer tower with an arrow slit and a mounted bow, small defense tower standing on a wooden wagon deck, its base at the bottom center, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### tower_arrow_evo.png｜連弩塔｜32×48｜塔｜佔 1×2 格｜1 次
```
The upgraded version of a wooden archer tower with an arrow slit and a mounted bow: a double repeating crossbow on top, more ornate, gold trim, small defense tower standing on a wooden wagon deck, its base at the bottom center, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### tower_cannon.png｜砲塔｜32×48｜塔｜佔 1×2 格｜1 次
```
A small defense tower mounted on a wagon deck: a small stone turret with a black cannon, small defense tower standing on a wooden wagon deck, its base at the bottom center, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### tower_cannon_evo.png｜震地砲｜32×48｜塔｜佔 1×2 格｜1 次
```
The upgraded version of a small stone turret with a black cannon: a heavier mortar with metal bands, more ornate, gold trim, small defense tower standing on a wooden wagon deck, its base at the bottom center, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### tower_frost.png｜冰霜塔｜32×48｜塔｜佔 1×2 格｜1 次
```
A small defense tower mounted on a wagon deck: a pale stone tower topped with a blue ice crystal, small defense tower standing on a wooden wagon deck, its base at the bottom center, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### tower_frost_evo.png｜永凍塔｜32×48｜塔｜佔 1×2 格｜1 次
```
The upgraded version of a pale stone tower topped with a blue ice crystal: a large glowing ice crystal and frost spikes, more ornate, gold trim, small defense tower standing on a wooden wagon deck, its base at the bottom center, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### tower_lightning.png｜雷塔｜32×48｜塔｜佔 1×2 格｜1 次
```
A small defense tower mounted on a wagon deck: a tower with a copper coil and lightning rod, small defense tower standing on a wooden wagon deck, its base at the bottom center, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### tower_lightning_evo.png｜雷暴塔｜32×48｜塔｜佔 1×2 格｜1 次
```
The upgraded version of a tower with a copper coil and lightning rod: crackling arcs around a bigger coil, more ornate, gold trim, small defense tower standing on a wooden wagon deck, its base at the bottom center, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### tower_poison.png｜毒霧塔｜32×48｜塔｜佔 1×2 格｜1 次
```
A small defense tower mounted on a wagon deck: a tower with a bubbling green cauldron on top, small defense tower standing on a wooden wagon deck, its base at the bottom center, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### tower_poison_evo.png｜瘟疫塔｜32×48｜塔｜佔 1×2 格｜1 次
```
The upgraded version of a tower with a bubbling green cauldron on top: overflowing green fumes and skulls, more ornate, gold trim, small defense tower standing on a wooden wagon deck, its base at the bottom center, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### tower_repair.png｜修補塔｜32×48｜塔｜佔 1×2 格｜1 次
```
A small defense tower mounted on a wagon deck: a small wooden tower with a hammer and a healing green lantern, small defense tower standing on a wooden wagon deck, its base at the bottom center, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### tower_repair_evo.png｜聖泉塔｜32×48｜塔｜佔 1×2 格｜1 次
```
The upgraded version of a small wooden tower with a hammer and a healing green lantern: a holy fountain of golden water on top, more ornate, gold trim, small defense tower standing on a wooden wagon deck, its base at the bottom center, seen from above in 3/4 top-down view, front face toward the bottom of the image, top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

## hero

### hero_hunter.png｜獵人｜192×48（6 格動畫，每格 32×48）｜英雄｜佔 1×2 格｜3 次
- 排法：6 格橫排：站著、走路 4 格、倒地
```
a nimble hunter in a green hooded cloak and leather armor, a bandolier of throwing knives across the chest. the top of the head and the shoulders are visible, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### hero_warrior.png｜鬥士｜192×48（6 格動畫，每格 32×48）｜英雄｜佔 1×2 格｜3 次
- 排法：6 格橫排：站著、走路 4 格、倒地
```
a sturdy warrior in heavy dented plate and fur, a big hand axe in one hand. the top of the head and the shoulders are visible, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### hero_warlock.png｜術士｜192×48（6 格動畫，每格 32×48）｜英雄｜佔 1×2 格｜3 次
- 排法：6 格橫排：站著、走路 4 格、倒地
```
a thin warlock in a dark blue robe with a hood, holding a staff with a crackling lightning crystal. the top of the head and the shoulders are visible, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### hero_engineer.png｜工兵｜192×48（6 格動畫，每格 32×48）｜英雄｜佔 1×2 格｜3 次
- 排法：6 格橫排：站著、走路 4 格、倒地
```
an engineer with brass goggles on the forehead, a leather apron with tools, a crossbow on the back. the top of the head and the shoulders are visible, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

## npc

### npc_trapper.png｜獵戶｜128×48（4 格動畫，每格 32×48）｜人物｜佔 1×2 格｜2 次
- 排法：4 格橫排移動
```
a bearded trapper in fur clothes with a bow. the top of the head and the shoulders are visible, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### npc_herbalist.png｜藥師｜128×48（4 格動畫，每格 32×48）｜人物｜佔 1×2 格｜2 次
- 排法：4 格橫排移動
```
an old white-haired herbalist with a satchel of herbs. the top of the head and the shoulders are visible, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### npc_veteran.png｜老兵｜128×48（4 格動畫，每格 32×48）｜人物｜佔 1×2 格｜2 次
- 排法：4 格橫排移動
```
a grey-helmeted veteran soldier with a scarred shield. the top of the head and the shoulders are visible, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### npc_wanderer.png｜遊民｜128×48（4 格動畫，每格 32×48）｜人物｜佔 1×2 格｜2 次
- 排法：4 格橫排移動
```
a wanderer in a ragged brown hooded cloak. the top of the head and the shoulders are visible, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### npc_soldier.png｜士兵｜128×48（4 格動畫，每格 32×48）｜人物｜佔 1×2 格｜2 次
- 排法：4 格橫排移動
```
a young soldier in a simple helmet and tabard with a spear. the top of the head and the shoulders are visible, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### npc_villager.png｜國民｜128×48（4 格動畫，每格 32×48）｜人物｜佔 1×2 格｜2 次
- 排法：4 格橫排移動
```
a plain villager in simple linen clothes. the top of the head and the shoulders are visible, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

## enemy

### enemy_crawler.png｜爬行者｜128×32（4 格動畫，每格 32×32）｜怪｜佔 1×1 格｜2 次
- 排法：4 格橫排移動
```
a small dark beetle-like crawler with many legs and a sickly teal glow on its back. the top of its back is visible, creature of the dark tide: black and dark purple body with sickly teal glow, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### enemy_armored.png｜重甲｜256×64（4 格動畫，每格 64×64）｜怪｜佔 2×2 格｜2 次
- 排法：4 格橫排移動
```
a hulking armored brute covered in black chitin plates, slow and heavy. the top of its back is visible, creature of the dark tide: black and dark purple body with sickly teal glow, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### enemy_charger.png｜衝鋒者｜128×32（4 格動畫，每格 32×32）｜怪｜佔 1×1 格｜2 次
- 排法：4 格橫排移動
```
a lean beast with a sharp forward horn, built to charge in a straight line. the top of its back is visible, creature of the dark tide: black and dark purple body with sickly teal glow, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### enemy_spitter.png｜吐酸者｜128×32（4 格動畫，每格 32×32）｜怪｜佔 1×1 格｜2 次
- 排法：4 格橫排移動
```
a bloated slug-like creature with a swollen acid sac and a wide mouth. the top of its back is visible, creature of the dark tide: black and dark purple body with sickly teal glow, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### enemy_splitter.png｜分裂者｜192×48（4 格動畫，每格 48×48）｜怪｜佔 2×2 格｜2 次
- 排法：4 格橫排移動
```
a lumpy creature visibly made of two crawlers fused together. the top of its back is visible, creature of the dark tide: black and dark purple body with sickly teal glow, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### enemy_bomber.png｜自爆蟲｜128×32（4 格動畫，每格 32×32）｜怪｜佔 1×1 格｜2 次
- 排法：4 格橫排移動
```
a small bug with a glowing orange swollen abdomen about to burst. the top of its back is visible, creature of the dark tide: black and dark purple body with sickly teal glow, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### enemy_healer.png｜治療者｜128×32（4 格動畫，每格 32×32）｜怪｜佔 1×1 格｜2 次
- 排法：4 格橫排移動
```
a thin hunched creature with a glowing green orb on its back. the top of its back is visible, creature of the dark tide: black and dark purple body with sickly teal glow, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### enemy_bat.png｜飛蝠｜128×32（4 格動畫，每格 32×32）｜怪｜佔 1×1 格｜2 次
- 排法：4 格橫排移動
```
a dark leathery bat-like flyer with tattered wings, hovering above its shadow. the top of its back is visible, creature of the dark tide: black and dark purple body with sickly teal glow, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### enemy_burrower.png｜鑽地蟲｜192×48（4 格動畫，每格 48×48）｜怪｜佔 2×2 格｜2 次
- 排法：4 格橫排移動
```
a segmented worm with a drill-like head, half out of a hole in the ground. the top of its back is visible, creature of the dark tide: black and dark purple body with sickly teal glow, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### enemy_siege.png｜攻城蟲｜192×48（4 格動畫，每格 48×48）｜怪｜佔 2×2 格｜2 次
- 排法：4 格橫排移動
```
a big bug that carries rocks on its back to throw. the top of its back is visible, creature of the dark tide: black and dark purple body with sickly teal glow, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### enemy_horned.png｜角獸｜192×48（4 格動畫，每格 48×48）｜怪｜佔 2×2 格｜2 次
- 排法：4 格橫排移動
```
a smaller horned beast, a juvenile of the horned beast king. the top of its back is visible, creature of the dark tide: black and dark purple body with sickly teal glow, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### enemy_thief.png｜竊食蟲｜128×32（4 格動畫，每格 32×32）｜怪｜佔 1×1 格｜2 次
- 排法：4 格橫排移動
```
a quick small rat-like bug with long fingers that steals glowing food. the top of its back is visible, creature of the dark tide: black and dark purple body with sickly teal glow, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### enemy_pod.png｜爆囊蟲｜128×32（4 格動畫，每格 32×32）｜怪｜佔 1×1 格｜2 次
- 排法：4 格橫排移動
```
a bug covered in pulsing acid pods. the top of its back is visible, creature of the dark tide: black and dark purple body with sickly teal glow, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### enemy_shell.png｜鐵殼蟲｜192×48（4 格動畫，每格 48×48）｜怪｜佔 2×2 格｜2 次
- 排法：4 格橫排移動
```
a beetle with a thick riveted iron-like shell. the top of its back is visible, creature of the dark tide: black and dark purple body with sickly teal glow, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### enemy_kidnapper.png｜擄人怪｜256×64（4 格動畫，每格 64×64）｜怪｜佔 2×2 格｜2 次
- 排法：4 格橫排移動
```
a tall gaunt creature carrying a captured old herbalist over its shoulder. the top of its back is visible, creature of the dark tide: black and dark purple body with sickly teal glow, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

## boss

### boss_hornking.png｜角獸王｜384×96（4 格動畫，每格 96×96）｜頭目｜佔 3×3 格｜2 次
- 排法：4 格橫排移動
```
a huge horned beast king with massive curved horns, black hide and glowing teal cracks. the top of its body is visible, creature of the dark tide: black and dark purple body with sickly teal glow, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### boss_broodmother.png｜深淵母巢｜512×128（4 格動畫，每格 128×128）｜頭目｜佔 4×4 格｜2 次
- 排法：4 格橫排移動
```
a huge pulsing nest-mother creature rooted in the ground, many egg sacs, small crawlers emerging. the top of its body is visible, creature of the dark tide: black and dark purple body with sickly teal glow, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```

### boss_acidqueen.png｜酸霧女王｜384×96（4 格動畫，每格 96×96）｜頭目｜佔 3×3 格｜2 次
- 排法：4 格橫排移動
```
a tall insect queen with translucent wings and a glowing green acid abdomen. the top of its body is visible, creature of the dark tide: black and dark purple body with sickly teal glow, seen from above in 3/4 top-down view, body turned to face right (east), top-down view with slight front angle (top and front faces visible), detailed pixel art, rich material detail (wood grain, iron fittings, rivets, wear), simple readable silhouette, clear light and shadow with light coming from the top-left, warm saturated colors, dark (not pure black) outline, transparent background, no ground shadow
```
