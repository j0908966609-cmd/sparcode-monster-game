extends Node2D
# shortcut: 全部用色塊畫在一個腳本裡, 確認好玩後再拆成場景和美術

const BACK := Rect2(-220, -150, 440, 300)  # 巨獸的背
const DAY_LEN := 45.0
const NIGHT_LEN := 40.0
const TOWERS := {
	"箭塔": {"cost": {"木": 8, "石": 2}, "reach": 240.0, "power": 8.0, "cd": 0.7, "splash": 0.0},
	"砲塔": {"cost": {"石": 8, "礦": 4}, "reach": 280.0, "power": 18.0, "cd": 1.8, "splash": 70.0},
}
const NODES := {  # 資源種類: 離主堡遠近, 一堆的基本量
	"木": {"near": 280.0, "far": 600.0, "amount": 3},
	"石": {"near": 400.0, "far": 750.0, "amount": 2},
	"礦": {"near": 600.0, "far": 900.0, "amount": 1},
}
const FORT_MAX_LV := 5
const Art := preload("res://art.gd")
# 角色: 起始武器, 生命, 速度, 技能 (空白鍵)
const HEROES := {
	"獵人": {"weapon": "弓", "hp": 100.0, "speed": 220.0, "skill": "箭雨", "cd": 12.0, "note": "跑得快，技能射附近所有怪"},
	"蠻兵": {"weapon": "旋斧", "hp": 160.0, "speed": 180.0, "skill": "震地", "cd": 10.0, "note": "血厚，技能震飛身邊的怪"},
	"術士": {"weapon": "落雷", "hp": 80.0, "speed": 200.0, "skill": "冰封", "cd": 18.0, "note": "血薄，技能凍住全部怪 4 秒"},
}
# 地形: 走路速度倍率; 岩石擋路, 熔岩扣血
const TERRAIN := {"沼澤": 0.5, "冰面": 1.4, "熔岩": 1.0, "岩石": 1.0}
const BIOMES := [
	{"name": "草原", "patch": "沼澤", "bonus": "木"},
	{"name": "荒漠", "patch": "岩石", "bonus": "石"},
	{"name": "凍原", "patch": "冰面", "bonus": "石"},
	{"name": "焦土", "patch": "熔岩", "bonus": "礦"},
]
const PATCH_R := 96.0
const ROCK_R := 56.0
# NPC 房屋
const HOUSES := {
	"商人屋": {"key": "H", "cost": {"木": 12, "石": 6}},
	"弓手屋": {"key": "J", "cost": {"木": 15, "石": 8}},
	"兵營": {"key": "K", "cost": {"木": 20, "石": 15, "礦": 5}},
}
const TRADES := [
	{"give": {"木": 6}, "get": "石", "n": 3},
	{"give": {"石": 6}, "get": "礦", "n": 3},
	{"give": {"礦": 3}, "get": "治療", "n": 0},
]
const SOLDIER_EVERY := 15.0
const SOLDIERS_PER_BARRACKS := 3
const WIN_DAY := 10
const TRAVEL := Vector2(1600, 0)  # 每天往前走的距離
const TRAVEL_TIME := 5.0
const MAX_LV := 5
const WEAPONS := {"弓": "射最近的怪", "旋斧": "砍身邊一圈", "落雷": "劈隨機的怪"}
const PASSIVES := {"力量": "攻擊力 +3", "腳程": "移動速度 +20", "磁力": "經驗吸取範圍 +30", "治療": "生命回滿"}

var day: int
var beast: Vector2  # 巨獸位置, 主堡在正中央
var walking: float  # >0 代表巨獸行走中
var night: bool
var clock: float
var player: Vector2
var hp: float
var down: float  # >0 代表倒下中
var fort: float
var carried := {}
var stock := {}
var fort_lv: int
var damage: float
var speed: float
var nodes: Array = []
var monsters: Array = []
var turrets: Array = []
var shots: Array = []
var spawn_cd: float
var ended := ""
var level: int
var xp: int
var gems: Array = []  # 掉在地上的經驗值
var picks: Array = []  # 非空代表升級三選一中
var weapons := {}  # 名稱 -> 等級
var cds := {}
var magnet: float

