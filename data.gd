extends RefCounted
# 原型用的數值。都是起始值，之後依試玩調整。

const DAY_LEN := 60.0
const NIGHT_LEN := 45.0
const NIGHTS_TO_WIN := 5

const BEAST_HP := 600.0
const BEAST_PACE := 30.0  # 白天每秒前進的距離
const BEAST_REACH := 170.0  # 英雄離巨獸多近會自動卸下資源
# 巨獸背上的固定塔位 (相對巨獸中心)
const SLOTS: Array[Vector2] = [Vector2(-96, -34), Vector2(-32, -46), Vector2(32, -46), Vector2(96, -34), Vector2(-60, 18), Vector2(60, 18)]
const SLOT_REACH := 34.0

const HERO_HP := 100.0
const HERO_SPEED := 210.0
const HERO_DOWN := 6.0
const MAGNET := 70.0

const TOWERS := {
	"箭塔": {"cost": 10, "reach": 230.0, "power": 8.0, "cd": 0.55, "splash": 0.0},
	"砲塔": {"cost": 18, "reach": 190.0, "power": 20.0, "cd": 1.6, "splash": 90.0},
}
const SPLASH_PER_LV := 0.2  # 砲塔每升一級, 爆炸範圍 +20%
const TOWER_MAX_LV := 3

const ENEMIES := {
	"爬行者": {"hp": 12.0, "speed": 72.0, "hit": 10.0, "xp": 1, "size": 12.0, "chase": true},
	"重甲": {"hp": 70.0, "speed": 40.0, "hit": 22.0, "xp": 4, "size": 20.0, "chase": true},
	"衝鋒者": {"hp": 20.0, "speed": 115.0, "hit": 14.0, "xp": 2, "size": 13.0, "chase": false},
	"吐酸者": {"hp": 18.0, "speed": 52.0, "hit": 8.0, "xp": 2, "size": 13.0, "chase": true},
}
const CHASE_RANGE := 170.0  # 會追英雄的怪, 英雄在這距離內就改追英雄
const DAY_AGGRO := 220.0  # 白天的怪在路上等, 英雄或巨獸進到這距離內才醒來攻擊
const DAY_SPAWN_AHEAD := Vector2(700, 900)  # 白天的怪生在巨獸前方多遠 (最近, 最遠)
const DAY_SPAWN_WIDTH := 350.0  # 白天的怪離巨獸行進路線上下多遠
const SPIT_RANGE := 190.0
const SPIT_EVERY := 2.4

const WEAPONS := {
	"飛刀": "射最近的怪",
	"旋斧": "繞身邊轉的斧頭",
	"落雷": "劈隨機的怪",
	"火環": "向外爆開並擊退",
}
const PASSIVES := {"力量": "傷害 +15%", "腳程": "移動速度 +12%", "磁力": "撿東西的範圍 +40"}
const WEAPON_MAX_LV := 5
const WEAPON_SLOTS := 4

const CRYSTAL_HP := 30.0
const CRYSTAL_VALUE := 4  # 打碎掉幾顆養分
const ENEMY_CAP := 300
