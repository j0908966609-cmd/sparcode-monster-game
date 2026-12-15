# 王城：拆圖＋動畫（2026-12-15）

凱昀 12/15：王城要用沙子軒 #264 那張比較藍、退紅的總圖 `art_drafts/town_hub_v8_2026-12-15/source/hub_master_sunset.png`，而且要有動畫：
- 河會流動。
- 城堡和城門的旗子會飄。
- 鳥會拍翅膀飛過天空。
- 鐵匠鋪爐火、收容所門口的營火會閃。
- 煙囪會冒煙。
- 救回來的人在城裡走路。

動畫一定要一格一格畫，不要把同一張圖摳出來平移或縮放。

救回來的人走路已經用遊戲現有的 8 格人物圖做好（`view/town.gd` 的 `_walkers`），這份不用畫人物。

## A. 拆圖（先做）

遊戲的王城是一張背景加 22 張建築，建築升級時會換圖，所以總圖要拆開。

- 照第七版 `art_drafts/town_hub_2026-12-12/codex_town_hub.md` 第三節 23 條逐條生成，但有三處不同：
  1. 參考圖改附 `hub_master_sunset.png`（不是第七版總圖）。
  2. 每條的 `[共用風格]` 換成下面這段英文。
  3. 檔名、像素大小、等級（lv0～lv3／lv4）都跟第七版一樣。
- 建築位置照 `art_drafts/town_hub_2026-12-12/layout.json`。總圖本來就照這個配置，所以點擊範圍不用改。
- 生好的圖放 `art_drafts/town_hub_v8_2026-12-15/source/<檔名>.png`。轉換和檢查照第七版的 `tools/build.py`。
- `hub_backdrop` 裡不要有任何會動的東西：旗子、爐火、煙、河面的反光都拿掉，交給 B 的動畫畫。河本身的形狀和顏色要留著。
- 城門拱門看出去要是路通到森林，跟 #264 總圖一樣，看不到天空。

共用風格：

```
Exactly the same art style, colors, lighting and level of detail as the attached reference image (a refined sunset royal town with reduced red cast): bold simple shapes, flat shading with three tones per material, crisp dark outlines, earthy browns, slate grey stone, moss greens, a soft orange sunset, warm amber window light, no texture noise, no thin lines, no soft gradients, no blur, no text, no characters or people.
```

## B. 動畫（**先不要做**：等 A 拆完、凱昀看過再說；每條都附 `hub_master_sunset.png` 當參考）

格式跟其他提示詞檔一樣，`codex_convert.specs()` 讀得到：每條一行規格，後面接一個程式碼區塊。

- 每張都是橫排的格子圖：N 格等寬排開，格子之間不留空，最後一格接回第一格要順。
- 背景是純洋紅（#FF00FF），沒有地面影子。
- 每格要真的畫出不同形狀：火焰的舌頭、煙的團塊、旗面的波浪、翅膀的位置都要變。不能只是同一張圖移動或放大。
- 東西站在格子底部中間：旗子的旗桿頂、火的底部、煙囪口都對齊格子底部中間。程式用這個點對位。
- 生好放 `art_drafts/town_hub_v8_2026-12-15/anim/source/`，轉換後的成品放 `assets/town_hub/anim/<檔名>.png`。播放的程式等圖好了再由凱昀的 Claude 接。

hub_anim_flag｜城堡旗子（三支共用）｜轉成 160×14（8 格，每格 20×14） 像素｜生圖比例 用最寬的橫圖，8 格等寬排開

```
A horizontal animation strip of 8 equal frames, side by side with no gaps, of one small red pennant flag on a short dark pole tip, waving in the wind toward the right, matching the flags on the castle towers in the reference image. The pole tip stands at the bottom center of every frame and does not move; only the cloth moves. Frame by frame the cloth ripples as a travelling wave from the pole to the tip, so the shape of the cloth is clearly different in every frame, and frame 8 flows smoothly back into frame 1. Same art style and colors as the reference image, crisp dark outline, three tones of red, solid flat pure magenta background (#FF00FF), no ground, no shadow. It will be shrunk to 20×14 pixels per frame: keep the shapes big and simple.
```

hub_anim_gate_flag｜城門旗子｜轉成 160×14（8 格，每格 20×14） 像素｜生圖比例 用最寬的橫圖，8 格等寬排開

