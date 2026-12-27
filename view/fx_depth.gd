extends RefCounted
# 特效和戰車、巨獸、樹、人的前後 (沙子軒 12/27: 特效不要直接疊在巨獸上, 在後面要被擋住, 在前面才蓋上去)。
# 照腳底在哪一排: 戰車後面的先畫 (back), 其他的一排一排 (rows) 交給 Draw.depth 和怪、樹、巨獸一起排。
# 打在甲板上的 (中心在車身裡) 蓋在車上; 打在地上、伸進車底的被車擋住。只管畫面
const D := preload("res://data.gd")
const Game := preload("res://game.gd")
const Draw := preload("res://view/draw.gd")
const Art := preload("res://view/fx_art.gd")

enum {PROPS, PROP, HAND, SHOT, BOLT}
const ROW := 12.0  # 每這麼高算同一排
const RAIL := 22.0  # 戰車的圖比車身往上多出多少 (後面的欄杆; 五級都一樣)
const WHEEL := 20.0  # 往下多出多少 (輪子)
const NEAR := 90.0  # 離車這麼遠以內才要分前後 (最大的零件一半寬)
const REACH := 70.0  # 站在圖的上緣再往上這麼遠: 再大的零件也碰不到車, 照平常和樹、怪一起排
const HIDE := Rect2(286, -130, 310, 250)  # 巨獸的圖擋住哪一塊 (相對巨獸位置)
const BEAST_FEET := 120.0  # 巨獸腳底 (Actor.GROUND + Actor.FEET)
const FLAT := ["火環", "寒霜", "聖光", "落雷", "震地錘", "升級", "寶箱", "蓋塔", ""]  # 底下那一層貼在地上的: 畫在所有東西腳下
const SOLID := ["stone", "rock", "u_earth"]  # 不發光、不透明的 (會發光的本來就會再畫一次)
const BALLS := ["blast", "u_nuke", "u_void", "hit", "star", "u_crit"]  # 一整團的: 照爆炸中心算前後, 才不會一團火切成兩半

static var beast := Vector2.ZERO
static var wagon := Rect2()  # 車身 (世界座標)
static var cart := Rect2()
static var zone := Rect2()  # 只有這一塊裡的才可能被車或巨獸擋住 (先用它快快篩掉)
static var balls := {}  # 零件的名字 -> 是不是一整團的
static var back: Array = []  # 戰車後面的
static var over: Array = []  # 在前面、又疊在車或巨獸身上的 (夜裡要再畫一次)
static var rows := {}  # 第幾排 -> 東西


static func start(g: Game) -> void:
	beast = g.sim.beast
	wagon = D.WAGON_BODY[g.sim.wagon_lv]
	wagon.position += beast
	cart = D.CART_BODY
	cart.position += beast
	zone = wagon.merge(Rect2(beast + HIDE.position, HIDE.size)).grow_individual(NEAR, REACH + RAIL, NEAR, 0)
	back.clear()
	rows.clear()
	over.clear()


# 在戰車後面 (或車底下)? on: 打在車上的, 在車身裡面也算前面
static func behind_wagon(foot: Vector2, on: bool) -> bool:
	if foot.y >= wagon.end.y or foot.x < wagon.position.x - NEAR or foot.x > wagon.end.x + NEAR or foot.y < wagon.position.y - RAIL - REACH:
		return false
	return not (on and onboard(foot))


static func behind_beast(foot: Vector2, on: bool) -> bool:
	if foot.y >= beast.y + BEAST_FEET or foot.x < beast.x + HIDE.position.x - NEAR or foot.x > beast.x + HIDE.end.x + NEAR or foot.y < beast.y + HIDE.position.y - REACH:
		return false
	return not (on and onboard(foot))


static func hidden(foot: Vector2, on := true) -> bool:
	return zone.has_point(foot) and (behind_wagon(foot, on) or behind_beast(foot, on))


static func onboard(at: Vector2) -> bool:
	return wagon.has_point(at) or cart.has_point(at)


