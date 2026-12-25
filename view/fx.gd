extends RefCounted
# 戰鬥特效: 武器和塔的攻擊長什麼樣、怪被打到和死掉、傷害數字、撿東西和蓋塔的小回饋、英雄受傷時畫面邊緣閃紅。
# 只管畫面, 不影響玩法。game.gd 每幀呼叫 take (讀 sim 的事件) 和 age (計時), view/draw.gd 呼叫 zones 和 draw。
# 新武器或新塔: sim 的 shots / bursts 事件帶著名字 (進化或滿級多一個「+」), 在 add_shot / add_ring 和對應的 draw_* 加一段; 沒加的畫成一條線或一個圈。
# 數量都有上限 (見下面的常數), 怪再多也不會越畫越慢。

const D := preload("res://data.gd")
const Terrain := preload("res://logic/terrain.gd")
const Sim := preload("res://sim.gd")
const Game := preload("res://game.gd")
const UI := preload("res://view/ui.gd")
const Draw := preload("res://view/draw.gd")
const Alive := preload("res://view/alive.gd")
const Sprites := preload("res://view/sprites.gd")

const MAX_FLY := 70  # 同時在飛的東西
const MAX_BOLTS := 50  # 同時畫的電和線
const MAX_RINGS := 50  # 同時畫的圈和爆炸
const MAX_NUMS := 14  # 同時畫的傷害數字 (原本 48: 後期一片數字蓋住怪和角色)
const NUMS_PER_FRAME := 4
const NUMS_BUSY := 5  # 畫面上已經有這麼多個數字時, 小傷害不再跳新的
const NUM_SMALL := 15.0  # 不到這個的算小傷害
const NUM_CELL := 56.0  # 這麼大一格裡的傷害加成一個數字 (大約一隻怪的大小)
const NUM_LIFE := 0.6  # 一個數字留多久
const MAX_BITS := 220  # 碎片、煙、光點加起來
const MERGE := 0.45  # 同一個位置這麼短的時間內的傷害加成一個數字
const SHARD := 0
const SMOKE := 1
const GLINT := 2
const MUZZLE := {"箭塔": Color("ffe7a8"), "砲塔": Color("ff9a3a"), "冰霜塔": Color("bff3ff"), "雷塔": Color("fff3a0"), "毒霧塔": Color("b6ff3a")}  # 塔開火時塔口火光的顏色
const PLUS := 3
const CROSS := 4
const CLAW := 5

const STEEL := Color("dfe6f0")
const WOOD := Color("8a5a2e")
const GOLD := Color("ffd45e")
const FIRE := Color("ff8a2a")
const EMBER := Color("ffe27a")
const ICE := Color("9fe3ff")
const VENOM := Color("8ee03a")
const HEAL := Color("7dff9a")
const BLOOD := Color("e0304a")
const DARK := Color("14101c")


class Shot:
	var tag := ""
	var big := false
	var from: Vector2
	var to: Vector2
	var age := 0.0
	var life := 0.1
	var seed := 0.0


class Ring:
	var tag := ""
	var big := false
	var pos: Vector2
	var r := 0.0
	var color: Color
	var age := 0.0  # 小於 0 = 還沒開始 (等砲彈或隕石落地)
	var life := 0.25
	var dir := 0.0
	var seed := 0.0


class Num:
	var pos: Vector2
	var amount := 0.0
	var text := ""
	var age := 0.0
	var bump := 0.0  # 剛跳出來或剛加上去的那一下放大
	var key: Vector2i


var flying: Array[Shot] = []
var bolts: Array[Shot] = []
var rings: Array[Ring] = []
var nums: Array[Num] = []
var num_at := {}  # 格子 -> 這一格最新的數字, 用來把同一隻怪連續的傷害加在一起

# 碎片、煙、光點: 固定大小的池, 用完從最舊的蓋掉
var bit_kind := PackedByteArray()
var bit_pos := PackedVector2Array()
var bit_vel := PackedVector2Array()
var bit_age := PackedFloat32Array()
var bit_life := PackedFloat32Array()
var bit_size := PackedFloat32Array()
var bit_color := PackedColorArray()
var bit_next := 0
var bit_alive := 0

var path := PackedVector2Array()  # 畫電用的暫存
var heroes_at: Array[Vector2] = []  # 這一幀還站著的玩家在哪 (竊食蟲偷東西的光從離牠最近的那位身上飛出去)
var edge := Control.new()  # 畫面邊緣的紅 (貼在螢幕上, 不跟著鏡頭)
var hurt_t := 0.0
var hurt_who := 0  # 這次紅邊是哪幾位受傷 (第 i 位 = 1 << i); 2 人分割畫面時只閃在那個人的半邊
var host: Game  # draw_edge 要問現在畫面怎麼分 (view/split.gd)
# 紅邊只留分隔線的一側 (和 view/split.gd 的 MASK 同一條線): side 0 = 整個螢幕, -1 = 只留 1P 那一側, 1 = 只留 2P 那一側
const EDGE_SIDE := """
shader_type canvas_item;
uniform vec2 view_size = vec2(1280.0, 800.0);
uniform vec2 normal = vec2(1.0, 0.0);
uniform float side = 0.0;
varying vec2 at;
void vertex() {
	at = VERTEX;
}
void fragment() {
	if (side != 0.0 && dot(at - view_size * 0.5, normal) * side < 0.0) {
		discard;
	}
}
"""
var last_hit := 0.0
var seen_level := 1
var level_due := false
var tower_lv := {}  # 塔位 -> 上次看到的等級
var last_beast := 0.0
var lag_beast := 0.0  # 巨獸血條上「剛被咬掉的那一段」慢慢縮回去
var bite_t := 0.0
var bite_cd := 0.0
var mend_t := 0.0
var gem_cd := 0.0
var dust_at := {}  # 第幾位玩家 -> 上次揚起腳下塵土的位置
var wheel_x := NAN  # 戰車上次揚起輪子塵土時的位置
const DUST := Color(0.88, 0.8, 0.66, 0.5)  # 腳步和車輪揚起的土 (半透明, 晚上會跟著變暗)
const STEP_GAP := 24.0  # 英雄每走這麼遠揚一小撮土 (大約一步)
const WHEEL_GAP := 18.0  # 戰車每走這麼遠, 每個輪子揚一撮土
const FEET := Vector2(0, 16)  # 英雄腳底在身體中間下面多少 (和腳下記號同一處)
var orb_cd := 0.0

static var tri: ArrayMesh  # 尖端朝右的三角形: (1,0) (0,-1) (0,1), 用變形拉成刀尖、箭頭、火舌


func _init() -> void:
	bit_kind.resize(MAX_BITS)
	bit_pos.resize(MAX_BITS)
	bit_vel.resize(MAX_BITS)
	bit_age.resize(MAX_BITS)
	bit_life.resize(MAX_BITS)
	bit_size.resize(MAX_BITS)
	bit_color.resize(MAX_BITS)


# 在 game._ready 呼叫一次: 加一層貼在螢幕上的畫布, 在夜晚的暗幕上面、血條文字下面
func setup(g: Game) -> void:
	host = g
	var layer := CanvasLayer.new()
	layer.layer = 1
	g.add_child(layer)
	edge.set_anchors_preset(Control.PRESET_FULL_RECT)
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.draw.connect(draw_edge)
	var shader := Shader.new()
	shader.code = EDGE_SIDE
	var mat := ShaderMaterial.new()
	mat.shader = shader
	edge.material = mat
	layer.add_child(edge)


func clear(sim: Sim) -> void:
	flying.clear()
	bolts.clear()
	rings.clear()
	nums.clear()
	num_at.clear()
	bit_life.fill(0.0)
	bit_alive = 0
	hurt_t = 0.0
	hurt_who = 0
	last_hit = 0.0
	seen_level = sim.level
	level_due = false
	tower_lv.clear()
	for t in sim.towers:  # 開局就在車上的塔 (收容所「陷阱」送的箭塔): 記成看過了, 不然第一次修車會被當成剛蓋好
		tower_lv[t.slot] = t.lv
	last_beast = sim.beast_hp
	lag_beast = sim.beast_hp
	bite_t = 0.0
	mend_t = 0.0
	edge.queue_redraw()


# ---- 讀事件 ----

# 還站著的玩家在哪 (倒下的不算: 怪不追倒下的人, 竊食蟲偷的一定是站著的; 不然光會從躺在旁邊的隊友身上飛出去)
static func standing(sim: Sim) -> Array[Vector2]:
	var out: Array[Vector2] = []
	if sim.down <= 0.0:
		out.append(sim.hero)
	for m: Dictionary in sim.mates:
		if m.down <= 0.0:
			out.append(m.hero)
	return out


func take(g: Game) -> void:
	var sim := g.sim
	heroes_at = standing(sim)
	for s in sim.shots:
		add_shot(s[0], s[1], s[2] if s.size() > 2 else "")
	for b in sim.bursts:
		add_ring(b[0], b[1], b[2] if b.size() > 2 else Color(1.0, 0.6, 0.2), b[3] if b.size() > 3 else 0.25, b[4] if b.size() > 4 else "", b[5] if b.size() > 5 else 0.0)
	var count := 0
	for h in sim.hits:
		if count < NUMS_PER_FRAME:
			add_num(h[0], h[1])
			if count < 2:  # 打中的地方閃一個小十字
				emit(CROSS, h[0] + Vector2(randf_range(-6, 6), randf_range(-8, 4)), Vector2.ZERO, 0.12, 9.0, Color.WHITE)
		count += 1
	var crowd := sim.deaths.size() > 2 or bit_alive > 60
	for d in sim.deaths:
		die(d[0], d[1], d[2], crowd)
	for e in sim.got:  # [什麼, 發生在哪位玩家身上]: 多人時不一定是 1P
		var at: Vector2 = e[1]
		if e[0] == "gem" and gem_cd <= 0.0:
			gem_cd = 0.1
			got(at, Color("6ee7ff"))
		elif e[0] == "orb" and orb_cd <= 0.0:
			orb_cd = 0.1
			got(at, Color("8cff7a"))
		elif e[0] == "store":  # 把身上的養分交給巨獸: 一串綠光飛過去
			for i in 8:
				var from := at + Vector2(randf_range(-10, 10), randf_range(-14, 6))
				emit(GLINT, from, (sim.beast + Vector2(randf_range(-40, 40), randf_range(-30, 10)) - from) / 0.45, randf_range(0.35, 0.45), 6.0, Color("8cff7a"))
			mend_t = 0.3
	for id in sim.sounds:
		if id == "build" or id == "upgrade":  # 升級塔是另一個聲音: 只聽 build 的話, 升級的金圈要等到下一次蓋塔才一起冒出來
			built(sim)
		elif id == "down":
			hurt_t = 0.7
			hurt_who |= hurting(sim)
	watch(sim)


