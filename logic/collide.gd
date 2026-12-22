extends RefCounted
# 碰撞 (D-050 提議中): 英雄撞到馬車、樹幹會被擋住 (貼著滑過去); 怪和怪不會疊成一團
# 戰車本體不擋英雄: 塔位在車上, 要站上去才能蓋塔

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Enemies := preload("res://logic/enemies.gd")

const FEET := Vector2(0, 16)  # 英雄的位置是身體中間, 腳底在下面 16 (畫面上腳底的記號也畫在這): 斜上往下看的畫面, 撞東西看腳
const FOOT_R := 8.0  # 腳底佔多寬 (半徑)
const TRUNK_R := 10.0  # 森林的樹幹半徑: 比砍樹的距離 (46) 小很多, 撞到樹時還是在砍
const CELL := 44.0  # 怪分格子找鄰居: 一般怪兩隻加起來的半徑不超過一格
const BIG := 22.0  # 半徑比這大的 (頭目、精英) 和每一隻都比
const GIVE := 0.85  # 兩隻怪可以疊到半徑和的幾成 (一點點重疊看起來是擠在一起, 不會僵硬地排排站)
const NONE := []
const AHEAD: Array[Vector2i] = [Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]
const PUSH := 0.5  # 每一幀推開重疊的幾成: 慢慢散開, 不會一下彈飛


# 英雄走到 p 之後被擋住的位置: 腳底推出馬車 (戰車本體不擋)、推出樹幹。從後面靠近時身體會被馬車、樹擋在後面, 從前面靠近時擋在前面
static func hero(s: Sim, p: Vector2) -> Vector2:
	p = Enemies.off_cart(s, p + FEET, FOOT_R)
	var reach := FOOT_R + TRUNK_R
	for k: Vector2i in s.woods:
		var t: Vector2 = s.woods[k]
		if absf(t.x - p.x) >= reach or absf(t.y - p.y) >= reach or s.cut.get(k, 1.0) <= 0.0:  # 砍倒的樹樁不擋
			continue
		var d := p.distance_to(t)
		if d < reach:
			p = t + ((p - t) / d if d > 0.0 else Vector2.DOWN) * reach
	return p - FEET


static func radius(e: Sim.Enemy) -> float:
	return D.ENEMIES[e.kind].size * (D.ELITE_SIZE if e.elite else 1.0)


# 怪和怪互相推開。飛蝠用飛的、鑽在土裡的鑽地蟲不算。推完再推出馬車; 本來在戰車外面的推完也留在外面 (咬車的怪貼著車邊散開, 不會被擠進車裡)
static func crowd(s: Sim) -> void:
	var list: Array[Sim.Enemy] = []
	var rs: Array[float] = []
	var outside: Array[bool] = []
	var grid := {}
	var big: Array[int] = []
	var bite := Enemies.bite_body(s)
	for e in s.enemies:
		if e.kind == "飛蝠" or e.hp <= 0.0 or Enemies.burrowed(s, e):
			continue
		var r := radius(e)
		var i := list.size()
		list.append(e)
		rs.append(r)
		outside.append(not inside(s, e.pos, r - 1.0, bite))  # 少 1: 貼在車邊上咬的也算外面
		if r > BIG:
			big.append(i)
		else:
			var c := Vector2i((e.pos / CELL).floor())
			if not grid.has(c):
				grid[c] = []
			grid[c].append(i)
	var pos := PackedVector2Array()  # 先抄一份位置: 推的時候直接改這份, 最後再寫回去 (比每次跟怪要位置快很多)
	pos.resize(list.size())
	for i in list.size():
		pos[i] = list[i].pos
	for c: Vector2i in grid:  # 每一格: 格子裡兩兩比, 再和右邊、下面那幾格比 (左邊、上面的那幾格輪到它們時會比到這格), 每一對只比一次
		var here: Array = grid[c]
		var near: Array = here.duplicate()
		for off: Vector2i in AHEAD:
			near.append_array(grid.get(c + off, NONE))
		for k in here.size():
			var i: int = here[k]
			var ri := rs[i]
			for m in range(k + 1, near.size()):
				var j: int = near[m]
				var gap := (ri + rs[j]) * GIVE
				var d := pos[j] - pos[i]
				var len2 := d.length_squared()
				if len2 < gap * gap:  # 大部分的鄰居沒有重疊: 先比平方, 有重疊才開根號算推多少
					var len := sqrt(len2)
					var n := d / len if len > 0.0 else Vector2(1.0 if i % 2 == 0 else -1.0, 0.0)  # 剛好疊在同一點: 照編號往左或往右分開, 不用亂數
					var move := (gap - len) * PUSH
					var wa := rs[j] / (ri + rs[j])  # 大隻的退得少
					pos[i] -= n * move * wa
					pos[j] += n * move * (1.0 - wa)
	for i in list.size():
		list[i].pos = pos[i]
	for b in big:
		for j in list.size():
			if j != b and (rs[j] <= BIG or j > b):
				push(list[b], list[j], rs[b], rs[j], b)
	for i in list.size():
		var e := list[i]
		e.pos = Enemies.off_cart(s, e.pos, rs[i])
		if outside[i] and inside(s, e.pos, rs[i] - 1.0, bite):
			e.pos = Enemies.body_point(s, e.pos, rs[i], bite)


static func inside(s: Sim, p: Vector2, pad: float, parts: Array[Rect2]) -> bool:
	for part in parts:
		var r := part.grow(pad)
		r.position += s.beast
		if r.has_point(p):
			return true
	return false


# 兩隻重疊就各退一點, 大隻的退得少
static func push(a: Sim.Enemy, b: Sim.Enemy, ra: float, rb: float, seed_i: int) -> void:
	var gap := (ra + rb) * GIVE
	var d := b.pos - a.pos
	var len2 := d.length_squared()
	if len2 >= gap * gap:
		return
	var len := sqrt(len2)
	var n := d / len if len > 0.0 else Vector2(1.0 if seed_i % 2 == 0 else -1.0, 0.0)  # 剛好疊在同一點: 照編號往左或往右分開, 不用亂數
	var move := (gap - len) * PUSH
	var wa := rb / (ra + rb)
	a.pos -= n * move * wa
	b.pos += n * move * (1.0 - wa)
