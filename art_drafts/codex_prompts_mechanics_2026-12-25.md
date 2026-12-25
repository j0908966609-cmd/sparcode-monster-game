# 新玩法、新動作要的圖：提示詞（2026-12-25）

凱昀 12/25 請 Claude 研究其他遊戲、把好的地方搬進來，做的時候缺的圖都列在這裡。這份是加上去的，[總清單](codex_prompts_missing_2026-12-23.md) 那 17 張和王城的人 11 個照舊。

## 總清單裡可以劃掉、改順序的

- `fx_vent_fire`（火裂縫的火）：**先不用生**。凱昀的 Claude 在 #383 重畫了，等兩位看過；不喜歡再生。
- `burrow_mound`（鑽地蟲的土堆）、`shot_siege_rock`（攻城蟲的石頭）、`shot_acid`（酸液）：還是要，現在是程式畫的。
- `corrupt_totem`（黑潮圖騰）：還是要。下面的 `bet_totem` 是另一張，比較大，不能互相代替。

## 生圖和轉換

- 一條一張圖，檔名用每條開頭的英文名。原圖放 `art_drafts/codex_mechanics_2026-12-25/source/<檔名>.png`。
- **只要放原圖，不用跑轉換程式**：現在的轉換程式會把每一格各自放大到滿，鳥站著和展翅、人站著和坐著會變成不一樣大。凱昀的 Claude 收到原圖後，會用同一個比例轉。
- 遊戲裡一格像素是 2×2，每條提示詞裡的「blocks」是最後真正剩下的格數。縮到那個大小看一眼，看不出是什麼就重生。
- 有寫「請附…當參考」的，一定要附，不然衣服和顏色會跑掉。
- 多格的圖，格子之間要留洋紅空隙；每格主體一樣大。鳥例外：停著時只占半格。
- 只生圖、不改程式。換進遊戲由凱昀的 Claude 處理。

## 一、可以生（8 張）

遊戲裡的東西已經做好、等圖換上去。

bird_field｜路旁的鳥（6 格）｜轉成 192×32（6 格，每格 32×32） 像素｜生圖比例 用最寬的橫圖，6 格等寬排開

為什麼：鳥會停在路旁，有人靠近就飛走。現在先用素材包的烏鴉，只有正面一站一飛兩格，看不出是側面在飛。

```
A small plump dark brown field bird seen from its right side, facing right, with a pale ochre belly and a short thick ochre beak. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 6 poses of the same subject side by side in 6 equal columns, with a clear magenta gap between neighbours. Read left to right: frame 1 stands upright with the wings folded; frame 2 bends down and pecks the ground; frames 3 to 6 are one full wing beat in flight: wings straight up, wings level, wings straight down, wings level again, and frame 6 leads straight back into frame 3. The bird is small: it takes only about half of the column's width and height when standing, and the wings may use the rest. In frames 1 and 2 the feet are on the same line. The design, colors and size stay exactly the same in every column. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 16 blocks wide and 16 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image. (This picture is the one exception to filling the canvas.)
```

hero_hunter_climb｜獵人爬樓梯（4 格）｜轉成 128×48（4 格，每格 32×48） 像素｜生圖比例 用最寬的橫圖，4 格等寬排開

為什麼：戰車要爬樓梯才上得去，現在爬的時候還是用走路的圖。請附 `assets/v2/hero_hunter.png` 當參考，衣服、顏色、身高要一樣。

```
The same hero as in the attached reference picture, seen from behind, climbing a steep wooden stair straight up and away from the camera. Only the hero is drawn, no stairs and no ladder. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 4 poses of the same subject side by side in 4 equal columns, with a clear magenta gap between neighbours. Read left to right: a smooth looping climb cycle: right hand and left foot reach up, middle, left hand and right foot reach up, middle. Frame 4 leads straight back into frame 1. The head and the body stay at the same height and the same spot in every column, only the arms and the legs move. The design, colors and size stay exactly the same in every column. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 16 blocks wide and 24 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

hero_warrior_climb｜鬥士爬樓梯（4 格）｜轉成 128×48（4 格，每格 32×48） 像素｜生圖比例 用最寬的橫圖，4 格等寬排開

為什麼：戰車要爬樓梯才上得去，現在爬的時候還是用走路的圖。請附 `assets/v2/hero_warrior.png` 當參考，衣服、顏色、身高要一樣。

```
The same hero as in the attached reference picture, seen from behind, climbing a steep wooden stair straight up and away from the camera. Only the hero is drawn, no stairs and no ladder. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 4 poses of the same subject side by side in 4 equal columns, with a clear magenta gap between neighbours. Read left to right: a smooth looping climb cycle: right hand and left foot reach up, middle, left hand and right foot reach up, middle. Frame 4 leads straight back into frame 1. The head and the body stay at the same height and the same spot in every column, only the arms and the legs move. The design, colors and size stay exactly the same in every column. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 16 blocks wide and 24 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