# 現在是哪幾位在受傷或剛倒下 (第 i 位 = 1 << i)
static func hurting(sim: Sim) -> int:
	var who := int(sim.hero_hit > 0.0 or sim.down > D.HERO_DOWN - 0.5)
	for i in sim.mates.size():
		if sim.mates[i].hero_hit > 0.0 or sim.mates[i].down > D.HERO_DOWN - 0.5:
			who |= 2 << i
	return who


# 沒有事件可讀的變化: 升級、英雄受傷、巨獸被咬或被補血
func watch(sim: Sim) -> void:
	if sim.level > seen_level:
		level_due = true
	seen_level = sim.level
	if level_due and (sim.party() > 1 or sim.picks.is_empty()):  # 單人: 等三選一選完再放, 不然被選單蓋住
		level_due = false
		for who in sim.party():
			level_up(sim.hero if who == 0 else sim.mates[who - 1].hero)
	var hit := sim.hero_hit
	for m in sim.mates:
		hit = maxf(hit, m.hero_hit)
	if hit > last_hit + 0.05:
		hurt_t = maxf(hurt_t, 0.35)
		hurt_who |= hurting(sim)
	last_hit = hit
	if sim.beast_hp < last_beast - 0.0001:
		bite_t = 0.2
		if bite_cd <= 0.0:  # 被咬的地方冒一下紅色的爪痕
			bite_cd = 0.14
			var at := sim.beast + Vector2.from_angle(randf() * TAU) * Vector2(150, 70) + Vector2(0, 10)
			emit(CLAW, at, Vector2.ZERO, 0.3, 14.0, Color("ff4a3a"))
	elif sim.beast_hp > last_beast + 0.5:
		mend_t = 0.3
	lag_beast = maxf(lag_beast, sim.beast_hp)
	last_beast = sim.beast_hp


func add_shot(from: Vector2, to: Vector2, tag: String) -> void:
	var s := Shot.new()
	s.big = tag.ends_with("+")
	s.tag = tag.trim_suffix("+")
	s.from = from
	s.to = to
	s.seed = randf() * 100.0
	var dist := from.distance_to(to)
	if MUZZLE.has(s.tag) and not (host != null and host.settings.calm):  # 塔開火: 塔口往目標噴兩三點火光, 才看得出是哪座塔在打
		var dir := from.direction_to(to)
		for i in 3:
			emit(GLINT, from + dir * 10.0, (dir.rotated(randf_range(-0.6, 0.6)) * randf_range(60, 140)), randf_range(0.12, 0.2), 5.0, MUZZLE[s.tag])
	match s.tag:
		"飛刀":
			s.life = clampf(dist / 1700.0, 0.07, 0.16)
		"箭塔":
			s.life = clampf(dist / 1500.0, 0.07, 0.2)
		"冰霜塔":
			s.life = clampf(dist / 1100.0, 0.08, 0.25)
		"十字弩":
			s.life = clampf(dist / 1500.0, 0.12, 0.24)
		"長矛":
			s.life = 0.24
		"迴旋鏢":
			s.life = 0.6
		"隕石":
			s.life = 0.14
		"砲塔":
			s.life = 0.16
		"毒霧塔":
			s.life = 0.24
		"攻城蟲":
			s.life = 0.3
		"落雷":
			s.life = 0.2
			bolts.append(s)
			add_ring(to, 34.0 if s.big else 26.0, Color("fff3a0"), 0.2, "落點", 0.0)
			return
		"連鎖閃電", "雷塔":
			s.life = 0.16
			bolts.append(s)
			return
		_:
			s.life = 0.08
			bolts.append(s)
			return
	if flying.size() >= MAX_FLY:
		flying.pop_front()
	flying.append(s)


func add_ring(pos: Vector2, r: float, color: Color, life: float, tag: String, dir: float) -> void:
	if rings.size() >= MAX_RINGS:
		rings.pop_front()
	var b := Ring.new()
	b.big = tag.ends_with("+")
	b.tag = tag.trim_suffix("+")
	b.pos = pos
	b.r = r
	b.color = color
	b.life = life
	b.dir = dir
	b.seed = randf() * TAU
	match b.tag:
		"火環":
			b.life = 0.4
			if b.big:  # 煉獄環: 圈上留下往上飄的火星
				for i in 12:
					emit(GLINT, pos + Vector2.from_angle(b.seed + TAU * i / 12.0) * r * randf_range(0.7, 1.0), Vector2(randf_range(-20, 20), randf_range(-90, -40)), randf_range(0.5, 0.8), 6.0, EMBER if i % 2 == 0 else FIRE)
		"寒霜":
			b.life = 0.45
			Alive.mark(pos, r, true, Time.get_ticks_msec() / 1000.0)
			for i in (10 if b.big else 5):
				emit(GLINT, pos + Vector2.from_angle(randf() * TAU) * r * randf_range(0.4, 1.0), Vector2(randf_range(-15, 15), randf_range(10, 40)), randf_range(0.5, 0.9), 5.0, Color.WHITE if i % 2 == 0 else ICE)
		"血鐮":
			b.life = 0.26
			if b.big:  # 血月鐮: 血滴飛回英雄身上
				for i in 6:
					var from := pos + Vector2.from_angle(randf() * TAU) * r * 0.8
					emit(GLINT, from, (pos - from) / 0.3, 0.3, 6.0, BLOOD)
		"隕石":
			b.age = -0.14
			b.life = 0.5
		"砲塔":
			b.age = -0.16
			b.life = 0.4
		"自爆蟲":
			b.life = 0.4
			boom(b)
		"聖光":
			b.life = 0.55
			for i in (14 if b.big else 7):
				emit(GLINT if i % 3 > 0 else PLUS, pos + Vector2.from_angle(randf() * TAU) * r * randf_range(0.2, 0.9), Vector2(0, randf_range(-80, -40)), randf_range(0.5, 0.9), 7.0, Color("fff3a0"))
			mend_t = 0.3
		"修補塔":
			b.life = 0.5
			for i in (5 if b.big else 3):
				emit(PLUS, pos + Vector2(randf_range(-16, 16), randf_range(-30, -10)), Vector2(0, randf_range(-60, -35)), randf_range(0.5, 0.8), 8.0, GOLD.lerp(HEAL, 0.5) if b.big and i % 2 == 0 else HEAL)
		"治療者":
			b.life = 0.45
			for i in 4:
				emit(PLUS, pos + Vector2.from_angle(b.seed + TAU * i / 4.0) * r * 0.6, Vector2(0, -40), 0.6, 7.0, Color("5fd08a"))
		"頭目":
			b.life = 0.7
		"落雷":
			b.life = 0.3
		"偷":  # 竊食蟲偷到養分: 一串綠光從英雄身上飛到牠身上
			b.life = 0.5
			if not heroes_at.is_empty():
				var hero_at := heroes_at[0]
				for at in heroes_at:
					if pos.distance_squared_to(at) < pos.distance_squared_to(hero_at):
						hero_at = at
				for i in 6:
					emit(GLINT, hero_at + Vector2(randf_range(-10, 10), randf_range(-24, 0)), (pos - hero_at) / 0.35 + Vector2(randf_range(-40, 40), randf_range(-40, 40)), 0.35, 7.0, Color("8cff7a"))
		"鐵殼":  # 小傷害被殼擋掉: 一小撮白色火花
			b.life = 0.2
			for i in 3:
				emit(GLINT, pos + Vector2(randf_range(-6, 6), randf_range(-14, -4)), Vector2(randf_range(-110, 110), randf_range(-150, -60)), 0.22, 4.0, Color("fff3c8"))
		"爆囊":  # 爆囊蟲爆開: 一灘黃綠的濺液
			b.life = 0.4
			for i in 8:
				var a := TAU * i / 8.0 + randf_range(-0.2, 0.2)
				emit(SHARD, pos, Vector2.from_angle(a) * randf_range(90, 170), randf_range(0.25, 0.4), 6.0, VENOM if i % 2 == 0 else Color("c8ff6a"))
		"震地錘":  # 揚起的土和碎石往外噴
			b.life = 0.5 if b.big else 0.4
			for i in (10 if b.big else 6):
				var a := b.seed + TAU * i / (10.0 if b.big else 6.0) + randf_range(-0.2, 0.2)
				emit(SHARD if i % 2 == 0 else SMOKE, pos + Vector2.from_angle(a) * r * 0.3, Vector2.from_angle(a) * randf_range(120, 220) + Vector2(0, -60), randf_range(0.3, 0.5), 6.0 if i % 2 == 0 else 14.0, Color("8a7258") if i % 2 == 0 else Color(0.6, 0.52, 0.42, 0.5))
		"旋風":  # 葉子和沙塵被捲進中間
			b.life = 0.7 if b.big else 0.55
			for i in (9 if b.big else 6):
				var a := b.seed + TAU * i / (9.0 if b.big else 6.0)
				var from := pos + Vector2.from_angle(a) * r * randf_range(0.7, 1.0)
				emit(GLINT if i % 3 > 0 else SHARD, from, (pos - from) / 0.45 + Vector2.from_angle(a + PI / 2.0) * 160.0, 0.45, 5.0, Color("bfe6d8") if i % 3 > 0 else Color("7fae5a"))
	rings.append(b)