var camera := Camera2D.new()
var hud := Label.new()
var hint := Label.new()
var menu := Label.new()
var menu_box := PanelContainer.new()
var selecting := false  # 開局選角色
var hero: String
var max_hp: float
var skill_cd: float
var frozen: float
var burst := 0.0  # 技能特效
var patches: Array = []
var houses: Array = []
var soldiers: Array = []
var tex := {}
var grounds: Array = []
var face_left := false

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for id in Art.SPRITES:
		tex[id] = Art.sprite(id)
	tex["蠻兵"] = Art.sprite("hero", {"b": "r", "B": "R", "y": "o"})
	tex["術士"] = Art.sprite("hero", {"b": "p", "B": "P", "y": "P"})
	tex["獵人"] = Art.sprite("hero", {"b": "g", "B": "G", "y": "n"})
	tex["soldier"] = Art.sprite("hero", {"y": "a", "b": "A", "B": "d"})
	for kind in TERRAIN:
		tex[kind] = Art.patch(kind, ROCK_R if kind == "岩石" else PATCH_R)
	tex["shell"] = Art.shell(BACK.size)
	for i in Art.BIOMES.size():
		grounds.append(Art.ground(i))
	add_child(camera)
	var layer := CanvasLayer.new()
	add_child(layer)
	frame(layer, PanelContainer.new(), hud, 13, Control.PRESET_TOP_LEFT)
	frame(layer, PanelContainer.new(), hint, 13, Control.PRESET_BOTTOM_LEFT)
	frame(layer, menu_box, menu, 18, Control.PRESET_CENTER)
	reset()
	selecting = true

func frame(layer: CanvasLayer, panel: PanelContainer, label: Label, size: int, where: int) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.08, 0.06, 0.11, 0.85)
	box.border_color = Color("e0a84e")
	box.set_border_width_all(3)
	box.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", box)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color("f4ecd8"))
	panel.add_child(label)
	if where == Control.PRESET_CENTER:
		var middle := CenterContainer.new()
		middle.set_anchors_preset(Control.PRESET_FULL_RECT)
		middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		middle.add_child(panel)
		layer.add_child(middle)
		return
	layer.add_child(panel)
	panel.set_anchors_and_offsets_preset(where, Control.PRESET_MODE_MINSIZE, 10)
	if where == Control.PRESET_BOTTOM_LEFT:
		panel.grow_vertical = Control.GROW_DIRECTION_BEGIN

func reset() -> void:
	day = 1
	night = false
	clock = DAY_LEN
	beast = Vector2.ZERO
	walking = 0.0
	player = Vector2(0, 80)
	down = 0.0
	fort_lv = 1
	fort = fort_max()
	carried = {"木": 0, "石": 0, "礦": 0}
	stock = {"木": 0, "石": 0, "礦": 0}
	damage = 10.0
	monsters = []
	turrets = []
	houses = []
	soldiers = []
	shots = []
	spawn_cd = 6.0
	level = 1
	xp = 0
	gems = []
	picks = []
	cds = {"弓": 0.0, "旋斧": 0.0, "落雷": 0.0}
	magnet = 60.0
	ended = ""
	selecting = false
	choose_hero("獵人")
	new_map(beast)

func choose_hero(id: String) -> void:
	var info: Dictionary = HEROES[id]
	hero = id
	max_hp = info.hp
	hp = max_hp
	speed = info.speed
	weapons = {info.weapon: 1}
	skill_cd = 0.0
	frozen = 0.0
	selecting = false

func biome() -> Dictionary:
	return BIOMES[(day - 1) % BIOMES.size()]

# 巨獸往前走到新地點: 換地形和資源點, 越後面量越多
func new_map(center: Vector2) -> void:
	patches = []
	for i in 12:
		var kind: String = biome().patch if i < 8 else "岩石"
		var pos := center + Vector2.from_angle(randf() * TAU) * randf_range(400, 850)
		patches.append({"pos": pos, "kind": kind, "r": ROCK_R if kind == "岩石" else PATCH_R})
	nodes = []
	for kind in NODES:
		var info: Dictionary = NODES[kind]
		for i in (10 if kind == biome().bonus else 6):
			var pos := center + Vector2.from_angle(randf() * TAU) * randf_range(info.near, info.far)
			nodes.append({"pos": out_of_rocks(pos, 24), "kind": kind, "value": info.amount + day / 2})

func out_of_rocks(pos: Vector2, margin := 0.0) -> Vector2:
	for p in patches:
		if p.kind == "岩石" and pos.distance_to(p.pos) < p.r + margin:
			pos = p.pos + (pos - p.pos).normalized() * (p.r + margin)
	return pos

func terrain_at(pos: Vector2) -> String:
	for p in patches:
		if p.kind != "岩石" and pos.distance_to(p.pos) < p.r:
			return p.kind
	return ""

