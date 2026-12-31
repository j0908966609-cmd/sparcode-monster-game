extends RefCounted
# 2.5D: 石頭地兩側的岩壁, 走在路上像在山谷裡。形狀是小方塊堆的 (assets/voxel/make_cliff.py), 4 座輪流用。
# 顏色是一張圖, 記進 Draw.tall 和人、怪、樹照腳底排前後 (人走到後面會挖半透明的圈); 立體的形狀另外放進 view/stage.gd 的 3D 世界, 負責影子、明暗、夜裡的燈光和水裡的倒影。
# 位置只看路、河、zone() 和當時的晶簇, 決定一次就記著, 不會走一走冒出來或不見。腳底佔的方框記進 Draw.walls, 英雄撞到會被擋住 (logic/collide.gd)

const Game := preload("res://game.gd")
const Draw := preload("res://view/draw.gd")
const Stage := preload("res://view/stage.gd")
const Sprites := preload("res://view/sprites.gd")
const Ground := preload("res://view/ground.gd")
const Season := preload("res://view/season.gd")
const Units := preload("res://view/units.gd")
const Items := preload("res://view/items.gd")
const Enemies := preload("res://logic/enemies.gd")

const ART := preload("res://assets/voxel/cliff.png")
const NOR := preload("res://assets/voxel/cliff_n.png")
const LOW := preload("res://assets/voxel/cliff_h.png")
const CELL := Vector2i(160, 110)  # 一座的圖幾格 (一格 2 個世界單位)
const BLOCK := 4  # 投影子的形狀粗一點: 4 格一塊
const HALF: Array[float] = [156.0, 118.0, 86.0, 148.0]  # 每一座的一半寬 (世界單位)
const HIGH: Array[float] = [126.0, 100.0, 122.0, 76.0]  # 岩壁多高
const DEEP: Array[float] = [88.0, 80.0, 68.0, 76.0]  # 岩壁多厚
const GAP := 290.0  # 沿著路每這麼長, 上下各最多一座: 比一座寬一點, 山谷裡才會連成一片
const ROAD := 300.0  # 離路中線至少這麼遠
const AHEAD := 1500.0  # 英雄前方這麼遠以內的才決定: 晶簇已經長好了 (logic/gather.gd 的 GROW_PAST)

# 白天受光: 和 stage.gd 的 DAY_BOARD 一樣的意思, 只是照方塊的面算
const DAY := """
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
uniform sampler2D nor : filter_nearest;
uniform vec4 box;
uniform int frame = 0;
varying vec3 own_at;
varying vec3 face;
void vertex() { own_at = VERTEX; }
void fragment() {
	ivec2 q = ivec2(floor(vec2(own_at.x, own_at.z - own_at.y) - box.xy));
	if (q.x < 0 || q.y < 0 || q.x >= int(box.z) || q.y >= int(box.w)) { discard; }
	vec4 c = texelFetch(nor, q + ivec2(frame * int(box.z), 0), 0);
	if (c.a < 0.5) { discard; }
	face = normalize(c.xyz * 2.0 - 1.0);
	ALBEDO = vec3(1.0);
}
void light() {
	vec3 to = normalize((INV_VIEW_MATRIX * vec4(LIGHT, 0.0)).xyz);
	DIFFUSE_LIGHT += vec3(clamp(0.5 + (dot(face, to) - dot(vec3(0.0, 0.243, 0.970), to)) * 0.6, 0.0, 1.0), ATTENUATION, 1.0);
}
"""


# 一種岩壁: 同一個形狀四份 (投影子、白天受光、夜裡受光、水裡的倒影), 一次畫完
class Kind:
	var mm := MultiMesh.new()
	var nodes: Array[MultiMeshInstance3D] = []

	func _init(stage: Stage, n: int, shape: Mesh, codes: Array) -> void:
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = shape
		for i in codes.size():
			var node := MultiMeshInstance3D.new()
			node.multimesh = mm
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if i == 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.layers = [Stage.SOLID, Stage.DAY, Stage.LIT, 1][i]
			if codes[i] != null:
				var mat := ShaderMaterial.new()
				mat.shader = codes[i]
				mat.set_shader_parameter("tex", ART)
				mat.set_shader_parameter("nor", NOR)
				mat.set_shader_parameter("box", Vector4(-CELL.x / 2.0, -CELL.y, CELL.x, CELL.y))
				mat.set_shader_parameter("frame", n)
				mat.set_shader_parameter("list", stage.light_list)
				node.material_override = mat
			(stage.below if i == 3 else stage.sun.get_parent()).add_child(node)
			nodes.append(node)


