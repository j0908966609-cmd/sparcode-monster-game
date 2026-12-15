# 介面（UI）新版：給 Codex 的生圖提示詞（2026-12-16）

凱昀 12/16：介面請 Codex 生一套新的。現在的面板、按鈕、條、時鐘、小地圖都是程式畫的方框（`view/pixelbox.gd`、`view/ui.gd`），跟 Codex 畫的場景和角色比起來太陽春。

- 只做**框和小圖示**，不做字。字照舊用遊戲的像素字由程式寫上去：Codex 畫的字不準，也沒辦法換語言。
- 武器、被動、木頭、石頭、骨頭的圖示已經有了（`assets/v2/icon_*.png`），這份不重做。
- 面板和按鈕是「九宮格」：四個角原樣不動，上下左右的邊和中間會被拉長。所以四個角要一樣，邊上的花紋要能重複，中間要是平的。每條都寫了邊框佔多寬。
- 顏色照現在的介面：深紫黑的底（#1a1420）、青銅色的邊、金色的重點。這份每條的 `MAT` 那段都寫了。
- 生好的原圖放 `art_drafts/codex_ui_2026-12-16/source/<檔名>.png`。轉換：

```
python3 art_drafts/codex_convert.py art_drafts/codex_ui_2026-12-16/source art_drafts/codex_ui_2026-12-16/pixel --prompts art_drafts/codex_prompts_ui_2026-12-16.md
```

- 每條下面的「用在」是放進遊戲後會用在哪裡。換進遊戲時，`view/ui.gd`、`view/pixelbox.gd` 改用這些圖，由凱昀的 Claude 處理。這份只生圖、不改程式。
- 先生面板、按鈕、物品格（第一節）給凱昀看風格，她說可以再生後面兩節。

