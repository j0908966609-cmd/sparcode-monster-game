extends RefCounted
# 原型用的數值。都是起始值，之後依試玩調整。

const DAY_LEN := 105.0
const NIGHT_LEN := 75.0  # 5 晝夜 × 180 秒 = 15 分鐘（試玩版目標）; 加上下面的休整, 實際一局約 1008 秒
const NIGHTS_TO_WIN := 5
# D-038 提議中: 白天和夜晚中間的休整 (時鐘停著、戰車停下、不生新怪), 讓玩家整理狀態、蓋塔
const DUSK_REST := 15.0  # 白天結束後、黑潮來之前
const DAWN_REST := 8.0  # 天亮後、戰車出發前

const BEAST_HP := 600.0
const BEAST_PACE := 36.0  # 白天每秒前進的距離 (D-044 提議中: 原本 30, 試玩時大家都跑到前面採集, 要走很久才回到戰車)
const BEAST_REACH := 170.0  # 英雄離巨獸多近會自動卸下資源
# 戰車上的塔位 (相對巨獸位置), 每一級戰車一組, 都在該級的甲板上 (圖見 view/sprites.gd 的 WAGON_LV_AT)
# D-066 提議中 (凱昀 12/26): Lv1 是兩輪小車, 只能裝 4 座塔; 每升一級多一格, Lv5 一共 8 格。每一組最後那格要靠局內加塔位 (logic/works.gd) 打開, Lv5 本來就全開
const WAGON_SLOTS: Array = [
	[Vector2(140, -42), Vector2(196, -42), Vector2(140, -6), Vector2(196, -6), Vector2(104, -26)],  # Lv1
	[Vector2(52, -42), Vector2(127, -42), Vector2(202, -42), Vector2(68, 2), Vector2(186, 2), Vector2(127, -6)],  # Lv2
	[Vector2(-6, -42), Vector2(64, -42), Vector2(134, -42), Vector2(204, -42), Vector2(28, 8), Vector2(170, 8), Vector2(99, 6)],  # Lv3
	[Vector2(-74, -42), Vector2(-4, -42), Vector2(66, -42), Vector2(136, -42), Vector2(204, -42), Vector2(-46, 12), Vector2(170, 12), Vector2(74, 12)],  # Lv4
	[Vector2(-96, -34), Vector2(-32, -46), Vector2(32, -46), Vector2(96, -34), Vector2(-60, 18), Vector2(60, 18), Vector2(-150, -6), Vector2(150, -6)],  # Lv5
]
const BASE_SLOTS := 4  # 戰車 Lv1 能用的塔位, 每升一級多一格
const SLOT_REACH := 34.0

const HERO_HP := 100.0
const HERO_SPEED := 210.0
# 英雄: 血量, 速度, 起始武器, 解鎖價格 (0 = 一開始就有)
const HEROES := {
	"獵人": {"hp": HERO_HP, "speed": HERO_SPEED, "weapon": "飛刀", "cost": 0, "note": "均衡，起始武器飛刀"},
	"鬥士": {"hp": 150.0, "speed": 195.0, "weapon": "旋斧", "cost": 100, "note": "血多但比較慢，起始武器旋斧"},
	"術士": {"hp": 90.0, "speed": 225.0, "weapon": "落雷", "weapon_lv": 2, "cost": 150, "note": "血少但跑得快，起始武器落雷 2 級"},  # 落雷 1 級的傷害只有飛刀一半, 起始給 2 級才跟得上 (Issue #90)
	"工兵": {"hp": 110.0, "speed": 205.0, "weapon": "十字弩", "passive": "築塔", "cost": 200, "note": "會蓋塔：一開始就有被動築塔，起始武器十字弩"},  # passive: 開局就有 1 級的被動 (佔一格被動欄)
}
const HERO_DOWN := 6.0
const REVIVE_GUARD := 3.0  # D-043 提議中: 倒下後回到戰車旁邊, 這幾秒不會受傷 (不然一出來就被圍著的怪咬倒)
const MAGNET := 70.0

const TOWERS := {
	"箭塔": {"cost": 10, "reach": 230.0, "power": 8.0, "cd": 0.55, "splash": 0.0},
	"砲塔": {"cost": 18, "reach": 190.0, "power": 20.0, "cd": 1.6, "splash": 60.0},
	"冰霜塔": {"cost": 14, "reach": 200.0, "power": 4.0, "cd": 1.0, "splash": 0.0},  # 打到的怪變慢
	"雷塔": {"cost": 22, "reach": 210.0, "power": 12.0, "cd": 1.4, "splash": 0.0},  # 電流跳到旁邊的怪
	"毒霧塔": {"cost": 16, "reach": 200.0, "power": 5.0, "cd": 2.5, "splash": 0.0},  # 在怪腳下留毒, power 是每秒傷害
	"修補塔": {"cost": 20, "reach": 0.0, "power": 5.0, "cd": 2.5, "splash": 0.0},  # 不打怪, 幫巨獸回血, power 是每次回多少
}
const TOWER_MAX_LV := 3
const MANNED_TOWER := 1.5  # D-053 提議中: 親自操塔, 有英雄站在旁邊 (SLOT_REACH) 的塔冷卻走快幾倍; 兩個人站同一座不疊加
const ICE_BREAK := 1.5  # D-053 提議中: 冰碎, 砲塔炸到被冰霜塔凍慢的怪, 那一發的傷害倍率 (用掉減速)
# D-057 提議中: 塔著火 (logic/towers.gd)。著火的塔不會打, 站在旁邊撲滅; 塔不會壞, 不另外扣戰車血, 天亮全部熄滅
const FIRE_FROM_DAY := 3  # 第幾晚起
const FIRE_ROCK := 0.06  # 攻城蟲的石頭砸到戰車, 讓離牠最近的塔著火的機率
const FIRE_BLAST := 0.25  # 自爆蟲炸到戰車時的機率
const FIRE_OUT := 2.0  # 在旁邊站幾秒會熄 (走開歸零)
const FIRE_SPREAD := 15.0  # 放著幾秒會燒到最近的另一座塔
const FIRE_MAX := 2  # 同時最多幾座 (其中最多一座不是蔓延來的)
# 共鳴 (實驗): 英雄待在巨獸附近時, 塔和配對的武器互相加強 (logic/resonance.gd)
const RESONANCE := {"箭塔": ["飛刀", "長矛", "迴旋鏢", "十字弩"], "砲塔": ["旋斧", "火環", "隕石"], "冰霜塔": ["寒霜"], "雷塔": ["落雷", "連鎖閃電", "震地錘"], "毒霧塔": ["毒池", "旋風"], "修補塔": ["血鐮", "聖光"]}
const RESONANCE_REACH := 300.0  # 英雄離巨獸多近才有共鳴
const RESONANCE_WEAPON := 0.06  # 配的塔每一級, 武器傷害 +6%
const RESONANCE_WEAPON_MAX := 0.36  # 武器最多加這麼多 (兩座滿級塔)
const RESONANCE_TOWER := 0.03  # 配的武器每一級, 塔的威力 +3%
const RESONANCE_EVOLVED_LV := 8  # 進化過的武器當成幾級算
# 塔升到滿級會進化: 進化後的名字, 說明
const TOWER_EVOLVED := {
	"箭塔": ["連弩塔", "一次射 2 隻怪"],
	"砲塔": ["震地砲", "爆炸範圍變大, 炸到的怪會變慢"],
	"冰霜塔": ["永凍塔", "一次凍 3 隻, 幾乎動不了"],
	"雷塔": ["雷暴塔", "電流跳 6 隻"],
	"毒霧塔": ["瘟疫塔", "毒霧更大、留得更久"],
	"修補塔": ["聖泉塔", "英雄在戰車附近時也一起回血"],
}
const QUAKE_SPLASH := 100.0  # 震地砲的爆炸半徑


