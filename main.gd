extends Node2D
# shortcut: 全部用色塊畫在一個腳本裡, 確認好玩後再拆成場景和美術

const BACK := Rect2(-220, -150, 440, 300)  # 巨獸的背
const DAY_LEN := 45.0
const NIGHT_LEN := 40.0
const TURRET_COST := 10
const WIN_DAY := 10
const TRAVEL := Vector2(1600, 0)  # 每天往前走的距離
const TRAVEL_TIME := 5.0
const GROUNDS: Array[Color] = [Color("5a7d3c"), Color("b89a5a"), Color("6b8794"), Color("7a4b5c")]

var day: int
var beast: Vector2  # 巨獸位置, 主堡在正中央
var walking: float  # >0 代表巨獸行走中
var night: bool
var clock: float
var player: Vector2
var hp: float
var down: float  # >0 代表倒下中
var fort: float
var carried: int
var stock: int
var damage: float
var speed: float
var nodes: Array = []
var monsters: Array = []
var turrets: Array = []
var shots: Array = []
var spawn_cd: float
var attack_cd: float
var choosing: bool  # 天亮三選一
var ended := ""

var camera := Camera2D.new()
var hud := Label.new()

func _ready() -> void:
	add_child(camera)
	var layer := CanvasLayer.new()
	add_child(layer)
	hud.position = Vector2(12, 8)
	hud.add_theme_font_size_override("font_size", 20)
	hud.add_theme_color_override("font_outline_color", Color.BLACK)
	hud.add_theme_constant_override("outline_size", 6)
	layer.add_child(hud)
	reset()

func reset() -> void:
	day = 1
	night = false
	clock = DAY_LEN
	beast = Vector2.ZERO
	walking = 0.0
	player = Vector2(0, 60)
	hp = 100.0
	down = 0.0
	fort = 200.0
	carried = 0
	stock = 0
	damage = 10.0
	speed = 200.0
	monsters = []
	turrets = []
	shots = []
	spawn_cd = 6.0
	attack_cd = 0.0
	choosing = false
	ended = ""
	new_map(beast)

# 巨獸往前走到新地點: 換資源點, 越後面越值錢
func new_map(center: Vector2) -> void:
	nodes = []
	for i in 18:
		var dist := randf_range(300, 900)
		var pos := center + Vector2.from_angle(randf() * TAU) * dist
		nodes.append({"pos": pos, "value": int(dist / 200) + day})