static var kinds: Array[Kind] = []
static var home := 0  # 上面那些放在哪一個 stage 裡
static var alpha: Image  # 哪幾格有岩壁
static var grass := Color.WHITE  # 上面的草現在染成什麼顏色
static var known := {}  # Vector2i(第幾段, 上下) -> [決定時的 zone, 位置 (INF = 沒有), 哪一座]
static var books := {}  # known_for -> known
static var known_for := []  # 記的時候是哪一局、哪張地圖、路在哪
static var shown: Array = []  # 現在 3D 世界裡放著哪幾座


# 照 cliff_h.png 的高度堆成方塊: 每一塊的頂和比旁邊高出來的四面
static func shape(n: int) -> ArrayMesh:
	var low := LOW.get_image()
	var w := CELL.x / BLOCK
	var d := low.get_height()
	var tall := func(x: int, z: int) -> float:
		return low.get_pixel(n * w + x, z).r8 if x >= 0 and x < w and z >= 0 and z < d else 0.0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var quad := func(a: Vector3, b: Vector3, c: Vector3, e: Vector3) -> void:
		for p: Vector3 in [a, b, c, a, c, e]:
			st.add_vertex(p * BLOCK + Vector3(-CELL.x / 2.0, 0, -d * BLOCK))
	for x in w:
		for z in d:
			var h: float = tall.call(x, z) / BLOCK
			if h <= 0.0:
				continue
			quad.call(Vector3(x, h, z), Vector3(x + 1, h, z), Vector3(x + 1, h, z + 1), Vector3(x, h, z + 1))
			for s: Array in [[0, 1, Vector3(0, 0, 1), Vector3(1, 0, 1)], [0, -1, Vector3(1, 0, 0), Vector3(0, 0, 0)], [1, 0, Vector3(1, 0, 1), Vector3(1, 0, 0)], [-1, 0, Vector3(0, 0, 0), Vector3(0, 0, 1)]]:
				var next: float = tall.call(x + s[0], z + s[1]) / BLOCK
				if next < h:
					var a: Vector3 = Vector3(x, 0, z) + s[2]
					var b: Vector3 = Vector3(x, 0, z) + s[3]
					quad.call(Vector3(a.x, h, a.z), Vector3(b.x, h, b.z), Vector3(b.x, next, b.z), Vector3(a.x, next, a.z))
	st.generate_normals()
	return st.commit()


# 草跟著地圖的顏色 (荒原是枯的), 石頭不染
static var worn := Season.SUMMER  # 岩壁上的草是哪一季


static func dye(tint: Color) -> void:
	grass = tint
	worn = Season.now
	var img := ART.get_image()
	if tint != Color.WHITE or worn != Season.SUMMER:
		for x in img.get_width():
			for y in img.get_height():
				var c := img.get_pixel(x, y)
				if c.g > c.r and c.g > c.b * 1.5:
					img.set_pixel(x, y, (c if worn == Season.SUMMER else Season.grass(c)) * tint)
	Sprites.textures["cliff"] = Sprites.crisp(ImageTexture.create_from_image(img))


static func setup(stage: Stage) -> void:
	home = stage.get_instance_id()
	dye(Color.WHITE)
	alpha = ART.get_image()
	var day := Shader.new()
	day.code = DAY
	var night := Shader.new()
	night.code = Stage.GLOW + Stage.Actor.GLOW_MODEL + Stage.GLOW_LIGHT
	var plain := Shader.new()
	plain.code = Stage.Actor.LOOK.substr(0, Stage.Actor.LOOK.find("void light()")).replace("ambient_light_disabled, specular_disabled", "unshaded")
	kinds.clear()
	shown.clear()
	for n in HALF.size():
		kinds.append(Kind.new(stage, n, shape(n), [null, day, night, plain]))


