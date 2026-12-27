extends Node
# 環境聲和腳步: 王城的雨、風雪、水車、市場, 王座廳, 換地圖時巨獸的腳步, 還有爬梯子、踩上甲板。
# 聲音檔是沙子軒 #433 做的。只看遊戲現在的樣子決定播什麼, 不寫進 sim.sounds (那個會算進模擬指紋)

const D := preload("res://data.gd")
const Deck := preload("res://logic/deck.gd")
const Calendar := preload("res://logic/calendar.gd")
const Weather := preload("res://view/weather.gd")
const DIR := "res://assets/sfx/split_1227/"
const SHOTS := ["beast_start", "castle_gate_open", "climb_ladder", "step_deck", "wagon_crack_s", "wagon_crack_m", "wagon_crack_l"]
const LOOPS := {"town_rain_loop": -14.0, "town_snowwind_loop": -16.0, "town_waterwheel_loop": -22.0, "town_market_loop": -20.0, "throne_room_loop": -14.0, "beast_walk_loop": -10.0}  # 最大聲時的 dB
const FADE := 0.7  # 一秒最多大小聲多少 (0～1)
const RUNG := 0.42  # 爬梯子幾秒一聲

var players := {}
var level := {}
var was_up: Array[bool] = [false, false, false, false]
var was_at: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var rung: Array[float] = [0.0, 0.0, 0.0, 0.0]
var landed: Array[float] = [0.0, 0.0, 0.0, 0.0]
var travelling := false
var in_castle := false


static func shots() -> Dictionary:
	var out := {}
	for id: String in SHOTS:
		out[id] = load(DIR + id + ".ogg")
	return out


func _init() -> void:
	process_mode = PROCESS_MODE_ALWAYS  # 王城和選單開著時遊戲是暫停的
	for id: String in LOOPS:
		var one := AudioStreamPlayer.new()
		one.stream = load(DIR + id + ".ogg")
		one.stream.loop = true
		one.bus = "Sfx"
		add_child(one)
		players[id] = one
		level[id] = 0.0


# 現在每一種該多大聲 (0～1)
static func wanted(g: Node) -> Dictionary:
	var out := {}
	if g.main_menu.throne.visible and g.main_menu.visible:
		out["throne_room_loop"] = 1.0
	elif g.town.visible:
		var now: float = g.progress.get("clock", Calendar.START)
		var air := Calendar.sky(now)
		var h := Calendar.hour(now)
		out["town_rain_loop"] = air[1]
		out["town_snowwind_loop"] = air[2]
		out["town_waterwheel_loop"] = float(g.town._winter() < 0.5 and g.town.level("伐木場") == int(D.TOWN_HUB_LAYOUT.filter(func(e: Dictionary) -> bool: return e.id == "伐木場")[0].levels) - 1)  # 和畫水車的條件一樣
		out["town_market_loop"] = clampf(int(g.progress.get("citizens", 0)) / 12.0, 0.0, 1.0) if h > 8.0 and h < 18.5 else 0.0
	elif live(g):
		out["town_rain_loop"] = Weather.rain
		out["town_snowwind_loop"] = Weather.snow
		out["beast_walk_loop"] = float(walking(g))
	return out


static func live(g: Node) -> bool:  # 局內, 沒開選單 (過關後還能走動的那幾秒也算)
	return (g.sim.state == "play" or g.sim.outro > 0.0) and not g.get_tree().paused


static func walking(g: Node) -> bool:  # 換地圖的路上巨獸真的在走: 等人爬上來、停下來選升級時不算
	return g.sim.trip > 0.0 and g.sim.ride > 0.0 and not g.sim.paused()


func _process(delta: float) -> void:
	var g := get_parent()
	var want := wanted(g)
	for id: String in players:
		level[id] = move_toward(level[id], float(want.get(id, 0.0)), delta * FADE)
		var one: AudioStreamPlayer = players[id]
		if level[id] > 0.0:
			one.volume_db = LOOPS[id] + linear_to_db(level[id])
			if not one.playing:
				one.play()
		elif one.playing:
			one.stop()
	var castle: bool = g.main_menu.visible and g.main_menu.throne.visible
	if castle and not in_castle:
		g.play("castle_gate_open")
	in_castle = castle
	if not live(g):
		return
	if walking(g) and not travelling:
		g.play("beast_start")
	travelling = g.sim.trip > 0.0 and (travelling or walking(g))  # 路上停下來選升級, 再走不重播
	for who in g.sim.party():
		feet(g, who, delta)


func feet(g: Node, who: int, delta: float) -> void:
	var at: Vector2 = (g.sim.hero if who == 0 else g.sim.mates[who - 1].hero) + Deck.FEET - g.sim.beast
	var top := Deck.on_top(g.sim, at)
	rung[who] -= delta
	landed[who] -= delta
	if top and not was_up[who] and landed[who] <= 0.0:  # 在邊緣來回蹭不連發
		landed[who] = RUNG
		g.play("step_deck")
	elif not top and Deck.aboard(g.sim, at) and absf(at.y - was_at[who].y) > 0.2 and rung[who] <= 0.0:
		rung[who] = RUNG
		g.play("climb_ladder")
	was_up[who] = top
	was_at[who] = at
