extends RefCounted
# 凱昀 12/25: 世界對玩家有反應, 打過會留下痕跡。只管畫面, 不影響玩法:
# 炸過的地方焦黑、結霜 (天亮後慢慢淡掉); 人走過草叢, 草往旁邊倒再彈回來; 路旁的鳥有人靠近就飛走, 備戰開始時全部飛走

const D := preload("res://data.gd")
const Game := preload("res://game.gd")
const Draw := preload("res://view/draw.gd")
const Ground := preload("res://view/ground.gd")
const Sprites := preload("res://view/sprites.gd")
const Units := preload("res://view/units.gd")
const Camp := preload("res://view/camp.gd")
const Stage := preload("res://view/stage.gd")

# ---- 痕跡 ----
const MOST := 40  # 滿了舊的先不見
const NEAR := 34.0  # 離舊的這麼近就算同一塊, 不要疊成一片黑
const FADE := 14.0  # 天亮後 (白天炸的: 炸完後) 幾秒淡掉
const FROST_LIFE := 7.0
const SCORCH := Color(0.07, 0.05, 0.06, 0.62)
const FROST := Color(0.70, 0.86, 0.96, 0.46)

static var marks: Array = []  # [位置, 半徑, 冰的嗎, 什麼時候開始淡 (秒; INF = 天亮才開始), 哪一種形狀]
static var blobs := {}

# ---- 草 ----
const PUSH := 36.0  # 腳邊這麼近的草會倒
const BEND := 3.0  # 最上面推幾格

static var bent := {}  # 草的位置 -> 現在推幾格 (負的往左)
static var bent_at := 0.0
static var feet: Array[Vector2] = []

# ---- 鳥 ----
const FLOCK_GAP := 1500.0  # 每這麼長的路最多一群, 一個畫面不會有兩群
const SCARE := 105.0
const INK := Color(0.82, 0.77, 0.79)  # 原圖偏藍: 壓成黑灰
const BIRD := 6  # 素材包 tiny_creatures 第 14 排的烏鴉: 展翅的那格, 下一格是停著的

static var birds := {}  # 第幾段路 -> 那一群 [[位置, 停著時朝左嗎, 飛走的時間 (INF = 還停著), 飛的方向]]
static var arts := {}  # 第幾格 -> [展翅, 停著]
static var last_x := 0.0

# ---- 營火 ----
const CAMP_X: Array[float] = [170.0, -190.0, 60.0, -60.0, -260.0, 300.0, -330.0, -400.0, 420.0]  # 停車時營火放在戰車前面哪裡: 前一個有水或會被樹擋住就換下一個, 都不行這次就不點
const CAMP := Rect2(-74, -60, 148, 76)  # 一圈人站的範圍
const SEATS: Array[Vector2] = [Vector2(-42, -14), Vector2(42, -14), Vector2(-56, 14), Vector2(56, 14)]  # 圍著火站, 最多 4 人
const CAMP_SEATS: Array[Vector2] = [Vector2(-34, -40), Vector2(34, -40), Vector2(-66, -48), Vector2(66, -48)]
const CAMP_THINGS := [  # 選路前扎營才有的東西 [圖, 相對營火]
	[{"sheet": "camp_tent", "frame": Vector2i(64, 39), "scale": 1, "offset": Vector2(0, -19)}, Vector2(-128, -46)],
	[{"sheet": "v2_barrels", "frame": Vector2i(48, 48), "scale": 1, "offset": Vector2(0, -24)}, Vector2(120, -52)],
	[{"sheet": "v2_log_fallen", "frame": Vector2i(80, 48), "scale": 1, "offset": Vector2(0, -24)}, Vector2(-84, 22)],
	[{"sheet": "v2_log_fallen", "frame": Vector2i(80, 48), "scale": 1, "offset": Vector2(0, -24), "faces_left": true}, Vector2(84, 22)],
]

static var camp_at := Vector2.INF  # 現在的營火 (INF = 沒有)
static var glow := 0.0  # 出現到幾成
static var glow_at := 0.0


static func reset(g: Game) -> void:
	var back := g.sim.beast.x < last_x - 100.0  # 戰車只會往前走: 往回跳就是新的一局
	last_x = g.sim.beast.x
	if not back:
		return
	marks.clear()
	bent.clear()
	birds.clear()