# 第 cx 段、路的上面 (-1) 或下面 (1) 有沒有岩壁: [決定時的 zone, 腳底中間, 哪一座]
static func at(g: Game, cx: int, side: int, road: float) -> Array:
	var h := absi(hash(Vector2i(cx * 2 + (side + 1) / 2, 97)))
	var x := (cx + 0.5 + 0.16 * (float(h / 100 % 97) / 97.0 - 0.5)) * GAP
	var z := Draw.zone(Vector2(x, road + side * ROAD))
	var key := Vector2i(cx, side)
	var old: Array = known.get(key, [])
	if not old.is_empty() and is_equal_approx(old[0], z):
		return old
	var out := [z, Vector2.INF, 0]
	# 越深的石頭地越多: 剛進石頭地偶爾一座, 山谷裡幾乎連在一起
	# 每三段空一段: 岩壁擋人 (D-089 提議中), 要留路走到後面去
	if posmod(cx + maxi(side, 0), 3) != 0 and z < Draw.ROCKY and h % 100 < 10.0 + clampf((-0.27 - z) * 400.0, 0.0, 85.0):
		for i in 24:  # 有晶簇、水擋著就換地方試: 往左右挪、往外退, 再換別種形狀
			var n := posmod(cx + side + i / 8, HALF.size())  # 輪流: 旁邊那座不會長得一樣
			if side > 0 and n == 2:  # 下面那排擋在人的前面: 不用最高最窄的
				n = 0
			var foot := road + side * (ROAD + i / 2 % 4 * 45.0 + 20.0 * float(h / 700 % 89) / 89.0) + (DEEP[n] + HIGH[n] * 0.4 if side > 0 else 0.0)
			var p := (Vector2(x + (i % 2) * (70.0 if h / 5 % 2 == 0 else -70.0), foot) / 2.0).round() * 2.0
			if fits(g, p, n, road):
				out = [z, p, n]
				break
	known[key] = out
	return out


# 岩壁在畫面上佔的方框
static func box(p: Vector2, n: int) -> Rect2:
	return Rect2(p.x - HALF[n], p.y - DEEP[n] - HIGH[n], HALF[n] * 2.0, DEEP[n] + HIGH[n])


# 換地圖的路上: 岩壁不放在正在彎的那一段
static func stays(s: Draw.Sim, old: bool, c: Array) -> bool:
	if s.was.is_empty():
		return true
	var r := box(c[1], c[2])
	return r.end.x < s.bend.x if old else r.position.x > s.bend.y


static func fits(g: Game, p: Vector2, n: int, road: float) -> bool:
	var r := box(p, n)
	for k in 3:
		if Ground.in_water(Vector2(p.x + (k - 1) * HALF[n], p.y - DEEP[n] / 2.0).round(), 120.0 if k == 1 else 60.0):
			return false
	for c: Vector2 in Draw.chopped(g):  # 可以採的晶簇、樹、石頭 (採掉的也記著)
		if r.grow(16.0).has_point(c):
			return false
	for c: Dictionary in g.sim.sites:
		if r.grow(90.0).has_point(c.pos):
			return false
	if g.sim.mud.any(func(m: Vector2) -> bool: return r.grow(60.0).has_point(m)):
		return false
	if g.sim.map == Sprites.MIX_MAP:
		var c := floori(p.x / Sprites.BUILDING_GAP)
		for b in [c - 1, c, c + 1]:
			if r.grow(100.0).has_point(Draw.building_at(b, road)):
				return false
	return true


# 換成這一局、這張地圖、這條路記的那一本 (換地圖的路上兩本輪流用)
static func open(g: Game, road: float) -> void:
	var now := [g.sim.get_instance_id(), g.sim.map, g.sim.node, road]
	if known_for == now:
		return
	books[known_for] = known
	if books.size() > 4 and not books.has(now):
		books.clear()
	known_for = now
	known = books.get(now, {})