## 一、面板、按鈕（九宮格：四個角不動，中間和邊拉長）
ui_panel｜通用面板｜轉成 48×48 像素｜生圖比例 1:1
用在：戰鬥左上角的狀態面板、選單每一頁的底、升級小框、提示框
```
Flat front-facing game interface element, no perspective, perfectly straight horizontal and vertical edges, symmetrical left and right. A square interface panel frame. Material theme shared by every interface image: dark aged oak wood and blackened iron, bronze corner rivets, a thin warm bronze inner line, a dark plum-black inner area (#1a1420) that is completely plain and flat. The frame border is exactly one third of the image width on every side and the four corners are identical; the straight edges between the corners repeat a simple even pattern so they can be stretched. The inner area has no pattern, no text and no icons. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 48×48 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

ui_panel_gold｜重要面板（金邊）｜轉成 48×48 像素｜生圖比例 1:1
用在：升級、寶箱、結算、選到的卡片
```
Flat front-facing game interface element, no perspective, perfectly straight horizontal and vertical edges, symmetrical left and right. A square interface panel frame, the same as a plain panel but with a brighter polished gold-bronze border and small gold corner caps, for important windows. Material theme shared by every interface image: dark aged oak wood and blackened iron, bronze corner rivets, a thin warm bronze inner line, a dark plum-black inner area (#1a1420) that is completely plain and flat. The frame border is exactly one third of the image width on every side and the four corners are identical; the straight edges between the corners repeat a simple even pattern so they can be stretched. The inner area has no pattern, no text and no icons. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 48×48 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

ui_button｜按鈕：平常｜轉成 48×24 像素｜生圖比例 2:1
用在：選單所有按鈕
```
Flat front-facing game interface element, no perspective, perfectly straight horizontal and vertical edges, symmetrical left and right. A wide rectangular interface button: a raised dark wood plate with an iron rim and a slightly lighter top edge so it looks thick. Material theme shared by every interface image: dark aged oak wood and blackened iron, bronze corner rivets, a thin warm bronze inner line, a dark plum-black inner area (#1a1420) that is completely plain and flat. The frame border is exactly one quarter of the height of the image width on every side and the four corners are identical; the straight edges between the corners repeat a simple even pattern so they can be stretched. The inner area has no pattern, no text and no icons. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 48×24 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

ui_button_down｜按鈕：按下去｜轉成 48×24 像素｜生圖比例 2:1
用在：按鈕按下時
```
Flat front-facing game interface element, no perspective, perfectly straight horizontal and vertical edges, symmetrical left and right. The same wide rectangular interface button pressed down: the plate looks sunk in, the top edge darker and the bottom edge lighter, everything else identical. Material theme shared by every interface image: dark aged oak wood and blackened iron, bronze corner rivets, a thin warm bronze inner line, a dark plum-black inner area (#1a1420) that is completely plain and flat. The frame border is exactly one quarter of the height of the image width on every side and the four corners are identical; the straight edges between the corners repeat a simple even pattern so they can be stretched. The inner area has no pattern, no text and no icons. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 48×24 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

ui_button_focus｜按鈕：選到（亮框）｜轉成 48×24 像素｜生圖比例 2:1
用在：手把、鍵盤選到的按鈕外圈
```
Flat front-facing game interface element, no perspective, perfectly straight horizontal and vertical edges, symmetrical left and right. Only a glowing bright gold rectangular outline ring with square notched corners, the inside fully magenta, used to highlight the selected button. Material theme shared by every interface image: dark aged oak wood and blackened iron, bronze corner rivets, a thin warm bronze inner line, a dark plum-black inner area (#1a1420) that is completely plain and flat. The frame border is exactly one eighth of the height of the image width on every side and the four corners are identical; the straight edges between the corners repeat a simple even pattern so they can be stretched. The inner area has no pattern, no text and no icons. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 48×24 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

ui_slot｜物品格｜轉成 24×24 像素｜生圖比例 1:1
用在：武器、被動、塔的格子、圖鑑的格子
```
Flat front-facing game interface element, no perspective, perfectly straight horizontal and vertical edges, symmetrical left and right. A small square inventory slot: a sunk dark socket with an iron rim and four tiny rivets. Material theme shared by every interface image: dark aged oak wood and blackened iron, bronze corner rivets, a thin warm bronze inner line, a dark plum-black inner area (#1a1420) that is completely plain and flat. The frame border is exactly one quarter of the image width on every side and the four corners are identical; the straight edges between the corners repeat a simple even pattern so they can be stretched. The inner area has no pattern, no text and no icons. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 24×24 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

ui_slot_gold｜物品格：可進化／選到｜轉成 24×24 像素｜生圖比例 1:1
用在：可以進化的武器格、選到的格子
```
Flat front-facing game interface element, no perspective, perfectly straight horizontal and vertical edges, symmetrical left and right. The same small square inventory slot but with a bright gold rim and a soft gold corner sparkle at the top right. Material theme shared by every interface image: dark aged oak wood and blackened iron, bronze corner rivets, a thin warm bronze inner line, a dark plum-black inner area (#1a1420) that is completely plain and flat. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 24×24 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

## 二、條、橫幅、時鐘
ui_bar｜血條、經驗條的外框（三段：左右兩端不動，中間拉長）｜轉成 64×12 像素｜生圖比例 16:3
用在：英雄血條、戰車血條、經驗條、頭目血條；條裡面的顏色照舊用程式填
```
Flat front-facing game interface element, no perspective, perfectly straight horizontal and vertical edges, symmetrical left and right. A long thin empty bar frame: iron caps at the left and right ends, a thin dark wood rim along the top and bottom, the inside an empty dark channel (#14101c). The end caps are each one eighth of the width. Material theme shared by every interface image: dark aged oak wood and blackened iron, bronze corner rivets, a thin warm bronze inner line, a dark plum-black inner area (#1a1420) that is completely plain and flat. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 64×12 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

ui_bar_boss｜頭目血條外框｜轉成 128×16 像素｜生圖比例 8:1
用在：頭目出場時畫面上方的大血條
```
Flat front-facing game interface element, no perspective, perfectly straight horizontal and vertical edges, symmetrical left and right. A long ornate bar frame for a boss health bar: iron end caps shaped like small horned skulls, a dark iron rim, the inside an empty dark channel. Material theme shared by every interface image: dark aged oak wood and blackened iron, bronze corner rivets, a thin warm bronze inner line, a dark plum-black inner area (#1a1420) that is completely plain and flat. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 128×16 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

ui_banner｜夜晚來臨的橫幅｜轉成 192×32 像素｜生圖比例 6:1
用在：「第 1 晚」「包圍！」這類大字的底
```
Flat front-facing game interface element, no perspective, perfectly straight horizontal and vertical edges, symmetrical left and right. A long horizontal cloth banner ribbon in deep dark purple with a frayed bronze trim along the top and bottom and folded swallow-tail ends at the left and right, the middle completely plain so text can be written on it. Material theme shared by every interface image: dark aged oak wood and blackened iron, bronze corner rivets, a thin warm bronze inner line, a dark plum-black inner area (#1a1420) that is completely plain and flat. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 192×32 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

ui_clock｜日夜時鐘的底板｜轉成 96×24 像素｜生圖比例 4:1
用在：畫面上方中間的「第 1 天 105」
```
Flat front-facing game interface element, no perspective, perfectly straight horizontal and vertical edges, symmetrical left and right. A wide plaque for a day and night clock: a dark wood plate with an iron rim, a round empty socket on the left end for a sun or moon icon, the rest plain so a day number and a timer can be written on it. Material theme shared by every interface image: dark aged oak wood and blackened iron, bronze corner rivets, a thin warm bronze inner line, a dark plum-black inner area (#1a1420) that is completely plain and flat. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 96×24 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

ui_minimap｜小地圖外框｜轉成 96×96 像素｜生圖比例 1:1
用在：右下角的小地圖
```
Flat front-facing game interface element, no perspective, perfectly straight horizontal and vertical edges, symmetrical left and right. A square map frame: a thick dark wood and iron border with a small brass compass rose at the top edge, the inside fully magenta (empty). The border is one sixth of the width. Material theme shared by every interface image: dark aged oak wood and blackened iron, bronze corner rivets, a thin warm bronze inner line, a dark plum-black inner area (#1a1420) that is completely plain and flat. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 96×96 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

ui_keycap｜按鍵｜轉成 16×16 像素｜生圖比例 1:1
用在：升級小框、蓋塔提示裡的 1、2、3、R 這類按鍵（字由程式寫上）
```
Flat front-facing game interface element, no perspective, perfectly straight horizontal and vertical edges, symmetrical left and right. A single blank square keyboard key cap seen from the front: light warm grey stone with a darker lower edge so it looks pressable, the top face plain with no letter. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 16×16 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

## 三、小圖示（16×16）
icon_heart｜血量｜轉成 16×16 像素｜生圖比例 1:1
用在：英雄血量旁邊
```
A single small game interface icon: a red heart with a dark outline, centered, bold simple silhouette with a dark brown outline, front view. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 16×16 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

icon_wagon｜戰車｜轉成 16×16 像素｜生圖比例 1:1
用在：戰車血量旁邊（現在寫一個「車」字）
```
A single small game interface icon: a small front-left view of a wooden war wagon with two big wheels, centered, bold simple silhouette with a dark brown outline, front view. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 16×16 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

icon_orb｜養分｜轉成 16×16 像素｜生圖比例 1:1
用在：身上、車上的養分數字旁邊
```
A single small game interface icon: a glowing pale green round seed of light with a tiny leaf, centered, bold simple silhouette with a dark brown outline, front view. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 16×16 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

icon_gem｜經驗｜轉成 16×16 像素｜生圖比例 1:1
用在：經驗條旁邊、升級
```
A single small game interface icon: a small blue faceted crystal shard, centered, bold simple silhouette with a dark brown outline, front view. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 16×16 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

icon_sun｜白天｜轉成 16×16 像素｜生圖比例 1:1
用在：日夜時鐘的白天
```
A single small game interface icon: a small bright warm yellow sun with short rays, centered, bold simple silhouette with a dark brown outline, front view. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 16×16 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

icon_moon｜夜晚｜轉成 16×16 像素｜生圖比例 1:1
用在：日夜時鐘的夜晚
```
A single small game interface icon: a small pale lilac crescent moon, centered, bold simple silhouette with a dark brown outline, front view. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 16×16 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

icon_skull｜擊殺｜轉成 16×16 像素｜生圖比例 1:1
用在：擊殺數、結算畫面
```
A single small game interface icon: a small off-white skull, centered, bold simple silhouette with a dark brown outline, front view. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 16×16 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

icon_reroll｜重抽｜轉成 16×16 像素｜生圖比例 1:1
用在：升級的重抽
```
A single small game interface icon: two curved arrows chasing each other in a circle, gold, centered, bold simple silhouette with a dark brown outline, front view. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 16×16 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

icon_lock｜上鎖｜轉成 16×16 像素｜生圖比例 1:1
用在：還沒解鎖的英雄、塔、圖鑑
```
A single small game interface icon: a small iron padlock, centered, bold simple silhouette with a dark brown outline, front view. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 16×16 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

icon_pin｜畫面外的標記｜轉成 16×16 像素｜生圖比例 1:1
用在：指向畫面外的戰車、隊友、頭目（程式會轉方向）
```
A single small game interface icon: a sharp gold arrowhead pointing to the right, centered, bold simple silhouette with a dark brown outline, front view. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 16×16 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

icon_check｜完成｜轉成 16×16 像素｜生圖比例 1:1
用在：完成的目標、已選
```
A single small game interface icon: a bold green check mark, centered, bold simple silhouette with a dark brown outline, front view. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 16×16 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

icon_warn｜警告｜轉成 16×16 像素｜生圖比例 1:1
用在：戰車被咬、馬車滿了
```
A single small game interface icon: a small orange triangle with an exclamation mark made of a thick bar and a dot, centered, bold simple silhouette with a dark brown outline, front view. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 16×16 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

（凱昀的 Claude 寫的）