static func mark(at: Vector2, r: float, frost: bool, now: float) -> void:
	if Ground.in_water(at, 0.0):
		return
	for m: Array in marks:
		if m[2] == frost and (m[0] as Vector2).distance_to(at) < NEAR:
			m[1] = maxf(m[1], r)
			m[3] = now + 1.0 if frost else INF
			return
	if marks.size() >= MOST:
		marks.pop_front()
	marks.append([at, r, frost, now + 1.0 if frost else INF, randi() % 4])


# 畫在地上, 樹、車、人蓋在上面
static func ground(g: Game, now: float) -> void:
	reset(g)
	for m: Array in marks:
		if m[3] == INF and not g.sim.night:
			m[3] = now + 2.0
	marks = marks.filter(func(m: Array) -> bool: return now < m[3] + (FROST_LIFE if m[2] else FADE))
	for m: Array in marks:
		var left: float = 1.0 - clampf((now - m[3]) / (FROST_LIFE if m[2] else FADE), 0.0, 1.0)
		var tex := blob(clampi(roundi(m[1] * 0.42), 9, 30), m[4])
		var c: Color = FROST if m[2] else SCORCH
		g.draw_texture_rect(tex, Rect2(((m[0] as Vector2) / 2.0).round() * 2.0 - tex.get_size(), tex.get_size() * 2.0), false, Color(c, c.a * left))
	for i in off(g):  # 圍著營火的人腳下的影子
		Units.oval(g, camp_at + (CAMP_SEATS if Camp.seated() else SEATS)[i] + Vector2(0, -1), 12.0, 4.0, Color(0, 0, 0, 0.3 * glow))


# 不規則的一片 (半徑 r 格, 壓扁): 中間濃, 邊緣碎成幾格。不用圓的, 才不像貼上去的洞
static func blob(r: int, kind: int) -> Texture2D:
	var key := Vector2i(r, kind)
	if not blobs.has(key):
		var noise := FastNoiseLite.new()
		noise.seed = kind * 31 + 5
		noise.frequency = 0.16
		var img := Image.create(r * 2 + 2, r * 2 + 2, false, Image.FORMAT_RGBA8)
		for y in img.get_height():
			for x in img.get_width():
				var far := Vector2((x - r) / float(r), (y - r) / (r * 0.52)).length() + noise.get_noise_2d(x, y * 1.6) * 0.75
				if far < 0.86:
					img.set_pixel(x, y, Color(1, 1, 1, 1.0 if far < 0.36 else 0.62 if far < 0.64 else 0.32))
		blobs[key] = Sprites.crisp(ImageTexture.create_from_image(img))
	return blobs[key]


# ---- 營火 ----

# 備戰和天亮整頓時戰車停著: 旁邊點起營火, 這一局救回來坐在車上的人下來圍著火。入夜和出發前收起來。
# 和樹一樣放進 Draw.tall, 前後順序和 2.5D 的光、影子都照那邊的做
static func camp(g: Game) -> void:
	var sim := g.sim
	var now := Time.get_ticks_msec() / 1000.0
	var up: bool = Sprites.on and g.started and sim.resting() != ""
	glow = move_toward(glow, 1.0 if up else 0.0, clampf(now - glow_at, 0.0, 0.1) / 0.6)
	glow_at = now
	if glow <= 0.0:
		camp_at = Vector2.INF
		return
	var fire := {"sheet": "camp_fire", "frame": Vector2i(48, 48), "frames": 6, "scale": 1, "offset": Vector2(0, -24), "f": floori(now * 9.0) % 6}
	if camp_at == Vector2.INF and up:
		for k in CAMP_X.size() * 2:
			var at := (sim.beast + Vector2(CAMP_X[k / 2], 230.0 + 55.0 * (k % 2))).round()
			var room := Rect2(at + CAMP.position, CAMP.size)
			if not Ground.in_water(at, 70.0) and Draw.tall.values().all(func(t: Array) -> bool: return Sprites.dims(t[2]).y < 50.0 or not Draw.box_of(t[2], t[1]).intersects(room)):
				camp_at = Sprites.snug(fire, at)
				break
	if camp_at == Vector2.INF or not Sprites.textures.has(fire.sheet):
		return
	var tint := Color(1, 1, 1, glow)
	var resting := Camp.seated()
	var spots := SEATS
	if resting:  # D-069 提議中: 選路前扎營, 多了帳篷和坐的木頭, 坐車的人讓到火的後面
		glow = 1.0
		tint = Color.WHITE
		spots = CAMP_SEATS
		if Camp.stage == "out":
			fire = {"sheet": "v2_campfire_out", "frame": Vector2i(48, 48), "scale": 1, "offset": Vector2(0, -24)}
		for p: Array in CAMP_THINGS:
			var at: Vector2 = camp_at + p[1]
			Draw.tall["camp%s" % p[1]] = [at.y, at, p[0], tint, Callable()]
	var puffs := Camp.smoke.bind(g) if Camp.stage == "out" else Draw.embers.bind(g, camp_at + Vector2(0, -34), now, 0) if resting else Callable()
	Draw.tall["camp"] = [camp_at.y, camp_at, fire, tint, puffs]
	for i in mini(sim.riders.size(), SEATS.size()):
		var who := Sprites.pick(Sprites.PEOPLE, sim.riders[i] if Sprites.PEOPLE.has(sim.riders[i]) else "國民")
		if who.is_empty():
			continue
		var at := camp_at + spots[i]
		Draw.tall["camp%d" % i] = [at.y, at, who.merged({"offset": Vector2(0, -24), "faces_left": spots[i].x > 0.0}), tint, Callable()]


