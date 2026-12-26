extends RefCounted
# 天黑、天亮、頭目出現的那一刻: 畫面上下滑進黑邊, 中間一張大字卡; 頭目出現時鏡頭拉遠, 把英雄和頭目一起框進來。
# 只有畫面, 不暫停遊戲、不改玩法 (sim 照常在跑, 所以字卡沒有底板、放在英雄下方, 不擋戰鬥)。

const BANNER := preload("res://assets/ui/ui_banner.png")
const D := preload("res://data.gd")
const UI := preload("res://view/ui.gd")

const DUSK_LEN := 3.0  # 字卡顯示幾秒
const DAWN_LEN := 2.4
const BOSS_LEN := 3.6
const ARRIVE_BLACK := 0.8  # 到了新的一站, 從全黑慢慢亮起來幾秒
const FADE_IN := 0.35
const FADE_OUT := 0.7
const BARS := 54.0  # 上下黑邊多高
const BOSS_LOOK := 2.6  # 頭目出現後鏡頭拉遠幾秒

static var was_night := false
static var had_boss := false
static var kind := ""  # 現在的字卡: "dusk"、"dawn"、"boss"、"arrive" (遠征路線到了新的一站)、"" 沒有
static var since := 0.0  # 字卡出現的時間 (秒)
static var day := 0  # 字卡是哪一天的
static var endless := false  # 無盡模式 (提議中): 沒有最後一晚、不寫還剩幾晚
static var boss_name := ""
static var place := {}  # 到了路線上的哪個節點


static func reset() -> void:
	was_night = false
	had_boss = false
	kind = ""


# 每幀看一次天色和頭目有沒有變。g: game.gd
static func watch(g: Node, now: float) -> void:
	var sim = g.sim
	endless = sim.endless
	if not g.started or sim.paused() and sim.state != "play":
		reset()
		return
	var boss = sim.boss()
	if sim.night and not was_night:
		show("dusk", now, sim.day)
	elif not sim.night and was_night:
		show("dawn", now, sim.day if sim.state == "won" else sim.day - 1)
	if boss != null and not had_boss:
		boss_name = boss.kind
		show("boss", now, sim.day)
	was_night = sim.night
	had_boss = boss != null


static func show(what: String, now: float, which: int) -> void:
	kind = what
	since = now
	day = which


# 選好下一站: 景色整個換掉, 先黑一下再亮起來, 字卡寫到了哪裡
static func arrive(node: Dictionary, now: float, which: int) -> void:
	place = node
	was_night = false  # 這次天亮不用再跳「天亮了」
	show("arrive", now, which)


static func length() -> float:
	return BOSS_LEN if kind == "boss" else DUSK_LEN if kind == "dusk" else DAWN_LEN


# 0 ～ 1 ～ 0: 淡入、停著、淡出
static func strength(now: float) -> float:
	if kind == "":
		return 0.0
	var t := now - since
	if t >= length():
		kind = ""
		return 0.0
	return clampf(minf(t / FADE_IN, (length() - t) / FADE_OUT), 0.0, 1.0)


# 頭目剛出現的這幾秒, 鏡頭要多看的位置; 沒有就回傳 null (view/cam.gd)
static func look_at(g: Node, now: float):
	if kind != "boss" or now - since > BOSS_LOOK:
		return null
	var boss = g.sim.boss()
	return boss.pos if boss != null else null


static func draw(c: Control, now: float) -> void:
	if kind == "arrive":
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(0, 0, 0, clampf(1.0 - (now - since) / ARRIVE_BLACK, 0.0, 1.0)))
	var k := strength(now)
	if k <= 0.0:
		return
	var size := c.size
	var ease := k * k * (3.0 - 2.0 * k)
	if kind in ["dusk", "boss"]:  # 上下黑邊
		var h := BARS * ease
		c.draw_rect(Rect2(0, 0, size.x, h), Color(0, 0, 0, 0.85))
		c.draw_rect(Rect2(0, size.y - h, size.x, h), Color(0, 0, 0, 0.85))
	if kind == "boss":  # 四周泛紅
		for i in 6:
			c.draw_rect(Rect2(Vector2.ONE * i * 14.0, size - Vector2.ONE * i * 28.0), Color(0.6, 0.0, 0.05, 0.12 * ease * (1.0 - i / 6.0)), false, 14.0)
	var y := size.y * 0.66  # 英雄在畫面正中、戰車在上面, 字卡放下面才不擋
	var title := ""
	var sub := ""
	var color := UI.INK
	match kind:
		"dusk":
			title = "第 %d 晚" % day
			color = Color("b9a8ff")
			sub = "無盡模式：撐越久越好" if endless and day > D.NIGHTS_TO_WIN else "最後一晚" if day >= D.NIGHTS_TO_WIN and not endless else "黑潮湧上來了，守住戰車"
		"dawn":
			title = "天亮了"
			color = Color("ffd479")
			var left := D.NIGHTS_TO_WIN - day
			sub = "黑潮退了，這一局守住了" if left <= 0 and not endless else "撐過第 %d 晚" % day if left <= 0 else "撐過第 %d 晚，還剩 %d 晚" % [day, left]
		"camp":
			title = "紮營休息"
			color = Color("ffd479")
			sub = "撐過第 %d 晚，還剩 %d 晚" % [day, D.NIGHTS_TO_WIN - day]
		"arrive":
			title = "最後一站" if place.kind == D.ROUTE_BOSS else place.kind
			color = Color("ffd479")
			sub = "第 %d 天・%s" % [day, place.map]
		"boss":
			title = boss_name
			color = Color("ff6a5a")
			sub = "打倒牠，天才會亮"
	var slide := (1.0 - ease) * 18.0  # 字從上面輕輕落下來
	var plate := Rect2(0, y - 46 - slide, size.x, 120)
	if kind == "dusk":  # 入夜: 紫色布條 (Codex 的圖, 放大 2 倍), 標題寫在上面
		c.draw_texture(BANNER, Vector2((size.x - BANNER.get_width()) / 2.0, y + 9 - slide - BANNER.get_height() / 2.0).round(), Color(1, 1, 1, ease))
	else:
		c.draw_rect(Rect2(size.x * 0.3, plate.position.y, size.x * 0.4, 2), Color(color, 0.7 * ease))
		c.draw_rect(Rect2(size.x * 0.3, plate.end.y - 2, size.x * 0.4, 2), Color(color, 0.7 * ease))
	if kind == "boss":
		UI.outlined(c, Vector2(0, y - 22 - slide), "頭目出現", UI.TEXT, Color(1.0, 0.75, 0.7, ease), HORIZONTAL_ALIGNMENT_CENTER, size.x)
	UI.outlined(c, Vector2(0, y + 24 - slide), title, UI.HUGE, Color(color, ease), HORIZONTAL_ALIGNMENT_CENTER, size.x)
	UI.outlined(c, Vector2(0, y + (68 if kind == "dusk" else 58) - slide), sub, UI.TEXT, Color(UI.INK, ease), HORIZONTAL_ALIGNMENT_CENTER, size.x)