# 爆炸落地的那一下: 碎石和煙 (砲彈、隕石等到飛到了才放)
func boom(b: Ring) -> void:
	var rock := Color("6b5a4a") if b.tag != "自爆蟲" else Color("ff6a3d")
	var many := 6 if b.big else 4
	Alive.mark(b.pos, b.r, false, Time.get_ticks_msec() / 1000.0)  # 地上留一塊焦黑
	for i in many:
		var a := randf() * TAU
		emit(SHARD, b.pos + Vector2.from_angle(a) * 8.0, Vector2.from_angle(a) * randf_range(90, 230) + Vector2(0, -90), randf_range(0.3, 0.55), randf_range(4, 7), rock if i % 3 > 0 else FIRE)
	for i in 2:
		emit(SMOKE, b.pos + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * b.r * 0.35, Vector2(randf_range(-20, 20), randf_range(-50, -20)), randf_range(0.5, 0.8), minf(b.r * 0.3, 20.0), Color(0.25, 0.22, 0.24, 0.4))


func add_num(pos: Vector2, amount: float) -> void:
	if amount >= D.SHOCK_POWER:
		return  # 震波道具: 那個數字只是「一定打死」的意思, 跳出 9999 會被當成 bug
	var key := Vector2i((pos / NUM_CELL).floor())
	var old: Num = num_at.get(key)
	if old != null and old.age < MERGE:
		old.amount += amount
		old.text = str(roundi(old.amount))
		old.bump = 0.1
		return
	if nums.size() >= MAX_NUMS or (amount < NUM_SMALL and nums.size() >= NUMS_BUSY):
		return
	var n := Num.new()
	n.pos = pos + Vector2(randf_range(-6, 6), -22)
	if old != null and old.age < 0.6:  # 上一個數字還在: 錯開, 不要疊在一起
		n.pos.x += 22.0 if int(old.pos.x) % 2 == 0 else -22.0
		n.pos.y += 8.0
	n.amount = amount
	n.text = str(roundi(amount))
	n.bump = 0.1
	n.key = key
	num_at[key] = n
	nums.append(n)


# 怪死掉: 幾片照牠顏色的碎片加一團煙; 精英和頭目更多更大。crowd: 這一幀死很多隻, 每隻少放一點
func die(pos: Vector2, kind: String, elite: bool, crowd: bool) -> void:
	var color: Color = Draw.ENEMY_COLORS.get(kind, Color("6a3c8e"))
	var boss := kind == "角獸王" or kind == "深淵母巢" or kind == "酸霧女王"
	var size: float = D.ENEMIES[kind].size if D.ENEMIES.has(kind) else 12.0
	var many := 20 if boss else (8 if elite else (1 if crowd else 3))
	var push := 2.0 if boss else (1.5 if elite else 1.0)
	for i in many:
		var a := randf() * TAU
		var tint := color.lightened(0.25) if i % 3 == 1 else color  # 不混亮藍色的碎片: 會被看成經驗
		emit(SHARD, pos + Vector2.from_angle(a) * size * 0.4, Vector2.from_angle(a) * randf_range(60, 190) * push + Vector2(0, -70), randf_range(0.3, 0.5) * push, randf_range(5, 8) * push, tint)
	for i in (8 if boss else (3 if elite else (0 if crowd else 1))):
		emit(SMOKE, pos + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * size * 0.6 * push, Vector2(randf_range(-15, 15), randf_range(-45, -20)), randf_range(0.35, 0.6) * push, size * 0.9, Color(color.darkened(0.2).lerp(Color(0.85, 0.85, 0.9), 0.4), 0.4))
	if elite and not boss:
		add_ring(pos, size * 3.5, GOLD, 0.4, "", 0.0)


# 撿到經驗或養分: 英雄身上一顆往上的光點 (原本還有一個縮進去的小圈; 連續撿的時候英雄身上一直閃, 拿掉)
func got(at: Vector2, color: Color) -> void:
	emit(GLINT, at + Vector2(randf_range(-10, 10), -14), Vector2(0, -60), 0.35, 5.0, color.lightened(0.4))


func level_up(at: Vector2) -> void:
	add_ring(at, 90.0, GOLD, 0.7, "升級", 0.0)
	for i in 6:
		emit(GLINT, at + Vector2.from_angle(TAU * i / 6.0) * randf_range(14, 30), Vector2(randf_range(-20, 20), randf_range(-150, -70)), randf_range(0.5, 0.9), 7.0, GOLD if i % 2 == 0 else Color.WHITE)


# 聽到蓋塔的聲音: 找出哪個塔位是新蓋的或剛升級的
func built(sim: Sim) -> void:
	for t in sim.towers:
		if tower_lv.get(t.slot, 0) == t.lv:
			continue
		tower_lv[t.slot] = t.lv
		var at := sim.slot_pos(t.slot)
		var top := t.lv >= D.TOWER_MAX_LV
		add_ring(at, 70.0 if top else 48.0, GOLD, 0.6 if top else 0.45, "蓋塔", 0.0)
		for i in (8 if top else 4):
			emit(GLINT, at + Vector2(randf_range(-14, 14), randf_range(-30, 6)), Vector2(randf_range(-70, 70), randf_range(-140, -50)), randf_range(0.4, 0.8), 6.0, GOLD if i % 3 > 0 else Color.WHITE)


func emit(kind: int, pos: Vector2, vel: Vector2, life: float, size: float, color: Color) -> void:
	var i := bit_next
	bit_next = (bit_next + 1) % MAX_BITS
	if bit_age[i] >= bit_life[i]:
		bit_alive += 1
	bit_kind[i] = kind
	bit_pos[i] = pos
	bit_vel[i] = vel
	bit_age[i] = 0.0
	bit_life[i] = life
	bit_size[i] = size
	bit_color[i] = color


# ---- 計時 ----

func age(delta: float, g: Game) -> void:
	var sim := g.sim
	gem_cd -= delta
	orb_cd -= delta
	bite_cd -= delta
	bite_t = maxf(0.0, bite_t - delta)
	mend_t = maxf(0.0, mend_t - delta)
	if bite_t <= 0.0:
		lag_beast = move_toward(lag_beast, sim.beast_hp, sim.beast_max * 0.3 * delta)
	if hurt_t > 0.0:
		hurt_t = maxf(0.0, hurt_t - delta)
		if hurt_t <= 0.0:
			hurt_who = 0
		edge.queue_redraw()
	var keep := 0
	for s in flying:
		s.age += delta
		if s.age < s.life:
			flying[keep] = s
			keep += 1
		else:
			land(s)
	flying.resize(keep)
	keep = 0
	for s in bolts:
		s.age += delta
		if s.age < s.life:
			bolts[keep] = s
			keep += 1
	bolts.resize(keep)
	if bolts.size() > MAX_BOLTS:
		bolts = bolts.slice(bolts.size() - MAX_BOLTS)
	keep = 0
	for b in rings:
		var before := b.age
		b.age += delta
		if before < 0.0 and b.age >= 0.0:
			boom(b)
		if b.age < b.life:
			rings[keep] = b
			keep += 1
	rings.resize(keep)
	keep = 0
	for n in nums:
		n.age += delta
		n.bump = maxf(0.0, n.bump - delta)
		if n.age < NUM_LIFE:
			nums[keep] = n
			keep += 1
		elif num_at.get(n.key) == n:
			num_at.erase(n.key)
	nums.resize(keep)
	dust(sim, Sprites.back)
	if bit_alive > 0:
		var alive := 0
		for i in MAX_BITS:
			if bit_age[i] >= bit_life[i]:
				continue
			bit_age[i] += delta
			if bit_age[i] >= bit_life[i]:
				continue
			alive += 1
			var kind := bit_kind[i]
			if kind >= CROSS:
				continue
			var v := bit_vel[i]
			if kind == SHARD:
				v = v * (1.0 - 3.0 * delta) + Vector2(0, 420.0 * delta)
				bit_vel[i] = v
			elif kind == SMOKE:
				v *= 1.0 - 2.0 * delta
				bit_vel[i] = v
			bit_pos[i] += v * delta
		bit_alive = alive


# 走路、戰車在走時揚起一點土: 英雄每走一步腳下一小撮, 戰車輪子 (和前面馬車的輪子) 後面一撮。水上 (河、湖、橋) 不揚。deep: 2.5D 的戰車比較高, 輪子著地的地方在比較下面
func dust(sim: Sim, deep := false) -> void:
	if sim.state != "play":
		return
	for who in sim.party():
		var m: Dictionary = {} if who == 0 else sim.mates[who - 1]
		var at: Vector2 = sim.hero if who == 0 else m.hero
		var down: float = sim.down if who == 0 else m.down
		var last: Vector2 = dust_at.get(who, at)
		if down > 0.0 or not dust_at.has(who) or last.distance_to(at) > STEP_GAP * 4.0:  # 第一次、倒下、復活、被傳送: 從新的位置重新算
			dust_at[who] = at
			continue
		if last.distance_to(at) < STEP_GAP:
			continue
		dust_at[who] = at
		var feet := at + FEET
		if Terrain.wet(sim, feet, 0.0):
			continue
		var back := last.direction_to(at) * -1.0
		for i in 2:
			emit(SMOKE, feet + Vector2(randf_range(-4, 4), randf_range(-2, 2)), back * randf_range(10, 26) + Vector2(randf_range(-12, 12), randf_range(-14, -4)), randf_range(0.35, 0.5), randf_range(2.5, 4.0), DUST)
	if is_nan(wheel_x) or absf(sim.beast.x - wheel_x) > WHEEL_GAP * 4.0:
		wheel_x = sim.beast.x
		return
	if sim.beast.x - wheel_x < WHEEL_GAP:
		return
	wheel_x = sim.beast.x
	var body: Rect2 = D.WAGON_BODY[sim.wagon_lv]
	for wheel in [Vector2(body.position.x + body.size.x * 0.3, body.end.y - 24.0), Vector2(body.position.x + body.size.x * 0.68, body.end.y - 24.0),
			Vector2(D.CART_BODY.position.x + D.CART_BODY.size.x * 0.22, D.CART_BODY.end.y - 14.0), Vector2(D.CART_BODY.position.x + D.CART_BODY.size.x * 0.55, D.CART_BODY.end.y - 14.0)]:
		var p: Vector2 = sim.beast + wheel + Vector2(0, 34.0 if deep else 0.0)
		if Terrain.wet(sim, p, 0.0):
			continue
		emit(SMOKE, p + Vector2(randf_range(-10, -2), randf_range(-3, 3)), Vector2(randf_range(-40, -18), randf_range(-16, -4)), randf_range(0.5, 0.75), randf_range(3.5, 5.5), DUST)


