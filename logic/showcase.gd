extends RefCounted
# 測試版的招式展示場 (畫面在 view/lab.gd、view/showplate.gd): 英雄站在戰車旁邊, 四周一圈木樁, 每把武器輪流打一段時間。正常遊玩不會用到這裡
# 木樁是不會動、打不死的怪 (照打重甲算傷害), 被打飛、被旋風捲走會自己站回原位

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Enemies := preload("res://logic/enemies.gd")
const Sandbox := preload("res://logic/sandbox.gd")
const Trig := preload("res://logic/trig.gd")

const KIND := "重甲"
const HP := 1000000.0
const STAND := Vector2(-70, 120)  # 英雄站在戰車的哪裡: 聖光以戰車為中心, 要照得到木樁
const RINGS := [[72.0, 4, 0.0], [135.0, 8, 0.0], [215.0, 8, 0.5]]  # [離英雄多遠, 幾根, 轉幾格]: 旋斧、火環、長矛、十字弩都打得到
const BACK := 150.0  # 木樁站回原位的速度
const FIRST := 0.4  # 換武器後隔多久打第一下: 看得清楚換了哪一把
const LEVELS := [1, 2, 3, 4, 5, Sandbox.EVOLVED_LV]  # 1～5 級, 再加一級是進化
const SECONDS := [3, 5, 8, 12]

var sim: Sim
var levels: Array = [D.WEAPON_MAX_LV, Sandbox.EVOLVED_LV]  # 每把武器輪流看這幾級
var secs := 5
var night := false
var paused := false  # 停在這一把, 不換下一把
var which := 0  # 第幾把武器
var lv := 1
var t := 0.0  # 這一把打了幾秒
var changed := false  # 剛換了武器: 畫面把上一把留下的特效清掉
var posts := {}  # 木樁 -> 原位


# opts 是 clean() 整理過的設定; from 是從哪一把開始
func _init(s: Sim, opts: Dictionary, from := "") -> void:
	sim = s
	levels = opts.levels
	secs = opts.secs
	night = opts.night
	s.npc_on = false
	s.parts_on = false
	s.boss_run = false
	s.towers.clear()
	s.passives = {}
	s.power = 1.0  # 酒館強化不算: 每次看到的傷害都一樣
	s.haste = 1.0
	s.wagon_lv = 0  # 一律用 Lv1 的戰車: 高級的車身長, 會佔掉木樁的位置
	s.slots = mini(D.WAGON_SLOTS[0].size(), D.BASE_SLOTS)
	s.night = night
	s.day = 1
	s.crystals = []
	s.pickups = []
	s.mud = []
	s.vents = []
	Sandbox.clear_foes(s)
	s.hero = s.beast + STAND
	for ring: Array in RINGS:
		for i: int in ring[1]:
			var at: Vector2 = s.hero + Trig.from_angle(TAU * (i + ring[2]) / ring[1]) * ring[0]
			if Enemies.body(s).any(func(part: Rect2) -> bool: return part.grow(16.0).has_point(at - s.beast)):
				continue  # 會插在戰車裡
			Enemies.add(s, KIND, at, true)
			var e: Sim.Enemy = s.enemies.back()
			e.max_hp = HP
			posts[e] = at
	wear(maxi(D.WEAPONS.keys().find(from), 0), levels[0])


static func clean(raw: Variant) -> Dictionary:
	var out := {"levels": [D.WEAPON_MAX_LV, Sandbox.EVOLVED_LV], "secs": 5, "night": false}
	if not raw is Dictionary:
		return out
	if raw.get("levels") is Array:
		var list := LEVELS.filter(func(n: int) -> bool: return raw.levels.has(n))
		if not list.is_empty():
			out.levels = list
	if SECONDS.has(raw.get("secs")):
		out.secs = raw.secs
	out.night = raw.get("night") is bool and raw.night
	return out


func weapon() -> String:
	return D.WEAPONS.keys()[which]


# 換成第 i 把、第 n 級, 從頭打起
func wear(i: int, n: int) -> void:
	which = posmod(i, D.WEAPONS.size())
	lv = clampi(n, LEVELS[0], LEVELS[-1])
	t = 0.0
	changed = true
	Sandbox.arm(sim, {weapon(): lv}, {})
	sim.weapon_cd = {weapon(): FIRST}
	sim.zones.clear()
	sim.dealt = {}
	sim.hero = sim.beast + STAND
	for e: Sim.Enemy in posts:
		e.pos = posts[e]
		e.kb = Vector2.ZERO
		e.slow = 0.0
		e.freeze = 0.0


# 輪到的下一個: 同一把的下一級, 看完換下一把 [第幾把, 幾級]
func after() -> Array:
	for n: int in levels:
		if n > lv:
			return [which, n]
	return [(which + 1) % D.WEAPONS.size(), levels[0]]


func turn(way: int) -> void:  # 手動換武器
	wear(which + way, levels[0])


# 這一把到現在打出多少傷害
func damage() -> float:
	return sim.dealt.get(Sim.dealt_key(0, weapon()), 0.0)


# 每一步之前叫一次
func hold(delta: float) -> void:
	var s := sim
	if not paused and t >= secs:
		var next := after()
		wear(next[0], next[1])
	t += delta
	Sandbox.hold(s, {"wagon": true, "quiet": true}, delta)
	s.hero_hp = s.hero_max
	s.night = night
	s.late = false
	s.clock = D.NIGHT_LEN if night else D.DAY_LEN * 0.6  # 白天停在中午: 光線最平
	s.rest = 0.0 if night else 1.0 + delta  # 白天: 一直在天亮後的整頓, 戰車才不會走
	s.carried = 0
	s.enemies.assign(posts.keys())
	for e: Sim.Enemy in posts:
		e.hp = HP
		e.freeze = maxf(e.freeze, delta + 0.001)  # 不會自己走, 也不咬人
		if e.kb == Vector2.ZERO:
			e.pos = e.pos.move_toward(posts[e], BACK * delta)
