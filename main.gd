extends Node2D
# shortcut: 全部用色塊畫在一個腳本裡, 確認好玩後再拆成場景和美術

const BACK := Rect2(-286, -66, 572, 132)  # 甲板 (上去以後的尺寸)
const SMALL := 0.5  # 野外看到的巨獸和建築縮小倍率
const CELL := 44.0  # 建地一格, 甲板 13 x 3 格
const STAIRS := Vector2(0, 44)
const FIELD_ZOOM := 1.5  # 鏡頭倍率: 像素放大
const BOARD_ZOOM := 1.5
const DAY_LEN := 45.0
const NIGHT_LEN := 40.0
const TOWERS := {
	"箭塔": {"cost": {"木": 8, "石": 2}, "reach": 240.0, "power": 8.0, "cd": 0.7, "splash": 0.0},
	"砲塔": {"cost": {"石": 8, "礦": 4}, "reach": 280.0, "power": 18.0, "cd": 1.8, "splash": 70.0},
}
const NODES := {  # 資源: 離路徑多遠, 一路上幾個, 要揮幾下, 基本量
	"木": {"near": 260.0, "far": 520.0, "count": 18, "hits": 4, "amount": 4},
	"石": {"near": 300.0, "far": 640.0, "count": 9, "hits": 5, "amount": 3},
	"礦": {"near": 420.0, "far": 720.0, "count": 5, "hits": 6, "amount": 2},
}
const FORT_MAX_LV := 5
const Art := preload("res://art.gd")
# 主角圖 assets/soldier.png (側面朝右); 每格 [x, y, 寬, 高]
const FRAMES := {
	"idle_up": [[31,52,68,107], [122,55,71,104], [215,55,71,103], [310,52,65,107]],
	"idle_down": [[416,50,65,107], [497,51,60,106], [572,50,60,107], [642,51,60,106], [714,52,58,105]],
	"idle_side": [[805,51,64,106], [884,53,55,104], [950,53,54,104], [1013,53,55,104], [1076,53,57,104]],
	"walk_up": [[33,249,63,108], [107,248,57,106], [173,249,58,108], [242,250,55,107], [311,248,64,109]],
	"walk_down": [[421,243,58,108], [487,243,52,105], [543,246,52,102], [598,242,49,108], [655,241,50,108], [712,239,60,110]],
	"walk_side": [[804,241,61,109], [878,240,49,110], [941,241,50,109], [1007,243,50,107], [1068,241,60,109]],
	"attack_up": [[27,448,66,107], [104,439,65,114], [168,437,69,118], [246,442,68,112], [310,442,67,110]],
	"attack_down": [[410,443,94,110], [492,448,74,106], [567,442,77,112], [640,444,65,110], [711,448,61,106]],
	"attack_side": [[1174,444,82,109], [1255,447,55,107], [1324,447,69,106], [1442,454,83,100]],
	"die": [[807,856,56,97], [876,864,63,87], [941,896,65,46], [1013,904,60,39]],
}
const HERO_SCALE := 0.69
# 堡壘圖 assets/fortress.png
const FORT_K := 0.55  # 原圖 1 像素 = 幾個遊戲單位 (等比例, 不拉伸)
const FORT_MID := Vector2(678, 465)  # 原圖裡甲板的中心
const DECK_HERO := 0.5  # 甲板上的人物、建築縮小倍率
const DECK_BUILD := 1.0 / 1.5  # 建築圖是照甲板鏡頭 1.5 倍存的
const BUILDING_PNG := {"arrow_tower": "arrow_tower", "cannon": "cannon", "商人屋": "house_merchant", "弓手屋": "house_archer", "兵營": "house_barracks"}
# 主堡圖 assets/placeholder/ph_city.png, 先只用中世紀的: Lv1 木寨, Lv2 木樓, Lv3 起石堡 (越高級越大)
const KEEPS := [[0,0,139,136], [141,0,153,150], [296,0,167,161], [296,0,167,161], [296,0,167,161]]
const KEEP_GROW := [1.0, 1.0, 1.0, 1.12, 1.25]
const WHEELS := [Vector2(212, 800), Vector2(510, 800), Vector2(910, 800), Vector2(1130, 800)]
const Sfx := preload("res://sfx.gd")
# 角色: 起始武器, 生命, 速度, 技能 (空白鍵)
const HEROES := {
	"獵人": {"weapon": "弓", "hp": 100.0, "speed": 220.0, "skill": "箭雨", "cd": 12.0, "note": "跑得快，技能射附近所有怪"},
	"蠻兵": {"weapon": "旋斧", "hp": 160.0, "speed": 180.0, "skill": "震地", "cd": 10.0, "note": "血厚，技能震飛身邊的怪"},
	"術士": {"weapon": "落雷", "hp": 80.0, "speed": 200.0, "skill": "冰封", "cd": 18.0, "note": "血薄，技能凍住全部怪 4 秒"},
}
# 地形: 走路速度倍率; 岩石擋路, 熔岩扣血
const TERRAIN := {"湖": 0.55, "沼澤": 0.5, "冰面": 1.4, "熔岩": 1.0, "岩石": 1.0, "高台": 1.0}
const SOLID := ["岩石", "高台"]  # 擋路的凸起地形
const BIOMES := [
	{"name": "草原", "patch": "沼澤", "bonus": "木"},
	{"name": "荒漠", "patch": "岩石", "bonus": "石"},
	{"name": "凍原", "patch": "冰面", "bonus": "石"},
	{"name": "焦土", "patch": "熔岩", "bonus": "礦"},
]
const PATCH_R := 96.0
const CLIFF_R := 130.0
const LAKE_R := 150.0
const RIVER_HALF := 92.0
const WADE := 0.55  # 涉水的速度倍率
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
const PACE := 28.0  # 白天巨獸每秒往前走的距離
const WAVE_EVERY := 10.0
const SWING := 0.4  # 採集揮一下的秒數
const MAX_LV := 5
const WEAPONS := {"弓": "射最近的怪", "旋斧": "砍身邊一圈", "落雷": "劈隨機的怪"}
const PASSIVES := {"力量": "攻擊力 +3", "腳程": "移動速度 +20", "磁力": "經驗吸取範圍 +30", "治療": "生命回滿"}