const ENEMIES := {
	"爬行者": {"hp": 12.0, "speed": 72.0, "hit": 10.0, "xp": 1, "size": 12.0, "chase": true},
	"重甲": {"hp": 70.0, "speed": 40.0, "hit": 22.0, "xp": 4, "size": 20.0, "chase": true},
	"衝鋒者": {"hp": 20.0, "speed": 115.0, "hit": 14.0, "xp": 2, "size": 13.0, "chase": false},
	"吐酸者": {"hp": 18.0, "speed": 52.0, "hit": 8.0, "xp": 2, "size": 13.0, "chase": true},
	"分裂者": {"hp": 30.0, "speed": 60.0, "hit": 10.0, "xp": 2, "size": 16.0, "chase": true},  # 死掉裂成兩隻爬行者
	"自爆蟲": {"hp": 10.0, "speed": 95.0, "hit": 0.0, "xp": 2, "size": 11.0, "chase": true},  # 衝到身邊爆炸
	"治療者": {"hp": 25.0, "speed": 48.0, "hit": 6.0, "xp": 3, "size": 14.0, "chase": false},  # 幫附近的怪回血
	"飛蝠": {"hp": 14.0, "speed": 125.0, "hit": 8.0, "xp": 2, "size": 11.0, "chase": true},  # 夜裡英雄離比較遠也會追, 飛起來左右晃
	"鑽地蟲": {"hp": 35.0, "speed": 55.0, "hit": 14.0, "xp": 3, "size": 15.0, "chase": false},  # 離巨獸遠時鑽在地下: 跑很快、不會被減速和擊退
	"攻城蟲": {"hp": 45.0, "speed": 40.0, "hit": 0.0, "xp": 4, "size": 18.0, "chase": false},  # 停在遠處丟石頭砸巨獸
	"角獸王": {"hp": 15000.0, "speed": 46.0, "hit": 45.0, "xp": 30, "size": 36.0, "chase": true, "boss": true},  # 頭目
	"深淵母巢": {"hp": 15000.0, "speed": 30.0, "hit": 35.0, "xp": 30, "size": 40.0, "chase": false, "boss": true},  # 頭目: 一直生爬行者
	"酸霧女王": {"hp": 15000.0, "speed": 40.0, "hit": 30.0, "xp": 30, "size": 34.0, "chase": false, "boss": true},  # 頭目: 向四周放一圈酸液
	"空王": {"hp": 20000.0, "speed": 44.0, "hit": 40.0, "xp": 30, "size": 36.0, "chase": true, "boss": true},  # 最終頭目: 血每少三分之一換一種打法 (衝撞、召怪、酸液加熄塔)
	"角獸": {"hp": 60.0, "speed": 62.0, "hit": 20.0, "xp": 5, "size": 18.0, "chase": true},  # 打倒頭目後混進怪群的小型版
	"竊食蟲": {"hp": 16.0, "speed": 105.0, "hit": 4.0, "xp": 2, "size": 12.0, "chase": true},  # 摸到英雄就偷身上的養分逃走, 打死掉回來
	"爆囊蟲": {"hp": 22.0, "speed": 58.0, "hit": 8.0, "xp": 2, "size": 14.0, "chase": true},  # 死掉向四周噴酸液
	"鐵殼蟲": {"hp": 40.0, "speed": 38.0, "hit": 16.0, "xp": 4, "size": 18.0, "chase": true},  # 硬殼: 每一下的傷害 -SHELL_ARMOR (小傷害打不痛)
	"擄人怪": {"hp": 100.0, "speed": 45.0, "hit": 15.0, "xp": 6, "size": 22.0, "chase": false},  # D-018 提議中: 抓著藥師, 打倒就救回來; 只由 logic/npc.gd 生出來
}
# 難度曲線 (docs/設計/數值與循環.md §3)
const THIEF_TAKE := 5  # 竊食蟲一次偷幾個養分
const POD_BOLTS := 6  # 爆囊蟲死掉噴幾道酸液
const SHELL_ARMOR := 6.0  # 鐵殼蟲每一下少受的傷害 (最少還是受 1)
const HP_DAY_MUL := 2.3  # 怪物血量每天乘上這個倍率 (固定倍率: 後期才跟得上玩家變強的速度)
const WAVE_EVERY := 7.0  # 夜晚每幾秒一波
const WAVE_BASE := 5  # 每波數量 = WAVE_BASE + WAVE_GROWTH × 第幾天²
const WAVE_GROWTH := 3  # D-044 提議中: 原本 4 (第 3 晚每波 41 隻 → 32 隻)
const CHASE_RANGE := 170.0  # 會追英雄的怪, 英雄在這距離內就改追英雄
# 車身, 相對巨獸位置: 打巨獸的怪停在框外面咬, 不疊上去。戰車每一級一塊 (車頭都對齊馬車, 小車往後短), 加上車頭的馬車 (D-029) (圖見 view/sprites.gd 的 WAGON_LV_AT、CART_AT)
const WAGON_BODY: Array[Rect2] = [Rect2(80, -70, 160, 164), Rect2(16, -70, 224, 176), Rect2(-44, -70, 284, 188), Rect2(-112, -70, 352, 200), Rect2(-205, -70, 445, 200)]
const WAGON_TRIM: Array[float] = [36.0, 24.0, 12.0, 0.0, 0.0]  # 小車比較窄: 甲板前面往後縮多少 (make_voxel.py 的 NARROW 乘 4)
const WAGON_STAIRS: Array[float] = [107.0, 129.0, 99.0, 1.0, 19.0]  # D-055 提議中: 每一級戰車的樓梯在哪 (相對巨獸位置, 兩個輪子中間; 模型見 assets/voxel/make_voxel.py)
const CART_BODY := Rect2(250, 5, 290, 120)
# D-063 提議中: 夜裡有人在車上時, 爬行者從前面的樓梯爬上來 (logic/climb.gd)
const JUMP_PUSH := 0.35  # D-063 提議中: 在甲板邊往欄杆外推這麼久就跳下車 (輕輕碰到不會)
const JUMP_TIME := 0.45  # 跳下車在空中幾秒 (這段時間不能攻擊、不能採集)
const CLIMB_FROM_DAY := 2  # 第幾晚開始
const CLIMBERS := 2  # 同時最多幾隻 (走向樓梯、在爬、在車上的都算); 四人多一隻
const CLIMB_REACH := 220.0  # 離樓梯口這麼近的才會去爬
const CLIMB_GAP := 30.0  # 前一隻爬上去這麼遠, 下一隻才踏上樓梯
const CLIMB_DIZZY := 1.0  # 被踢下去暈幾秒
const BEAST_BITE_GAP := 12.0  # 離車身邊緣多近咬得到
const BEAST_BITERS := 6  # 同時最多幾隻怪咬得到巨獸 (沒有上限的話, 一大群貼上來幾秒就咬死, 巨獸血量和強化都沒差)
const NIGHT_BITE_START := 0.15  # 第 1 晚怪咬巨獸的傷害倍率; 每天 +NIGHT_BITE_STEP 到 1 為止 (第一局不蓋塔也不該第一晚就輸)
const NIGHT_BITE_STEP := 0.2  # D-044 提議中: 原本 0.3 (第 3 晚 0.75、第 4 晚起 1); 現在第 3 晚 0.55、第 4 晚 0.75、第 5 晚 0.95
const DAY_BEAST_HIT := 0.06  # 白天的怪咬巨獸的傷害倍率 (巨獸醒著在走; 一小群怪趁英雄去採集時不該很快咬死牠)
const DAY_AGGRO := 400.0  # 白天的怪在路上等, 英雄或巨獸進到這距離內才醒來攻擊
const DAY_SPAWN_AHEAD := Vector2(700, 900)  # 白天的怪生在巨獸前方多遠 (最近, 最遠)
const SPAWN_CLEAR := Vector2(660, 420)  # 怪不生在玩家身邊這麼近 (左右, 上下): 比半個畫面 (640, 400) 大一點; 再大的話英雄站在巨獸旁時夜晚的怪 (離巨獸 650 起) 也會被往外推, 來得變慢
const CAM_LEAN := 0.25  # 鏡頭從英雄往巨獸偏幾成 (view/cam.gd)
const SPAWN_PUSH := 80.0  # 落在畫面裡的話, 每次往外推多遠
const SPAWN_PUSH_TRIES := 16
const DAY_SPAWN_WIDTH := 350.0  # 白天的怪離巨獸行進路線上下多遠
# 頭目戰: 每 BOSS_EVERY 局一次, 最後一晚出現, 沒打倒天不會亮
const BOSS := "角獸王"  # 第一隻頭目 (之後輪流, 見 BOSSES)
const BOSSES := ["角獸王", "深淵母巢", "酸霧女王"]  # 每次頭目局輪到下一隻
const LAST_BOSS := "空王"  # D-070 提議中: 三隻頭目都打倒過 (王冠碎片集滿), 遠征路線的最後是牠
const LAST_DARK := 3.0  # 空王第三段: 每放一圈酸液, 隨機一座塔停幾秒
const BROOD_EVERY := 5.0  # 深淵母巢幾秒生一次小怪
const BROOD_COUNT := 4
const RING_EVERY := 3.5  # 酸霧女王幾秒放一圈酸液
const RING_BOLTS := 12
# 角獸王的衝撞 (D-059 提議中): 停下預告、直直衝出去, 撞到戰車會暈
const RUSH_EVERY := 6.0  # 每幾秒衝一次 (從預告開始算)
const RUSH_WARN := 0.9  # 預告幾秒
const RUSH_WARN_HALF := 0.6  # 血剩一半後的預告, 而且連衝兩次
const RUSH_LEN := 420.0  # 一次衝多遠; 目標在這麼遠以內才衝, 不會從畫面外衝進來
const RUSH_MIN := 60.0  # 離車身比這近就不衝 (貼著戰車時照舊咬): 路線太短, 地上看不到
const RUSH_SPEED := 460.0
const RUSH_WAGON := 40.0  # 撞到戰車扣多少 (和自爆蟲一樣)
const RUSH_DIZZY := 1.5  # 撞到車之後暈幾秒
const OUTRO := 8.0  # D-091 提議中: 過關後還能在天亮的地圖上走幾秒, 才進結算
const BOSS_MINION := "角獸"
const BOSS_EVERY := 3
const BOSS_MINION_CHANCE := 0.15  # 打倒過頭目後, 夜晚每隻怪變成角獸的機率
const THREAT_HP := 0.2  # 威脅等級 (打倒頭目的次數) 每 1 級, 怪物血量 +20%
const BONES_BOSS := 40
# 精英怪: 血多、不會被擊退, 死掉掉寶箱 (§4 F2)
const ELITE_HP := 8.0  # 血量倍率
const ELITE_HIT := 0.6  # 接觸傷害倍率
const ELITE_XP := 10  # 多掉幾顆經驗
const ELITE_SIZE := 1.6  # 畫面上放大幾倍
const ELITE_DAY_AFTER := 5.0  # 白天開始幾秒後路上放一隻精英 (第 2 天起)
const CHEST_REACH := 30.0  # 英雄走到寶箱多近會打開
const CHEST_BONES := 3  # 武器和被動都滿了, 寶箱改給獸骨 (帶回城鎮)
const CHEST_BIG_CHANCE := 0.2  # 寶箱一次升 3 個的機率
const BLAST_REACH := 80.0  # 自爆蟲的爆炸半徑
const BLAST_HERO := 25.0  # 炸到英雄的傷害
const BLAST_BEAST := 40.0  # 炸到巨獸的傷害
const HEAL_EVERY := 3.0  # 治療者幾秒補一次
const HEAL_REACH := 120.0
const HEAL_RATIO := 0.15  # 每次補最大血量的比例
const SPIT_RANGE := 190.0
const SPIT_EVERY := 2.4
const FLYER_CHASE := 420.0  # 飛蝠: 夜裡英雄在這距離內就追英雄
const BURROW_OUT := 150.0  # 鑽地蟲: 離巨獸的車身邊緣這麼近才鑽出地面 (量到車身不是中心: 車身很寬, 量中心的話從車頭來的會躲在地下咬)
const BURROW_SPEED := 150.0
const SIEGE_RANGE := 220.0  # 攻城蟲: 離巨獸這麼近就停下丟石頭 (塔打得到的距離)
const SIEGE_EVERY := 3.0
const SIEGE_DAMAGE := 6.0

