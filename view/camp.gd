extends RefCounted
# D-069 提議中: 遠征路線選下一站前先扎營。畫面暗一下, 大家圍著戰車旁的營火坐下 → 右邊攤開路線圖 → 選好, 地圖從選的那一站燒掉, 火熄了冒煙, 暗下去, 出發。
# 遊戲這時本來就停著等選路, 只多了前後幾秒的畫面; 按任何鍵可以跳過。畫面本身在 view/camp_scene.gd (D-083 提議中)

const D := preload("res://data.gd")
const Game := preload("res://game.gd")
const Alive := preload("res://view/alive.gd")
const Cinema := preload("res://view/cinema.gd")

const FADE := 0.5  # 暗下去、亮起來各幾秒
const LOOK := 1.6  # 坐下後看幾秒才攤開路線圖
const LINGER := 0.8  # 選好以後火再燒幾秒: 地圖在火光裡燒掉
const PACK := LINGER + 1.1  # 選好到開始暗下去
const DARK := 0.62  # 扎營時多暗 (0 白天 ～ 1 半夜)
const ZOOM := 2.0
const FIRE_AT := Vector2(0.23, 0.6)  # 營火在螢幕的哪裡 (比例)
const PLACES: Array[Vector2] = [Vector2(-70, -12), Vector2(70, -12), Vector2(-100, -8), Vector2(100, -8)]  # 1P～4P 坐在哪裡 (相對營火)

static var stage := ""  # "" 沒有、"in" 正在坐下、"rest" 路線圖開著、"out" 收營
static var since := 0.0
static var sat := false  # 人已經在營火旁邊了 (從全黑亮起來那一刻算起)
static var fire := Vector2.ZERO
static var choice := 0


static func seated() -> bool:
	return sat and stage != ""


static func clock() -> float:
	return Time.get_ticks_msec() / 1000.0


# 在等選路、沒有別的畫面開著時, 每幀叫一次
static func tick(g: Game) -> void:
	var t := clock() - since
	match stage:
		"", "rest":  # "rest": 路線圖被別的事關掉了, 重來一次
			stage = "in"
			since = clock()
			sat = false
			Cinema.was_night = false  # 這次天亮不跳「天亮了」, 扎營的字卡會寫
		"in":
			if not sat and t >= FADE:
				sat = true
				fire = g.sim.hero
				if Alive.camp_at != Vector2.INF:  # 戰車旁邊沒有空地: 人留在原地, 畫面一樣是營地
					fire = Alive.camp_at
					var spots: Array[Vector2] = []
					for p in PLACES:
						spots.append(fire + p)
					g.sim.gather_at(spots)
				g.face_left = false
				for i in g.mate_face.size():
					g.mate_face[i] = i % 2 == 0
				Cinema.show("camp", clock(), g.sim.day - 1)
			elif t >= FADE * 2.0 + LOOK:
				stage = "rest"
				show(g)
		"out":
			if t >= PACK + FADE:
				stage = ""
				sat = false
				Alive.camp_at = Vector2.INF  # 新的地方重新找空地
				g.set_out(choice)


static func show(g: Game) -> void:
	g.main_menu.visible = true
	g.main_menu.show_route()


static func leave(g: Game, i: int) -> void:
	if not seated():
		g.set_out(i)
		return
	g.camp_scene.burn_map(i)
	stage = "out"
	since = clock()
	choice = i


static func skip() -> void:
	since = -100.0


# 鏡頭看哪裡
static func eye(g: Game) -> Vector2:
	return fire + g.get_viewport_rect().size * (Vector2(0.5, 0.5) - FIRE_AT) / ZOOM


static func black() -> float:
	var t := clock() - since
	match stage:
		"in":
			return clampf(t / FADE, 0.0, 1.0) if not sat else clampf(2.0 - t / FADE, 0.0, 1.0)
		"out":
			return clampf((t - PACK) / FADE, 0.0, 1.0)
	return 0.0


# 火熄了冒的煙: 幾塊灰色方塊往上飄、變淡
static func smoke(g: Game) -> void:
	var t := clock() - since
	for i in 9:
		var age := t - i * 0.11
		if age <= 0.0 or age > 1.3:
			continue
		var at := fire + Vector2(sin(i * 2.4 + age * 2.0) * (4.0 + age * 9.0), -16.0 - age * 46.0)
		var half := 2.0 + floorf(age * 4.0) * 2.0
		g.draw_rect(Rect2((at / 2.0).round() * 2.0 - Vector2(half, half), Vector2(half, half) * 2.0), Color(0.62, 0.6, 0.64, 0.5 * (1.0 - age / 1.3)))