var day: int
var beast: Vector2  # 巨獸位置, 主堡在正中央
var wave_cd: float
var wave: int
var swing := 0.0  # >0 代表正在揮工具
var target_node = null
var floats: Array = []  # 跳出來的 +木 文字
var decor: Array = []
var aboard := false  # 在龍背上建造中 (時間暫停)
var board_pos := Vector2.ZERO  # 龍背上的位置
var rivers: Array = []  # 每條河的 x 座標
var post: ShaderMaterial
const LIGHT_SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform vec3 ambient;
uniform int count;
uniform vec4 lights[64];
uniform vec3 colors[64];
uniform vec2 view;
uniform float depth_blur = 1.0;
void fragment() {
	vec3 base = texture(screen_tex, SCREEN_UV).rgb;
	// 畫面上下緣柔焦, 做出景深
	float soft = smoothstep(0.27, 0.5, abs(UV.y - 0.5)) * depth_blur;
	if (soft > 0.0) {
		vec3 sum = base;
		for (int k = 0; k < 8; k++) {
			float a = float(k) * 0.7854;
			sum += texture(screen_tex, SCREEN_UV + vec2(cos(a), sin(a)) * SCREEN_PIXEL_SIZE * 3.5 * soft).rgb;
		}
		base = mix(base, sum / 9.0, soft);
	}
	base = mix(vec3(dot(base, vec3(0.3, 0.59, 0.11))), base, 1.12);  // 飽和
	base = (base - 0.5) * 1.08 + 0.5;  // 對比
	vec2 p = UV * view;
	vec3 light = ambient;
	vec3 glow = vec3(0.0);
	for (int i = 0; i < count; i++) {
		float d = distance(p, lights[i].xy) / lights[i].z;
		if (d < 1.0) {
			float f = (1.0 - d) * (1.0 - d);
			light += colors[i] * f * 1.7;
			glow += colors[i] * f * f * f * 0.12 * (1.0 - ambient.r);
		}
	}
	vec2 q = UV - 0.5;
	float vignette = 1.0 - dot(q, q) * 0.85;
	COLOR = vec4(base * min(light, vec3(1.25)) * vignette + glow, 1.0);
}
"""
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
var facing := "side"  # up / down / side
var moving := false
# 打擊感
var pops: Array = []  # 怪死掉炸開的碎片
var quake := 0.0  # 畫面震動強度
var hit_flash := 0.0  # 玩家被打的紅閃
var sounds := {}
var speakers: Array = []
var last_played := {}

# shortcut: 直接讀 PNG, 剛 clone 不用先匯入; 匯出成執行檔前改用 preload
func png(file: String) -> ImageTexture:
	var path := "res://assets/%s.png" % file
	if not FileAccess.file_exists(path):  # 測試圖 (AGENTS.md 素材規則)
		path = "res://assets/placeholder/ph_%s.png" % file
	return ImageTexture.create_from_image(Image.load_from_file(path))

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for id in ["soldier", "fortress", "city"]:
		tex[id + "_png"] = png(id)
	for id in ["獵人", "蠻兵", "術士", "soldier", "merchant"]:
		tex[id] = Art.person(id, 0)
		tex[id + "_walk"] = Art.person(id, 1)
	tex["monster"] = Art.monster(0)
	tex["monster2"] = Art.monster(1)
	tex["湖"] = Art.lake(LAKE_R)
	tex["river"] = Art.river()
	for id in BUILDING_PNG:
		tex[id] = png(BUILDING_PNG[id])
	tex["field_keep"] = png("field_keep")  # 下車後看到的簡化版
	for id in BUILDING_PNG:
		tex["field_" + id] = png("field_" + BUILDING_PNG[id])
	for look in 2:
		tex["木%d" % look] = Art.tree(look)
		tex["石%d" % look] = Art.rock(look, false)
		tex["礦%d" % look] = Art.rock(look, true)
	tex["bush"] = Art.bush()
	tex["flowers"] = Art.flowers()
	tex["tuft"] = Art.tuft()
	tex["pickaxe"] = Art.pickaxe()
	tex["gem"] = Art.gem()
	tex["axe"] = Art.axe()
	for kind in TERRAIN:
		if kind != "湖" and not kind in SOLID:
			tex[kind] = Art.patch(kind, PATCH_R)
	tex["岩石"] = Art.cliff(ROCK_R, Color("a8a4b0"), Color("77737f"), 20, 3)
	for i in Art.BIOMES.size():
		tex["高台%d" % i] = png("plateau%d" % i)
	for i in Art.BIOMES.size():
		grounds.append(Art.ground(i))
	add_child(camera)
	var shade := CanvasLayer.new()
	add_child(shade)
	var screen := ColorRect.new()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = LIGHT_SHADER
	post = ShaderMaterial.new()
	post.shader = shader
	screen.material = post
	shade.add_child(screen)
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	frame(layer, PanelContainer.new(), hud, 13, Control.PRESET_TOP_LEFT)
	frame(layer, PanelContainer.new(), hint, 13, Control.PRESET_BOTTOM_LEFT)
	frame(layer, menu_box, menu, 18, Control.PRESET_CENTER)
	sounds = Sfx.all()
	for i in 12:
		var speaker := AudioStreamPlayer.new()
		speaker.volume_db = -10.0
		add_child(speaker)
		speakers.append(speaker)
	reset()
	selecting = true

# 同一種聲音太密就跳過, 避免一群怪同時被打時爆音
func play(id: String, gap := 0.05) -> void:
	if speakers.is_empty():
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now - last_played.get(id, -1.0) < gap:
		return
	last_played[id] = now
	for speaker in speakers:
		if not speaker.playing:
			speaker.stream = sounds[id]
			speaker.pitch_scale = randf_range(0.9, 1.1)
			speaker.play()
			return

func shake(amount: float) -> void:
	quake = maxf(quake, amount)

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
	wave = 0
	wave_cd = 0.0
	swing = 0.0
	target_node = null
	floats = []
	pops = []
	quake = 0.0
	hit_flash = 0.0
	player = Vector2(0, 100)
	aboard = false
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

# 鋪好今天這段路: 地形, 資源, 花草。巨獸沿 +x 走, 路中間保持淨空
func new_map(center: Vector2) -> void:
	var length := DAY_LEN * PACE
	patches = []
	for i in 10:
		var kind: String = biome().patch if i < 7 else "岩石"
		var side := 1.0 if i % 2 == 0 else -1.0
		var pos := center + Vector2(randf_range(-600, length + 600), side * randf_range(420, 800))
		patches.append({"pos": pos, "kind": kind, "r": ROCK_R if kind == "岩石" else PATCH_R})
	for i in 7:  # 路兩旁的高台
		var side := 1.0 if i % 2 == 0 else -1.0
		var along := lerpf(-500, length + 500, (i + randf() * 0.7) / 7)
		patches.append({"pos": center + Vector2(along, side * randf_range(560, 760)), "kind": "高台", "r": CLIFF_R})
	var side0 := 1.0 if randf() < 0.5 else -1.0
	for i in 4:
		var side := side0 if i % 2 == 0 else -side0
		var along := lerpf(-500, length + 500, (i + randf() * 0.6) / 4)
		patches.append({"pos": center + Vector2(along, side * randf_range(430, 640)), "kind": "湖", "r": LAKE_R})
	rivers = [center.x + randf_range(560, length - 150)]
	nodes = []
	for kind in NODES:
		var info: Dictionary = NODES[kind]
		var count: int = info.count + (6 if kind == biome().bonus else 0)
		for i in count:
			var side := 1.0 if i % 2 == 0 else -1.0
			var along := lerpf(-450, length + 450, (i + randf()) / count)
			var pos := center + Vector2(along, side * randf_range(info.near, info.far))
			pos = out_of_rocks(pos, 40)
			if terrain_at(pos) == "湖":
				continue
			nodes.append({"pos": pos, "kind": kind, "value": info.amount + day / 2, "hits": info.hits, "shake": 0.0, "look": randi() % 2})
	decor = []
	for i in 130:
		var pos := center + Vector2(randf_range(-700, length + 700), randf_range(-800, 800))
		if terrain_at(pos) != "湖":
			decor.append({"pos": pos, "id": ["bush", "flowers", "flowers", "tuft", "tuft"][randi() % 5]})

func out_of_rocks(pos: Vector2, margin := 0.0) -> Vector2:
	for p in patches:
		if p.kind in SOLID and pos.distance_to(p.pos) < p.r + margin:
			pos = p.pos + (pos - p.pos).normalized() * (p.r + margin)
	return pos

func river_x(x: float, y: float) -> float:
	return x + Art.river_offset(y / Art.PX) * Art.PX

func terrain_at(pos: Vector2) -> String:
	for x in rivers:
		if absf(pos.x - river_x(x, pos.y)) < RIVER_HALF:
			return "湖"
	for p in patches:
		if not p.kind in SOLID and pos.distance_to(p.pos) < p.r:
			return p.kind
	return ""

# 走一步: 套用地形速度, 不能穿過岩石
func travel(from: Vector2, motion: Vector2) -> Vector2:
	if over_beast(from):  # 巨獸腳下不受地形影響
		return from + motion
	return out_of_rocks(from + motion * TERRAIN.get(terrain_at(from), 1.0))

func _process(delta: float) -> void:
	var move := Vector2(
		float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	moving = move != Vector2.ZERO
	if move.x != 0:
		face_left = move.x < 0
		facing = "side"
	elif move.y != 0:
		facing = "up" if move.y < 0 else "down"
	step(delta, move.normalized())
	camera.zoom = Vector2.ONE * (BOARD_ZOOM if aboard else FIELD_ZOOM)
	camera.position = beast + Vector2(52, 36) if aboard else (player + (beast + Vector2(60, -40) - player).limit_length(150) * 0.6).round()
	camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)).round() * quake if not aboard else Vector2.ZERO
	quake = move_toward(quake, 0.0, 30.0 * delta)
	update_light()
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
	if selecting:
		if number >= 0 and number < 3:
			choose_hero(HEROES.keys()[number])
	elif not picks.is_empty():
		if number >= 0 and number < 3:
			pick(number)
	elif key == KEY_E:
		if aboard:
			leave()
		else:
			board()
	elif key == KEY_SPACE:
		use_skill()
	elif aboard:
		if number >= 0 and number < 2:
			build(TOWERS.keys()[number])
		elif number >= 2 and number < 5:
			build_house(HOUSES.keys()[number - 2])
		elif key == KEY_F:
			upgrade_fort()
		elif key in [KEY_Z, KEY_X, KEY_C]:
			trade([KEY_Z, KEY_X, KEY_C].find(key))

# 野外那隻小巨獸佔的範圍 (相對巨獸中心)
func footprint() -> Rect2:
	return Rect2(-150, -50, 300, 150)  # 含側板和輪子

func over_beast(pos: Vector2) -> bool:
	return footprint().has_point(pos - beast)

func near_beast() -> bool:
	return Rect2(-230, -110, 470, 310).has_point(player - beast)  # 含側面和腳邊

# 白天靠近巨獸可以爬上去, 身上資源順便入庫
func board() -> void:
	if aboard or night or down > 0 or ended != "" or selecting or not near_beast():
		return
	aboard = true
	deposit()
	board_pos = STAIRS + Vector2(CELL, 0)

func leave() -> void:
	aboard = false
	player = beast + Vector2(0, 180)

func cell_of(pos: Vector2) -> Vector2:
	return Vector2(clampf(roundf(pos.x / CELL), -6, 6), clampf(roundf(pos.y / CELL), -1, 1)) * CELL

# 主堡周圍、樓梯、已經蓋東西的格子不能蓋
func cell_free(cell: Vector2) -> bool:
	if (absf(cell.x) <= CELL and absf(cell.y) <= CELL) or cell == STAIRS:
		return false
	return not (turrets + houses).any(func(b): return b.pos == cell)

func step(delta: float, move: Vector2) -> void:
	if ended != "" or selecting or not picks.is_empty():
		return
	if aboard:  # 建造中, 外面時間暫停
		board_pos = (board_pos + move * 190 * delta).clamp(BACK.position + Vector2.ONE * 8, BACK.end - Vector2.ONE * 8)
		if board_pos.distance_to(STAIRS) < 18:
			leave()
		return
	burst = maxf(0.0, burst - delta)
	for f in floats:
		f.t -= delta
	floats = floats.filter(func(f): return f.t > 0)
	for p in pops:
		p.t -= delta
	pops = pops.filter(func(p): return p.t > 0)
	hit_flash = maxf(0.0, hit_flash - delta)
	for m in monsters:
		m.flash = maxf(0.0, m.get("flash", 0.0) - delta)
		var kb: Vector2 = m.get("kb", Vector2.ZERO)
		if kb != Vector2.ZERO:  # 被打退
			m.pos = travel(m.pos, kb * delta)
			m.kb = kb.move_toward(Vector2.ZERO, 1400 * delta)
	for n in nodes:
		n.shake = maxf(0.0, n.shake - delta)
	if not night:  # 白天巨獸慢慢往前走
		beast.x += PACE * delta
	clock -= delta
	if clock <= 0:
		if night:
			dawn()
			return
		night = true
		clock = NIGHT_LEN
		wave = 0
		wave_cd = 0.0

	if down > 0:
		down -= delta
		if down <= 0:
			hp = max_hp
			player = beast + Vector2(0, 180)
	else:
		player = travel(player, move * speed * delta)
		if terrain_at(player) == "熔岩" and not over_beast(player):
			hp -= 12 * delta
		gather(delta, move)
		if near_beast():
			deposit()

	if night:
		wave_cd -= delta
		if wave_cd <= 0:
			wave_cd = WAVE_EVERY
			wave += 1
			spawn_wave()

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
			if hit_flash <= 0:
				hit_flash = 0.25
				shake(4.0)
				play("hurt", 0.25)
		elif m.pos.distance_to(beast) < 52:
			fort -= 8 * delta
		if terrain_at(m.pos) == "熔岩" and not over_beast(m.pos):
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
		if t.cd <= 0 and shoot(beast + t.pos * SMALL, info.reach, power, info.splash):
			t.cd = info.cd
	run_houses(delta)

func spawn_wave() -> void:
	var side := randf() * TAU  # 每一波從一個方向湧來
	for i in 5 + day * 3 + wave * 2:
		var from := beast + Vector2.from_angle(side + randf_range(-0.7, 0.7)) * randf_range(620, 760)
		monsters.append({"pos": from, "hp": 15.0 + day * 5})

# 站定在資源旁邊就會自己揮斧或鎬
func gather(delta: float, move: Vector2) -> void:
	target_node = null
	if move == Vector2.ZERO:
		for n in nodes:
			if player.distance_to(n.pos) < 60:
				target_node = n
				break
	if target_node == null:
		swing = 0.0
		return
	if swing <= 0:
		swing = SWING
	swing -= delta
	if swing > 0:
		return
	target_node.hits -= 1
	target_node.shake = 0.18
	if target_node.hits <= 0:
		carried[target_node.kind] += target_node.value
		floats.append({"pos": target_node.pos, "text": "+%s %d" % [target_node.kind, target_node.value], "t": 1.2})
		nodes.erase(target_node)
		target_node = null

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
			hurt(m, power, from)
	if splash > 0:
		play("boom", 0.15)
	return true

# from: 攻擊從哪裡來, 怪會往反方向退; 不給就不擊退
func hurt(m: Dictionary, power: float, from = null) -> void:
	m.hp -= power
	if power >= 1.0:  # 士兵和熔岩每格的小傷害不閃不跳字
		m.flash = 0.1
		if floats.size() < 80:
				floats.append({"pos": m.pos + Vector2(randf_range(-14, 14), 30), "text": str(roundi(power)), "t": 0.5, "life": 0.5, "size": 16, "color": Color("ffffff")})
		play("hit")
	if from != null and from != m.pos:
		m.kb = (m.pos - from).normalized() * minf(120.0 + power * 12.0, 420.0)
	if m.hp <= 0:
		gems.append(m.pos)
		monsters.erase(m)
		pops.append({"pos": m.pos, "t": 0.35})
		play("kill", 0.06)
		if m.pos.distance_to(player) < 320:
			shake(1.5)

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
					hurt(m, damage * (0.4 + lv * 0.2), player)
			cds[w] = 0.5
		else:
			var near := monsters.filter(func(m): return player.distance_to(m.pos) < 400)
			near.shuffle()
			for m in near.slice(0, lv):
				shots.append([m.pos + Vector2(0, -300), m.pos])
				hurt(m, damage * 2)
			if not near.is_empty():
				cds[w] = 2.0
				shake(3.0)
				play("zap")

func collect(delta: float) -> void:
	var left: Array = []
	var got := 0
	for g in gems:
		if player.distance_to(g) < magnet:
			g = g.move_toward(player, 400 * delta)
		if player.distance_to(g) < 16:
			got += 1
			play("gem", 0.03)
		else:
			left.append(g)
	gems = left
	gain(got)

func need() -> int:
	return 5 + level * 3  # 怪變多, 經驗需求跟著拉高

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
		play("level", 0.0)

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
	if ended != "" or selecting or aboard or down > 0 or not picks.is_empty() or skill_cd > 0:
		return
	skill_cd = HEROES[hero].cd
	burst = 0.35
	shake(8.0)
	play("boom", 0.0)
	if hero == "獵人":
		for m in monsters.duplicate():
			if player.distance_to(m.pos) < 300:
				shots.append([player, m.pos])
				hurt(m, damage * 2, player)
	elif hero == "蠻兵":
		for m in monsters.duplicate():
			if player.distance_to(m.pos) < 160:
				m.pos = out_of_rocks(m.pos + player.direction_to(m.pos) * 120)
				hurt(m, damage * 3, player)
	else:
		frozen = 4.0

func house_cap() -> int:
	return fort_lv + 1

func build_house(kind: String) -> void:
	var cell := cell_of(board_pos)
	if houses.size() < house_cap() and cell_free(cell) and spend(HOUSES[kind].cost):
		houses.append({"pos": cell, "kind": kind, "cd": 0.0})

func near_merchant() -> bool:
	return aboard and houses.any(func(h): return h.kind == "商人屋" and board_pos.distance_to(h.pos) < 70)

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
			if shoot(beast + h.pos * SMALL, 220, 6):
				h.cd = 0.8
		elif h.kind == "兵營" and soldiers.size() < barracks.size() * SOLDIERS_PER_BARRACKS:
			soldiers.append({"pos": h.pos * SMALL, "home": h.pos * SMALL, "hp": 40.0})  # pos 相對巨獸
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
	if ended != "" or down > 0 or not picks.is_empty() or not aboard:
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
	var cell := cell_of(board_pos)
	if turrets.size() < tower_cap() and cell_free(cell) and spend(TOWERS[kind].cost):
		turrets.append({"pos": cell, "cd": 0.0, "kind": kind})

func fort_max() -> float:
	return 100.0 + fort_lv * 100

func fort_cost() -> Dictionary:
	return {"木": 10 * fort_lv, "石": 6 * fort_lv, "礦": 2 * fort_lv}

func upgrade_fort() -> void:
	if fort_lv < FORT_MAX_LV and spend(fort_cost()):
		fort_lv += 1
		fort = fort_max()  # 升級順便修好

# 天亮: 黑潮退去, 巨獸重新上路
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
	fort = minf(fort_max(), fort + 40)
	new_map(beast)
	var left_behind := gems.size()  # 沒撿的經驗天亮時一起收
	gems = []
	gain(left_behind)

func amounts(d: Dictionary) -> String:
	var parts := PackedStringArray()
	for k in d:
		parts.append("%s%d" % [k, d[k]])
	return " ".join(parts)

func update_hud() -> void:
	var text := "第 %d 天 %s・%s  剩 %d 秒\n主堡 Lv%d  %d/%d\n%s 生命 %d/%d  等級 %d（%d/%d）\n倉庫 %s\n身上 %s" % [
		day, biome().name, ("黑潮 第 %d 波" % wave) if night else "白天", ceili(clock), fort_lv, ceili(fort), fort_max(),
		hero, ceili(max(hp, 0.0)), max_hp, level, xp, need(), amounts(stock), amounts(carried)]
	text += "\n武器"
	for w in weapons:
		text += "  %s Lv%d" % [w, weapons[w]]
	text += "\n空白鍵 %s %s" % [HEROES[hero].skill, "可以用" if skill_cd <= 0 else "%d 秒" % ceili(skill_cd)]
	if not night and not aboard:
		text += "\n堡壘前進中，站在樹石旁不動就會採集"
	if not night and clock < 10:
		text += "\n黑潮快來了，回巨獸旁邊！"
	if down > 0:
		text += "\n倒下了，%d 秒後復活" % ceili(down)
	hud.text = text

	var keys := ""
	if aboard:
		var i := 1
		for id in TOWERS:
			keys += "%d %s（%s） " % [i, id, amounts(TOWERS[id].cost)]
			i += 1
		keys += " 塔 %d/%d\n" % [turrets.size(), tower_cap()]
		for id in HOUSES:
			keys += "%d %s（%s） " % [i, id, amounts(HOUSES[id].cost)]
			i += 1
		keys += " 屋 %d/%d" % [houses.size(), house_cap()]
		if fort_lv < FORT_MAX_LV:
			keys += "\nF 升級主堡（%s）" % amounts(fort_cost())
		keys += "\n走到想蓋的格子按數字。走下樓梯或按 E 回地面（建造中時間暫停）"
		if near_merchant():
			keys += "\n商人：Z 木6換石3  X 石6換礦3  C 礦3治療兼修堡"
	elif night:
		keys = "守住主堡！靠近堡壘會把身上資源入庫"
	else:
		keys = "靠近堡壘按 E 上甲板建造" + ("（現在可以）" if near_beast() else "")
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

# 白天暖、黃昏轉暗、夜晚只靠火光
func darkness() -> float:
	if night:
		return 1.0
	if clock < 8.0:
		return 1.0 - clock / 8.0
	if day > 1 and clock > DAY_LEN - 4.0:
		return (clock - (DAY_LEN - 4.0)) / 4.0
	return 0.0

func update_light() -> void:
	var dark := 0.0 if aboard else darkness()
	var view := get_viewport_rect().size
	var zoom := camera.zoom.x
	var spots := PackedVector4Array()
	var colors := PackedVector3Array()
	var add := func(at: Vector2, radius: float, color: Color, strength: float) -> void:
		var p := (at - camera.position) * zoom + view / 2
		radius *= zoom
		if spots.size() >= 64 or p.x < -radius or p.y < -radius or p.x > view.x + radius or p.y > view.y + radius:
			return
		spots.append(Vector4(p.x, p.y, radius, 0))
		colors.append(Vector3(color.r, color.g, color.b) * strength)
	var flicker := 1.0 + sin(Time.get_ticks_msec() / 90.0) * 0.03
	if dark > 0:
		add.call(beast, 260 * flicker, Color(1.0, 0.7, 0.36), dark)
		if down <= 0:
			add.call(player, 230 * flicker, Color(1.0, 0.78, 0.46), dark * 0.85)
		for t in turrets:
			add.call(beast + t.pos * SMALL, 110, Color(1.0, 0.66, 0.3), dark * 0.7)
		for h in houses:
			add.call(beast + h.pos * SMALL, 100, Color(1.0, 0.72, 0.4), dark * 0.7)
		for lantern in [Vector2(376, -41), Vector2(380, 60)]:  # 車頭燈籠
			add.call(beast + lantern * SMALL, 60, Color(1.0, 0.8, 0.35), dark)
		for g in gems:
			add.call(g, 46, Color(0.3, 1.0, 0.9), dark * 0.6)
		for m in monsters:
			add.call(m.pos, 36, Color(0.3, 0.9, 1.0), dark * 0.35)
	for n in nodes:
		if n.kind == "礦":
			add.call(n.pos + Vector2(0, -30), 120, Color(0.75, 0.35, 1.0), 0.12 + dark * 0.75)
	for p in patches:
		if p.kind == "熔岩":
			add.call(p.pos, 190, Color(1.0, 0.4, 0.12), 0.1 + dark * 0.8)
	var count := spots.size()
	spots.resize(64)
	colors.resize(64)
	var ambient := Color(1.04, 1.0, 0.94).lerp(Color(0.24, 0.26, 0.48), dark)
	if not night and clock < 8.0:
		ambient = ambient.lerp(Color(1.0, 0.62, 0.42), sin(dark * PI) * 0.5)  # 夕陽
	post.set_shader_parameter("ambient", Vector3(ambient.r, ambient.g, ambient.b))
	post.set_shader_parameter("count", count)
	post.set_shader_parameter("lights", spots)
	post.set_shader_parameter("colors", colors)
	post.set_shader_parameter("view", view)
	post.set_shader_parameter("depth_blur", 0.0 if aboard else 1.0)

func draw_water(now: float) -> void:
	var tall := float(Art.RIVER_H * Art.PX)
	var first := floorf((player.y - 800) / tall)
	for x in rivers:
		if absf(x - player.x) > 1000:
			continue
		for i in 5:
			var top := (first + i) * tall
			draw_texture(tex["river"], Vector2(x - Art.RIVER_W * Art.PX / 2.0, top).snapped(Vector2.ONE * Art.PX))
		for i in 26:  # 往下流的水光
			var y := (first * tall) + fposmod(i * 197.0 + now * 55.0, tall * 4)
			var gx := river_x(x, y) + sin(i * 12.9) * 48
			draw_rect(Rect2(Vector2(gx, y).snapped(Vector2.ONE * Art.PX), Vector2(4, 14)), Color(0.82, 1.0, 1.0, 0.35 + 0.25 * sin(now * 3 + i)))
	for p in patches:
		if p.kind == "湖" and p.pos.distance_to(player) < 1100:
			var size: Vector2 = tex["湖"].get_size()
			draw_texture(tex["湖"], (p.pos - size / 2).snapped(Vector2.ONE * Art.PX))
			for i in 9:
				var at: Vector2 = p.pos + Vector2(sin(i * 7.3) * 90, cos(i * 4.1) * 70 + 14)
				draw_rect(Rect2((at + Vector2(sin(now + i) * 6, 0)).snapped(Vector2.ONE * Art.PX), Vector2(16, 2)), Color(0.85, 1.0, 1.0, maxf(0.0, sin(now * 2 + i * 1.7)) * 0.7))

# 空中的花粉和螢火蟲
func draw_motes(now: float) -> void:
	var dark := darkness()
	for i in 46:
		var at := Vector2(fposmod(i * 733.0 + now * (6 + i % 5) - player.x, 1400) - 700, fposmod(i * 419.0 + sin(now * 0.7 + i) * 30 - player.y, 900) - 450)
		var color := Color(1.0, 0.96, 0.75, 0.5).lerp(Color(0.8, 1.0, 0.35, 0.5 + 0.5 * sin(now * 3 + i)), dark)
		draw_rect(Rect2((player + at).snapped(Vector2.ONE * Art.PX), Vector2.ONE * (4 if i % 3 == 0 else 2)), color)

# 置中畫一張像素圖, 位置對齊像素格
func put(id: String, at: Vector2, flip := false, tint := Color.WHITE) -> void:
	var t: Texture2D = tex[id]
	var size := t.get_size()
	var corner := (at - size / 2).snapped(Vector2.ONE * Art.PX)
	draw_texture_rect(t, Rect2(corner, Vector2(-size.x if flip else size.x, size.y)), false, tint)

func bar(at: Vector2, width: float, ratio: float, color: Color) -> void:
	var corner := (at - Vector2(width / 2, 0)).snapped(Vector2.ONE * Art.PX)
	draw_rect(Rect2(corner - Vector2.ONE * 4, Vector2(width + 8, 16)), Color("14101c"))
	draw_rect(Rect2(corner, Vector2(snappedf(width * clampf(ratio, 0, 1), Art.PX), 8)), color)

# 以腳底為準畫 (樹和石頭比人高很多)
func stand(id: String, base: Vector2, alpha := 1.0) -> void:
	var size: Vector2 = tex[id].get_size()
	if alpha > 0 and (id.begins_with("木") or id.begins_with("石") or id.begins_with("礦")):
		shadow(base + Vector2(0, 10), size.x * 0.55)
	draw_texture(tex[id], (base - Vector2(size.x / 2, size.y - 20)).snapped(Vector2.ONE * Art.PX), Color(1, 1, 1, alpha))

func draw_node(n: Dictionary) -> void:
	var jolt := Vector2(sin(n.shake * 90.0) * 6.0, 0)
	var behind: bool = n.kind == "木" and absf(player.x - n.pos.x) < 56 and player.y < n.pos.y - 6 and player.y > n.pos.y - 170
	stand("%s%d" % [n.kind, n.look], n.pos + jolt, 0.45 if behind else 1.0)
	if n.hits < NODES[n.kind].hits:
		bar(n.pos + Vector2(0, 28), 48, float(n.hits) / NODES[n.kind].hits, Color("f4ecd8"))
	if n.shake > 0:  # 木屑和碎石
		var chip := Color("c89a5a") if n.kind == "木" else Color("d0d4e0")
		for i in 7:
			var away: Vector2 = Vector2.from_angle(-PI * (i + 0.5) / 7) * (0.2 - n.shake) * 260
			draw_rect(Rect2((n.pos + away + Vector2(0, -16)).snapped(Vector2.ONE * Art.PX), Vector2.ONE * 6), chip)

# 畫士兵, feet = 腳底位置; depth > 0 代表下半身泡在水裡
func draw_soldier(anim: String, index: int, feet: Vector2, flip := false, depth := 0.0, size := 1.0, tint := Color.WHITE) -> void:
	var f: Array = FRAMES[anim][index]
	var src := Rect2(f[0], f[1], f[2], f[3] - depth / HERO_SCALE)
	# 側面攻擊格含劍, 對齊身體而不是整格中心
	var middle: float = 38.0 if anim == "attack_side" else f[2] / 2.0
	draw_set_transform(feet.snapped(Vector2.ONE * Art.PX), 0, Vector2(-1 if flip else 1, 1) * HERO_SCALE * size)
	draw_texture_rect_region(tex["soldier_png"], Rect2(Vector2(-middle, -f[3]), src.size), src, tint)
	draw_set_transform(Vector2.ZERO)

# [動畫名, 第幾格, 是否左右翻轉]
func hero_pose(now: float) -> Array:
	if not moving and not aboard and target_node == null:
		for m in monsters:
			if player.distance_to(m.pos) < 170:
				var to: Vector2 = m.pos - player
				var swing_anim := "attack_side" if absf(to.x) >= absf(to.y) else ("attack_up" if to.y < 0 else "attack_down")
				return [swing_anim, int(now * 10) % FRAMES[swing_anim].size(), swing_anim == "attack_side" and to.x < 0]
	var anim := ("walk_" if moving else "idle_") + facing
	return [anim, int(now * (10 if moving else 4)) % FRAMES[anim].size(), facing == "side" and face_left]

func draw_hero(now: float) -> void:
	if down > 0:  # 倒地, 停在最後一格
		draw_soldier("die", mini(int((10.0 - down) * 6), 3), player + Vector2(0, 34), face_left)
		return
	var pose := hero_pose(now)
	if not over_beast(player) and terrain_at(player) == "湖":
		draw_soldier(pose[0], pose[1], player + Vector2(0, 52), pose[2], 24)
		for i in 2:
			var grow := fposmod(now * 1.4 + i * 0.5, 1.0)
			draw_set_transform(player + Vector2(0, 30), 0, Vector2(1, 0.4))
			draw_arc(Vector2.ZERO, 18 + grow * 24, 0, TAU, 24, Color(0.85, 1.0, 1.0, 0.8 * (1.0 - grow)), 4)
			draw_set_transform(Vector2.ZERO)
	else:
		shadow(player + Vector2(0, 30), 36)
		draw_soldier(pose[0], pose[1], player + Vector2(0, 34), pose[2], 0.0, 1.0, Color(3.0, 0.6, 0.6) if hit_flash > 0.15 else Color.WHITE)
	if target_node != null:  # 揮工具
		var side := 1.0 if target_node.pos.x >= player.x else -1.0
		var angle := lerpf(-1.9, 0.7, 1.0 - clampf(swing / SWING, 0, 1))
		draw_set_transform(player + Vector2(side * 14, 6), angle * side, Vector2(side, 1))
		var tool: Texture2D = tex["axe" if target_node.kind == "木" else "pickaxe"]
		draw_texture(tool, Vector2(0, -tool.get_size().y))
		draw_set_transform(Vector2.ZERO)
	bar(player + Vector2(0, -52), 40, hp / max_hp, Color("7dff6a"))
	if burst > 0:
		draw_arc(player, (0.35 - burst) * 800, 0, TAU, 40, Color("fff3c0"), 8)
	if "旋斧" in weapons:
		for i in weapons["旋斧"]:
			put("axe", player + Vector2.from_angle(now * 6.7 + TAU * i / weapons["旋斧"]) * axe_reach())

# 地面上的東西依前後順序畫, back = 畫在巨獸後面的那一半
func draw_ground_things(back: bool, now: float) -> void:
	var things: Array = []
	for n in nodes:
		if (n.pos.y < beast.y + 140) == back and absf(n.pos.x - player.x) < 900:
			things.append([n.pos.y, n])
	for p in patches:
		if p.kind in SOLID and (p.pos.y < beast.y + 140) == back and p.pos.distance_to(player) < 1200:
			things.append([p.pos.y - (p.r * 0.2), p])
	if not over_beast(player) and (player.y < beast.y) == back:
		things.append([player.y, null])
	things.sort_custom(func(a, b): return a[0] < b[0])
	for thing in things:
		if thing[1] == null:
			draw_hero(now)
		elif thing[1].kind in SOLID:
			var p: Dictionary = thing[1]
			var id := "岩石" if p.kind == "岩石" else "高台%d" % ((day - 1) % Art.BIOMES.size())
			var size: Vector2 = tex[id].get_size()
			shadow(p.pos + Vector2(14, size.y / 2 - 18), size.x * 0.8)
			draw_texture(tex[id], (p.pos - size / 2).snapped(Vector2.ONE * Art.PX))
		else:
			draw_node(thing[1])

# 物體接地處的柔和暗影
func shadow(at: Vector2, width: float) -> void:
	draw_set_transform(at + Vector2(0, 2), 0, Vector2(1, 0.36))
	draw_circle(Vector2.ZERO, width * 0.68, Color(0, 0, 0, 0.14))
	draw_circle(Vector2.ZERO, width * 0.46, Color(0, 0, 0, 0.2))
	draw_set_transform(Vector2.ZERO)

# 依光的方向把圖形壓扁斜放在地上: 白天太陽在左上, 夜晚背向主堡火光
func cast(id: String, base: Vector2) -> void:
	var dark := darkness()
	var toward := Vector2(0.83, 0.55)
	var length := 0.62
	var alpha := 0.27
	if dark > 0.5:
		var away := base - beast
		if away.length() > 520 or away.length() < 40:
			return
		toward = away.normalized()
		length = 0.4 + away.length() / 520.0
		alpha = 0.4 * (1.0 - away.length() / 520.0)
	var side := Vector2(1, 0) if dark <= 0.5 else toward.orthogonal() * (1.0 if toward.orthogonal().x >= 0 else -1.0)
	var size: Vector2 = tex[id].get_size()
	draw_set_transform_matrix(Transform2D(side, -toward * length, base))
	draw_texture(tex[id], Vector2(-size.x / 2, -size.y + 6), Color(0.02, 0.03, 0.12, alpha))
	draw_set_transform(Vector2.ZERO)

func draw_shadows(now: float) -> void:
	for n in nodes:
		if absf(n.pos.x - player.x) < 800:
			cast("%s%d" % [n.kind, n.look], n.pos + Vector2(0, 14))
	for d in decor:
		if d.id == "bush" and absf(d.pos.x - player.x) < 700:
			cast("bush", d.pos + Vector2(0, 14))
	for m in monsters:
		cast("monster", m.pos + Vector2(0, 22))
	for s_ in soldiers:
		cast("soldier", beast + s_.pos + Vector2(0, 32))
	if down <= 0 and not over_beast(player) and terrain_at(player) != "湖":
		cast(hero, player + Vector2(0, 32))
	if darkness() < 0.5:  # 飄過的雲影
		for i in 6:
			var at := Vector2(fposmod(i * 911.0 + now * 14.0 - player.x, 2200) - 1100, fposmod(i * 577.0 - player.y, 1500) - 750) + player
			draw_set_transform(at, 0, Vector2(1, 0.55))
			for r in [260.0, 205.0, 150.0]:
				draw_circle(Vector2(sin(i * 3.0) * 40, 0), r, Color(0.02, 0.06, 0.16, 0.045))
			draw_set_transform(Vector2.ZERO)

# 龍背上的建造畫面
func draw_scaled(t: Texture2D, at: Vector2, size: float) -> void:
	var wide := t.get_size() * size
	draw_texture_rect(t, Rect2((at - wide / 2).round(), wide), false)

# 主堡大小, 圖檔是照甲板鏡頭 1.5 倍存的
func keep_size() -> Vector2:
	var f: Array = KEEPS[fort_lv - 1]
	return Vector2(f[2], f[3]) / BOARD_ZOOM * KEEP_GROW[fort_lv - 1]

func draw_keep(feet: Vector2) -> void:
	var f: Array = KEEPS[fort_lv - 1]
	var wide := keep_size()
	draw_texture_rect_region(tex["city_png"], Rect2((feet - Vector2(wide.x / 2, wide.y)).round(), wide), Rect2(f[0], f[1], f[2], f[3]))

# feet = 建築底部中央
func draw_building(id: String, feet: Vector2) -> void:  # 圖檔寬高是畫面像素
	var wide: Vector2 = tex[id].get_size() * DECK_BUILD
	draw_texture_rect(tex[id], Rect2((feet - Vector2(wide.x / 2, wide.y)).round(), wide), false)

func draw_fort(size: float, roll: float) -> void:
	var png: Texture2D = tex["fortress_png"]
	draw_set_transform(beast, 0, Vector2.ONE * size)
	draw_texture_rect_region(png, Rect2((Vector2(30, 266) - FORT_MID) * FORT_K, Vector2(1486, 624) * FORT_K), Rect2(30, 266, 1486, 624))
	for w in WHEELS:  # 只轉輪輻, 外圈鐵箍是圓的不用動
		var at: Vector2 = (w - FORT_MID) * FORT_K
		var points := PackedVector2Array()
		var uvs := PackedVector2Array()
		for i in 24:
			var a := TAU * i / 24
			points.append(at + Vector2.from_angle(a + roll) * 54 * FORT_K)
			uvs.append((w + Vector2.from_angle(a) * 54) / png.get_size())
		draw_colored_polygon(points, Color.WHITE, uvs, png)
	draw_set_transform(Vector2.ZERO)

func draw_aboard(now: float) -> void:
	var tile := 192.0 * Art.PX
	var view := Rect2(((beast - Vector2(900, 700)) / tile).floor() * tile, Vector2(tile * 6, tile * 5))
	draw_texture_rect(grounds[(day - 1) % grounds.size()], view, true, Color(0.55, 0.62, 0.7))  # 低處的大地
	draw_fort(1.0, 0.0)
	for x in range(-6, 7):  # 建地格線
		for y in range(-1, 2):
			var cell := Vector2(x, y) * CELL
			if cell_free(cell):
				draw_rect(Rect2(beast + cell - Vector2.ONE * (CELL / 2 - 3), Vector2.ONE * (CELL - 6)), Color(1, 0.96, 0.8, 0.16), false, 2)
	var here := cell_of(board_pos)
	draw_rect(Rect2(beast + here - Vector2.ONE * CELL / 2, Vector2.ONE * CELL), Color(0.55, 1.0, 0.45, 0.8) if cell_free(here) else Color(1.0, 0.45, 0.35, 0.6), false, 4)
	var things: Array = [[0.0, "keep", Vector2.ZERO], [board_pos.y, "hero", board_pos]]
	for t in turrets:
		things.append([t.pos.y, "arrow_tower" if t.kind == "箭塔" else "cannon", t.pos])
	for h in houses:
		things.append([h.pos.y, h.kind, h.pos])
		if h.kind == "商人屋":
			things.append([h.pos.y + 1, "merchant", h.pos + Vector2(30, 6)])
	things.sort_custom(func(a, b): return a[0] < b[0])
	for thing in things:
		var at: Vector2 = beast + thing[2]
		if thing[1] == "keep":
			shadow(at + Vector2(0, 22), keep_size().x)
			draw_keep(at + Vector2(0, 26))
		elif thing[1] == "hero":
			shadow(at + Vector2(0, 14), 18)
			var pose := hero_pose(now)
			draw_soldier(pose[0], pose[1], at + Vector2(0, 15), pose[2], 0.0, DECK_HERO)
		else:
			shadow(at + Vector2(0, 14), 28)
			if thing[1] == "merchant":
				draw_scaled(tex["merchant"], at, DECK_HERO)
			else:
				draw_building(thing[1], at + Vector2(0, 18))

func _draw() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if aboard:
		draw_aboard(now)
		return
	var tile := 192.0 * Art.PX
	var view := Rect2(((player - Vector2(900, 700)) / tile).floor() * tile, Vector2(tile * 6, tile * 5))
	draw_texture_rect(grounds[(day - 1) % grounds.size()], view, true)
	for p in patches:
		if p.kind != "湖" and not p.kind in SOLID:
			draw_texture(tex[p.kind], (p.pos - Vector2.ONE * p.r).snapped(Vector2.ONE * Art.PX))
	draw_water(now)
	draw_shadows(now)
	for d in decor:
		stand(d.id, d.pos)
	draw_ground_things(true, now)
	draw_set_transform(beast + Vector2(20, 105), 0, Vector2(1, 0.2))  # 大地上的影子
	draw_circle(Vector2.ZERO, 215, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO)
	draw_fort(SMALL, beast.x / 23.0)  # 輪子跟著前進距離轉
	var things: Array = [[0.0, "keep", Vector2.ZERO]]
	for t in turrets:
		things.append([t.pos.y, "arrow_tower" if t.kind == "箭塔" else "cannon", t.pos * SMALL])
	for h in houses:
		things.append([h.pos.y, h.kind, h.pos * SMALL])
	things.sort_custom(func(a, b): return a[0] < b[0])
	for thing in things:
		var low := 18.0 if thing[1] == "keep" else 10.0
		draw_building("field_" + thing[1], beast + thing[2] + Vector2(0, low))
	bar(beast + Vector2(0, -60), 60, fort / fort_max(), Color("ffb347"))
	for s_ in soldiers:
		shadow(beast + s_.pos + Vector2(0, 30), 36)
		put("soldier" if int(now * 6) % 2 == 0 else "soldier_walk", beast + s_.pos)
	for g in gems:
		put("gem", g + Vector2(0, sin(now * 5 + g.x) * 3))
	for m in monsters:
		shadow(m.pos + Vector2(0, 18), 36)
		put("monster" if int(now * 5 + m.pos.x / 50) % 2 == 0 else "monster2", m.pos, m.pos.x > beast.x, Color(8, 8, 8) if m.get("flash", 0.0) > 0 else Color.WHITE)
		if frozen > 0:
			draw_rect(Rect2((m.pos - Vector2.ONE * 24).snapped(Vector2.ONE * Art.PX), Vector2.ONE * 48), Color(0.5, 0.85, 1.0, 0.4))
	for s in shots:
		draw_line(s[0], s[1], Color("ffd45e"), 4)
		draw_rect(Rect2(s[1] - Vector2.ONE * 8, Vector2.ONE * 16), Color("fff3c0"))
	for p in pops:  # 碎片往外飛
		var spread: float = (0.35 - p.t) / 0.35
		for i in 8:
			var at: Vector2 = p.pos + Vector2.from_angle(i * TAU / 8 + p.pos.x) * (8 + spread * 46) + Vector2(0, spread * spread * 30)
			var size: float = 10.0 * (1.0 - spread) + 2
			draw_rect(Rect2((at - Vector2.ONE * size / 2).snapped(Vector2.ONE * Art.PX), Vector2.ONE * size), Color("6a3c8e") if i % 2 == 0 else Color("8ff0ff"))
	if over_beast(player):
		draw_hero(now)
	draw_ground_things(false, now)
	for f in floats:
		var life: float = f.get("life", 1.2)
		var size: int = f.get("size", 22)
		var color: Color = f.get("color", Color("fff3c0"))
		color.a = clampf(f.t / life * 2.0, 0.0, 1.0)
		var at: Vector2 = f.pos + Vector2(-size, -60 - (life - f.t) / life * 40)
		draw_string_outline(ThemeDB.fallback_font, at, f.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 6, Color(0.07, 0.05, 0.1, color.a))
		draw_string(ThemeDB.fallback_font, at, f.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
	if night:
		# 黑潮: 巨獸周圍的地面翻起黑浪
		for i in 420:
			var out := 600 + (i % 7) * 26 + 22 * sin(now * 1.7 + i * 2.3)
			var wave_at := beast + Vector2.from_angle(i * TAU / 420 + now * 0.05 + sin(i * 5.1) * 0.03) * out
			var size := Vector2(18 + (i * 13) % 30, 6 + (i * 7) % 10)
			var color := Color(0.1, 0.02, 0.2, 0.5) if i % 11 != 0 else Color(0.55, 0.25, 0.85, 0.35)
			draw_rect(Rect2((wave_at - size / 2).snapped(Vector2.ONE * Art.PX), size), color)
	draw_motes(now)