const WEAPONS := {
	"飛刀": "射最近的怪",
	"旋斧": "繞身邊轉的斧頭",
	"落雷": "劈隨機的怪",
	"火環": "向外爆開並擊退",
	"長矛": "朝最近的怪刺出, 一直線上的怪全中",
	"連鎖閃電": "打最近的怪, 再跳到旁邊的怪",
	"毒池": "在怪腳下留一灘毒, 待在裡面會持續受傷",
	"寒霜": "向外放出寒氣, 讓周圍的怪變慢",
	"迴旋鏢": "朝最近的怪丟出再飛回來, 一直線上的怪來回各中一次",
	"血鐮": "朝最近的怪揮出扇形斬擊, 每砍中一隻回一點血 (每次最多算 5 隻)",
	"隕石": "砸向附近怪最密集的地方, 落點範圍傷害",
	"聖光": "以戰車為中心放出聖光, 打傷周圍的怪並幫戰車回血",
	"十字弩": "朝上下左右射出穿透的弩箭, 一直線上的怪全中",
	"震地錘": "重擊地面, 打傷身邊的怪並讓牠們短暫動不了",
	"旋風": "在精英、頭目身上或怪最密集的地方颳起旋風, 把周圍的怪捲到中間",
}
# 鐵匠鋪：要先用獸骨解鎖才會出現在升級選項的武器 (武器名稱 -> 價格)
const UNLOCKS := {"連鎖閃電": 60, "毒池": 60, "寒霜": 80, "迴旋鏢": 80, "血鐮": 100, "隕石": 60, "聖光": 60, "十字弩": 80, "震地錘": 100, "旋風": 120}
const PASSIVES := {"力量": "傷害 +15%", "腳程": "移動速度 +12%", "磁力": "吸經驗和養分的範圍 +40", "護甲": "受到的傷害 -12%（最多 -60%）", "急速": "武器冷卻快 10%", "回復": "每秒回 1 點血", "體魄": "血量上限 +20", "專注": "這局可以多重抽 1 次", "築塔": "塔的傷害 +8%", "守護": "戰車血量上限 +60"}
const TOWER_PASSIVE := 0.08  # 築塔每級
const GUARD_PASSIVE := 60.0  # 守護每級
const PASSIVE_MAX_LV := 5
const PASSIVE_SLOTS := 4  # 一局最多帶幾種被動
const WEAPON_MAX_LV := 5
# 進化要配對: 武器滿級 + 身上有這個被動 (幾級都可以) + 打開一個寶箱 (docs/設計/數值與循環.md §4 F1)
const EVOLVE_WITH := {"飛刀": "急速", "旋斧": "力量", "落雷": "磁力", "火環": "護甲", "長矛": "腳程", "連鎖閃電": "急速", "毒池": "回復", "寒霜": "護甲", "迴旋鏢": "腳程", "血鐮": "體魄", "隕石": "力量", "聖光": "回復", "十字弩": "築塔", "震地錘": "體魄", "旋風": "守護"}
# 升級三選一沒東西可選時的替代選項
const SNACKS := {"烤肉": "回 30 點血", "養分包": "車上養分 +10"}
const SNACK_HEAL := 30.0
const SNACK_FOOD := 10
# 武器進化 (立案結論 §4: 滿級要有明顯變化): 進化後的名字, 說明
const EVOLVED := {
	"飛刀": ["千刃", "一次射 5 把, 每把更痛"],
	"旋斧": ["風暴斧", "轉得更遠, 傷害 ×1.5"],
	"落雷": ["雷暴", "一次劈 8 道, 落點會爆開"],
	"火環": ["烈焰環", "放得較慢, 每次爆開三倍痛"],
	"長矛": ["三叉戟", "同時朝三個方向刺出"],
	"連鎖閃電": ["萬雷鏈", "連打 12 隻, 跳得更遠"],
	"毒池": ["瘴氣沼", "毒池更大、更毒, 留得很久"],
	"寒霜": ["冰封", "怪幾乎動不了"],
	"迴旋鏢": ["雙月刃", "前後同時丟出兩支, 飛得更遠"],
	"血鐮": ["血月鐮", "斬擊變成一整圈, 每隻回四點血"],
	"隕石": ["流星雨", "一次砸 3 顆, 落點更大"],
	"聖光": ["天使庇護", "範圍更大、補血四倍, 也補英雄的血"],
	"十字弩": ["八方弩", "同時朝八個方向射出"],
	"震地錘": ["地裂", "範圍更大、怪停得更久、敲得更重"],
	"旋風": ["龍捲", "一次颳兩道, 範圍更大"],
}
# 大招 (進化後) 和小招分開 (D-082 提議中): 大招放得慢、每一下更痛、效果留得久。武器 -> [幾秒放一次, 傷害變幾倍]
# 傷害多加的比變慢的多一點, 一樣的時間打出的傷害大約多一成。旋斧一直繞著人轉, 沒有「放一次」, 不改
const ULT := {
	"飛刀": [0.8, 2.4], "落雷": [4.0, 2.3], "火環": [4.0, 3.1], "長矛": [2.4, 2.3], "連鎖閃電": [3.2, 2.6], "毒池": [6.0, 2.8], "寒霜": [5.0, 2.5],
	"迴旋鏢": [2.6, 2.3], "血鐮": [2.2, 2.7], "隕石": [5.5, 2.3], "聖光": [5.0, 2.5], "十字弩": [2.2, 2.5], "震地錘": [3.8, 2.6], "旋風": [5.5, 2.3],
}
const ULT_POOL := 9.0  # 瘴氣沼留幾秒
const WEAPON_SLOTS := 4
# 武器合體 (D-062 提議中): 兩把進化過的武器合成一格。名字 = 排前面那把的第一個字 + 排後面那把的第二個字, 例如「雷」+「刃」= 雷刃
const FUSE_NAME := {
	"落雷": ["雷", "雷"], "連鎖閃電": ["電", "鏈"], "火環": ["炎", "環"], "寒霜": ["冰", "霜"], "毒池": ["毒", "沼"],
	"隕石": ["星", "隕"], "聖光": ["聖", "光"], "旋風": ["風", "嵐"], "血鐮": ["血", "鐮"], "迴旋鏢": ["月", "輪"],
	"震地錘": ["地", "錘"], "旋斧": ["旋", "斧"], "飛刀": ["千", "刃"], "長矛": ["貫", "矛"], "十字弩": ["連", "弩"],
}
# 升級三選一的權重 (D-074 提議中; 其他的都是 1)
const PICK_OWNED := 3  # 身上已經有的武器
const PICK_PAIR := 4  # 身上的武器進化要配、還沒拿到的被動
# 升到下一級需要的經驗 = XP_BASE + XP_STEP × 目前等級
const XP_BASE := 1
# 升級三選一時可以重抽的次數 (每局); 酒館的「重抽」再加 (研究報告 F-DSN-02: 選項太看運氣是常見負評)
const REROLLS := 1
const XP_STEP := 8