# 幾個人下車圍著火了 (他們不再畫在車上, view/beast.gd)
static func off(g: Game) -> int:
	return mini(g.sim.riders.size(), SEATS.size()) if camp_at != Vector2.INF else 0


# ---- 草 ----

static func walk(g: Game, now: float) -> void:
	feet.clear()
	if g.settings.calm:
		bent.clear()
		return
	for who in g.sim.party():
		var at: Vector2 = g.sim.hero if who == 0 else g.sim.mates[who - 1].hero
		if (g.sim.down if who == 0 else g.sim.mates[who - 1].down) <= 0.0:
			feet.append(at + Vector2(0, 16))
	var dt := clampf(now - bent_at, 0.0, 0.1)
	bent_at = now
	for at: Vector2 in bent.keys():  # 沒有人了: 半秒彈回來
		bent[at] = move_toward(bent[at], 0.0, dt * BEND / 0.5)
		if bent[at] == 0.0:
			bent.erase(at)


# 這叢草現在往旁邊推幾格 (0 = 沒有人在旁邊)
static func lean(at: Vector2, foot: float) -> float:
	for p in feet:
		var d := Vector2(at.x - p.x, (foot - p.y) * 1.6)
		if absf(d.x) < PUSH and d.length() < PUSH:
			var want := (1.0 if d.x >= 0.0 else -1.0) * BEND * minf(1.0, 2.2 * (1.0 - d.length() / PUSH))
			if absf(want) > absf(bent.get(at, 0.0)):
				bent[at] = want
	return bent.get(at, 0.0)


# 草根不動, 越上面推越多, 一次推整格
static func put_bent(g: Game, img: Dictionary, at: Vector2, tint: Color, by: float) -> void:
	var tex: Texture2D = Sprites.textures[img.sheet]
	var src := Sprites.region(img)
	var size := Sprites.dims(img)
	var corner: Vector2 = (at + img.get("offset", Vector2.ZERO)).round() - (size / 2.0).round()
	var k := size.y / src.size.y
	var row := 2.0 / k  # 畫面上一格 = 2
	var y := 0.0
	while y < src.size.y:
		var push := roundf(by * (1.0 - y / src.size.y)) * 2.0
		g.draw_texture_rect_region(tex, Rect2(corner + Vector2(push, y * k), Vector2(size.x, row * k)), Rect2(src.position + Vector2(0, y), Vector2(src.size.x, row)), tint * img.get("tint", Color.WHITE))
		y += row


# ---- 鳥 ----

# sky: 飛起來的 (畫在人和樹上面); 不然是停在地上的
static func flocks(g: Game, now: float, seen: Rect2, sky: bool) -> void:
	var cell := BIRD
	if not Sprites.on or not Sprites.textures.has("creatures"):
		return
	if not arts.has(cell):
		arts[cell] = [art(cell), art(cell + 1)]
	var gone: bool = g.sim.night or g.sim.clock <= 0.0  # 備戰開始: 全部飛走
	if not sky and not gone:
		for i in range(floori(seen.position.x / FLOCK_GAP), floori(seen.end.x / FLOCK_GAP) + 1):
			if not birds.has(i):
				birds[i] = flock(g, i)
	for i: int in birds:
		for b: Array in birds[i]:
			if b[2] == INF:
				if not sky:
					var why := scare(g, b[0], gone)
					if why != Vector2.INF:
						for o: Array in birds[i]:  # 一隻飛, 整群跟著飛
							if o[2] == INF:
								o[2] = now + randf() * 0.35
								o[3] = Vector2(signf(o[0].x - why.x + 0.01) * randf_range(120, 190), randf_range(-150, -95))
					elif seen.has_point(b[0]):
						perch(g, b, cell, now)
			elif sky == (now >= b[2]) and (not sky or now - b[2] < 5.0):
				if sky:
					fly(g, b, cell, now - b[2])
				else:
					perch(g, b, cell, now)


