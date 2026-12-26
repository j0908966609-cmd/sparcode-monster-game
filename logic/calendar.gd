# 王城的時間 (提議中): 幾點、第幾天、什麼季節。只給王城的畫面和居民用, 不影響數值。只算數字, 不碰節點。
# 存檔記一個數字 clock = 從第 1 天半夜起過了幾天 (0.5 = 第 1 天中午)

const Trig := preload("res://logic/trig.gd")
const DAY_SECONDS := 300.0  # 待在王城時, 現實幾秒過一天
const START := 16.6 / 24.0  # 新遊戲、出征回來都是傍晚
const SEASON_DAYS := 10
const SEASONS := ["春", "夏", "秋", "冬"]
const CLOCK_MAX := 100000.0
const LIGHT := [  # 幾點是什麼天色; 中間慢慢換
	[0.0, "night"], [4.8, "night"], [6.2, "dawn"], [7.2, "dawn"], [9.0, "day"], [15.0, "day"], [16.6, "dusk"], [18.4, "dusk"], [20.2, "night"], [24.0, "night"],
]


static func hour(clock: float) -> float:
	return fposmod(clock, 1.0) * 24.0


static func day(clock: float) -> int:
	return floori(clock) + 1


static func season(clock: float) -> int:
	return floori(clock) / SEASON_DAYS % SEASONS.size()


# 出征回來: 過了 days 天 (至少一天), 回到城裡是傍晚
static func returned(clock: float, days: int) -> float:
	return floorf(clock) + maxi(days, 1) + START


# 現在的天色: [從哪個, 換到哪個, 換了多少 0～1]
static func light(clock: float) -> Array:
	var h := hour(clock)
	for i in LIGHT.size() - 1:
		if h < LIGHT[i + 1][0]:
			return [LIGHT[i][1], LIGHT[i + 1][1], (h - LIGHT[i][0]) / (LIGHT[i + 1][0] - LIGHT[i][0])]
	return ["night", "night", 0.0]


# 現在有多黑: 0 白天 ～ 1 深夜
static func dark(clock: float) -> float:
	var now := light(clock)
	return lerpf(float(now[0] == "night"), float(now[1] == "night"), now[2])


# 太陽、月亮在天空的哪裡 (王城底圖的座標; y 大於 150 就在山後面)。都從右邊城堡後面升起、走過頭頂、落到左邊的山後
const SUNRISE := 5.4
const SUNSET := 19.0
const ARC := [Vector2(335, 160), Vector2(232, 132)]  # 弧線的圓心、往左右和往上多遠

static func sun(clock: float) -> Vector2:
	return arc((hour(clock) - SUNRISE) / (SUNSET - SUNRISE))


static func moon(clock: float) -> Vector2:
	return arc(fposmod(hour(clock) - SUNSET, 24.0) / (24.0 - SUNSET + SUNRISE))


static func arc(t: float) -> Vector2:  # t: 0 升起 ～ 1 落下; 其他時候在地底下
	if t < 0.0 or t > 1.0:
		return Vector2(ARC[0].x, 400.0)
	return ARC[0] + Trig.from_angle(-t * PI) * ARC[1]


static func part(clock: float) -> String:
	var h := hour(clock)
	return "深夜" if h < 4.8 or h >= 22.0 else "清晨" if h < 9.0 else "白天" if h < 15.6 else "傍晚" if h < 19.4 else "晚上"


# 存檔裡的數字: 舊存檔沒有、壞掉的, 從第 1 天傍晚開始
static func clean(v: Variant) -> float:
	if not (v is float or v is int) or not is_finite(v) or v < 0.0 or v > CLOCK_MAX:
		return START
	return float(v)