# 局外養成：一局結束拿獸骨, 在結算畫面買永久強化 (每級效果, 第一級價格, 最高等級)
const META := {
	"堅韌": {"note": "英雄血量 +20", "step": 20.0, "cost": 20, "max": 5},
	"利爪": {"note": "傷害 +16%", "step": 0.16, "cost": 25, "max": 5},
	"厚甲": {"note": "戰車血量 +180", "step": 180.0, "cost": 20, "max": 5},
	"存糧": {"note": "開局車上養分 +10", "step": 10.0, "cost": 15, "max": 5},
	"嗅覺": {"note": "吸經驗和養分的範圍 +15", "step": 15.0, "cost": 15, "max": 5},
	"重抽": {"note": "每局重抽升級選項的次數 +1", "step": 1.0, "cost": 30, "max": 3},
}
# 地圖. mud: 地上有泥沼; after 同難度 ("" = 一開始就能選, "任一" = 任何難度過關一次)
const MAPS := {
	"王國平原": {"note": "原本的地圖", "after": "", "mud": false},
	"黑潮沼澤": {"note": "地上有泥沼，英雄和怪走進去都會變慢", "after": "任一", "mud": true},
	"灰燼荒原": {"note": "地上有裂縫，每隔幾秒噴火，英雄和怪站在上面都會受傷", "after": "任一", "mud": false, "vents": true},
}
const MAP := "王國平原"  # 預設地圖
# 遠征路線 (D-050 提議中): 一局走 ROUTE_LAYERS 個節點 (每個一個晝夜) 再打頭目, 和 NIGHTS_TO_WIN 一樣長
const ROUTE_LAYERS := 4
const ROUTE_START := "採集地"  # 起點固定是王國平原的採集地: 第一天和不走路線時一樣, 之後不會再出現
const ROUTE_BOSS := "頭目"
# 節點的種類 (D-052 提議中): 選哪條路就多拿什麼。沒寫的欄位照平常 (sim.here)
# wood／stone: 一棵樹、一塊石頭多給幾個; xp: 白天每隻怪多掉幾顆經驗; beside: 晶簇旁邊輪流多長什麼 (平常是 BESIDE); crystals: 晶簇多密
# packs: 白天每群怪隔多久的倍率 (小 = 怪多); elites: 白天路上幾隻精英; sites: 隔多遠有一處等著救的人; chests: 救出破屋裡的人時多一個寶箱
# land: 景色偏樹林 (正) 還是石頭地 (負), 只有畫面用 (view/draw.gd)
const ROUTE_KINDS := {
	"採集地": {"note": "什麼都有一點"},
	"森林": {"note": "樹多，每棵多給 1 個木頭；怪比較少，石頭很少", "wood": 1, "beside": ["樹"], "packs": 1.5, "land": 0.35},
	"山谷": {"note": "石頭和晶簇多，每塊石頭多給 1 個；怪比較少，樹很少", "stone": 1, "beside": ["石", "石", "", "石"], "crystals": 1.4, "packs": 1.5, "land": -0.45},
	"獵場": {"note": "怪一群接一群，白天每隻多掉 1 顆經驗，路上有 2 隻精英；樹和石頭比較少", "xp": 1, "packs": 0.6, "elites": 2, "beside": ["樹", "", "石", ""], "crystals": 0.7},
	"遺跡": {"note": "等著救的人多一倍，救出破屋裡的人會多一個寶箱", "sites": 750.0, "chests": true},
}
const MUD_REACH := 85.0  # 泥沼半徑
const MUD_SLOW := 0.55  # 在泥沼裡的速度倍率
const MUD_GAP := 260.0  # 泥沼平均間隔 (沿著路)
# 灰燼荒原的火裂縫: 每 VENT_EVERY 秒一輪, 最後 VENT_WARN 秒發紅 (預告), 接著噴 VENT_ON 秒
const VENT_REACH := 60.0
const VENT_GAP := 300.0
const VENT_EVERY := 6.0
const VENT_WARN := 1.0
const VENT_ON := 1.2
const VENT_HERO := 25.0  # 噴發時站在上面, 英雄每秒受的傷害
const VENT_FOE := 40.0  # 怪每秒受的傷害

