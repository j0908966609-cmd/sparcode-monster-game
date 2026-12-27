# 法術快放出來之前的集氣: 光點從四面八方吸過來, 在英雄 (或塔頂) 旁邊凝成一顆越來越大的光球, 放出去的那一下炸開。
# 只有畫面: 看 logic/ 的冷卻還剩多久, 最後 SPAN 秒開始集氣, 不會讓招式變慢, 也不改冷卻和傷害。
# 每一次集氣都重新抽: 光球長相 (漩渦、火苗、晶核)、吸過來的走法 (WAYS)、往哪邊轉、光點多少和快慢。
const D := preload("res://data.gd")
const Atlas := preload("res://view/fx_atlas.gd")
const Art := preload("res://view/fx_art.gd")

const SPAN := 0.55
const POP := 0.26  # 放出去之後炸開多久
const NEAR := 330.0  # 這麼近有怪才集氣 (沒有怪招式不會放)
# 招 -> [光球, 光點用哪個零件, 染什麼色]。+ 是最終形態
const SPELLS := {
	"火環": ["orb_fire", "lick", Color.WHITE], "火環+": ["orb_violet", "lick_violet", Color.WHITE],
	"寒霜": ["orb_ice", "star", Color("cdefff")], "隕石": ["orb_fire", "lick", Color.WHITE], "隕石+": ["orb_blue", "lick_blue", Color.WHITE],
	"連鎖閃電": ["orb_storm", "star", Color("a8ccff")], "落雷": ["orb_gold", "star", Color("ffe27a")], "落雷+": ["orb_violet", "star", Color("d8c0ff")],
	"毒池": ["orb_venom", "bubble", Color.WHITE], "聖光": ["orb_gold", "star", Color("fff0a8")], "旋風": ["orb_wind", "leaf", Color.WHITE],
	"血鐮": ["orb_blood", "blood", Color.WHITE], "震地錘": ["orb_earth", "stone", Color.WHITE],
	"冰霜塔": ["orb_ice", "star", Color("cdefff")], "雷塔": ["orb_violet", "star", Color("d8c0ff")], "雷塔+": ["orb_gold", "star", Color("ffe27a")],
	"毒霧塔": ["orb_venom", "bubble", Color.WHITE], "修補塔": ["orb_wind", "plus", Color("8cff9a")],
}
const WAYS := 6  # 0 繞著捲進來、1 從四面直衝、2 從地上升起來再吸過去、3 一圈一圈縮、4 兩條旋臂、5 從同一側飄過來


class Charge:
	var look: Array = []
	var at := Vector2.ZERO
	var big := false
	var age := 0.0
	var idle := 0.0  # 冷卻好了但沒有放 (沒有目標) 多久了
	var gone := -1.0  # >= 0: 放出去之後幾秒
	var seed := 0.0
	var way := 0
	var turn := 1.0
	var v := 0
	var n := 8
	var far := 50.0


static func start(tag: String, big: bool, last: int) -> Charge:
	var c := Charge.new()
	c.look = SPELLS[tag + "+"] if big and SPELLS.has(tag + "+") else SPELLS[tag]
	c.big = big
	c.seed = randf() * 90.0
	c.way = (last + 1 + randi() % (WAYS - 1)) % WAYS  # 不會連兩次一樣
	c.turn = -1.0 if randf() < 0.5 else 1.0
	c.v = randi() % 3 + (3 if big else 0)
	c.n = randi_range(22, 32) if big else randi_range(10, 15)
	c.far = randf_range(95.0, 135.0) if big else randf_range(55.0, 80.0)
	return c


static func foe_near(sim: Object, at: Vector2, reach: float) -> bool:
	for e in sim.enemies:
		if at.distance_squared_to(e.pos) < reach * reach:
			return true
	return false