static func touches(at: Vector2, r: float) -> bool:
	var box := Rect2(at, Vector2.ZERO).grow(r)
	return box.intersects(wagon) or box.intersects(cart)


# 這個位置的東西會被哪一塊擋住 (夜裡再畫一次的光、一條線的閃電用: 那一塊不畫)
static func cover(foot: Vector2, on := true) -> Rect2:
	return shade(who_hides(foot, on))


static func who_hides(foot: Vector2, on: bool) -> int:
	if not zone.has_point(foot):
		return 0
	if behind_wagon(foot, on) and foot.x < beast.x + HIDE.position.x:
		return 1
	return 2 if behind_beast(foot, on) else 0


static func shade(who: int) -> Rect2:
	match who:
		1:
			return wagon.grow_individual(0, RAIL, 0, WHEEL)
		2:
			return Rect2(beast + HIDE.position, HIDE.size)
	return Rect2()


const BACK := -1000000
# 在第幾排; 戰車後面的是 BACK
static func row_of(foot: Vector2, on: bool) -> int:
	if not zone.has_point(foot):
		return floori(foot.y / ROW)
	if behind_wagon(foot, on) or Draw.Stage.live == null and behind_beast(foot, on):  # 沒開 2.5D: 巨獸和戰車一起畫
		return BACK
	if behind_beast(foot, on):  # 同一排裡有一半在牠前面也算後面, 才不會跳來跳去
		return mini(floori(foot.y / ROW), floori((beast.y + BEAST_FEET) / ROW) - 1)
	return floori((beast.y + BEAST_FEET + 1.0 if on and cart.has_point(foot) else foot.y) / ROW)  # 打在巨獸身上: 排在牠前面


static func put(foot: Vector2, on: bool, what: Array) -> void:
	add(row_of(foot, on), what)
	if what[0] != SHOT and what[0] != BOLT and dark() and (what[0] == HAND or what[1].id in SOLID) and covers(foot) and not hidden(foot, on):
		over.append(what)


static func add(row: int, what: Array) -> void:
	if row == BACK:
		back.append(what)
	elif rows.has(row):
		rows[row].append(what)
	else:
		rows[row] = [what]


static func dark() -> bool:
	return Draw.Night.dark_now > 0.2 and over.size() < 60


# 站在這裡的東西會不會疊到車或巨獸身上
static func covers(foot: Vector2) -> bool:
	var box := Rect2(foot.x - 14.0, foot.y - 60.0, 28.0, 60.0)
	return box.intersects(wagon.grow_individual(0, RAIL, 0, WHEEL)) or box.intersects(Rect2(beast + HIDE.position, HIDE.size))


const AGAIN := 0.1  # 一圈的零件隔多久重新分一次前後 (每一幀都分太慢)
static func sort_ring(b: Object) -> void:
	b.parts_at = b.age
	b.parts = {}
	b.front = []
	var on := onboard(b.pos)
	for p: Art.Prop in b.props:
		if (b.age - p.delay) * p.fps >= p.count * p.loops + 1.0:
			continue
		var foot := foot_of(p, b.pos, b.age)
		var row := row_of(foot, on)
		p.hid = who_hides(foot, on)
		if p.id in SOLID and p.hid == 0 and covers(foot):
			b.front.append(p)
		if b.parts.has(row):
			b.parts[row].append(p)
		else:
			b.parts[row] = [p]


static func foot_of(p: Art.Prop, base: Vector2, age: float) -> Vector2:
	if not balls.has(p.id):
		balls[p.id] = BALLS.any(func(id: String) -> bool: return p.id.begins_with(id))
	if balls[p.id]:
		return base
	if p.run > 0.0:
		return base + p.at.normalized() * Art.front(p.run, age)
	var a := maxf(0.0, age - p.delay)
	if p.hop > 0.0:
		return base + p.at + p.vel * minf(a, Art.hop_time(p.hop)) * 0.75
	return base + p.at + Vector2(p.vel.x * a, 0.0)


