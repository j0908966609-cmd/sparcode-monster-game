# 給 Codex 的生圖提示詞：戰車上的塔改成圖騰（2026-12-13，提議中）

**還沒放進遊戲，也還沒決定要換。** 凱昀 12/12 想把巨獸背上的塔改成圖騰，要和沙子軒討論後才決定。先把提示詞寫好，生出來可以先比較。

- 只換外觀，塔的名稱、功能、數值都不變。檔名和尺寸跟主檔 `codex_prompts_v2_2026-12-11.md` 第八節的塔一樣（32×48），決定要換時直接蓋掉 `assets/v2/tower_*.png` 就能用。
- 主檔被 `codex_v2_2026-12-11/tools/check.py` 鎖住雜湊，所以寫在這份，不改主檔。
- 流程、格式、統一要求都和主檔一樣，先讀主檔的「流程」到「不用生的」。生好的圖先放在另一個資料夾，不要蓋掉現在的塔。
- 轉像素時指定這份當尺寸清單：

```
python3 art_drafts/codex_convert.py <Codex 圖的資料夾> <輸出資料夾> --prompts art_drafts/codex_prompts_totem_2026-12-13.md
```

（Windows 用 `python`。檔名用每條開頭的英文檔名，例如 `tower_arrow.png`。）

## 八之二、戰車上的圖騰（每種兩張：一般、進化；圖騰底座對齊圖的下緣中央）

tower_arrow｜箭塔（鷹圖騰）｜轉成 32×48 像素｜佔 1×2 格｜生圖比例 2:3
```
A short carved totem pole standing on a small square wooden base, made to be fixed on the deck of a giant beast's back: a weathered wooden pole topped by a carved hawk head with short spread wings, a bundle of arrows tied to the pole with a leather strap. The top of the totem is clearly visible. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 32×48 pixels: keep shapes big and readable, every detail at least one twentieth of the image wide. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

tower_arrow_evo｜箭塔（鷹圖騰）・進化｜轉成 32×48 像素｜佔 1×2 格｜生圖比例 2:3
```
The upgraded version of that totem, taller, more ornate, with gold trim and brighter colors: a two-headed carved hawk with wide spread wings, a fan of arrows behind it like a crest. The top of the totem is clearly visible. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 32×48 pixels: keep shapes big and readable, every detail at least one twentieth of the image wide. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

tower_cannon｜砲塔（野豬圖騰）｜轉成 32×48 像素｜佔 1×2 格｜生圖比例 2:3
```
A short carved totem pole standing on a small square wooden base, made to be fixed on the deck of a giant beast's back: a squat grey stone pole topped by a carved boar head, its open mouth is a round dark stone barrel with an iron ring. The top of the totem is clearly visible. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 32×48 pixels: keep shapes big and readable, every detail at least one twentieth of the image wide. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

tower_cannon_evo｜砲塔（野豬圖騰）・進化｜轉成 32×48 像素｜佔 1×2 格｜生圖比例 2:3
```
The upgraded version of that totem, taller, more ornate, with gold trim and brighter colors: a bigger boar head with curved tusks, two stone barrels in its mouth, orange cracks glowing in the stone. The top of the totem is clearly visible. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 32×48 pixels: keep shapes big and readable, every detail at least one twentieth of the image wide. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

tower_frost｜冰霜塔（貓頭鷹圖騰）｜轉成 32×48 像素｜佔 1×2 格｜生圖比例 2:3
```
A short carved totem pole standing on a small square wooden base, made to be fixed on the deck of a giant beast's back: a pale blue-grey stone pole topped by a carved owl face with big round eyes, short icicles hanging from it, a small pale blue crystal on top. The top of the totem is clearly visible. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 32×48 pixels: keep shapes big and readable, every detail at least one twentieth of the image wide. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

tower_frost_evo｜冰霜塔（貓頭鷹圖騰）・進化｜轉成 32×48 像素｜佔 1×2 格｜生圖比例 2:3
```
The upgraded version of that totem, taller, more ornate, with gold trim and brighter colors: a crown of sharp ice spikes around the owl head and a large pale blue crystal on top. The top of the totem is clearly visible. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 32×48 pixels: keep shapes big and readable, every detail at least one twentieth of the image wide. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

tower_lightning｜雷塔（鹿圖騰）｜轉成 32×48 像素｜佔 1×2 格｜生圖比例 2:3
```
A short carved totem pole standing on a small square wooden base, made to be fixed on the deck of a giant beast's back: a tall wooden pole topped by a carved stag head whose antlers are copper rods, one small yellow spark between the antler tips. The top of the totem is clearly visible. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 32×48 pixels: keep shapes big and readable, every detail at least one twentieth of the image wide. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

tower_lightning_evo｜雷塔（鹿圖騰）・進化｜轉成 32×48 像素｜佔 1×2 格｜生圖比例 2:3
```
The upgraded version of that totem, taller, more ornate, with gold trim and brighter colors: wider copper antlers holding a round crackling yellow and white orb between them. The top of the totem is clearly visible. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 32×48 pixels: keep shapes big and readable, every detail at least one twentieth of the image wide. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

tower_poison｜毒霧塔（蟾蜍圖騰）｜轉成 32×48 像素｜佔 1×2 格｜生圖比例 2:3
```
A short carved totem pole standing on a small square wooden base, made to be fixed on the deck of a giant beast's back: a twisted dark wood pole topped by a carved toad face, a small clay pot of bubbling sickly green liquid on its head. The top of the totem is clearly visible. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 32×48 pixels: keep shapes big and readable, every detail at least one twentieth of the image wide. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

tower_poison_evo｜毒霧塔（蟾蜍圖騰）・進化｜轉成 32×48 像素｜佔 1×2 格｜生圖比例 2:3
```
The upgraded version of that totem, taller, more ornate, with gold trim and brighter colors: a carved serpent coiled around the pole, a bigger cracked pot overflowing with sickly teal liquid on top. The top of the totem is clearly visible. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 32×48 pixels: keep shapes big and readable, every detail at least one twentieth of the image wide. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

tower_repair｜修補塔（龜圖騰）｜轉成 32×48 像素｜佔 1×2 格｜生圖比例 2:3
```
A short carved totem pole standing on a small square wooden base, made to be fixed on the deck of a giant beast's back: a mossy stone pole topped by a carved turtle head, two carved hands below it holding a shallow bowl of clear water. The top of the totem is clearly visible. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 32×48 pixels: keep shapes big and readable, every detail at least one twentieth of the image wide. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```

tower_repair_evo｜修補塔（龜圖騰）・進化｜轉成 32×48 像素｜佔 1×2 格｜生圖比例 2:3
```
The upgraded version of that totem, taller, more ornate, with gold trim and brighter colors: the bowl overflowing with clear water into small streams, golden leaves sprouting from the turtle's shell crest. The top of the totem is clearly visible. High top-down 3/4 view, camera looking down at about 45 degrees, the same camera as every other image in the set. The object fills the canvas with only a thin margin. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 32×48 pixels: keep shapes big and readable, every detail at least one twentieth of the image wide. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground, nothing else in the image.
```