# 走一步: 套用地形速度, 不能穿過岩石
func travel(from: Vector2, motion: Vector2) -> Vector2:
	return out_of_rocks(from + motion * TERRAIN.get(terrain_at(from), 1.0))

func _process(delta: float) -> void:
	var move := Vector2(
		float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	if move.x != 0:
		face_left = move.x < 0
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
		selecting = true
		return
	var number := key - KEY_1
	var numbered := number >= 0 and number < 3
	if selecting:
		if numbered:
			choose_hero(HEROES.keys()[number])
	elif not picks.is_empty():
		if numbered:
			pick(number)
	elif numbered:
		trade(number)
	elif key == KEY_E:
		build("箭塔")
	elif key == KEY_Q:
		build("砲塔")
	elif key == KEY_F:
		upgrade_fort()
	elif key == KEY_H:
		build_house("商人屋")
	elif key == KEY_J:
		build_house("弓手屋")
	elif key == KEY_K:
		build_house("兵營")
	elif key == KEY_SPACE:
		use_skill()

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
	if ended != "" or selecting or not picks.is_empty():
		return
	burst = maxf(0.0, burst - delta)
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
			hp = max_hp
			player = beast + Vector2(0, 80)
	else:
		player = travel(player, move * speed * delta)
		if terrain_at(player) == "熔岩" and not on_back():
			hp -= 12 * delta
		for n in nodes.duplicate():
			if player.distance_to(n.pos) < 24:
				carried[n.kind] += n.value
				nodes.erase(n)
		if on_back():
			deposit()

	spawn_cd -= delta
	if spawn_cd <= 0:
		spawn_cd = max(0.25, 1.4 - day * 0.1) if night else 3.0
		var around := beast if night else player
		monsters.append({"pos": around + Vector2.from_angle(randf() * TAU) * 520, "hp": 15.0 + day * 5})

	skill_cd = maxf(0.0, skill_cd - delta)
	frozen = maxf(0.0, frozen - delta)
	for m in monsters.duplicate():
		if frozen > 0:
			break
		# 靠近玩家就追玩家, 否則衝主堡
		var chase: bool = down <= 0 and m.pos.distance_to(player) < 150
		var target := player if chase else beast
		m.pos = travel(m.pos, m.pos.direction_to(target) * (60.0 + day * 3) * delta)
		if chase and m.pos.distance_to(player) < 22:
			hp -= 15 * delta
		elif m.pos.distance_to(beast) < 46:
			fort -= 8 * delta
		if terrain_at(m.pos) == "熔岩" and not BACK.has_point(m.pos - beast):
			hurt(m, 12 * delta)

	if down <= 0 and hp <= 0:
		down = 10.0
		drop_carried()
	if fort <= 0:
		ended = "主堡被毀，撐到第 %d 天。按 R 重來" % day

	shots = []
	if down <= 0:
		attack(delta)
		collect(delta)
	for t in turrets:
		t.cd -= delta
		var info: Dictionary = TOWERS[t.kind]
		var power: float = info.power * (1 + 0.25 * (fort_lv - 1))
		if t.cd <= 0 and shoot(beast + t.pos, info.reach, power, info.splash):
			t.cd = info.cd
	run_houses(delta)

func shoot(from: Vector2, reach: float, power: float, splash := 0.0) -> bool:
	var best = null
	for m in monsters:
		if from.distance_to(m.pos) < reach and (best == null or from.distance_to(m.pos) < from.distance_to(best.pos)):
			best = m
	if best == null:
		return false
	shots.append([from, best.pos])
	var at: Vector2 = best.pos
	for m in monsters.duplicate():
		if is_same(m, best) or at.distance_to(m.pos) < splash:
			hurt(m, power)
	return true

func hurt(m: Dictionary, power: float) -> void:
	m.hp -= power
	if m.hp <= 0:
		gems.append(m.pos)
		monsters.erase(m)

func axe_reach() -> float:
	return 55.0 + weapons.get("旋斧", 0) * 10

func attack(delta: float) -> void:
	for w in weapons:
		cds[w] -= delta
		if cds[w] > 0:
			continue
		var lv: int = weapons[w]
		if w == "弓":
			if shoot(player, 170, damage + (lv - 1) * 4):
				cds[w] = 0.4
		elif w == "旋斧":
			for m in monsters.duplicate():
				if player.distance_to(m.pos) < axe_reach():
					hurt(m, damage * (0.4 + lv * 0.2))
			cds[w] = 0.5
		else:
			var near := monsters.filter(func(m): return player.distance_to(m.pos) < 400)
			near.shuffle()
			for m in near.slice(0, lv):
				shots.append([m.pos + Vector2(0, -300), m.pos])
				hurt(m, damage * 2)
			if not near.is_empty():
				cds[w] = 2.0

func collect(delta: float) -> void:
	var left: Array = []
	var got := 0
	for g in gems:
		if player.distance_to(g) < magnet:
			g = g.move_toward(player, 400 * delta)
		if player.distance_to(g) < 16:
			got += 1
		else:
			left.append(g)
	gems = left
	gain(got)

func need() -> int:
	return 3 + level * 2

func gain(amount: int) -> void:
	xp += amount
	if picks.is_empty() and xp >= need():
		xp -= need()
		level += 1
		var pool: Array = PASSIVES.keys()
		for w in WEAPONS:
			if weapons.get(w, 0) < MAX_LV:
				pool.append(w)
		pool.shuffle()
		picks = pool.slice(0, 3)

func pick(i: int) -> void:
	var p: String = picks[i]
	if p in WEAPONS:
		weapons[p] = weapons.get(p, 0) + 1
	elif p == "力量":
		damage += 3
	elif p == "腳程":
		speed += 20
	elif p == "磁力":
		magnet += 30
	else:
		hp = max_hp
	picks = []
	gain(0)  # 經驗夠就連升

func use_skill() -> void:
	if ended != "" or selecting or down > 0 or walking > 0 or not picks.is_empty() or skill_cd > 0:
		return
	skill_cd = HEROES[hero].cd
	burst = 0.35
	if hero == "獵人":
		for m in monsters.duplicate():
			if player.distance_to(m.pos) < 300:
				shots.append([player, m.pos])
				hurt(m, damage * 2)
	elif hero == "蠻兵":
		for m in monsters.duplicate():
			if player.distance_to(m.pos) < 160:
				m.pos = out_of_rocks(m.pos + player.direction_to(m.pos) * 120)
				hurt(m, damage * 3)
	else:
		frozen = 4.0

func house_cap() -> int:
	return fort_lv + 1

func build_house(kind: String) -> void:
	if houses.size() < house_cap() and spend(HOUSES[kind].cost):
		houses.append({"pos": player - beast, "kind": kind, "cd": 0.0})

func near_merchant() -> bool:
	return down <= 0 and houses.any(func(h): return h.kind == "商人屋" and player.distance_to(beast + h.pos) < 60)

func trade(i: int) -> void:
	var deal: Dictionary = TRADES[i]
	if not near_merchant() or not spend(deal.give):
		return
	if deal.get == "治療":
		hp = max_hp
		fort = minf(fort_max(), fort + 60)
	else:
		stock[deal.get] += deal.n

func run_houses(delta: float) -> void:
	var barracks := houses.filter(func(h): return h.kind == "兵營")
	for h in houses:
		h.cd -= delta
		if h.cd > 0:
			continue
		if h.kind == "弓手屋":
			if shoot(beast + h.pos, 220, 6):
				h.cd = 0.8
		elif h.kind == "兵營" and soldiers.size() < barracks.size() * SOLDIERS_PER_BARRACKS:
			soldiers.append({"pos": h.pos, "home": h.pos, "hp": 40.0})  # pos 相對巨獸
			h.cd = SOLDIER_EVERY
	for s in soldiers.duplicate():
		var at: Vector2 = beast + s.pos
		var foe = null
		for m in monsters:
			if beast.distance_to(m.pos) < 420 and (foe == null or at.distance_to(m.pos) < at.distance_to(foe.pos)):
				foe = m
		if foe == null:
			s.pos = s.pos.move_toward(s.home, 90 * delta)
		elif at.distance_to(foe.pos) > 24:
			s.pos = out_of_rocks(at.move_toward(foe.pos, 110 * delta)) - beast
		else:
			s.hp -= 8 * delta
			hurt(foe, 14 * delta)
			if s.hp <= 0:
				soldiers.erase(s)

func deposit() -> void:
	for k in carried:
		stock[k] += carried[k]
	drop_carried()

func drop_carried() -> void:
	carried = {"木": 0, "石": 0, "礦": 0}

# 在背上才能花資源; 夠就扣掉並回傳 true
func spend(cost: Dictionary) -> bool:
	if ended != "" or down > 0 or walking > 0 or not picks.is_empty() or not on_back():
		return false
	for k in cost:
		if stock[k] < cost[k]:
			return false
	for k in cost:
		stock[k] -= cost[k]
	return true

func tower_cap() -> int:
	return 2 + fort_lv * 2

func build(kind: String) -> void:
	if turrets.size() < tower_cap() and spend(TOWERS[kind].cost):
		turrets.append({"pos": player - beast, "cd": 0.0, "kind": kind})

func fort_max() -> float:
	return 100.0 + fort_lv * 100

func fort_cost() -> Dictionary:
	return {"木": 10 * fort_lv, "石": 6 * fort_lv, "礦": 2 * fort_lv}

func upgrade_fort() -> void:
	if fort_lv < FORT_MAX_LV and spend(fort_cost()):
		fort_lv += 1
		fort = fort_max()  # 升級順便修好

# 天亮: 巨獸直接出發
func dawn() -> void:
	monsters = []
	shots = []
	frozen = 0.0
	for s in soldiers:
		s.pos = s.home
		s.hp = 40.0
	if day >= WIN_DAY:
		ended = "撐過 %d 天，過關！按 R 重來" % WIN_DAY
		return
	day += 1
	night = false
	clock = DAY_LEN
	spawn_cd = 6.0
	fort = minf(fort_max(), fort + 40)
	new_map(beast + TRAVEL)
	# 在外面的人先回到背上, 身上資源一起入庫
	if not on_back():
		player = beast + Vector2(0, 80)
	deposit()
	walking = TRAVEL_TIME
	var left_behind := gems.size()  # 沒撿的經驗出發時一起收
	gems = []
	gain(left_behind)

func amounts(d: Dictionary) -> String:
	var parts := PackedStringArray()
	for k in d:
		parts.append("%s%d" % [k, d[k]])
	return " ".join(parts)

func update_hud() -> void:
	var text := "第 %d 天 %s・%s  剩 %d 秒\n主堡 Lv%d  %d/%d\n%s 生命 %d/%d  等級 %d（%d/%d）\n倉庫 %s\n身上 %s" % [
		day, biome().name, "夜晚" if night else "白天", ceili(clock), fort_lv, ceili(fort), fort_max(),
		hero, ceili(max(hp, 0.0)), max_hp, level, xp, need(), amounts(stock), amounts(carried)]
	text += "\n武器"
	for w in weapons:
		text += "  %s Lv%d" % [w, weapons[w]]
	text += "\n空白鍵 %s %s" % [HEROES[hero].skill, "可以用" if skill_cd <= 0 else "%d 秒" % ceili(skill_cd)]
	if walking > 0:
		text += "\n巨獸前進中…"
	if not night and clock < 10:
		text += "\n天快黑了，回巨獸背上！"
	if down > 0:
		text += "\n倒下了，%d 秒後復活" % ceili(down)
	hud.text = text

	var keys := "背上：E 箭塔（%s） Q 砲塔（%s）  塔 %d/%d" % [amounts(TOWERS["箭塔"].cost), amounts(TOWERS["砲塔"].cost), turrets.size(), tower_cap()]
	keys += "\n"
	for id in HOUSES:
		keys += "%s %s（%s） " % [HOUSES[id].key, id, amounts(HOUSES[id].cost)]
	keys += " 屋 %d/%d" % [houses.size(), house_cap()]
	if fort_lv < FORT_MAX_LV:
		keys += "\nF 升級主堡（%s）" % amounts(fort_cost())
	if near_merchant():
		keys += "\n商人：1 木6換石3  2 石6換礦3  3 礦3治療兼修堡"
	hint.text = keys

	var popup := ""
	if selecting:
		popup = "選角色（按數字）"
		var i := 1
		for id in HEROES:
			popup += "\n%d %s：%s" % [i, id, HEROES[id].note]
			i += 1
	elif not picks.is_empty():
		popup = "升級！按數字選一個"
		for i in picks.size():
			var p: String = picks[i]
			var note: String = PASSIVES[p] if p in PASSIVES else "%s（Lv%d）" % [WEAPONS[p], weapons.get(p, 0) + 1]
			popup += "\n%d %s：%s" % [i + 1, p, note]
	elif ended != "":
		popup = ended
	menu.text = popup
	menu_box.visible = popup != ""

# 置中畫一張像素圖, 位置對齊像素格
func put(id: String, at: Vector2, flip := false) -> void:
	var t: Texture2D = tex[id]
	var size := t.get_size()
	var corner := (at - size / 2).snapped(Vector2.ONE * Art.PX)
	draw_texture_rect(t, Rect2(corner, Vector2(-size.x if flip else size.x, size.y)), false)

func bar(at: Vector2, width: float, ratio: float, color: Color) -> void:
	var corner := (at - Vector2(width / 2, 0)).snapped(Vector2.ONE * Art.PX)
	draw_rect(Rect2(corner - Vector2.ONE * 4, Vector2(width + 8, 16)), Color("14101c"))
	draw_rect(Rect2(corner, Vector2(snappedf(width * clampf(ratio, 0, 1), Art.PX), 8)), color)

func shadow(at: Vector2, width: float) -> void:
	draw_rect(Rect2((at - Vector2(width / 2, 0)).snapped(Vector2.ONE * Art.PX), Vector2(width, 8)), Color(0, 0, 0, 0.3))

func _draw() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	var tile := 96.0 * Art.PX
	var view := Rect2(((player - Vector2(900, 700)) / tile).floor() * tile, Vector2(tile * 6, tile * 5))
	draw_texture_rect(grounds[(day - 1) % grounds.size()], view, true)
	for p in patches:
		draw_texture(tex[p.kind], (p.pos - Vector2.ONE * p.r).snapped(Vector2.ONE * Art.PX))
	var stride := sin(walking * 12.0) * 14.0 if walking > 0 else 0.0
	for leg in [Vector2(-170, -150), Vector2(150, -150), Vector2(-170, 156), Vector2(150, 156)]:
		put("leg", beast + leg + Vector2(stride * signf(leg.x * leg.y), 0))
	put("head", beast + Vector2(250, 0))
	draw_texture(tex["shell"], (beast + BACK.position).snapped(Vector2.ONE * Art.PX))
	var keep: Texture2D = tex["keep"]
	var keep_size := keep.get_size() * (1.0 + 0.12 * (fort_lv - 1))  # 主堡越升越大
	shadow(beast + Vector2(0, keep_size.y / 2 - 6), keep_size.x)
	draw_texture_rect(keep, Rect2(beast - keep_size / 2, keep_size), false)
	bar(beast + Vector2(0, -keep_size.y / 2 - 16), 80, fort / fort_max(), Color("ffb347"))
	for n in nodes:
		shadow(n.pos + Vector2(0, 18), 36)
		put(n.kind, n.pos)
	for t in turrets:
		shadow(beast + t.pos + Vector2(0, 18), 36)
		put("arrow_tower" if t.kind == "箭塔" else "cannon", beast + t.pos)
	for h in houses:
		var at: Vector2 = beast + h.pos
		shadow(at + Vector2(0, 22), 48)
		put(h.kind, at)
	for s_ in soldiers:
		shadow(beast + s_.pos + Vector2(0, 18), 28)
		put("soldier", beast + s_.pos)
	for g in gems:
		put("gem", g + Vector2(0, sin(now * 5 + g.x) * 3))
	for m in monsters:
		shadow(m.pos + Vector2(0, 18), 36)
		put("monster" if int(now * 5 + m.pos.x / 50) % 2 == 0 else "monster2", m.pos, m.pos.x > beast.x)
		if frozen > 0:
			draw_rect(Rect2((m.pos - Vector2.ONE * 24).snapped(Vector2.ONE * Art.PX), Vector2.ONE * 48), Color(0.5, 0.85, 1.0, 0.4))
	for s in shots:
		draw_line(s[0], s[1], Color("ffd45e"), 4)
		draw_rect(Rect2(s[1] - Vector2.ONE * 8, Vector2.ONE * 16), Color("fff3c0"))
	if down <= 0:
		shadow(player + Vector2(0, 20), 32)
		put(hero, player, face_left)
		bar(player + Vector2(0, -40), 40, hp / max_hp, Color("7dff6a"))
		if burst > 0:
			draw_arc(player, (0.35 - burst) * 800, 0, TAU, 40, Color("fff3c0"), 8)
		if "旋斧" in weapons:
			for i in weapons["旋斧"]:
				put("axe", player + Vector2.from_angle(now * 6.7 + TAU * i / weapons["旋斧"]) * axe_reach())
	if night:
		draw_rect(view, Color(0.04, 0.02, 0.16, 0.5))
		# 主堡和箭塔的暖光
		for r in [150.0, 105.0, 65.0]:
			draw_circle(beast, r + sin(now * 7) * 3, Color(1.0, 0.68, 0.3, 0.07))
		for t in turrets:
			draw_circle(beast + t.pos, 34, Color(1.0, 0.68, 0.3, 0.1))