# 難度: 怪物血量倍率, 每波數量倍率, 獸骨倍率, 說明。after: 要先在哪個難度過關才開放 ("" = 一開始就能選, "任一" = 任何難度過關一次)
const DIFFICULTIES := {
	"簡單": {"hp": 0.75, "count": 0.85, "bones": 0.7, "note": "給第一次玩的人：怪血量 ×0.75、數量 ×0.85，獸骨 ×0.7", "after": ""},
	"普通": {"hp": 1.0, "count": 1.0, "bones": 1.0, "note": "原本的難度", "after": ""},
	"困難": {"hp": 1.3, "count": 1.2, "bones": 1.5, "note": "怪血量 ×1.3、數量 ×1.2，獸骨 ×1.5", "after": "任一"},  # ×1.5／×1.3 時沒強化的機器人第 2 天就輸
	"惡夢": {"hp": 1.7, "count": 1.4, "bones": 2.0, "note": "怪血量 ×1.7、數量 ×1.4，獸骨 ×2", "after": "困難"},
	"煉獄": {"hp": 2.2, "count": 1.6, "bones": 2.6, "note": "怪血量 ×2.2、數量 ×1.6，獸骨 ×2.6", "after": "惡夢"},
}
const BONES_PER_DAY := 10  # 每撐過一天
const BONES_PER_KILLS := 80  # 每殺幾隻怪給 1 (原本 5; 一局殺 500 隻以上, 獸骨太多)
const BONES_WIN := 30  # 過關額外