func _process(delta: float) -> void:
	var move := Vector2(
		float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	step(delta, move.normalized())
	camera.position = player
	update_hud()
	queue_redraw()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.echo:
		return
	var key: int = event.physical_keycode
	if ended != "" and key == KEY_R:
		reset()
	elif choosing and key in [KEY_1, KEY_2, KEY_3]:
		choose(key - KEY_1)
	elif key == KEY_E:
		build_turret()

func on_back() -> bool:
	return BACK.has_point(player - beast)

func walk(delta: float, move: Vector2) -> void:
	var t := minf(delta, walking)
	var shift := TRAVEL / TRAVEL_TIME * t
	walking -= t
	beast += shift
	# 行走中玩家只能在背上活動
	player = beast + (player + shift + move * speed * t - beast).clamp(BACK.position, BACK.end - Vector2.ONE)

func step(delta: float, move: Vector2) -> void:
	if ended != "" or choosing:
		return
	if walking > 0:
		walk(delta, move)
		return
	clock -= delta
	if clock <= 0:
		if night:
			dawn()
			return
		night = true
		clock = NIGHT_LEN
		spawn_cd = 0.0

	if down > 0:
		down -= delta
		if down <= 0:
			hp = 100.0
			player = beast + Vector2(0, 60)
	else:
		player += move * speed * delta
		for n in nodes.duplicate():
			if player.distance_to(n.pos) < 24:
				carried += n.value
				nodes.erase(n)
		if on_back():
			stock += carried
			carried = 0

	spawn_cd -= delta
	if spawn_cd <= 0:
		spawn_cd = max(0.25, 1.4 - day * 0.1) if night else 6.0
		var around := beast if night else player
		monsters.append({"pos": around + Vector2.from_angle(randf() * TAU) * 520, "hp": 15.0 + day * 5})

	for m in monsters:
		# 靠近玩家就追玩家, 否則衝主堡
		var chase: bool = down <= 0 and m.pos.distance_to(player) < 150
		var target := player if chase else beast
		m.pos = m.pos.move_toward(target, (60.0 + day * 3) * delta)
		if chase and m.pos.distance_to(player) < 22:
			hp -= 15 * delta
		elif m.pos.distance_to(beast) < 46:
			fort -= 8 * delta

	if down <= 0 and hp <= 0:
		down = 10.0
		carried = 0
	if fort <= 0:
		ended = "主堡被毀，撐到第 %d 天。按 R 重來" % day

	shots = []
	attack_cd -= delta
	if down <= 0 and attack_cd <= 0 and shoot(player, 170, damage):
		attack_cd = 0.4
	for t in turrets:
		t.cd -= delta
		if t.cd <= 0 and shoot(beast + t.pos, 240, 8):
			t.cd = 0.7

func shoot(from: Vector2, reach: float, power: float) -> bool:
	var best = null
	for m in monsters:
		if from.distance_to(m.pos) < reach and (best == null or from.distance_to(m.pos) < from.distance_to(best.pos)):
			best = m
	if best == null:
		return false
	best.hp -= power
	shots.append([from, best.pos])
	if best.hp <= 0:
		monsters.erase(best)
	return true

func build_turret() -> void:
	if ended == "" and down <= 0 and stock >= TURRET_COST and walking <= 0 and on_back():
		stock -= TURRET_COST
		turrets.append({"pos": player - beast, "cd": 0.0})

func dawn() -> void:
	monsters = []
	if day >= WIN_DAY:
		ended = "撐過 %d 天，過關！按 R 重來" % WIN_DAY
		return
	day += 1
	night = false
	clock = DAY_LEN
	spawn_cd = 6.0
	choosing = true
	shots = []
	new_map(beast + TRAVEL)

func choose(i: int) -> void:
	if i == 0:
		damage += 5
	elif i == 1:
		speed += 30
	else:
		fort = min(200.0, fort + 80)
	choosing = false
	# 出發: 在外面的人先回到背上, 身上資源一起入庫
	if not on_back():
		player = beast + Vector2(0, 60)
	stock += carried
	carried = 0
	walking = TRAVEL_TIME

func update_hud() -> void:
	var text := "第 %d 天 %s  剩 %d 秒\n主堡 %d  生命 %d\n身上資源 %d  倉庫 %d\nWASD 移動  E 在背上蓋砲塔（%d）" % [
		day, "夜晚" if night else "白天", ceili(clock), ceili(fort), ceili(max(hp, 0.0)), carried, stock, TURRET_COST]
	if walking > 0:
		text += "
巨獸前進中…"
	if not night and clock < 10:
		text += "\n天快黑了，回巨獸背上！"
	if down > 0:
		text += "\n倒下了，%d 秒後復活" % ceili(down)
	if choosing:
		text += "\n\n天亮了，巨獸要出發。選一個升級：\n1 攻擊力  2 移動速度  3 修主堡"
	if ended != "":
		text += "\n\n" + ended
	hud.text = text

func _draw() -> void:
	draw_rect(Rect2(player - Vector2(900, 700), Vector2(1800, 1400)), GROUNDS[(day - 1) % GROUNDS.size()])
	# 固定在地面的草叢, 讓前進看得出來
	var origin := (player / 160).floor() * 160
	for x in range(-6, 7):
		for y in range(-5, 6):
			var tuft := origin + Vector2(x * 160 + (y % 2) * 70, y * 160)
			draw_rect(Rect2(tuft, Vector2(14, 6)), Color(0, 0, 0, 0.2))
	var step_phase := sin(walking * 12.0) * 14.0 if walking > 0 else 0.0
	for leg in [Vector2(-190, -170), Vector2(130, -170), Vector2(-190, 130), Vector2(130, 130)]:
		draw_rect(Rect2(beast + leg + Vector2(step_phase * signf(leg.x * leg.y), 0), Vector2(60, 40)), Color("4d3d35"))
	draw_rect(Rect2(beast + Vector2(220, -50), Vector2(90, 100)), Color("5c4a40"))  # 頭朝前進方向
	draw_rect(Rect2(beast + BACK.position, BACK.size), Color("6e5a4e"))
	draw_rect(Rect2(beast - Vector2(32, 32), Vector2(64, 64)), Color("d9d2c5"))  # 主堡
	for n in nodes:
		draw_circle(n.pos, 6 + min(n.value, 12), Color("5fe0e8"))
	for t in turrets:
		draw_rect(Rect2(beast + t.pos - Vector2(12, 12), Vector2(24, 24)), Color("f0b43c"))
	for m in monsters:
		draw_circle(m.pos, 12, Color("c8323c"))
	for s in shots:
		draw_line(s[0], s[1], Color.WHITE, 3)
	if down <= 0:
		draw_circle(player, 13, Color("3c78f0"))
	if night:
		draw_rect(Rect2(player - Vector2(900, 700), Vector2(1800, 1400)), Color(0, 0, 0.15, 0.4))