static func tick(fx: Object, sim: Object, delta: float) -> void:
	var held: Dictionary = fx.charges
	for c: Charge in held.values():
		c.age += delta
		if c.gone >= 0.0:
			c.gone += delta
	var seen := {}
	for who: int in sim.party():
		var me: Variant = sim if who == 0 else sim.mates[who - 1]
		if me.down > 0.0:
			continue
		var hero: Vector2 = me.hero
		var spells: Array = me.weapons.keys().filter(func(w: String) -> bool: return SPELLS.has(w))
		for i in spells.size():
			var w: String = spells[i]
			var a: float = fx.clock * 1.3 + TAU * i / spells.size()  # 好幾招一起集氣: 光球繞著人慢慢轉, 不疊在一起
			var at: Vector2 = sim.beast + Vector2(0, -152) if w == "聖光" else hero + Vector2(cos(a) * 44.0, sin(a) * 10.0 - 58.0)
			var key := "%d|%s" % [who, w]
			seen[key] = true
			var left: float = me.weapon_cd.get(w, 9.0) / maxf(0.1, me.haste)
			step(fx, sim, key, w, me.evolved.has(w), left, at, hero, w == "聖光" or w == "火環", delta)
	for t in sim.towers:
		if SPELLS.has(t.kind) and t.fire <= 0.0:
			var foot: Vector2 = sim.slot_pos(t.slot)
			var key := "t%d" % t.slot
			seen[key] = true
			step(fx, sim, key, t.kind, t.lv >= D.TOWER_MAX_LV, t.cd, foot + Vector2(0, -44), foot, t.kind == "修補塔", delta)
	for key: String in held.keys():
		var c: Charge = held[key]
		if c.gone > POP or (not seen.has(key) and c.gone < 0.0):
			held.erase(key)


static func step(fx: Object, sim: Object, key: String, tag: String, big: bool, left: float, at: Vector2, foot: Vector2, always: bool, delta: float) -> void:
	var c: Charge = fx.charges.get(key)
	if c != null and c.gone < 0.0:
		c.at = at
		if left > SPAN + 0.05:  # 冷卻重新開始算 = 剛剛放出去了
			c.gone = 0.0
		elif left <= 0.0:
			c.idle += delta
			if c.idle > 0.4:  # 怪跑掉了, 招式沒放: 散掉
				fx.charges.erase(key)
		return
	if left > 0.0 and left <= SPAN and (c == null or c.gone > 0.12) and (always or foe_near(sim, foot, NEAR)):
		c = start(tag, big, fx.last_way.get(key, 0))
		fx.last_way[key] = c.way
		c.at = at
		fx.charges[key] = c


const TONES := {"orb_fire": Color("ffb03a"), "orb_violet": Color("bd7cff"), "orb_ice": Color("86d4ff"), "orb_gold": Color("ffd45e"), "orb_storm": Color("9cc4ff"), "orb_venom": Color("94e044"), "orb_blood": Color("f03a50"), "orb_earth": Color("ffd45e"), "orb_wind": Color("8ae0c4"), "orb_blue": Color("5aa4ff")}
static func tone(c: Charge) -> Color:
	return TONES[c.look[0]]


static func rnd(x: float) -> float:
	return fposmod(sin(x * 12.9898) * 43758.5453, 1.0)


static func draw(fx: Object, g: CanvasItem) -> void:
	for c: Charge in fx.charges.values():
		if c.gone >= 0.0:
			burst(fx, g, c)
			continue
		var u := clampf(c.age / SPAN, 0.0, 1.0)
		var fade := clampf(1.0 - c.idle * 2.5, 0.0, 1.0)
		var shake := Vector2(rnd(floorf(c.age * 30.0) + c.seed) - 0.5, rnd(floorf(c.age * 30.0) * 1.7 + c.seed) - 0.5) * (4.0 if u > 0.7 else 0.0)  # 快滿的時候抖
		if not g is Control:  # 腳下的地被照亮
			fx.haze(g, c.at + Vector2(0, 58), (30.0 + 40.0 * u) * (1.5 if c.big else 1.0), Color(tone(c), 0.3 * u * fade), int(c.seed))
		motes(g, c, u, fade)
		if c.way == 3 or c.big:  # 往裡縮的圈
			for k in (2 if c.big else 1):
				var s := fposmod(c.age / 0.3 + k * 0.5, 1.0)
				fx.ring(g, c.at, c.far * (1.0 - s * 0.85), Color(tone(c), 0.6 * s * fade), 4.0, 1.0, 2.0)
		var frame := mini(5, int(u * 6.0)) if u < 1.0 else 6 + int(c.age * 16.0) % 6
		if u > 0.86:  # 放出來前一刻: 縮成一小顆、亮到發白
			Art.put(g, c.look[0], c.v, 2, c.at + shake, Color.WHITE, c.turn < 0.0)
			Art.put(g, "star", 0, 3, c.at + shake)
			continue
		Art.put(g, c.look[0], c.v, frame, c.at + shake, Color(1, 1, 1, fade), c.turn < 0.0)