const CRYSTAL_HP := 30.0
const CRYSTAL_VALUE := 4  # 打碎掉幾顆養分
const CRYSTAL_XP := 1  # 打碎掉幾顆經驗
const BEAST_PULL := 330.0  # 英雄在巨獸身邊時, 離巨獸這麼近的經驗寶石會飛向英雄 (夜晚不用等到天亮才一次升很多級)
const DAWN_VACUUM := 3.0  # 天亮時地上的經驗寶石飛向英雄的秒數
const ENEMY_CAP := 300

# 地上道具 (docs/設計/數值與循環.md §4 F3): 打碎晶簇或殺怪有機率掉, 走過去就用掉
const PICKUP_WEIGHTS := {"烤肉": 4, "磁石": 3, "震波": 2, "沙漏": 2}  # 種類 -> 掉出來的權重
const PICKUP_FROM_CRYSTAL := 0.10
const PICKUP_FROM_KILL := 0.01
const PICKUP_CAP := 6  # 地上最多幾個
const PICKUP_REACH := 26.0  # 英雄多近算撿到
const PICKUP_LIFE := 30.0  # 掉在地上幾秒後消失 (不能留到最後一晚才用)
const PICKUP_BLINK := 6.0  # 剩幾秒開始閃
const PICKUP_HEAL := 30.0  # 烤肉回多少血
const SHOCK_REACH := 450.0  # 震波的範圍
const SHOCK_POWER := 9999.0
const SHOCK_ELITE := 150.0  # 精英和頭目只扣這麼多
const FREEZE_REACH := 600.0  # 沙漏的範圍
const FREEZE_TIME := 6.0

# 猛獁最後一吼 (D-054 提議中): 戰車血量第一次低於 ROAR_AT 時, 猛獁大吼清掉戰車周圍的怪, 一局一次 (全隊共用)。
# 一下就從上面打到 0 來不及吼, 照樣算輸 (不是免死)。數字現在和道具「震波」一樣, 分開寫: 之後調道具這裡不會跟著變
const ROAR_AT := 0.25  # 戰車血量低於上限的幾成
const ROAR_REACH := 450.0  # 離戰車多遠以內
const ROAR_ELITE := 150.0  # 精英和頭目只扣這麼多

# 夜晚的怪不會斷、事件、白天怪群 (§4 F4)
const NIGHT_MIN_BASE := 2  # 夜晚場上的怪下限 = NIGHT_MIN_BASE + NIGHT_MIN_GROWTH × 第幾天
const NIGHT_MIN_GROWTH := 10
const NIGHT_FILL_EVERY := 0.5  # 低於下限時每幾秒補一隻
const RING_BASE := 4  # 「包圍」的爬行者數量 = RING_BASE + RING_GROWTH × 第幾天
const RING_GROWTH := 8
const RING_REACH := 720.0  # 包圍圈的半徑
const CHARGE_FROM_DAY := 3  # 「衝鋒隊」第幾天起出現
const CHARGE_BASE := 6  # 衝鋒隊的衝鋒者數量 = CHARGE_BASE + CHARGE_GROWTH × 第幾天
const CHARGE_GROWTH := 3
# D-056 提議中: 今晚自己加碼 (logic/bet.gd)
const BET_MAX := 3  # 最多幾級
const BET_TIME := 3.0  # 全隊在圈裡站幾秒加一級
const BET_REACH := 80.0  # 圈的半徑: 四個人站得下
const BET_AT := Vector2(-120, 66)  # 圖騰離車尾 (WAGON_BODY 的左邊) 多遠: 圈不碰到車身, 上下剛好閃過湖和火裂縫
const BET_RING := 0.5  # 每級讓今晚「包圍」的怪多這個比例
# D-061 提議中: 提早開打 (logic/early.gd)。圈和加碼的一樣大 (BET_REACH)
const EARLY_TIME := 3.0  # 全隊在圈裡站幾秒就入夜
const EARLY_FOOD := 2  # 備戰剩下的每一秒換幾個養分
const EARLY_AT := Vector2(705, 66)  # 圈在巨獸前面的路上 (相對巨獸位置), 不碰到拉車的巨獸
const ALERT_TIME := 3.0  # 事件提示顯示幾秒
const DAY_PACK_BASE := 2  # 白天一群怪的數量 = DAY_PACK_BASE + 第幾天
const DAY_PACK_SPREAD := 40.0  # 一群怪散開的半徑

