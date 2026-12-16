extends RefCounted
# 共鳴 (實驗): 巨獸背上的塔和英雄的武器互相加強。英雄要待在巨獸附近才算
# 每種塔配哪些武器寫在 data.gd 的 RESONANCE

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")


# 英雄夠靠近巨獸、而且沒倒下, 共鳴才有作用
static func active(s: Sim) -> bool:
	return s.down <= 0.0 and s.hero.distance_to(s.beast) < D.RESONANCE_REACH


# 這把武器配哪一種塔; 沒有配的回傳 ""
static func tower_for(w: String) -> String:
	for kind in D.RESONANCE:
		if D.RESONANCE[kind].has(w):
			return kind
	return ""


# 背上配這把武器的塔, 等級加起來是多少 (不管英雄在哪)
static func tower_levels(s: Sim, w: String) -> int:
	var kind := tower_for(w)
	var total := 0
	for t in s.towers:
		if t.kind == kind:
			total += t.lv
	return total


# 這把武器的傷害倍率: 配的塔每一級 +RESONANCE_WEAPON, 最多 +RESONANCE_WEAPON_MAX
static func weapon_mul(s: Sim, w: String) -> float:
	if not active(s):
		return 1.0
	return 1.0 + minf(D.RESONANCE_WEAPON_MAX, D.RESONANCE_WEAPON * tower_levels(s, w))


# 這座塔配的武器裡, 英雄身上最強的那把算幾級 (進化過的算 RESONANCE_EVOLVED_LV 級); 沒有就是 0
static func weapon_level(s: Sim, kind: String) -> int:
	return level_in(s.weapons, s.evolved, kind)


static func level_in(weapons: Dictionary, evolved: Dictionary, kind: String) -> int:
	var best := 0
	for w: String in D.RESONANCE.get(kind, []):
		if weapons.has(w):
			best = maxi(best, D.RESONANCE_EVOLVED_LV if evolved.has(w) else int(weapons[w]))
	return best


# 這座塔的威力倍率 (修補塔是回血量): 配的武器每一級 +RESONANCE_TOWER
# 多人: 塔是大家共用的, 每位待在巨獸旁、沒倒下的玩家都算, 取最強的那把 (s.mates 放的是現在沒被換進來的那幾位)
static func tower_mul(s: Sim, kind: String) -> float:
	var best := weapon_level(s, kind) if active(s) else 0
	for m: Dictionary in s.mates:
		if m.down <= 0.0 and (m.hero as Vector2).distance_to(s.beast) < D.RESONANCE_REACH:
			best = maxi(best, level_in(m.weapons, m.evolved, kind))
	return 1.0 + D.RESONANCE_TOWER * best


# 現在有在共鳴的塔 (給畫面畫連線用): 英雄在範圍內, 而且身上有這座塔配的武器
static func linked(s: Sim) -> Array:
	if not active(s):
		return []
	return s.towers.filter(func(t: Sim.Tower) -> bool: return weapon_level(s, t.kind) > 0)
