extends RefCounted
# 碰撞 (D-064、D-089 提議中): 英雄撞到樹幹、大石頭、岩壁、廢墟會被擋住, 貼著滑過去。戰車和巨獸擋人在 logic/deck.gd
# 樹、岩壁、廢墟的位置由畫面排 (view/draw.gd 填 s.woods、s.walls), 沒有畫面時是空的。怪和跟著走的人不擋

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Deck := preload("res://logic/deck.gd")

const FOOT_R := 8.0  # 腳底佔多寬 (半徑)
const TRUNK_R := 10.0  # 樹幹半徑: 比砍樹的距離 (46) 小很多, 撞到樹時還是在砍
const ROCK_R := 18.0  # 可以敲的大石頭
const REACH := FOOT_R + TRUNK_R
const ROCK := Vector2(36, 20)  # 大石頭: 腳底離石頭中間左右、前後多近會被擋 (石頭扁扁的, 還搆得到、敲得到)
const ROCK_AT := Vector2(0, 8)  # 石頭踩到地的中間在位置的哪裡
const LONE := Vector2(0, -2)  # 路邊單獨長的樹 (sim.crystals): 樹幹在位置的哪裡
const ROCK := Vector2(0, 2)


# 英雄從 from 走到 p 之後被擋住的位置: 腳底推出樹幹、石頭和牆。從後面靠近時身體會被樹擋在後面, 從前面靠近時擋在前面
static func hero(s: Sim, p: Vector2, from := p) -> Vector2:
	var feet := p + Deck.FEET
	if Deck.aboard(s, feet - s.beast):
		return p
	for k: Vector2i in s.woods:
		if s.cut.get(k, 1.0) > 0.0:  # 砍倒的樹樁不擋
			feet = off(feet, s.woods[k])
	for c: Dictionary in s.crystals:
		match c.get("kind", ""):
			"樹":
				feet = off(feet, c.pos + LONE)
			"石":
				feet = off(feet, c.pos + ROCK, FOOT_R + ROCK_R)
	for r: Rect2 in s.solids():
		feet = out(feet, r.grow(FOOT_R))
	if walled(s, feet) and not walled(s, from + Deck.FEET):  # 兩面牆的夾角: 留在原地
		return from
	return feet - Deck.FEET if Deck.can_stand(s, feet - s.beast) else p  # 夾在樹和車身中間: 車開過來時讓人穿過樹, 不會卡死


static func off(feet: Vector2, trunk: Vector2, reach := REACH) -> Vector2:
	var d := feet - trunk
	if absf(d.x) >= reach or absf(d.y) >= reach or d.length_squared() >= reach * reach:
		return feet
	return trunk + (d.normalized() if d != Vector2.ZERO else Vector2.DOWN) * reach


# p 在方框裡就移到最近的邊上
static func out(p: Vector2, r: Rect2) -> Vector2:
	if not r.has_point(p):
		return p
	var best := Vector2(r.position.x - 0.1, p.y)
	for q: Vector2 in [Vector2(r.end.x, p.y), Vector2(p.x, r.position.y - 0.1), Vector2(p.x, r.end.y)]:
		if p.distance_squared_to(q) < p.distance_squared_to(best):
			best = q
	return best


static func walled(s: Sim, p: Vector2) -> bool:
	for r: Rect2 in s.solids():
		if r.grow(FOOT_R - 0.2).has_point(p):
			return true
	return false


# 掉在岩壁、廢墟裡的寶箱和道具移到牆邊, 不然撿不到
static func free_loot(s: Sim) -> void:
	for r: Rect2 in s.solids():
		for i in s.chests.size():
			s.chests[i] = out(s.chests[i], r)
		for p: Dictionary in s.pickups:
			p.pos = out(p.pos, r)
