# PixelLab 美術草稿（2026-12-10，凱昀請 Claude 生成）

> **已被第二版取代**：見 `../pixellab_2026-12-11/`（32×32、正面俯視、風格統一）。這版留著當比較。

**還沒放進遊戲，等兩位成員看過、選定再接。** 這個資料夾有 `.gdignore`（在 `art_drafts/`），Godot 不會匯入，不影響遊戲和測試。
**全部是 AI 生成，Steam 要揭露**；正式接進遊戲時再記到 `docs/素材來源.md`。

- 工具：PixelLab（試用方案），2026-12-10。條款見 `docs/核對/授權存檔/PixelLab服務條款_2026-12-10.html`。
- 風格照 `docs/評估/PixelLab實測計畫.md` §0：光從左上、柔和陰影、細節多、不畫地面陰影；提示詞不寫任何遊戲名稱、沒用其他遊戲的圖當參考。
- 這批共用 23 次生成額度（試用方案 40 次，剩 13 次；另有每日額度）。

## beast/：拉車的大型動物（D-031 提議中）

- `beast_side_4legs.png`（196×108，朝右）：凱昀的側面草稿（Google Gemini 生成）去背、翻成朝右後，用 `image_to_pixelart`（faithful 關）重畫成像素圖。草稿本身畫了 5 條腿，Claude 手動擦掉中間那條、補上肚子輪廓線（手修）。
- Gemini 的商用條款還沒查（同戰車那張參考圖）。

## tilesets/：地板材質（`create_topdown_tileset` standard，32 px，各 1 次）

四組都接同一種草地（草地的 base tile 共用），所以能在同一張地圖上混用。每組 16 格 Wang 圖塊（依四個角落是哪種地形挑圖），`.json` 是 PixelLab 給的每格角落資料和裁切範圍。

| 檔案 | 下層地形提示詞 | 備註 |
|---|---|---|
| `ts_water` | clear calm lake water, soft blue-teal with gentle light ripples | 有岸邊（transition 0.25：grassy earth bank with wet pebbles） |
| `ts_dirt` | worn packed dirt path with small stones and wheel ruts, warm brown | 平的 |
| `ts_stone` | cracked old cobblestone floor of a ruined village, mossy gaps, grey-beige stones | 平的，給廢墟用 |
| `ts_forest` | dark forest floor with fallen leaves, roots and moss, deep green-brown | 平的，給森林用 |

上層一律是 `soft lush meadow grass, smooth gradient shading, small blades`。

## objects/：造景和破屋（`create_map_object`，high top-down，selective outline，detailed shading，high detail，各 1 次）

每個提示詞結尾都加：`, soft smooth shading, light from the top-left, rich detail, warm natural colors, no ground shadow`

| 檔案 | 大小 | 提示詞開頭 |
|---|---|---|
| `tree_oak` | 96×112 | a large round leafy oak tree with soft layered foliage clusters |
| `tree_pine` | 80×112 | a tall dark green pine tree with layered soft needle tiers |
| `tree_young` | 64×88 | a small young birch tree with light green leaves |
| `bush` | 48×40 | a round leafy green bush with a few small berries |
| `grass_tall` | 32×32 | a clump of tall wild grass blades swaying |
| `flowers` | 32×32 | a small patch of grass with tiny white and yellow wildflowers |
| `reeds` | 40×48 | a clump of cattail reeds growing at a lake edge |
| `lilypads` | 40×32 | three floating lily pads with one pink water lily |
| `rock_big` | 64×52 | a large mossy grey boulder with cracks |
| `rocks_small` | 48×36 | a cluster of three small grey stones with a bit of moss |
| `log` | 72×40 | a fallen hollow tree log with moss and a small mushroom |
| `house_tower` | 96×128 | a crumbling round stone watchtower ruin, top broken off, ivy |
| `house_wall` | 112×96 | a ruined cottage corner: two broken stone walls with an empty window frame |
| `house_long2` | 160×120 | a heavily destroyed long stone farmhouse, most of the roof collapsed |
| `house_hut2` | 112×104 | a heavily destroyed small wooden hut, roof fully caved in |
| `house_hut`、`house_long`、`house_burnt`、`house_burnt2` | | 第一輪和燒毀屋重生，**看起來太完整、不夠破**，留著當比較，建議不用 |

破屋目前能用的是 4 種：圓塔廢墟、殘牆、破長石屋、破茅屋。房子圖的底部自帶一小塊草地或石板。

## maps/：自然配置示範（PixelLab 地圖工具，不花額度）

- `mapA_terrain.png`：只有地形。河從上方蜿蜒流進湖，再往右流出地圖；右上一片森林地、左下小樹林；一條路橫貫；左下廢墟石板地；右下小水塘。
- `mapA_full.png`：加上 93 個物件（森林裡密集的松樹和橡樹、湖上睡蓮、岸邊蘆葦、廢墟村落、路邊石頭、草原上零星的草和花）。
- PixelLab 上的地圖叫「暗潮紀元 地形測試 A」，可以在 PixelLab 網站的 Map Workshop 打開再改。

## 接進遊戲前要決定的

- 現在的地面是 16 px 一格、放大 2 倍；這批圖塊是 32 px。要整張換成 32 px（放大 1 倍或 2 倍）還是重生 16 px，要看和角色、戰車放在一起的大小。
- 現在地圖是沿著巨獸的路往右無限延伸的長條，不是一整張固定地圖；河、湖、森林要改成跟著路程隨機長出來，是另一件程式工作。