```
A horizontal animation strip of 8 equal frames, side by side with no gaps, of the red swallow-tailed flag on top of the town gate tower in the reference image, waving in the wind toward the right. The pole tip stands at the bottom center of every frame and does not move; only the cloth moves. The cloth ripples as a travelling wave from the pole to the forked tip, clearly different shape in every frame, frame 8 flows smoothly back into frame 1. Same art style and colors as the reference image, crisp dark outline, solid flat pure magenta background (#FF00FF), no ground, no shadow. It will be shrunk to 20×14 pixels per frame: keep the shapes big and simple.
```

hub_anim_forge｜鐵匠鋪爐火｜轉成 224×22（8 格，每格 28×22） 像素｜生圖比例 用最寬的橫圖，8 格等寬排開

```
A horizontal animation strip of 8 equal frames, side by side with no gaps, of the glowing fire inside the arched blacksmith forge opening from the reference image: a bed of red-hot coals at the bottom and orange-yellow flames licking upward, with one or two tiny sparks. Only the fire, no stone arch, no building. The base of the fire sits at the bottom center of every frame. Every frame has different flame tongues (they rise, split, flicker and die back), frame 8 flows smoothly back into frame 1. Same art style as the reference image, flat shading with deep red, orange and pale yellow, no soft glow or blur, solid flat pure magenta background (#FF00FF). It will be shrunk to 28×22 pixels per frame: keep the flame shapes big and simple.
```

hub_anim_campfire｜收容所門口的小火｜轉成 128×16（8 格，每格 16×16） 像素｜生圖比例 用最寬的橫圖，8 格等寬排開

```
A horizontal animation strip of 8 equal frames, side by side with no gaps, of the small fire burning by the stone shelter's door in the reference image: a few logs with small orange flames. The logs stay still at the bottom center of every frame; the flames change shape every frame (rise, flicker, lean), frame 8 flows smoothly back into frame 1. Same art style as the reference image, flat shading, no soft glow or blur, solid flat pure magenta background (#FF00FF). It will be shrunk to 16×16 pixels per frame: keep shapes big and simple.
```

hub_anim_smoke｜煙囪的煙｜轉成 240×40（12 格，每格 20×40） 像素｜生圖比例 用最寬的橫圖，12 格等寬排開

```
A horizontal animation strip of 12 equal frames, side by side with no gaps, of grey chimney smoke rising from the bottom center of each frame (where the chimney mouth would be, chimney not drawn). Soft round puffs are born small at the bottom, grow, drift slightly to the right and up, and fade into lighter grey near the top. Every frame shows the puffs at a new position and shape, and frame 12 flows smoothly back into frame 1 so it loops forever. Same art style and colors as the reference image, flat shading with two or three greys, a dark outline only on the lower puffs, no blur, solid flat pure magenta background (#FF00FF). It will be shrunk to 20×40 pixels per frame: keep the puffs big and simple.
```

hub_anim_water｜溪流水面｜轉成 256×12（8 格，每格 32×12） 像素｜生圖比例 用最寬的橫圖，8 格等寬排開

```
A horizontal animation strip of 8 equal frames, side by side with no gaps, of a short piece of the small stream from the reference image, seen from the same angle: blue-grey water with a few white and light blue ripple highlights and a little foam, flowing from upper right to lower left. Draw only the water surface, no banks, no grass. Every frame the ripples and highlights have moved along the flow and changed shape, frame 8 flows smoothly back into frame 1. Same art style and colors as the stream in the reference image, flat shading, no blur, solid flat pure magenta background (#FF00FF) around the water. It will be shrunk to 32×12 pixels per frame: keep the ripples big and simple.
```

hub_anim_bird｜飛鳥｜轉成 128×10（8 格，每格 16×10） 像素｜生圖比例 用最寬的橫圖，8 格等寬排開

```
A horizontal animation strip of 8 equal frames, side by side with no gaps, of one small dark bird flying to the right, like the distant birds in the sunset sky of the reference image. A full wing-flap cycle: wings fully up, half, level, fully down, half, level, gliding, back to up; the body stays at the same place in every frame, only the wings move. Frame 8 flows smoothly back into frame 1. Dark silhouette with a slightly lighter wing edge, solid flat pure magenta background (#FF00FF). It will be shrunk to 16×10 pixels per frame: keep it simple and bold.
```