static func flock(g: Game, i: int) -> Array:
	var out: Array = []
	var h := absi(hash(Vector2i(i, 77)))
	if h % 3 == 0:  # 三段路有兩段有
		return out
	var mid := Vector2((i + 0.25 + 0.5 * float(h / 3 % 97) / 97.0) * FLOCK_GAP, g.sim.beast.y + 75.0 + (1.0 if h / 7 % 2 == 0 else -1.0) * (130.0 + h / 11 % 90))
	for k in 3 + h / 5 % 3:
		var at := (mid + Vector2(k * 34 - 60 + h / (k + 2) % 17, (h / (k * 3 + 5)) % 46 - 23)).round()
		if not Ground.in_water(at, 20.0):
			out.append([at, h / (k + 13) % 2 == 0, INF, Vector2.ZERO])
	return out


# 誰靠太近 (回傳那個位置), 沒有就 INF
static func scare(g: Game, at: Vector2, gone: bool) -> Vector2:
	if gone:
		return g.sim.beast
	for p in feet if not feet.is_empty() else [g.sim.hero]:
		if p.distance_to(at) < SCARE:
			return p
	return g.sim.beast if g.sim.beast.distance_to(at) < SCARE * 1.7 else Vector2.INF


# 停著: 大多不動, 偶爾低頭啄一下 (整隻往前一格、往下一格), 每隻時間錯開
static func perch(g: Game, b: Array, cell: int, now: float) -> void:
	var at: Vector2 = b[0]
	var beat := fposmod(now * 0.23 + at.x * 0.37, 1.0)
	var peck := Vector2((-2.0 if b[1] else 2.0), 2.0) if beat < 0.05 or beat > 0.09 and beat < 0.14 else Vector2.ZERO
	var tex: Texture2D = arts[cell][1]
	var size := tex.get_size() * 2.0
	Units.oval(g, at, 8.0, 3.0, Color(0.03, 0.05, 0.12, 0.32))
	g.draw_texture_rect(tex, Rect2(at - Vector2(size.x / 2.0, size.y - 2.0) + peck, Vector2(-size.x if b[1] else size.x, size.y)), false, INK)


static func fly(g: Game, b: Array, cell: int, age: float) -> void:
	var on: Vector2 = b[0] + Vector2(b[3].x, 0) * (age + age * age * 0.5)
	var up := absf(b[3].y) * age * (1.0 + age * 0.3)
	var tex: Texture2D = arts[cell][0 if fposmod(age * 7.0 + b[0].x, 1.0) < 0.55 else 1]
	var size := tex.get_size() * 2.0
	var a := clampf(5.0 - age, 0.0, 1.0)
	if up < 260.0:
		Units.oval(g, on, 7.0, 3.0, Color(0.03, 0.05, 0.12, 0.25 * (1.0 - up / 260.0)))
	g.draw_texture_rect(tex, Rect2(((on - Vector2(0, up)) / 2.0).round() * 2.0 - Vector2(size.x / 2.0, size.y - 2.0), Vector2(-size.x if b[3].x < 0.0 else size.x, size.y)), false, Color(INK, a))


# 素材包的框是兩格粗, 我們的東西是一格: 削掉最外面一圈, 鳥也小一點
static func art(cell: int) -> Texture2D:
	var src: Image = (load(Sprites.SHEETS["creatures"]) as Texture2D).get_image()
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	if src == null or src.is_empty():
		return ImageTexture.create_from_image(img)
	src.convert(Image.FORMAT_RGBA8)
	var from := Vector2i(cell, 13) * 16
	var solid := func(p: Vector2i) -> bool: return Rect2i(0, 0, 16, 16).has_point(p) and src.get_pixelv(from + p).a > 0.5
	for y in 16:
		for x in 16:
			var p := Vector2i(x, y)
			if [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].all(func(d: Vector2i) -> bool: return solid.call(p + d)) and solid.call(p):
				img.set_pixelv(p, src.get_pixelv(from + p))
	var used := img.get_used_rect()
	return Sprites.crisp(ImageTexture.create_from_image(img.get_region(used) if used.has_area() else img))
