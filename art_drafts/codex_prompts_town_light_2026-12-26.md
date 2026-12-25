# 王城：冬天和中午的底圖（2026-12-26）

凱昀 12/26：王城要有日夜和四季，而且整座城的光影要一起變。現在是遊戲用算的，把夕陽那張圖換成早晨、白天、晚上的光，春天和秋天的草木也是（畫面：`art_drafts/town_light_2026-12-26/now.png`）。

用算的已經可以玩，這兩樣用畫的會更好，請 Codex 重畫：

1. **冬天**：雪要有厚度，屋簷有積雪的邊。用算的只能把顏色換成雪。
2. **中午**：夕陽的橘光畫在牆上和地上，用算的只能蓋淡，影子的方向也改不了。

早晨、晚上、春天、秋天不用生。

## 怎麼生

- 這是「改圖」，不是重畫一張。IMAGE 1 是下面寫的那張（都在 `art_drafts/town_hub_v8_2026-12-15/source/`）。
- **先生 `hub_master_winter` 一張給凱昀看**，同意後再生其他的。
- **位置要完全對得上**：遊戲會照原圖的輪廓把每棟建築裁下來，歪掉幾個像素就會切到旁邊。生好後和 IMAGE 1 疊在一起看，屋頂、城門、路、橋的邊緣差超過原圖 4 個像素就重生。
- 大小和 IMAGE 1 一樣，不要縮小、不要轉像素，也不要裁。放在 `art_drafts/town_light_2026-12-26/source/<檔名>.png`，另外放一張和 IMAGE 1 各半透明疊起來的 `review/<檔名>_overlay.png`。
- 同一季的兩張（全部蓋好、空地）除了空地以外要一模一樣。先生全部蓋好的，再拿它當第二張參考圖生空地。
- 只生圖，不要改 `assets/` 和程式。換進遊戲由凱昀的 Claude 處理。

## 提示詞（4 張）

hub_master_winter｜冬天的王城，全部蓋好｜IMAGE 1：`hub_master_sunset.png`｜1585×992
```
Edit IMAGE 1. Keep exactly the same picture: same camera, same framing, same size, and every building, roof, window, wall, tower, road, fence, bridge, stream, rock, cart and tree in exactly the same place with exactly the same outline, to the pixel. Do not move, add, remove, resize or redesign anything. Change only what is described here. Same pixel-art finish as IMAGE 1: one uniform pixel size over the whole picture, crisp clusters, no blur, no soft glow, no bloom, no anti-aliasing, no text, no people, no birds, no smoke, no flags moving.

Midwinter after a calm snowfall. Thick smooth snow lies on every roof as a clean continuous blanket with a slightly thicker rounded edge at the eaves and only a few dark slate tiles showing near the ridge and chimneys. Snow caps on battlements, tower roofs, walls, fences, log piles, stone blocks, cart, well and stall. Stone walls and timber walls stay bare and keep their own colour. Grass is fully covered by smooth snow with soft blue-grey shadow shapes; broad-leaf trees carry heavy snow on top with dark branches and muted olive leaves showing underneath; bushes are snow mounds. The dirt roads are trodden: packed brown earth in the middle with clean snow banks along both edges. The stream still flows, dark, with thin ice along the banks. Snow is off-white with blue-grey shadows, never pure white, in large calm areas, no speckles and no scattered single pixels. The sky, the sun and the light direction stay exactly as in IMAGE 1.
```

hub_backdrop_winter｜冬天的王城，還沒升級的空地｜IMAGE 1：`hub_backdrop.png`｜1585×992
```
Edit IMAGE 1. Keep exactly the same picture: same camera, same framing, same size, and every building, roof, window, wall, tower, road, fence, bridge, stream, rock, cart and tree in exactly the same place with exactly the same outline, to the pixel. Do not move, add, remove, resize or redesign anything. Change only what is described here. Same pixel-art finish as IMAGE 1: one uniform pixel size over the whole picture, crisp clusters, no blur, no soft glow, no bloom, no anti-aliasing, no text, no people, no birds, no smoke, no flags moving.

Midwinter after a calm snowfall. Thick smooth snow lies on every roof as a clean continuous blanket with a slightly thicker rounded edge at the eaves and only a few dark slate tiles showing near the ridge and chimneys. Snow caps on battlements, tower roofs, walls, fences, log piles, stone blocks, cart, well and stall. Stone walls and timber walls stay bare and keep their own colour. Grass is fully covered by smooth snow with soft blue-grey shadow shapes; broad-leaf trees carry heavy snow on top with dark branches and muted olive leaves showing underneath; bushes are snow mounds. The dirt roads are trodden: packed brown earth in the middle with clean snow banks along both edges. The stream still flows, dark, with thin ice along the banks. Snow is off-white with blue-grey shadows, never pure white, in large calm areas, no speckles and no scattered single pixels. The sky, the sun and the light direction stay exactly as in IMAGE 1. The empty building plots stay empty: flat trodden earth with a little snow.
```

hub_master_noon｜中午的王城，全部蓋好｜IMAGE 1：`hub_master_sunset.png`｜1585×992
```
Edit IMAGE 1. Keep exactly the same picture: same camera, same framing, same size, and every building, roof, window, wall, tower, road, fence, bridge, stream, rock, cart and tree in exactly the same place with exactly the same outline, to the pixel. Do not move, add, remove, resize or redesign anything. Change only what is described here. Same pixel-art finish as IMAGE 1: one uniform pixel size over the whole picture, crisp clusters, no blur, no soft glow, no bloom, no anti-aliasing, no text, no people, no birds, no smoke, no flags moving.

Clear midday light instead of sunset. The sun is high and out of frame, slightly to the left. Remove all orange sunset light from walls, roofs, roads and trees. Stone is neutral grey-brown, roofs are cool slate grey, grass and leaves are natural muted green, roads are pale dry earth. Shadows are short, fall down and slightly to the right, and are cool grey, with darker shade under eaves, arches, open sheds and trees. Windows are unlit: dark blue-grey glass. The furnace of the smithy still burns but casts no light on the ground. The sky is a soft muted blue with the same cloud shapes as IMAGE 1 in pale grey-white, and no sun disc.
```

hub_backdrop_noon｜中午的王城，還沒升級的空地｜IMAGE 1：`hub_backdrop.png`｜1585×992
```
Edit IMAGE 1. Keep exactly the same picture: same camera, same framing, same size, and every building, roof, window, wall, tower, road, fence, bridge, stream, rock, cart and tree in exactly the same place with exactly the same outline, to the pixel. Do not move, add, remove, resize or redesign anything. Change only what is described here. Same pixel-art finish as IMAGE 1: one uniform pixel size over the whole picture, crisp clusters, no blur, no soft glow, no bloom, no anti-aliasing, no text, no people, no birds, no smoke, no flags moving.

Clear midday light instead of sunset. The sun is high and out of frame, slightly to the left. Remove all orange sunset light from walls, roofs, roads and trees. Stone is neutral grey-brown, roofs are cool slate grey, grass and leaves are natural muted green, roads are pale dry earth. Shadows are short, fall down and slightly to the right, and are cool grey, with darker shade under eaves, arches, open sheds and trees. Windows are unlit: dark blue-grey glass. The furnace of the smithy still burns but casts no light on the ground. The sky is a soft muted blue with the same cloud shapes as IMAGE 1 in pale grey-white, and no sun disc. The empty building plots stay empty.
```
