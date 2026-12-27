# 招式打在地上留下的裂縫: 畫在草地上面、怪和人的腳下 (view/fx.gd 的 zones 之前), 裂開 -> 停一下 -> 慢慢合起來。
# 圖有三層 (assets/fx/pixelfx/ground.png): 明暗、土 (染成這張地圖的土色)、縫裡的光 (岩漿、藍火、紫電, 會冷掉)。
# 只有畫面。水面上不裂, 改成一圈漣漪和水花; 靠近岸邊的挑小一點的, 不會裂到水上。
const Atlas := preload("res://view/fx_atlas.gd")
const Art := preload("res://view/fx_art.gd")
const Ground := preload("res://view/ground.gd")
const Wade := preload("res://view/wade.gd")

const MOST := 90  # 最多幾處, 超過就丟最舊的
const SIZES := [46.0, 96.0, 126.0, 172.0]  # crack0 ～ crack3 的半徑
const CLOSE := 0.55  # 最後幾秒合起來
# 土翻起來的顏色: 照每張地圖那條土路 (assets/field/*_path.png) 挑的, 亮一點
const SOIL := {"王國平原": Color(0.86, 0.66, 0.43), "黑潮沼澤": Color(0.6, 0.53, 0.44), "灰燼荒原": Color(0.72, 0.55, 0.42)}
# 哪些招會裂: [占打得到的半徑幾成, 停多久 (秒), 縫裡有沒有光]。+ 是最終形態
const KINDS := {
	"震地錘": [0.85, 1.5, false], "震地錘+": [0.98, 2.6, true], "砲塔": [0.85, 1.2, false], "砲塔+": [1.0, 2.4, true], "隕石": [0.95, 1.4, true], "隕石+": [1.0, 2.6, true],
	"落點": [1.6, 0.9, false], "落雷+": [1.9, 1.6, true], "頭目": [0.8, 3.0, true],
}
# 不會裂, 但會留下一小片一小片痕跡的招: [哪一種, 幾片, 停多久]
const PATCHES := {
	"火環": ["scorch", 9, 1.3], "火環+": ["scorch", 16, 2.0], "寒霜": ["frost", 9, 1.4], "寒霜+": ["frost", 16, 2.2], "修補塔+": ["wet", 3, 1.6], "長矛+": ["wet", 2, 1.8], "冰霜塔+": ["frost", 3, 1.8],
}


class Crack:
	var id := ""
	var v := 0
	var at := Vector2.ZERO
	var age := 0.0
	var life := 1.0
	var flip := false
	var lit := Color.TRANSPARENT  # 縫裡的光: 亮的、深的
	var deep := Color.TRANSPARENT
	var seed := 0.0
	var burn := 0.0  # 燒黑的那一片半徑多大


static func plant(fx: Object, tag: String, big: bool, at: Vector2, r: float) -> void:
	var name := tag + "+" if big else tag
	if PATCHES.has(name) and Art.Sprites.on:
		patches(fx, PATCHES[name], at, r)
		return
	var kind: Array = KINDS.get(name, KINDS.get(tag, []))
	if kind.is_empty() or not Art.Sprites.on:
		return
	var now := Time.get_ticks_msec() / 1000.0
	if Ground.in_water(at.round(), 0.0):  # 打在水上: 漣漪和水花
		for i in 3:
			Wade.waves.append([at + Vector2(randf_range(-0.3, 0.3), randf_range(-0.2, 0.2)) * r, now + i * 0.12, clampf(r / 40.0, 1.0, 3.0) * randf_range(0.7, 1.1), randi() % 4])
		for i in 10:
			fx.emit(fx.SHARD, at + Vector2(randf_range(-0.4, 0.4), 0) * r, Vector2(randf_range(-70, 70), randf_range(-190, -80)), randf_range(0.4, 0.7), randf_range(1.5, 3.0), Color("cdefff") if i % 2 else Color("7cc4e8"))
		return
	var size := 0
	for i in SIZES.size():
		if SIZES[i] <= r * kind[0] * 1.12:
			size = i
	while size > 0 and near_water(at, SIZES[size] * 0.9):
		size -= 1
	var c := Crack.new()
	c.id = "crack%d" % size
	c.v = randi() % int(Atlas.PIECES[c.id][1])
	c.at = at
	c.life = kind[1] * randf_range(0.9, 1.15) + CLOSE
	c.flip = randf() < 0.5
	c.seed = randf() * 100.0
	if tag != "震地錘":
		c.burn = r * 0.95
	if kind[2]:
		var hue: Array = Art.Ult.HUE[tag] if big and Art.Ult.HUE.has(tag) else [Color("ffd45e"), Color("ff5a1a")]
		c.lit = hue[0]
		c.deep = hue[1]
	add(fx, c)
	for i in 3 + size * 3:  # 裂開時從縫裡噴出來的細土
		var p := spot(c, i)
		fx.emit(fx.SHARD, p, (p - at).normalized() * randf_range(10, 60) + Vector2(0, randf_range(-150, -60)), randf_range(0.35, 0.7), randf_range(1.0, 3.0), soil(fx).darkened(randf_range(0.1, 0.45)))


static func add(fx: Object, c: Crack) -> void:
	if fx.marks.size() >= MOST:
		fx.marks.pop_front()
	fx.marks.append(c)


