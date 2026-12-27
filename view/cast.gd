# 英雄放招的動作 (Codex 生成, assets/v2/make_cast.py): 丟、施法、揮砸三種, 上半身放招、下半身照走路的腳。
# 只有畫面: 看 logic/ 的冷卻重新開始算, 就知道剛剛放出去了; 不改冷卻和傷害。
const Charge := preload("res://view/fx_charge.gd")

const THROW := "throw"
const SPELL := "spell"
const SLAM := "slam"
const KINDS := {
	"飛刀": THROW, "迴旋鏢": THROW, "十字弩": THROW, "長矛": THROW,
	"火環": SPELL, "寒霜": SPELL, "連鎖閃電": SPELL, "落雷": SPELL, "隕石": SPELL, "聖光": SPELL, "毒池": SPELL, "旋風": SPELL,
	"血鐮": SLAM, "震地錘": SLAM,
}
const RANK := {"": 0, THROW: 1, SPELL: 2, SLAM: 3}
# 放出去之後第幾格停多久。施法和揮砸的第 0 格 (蓄力) 在放出去之前就先擺好; 丟的很快, 從甩手那一格開始
const BEATS := {
	THROW: [[1, 0.05], [2, 0.12], [3, 0.07]],
	SPELL: [[1, 0.04], [2, 0.24], [3, 0.1]],
	SLAM: [[1, 0.05], [2, 0.2], [3, 0.1]],
}
const READY := 0.24  # 放出去之前這麼久開始蓄力
const LEGS := 9  # 每個動作配 9 種腳: 站、走 1～8


class Act:
	var cds := {}  # 招 -> 上一次看到的冷卻
	var kind := ""
	var age := 0.0
	var ready := ""  # 正在蓄力要放哪一種
	var aim := 0.0  # 最近的怪在左邊還右邊 (站著放招時面向牠)


static var acts: Array[Act] = [Act.new(), Act.new(), Act.new(), Act.new()]


static func clear() -> void:
	for i in acts.size():
		acts[i] = Act.new()


static func long(kind: String) -> float:
	var sum := 0.0
	for b: Array in BEATS[kind]:
		sum += b[1]
	return sum


static func tick(sim: Object, delta: float) -> void:
	for who: int in mini(sim.party(), acts.size()):
		var me: Variant = sim if who == 0 else sim.mates[who - 1]
		var a := acts[who]
		if a.kind != "":
			a.age += delta
			if a.age >= long(a.kind):
				a.kind = ""
		a.ready = ""
		for w: String in me.weapons:
			if not KINDS.has(w):
				continue
			var kind: String = KINDS[w]
			var cd: float = me.weapon_cd.get(w, 0.0)
			var was: float = a.cds.get(w, cd)
			a.cds[w] = cd
			if cd > was + 0.1:  # 冷卻重新開始算 = 剛剛放出去了。大動作不會被丟東西打斷
				if a.kind == "" or RANK[kind] > RANK[a.kind] or a.age > long(a.kind) * 0.6:
					a.kind = kind
					a.age = 0.0
					a.aim = toward(sim, me.hero)
			elif kind != THROW and cd > 0.0 and cd / maxf(0.1, me.haste) < READY and RANK[kind] > RANK[a.ready] and (w == "火環" or w == "聖光" or Charge.foe_near(sim, me.hero, Charge.NEAR)):
				a.ready = kind


static func toward(sim: Object, at: Vector2) -> float:
	var best := INF
	var side := 0.0
	for e in sim.enemies:
		var d: float = at.distance_squared_to(e.pos)
		if d < best:
			best = d
			side = signf(e.pos.x - at.x)
	return side


# 現在是哪個動作的第幾格: [種類, 0～3]; 沒有在放招是空的
static func now(who: int) -> Array:
	var a := acts[who]
	if a.kind != "" and not (RANK[a.ready] > RANK[a.kind]):
		var t := a.age
		for b: Array in BEATS[a.kind]:
			if t < b[1]:
				return [a.kind, b[0]]
			t -= b[1]
	if a.ready != "":
		return [a.ready, 0]
	return []
