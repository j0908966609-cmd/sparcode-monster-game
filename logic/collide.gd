extends RefCounted
# 碰撞 (D-064 提議中): 英雄撞到樹幹會被擋住, 貼著滑過去。戰車擋人在 logic/deck.gd

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Deck := preload("res://logic/deck.gd")

const FOOT_R := 8.0  # 腳底佔多寬 (半徑)
const TRUNK_R := 10.0  # 樹幹半徑: 比砍樹的距離 (46) 小很多, 撞到樹時還是在砍
const REACH := FOOT_R + TRUNK_R
const LONE := Vector2(0, -2)  # 路邊單獨長的樹 (sim.crystals): 樹幹在位置的哪裡


# 英雄走到 p 之後被擋住的位置: 腳底推出樹幹。從後面靠近時身體會被樹擋在後面, 從前面靠近時擋在前面
static func hero(s: Sim, p: Vector2) -> Vector2:
	var feet := p + Deck.FEET
	if Deck.aboard(s, feet - s.beast):
		return p
	for k: Vector2i in s.woods:
		if s.cut.get(k, 1.0) > 0.0:  # 砍倒的樹樁不擋
			feet = off(feet, s.woods[k])
	for c: Dictionary in s.crystals:
		if c.get("kind", "") == "樹":
			feet = off(feet, c.pos + LONE)
	return feet - Deck.FEET if Deck.can_stand(s, feet - s.beast) else p  # 夾在樹和車身中間: 車開過來時讓人穿過樹, 不會卡死


static func off(feet: Vector2, trunk: Vector2) -> Vector2:
	var d := feet - trunk
	if absf(d.x) >= REACH or absf(d.y) >= REACH or d.length_squared() >= REACH * REACH:
		return feet
	return trunk + (d.normalized() if d != Vector2.ZERO else Vector2.DOWN) * REACH