# 飛的東西到了: 冰碎開、毒液濺開、石頭砸在巨獸身上
func land(s: Shot) -> void:
	match s.tag:
		"冰霜塔":
			for i in (6 if s.big else 4):
				emit(GLINT, s.to, Vector2.from_angle(randf() * TAU) * randf_range(40, 110), 0.3, 6.0, Color.WHITE if i % 2 == 0 else ICE)
		"毒霧塔":
			add_ring(s.to, 0.0, VENOM, 0.7, "毒地", 0.0)  # 地上留一灘毒 (沙子軒 #246 的圖), 慢慢淡掉
			for i in 5:
				emit(SHARD, s.to, Vector2.from_angle(randf() * TAU) * randf_range(50, 120) + Vector2(0, -80), 0.35, 5.0, VENOM)
		"攻城蟲":
			for i in 5:
				emit(SHARD, s.to + Vector2(0, -20), Vector2.from_angle(randf() * TAU) * randf_range(60, 150) + Vector2(0, -90), 0.4, 6.0, Color("8a7a5a"))
			emit(SMOKE, s.to + Vector2(0, -20), Vector2(0, -30), 0.5, 16.0, Color(0.5, 0.45, 0.4, 0.5))


# ---- 畫 ----

static func make_tri() -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector2Array([Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


static func dot(g: Game, at: Vector2, r: float, color: Color) -> void:
	g.draw_mesh(Draw.disc, null, Transform2D(0.0, Vector2(r, r), 0.0, at), color)


# 尖端朝 angle 的三角形: 底在 at, 長 length, 底的一半寬 half
static func spike(g: Game, at: Vector2, angle: float, length: float, half: float, color: Color) -> void:
	g.draw_mesh(tri, null, Transform2D(angle, Vector2(length, half), 0.0, at), color)


static func rnd(x: float) -> float:
	return fposmod(sin(x * 12.9898) * 43758.5453, 1.0)


static func ease_out(t: float) -> float:
	return 1.0 - (1.0 - t) * (1.0 - t)


# 毒池: 畫在怪的腳下 (view/draw.gd 在畫怪之前呼叫)。深綠的一灘、邊緣一圈亮綠、裡面冒泡
func zones(g: Game, now: float) -> void:
	if tri == null:
		tri = make_tri()
	for z in g.sim.zones:
		var at: Vector2 = z.pos
		var r: float = z.r
		if at.distance_to(g.camera.position) > 1100.0 / g.camera.zoom.x + r:
			continue
		var fade := minf(1.0, z.t)
		var thick := 0.34 if r < 80.0 else 0.22  # 大片的毒池淡一點, 才看得到裡面的怪
		var pic := art(g, "poison", false, at, Vector2(r * 2.1, r * 1.6), 0.0, Color(1, 1, 1, (thick + 0.25) * fade))  # V2 的毒池 (淡一點才看得到裡面的怪); 泡泡照畫
		if not pic:
			dot(g, at, r, Color(0.1, 0.32, 0.12, thick * fade))
		for i in (0 if pic else 3):
			var off := Vector2.from_angle(at.x + i * 2.1 + now * 0.4) * r * 0.35
			dot(g, at + off, r * 0.45, Color(0.45, 0.9, 0.2, thick * 0.45 * fade))
		g.draw_arc(at, r, 0, TAU, 28, Color(0.65, 1.0, 0.3, 0.45 * fade), 2)
		for i in 2 + int(r / 45.0):
			var phase := fposmod(now * (0.7 + 0.3 * rnd(i + at.y)) + rnd(i * 3.1 + at.x), 1.0)
			var where := at + Vector2.from_angle(rnd(i + at.x) * TAU) * r * 0.8 * rnd(i * 1.7 + at.y)
			if phase < 0.85:
				g.draw_arc(where + Vector2(0, -6.0 * phase), 2.0 + 4.0 * phase, 0, TAU, 8, Color(0.75, 1.0, 0.45, 0.5 * fade), 1.5)
			else:  # 泡泡破掉
				for side: float in [-1.0, 1.0]:
					g.draw_line(where + Vector2(side * 4, -8), where + Vector2(side * 8, -11), Color(0.75, 1.0, 0.45, 0.5 * fade), 1.5)


func draw(g: Game, now: float) -> void:
	if tri == null:
		tri = make_tri()
	for b in rings:
		if b.age >= 0.0:
			draw_ring(g, b, now)
	axes(g, now)
	for s in flying:
		draw_fly(g, s)
	for s in bolts:
		draw_bolt(g, s)
	draw_bits(g)
	beast_bar(g)
	if g.settings.numbers and not over_night():  # 設定裡可以關掉傷害數字
		draw_nums(g)


# 旋斧: 繞著英雄轉的斧頭, 後面拖一段弧; 進化 (風暴斧) 變大、雙刃、拖橘色的火
func axes(g: Game, now: float) -> void:
	var sim := g.sim
	for who in sim.party():
		sim.swap(who)
		if sim.down <= 0.0 and sim.weapons.has("旋斧"):
			var n: int = sim.weapons["旋斧"]
			var big: bool = sim.evolved.has("旋斧")
			var reach := sim.axe_reach()
			var scale := 2.1 if big else 1.7
			for i in n:
				var a := now * 6.0 + TAU * i / n
				var at := sim.hero + Vector2.from_angle(a) * reach
				g.draw_arc(sim.hero, reach, a - (1.0 if big else 0.6), a, 8, Color(FIRE if big else STEEL, 0.22), 10.0 if big else 6.0)
				if big:
					g.draw_arc(sim.hero, reach, a - 0.5, a, 6, Color(EMBER, 0.4), 4.0)
				var spin := now * 14.0 + i
				if art(g, "axe", big, at, Vector2.ZERO, spin):  # 有圖就畫圖 (自己轉), 後面的弧照畫
					continue
				var along := Vector2.from_angle(spin)
				g.draw_line(at - along * 9.0 * scale, at + along * 9.0 * scale, WOOD, 2.5 * scale)
				for side: float in ([-1.0, 1.0] if big else [1.0]):
					var head := at + along * 5.0 * scale
					var out := along.orthogonal() * side
					spike(g, head + out * 8.0 * scale, out.angle() + PI, 8.0 * scale, 6.0 * scale, Color("ff8a4a") if big else Color("9aa3b5"))  # 斧刃: 靠柄的地方窄, 刃口寬
					g.draw_line(head + out * 8.0 * scale - along * 6.0 * scale, head + out * 8.0 * scale + along * 6.0 * scale, Color.WHITE if not big else EMBER, 3.0)
		sim.swap(who)


# V2 的武器特效圖 (assets/v2/fx_*.png; big: 進化後的 _evo): 中心放在 at, 畫成 size 大 (不給就照原尺寸), 轉 angle。
# 素材圖關掉或圖不見回傳 false, 由呼叫的人用程式畫
func art(g: Game, id: String, big: bool, at: Vector2, size := Vector2.ZERO, angle := 0.0, color := Color.WHITE) -> bool:
	if not Sprites.on:
		return false
	var tex := Sprites.sheet((id if id.begins_with("v2_") else "v2_fx_" + id) + ("_evo" if big else ""))  # v2_ 開頭: 直接是圖的名字
	if tex == null:
		return false
	if size == Vector2.ZERO:
		size = tex.get_size()
	g.draw_set_transform(at.round(), angle)
	g.draw_texture_rect(tex, Rect2((-size / 2.0).round(), size.round()), false, color)
	g.draw_set_transform(Vector2.ZERO)
	return true


# 素材圖模式下, 飛出去的東西用素材包的圖 (view/sprites.gd 的 SHOTS); 沒有圖就回傳 false, 由呼叫的人用程式畫
func sprite_shot(g: Game, tag: String, at: Vector2, dir: Vector2) -> bool:
	var img := Sprites.pick(Sprites.SHOTS, tag)
	if img.is_empty():
		return false
	Sprites.put(g, img, at, dir.x < 0.0)
	return true


func draw_fly(g: Game, s: Shot) -> void:
	var t := s.age / s.life
	var dir := s.from.direction_to(s.to)
	var angle := dir.angle()
	var at := s.from.lerp(s.to, t)
	match s.tag:
		"飛刀":
			var k := 2.0 if s.big else 1.6
			g.draw_line(at - dir * (44.0 if s.big else 26.0), at - dir * 6.0, Color(ICE if s.big else GOLD, 0.45), 3.0 * k)
			if s.big:  # 千刃: 多一道白色的殘影
				g.draw_line(at - dir * 30.0, at - dir * 6.0, Color(1, 1, 1, 0.7), 1.5)
			if not art(g, "knife", s.big, at, Vector2(32, 32) if not s.big else Vector2.ZERO, angle - (0.45 if not s.big else 0.0)):  # V2 的刀尖朝右下 (約 26 度); 千刃的扇形朝右
				g.draw_line(at - dir * 10.0 * k, at - dir * 3.0 * k, WOOD, 4.0 * k)
				spike(g, at - dir * 4.0 * k, angle, 15.0 * k, 4.0 * k, STEEL)
		"箭塔":
			if s.big:
				g.draw_line(at - dir * 56.0, at - dir * 20.0, Color(GOLD, 0.5), 4.0)
			if not art(g, "v2_shot_arrow", false, at - dir * 8.0, Vector2(32, 32), angle):  # 沙子軒 #246 的箭 (朝右, 放大 2 倍), 跟著方向轉
				g.draw_line(at - dir * 24.0, at + dir * 2.0, WOOD, 3.0)
				g.draw_line(at - dir * 27.0, at - dir * 19.0, Color("e8e2d0"), 7.0)
				spike(g, at, angle, 12.0, 6.0, GOLD if s.big else STEEL)
		"十字弩":  # 弩箭: 粗短的木桿、鐵頭、後面兩片尾羽; 八方弩多一道金色的拖尾
			var trail := 70.0 if s.big else 40.0
			g.draw_line(at - dir * trail, at - dir * 8.0, Color(GOLD if s.big else Color("e8e2d0"), 0.4 * (1.0 - t * 0.5)), 4.0 if s.big else 3.0)
			if not art(g, "crossbow", false, at - dir * 8.0, Vector2.ZERO, angle, GOLD.lerp(Color.WHITE, 0.5) if s.big else Color.WHITE):  # V2 弩箭朝右, 跟著方向轉 (八方弩的圖是一整圈, 不是單支箭, 不用)
				g.draw_line(at - dir * 26.0, at, Color("3a2416"), 7.0)
				g.draw_line(at - dir * 26.0, at, WOOD, 4.0)
				for side: float in [-1.0, 1.0]:
					g.draw_line(at - dir * 26.0, at - dir * 18.0 + dir.orthogonal() * side * 7.0, Color("c8402a") if s.big else Color("e8e2d0"), 3.0)
				spike(g, at + dir * 4.0, angle, 13.0, 8.0, GOLD if s.big else STEEL)
		"冰霜塔":
			g.draw_line(at - dir * 34.0, at - dir * 4.0, Color(ICE, 0.45), 6.0)
			if not sprite_shot(g, s.tag, at, dir):
				spike(g, at, angle, 16.0, 7.0, ICE)
				spike(g, at, angle + PI, 12.0, 7.0, Color("d8f4ff"))
			if s.big:
				g.draw_line(at - dir * 6.0, at + dir * 8.0, Color.WHITE, 2.0)
		"長矛":
			var head := s.from.lerp(s.to, ease_out(minf(1.0, t * 1.6)))
			var fade := 1.0 - t
			var tint := GOLD if s.big else STEEL
			g.draw_line(s.from, head, Color(tint, 0.35 * fade), 10.0 if s.big else 7.0)
			g.draw_line(s.from, head, Color(1, 1, 1, 0.6 * fade), 2.0)
			if art(g, "spear", s.big, head - dir * 26.0, Vector2(64, 24 if s.big else 16) * 1.25, angle, Color(1, 1, 1, minf(1.0, fade * 3.0))):  # V2 的矛朝右
				pass
			else:
				g.draw_line(head - dir * 70.0, head, Color(WOOD, minf(1.0, fade * 3.0)), 5.0)
				spike(g, head, angle, 24.0, 8.0, Color(tint, minf(1.0, fade * 3.0)))
			if s.big and not Sprites.on:  # 三叉戟: 兩邊各多一根尖
				for side: float in [-1.0, 1.0]:
					spike(g, head - dir * 2.0 + dir.orthogonal() * side * 10.0, angle, 17.0, 5.0, Color(tint, minf(1.0, fade * 3.0)))
		"迴旋鏢":
			var home := s.from if t < 0.5 or g.sim.party() > 1 else s.from.lerp(g.sim.hero, (t - 0.5) * 2.0)  # 回程追著英雄現在的位置
			for ghost in 3:  # 後面兩個越來越淡的殘影
				var gt := maxf(0.0, t - ghost * 0.05)
				var where := home.lerp(s.to, sin(gt * PI))
				var spin := gt * 30.0 + s.seed
				var alpha := 1.0 if ghost == 0 else 0.35 / ghost
				if art(g, "boomerang", s.big, where, Vector2(36, 36), spin, Color(1, 1, 1, alpha)):
					continue
				if s.big:  # 雙月刃: 淡紫色的彎月
					g.draw_arc(where, 20.0, spin, spin + PI * 1.2, 10, Color(0.72, 0.62, 1.0, alpha), 9.0)
					g.draw_arc(where, 23.0, spin + 0.2, spin + PI, 8, Color(1, 1, 1, alpha), 3.0)
				else:
					var arm := Vector2.from_angle(spin)
					g.draw_line(where, where + arm * 20.0, Color(Color("e8b86a"), alpha), 7.0)
					g.draw_line(where, where + arm.rotated(1.9) * 20.0, Color(Color("b8813a"), alpha), 7.0)
					if ghost == 0:
						dot(g, where, 4.5, Color("fff0c8"))
		"隕石":
			at = s.from.lerp(s.to, t * t)
			var hot := Color("9fd0ff") if s.big else FIRE
			var size := 13.0 if s.big else 10.0
			g.draw_line(at - dir * 90.0, at, Color(hot, 0.35), size * 1.6)
			g.draw_line(at - dir * 60.0, at, Color(EMBER if not s.big else Color.WHITE, 0.7), size * 0.6)
			if not art(g, "meteor", s.big, at - dir * 10.0, Vector2.ZERO, angle - 0.95):  # V2 的隕石往右下 (約 55 度) 掉
				dot(g, at, size + 3.0, hot)
				dot(g, at + dir * 2.0, size - 2.0, Color("5a3a2a") if not s.big else Color("e8f4ff"))
			g.draw_arc(s.to, 18.0, 0, TAU, 16, Color(hot, 0.5 * t), 2.0)  # 落點先亮一圈
		"砲塔":
			var lift := Vector2(0, -sin(t * PI) * 36.0)
			dot(g, at + Vector2(0, 4), 5.0, Color(0, 0, 0, 0.25))
			if s.big:
				dot(g, at + lift - dir * 8.0, 6.0, Color(FIRE, 0.6))
			if not sprite_shot(g, s.tag, at + lift, dir):
				dot(g, at + lift, 8.0 if s.big else 6.0, Color("2e2f38"))
				dot(g, at + lift + Vector2(-2, -2), 2.0, Color("8a8f9c"))
		"毒霧塔":
			var up := Vector2(0, -sin(t * PI) * 44.0)
			dot(g, at + up - dir * 10.0, 3.0, Color(VENOM, 0.5))
			dot(g, at + up - dir * 18.0, 2.0, Color(VENOM, 0.35))
			if not sprite_shot(g, s.tag, at + up, dir):
				dot(g, at + up, 8.0 if s.big else 6.0, Color("4f9a2a"))
				dot(g, at + up + Vector2(-2, -2), 2.5, Color("c8ff8a"))
		"攻城蟲":
			var arc := Vector2(0, -sin(t * PI) * 70.0 - 20.0 * t)
			dot(g, at + Vector2(0, 6), 6.0, Color(0, 0, 0, 0.25))
			dot(g, at + arc, 8.0, Color("7a6a4a"))
			dot(g, at + arc + Vector2(-2, -2), 3.0, Color("a89a72"))


# 電: 每 0.04 秒換一次鋸齒, 外面一層光、裡面一條亮芯
func draw_bolt(g: Game, s: Shot) -> void:
	var t := s.age / s.life
	var fade := 1.0 - t
	if s.tag == "":  # 沒說是誰打的: 一條線
		g.draw_line(s.from, s.to, Color(GOLD, fade), 3)
		return
	var glow := Color("5fb8ff")
	var core := Color("d8f6ff")
	var amp := 9.0
	var wide := 3.0
	if s.tag == "落雷":
		glow = Color("b98cff") if s.big else Color("ffc23a")
		core = Color.WHITE if s.big else Color("fff6c0")
		amp = 16.0
		wide = 6.0 if s.big else 4.0
	elif s.tag == "雷塔":
		glow = Color("b98cff")
		core = Color("f0e0ff")
		wide = 4.0 if s.big else 3.0
	elif s.big:  # 雷霆鎖鏈
		glow = Color("3f8cff")
		core = Color.WHITE
		wide = 5.0
		amp = 12.0
	var frame := 0.0 if g.settings.calm else floorf(s.age / 0.04)  # 減少閃光: 電的形狀不跟著翻
	if s.tag == "落雷" or s.tag == "連鎖閃電" or s.tag == "雷塔":  # V2 的電: 拉成起點到終點那麼長, 每 0.04 秒左右翻一次 (閃爍); 外面那層光照畫
		var d := s.to - s.from
		var id: String = {"落雷": "thunder", "連鎖閃電": "chain"}.get(s.tag, "lightning")
		var tex := Sprites.sheet("v2_shot_lightning" if id == "lightning" else "v2_fx_" + id) if Sprites.on else null  # 雷塔: 沙子軒 #246 的電 (橫的)
		if tex != null:
			var w := tex.get_size().x * (1.5 if s.big else 1.0) if id == "thunder" else tex.get_size().y * (1.5 if s.big else 1.0) * (2.0 if id == "lightning" else 1.0)  # 雷塔的電 16 像素高: 放大 2 倍 (一格 2×2)
			var flip := -1.0 if int(frame) % 2 == 1 else 1.0
			var tint := Color("d8c4ff") if s.big else Color.WHITE
			g.draw_line(s.from, s.to, Color(glow, 0.25 * fade), wide * 3.0)
			if id == "thunder":  # 圖是直的 (上到下)
				g.draw_set_transform((s.from + s.to) / 2.0, d.angle() - PI / 2.0, Vector2(flip, 1.0))
				g.draw_texture_rect(tex, Rect2(Vector2(-w / 2.0, -d.length() / 2.0), Vector2(w, d.length())), false, Color(tint, minf(1.0, fade * 1.6)))
			else:  # 圖是橫的 (左到右)
				g.draw_set_transform((s.from + s.to) / 2.0, d.angle(), Vector2(1.0, flip))
				g.draw_texture_rect(tex, Rect2(Vector2(-d.length() / 2.0, -w / 2.0), Vector2(d.length(), w)), false, Color(tint, minf(1.0, fade * 1.6)))
			g.draw_set_transform(Vector2.ZERO)
			dot(g, s.to, (6.0 + wide * 2.0) * fade, Color(core, 0.9 * fade))
			return
	jag(s.from, s.to, s.seed + frame * 3.7, amp)
	g.draw_polyline(path, Color(glow, 0.28 * fade), wide * 2.5)
	g.draw_polyline(path, Color(core, minf(1.0, fade * 1.6)), wide)
	if s.big or s.tag == "落雷":  # 中間岔出一小段
		var mid := path[path.size() / 2]
		var out := (s.to - s.from).normalized().rotated(0.9 if rnd(s.seed) > 0.5 else -0.9)
		jag(mid, mid + out * (50.0 + 40.0 * rnd(s.seed + 1.0)), s.seed + frame * 5.1, amp * 0.6)
		g.draw_polyline(path, Color(core, 0.8 * fade), wide * 0.5)
	dot(g, s.to, (6.0 + wide * 2.0) * fade, Color(core, 0.9 * fade))
	if s.tag != "落雷":
		dot(g, s.from, 4.0 * fade, Color(glow, 0.7 * fade))


func jag(from: Vector2, to: Vector2, seed: float, amp: float) -> void:
	var d := to - from
	var n := clampi(int(d.length() / 24.0), 2, 12)
	var side := d.orthogonal().normalized()
	path.resize(n + 1)
	for i in n + 1:
		var p := from + d * (float(i) / n)
		if i > 0 and i < n:
			p += side * (rnd(seed + i * 7.13) * 2.0 - 1.0) * amp
		path[i] = p


# 火環的像素動畫 (12/15 試玩: 原本是一張圖直接往外放大, 看不出在燒)。一秒 FIRE_FPS 格, 像手繪的逐格動畫, 全部對齊 2×2 的格子:
# 1. 火圈往外推, 圈上一根根火舌往外、往上竄 (火往上燒), 前半段長高、後半段縮短碎掉;
# 2. 火舌底部白黃、中間橘、尖端深紅, 每格高度都跳一下 (火在晃);
# 3. 圈後面留一圈暗紅的餘燼, 最後幾格火舌變成往上飄的火星。煉獄環: 火舌更密更高, 裡面多一圈慢一拍的火
const FIRE_FPS := 20.0
const FIRE_PX := 2.0
const FIRE_HOT := Color("fff2b0")  # 火舌底部
const FIRE_DEEP := Color("c2361c")  # 火舌尖端、餘燼
const FIRE_GAP := 10.0  # 火舌之間隔多遠 (世界座標)
func fire_ring(g: Game, b: Ring, t: float, now: float) -> void:
	var k := floorf(b.age * FIRE_FPS)  # 第幾格
	var tf := clampf(k / maxf(1.0, b.life * FIRE_FPS - 1.0), 0.0, 1.0)  # 逐格的進度 (0 ～ 1)
	var r := b.r * (0.3 + 0.7 * ease_out(tf))
	var alpha := 0.8 * (1.0 - tf * tf)  # 半透明: 火圈畫在英雄和巨獸身上, 太實會整個蓋住 (Mac 實機檢查問題 7)
	var tall := (1.0 - absf(tf * 2.0 - 0.6) / 1.4) * (1.4 if b.big else 1.0)  # 火舌多高: 前段長高, 後段縮短
	var block := FIRE_PX * 2.0  # 一塊 = 2×2 個美術像素
	for ring: float in ([1.0, 0.62] if b.big else [1.0]):
		var rr: float = r if ring == 1.0 else b.r * (0.3 + 0.7 * ease_out(maxf(0.0, tf - 0.25))) * ring  # 煉獄環裡面那圈慢一拍
		var n := maxi(10, int(TAU * rr / FIRE_GAP))
		for i in n:
			var a := b.seed + TAU * i / n
			var out := Vector2.from_angle(a)
			var side := out.orthogonal()
			var root := b.pos + out * rr
			ember_px(g, root - out * block, Color(FIRE_DEEP, alpha * 0.55), block)  # 圈的內緣: 暗紅的餘燼
			ember_px(g, root, Color(FIRE.lerp(FIRE_HOT, 0.4), alpha * 0.9), block)  # 火圈本身 (連成一整圈)
			if i % 2 == 1:
				continue  # 隔一個長一根火舌, 中間只有火圈
			var h := int(roundf((3.0 + 4.0 * rnd(i * 3.1 + b.seed + k * 0.37)) * tall))  # 這一格火舌幾塊高 (每格都跳)
			var up := (out * 0.6 + Vector2(0, -0.8)).normalized()  # 往外又往上 (火往上燒)
			for j in maxi(h, 0):
				var f := float(j) / maxf(1.0, h - 1.0)  # 0 底部 ～ 1 尖端
				var col := FIRE_HOT.lerp(FIRE, minf(1.0, f * 2.2)) if f < 0.45 else FIRE.lerp(FIRE_DEEP, (f - 0.45) / 0.55)
				var wob := side * sin(now * 19.0 + i * 1.7 + j * 0.9) * FIRE_PX * 1.5 * f  # 越上面晃越大
				var at := root + up * block * (j + 1) + wob
				var wide := 1 if f > 0.55 else 2 if f > 0.2 else 3  # 底部 3 塊寬, 往上變尖
				for w in wide:
					ember_px(g, at + side * block * (w - (wide - 1) / 2.0), Color(col, alpha * (1.0 - 0.3 * f)), block)
			if tf > 0.5 and rnd(i * 7.7 + b.seed) < 0.5:  # 後段: 火舌碎成往上飄的火星
				var rise := (tf - 0.5) / 0.5
				ember_px(g, root + up * (10.0 + 30.0 * rise) + side * 6.0 * (rnd(i + 2.0) - 0.5), Color(EMBER if i % 4 == 0 else FIRE, alpha * 1.4 * (1.0 - rise)), FIRE_PX)
	if tf < 0.2:  # 剛爆開: 英雄身上一小團白黃的光
		dot(g, b.pos, 26.0 * (1.0 - tf * 5.0), Color(FIRE_HOT, 0.3 * (1.0 - tf * 5.0)))


# 一塊方形的火 (邊長 size, 對齊 2 像素的格子)
static func ember_px(g: Game, at: Vector2, color: Color, size: float) -> void:
	if color.a <= 0.01:
		return
	g.draw_rect(Rect2((at / FIRE_PX).floor() * FIRE_PX - Vector2(size, size) / 2.0, Vector2(size, size)), color)


func draw_ring(g: Game, b: Ring, now: float) -> void:
	var t := b.age / b.life
	var fade := 1.0 - t
	var grow := ease_out(t)
	var at := b.pos
	match b.tag:
		"火環":  # 一圈往外燒的火: 橘色的圈、圈上一根根火舌
			if Sprites.on:  # 12/15 試玩: 原本把一張火圈圖直接放大 -> 改成一格一格的像素動畫 (fire_ring)
				fire_ring(g, b, t, now)
				return
			var r := b.r * (0.3 + 0.7 * grow)
			fade = (1.0 - t * t) * 0.45  # 半透明: 火圈就畫在英雄和巨獸身上, 太實會把他們整個蓋住 (Mac 實機檢查問題 7)
			dot(g, at, r, Color(1.0, 0.5, 0.1, 0.05 * (1.0 - t)))
			g.draw_arc(at, r, 0, TAU, 40, Color(Color("ff4a1a") if b.big else FIRE, fade), 7.0 if b.big else 5.0)
			g.draw_arc(at, r - 4.0, 0, TAU, 40, Color(EMBER, fade), 2.0)
			if b.big:  # 煉獄環: 裡面再一圈慢一拍的火
				g.draw_arc(at, r * 0.62, 0, TAU, 32, Color(FIRE, 0.6 * fade), 4.0)
			var n := 12 if b.big else 8
			for i in n:
				var a := b.seed + TAU * i / n
				var tall := (9.0 + 10.0 * rnd(i + b.seed)) * (1.6 if b.big else 1.0) * (0.5 + 0.5 * fade)
				var root := at + Vector2.from_angle(a) * r
				var lean := a + sin(now * 18.0 + i * 1.7) * 0.35
				spike(g, root, lean, tall, 6.0, Color(FIRE if i % 2 == 0 else Color("ff5a2a"), fade))
				spike(g, root, lean, tall * 0.55, 3.0, Color(EMBER, fade))
		"寒霜":  # 淡藍的冰圈, 一根根冰刺往外長
			var r := b.r * (0.5 + 0.5 * grow)
			dot(g, at, r, Color(0.8, 0.95, 1.0, 0.1 * fade))
			if art(g, "frost", b.big, at, Vector2(r, r) * 2.2, 0.0, Color(1, 1, 1, 0.85 * fade)):
				return
			g.draw_arc(at, r, 0, TAU, 7 if b.big else 36, Color(ICE, 0.7 * fade), 3.0)  # 絕對零度: 六角的冰晶
			if b.big:
				g.draw_arc(at, r * 0.7, b.seed, b.seed + TAU, 7, Color(1, 1, 1, 0.8 * fade), 2.0)
				g.draw_arc(at, r, 0, TAU, 36, Color(ICE, 0.6 * fade), 2.0)
			var n := 10 if b.big else 6
			for i in n:
				var a := b.seed + TAU * i / n
				var dir := Vector2.from_angle(a)
				var long := b.r * (0.25 + 0.2 * rnd(i + b.seed)) * (0.4 + 0.6 * grow)
				spike(g, at + dir * (r - long), a, long, 5.0, Color(ICE, 0.6 * fade))
				spike(g, at + dir * (r - long), a, long * 0.7, 2.0, Color(1, 1, 1, 0.7 * fade))
		"血鐮":  # 一道紅色的彎月掃過去; 血月鐮掃一整圈
			var sweep := TAU if b.big else TAU / 3.0
			var start := b.dir - (0.0 if b.big else sweep / 2.0)
			var edge_a := start + sweep * ease_out(minf(1.0, t * 1.7))
			var tail := maxf(start, edge_a - (2.4 if b.big else 1.6))
			g.draw_arc(at, b.r * 0.82, tail, edge_a, 14, Color(Color("c01838"), 0.38 * fade), b.r * (0.14 if b.big else 0.22))
			g.draw_arc(at, b.r * 0.93, tail + 0.2, edge_a, 14, Color(Color("ff4a5e"), minf(1.0, fade * 2.0)), 7.0)
			g.draw_arc(at, b.r * 0.97, maxf(tail, edge_a - 0.8), edge_a, 8, Color(1.0, 0.85, 0.85, fade), 2.5)
			var tip := Vector2.from_angle(edge_a)
			if b.big:  # 血月鐮: 一整圈的刀光跟著轉
				art(g, "scythe", true, at, Vector2(b.r, b.r) * 2.1, edge_a, Color(1, 1, 1, fade))
			elif art(g, "scythe", false, at + tip * b.r * 0.8, Vector2(64, 48) * b.r / 90.0, edge_a + PI, Color(1, 1, 1, minf(1.0, fade * 2.0))):  # 彎月的背朝外
				pass
			g.draw_line(at + tip * b.r * 0.5, at + tip * b.r, Color(1, 1, 1, fade), 3.0)
			if b.big:
				g.draw_arc(at, b.r, 0, TAU, 40, Color(BLOOD, 0.5 * fade), 2.0)
				dot(g, at, b.r, Color(0.6, 0.05, 0.12, 0.08 * fade))
		"隕石", "砲塔", "自爆蟲":  # 爆炸: 先白一下, 火球, 往外的圈, 地上留一塊焦黑
			var hot: Color = Color("ff5a3a") if b.tag == "自爆蟲" else (Color("9fd0ff") if b.tag == "隕石" and b.big else FIRE)
			var r := b.r * (0.35 + 0.65 * grow)
			dot(g, at, b.r * 0.7, Color(0.1, 0.07, 0.07, 0.22 * fade))
			if t < 0.35:
				dot(g, at, b.r * (0.5 + t), Color(1.0, 0.97, 0.8, 0.5 * (1.0 - t / 0.35)))
			dot(g, at, r * 0.75, Color(hot, 0.35 * fade * fade))
			dot(g, at, r * 0.45, Color(EMBER, 0.45 * fade * fade))
			g.draw_arc(at, r, 0, TAU, 40, Color(hot, 0.7 * fade), 5.0)
			if b.tag == "砲塔" and b.big:  # 震地砲: 地面裂開、多一圈土色的震波
				g.draw_arc(at, r * 1.15, 0, TAU, 40, Color(0.55, 0.4, 0.25, 0.8 * fade), 4.0)
				for i in 7:
					var a := b.seed + TAU * i / 7.0
					jag(at + Vector2.from_angle(a) * b.r * 0.15, at + Vector2.from_angle(a) * b.r * (0.5 + 0.5 * grow), b.seed + i, 6.0)
					g.draw_polyline(path, Color(0.2, 0.13, 0.08, 0.8 * fade), 3.0)
			if b.tag == "隕石":
				for i in 8:
					var a := b.seed + TAU * i / 8.0
					spike(g, at + Vector2.from_angle(a) * r * 0.9, a, (18.0 if b.big else 12.0) * fade, 5.0, Color(hot, fade))
		"落雷":  # 雷暴落點爆開: 紫白的電圈
			var r := b.r * (0.4 + 0.6 * grow)
			dot(g, at, r, Color(0.8, 0.7, 1.0, 0.16 * fade))
			g.draw_arc(at, r, 0, TAU, 9, Color(1, 1, 1, fade), 3.0)
			g.draw_arc(at, r * 0.8, b.seed, b.seed + TAU, 7, Color(Color("b98cff"), fade), 3.0)
		"震地錘":  # 錘子敲地: 貼地壓扁的土色震波, 中間一圈亮白; 地裂多兩圈和往外裂開的地縫
			art(g, "hammer", b.big, at + Vector2(0, 10), Vector2(b.r * 1.6, b.r * (0.9 if b.big else 1.05)), 0.0, Color(1, 1, 1, minf(1.0, fade * 1.5)))  # V2 地上裂開的那塊
			g.draw_set_transform(at + Vector2(0, 10), 0, Vector2(1, 0.5))
			var r := b.r * (0.25 + 0.75 * grow)
			g.draw_circle(Vector2.ZERO, r, Color(0.45, 0.33, 0.2, 0.22 * fade))
			g.draw_arc(Vector2.ZERO, r, 0, TAU, 40, Color(Color("d8c49a"), 0.85 * fade), 6.0)
			if t < 0.3:
				g.draw_circle(Vector2.ZERO, b.r * 0.35, Color(1.0, 0.96, 0.85, 0.5 * (1.0 - t / 0.3)))
			if b.big:
				for i in 2:
					var lag := clampf(t * 1.3 - 0.15 * (i + 1), 0.0, 1.0)
					g.draw_arc(Vector2.ZERO, b.r * (0.2 + 0.9 * ease_out(lag)), 0, TAU, 40, Color(Color("b08a5a"), 0.7 * (1.0 - lag)), 4.0)
			g.draw_set_transform(Vector2.ZERO)
			if b.big:
				for i in 6:
					var a := b.seed + TAU * i / 6.0
					var tip := Vector2.from_angle(a) * Vector2(1, 0.5) * b.r * (0.4 + 0.6 * grow)
					jag(at + Vector2(0, 10), at + Vector2(0, 10) + tip, b.seed + i, 7.0)
					g.draw_polyline(path, Color(0.22, 0.14, 0.08, 0.85 * fade), 3.0)
					g.draw_polyline(path, Color(1.0, 0.6, 0.25, 0.5 * fade), 1.0)
		"旋風":  # 三四道轉著往中間收的弧, 中間一團淡綠的風; 龍捲多一道往上的漏斗
			var spin := now * (14.0 if b.big else 11.0) + b.seed
			var r := b.r * (1.0 - 0.35 * grow)
			dot(g, at, r, Color(0.75, 0.92, 0.85, 0.08 * fade))
			var tall := r * (1.6 if b.big else 1.3)
			if art(g, "whirlwind", b.big, at + Vector2(0, -tall * 0.35), Vector2(tall * 0.75, tall), 0.0, Color(1, 1, 1, 0.9 * fade)):  # V2 的龍捲風, 底下的旋轉弧照畫
				pass
			for i in (4 if b.big else 3):
				var a := spin + TAU * i / (4.0 if b.big else 3.0)
				var rr := r * (0.45 + 0.18 * i)
				g.draw_arc(at, rr, a, a + 2.2, 16, Color(Color("dff5ec"), 0.75 * fade), 4.0 - i * 0.6)
				g.draw_arc(at, rr * 0.85, a + 0.6, a + 1.8, 12, Color(Color("8fc9b4"), 0.6 * fade), 3.0)
			if b.big:
				for k in 5:
					var y := -k * 22.0
					var w := r * (0.25 + 0.12 * k)
					var a := spin * 1.3 + k
					g.draw_set_transform(at + Vector2(sin(now * 6.0 + k) * 4.0, y), 0, Vector2(1, 0.35))
					g.draw_arc(Vector2.ZERO, w, a, a + 4.0, 18, Color(Color("dff5ec"), 0.55 * fade), 4.0)
					g.draw_set_transform(Vector2.ZERO)
		"偷":  # 牠頭上亮一圈綠光
			g.draw_arc(at + Vector2(0, -10), b.r * (0.5 + 0.5 * grow), 0, TAU, 20, Color(Color("8cff7a"), fade), 3.0)
		"鐵殼":
			g.draw_arc(at + Vector2(0, -8), b.r * (0.4 + 0.6 * grow), 0, TAU, 12, Color(1, 1, 1, 0.8 * fade), 2.0)
		"爆囊":  # 地上一灘濺開的酸液, 慢慢褪掉
			g.draw_set_transform(at + Vector2(0, 8), 0, Vector2(1, 0.5))
			g.draw_circle(Vector2.ZERO, b.r * (0.4 + 0.6 * grow), Color(0.45, 0.75, 0.2, 0.35 * fade))
			g.draw_arc(Vector2.ZERO, b.r * (0.5 + 0.7 * grow), 0, TAU, 24, Color(Color("c8ff6a"), 0.8 * fade), 3.0)
			g.draw_set_transform(Vector2.ZERO)
		"落點":  # 雷打到地上的那一下
			g.draw_set_transform(at + Vector2(0, 6), 0, Vector2(1, 0.45))
			g.draw_circle(Vector2.ZERO, b.r * (0.5 + 0.5 * grow), Color(b.color, 0.6 * fade))
			g.draw_arc(Vector2.ZERO, b.r * (0.6 + 0.6 * grow), 0, TAU, 20, Color(1, 1, 1, fade), 2.0)
			g.draw_set_transform(Vector2.ZERO)
		"聖光":  # 巨獸身上往外的金光: 一圈圈光暈加放射的光芒
			var r := b.r * (0.3 + 0.7 * grow)
			dot(g, at, r, Color(1.0, 0.95, 0.6, 0.08 * fade))
			art(g, "holy", true, at, Vector2(r * 2.0, r * 1.5), 0.0, Color(1, 1, 1, 0.55 * fade))  # 一般聖光的 V2 圖是一個金色圓柱, 不像光; 兩種都用天使庇護的光環
			g.draw_arc(at, r, 0, TAU, 48, Color(Color("fff3a0"), 0.7 * fade), 3.0)
			if b.big:  # 天使庇護: 多一圈白光
				g.draw_arc(at, r * 0.75, 0, TAU, 40, Color(1, 1, 1, 0.8 * fade), 3.0)
				g.draw_arc(at, r * 1.06, 0, TAU, 48, Color(GOLD, 0.5 * fade), 2.0)
			var n := 12 if b.big else 8
			for i in n:
				var a := b.seed + TAU * i / n
				var dir := Vector2.from_angle(a)
				spike(g, at + dir * r * 0.35, a, r * (0.6 if i % 2 == 0 else 0.4), 5.0 if b.big else 4.0, Color(1.0, 0.95, 0.65, 0.22 * fade))
		"修補塔":  # 塔上一圈綠光
			g.draw_arc(at + Vector2(0, -14), b.r * (0.3 + 0.7 * grow), 0, TAU, 20, Color(GOLD.lerp(HEAL, 0.6) if b.big else HEAL, fade), 3.0)
			art(g, "v2_shot_heal", false, at + Vector2(0, -24.0 - 16.0 * grow), Vector2.ZERO, 0.0, Color(1, 1, 1, fade))  # 沙子軒 #246 的回血圖往上飄
			dot(g, at + Vector2(0, -14), b.r * 0.5 * fade, Color(HEAL, 0.35 * fade))
		"毒地":  # 毒霧塔打到的地上留一灘毒, 慢慢淡掉
			if not art(g, "v2_shot_poison", false, at, Vector2.ZERO, 0.0, Color(1, 1, 1, fade)):
				dot(g, at, 14.0, Color(VENOM, 0.4 * fade))
		"治療者":
			g.draw_arc(at, b.r * (0.4 + 0.6 * grow), 0, TAU, 36, Color(b.color, 0.8 * fade), 3.0)
			dot(g, at, b.r * (0.4 + 0.6 * grow), Color(b.color, 0.1 * fade))
		"頭目":  # 頭目倒下: 整片白光加三圈往外的震波
			dot(g, at, b.r * (0.4 + grow), Color(1.0, 0.95, 0.8, 0.5 * fade * fade))
			for i in 3:
				var lag := clampf(t * 1.4 - i * 0.2, 0.0, 1.0)
				g.draw_arc(at, b.r * (0.3 + 1.2 * ease_out(lag)), 0, TAU, 48, Color(FIRE.lerp(Color.WHITE, i * 0.3), 1.0 - lag), 9.0 - i * 2.0)
		"升級":  # 一道往上的金光加往外的圈
			var w := 34.0 * fade
			g.draw_rect(Rect2(at + Vector2(-w / 2.0, -170), Vector2(w, 180)), Color(1.0, 0.9, 0.5, 0.3 * fade))
			g.draw_rect(Rect2(at + Vector2(-w / 6.0, -170), Vector2(w / 3.0, 180)), Color(1, 1, 1, 0.5 * fade))
			g.draw_arc(at, b.r * grow, 0, TAU, 36, Color(GOLD, fade), 5.0)
			g.draw_arc(at, b.r * grow * 0.7, 0, TAU, 30, Color(1, 1, 1, 0.7 * fade), 2.0)
		"寶箱":  # 開寶箱: 一道光柱加往外的圈; 顏色和粗細看開到什麼 (進化最亮最粗、3 樣金色、1 樣銅色)
			var w := (46.0 if b.big else 30.0) * fade
			g.draw_rect(Rect2(at + Vector2(-w / 2.0, -220), Vector2(w, 230)), Color(b.color, 0.32 * fade))
			g.draw_rect(Rect2(at + Vector2(-w / 6.0, -220), Vector2(w / 3.0, 230)), Color(1, 1, 1, (0.6 if b.big else 0.4) * fade))
			var r := b.r * (0.4 + 0.6 * grow)
			dot(g, at, r, Color(b.color.lightened(0.3), 0.22 * fade))
			g.draw_arc(at, r, 0, TAU, 40, Color(b.color, 0.8 * fade), 4)
		"蓋塔":  # 塔腳一圈金光, 塔身亮一下
			g.draw_set_transform(at + Vector2(0, 8), 0, Vector2(1, 0.5))
			g.draw_arc(Vector2.ZERO, b.r * grow, 0, TAU, 28, Color(GOLD, fade), 4.0)
			g.draw_set_transform(Vector2.ZERO)
			g.draw_rect(Rect2(at + Vector2(-14, -150 * fade - 20), Vector2(28, 150 * fade + 30)), Color(1.0, 0.92, 0.6, 0.28 * fade))
		_:  # 沒說是誰放的 (開寶箱、震波、沙漏…): 一個往外的圈
			var r := b.r * (0.4 + 0.6 * grow)
			dot(g, at, r, Color(b.color.lightened(0.3), 0.22 * fade))
			g.draw_arc(at, r, 0, TAU, 40, Color(b.color, 0.8 * fade), 4)


func draw_bits(g: Game) -> void:
	if bit_alive <= 0:
		return
	for i in MAX_BITS:
		var life := bit_life[i]
		var age_ := bit_age[i]
		if age_ >= life:
			continue
		var t := age_ / life
		var p := bit_pos[i]
		var c := bit_color[i]
		var size := bit_size[i]
		match bit_kind[i]:
			SHARD:
				var s := size * (1.0 - 0.6 * t)
				g.draw_rect(Rect2(p.x - s / 2.0, p.y - s / 2.0, s, s), c)
			SMOKE:
				dot(g, p, size * (0.5 + t), Color(c, c.a * (1.0 - t)))
			GLINT:
				var s := size * (1.0 - t) + 1.0
				g.draw_rect(Rect2(p.x - s / 2.0, p.y - s / 2.0, s, s), Color(c, minf(1.0, 2.0 - 2.0 * t)))
			PLUS:
				var a := minf(1.0, 2.0 - 2.0 * t)
				g.draw_rect(Rect2(p.x - size / 2.0 - 1.0, p.y - 3.0, size + 2.0, 6.0), Color(DARK, a * 0.7))
				g.draw_rect(Rect2(p.x - 3.0, p.y - size / 2.0 - 1.0, 6.0, size + 2.0), Color(DARK, a * 0.7))
				g.draw_rect(Rect2(p.x - size / 2.0, p.y - 2.0, size, 4.0), Color(c, a))
				g.draw_rect(Rect2(p.x - 2.0, p.y - size / 2.0, 4.0, size), Color(c, a))
			CROSS:
				var reach := size * (0.5 + 0.5 * t)
				var a := 1.0 - t
				g.draw_line(p - Vector2(reach, reach), p + Vector2(reach, reach), Color(c, a), 2.0)
				g.draw_line(p - Vector2(reach, -reach), p + Vector2(reach, -reach), Color(c, a), 2.0)
			CLAW:  # 三道斜的爪痕
				var a := minf(1.0, 2.0 - 2.0 * t)
				for k in 3:
					var from := p + Vector2(-8.0 + k * 8.0, -size * 0.6)
					g.draw_line(from, from + Vector2(-size * 0.5, size * 1.2) * minf(1.0, t * 4.0), Color(c, a), 3.0)


# 巨獸血條的反應 (畫在 view/draw.gd 的血條上面, 位置和大小要跟它一致): 剛被咬掉的那一段先變白再縮回去, 被咬時外框閃紅, 補血時閃綠
func beast_bar(g: Game) -> void:
	var sim := g.sim
	if sim.beast_max <= 0.0:
		return
	var corner := sim.beast + Draw.BEAST_BAR_AT
	var size := Draw.BEAST_BAR
	var now_w := size.x * clampf(sim.beast_hp / sim.beast_max, 0.0, 1.0)
	var lag_w := size.x * clampf(lag_beast / sim.beast_max, 0.0, 1.0)
	if lag_w > now_w + 0.5:
		g.draw_rect(Rect2(corner + Vector2(now_w, 0), Vector2(lag_w - now_w, size.y)), Color("fff1e0"))
	if bite_t > 0.0:
		g.draw_rect(Rect2(corner - Vector2(4, 4), size + Vector2(8, 8)), Color(1.0, 0.25, 0.2, bite_t / 0.2), false, 2.0)
	if mend_t > 0.0:
		g.draw_rect(Rect2(corner, Vector2(now_w, size.y)), Color(0.6, 1.0, 0.7, 0.7 * mend_t / 0.3))
		g.draw_rect(Rect2(corner - Vector2(4, 4), size + Vector2(8, 8)), Color(0.5, 1.0, 0.6, mend_t / 0.3), false, 2.0)


# 傷害數字: 一般的小而淡, 只有大傷害 (100 以上) 又大又紅; 往上飄一小段, 最後淡掉
func draw_nums(g: CanvasItem, who := -1) -> void:
	for n in nums:
		if who >= 0:  # 畫在螢幕那一層: 照第 who 位玩家的鏡頭
			if not host.split.sees(host, n.pos, who):
				continue
			var z: float = host.split.zoom() if host.split.active() else host.get_viewport().get_canvas_transform().get_scale().x
			g.draw_set_transform(host.split.to_screen(host, n.pos, who) - n.pos * z, 0.0, Vector2(z, z))
		var t := n.age / NUM_LIFE
		var alpha := clampf((1.0 - t) * 2.5, 0.0, 1.0)
		var size := UI.PIXEL  # 像素字: 字級用一個字的格數 (12) 的倍數, 數字才清楚
		var color := Color(1, 1, 1, 0.7)  # 一般的傷害: 小而淡, 不搶怪和角色
		if n.amount >= 100.0:  # 只有大傷害醒目, 跳出來時放大一下
			size = UI.TEXT if n.bump <= 0.0 else UI.HEAD
			color = Color("ff7a3a")
		elif n.amount >= 40.0:
			size = UI.SMALL
			color = Color(1.0, 0.82, 0.45, 0.85)
		alpha *= color.a
		var at := n.pos + Vector2(-size * 0.3 * n.text.length(), -24.0 * ease_out(t))
		UI.outlined(g, at, n.text, size, Color(color, alpha))


# 2.5D 的夜晚: 傷害數字畫在夜色上面那一層 (game.gd 的 sparks), 才不會被壓暗
func over_night() -> bool:
	return Sprites.back and Draw.Night.dark_now > 0.0


func draw_over_night(c: CanvasItem) -> void:
	if not host.started or not host.settings.numbers or not over_night():
		return
	for who in 2 if host.split.active() else 1:
		draw_nums(c, who)
	c.draw_set_transform(Vector2.ZERO)


# 紅邊要閃哪一側: 2 人分割畫面、只有一個人受傷時, 只閃他那一側 (-1 = 1P, 1 = 2P); 其餘整個螢幕 (0)
func edge_side() -> float:
	if not host.split.active() or hurt_who not in [1, 2]:
		return 0.0
	return -1.0 if hurt_who == 1 else 1.0


# 英雄受傷: 畫面四邊往內淡掉的紅
func draw_edge() -> void:
	if hurt_t <= 0.0:
		return
	var a := clampf(hurt_t / 0.35, 0.0, 1.0) * (0.28 if host.settings.calm else 0.55)
	var mat := edge.material as ShaderMaterial
	mat.set_shader_parameter("side", edge_side())
	mat.set_shader_parameter("view_size", edge.size)
	mat.set_shader_parameter("normal", host.split.toward())
	var areas: Array[Rect2] = [Rect2(Vector2.ZERO, edge.size)]
	for area in areas:
		var size := area.size
		var w := minf(size.x, size.y) * 0.16
		var red := Color(0.9, 0.08, 0.1, a)
		var none := Color(0.9, 0.08, 0.1, 0.0)
		var o := [area.position, area.position + Vector2(size.x, 0), area.end, area.position + Vector2(0, size.y)]
		var i := [area.position + Vector2(w, w), area.position + Vector2(size.x - w, w), area.end - Vector2(w, w), area.position + Vector2(w, size.y - w)]
		var colors := PackedColorArray([red, red, none, none])
		for k in 4:
			var n := (k + 1) % 4
			edge.draw_polygon(PackedVector2Array([o[k], o[n], i[n], i[k]]), colors)