# 在其他裝飾之前先佔位置 (Draw.decor 開頭叫)。範圍比畫面大很多: 森林一片很寬, 遠的岩壁晚一步才佔, 看得到的樹會跟著換位置
static func place(g: Game, view: Rect2) -> void:
	if Stage.live == null:
		return
	var road := g.sim.beast.y + 75.0
	open(g, road)
	for cx in range(floori((view.position.x - 1700.0) / GAP), ceili(minf(view.end.x + 1700.0, g.sim.hero.x + AHEAD) / GAP)):
		for side in [-1, 1]:
			var c := at(g, cx, side, road)
			if c[1] != Vector2.INF:
				if not stays(g.sim, g.sim.map == g.sim.was.get("map") and g.sim.node == g.sim.was.get("node"), c):
					continue
				Draw.take(box(c[1], c[2]).grow(-10.0))
				var wide := HALF[c[2]] * 0.94
				Draw.walls["岩壁%d,%d" % [cx, side]] = Rect2(c[1].x - wide, c[1].y - DEEP[c[2]] * 0.92, wide * 2.0, DEEP[c[2]] * 0.92)


# 看得到的岩壁: 圖記進 Draw.tall, 形狀放進 3D 世界 (Draw.world 在板子都放好之後叫)
static func show(g: Game) -> void:
	var stage: Stage = Stage.live
	if home != stage.get_instance_id():
		setup(stage)
	var list := []
	for eye: Stage.Eye in stage.eyes:
		var near := eye.box.grow(260.0)  # 畫面外的影子也會伸進來
		if not eye.box.has_area():
			continue
		for part: Array in Draw.sides(g.sim, near):
			var keep := Draw.enter(g.sim, part[0])
			open(g, g.sim.beast.y + 75.0)
			Draw.leave(g.sim, keep)
			for cx in range(floori(near.position.x / GAP), ceili(near.end.x / GAP)):
				for side in [-1, 1]:
					var c: Array = known.get(Vector2i(cx, side), [])
					if not c.is_empty() and c[1] != Vector2.INF and not list.has(c) and box(c[1], c[2]).intersects(near) and stays(g.sim, part[0], c):
						list.append(c)
	var keep := Draw.enter(g.sim, not g.sim.was.is_empty() and g.camera.position.x < g.sim.seam + Ground.BLEND / 2.0)
	Ground.use(g.sim)
	if grass != Ground.plants(g.sim.map) or worn != Season.now:
		dye(Ground.plants(g.sim.map))
	Draw.leave(g.sim, keep)
	for c: Array in list:
		var p: Vector2 = c[1]
		var img := {"sheet": "cliff", "frame": CELL, "frames": HALF.size(), "f": c[2], "scale": 2}
		Draw.tall["cliff%d,%d" % [p.x, p.y]] = [p.y, p - Vector2(0, CELL.y), img, Color.WHITE, peek.bind(g, p, c[2])]
	if list == shown:
		return
	shown = list
	for n in kinds.size():
		var mine := list.filter(func(c: Array) -> bool: return c[2] == n)
		var mm := kinds[n].mm
		mm.instance_count = mine.size()
		for i in mine.size():
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(2.0, 2.0 * Stage.K, 2.0 * Stage.K) / Stage.U), Stage.place(mine[i][1])))


# 走到岩壁後面的怪和東西: 和猛獁一樣透出來, 才知道那裡有怪、有東西可以撿
static func peek(g: Game, p: Vector2, n: int) -> void:
	var r := box(p, n)
	var now := Time.get_ticks_msec() / 1000.0
	var hid := func(q: Vector2) -> bool:
		if not r.has_point(q):
			return false
		var c := Vector2i(((q - p) / 2.0).floor()) + Vector2i(CELL.x / 2, CELL.y)
		return Rect2i(Vector2i.ZERO, CELL).has_point(c) and alpha.get_pixel(c.x + n * CELL.x, c.y).a > 0.5
	Units.ghost = true
	for e in g.sim.enemies:
		if hid.call(e.pos) and Units.feet_y(e) < p.y and not Enemies.burrowed(g.sim, e):
			Units.enemy(g, e, r)
	Units.ghost = false
	Items.orbs(g, now, r)
	for c: Vector2 in g.sim.chests:
		if hid.call(c):
			Items.chest(g, c, now)
	for c: Dictionary in g.sim.pickups:
		if hid.call(c.pos):
			Items.pickup(g, c, now)