hero_warlock_climb｜術士爬樓梯（4 格）｜轉成 128×48（4 格，每格 32×48） 像素｜生圖比例 用最寬的橫圖，4 格等寬排開

為什麼：戰車要爬樓梯才上得去，現在爬的時候還是用走路的圖。請附 `assets/v2/hero_warlock.png` 當參考，衣服、顏色、身高要一樣。

```
The same hero as in the attached reference picture, seen from behind, climbing a steep wooden stair straight up and away from the camera. Only the hero is drawn, no stairs and no ladder. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 4 poses of the same subject side by side in 4 equal columns, with a clear magenta gap between neighbours. Read left to right: a smooth looping climb cycle: right hand and left foot reach up, middle, left hand and right foot reach up, middle. Frame 4 leads straight back into frame 1. The head and the body stay at the same height and the same spot in every column, only the arms and the legs move. The design, colors and size stay exactly the same in every column. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 16 blocks wide and 24 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

hero_engineer_climb｜工兵爬樓梯（4 格）｜轉成 128×48（4 格，每格 32×48） 像素｜生圖比例 用最寬的橫圖，4 格等寬排開

為什麼：戰車要爬樓梯才上得去，現在爬的時候還是用走路的圖。請附 `assets/v2/hero_engineer.png` 當參考，衣服、顏色、身高要一樣。

```
The same hero as in the attached reference picture, seen from behind, climbing a steep wooden stair straight up and away from the camera. Only the hero is drawn, no stairs and no ladder. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 4 poses of the same subject side by side in 4 equal columns, with a clear magenta gap between neighbours. Read left to right: a smooth looping climb cycle: right hand and left foot reach up, middle, left hand and right foot reach up, middle. Frame 4 leads straight back into frame 1. The head and the body stay at the same height and the same spot in every column, only the arms and the legs move. The design, colors and size stay exactly the same in every column. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 16 blocks wide and 24 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

shrine_blessing｜路邊神龕（2 格）｜轉成 64×48（2 格，每格 32×48） 像素｜生圖比例 4:3，2 格等寬排開

為什麼：站在旁邊 3 秒，全隊拿到小加成。現在用的圖和路邊的擺設一模一樣，分不出哪座有用。

```
A small wayside stone shrine: a thick slate grey stone post under a wide moss-covered roof stone, with one big round hollow in the front. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 2 poses of the same subject side by side in 2 equal columns, with a clear magenta gap between neighbours. Read left to right: in column 1 the hollow holds one large bright golden flame, in column 2 the hollow is dark and empty because it has been used. Everything else is identical in both columns. The design, colors and size stay exactly the same in every column. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 16 blocks wide and 24 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

statue_sleeping｜會醒來的破石像（2 格）｜轉成 64×48（2 格，每格 32×48） 像素｜生圖比例 4:3，2 格等寬排開

為什麼：碰到會醒來一隻精英。現在也和路邊的擺設一模一樣。

```
A crouching stone statue of a big horned beast on a low square block, cracked slate grey stone with a little moss, clearly bigger and heavier than a normal garden statue. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 2 poses of the same subject side by side in 2 equal columns, with a clear magenta gap between neighbours. Read left to right: in column 1 both eyes are dark and the stone is whole; in column 2 both eyes are large sickly teal lights and one wide teal crack runs down the chest. The design, colors and size stay exactly the same in every column. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 16 blocks wide and 24 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

bet_totem｜加碼圖騰（3 格）｜轉成 96×64（3 格，每格 32×64） 像素｜生圖比例 3:2，3 格等寬排開

為什麼：備戰時全隊站到圖騰旁邊，今晚更難、寶箱更多，最多加三級。圖騰要看得出現在是第幾級。

```
A tall dark tide totem: one very thick black wooden post with three big carved beast heads stacked on top of each other. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 3 poses of the same subject side by side in 3 equal columns, with a clear magenta gap between neighbours. Read left to right: in column 1 only the lowest head has large glowing teal eyes, in column 2 the lowest two heads, in column 3 all three heads. Everything else is identical in every column. The design, colors and size stay exactly the same in every column. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 16 blocks wide and 32 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

## 二、有空再生（6 張）

遊戲還沒做這一段，圖好了再接。

npc_trapper_sit｜獵戶坐著烤火｜轉成 32×48 像素｜生圖比例 2:3

為什麼：傍晚救回來的人可以圍著營火坐。營火已經有圖了。請附 `assets/v2/npc_trapper.png` 當參考，衣服、顏色要一樣。

```
The same person as in the attached reference picture (a trapper), sitting on the ground with the knees pulled up and both hands held out to the right towards a fire that is not in the picture. Seen from the front left, facing right. The person sits in the lower two thirds of the canvas and is as wide as in the reference. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: the picture ends up only 16 blocks wide and 24 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

npc_villager_sit｜國民坐著烤火｜轉成 32×48 像素｜生圖比例 2:3