static func collect(fx: Object, calm: bool) -> void:
	for b: Object in fx.rings:
		if b.age < 0.0 or b.props.is_empty() or not Art.Sprites.on:
			continue
		if b.parts_at < 0.0 or b.age - b.parts_at >= AGAIN:
			sort_ring(b)
		for row: int in b.parts:
			add(row, [PROPS, b.parts[row], b.pos, b.age, calm])
		if not b.front.is_empty() and dark():
			over.append([PROPS, b.front, b.pos, b.age, calm])
	for l: Array in fx.loose:
		put(foot_of(l[0], l[1], l[2]), true, [PROP, l[0], l[1], l[2], 1.0, false])
	for s: Object in fx.flying:
		put(shot_foot(s), true, [SHOT, s])
	for s: Object in fx.bolts:
		if s.tag == "落雷":
			put(s.to, true, [BOLT, s])


# 飛的東西現在在哪一排上空
static func shot_foot(s: Object) -> Vector2:
	match s.tag:
		"隕石":  # 從天上掉下來
			return s.to
		"長矛":  # 從手上一路連到矛尖
			return s.from
		"十字弩":
			if s.big:
				return s.from
	return s.from.lerp(s.to, s.age / s.life)


static func draw(fx: Object, g: CanvasItem, list: Array) -> void:
	for w: Array in list:
		match w[0]:
			PROPS:
				for p: Art.Prop in w[1]:
					Art.play(g, p, w[2], w[3], 0.92, w[4])
			PROP:
				Art.play(g, w[1], w[2], w[3], w[4], w[5])
			HAND:
				Art.put(g, w[1], w[2], w[3], w[4], w[5], w[6])
			SHOT:
				fx.draw_fly(g, w[1])
			BOLT:
				fx.draw_bolt(g, w[1])


# 旁邊爆炸時, 火光照在戰車 (on_wagon) 或巨獸身上: 把車的圖在那一圈裡亮亮地再畫一次, 只有車身會亮, 空的地方不會
const SHINE := {"砲塔": Color(1.7, 1.3, 0.85), "隕石": Color(1.75, 1.3, 0.85), "自爆蟲": Color(1.7, 1.2, 0.9), "頭目": Color(1.7, 1.2, 0.9), "火環": Color(1.5, 1.2, 0.9), "寒霜": Color(1.0, 1.25, 1.5), "落雷": Color(1.5, 1.45, 1.8), "聖光": Color(1.5, 1.4, 1.0)}
const SHINE_TIME := 0.35
static func shine(fx: Object, g: Game, on_wagon: bool) -> void:
	if Draw.Stage.live == null or g.settings.calm:
		return
	var actor: Draw.Stage.Actor = g.stage.actor
	var all := Rect2(actor.corner, actor.AREA.size)
	var part := actor.beast_box()
	if on_wagon:
		part = Rect2(all.position, Vector2(part.position.x - all.position.x, all.size.y))
	var tex := actor.sheet  # 和車身同一張 (#419: 邊不糊)
	var left := 3  # 一次最多照三處
	for b: Object in fx.rings:
		if left == 0:
			return
		if b.age < 0.0 or b.age > SHINE_TIME or not SHINE.has(b.tag) or b.props.is_empty():
			continue
		var reach: float = minf(b.r, 110.0) + 40.0
		if not part.intersects(Rect2(b.pos, Vector2.ZERO).grow(reach)):
			continue
		left -= 1
		var fade: float = 1.0 - b.age / SHINE_TIME
		for k: float in [1.0, 0.62]:  # 外圈淡、裡圈亮
			var r := reach * k
			for i in ceili(r * 2.0 / 8.0):
				var y: float = snappedf(b.pos.y - r, 2.0) + i * 8.0
				var dy: float = y + 4.0 - b.pos.y
				if absf(dy) >= r:
					continue
				var half := snappedf(sqrt(r * r - dy * dy), 4.0)
				var strip := Rect2(snappedf(b.pos.x, 2.0) - half, y, half * 2.0, 8.0).intersection(part)
				if strip.has_area():
					g.draw_texture_rect_region(tex, strip, Rect2((strip.position - all.position) / actor.PX, strip.size / actor.PX), Color(SHINE[b.tag], 0.4 * fade))