# ---- 救 NPC (D-018 提議中) ----
# 三位 NPC 各用一種救法; 救回來住進收容所, 各開放一項用獸骨買的永久強化 (perk)
const NPCS := {
	"獵戶": {"how": "住在野外的破屋：自己去找，在屋前待 3 秒帶出來，再帶回戰車前的馬車", "perk": "陷阱", "perk_note": "開局戰車上就有一座箭塔", "cost": 60},
	"藥師": {"how": "被擄人怪抓走：第 2 天出現，打倒牠就救回來", "perk": "藥草", "perk_note": "英雄每秒回 0.5 點血", "cost": 50},
	"老兵": {"how": "關在野外的牢籠：有怪看守，在牢籠旁待 3 秒打開，再帶回戰車前的馬車", "perk": "操練", "perk_note": "武器欄 +1（最多帶 5 把）", "cost": 120},
}
# D-029 提議中: 野外的破屋 (遊民; 第一次是獵戶) 和牢籠 (士兵; 第一次是老兵), 不在畫面和小地圖上標位置
const SITE_FIRST := 1000.0  # 第一處在巨獸前方多遠
const SITE_GAP := 1500.0  # 巨獸每走這麼遠, 前方多一處 (SITE_KINDS 輪流)
const SITE_KINDS := ["破屋", "牢籠", "神龕", "破石像"]
const SITE_AHEAD := 1600.0  # 巨獸前方這麼遠以內的先生出來
const SITE_SIDE := Vector2(620, 900)  # 離巨獸走的路上下多遠 (比晶簇遠, 要特地走過去)
# D-058 提議中: 路邊的神龕和破石像, 和破屋、牢籠輪流出現 (總數不變), 一樣不標位置
const ODD_SIDE := 700.0  # 神龕、破石像離路至少多遠: 比可以砍的樹、泥沼、火裂縫都遠, 圈不會壓到
const SHRINE_REACH := 60.0  # 圈的半徑
const SHRINE_TIME := 3.0  # 站滿幾秒才給 (走開歸零)
const SHRINE_BOONS := {  # 這一局有效, 全隊都拿到; 大約是升級卡一級的三分之一
	"傷害": {"note": "全隊傷害 +5%", "step": 0.05},
	"速度": {"note": "全隊移動速度 +4%", "step": 0.04},
	"回血": {"note": "全隊每秒回 0.3 點血", "step": 0.3},
	"磁力": {"note": "全隊撿東西範圍 +15", "step": 15.0},
	"戰車": {"note": "戰車血量上限 +30，再修 60", "step": 30.0, "repair": 60.0},
}
const STATUE_REACH := 40.0  # 碰到破石像的距離
const STATUE_BASE := 3  # 醒來的怪 = 1 隻精英重甲 + STATUE_BASE + 第幾天
const STATUE_RING := 180.0  # 怪圍在石像外面多遠
const HOUSE_WOOD := 2  # 搜破屋順便撿到的木頭
const GUARD_WAKE := 380.0  # 玩家走到牢籠這麼近, 看守的怪出現
const GUARD_BASE := 3  # 看守的怪 = GUARD_BASE + 第幾天
const SOLDIER_TOWER := 0.1  # 每位坐在馬車上的士兵讓塔的傷害 +10% (這局)
const BOARD_REACH := 80.0  # 救出來的人離馬車 (或戰車) 多近就坐上去
const FREE_TIME := 3.0  # 站在被困的人旁邊幾秒才救得出來
const FREE_REACH := 60.0
const FOLLOW_SPEED := 200.0  # 救出來的人跟著英雄走的速度
const CAPTOR := "擄人怪"
const CAPTOR_DAY := 2
const CAPTOR_AHEAD := Vector2(800, 300)
const PERK_REGEN := 0.5
# D-020 提議中: 救回的一般國民在收容所派工
const JOBS := {
	"農夫": "每位讓每局獸骨 +10%",
	"礦工": "每位讓開局戰車上多 8 養分",
	"工匠": "每位讓酒館強化、鐵匠鋪解鎖便宜 6%",
	"伐木工": "每局結束多帶回木頭（要先蓋伐木場，等級越高越多）",  # D-025 提議中
	"採石工": "每局結束多帶回石頭（要先蓋採石場，等級越高越多）",
}
const JOB_MAX := 5  # 每種工作最多幾位 (農夫最多 +50%、工匠最多 -30%)
const CRAFT_DISCOUNT := 0.06
const FARM_BONUS := 0.1
const MINE_STORED := 8

# D-025 提議中 (範本): 局內採木頭、石頭, 帶回可以走動的王城蓋建築
const PARTY_CRYSTALS := 0.5  # D-039 提議中: 每多一人, 路邊的晶簇 (和跟著長的樹、石頭) 多 50%。怪的血量是每多一人 +25% (sim.gd PARTY_HP)
const BESIDE := ["樹", "石", "樹", ""]  # 每長過一個晶簇, 旁邊輪流多長一棵樹、一塊石頭或不長 (照長過的數量決定, 不多抽亂數, 原本的晶簇和平衡不變)
const TREE_WOOD := 1  # 砍倒一棵樹得幾個木頭 (凱昀 12/15: 森林的樹都能砍以後 3 個太多, 砍 20 棵馬車就滿)
const ROCK_STONE := 2  # 敲碎一塊石頭得幾個石頭
const TOWN_W := 2830.0  # 王城寬度 (像素, 比畫面寬, 要走動)
# 王城用木頭、石頭蓋的建築: 位置, 每一級的價格 [木頭, 石頭], 效果說明。沒蓋 = 0 級, 是一塊空地
const TOWN_BUILDS := {
	"伐木場": {"x": 1550.0, "cost": [[10, 0], [25, 10], [50, 25]], "note": "伐木工每局帶回的木頭 +2／級"},
	"採石場": {"x": 1880.0, "cost": [[15, 5], [30, 15], [60, 30]], "note": "採石工每局帶回的石頭 +2／級"},
	"戰車工坊": {"x": 2230.0, "cost": [[30, 20], [60, 45], [100, 80], [160, 130]], "note": "戰車升一級（最高 Lv5）：戰車血量 +10%、受到的傷害 -5%、馬車多裝 30 木頭和石頭；多一個塔位"},
	"城牆": {"x": 2580.0, "cost": [[20, 20], [40, 40], [80, 80]], "note": "出征時戰車血量 +10%／級"},
}
# 王城一覽（D-045）：640×400 原生像素座標，pos 為建築底部中心。
# nav 是巡覽順序；levels 包含 Lv0，收容所的兩張是開放／未開放狀態。
const TOWN_HUB_LAYOUT := [
	{"id": "城堡", "pos": Vector2(519, 132), "size": Vector2(156, 90), "prefix": "hub_castle", "levels": 1, "page": "throne", "nav": 8},
	{"id": "城牆", "pos": Vector2(105, 286), "size": Vector2(210, 111), "prefix": "hub_wall_lv", "levels": 4, "page": "", "nav": 3},
	{"id": "收容所", "pos": Vector2(251, 231), "size": Vector2(120, 75), "prefix": "hub_shelter", "levels": 2, "page": "shelter", "nav": 2},
	{"id": "伐木場", "pos": Vector2(518, 249), "size": Vector2(208, 73), "prefix": "hub_lumberyard_lv", "levels": 4, "page": "", "nav": 5},
	{"id": "城門", "pos": Vector2(81, 300), "size": Vector2(124, 143), "prefix": "hub_gate", "levels": 1, "page": "gate", "nav": 4},
	{"id": "酒館", "pos": Vector2(187, 298), "size": Vector2(122, 79), "prefix": "hub_tavern", "levels": 1, "page": "shop", "nav": 1},
	{"id": "戰車工坊", "pos": Vector2(396, 340), "size": Vector2(128, 104), "prefix": "hub_workshop_lv", "levels": 5, "page": "", "nav": 7},
	{"id": "鐵匠鋪", "pos": Vector2(246, 374), "size": Vector2(162, 102), "prefix": "hub_smith", "levels": 1, "page": "smith", "nav": 0},
	{"id": "採石場", "pos": Vector2(543, 374), "size": Vector2(180, 104), "prefix": "hub_quarry_lv", "levels": 4, "page": "", "nav": 6},
]

