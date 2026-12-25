# 介面（UI）第二批：給 Codex 的生圖提示詞（2026-12-23）

第一批（`codex_prompts_ui_2026-12-16.md`，圖在 #343）接進遊戲時（#377）發現還缺這 4 張。風格要和第一批一樣，請先看 #343 的圖再生。

- 只做框，不做字：字由遊戲寫上去，圖上不能有任何字母或符號文字。
- 顏色照第一批：深紫黑的底（#1a1420）、深色橡木、黑鐵、青銅。不要粉紅、淡紫。
- 生好的原圖放 `art_drafts/codex_ui2_2026-12-23/source/<檔名>.png`。轉換：

```
python3 art_drafts/codex_convert.py art_drafts/codex_ui2_2026-12-23/source art_drafts/codex_ui2_2026-12-23/pixel --prompts art_drafts/codex_prompts_ui2_2026-12-23.md
```

- 這份只生圖、不改程式。換進遊戲由凱昀的 Claude 處理。

## 一、還缺的 4 張
ui_banner_dawn｜天亮的橫幅｜轉成 192×32 像素｜生圖比例 6:1
用在：「天亮了」大字的底（現在只有上下兩條金線），字由遊戲寫上去
```
Flat front-facing game interface element, no perspective, perfectly straight horizontal and vertical edges, symmetrical left and right. A long horizontal cloth banner ribbon for the moment the sun rises, in warm dark amber cloth with a bronze trim along the top and bottom, folded swallow-tail ends and a small half sun ornament at the left and right, the middle completely plain and flat so light text can be written on it. Material theme shared by every interface image: dark aged oak wood and blackened iron, bronze corner rivets, a thin warm bronze inner line, a dark plum-black inner area (#1a1420) that is completely plain and flat. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 192×32 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

ui_banner_boss｜頭目出現的橫幅｜轉成 192×32 像素｜生圖比例 6:1
用在：「頭目出現」大字的底（現在只有上下兩條紅線），字由遊戲寫上去
```
Flat front-facing game interface element, no perspective, perfectly straight horizontal and vertical edges, symmetrical left and right. A long horizontal torn cloth banner ribbon for a boss appearing, in very dark blood red cloth with a blackened iron trim along the top and bottom, ragged swallow-tail ends and a small horned skull ornament at the left and right, the middle completely plain and flat so light text can be written on it. Material theme shared by every interface image: dark aged oak wood and blackened iron, bronze corner rivets, a thin warm bronze inner line, a dark plum-black inner area (#1a1420) that is completely plain and flat. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 192×32 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

ui_strip｜矮的長條框（九宮格：四個角不動，中間和邊拉長）｜轉成 48×20 像素｜生圖比例 12:5
用在：王城最下面那一條、新手提示、左下角的提醒：這些只有 38～50 高，通用面板的框太厚放不下
```
Flat front-facing game interface element, no perspective, perfectly straight horizontal and vertical edges, symmetrical left and right. A low wide interface strip frame, slimmer than a normal panel: a thin dark oak border with one small iron rivet in each corner. The border is one fifth of the height on every side, all four corners are identical, the edges between them are plain and repeatable, the inside is flat and empty. Material theme shared by every interface image: dark aged oak wood and blackened iron, bronze corner rivets, a thin warm bronze inner line, a dark plum-black inner area (#1a1420) that is completely plain and flat. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 48×20 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```

ui_title｜遊戲名稱的底板｜轉成 160×40 像素｜生圖比例 4:1
用在：主選單的標題後面，字由遊戲寫上去
```
Flat front-facing game interface element, no perspective, perfectly straight horizontal and vertical edges, symmetrical left and right. A wide wooden sign plate for a game title: a thick dark oak board with blackened iron end caps, a thin bronze inner line and small carved beast horns at the left and right ends. The middle three quarters is a completely plain flat dark plum-black area. Material theme shared by every interface image: dark aged oak wood and blackened iron, bronze corner rivets, a thin warm bronze inner line, a dark plum-black inner area (#1a1420) that is completely plain and flat. Art style shared by every image in this set (keep it identical): clean hand-painted 2D game art, bold simple shapes, flat shading with exactly three tones per material (light, mid, shadow), crisp dark brown outline around the object, muted earthy palette (moss green, warm brown, slate grey, dusty ochre, with dark purple and sickly teal only for dark-tide things), light from the upper left, no texture noise, no thin lines, no soft gradients, no blur or glow haze, no text. It will be shrunk to 160×40 pixels: keep shapes big and readable, no detail thinner than one twentieth of the image. Solid flat pure magenta background (#FF00FF) outside the element, no shadow, nothing else in the image.
```
