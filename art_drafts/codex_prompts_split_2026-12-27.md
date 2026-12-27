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
| 1 | **王城 16:9 左邊的巨獸休息處（2 張，下面 A，12/27 改過規格）** | 不用等 |
| 2～4 | 太陽月亮、城堡裡面、聲音 | 做完了（#433），月亮、王座廳、聲音已經接進凱昀的試玩分支 |

原本的第 5～7 項（寬圖空地版、冬天、破敗）**都取消，不用生**：程式已經做好冬天和破敗。

- 圖放 `art_drafts/split_2026-12-27/source/`，聲音放 `art_drafts/split_2026-12-27/sound/`。
- 只放原圖和聲音檔，不要改 `assets/` 和程式；接進遊戲由凱昀的 Claude 做。
- 畫好的圖和 IMAGE 1 疊在一起看：沒有要改的東西，邊緣差超過 4 個像素就重生。另外放一張半透明疊圖在 `review/`。
- PR #408 裡的四張冬天、中午提示詞都不用生：冬天和中午都由程式做。
- 頭目的走路、招式、倒下 #420 已經生好了，不用再生。其他舊清單（#373、#396、#407、#415）照原本的 Issue，已經生好的不要再生。

## 每一張都要加在最後的共同規則

```
Realistic dark-fantasy pixel art, same finish as IMAGE 1: one uniform pixel size over the whole picture, crisp clusters, no blur, no soft glow, no bloom, no anti-aliasing, no scattered single-pixel noise, no text, no people or creatures besides the subject described. Not cute, not cartoon.
```

## A. 王城 16:9：左邊加寬，給巨獸躺著休息

凱昀看過 `hub_wide` 後改了規格，`hub_wide`、`hub_left`、`hub_right` 都不用了：

- 整張是 **16:9，1764×992**。
- 原本的王城（採石場、河、橋、房子）一個像素都不動，整塊貼到最右邊。
- 多出來的寬度全部在左邊，是 **179 像素**。那裡是巨獸躺著休息的地方，**不要任何建築**：沒有棚子、木樁、飼料架、水槽。
- 圖上不要畫巨獸，巨獸由遊戲畫上去。

原圖是 `art_drafts/town_hub_v8_2026-12-15/source/hub_master_sunset.png`（1585×992）。IMAGE 1 是先貼好的 1764×992 畫布：左邊 179 像素填純洋紅 #FF00FF，右邊 x=179 到 1764 貼底圖。生完後用程式把原圖的 1585 像素貼回去，確認一個像素都沒變；左邊的接縫也要對上。

兩張都放 `art_drafts/split_2026-12-27/source/`。工具只能畫固定比例時，先在外圍多留洋紅，生完再裁回 1764×992，不要縮放。

hub_169｜底圖：`hub_master_sunset.png`
```
IMAGE 1 is a town picture whose left 179 pixels are flat magenta. Replace only the magenta area and keep the other 1585 pixels exactly as they are, to the pixel. Continue the sunset sky, distant hills, stone city wall, trees and ground to the left without any visible seam. In the lower part of the new area, from about 78% to 93% of the picture height, paint an open resting place for one enormous animal: flat trampled bare earth with a little flattened straw and a few big footprints, soft grass at its edges, running into the ground of the original picture on the right. No building, no lean-to, no posts, no fence, no trough, no hay rack, no rope, no animal, no people. Same viewing angle, same light and same pixel size as the rest.
```

hub_169_backdrop｜底圖：空地版 `hub_backdrop.png`（同一個資料夾）；IMAGE 2 是做好的 `hub_169.png`
```
IMAGE 1 is the same town with empty building plots; its left 179 pixels are flat magenta. IMAGE 2 is the finished picture, for layout only. Replace only the magenta area and keep the other 1585 pixels exactly as they are, to the pixel. Paint the same sky, hills, trees and trampled resting place as in IMAGE 2, in exactly the same positions, but leave out the stone city wall: show the hills and trees behind it instead. No building, no posts, no animal, no people.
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