# D-076 提議中: 王城一開始是破的, 救回幾位國民之後修好哪一棟 (只換畫面, 不影響功能)。cottage0～3 是村屋, market 是攤子和水井
const TOWN_REPAIRS := {"鐵匠鋪": 1, "cottage0": 2, "酒館": 3, "cottage1": 4, "market": 5, "cottage2": 6, "收容所": 7, "cottage3": 8, "flowers": 9, "bunting": 10}

# 戰車等級 (提議中, Issue #133): 戰車工坊每一級 = 戰車升一級, Lv1 是沒蓋工坊時的樣子
const WAGON_HP := 0.1  # 每級巨獸血量 +10%
const WAGON_ARMOR := 0.05  # 每級巨獸受到的傷害 -5%
const CARGO_CAP := 60  # 馬車能裝的木頭、石頭各幾個 (戰車 Lv1); 裝滿就撿不進來 (D-034 提議中)
const CARGO_CAP_STEP := 30  # 戰車每升一級多裝幾個
# 局內工事 (D-028／D-033 提議中): 站在馬車上的木頭石頭堆旁, 用蓋塔的前三個鍵花這局採到的木頭、石頭強化戰車; 用掉的不帶回王城
const WORKS := {
	"修車": {"cost": [6, 0], "note": "戰車修回 20% 血量"},
	"護欄": {"cost": [8, 8], "note": "戰車血量上限 +10%（這局最多 3 次）"},
	"加塔位": {"cost": [12, 15], "note": "多一個塔位（這局，最多到這一級戰車的上限）"},
}
const WORK_KEYS := {"箭塔": "修車", "砲塔": "護欄", "冰霜塔": "加塔位"}  # 按蓋哪種塔的鍵 = 做哪一項工事
const WORKBENCH := Vector2(292, 40)  # 工事的位置 (相對巨獸): 馬車後段的木頭石頭堆
const WORK_REACH := 50.0
const REPAIR := 0.2
const RAIL_HP := 0.1
const RAIL_MAX := 3
# D-060 提議中: 車廂件三選一 (logic/parts.gd)。cost: [木頭, 石頭]; icon: 用哪個現有的圖示 (view/ui.gd)
const PARTS := {
	"磁鐵貨箱": {"cost": [8, 2], "icon": "磁力", "note": "戰車附近的經驗和養分會自己飛上車"},
	"寒霧箱": {"cost": [6, 6], "icon": "寒霜", "note": "靠近戰車的怪變慢 30%"},
	"尖刺護板": {"cost": [10, 2], "icon": "利爪", "note": "貼著戰車的怪一直被刺傷，越後面越痛"},
	"瞭望台": {"cost": [12, 0], "icon": "築塔", "note": "塔的射程 +25%"},
	"藥草箱": {"cost": [8, 0], "icon": "回復", "note": "待在戰車旁邊，每秒多回 2 點血"},
	"鐵皮外殼": {"cost": [4, 8], "icon": "厚甲", "note": "戰車受到的傷害 -15%"},
}
const PART_TICK := 0.5  # 寒霧、尖刺每幾秒算一次
const PART_MAGNET := 500.0  # 離戰車多近的經驗、養分會飛上車
const PART_MIST := 0.7  # 怪的速度倍率
const PART_MIST_REACH := 100.0  # 離車身多近會變慢
const PART_SPIKE := 5.0  # 每次刺多痛, 再乘第幾天
const PART_SIGHT := 1.25  # 塔的射程倍率
const PART_HEAL := 2.0  # 每秒多回幾點血
const PART_PLATE := 0.15  # 戰車受到的傷害減幾成
const WORKER_YIELD := 2  # 每位伐木工、採石工每局, 建築每一級產幾個
const WALL_HP := 0.1

# 王國平原的河和湖 (logic/terrain.gd 算位置, view/ground.gd 畫): 凱昀 12/15 可以砍的樹、敲的石頭不能長在水上
const WATER_MAP := "王國平原"
const RIVER_EVERY := 4096.0
const RIVER_AT := 1800.0  # 第一條河在 x 多少 (開局不要正好在河上)
const RIVER_HALF := 300.0  # 河的圖一半寬 (assets/field/plains_river_*.png 600 寬)
const RIVER_ROAD := Vector2(210, 260)  # 路附近 (上下 y 以內) 的水彎得沒那麼開, 只算到這麼寬: 不然車邊的乾地也算水, 跳不下車
const LAKE_GAP := 1100.0
const LAKE_CHANCE := 28  # 凱昀 12/26: 小水池不要太多, 少一點、大一點 (原本 55)
const LAKE_ROAD := 90.0  # 湖邊離路中間至少這麼遠
const LAKE_SIZES := [Vector2(300, 192), Vector2(360, 232), Vector2(420, 252), Vector2(500, 300), Vector2(560, 332)]  # assets/field/plains_lake_0～4.png 的大小
const ROAD_MID := 76.0  # 路中間在巨獸中心下面多遠 (view/ground.gd PATH_Y + 路寬一半)