static func motes(g: CanvasItem, c: Charge, u: float, fade: float) -> void:
	var id: String = c.look[1]
	var a: Array = Atlas.PIECES[id]
	for i in c.n:
		var key := c.seed + i * 3.7
		var from := floorf(i * 3.0 / c.n) * 0.28 if c.way == 3 else rnd(key) * 0.62
		var k := (u - from) / lerpf(0.3, 0.38, rnd(key + 1.0))
		if k <= 0.0 or k >= 1.0:
			continue
		var turn := rnd(key + 2.0) * TAU
		var far := c.far * lerpf(0.75, 1.15, rnd(key + 3.0))
		var pull := 1.0 - k * k
		var at := Vector2.ZERO
		match c.way:
			0:
				at = Vector2.from_angle(turn + c.turn * k * 2.8) * far * pull
			1:
				at = Vector2.from_angle(turn) * far * pull
			2:
				var low := Vector2((rnd(key + 4.0) - 0.5) * 2.0 * far, 34.0)
				at = low.lerp(Vector2(low.x * 0.7, -30.0), k).lerp(Vector2(low.x * 0.7, -30.0).lerp(Vector2.ZERO, k), k)
			3:
				at = Vector2.from_angle(TAU * i / (c.n / 3.0) + c.seed + floorf(i * 3.0 / c.n) * 0.5) * c.far * pull
			4:
				at = Vector2.from_angle(c.seed + PI * (i % 2) + c.turn * (k * 3.4 + i * 0.12)) * far * pull
			_:
				at = Vector2.from_angle(c.seed + (turn - PI) * 0.22 + c.turn * sin(k * PI) * 0.5) * far * 1.25 * pull
		Art.put(g, id, 1 + int(rnd(key + 5.0) * 7.0) if a[1] > 1 else 0, int(k * a[2]), c.at + at, Color(c.look[2], c.look[2].a * fade * clampf(k * 5.0, 0.0, 1.0)), rnd(key + 6.0) < 0.5)


# 放出去: 光球撐破, 光點往外噴
static func burst(fx: Object, g: CanvasItem, c: Charge) -> void:
	var u := c.gone / POP
	if u >= 1.0:
		return
	var out: float = 1.0 - (1.0 - u) * (1.0 - u)
	var pop: String = c.look[0].replace("orb_", "pop_")  # 每種屬性炸開的樣子不同
	Art.put(g, pop, c.v % 2 + (2 if c.big else 0), int(u * Atlas.PIECES[pop][2]), c.at, Color.WHITE, c.turn < 0.0)
	if c.big:
		Art.put(g, "star", 0, int(u * Atlas.PIECES["star"][2]), c.at)
	for i in c.n / 2 + 2:
		var key := c.seed + i * 5.3
		var at := Vector2.from_angle(TAU * (i + rnd(key)) / (c.n / 2 + 2)) * lerpf(26.0, 60.0 if c.big else 40.0, rnd(key + 1.0)) * out
		Art.put(g, c.look[1], 2 + int(rnd(key + 2.0) * 6.0), int(u * Atlas.PIECES[c.look[1]][2]), c.at + at, Color(c.look[2], 1.0 - u))