為什麼：傍晚救回來的人可以圍著營火坐。營火已經有圖了。請附 `assets/v2/npc_villager.png` 當參考，衣服、顏色要一樣。

```
The same person as in the attached reference picture (a plain villager), sitting on the ground with the knees pulled up and both hands held out to the right towards a fire that is not in the picture. Seen from the front left, facing right. The person sits in the lower two thirds of the canvas and is as wide as in the reference. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: the picture ends up only 16 blocks wide and 24 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

npc_wanderer_sit｜遊民坐著烤火｜轉成 32×48 像素｜生圖比例 2:3

為什麼：傍晚救回來的人可以圍著營火坐。營火已經有圖了。請附 `assets/v2/npc_wanderer.png` 當參考，衣服、顏色要一樣。

```
The same person as in the attached reference picture (a ragged wanderer), sitting on the ground with the knees pulled up and both hands held out to the right towards a fire that is not in the picture. Seen from the front left, facing right. The person sits in the lower two thirds of the canvas and is as wide as in the reference. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: the picture ends up only 16 blocks wide and 24 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

npc_soldier_sit｜士兵坐著烤火｜轉成 32×48 像素｜生圖比例 2:3

為什麼：傍晚救回來的人可以圍著營火坐。營火已經有圖了。請附 `assets/v2/npc_soldier.png` 當參考，衣服、顏色要一樣。

```
The same person as in the attached reference picture (a soldier), sitting on the ground with the knees pulled up and both hands held out to the right towards a fire that is not in the picture. Seen from the front left, facing right. The person sits in the lower two thirds of the canvas and is as wide as in the reference. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: the picture ends up only 16 blocks wide and 24 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

npc_veteran_sit｜老兵坐著烤火｜轉成 32×48 像素｜生圖比例 2:3

為什麼：傍晚救回來的人可以圍著營火坐。營火已經有圖了。請附 `assets/v2/npc_veteran.png` 當參考，衣服、顏色要一樣。

```
The same person as in the attached reference picture (an old veteran), sitting on the ground with the knees pulled up and both hands held out to the right towards a fire that is not in the picture. Seen from the front left, facing right. The person sits in the lower two thirds of the canvas and is as wide as in the reference. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: the picture ends up only 16 blocks wide and 24 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

npc_herbalist_sit｜藥師坐著烤火｜轉成 32×48 像素｜生圖比例 2:3

為什麼：傍晚救回來的人可以圍著營火坐。營火已經有圖了。請附 `assets/v2/npc_herbalist.png` 當參考，衣服、顏色要一樣。

```
The same person as in the attached reference picture (a herbalist), sitting on the ground with the knees pulled up and both hands held out to the right towards a fire that is not in the picture. Seen from the front left, facing right. The person sits in the lower two thirds of the canvas and is as wide as in the reference. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: the picture ends up only 16 blocks wide and 24 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

## 三、先不要生（2 張）

這兩個會改到玩法，兩位成員都同意以後再生。

boss_hornking_charge｜角獸王衝撞（4 格）｜轉成 384×96（4 格，每格 96×96） 像素｜生圖比例 用最寬的橫圖，4 格等寬排開

為什麼：提議讓角獸王會衝撞。請附 `assets/v2/boss_hornking.png` 當參考。

```
The same huge horned beast boss as in the attached reference picture, facing right exactly like the reference. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 4 poses of the same subject side by side in 4 equal columns, with a clear magenta gap between neighbours. Read left to right: frame 1 lowers the head and lifts one front foot; frame 2 scrapes the ground with that foot, head as low as possible; frame 3 is the charge, the body stretched far forward with the horns pointing right; frame 4 is stunned, sitting back on its hind legs with closed eyes. The feet are on the same line in every column. The design, colors and size stay exactly the same in every column. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 48 blocks wide and 48 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

enemy_crawler_climb｜爬行者往上爬（4 格）｜轉成 128×32（4 格，每格 32×32） 像素｜生圖比例 用最寬的橫圖，4 格等寬排開

為什麼：提議讓爬行者從戰車的樓梯爬上來。請附 `assets/v2/enemy_crawler.png` 當參考。

```
The same crawling monster as in the attached reference picture, seen from behind, climbing straight up and away from the camera. Only the monster is drawn, no stairs. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. Draw 4 poses of the same subject side by side in 4 equal columns, with a clear magenta gap between neighbours. Read left to right: a smooth looping climb cycle, the thick legs clearly swap places, and frame 4 leads straight back into frame 1. The body stays at the same spot in every column. The design, colors and size stay exactly the same in every column. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with very dark indigo and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. IMPORTANT, final size: each column ends up only 16 blocks wide and 16 blocks tall, every block one single flat color. Design for that: one big clear silhouette and 2 to 4 large color areas; anything thinner than one block disappears. Never use pink, mauve, violet or magenta anywhere on the object, and leave no small holes or gaps in it that show the background. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```
