# 王城的時間 (提議中): 幾點、第幾天、什麼季節。只給王城的畫面和居民用, 不影響數值。只算數字, 不碰節點。
# 存檔記一個數字 clock = 從第 1 天半夜起過了幾天 (0.5 = 第 1 天中午)

const Trig := preload("res://logic/trig.gd")
const DAY_SECONDS := 480.0  # 待在王城時, 現實幾秒過一天
const START := 16.6 / 24.0  # 新遊戲、出征回來都是傍晚
const SEASON_DAYS := 10
const SEASONS := ["春", "夏", "秋", "冬"]
const CLOCK_MAX := 100000.0
const LIGHT := [  # 幾點是什麼天色; 中間慢慢換 (換一次現實一分多鐘)
	[0.0, "night"], [3.6, "night"], [6.4, "dawn"], [6.9, "dawn"], [10.4, "day"], [13.6, "day"], [17.0, "dusk"], [17.8, "dusk"], [21.4, "night"], [24.0, "night"],
]
const WEATHERS := {  # 每種天氣: [雲多厚, 雨多大, 雪多大, 霧多濃] (0～1)
	"晴": [0.0, 0.0, 0.0, 0.0], "多雲": [0.6, 0.0, 0.0, 0.0], "雨": [1.0, 1.0, 0.0, 0.18], "雪": [0.85, 0.0, 1.0, 0.12], "霧": [0.4, 0.0, 0.0, 1.0],
}
const SKIES := [  # 春夏秋冬各抽哪些天氣 (寫越多次越常見); 冬天才下雪, 而且不下雨
	["晴", "晴", "晴", "多雲", "多雲", "雨", "雨", "霧"], ["晴", "晴", "晴", "晴", "晴", "多雲", "多雲", "雨"], ["晴", "晴", "晴", "多雲", "多雲", "雨", "霧", "霧"], ["晴", "晴", "晴", "多雲", "雪", "雪", "雪", "霧"],
]
const WEATHER_TURN := 0.16  # 換天氣前後各花半天的多少慢慢換 (現實前後各約 40 秒)


static func hour(clock: float) -> float:
	return fposmod(clock, 1.0) * 24.0


static func day(clock: float) -> int:
	return floori(clock) + 1


static func season(clock: float) -> int:
	return floori(clock) / SEASON_DAYS % SEASONS.size()


# 換季不是半夜突然換: 每季最後一天草木一塊一塊變成下一季。回傳 [這一季, 下一季, 換了多少 0～1]
static func seasons(clock: float) -> Array:
	var now := season(clock)
	var last := floori(clock) % SEASON_DAYS == SEASON_DAYS - 1
	return [now, (now + 1) % SEASONS.size(), smoothstep(0.1, 1.0, fposmod(clock, 1.0)) if last else 0.0]


# 出城時野外穿哪一季: 換季那天草木換了一半以上就算下一季, 和王城看到的一樣
static func worn(clock: float) -> int:
	var s := seasons(clock)
	return s[1] if s[2] >= 0.5 else s[0]


# 現在是什麼天氣: 晴、多雲、雨、雪、霧。照日期算, 同一個 clock 永遠一樣; 戰場也用這個 (出征時傳 progress.clock)
static func weather(clock: float) -> String:
	return _half_day(floori(clock * 2.0))


# 半天換一次天氣 (半夜和中午)。n: 從第 1 天半夜起第幾個半天
static func _half_day(n: int) -> String:
	if n < 2:  # 第一次進王城是晴天
		return "晴"
	var roll := n * 2654435761 & 0x7fffffff  # 整數打散, 每台電腦算出來都一樣
	roll = (roll ^ roll >> 15) * 1103515245 & 0x7fffffff
	var bag: Array = SKIES[season(n / 2.0)]
	return bag[(roll ^ roll >> 13) % bag.size()]


# 畫面用的天氣: [雲多厚, 雨多大, 雪多大, 霧多濃], 換天氣時慢慢換過去
static func sky(clock: float) -> Array:
	var edge := roundi(clock * 2.0)  # 最近的換天氣時刻
	var before: Array = WEATHERS[_half_day(edge - 1)]
	var after: Array = WEATHERS[_half_day(edge)]
	var turn := smoothstep(-WEATHER_TURN, WEATHER_TURN, clock * 2.0 - edge)
	return range(4).map(func(i: int) -> float: return lerpf(before[i], after[i], turn))


# 出征回來: 過了 days 天 (至少一天), 回到城裡是傍晚
static func returned(clock: float, days: int) -> float:
	return floorf(clock) + maxi(days, 1) + START


# 現在的天色: [從哪個, 換到哪個, 換了多少 0～1]
static func light(clock: float) -> Array:
	var h := hour(clock)
	for i in LIGHT.size() - 1:
		if h < LIGHT[i + 1][0]:
			return [LIGHT[i][1], LIGHT[i + 1][1], smoothstep(LIGHT[i][0], LIGHT[i + 1][0], h)]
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


# 月相 (view/town.gd 的 hub_moon_0～4: 眉月、上弦、滿月、下弦、殘月): 八天一輪, 中午換 (月亮在地底下); 第一晚是滿月
static func phase(clock: float) -> int:
	return [2, 3, 3, 4, 0, 1, 1, 2][posmod(floori(clock - 0.5), 8)]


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