static func patches(fx: Object, kind: Array, at: Vector2, r: float) -> void:
	for i in kind[1]:
		var c := Crack.new()
		c.id = kind[0]
		c.v = randi() % int(Atlas.PIECES[c.id][1])
		c.at = at + Vector2.from_angle(TAU * (i + randf()) / kind[1]) * r * (sqrt(randf_range(0.2, 0.95)) if kind[1] > 1 else 0.0)
		if Ground.in_water(c.at.round(), 0.0):
			continue
		c.age = -randf() * 0.25
		c.life = kind[2] * randf_range(0.8, 1.2)
		c.flip = randf() < 0.5
		c.seed = randf() * 100.0
		add(fx, c)


static func near_water(at: Vector2, r: float) -> bool:
	for i in 8:
		if Ground.in_water((at + Vector2.from_angle(TAU * i / 8.0) * r * Vector2(1, 0.88)).round(), 0.0):
			return true
	return false


static func soil(fx: Object) -> Color:
	var map: String = fx.host.sim.map if fx.host != null and fx.host.sim != null else ""
	return SOIL.get(map, SOIL["王國平原"]) * Color(Ground.soil, 1.0)


# 裂縫上的第 i 個點 (世界座標)
static func spot(c: Crack, i: int) -> Vector2:
	var all: Array = Atlas.SPOTS[c.id][c.v]
	if all.is_empty():
		return c.at
	var k := posmod(i * 7 + int(c.seed), all.size() / 2) * 2
	return c.at + Vector2(-all[k] if c.flip else all[k], all[k + 1])


# 縫裡還多燙 (1 剛裂開 ～ 0 冷掉); 冷的時候忽明忽暗
static func heat(c: Crack) -> float:
	return clampf(1.0 - c.age / (c.life * 0.85), 0.0, 1.0)


static func tick(fx: Object, delta: float) -> void:
	var keep := 0
	for c: Crack in fx.marks:
		c.age += delta
		if c.age >= c.life:
			continue
		fx.marks[keep] = c
		keep += 1
		if c.age < 0.0:
			continue
		if not c.id.begins_with("crack"):
			if c.id == "scorch" and randf() < delta * 1.6:  # 還沒熄的火星
				fx.emit(fx.GLINT, c.at + Vector2(randf_range(-14, 14), randf_range(-10, 10)), Vector2(randf_range(-8, 8), randf_range(-34, -14)), randf_range(0.5, 1.0), randf_range(1.0, 2.2), Color("ffb347") if randf() < 0.5 else Color("ff6a1a"))
			elif c.id == "frost" and randf() < delta * 1.6:  # 霜上閃一下
				fx.spill("star", c.at + Vector2(randf_range(-16, 16), randf_range(-12, 12)), 2 + randi() % 2, Art.FROST)
			continue
		var hot := heat(c)
		if c.lit.a > 0.0 and hot > 0.2 and randf() < delta * (5.0 + 5.0 * c.id.right(1).to_int()) * hot:  # 火星一顆一顆從縫裡飄上來
			fx.emit(fx.GLINT, spot(c, randi() % 50), Vector2(randf_range(-14, 14), randf_range(-60, -24)), randf_range(0.5, 1.1), randf_range(1.0, 2.6), c.lit if randf() < 0.5 else c.deep.lightened(0.25))
		if randf() < delta * (3.0 if c.lit.a > 0.0 else 1.5):  # 縫裡冒出來的一小縷煙
			fx.spill("puff", spot(c, randi() % 50), 2 + randi() % 2, Color(0.5, 0.47, 0.47, 0.45) if c.lit.a > 0.0 else Color(soil(fx), 0.4), Vector2(randf_range(-6, 6), randf_range(-26, -12)))
	fx.marks.resize(keep)


static func draw(fx: Object, g: CanvasItem, only_lit := false) -> void:  # only_lit: 夜色上面再畫一次光
	var tint := soil(fx) if not only_lit else Color.WHITE
	var calm: bool = fx.host != null and fx.host.settings.calm
	for c: Crack in fx.marks:
		if c.age < 0.0:
			continue
		if not c.id.begins_with("crack"):
			if not only_lit:
				Art.put(g, c.id, c.v, 0, c.at, Color(1, 1, 1, minf(clampf(c.age * 6.0, 0.0, 1.0), clampf((c.life - c.age) * 1.8, 0.0, 1.0))), c.flip)
			continue
		var n: int = Atlas.PIECES[c.id][2]
		var left := c.life - c.age
		var f := mini(int(c.age * Atlas.PIECES[c.id][3]), n - 1)
		if left < CLOSE:  # 從外面往裡面合起來
			f = clampi(int(left / CLOSE * n), 0, n - 1)
		var alpha := clampf(left / CLOSE * 1.3, 0.0, 1.0)
		if not only_lit:
			if c.burn > 0.0:
				fx.haze(g, c.at, c.burn, Color(0.05, 0.035, 0.03, 0.42 * alpha), int(c.seed))
			Art.put(g, c.id + "_soil", c.v, f, c.at, Color(tint, alpha), c.flip)
			Art.put(g, c.id, c.v, f, c.at, Color(1, 1, 1, alpha), c.flip)
		var hot := heat(c)
		if c.lit.a <= 0.0 or hot <= 0.02:
			continue
		var beat := 0.0 if calm else 0.14 * sin(c.age * 9.0 + c.seed) * sin(c.age * 23.0)
		var glow := c.deep.darkened(0.35).lerp(c.deep, clampf(hot * 2.2, 0.0, 1.0)).lerp(c.lit, clampf(hot * 1.7 - 0.85 + beat, 0.0, 1.0))
		Art.put(g, c.id + "_lit", c.v, f, c.at, Color(glow, clampf(hot * 2.4, 0.0, 1.0) * alpha * (0.55 if only_lit else 1.0)), c.flip)
