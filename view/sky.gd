extends RefCounted
# 一天的天色 (D-067 提議中, 凱昀 12/26): 清晨玫瑰色、上午清亮、中午偏白、下午金黃, 接上 view/night.gd 的夕陽和黑夜; 夜裡有的晚上月光很亮、有的被雲遮住。
# 太陽、月亮照出來的影子跟著轉 (view/stage.gd)。上方的時間格畫成一小塊天空。只管畫面, 不影響玩法

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Weather := preload("res://view/weather.gd")

# 白天走到哪 (0 天亮 ～ 1 天黑), 照得到的地方染什麼, 影子裡染什麼, 光束的顏色。最後一格回到不染: 夕陽由 night.gd 的 dusk 接手
const HOURS: Array = [
	[0.0, Vector3(0.95, 0.80, 1.02), Vector3(0.60, 0.66, 1.06), Vector3(1.0, 0.56, 0.52)],
	[0.13, Vector3(1.16, 0.95, 0.84), Vector3(0.76, 0.78, 1.06), Vector3(1.0, 0.66, 0.36)],
	[0.28, Vector3(1.06, 1.04, 0.95), Vector3(0.92, 0.95, 1.03), Vector3(1.0, 0.80, 0.50)],
	[0.45, Vector3(1.10, 1.10, 1.08), Vector3(1.04, 1.04, 1.04), Vector3(1.0, 0.88, 0.64)],
	[0.62, Vector3(1.07, 1.0, 0.88), Vector3(0.96, 0.94, 0.99), Vector3(1.0, 0.76, 0.42)],
	[0.79, Vector3(1.15, 0.93, 0.70), Vector3(0.86, 0.80, 0.99), Vector3(1.0, 0.62, 0.28)],
	[1.0, Vector3(1.0, 1.0, 1.0), Vector3(1.0, 1.0, 1.0), Vector3(1.0, 0.55, 0.25)],
]
# 每一晚月光多亮: 弦月、滿月、多雲 (半夜雲散開一陣子)、滿月、紅月 (顏色見 night.gd 的 MOONS)
const MOONLIGHT: Array[float] = [0.7, 1.6, 0.2, 1.35, 1.2]
# 小天空的顏色: 走到哪, 上面, 下面
const DAY_SKY: Array = [
	[0.0, Color("3d4a7c"), Color("e39a86")], [0.12, Color("5a86b8"), Color("f0c89a")], [0.35, Color("3f7fb8"), Color("a4d2e2")],
	[0.62, Color("4a82b4"), Color("c8d8cc")], [0.82, Color("565a94"), Color("f0a05a")], [1.0, Color("20264e"), Color("8a4a5e")],
]
const NIGHT_SKY := [Color("0b1028"), Color("28345f")]
const CELL := 2.0


static func hour(s: Sim) -> float:  # 白天走到哪 0～1; 晚上是 1
	return 1.0 if s.night else 1.0 - clampf(s.clock / D.DAY_LEN, 0.0, 1.0)


# 現在的 [照得到的地方, 影子裡, 光束] 顏色
static func tone(at: float) -> Array:
	for i in range(1, HOURS.size()):
		if at <= HOURS[i][0]:
			var a: Array = HOURS[i - 1]
			var b: Array = HOURS[i]
			var t := smoothstep(a[0], b[0], at)
			return [a[1].lerp(b[1], t), a[2].lerp(b[2], t), a[3].lerp(b[3], t)]
	return HOURS[-1].slice(1)


# [月亮走到哪 0～1, 月光多亮]。天快黑時從頭開始; 剛天亮的幾秒還是昨晚的月亮 (停在盡頭), 不會跳一下
static func moon(s: Sim) -> Array:
	var early := not s.night and hour(s) < 0.5
	var part := clampf(1.0 - s.clock / D.NIGHT_LEN, 0.0, 1.0) if s.night else 1.0 if early else 0.0
	var i := maxi(s.day - (2 if early else 1), 0) % MOONLIGHT.size()
	var power := MOONLIGHT[i]
	if i == 2:
		power = lerpf(power, 1.45, smoothstep(0.35, 0.45, part) * (1.0 - smoothstep(0.75, 0.88, part)))
	return [part, power * (1.0 - 0.6 * Weather.rain)]


# 上方時間格裡的一小塊天空: 太陽 (月亮) 從左邊升起、走過中間、落到右邊
static func strip(c: CanvasItem, r: Rect2, s: Sim) -> void:
	var at := hour(s)
	var top: Color = NIGHT_SKY[0]
	var low: Color = NIGHT_SKY[1]
	if not s.night:
		for i in range(1, DAY_SKY.size()):
			if at <= DAY_SKY[i][0]:
				var t := inverse_lerp(DAY_SKY[i - 1][0], DAY_SKY[i][0], at)
				top = DAY_SKY[i - 1][1].lerp(DAY_SKY[i][1], t)
				low = DAY_SKY[i - 1][2].lerp(DAY_SKY[i][2], t)
				break
	var bands := int(r.size.y / 4.0)
	for i in bands:
		c.draw_rect(Rect2(r.position + Vector2(0, i * 4.0), Vector2(r.size.x, 4.0)), top.lerp(low, i / maxf(bands - 1.0, 1.0)))
	var light := moon(s)
	if s.night:
		for i in 14:  # 星星: 固定的位置, 不閃; 月光亮的晚上少一點
			if i % 2 == 0 or light[1] < 0.8:
				c.draw_rect(Rect2(r.position + Vector2(6 + i * 37 % int(r.size.x - 12), 2 + i * 11 % int(r.size.y - 14)).snappedf(CELL), Vector2(CELL, CELL)), Color(0.8, 0.86, 1.0, 0.75))
	var part: float = light[0] if s.night else at
	# 太陽、月亮只在「第幾天」和倒數的中間走, 不壓在字後面
	var spot := r.position + Vector2(lerpf(0.47, 0.65, part) * r.size.x, r.size.y - 12.0 - sin(part * PI) * (r.size.y - 24.0))
	disc(c, spot, 5, Color("e8eefc") if s.night else Color("ffe9a0").lerp(Color("ffb060"), absf(part * 2.0 - 1.0)))
	if s.night and light[1] < 0.8:  # 弦月、被雲遮住
		disc(c, spot + Vector2(4, -2), 4, top.lerp(low, 0.4))
	for i in int(r.size.x / 4.0):  # 地平線的山影
		var h := (2.0 + floorf(1.5 + sin(i * 0.31) * 1.4 + sin(i * 0.83 + 1.0) * 0.8)) * CELL
		c.draw_rect(Rect2(r.position.x + i * 4.0, r.end.y - h, 4.0, h), low.lerp(Color("141a26"), 0.72))


# 一格一格的圓, 半徑 n 格
static func disc(c: CanvasItem, at: Vector2, n: int, color: Color) -> void:
	var o := (at / CELL).floor()
	for y in range(-n, n + 1):
		var half := floorf(sqrt((n + 0.4) * (n + 0.4) - y * y))
		c.draw_rect(Rect2((o + Vector2(-half, y)) * CELL, Vector2(half * 2.0 + 1.0, 1.0) * CELL), color)
