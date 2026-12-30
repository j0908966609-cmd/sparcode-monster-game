extends RefCounted
# 紮營時攤開的紙地圖 (view/camp_scene.gd): 每一站放在紙上哪裡、路怎麼彎。連法在 logic/route.gd。
# 座標是紙上的格子 (一格畫在畫面上是 2 個單位)。從左下走到右上; 站和路都故意排得不整齊, 同一張路線圖每次排出來一樣

const D := preload("res://data.gd")
const FIELD := Rect2(54, 84, 214, 160)  # 站的中心可以放的範圍
const START := Vector2(56, 240)
const BOSS := Vector2(262, 96)
const WIDE: Array[float] = [0.0, 58.0, 86.0, 70.0]  # 每一層往兩邊散多開 (一半)
const ROOM := 50.0  # 兩站的中心至少離多遠
const LINKED := 62.0  # 有路相連的兩站至少離多遠 (中間要看得到路)
const LANE := 26.0  # 路離別的站至少多遠
const BADGE := 21.0  # 圓章的半徑
const DOTS := 16  # 一條路切成幾段來檢查


# {"at": [每一站的中心], "roads": {[從哪一站, 到哪一站]: 路上的點 (兩頭停在圓章外面)}}
static func plan(route: Array) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(route.map(func(n: Dictionary) -> Array: return [n.kind, n.map, n.next]))
	var best := {}
	var least := INF
	for i in 48:
		var at := scatter(route, rng, 1.0 - i / 48.0)
		var made := connect_up(route, at, rng)
		if made.bad < least:
			least = made.bad
			best = made
		if least <= i * 0.3:  # 越試越不挑 (擠一點可以, 交叉一次算 40 不行), 不然偶爾會卡一下
			break
	for k: Array in best.roads:
		best.roads[k] = trim(best.roads[k], best.at[k[0]], best.at[k[1]], 31.0 if k[1] == route.size() - 1 else BADGE + 2.0)
	return best


# 每一站放哪裡: 沿著左下到右上一層一層散開, 再隨意挪一點 (loose: 1 很亂 ～ 0 整齊); 太近就重挪
static func scatter(route: Array, rng: RandomNumberGenerator, loose: float) -> Array:
	var along := (BOSS - START).normalized()
	var across := Vector2(along.y, -along.x)  # 往左上
	var count := {}
	for n: Dictionary in route:
		count[n.layer] = count.get(n.layer, 0) + 1
	var best := []
	var least := INF
	for i in 40:
		var at := []
		var bad := 0.0
		for n: Dictionary in route:
			var p := START if n.layer == 0 else BOSS
			if n.layer > 0 and n.layer < D.ROUTE_LAYERS:
				var side: float = 1.0 - 2.0 * n.slot / (count[n.layer] - 1.0)
				p = START.lerp(BOSS, float(n.layer) / D.ROUTE_LAYERS) + across * side * WIDE[n.layer]
				p += along * rng.randf_range(-20.0, 20.0) * loose + across * rng.randf_range(-16.0, 16.0) * loose
				p = p.clamp(FIELD.position, FIELD.end).round()
			for j in at.size():
				var room := LINKED if route[j].next.has(at.size()) else ROOM
				bad += maxf(0.0, room + (10.0 if n.layer == D.ROUTE_LAYERS else 0.0) - p.distance_to(at[j]))
			at.append(p)
		if bad < least:
			least = bad
			best = at
		if bad <= 0.0:
			break
	return best


# 一條一條畫路: 每條試幾種彎法, 留下不壓到別站、不和畫好的路交叉的
static func connect_up(route: Array, at: Array, rng: RandomNumberGenerator) -> Dictionary:
	var roads := {}
	var total := 0.0
	for i in at.size():
		for j in i:
			var near: float = (LINKED if route[j].next.has(i) else ROOM) - at[i].distance_to(at[j])
			total += maxf(0.0, near) * (4.0 if route[j].next.has(i) else 1.0)  # 相連的太近, 中間的路會短到看不見
	for i in route.size():
		for t: int in route[i].next:
			var key := [i, t]
			var best := PackedVector2Array()
			var least := INF
			for turn in 10:
				var line := bend(at[i], at[t], rng)
				var bad := 0.0
				for p in line:
					if not FIELD.grow(16.0).has_point(p):
						bad += 1.0
					for s in at.size():
						if s != i and s != t:
							bad += maxf(0.0, LANE - p.distance_to(at[s])) * 0.2
				for k: Array in roads:
					if crosses(line, roads[k], key, k, at):
						bad += 40.0
				if bad < least:
					least = bad
					best = line
				if bad <= 0.0:
					break
			roads[key] = best
			total += least
	return {"at": at, "roads": roads, "bad": total}


static func bend(a: Vector2, b: Vector2, rng: RandomNumberGenerator) -> PackedVector2Array:
	var bow := (b - a).orthogonal() * rng.randf_range(-0.3, 0.3)
	var wave := (b - a).orthogonal() * rng.randf_range(-0.1, 0.1)
	var line := PackedVector2Array()
	for k in DOTS + 1:
		line.append(a.bezier_interpolate(a.lerp(b, 0.33) + bow + wave, a.lerp(b, 0.67) + bow - wave, b, k / float(DOTS)))
	return line


# 兩條路有沒有交叉; 共用的那一站圓章範圍裡不算
static func crosses(a: PackedVector2Array, b: PackedVector2Array, ka: Array, kb: Array, at: Array) -> bool:
	if not box(a).intersects(box(b)):
		return false
	var shared := ka.filter(func(i: int) -> bool: return kb.has(i))
	for i in a.size() - 1:
		for j in b.size() - 1:
			var hit = Geometry2D.segment_intersects_segment(a[i], a[i + 1], b[j], b[j + 1])
			if hit != null and not shared.any(func(s: int) -> bool: return at[s].distance_to(hit) < BADGE):
				return true
	return false


static func box(line: PackedVector2Array) -> Rect2:
	var r := Rect2(line[0], Vector2.ZERO)
	for p in line:
		r = r.expand(p)
	return r.grow(1.0)


# 兩頭停在圓章外面
static func trim(line: PackedVector2Array, a: Vector2, b: Vector2, end: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in walk(line, 2.0):
		if p.distance_to(a) > BADGE + 2.0 and p.distance_to(b) > end:
			out.append(p)
	return out


# 沿著線每 step 格一個點
static func walk(line: PackedVector2Array, step: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var left := 0.0
	for i in line.size() - 1:
		var far := line[i].distance_to(line[i + 1])
		while left <= far:
			out.append(line[i].move_toward(line[i + 1], left))
			left += step
		left -= far
	return out
