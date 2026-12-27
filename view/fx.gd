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
const Units := preload("res://view/units.gd")
const Depth := preload("res://view/fx_depth.gd")
const Enemies := preload("res://logic/enemies.gd")
const Sprites := preload("res://view/sprites.gd")
const Wade := preload("res://view/wade.gd")
const Cast := preload("res://view/cast.gd")
const Weapons := preload("res://logic/weapons.gd")
const Charge := preload("res://view/fx_charge.gd")  # 法術放出來之前的集氣
const Floor := preload("res://view/fx_ground.gd")  # 地上的裂縫
const Art := preload("res://view/fx_art.gd")  # 素材圖開著時, 招式用小零件隨機拼 (pixelfx 的畫法)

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
# 合體的武器 (D-062 提議中): 每把的攻擊都混進「另一把」的顏色, 一看就知道這兩把是一起的
const MIX := {
	"飛刀": Color("d2ecff"), "旋斧": Color("ff7a3a"), "落雷": Color("b98cff"), "火環": Color("ff5a2a"), "長矛": Color("ffd45e"),
	"連鎖閃電": Color("4f9cff"), "毒池": Color("8ee03a"), "寒霜": Color("7fe0ff"), "迴旋鏢": Color("d0a0ff"), "血鐮": Color("ff3a5a"),
	"隕石": Color("ff9a4a"), "聖光": Color("fff3a0"), "十字弩": Color("ffc24a"), "震地錘": Color("d0a070"), "旋風": Color("8af0c8"),
}
const POOLS := {55: preload("res://assets/fx/pool_55.png"), 68: preload("res://assets/fx/pool_68.png"), 84: preload("res://assets/fx/pool_84.png"), 92: preload("res://assets/fx/pool_92.png"), 100: preload("res://assets/fx/pool_100.png"), 160: preload("res://assets/fx/pool_160.png")}  # 毒池 (assets/fx/make_ponds.py), 半徑 -> 圖: 橫的 POND_GROW 格漫開 + 水面輪流閃, 直的 POND_KINDS 種長相
const POND_KINDS := 3
const POND_GROW := 4
const POND_LOOP := 6
const LOB := 0.26  # 砲塔的炸彈飛多久, 落地才炸
const HASTY := ["爆囊蟲", "分裂者"]  # 死的時候馬上有別的東西跑出來: 不等炸彈落地
var late: Array = []  # 炸彈還沒落地, 先壓著的 [還剩幾秒, 打到誰 (sim.hits 的一筆) 或死了誰 (sim.deaths 的一筆)]
var doomed: Array = []  # 被還在飛的炸彈打死的怪: 落地前照樣畫著 [還剩幾秒, 替身]


class Shot:
	var tag := ""
	var big := false
	var full := false  # 滿級、還沒進化
	var mix := Color.TRANSPARENT  # 合體的另一把是什麼顏色 (透明 = 沒有合體)
	var from: Vector2
	var to: Vector2
	var age := 0.0
	var life := 0.1
	var seed := 0.0


class Ring:
	var tag := ""
	var big := false
	var full := false  # 同 Shot
	var mix := Color.TRANSPARENT  # 同 Shot
	var pos: Vector2
	var r := 0.0
	var color: Color
	var age := 0.0  # 小於 0 = 還沒開始 (等砲彈或隕石落地)
	var life := 0.25
	var dir := 0.0
	var seed := 0.0
	var busy := 0  # 放的時候場上已經有幾圈 (太多就少放一點小零件)
	var kind := 0  # 魔法陣用第幾個圖案
	var parts := {}  # 分好前後的零件: 第幾排 -> 零件 (view/fx_depth.gd)
	var front: Array = []  # 夜裡要再畫一次、站在車前面的石頭
	var parts_at := -1.0  # 上次分的時候幾秒
	var props: Array = []  # 這一次隨機抽到的零件 (view/fx_art.gd); 空的 = 用程式畫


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
var jolt := 0.0  # 大招打下去的震動 (和 sim.quake 取大的那個, view/cam.gd); 只有畫面, 不進模擬
var jolt_cd := 0.0
var clock := 0.0
var charges := {}  # 正在集氣的招 (view/fx_charge.gd)
var last_way := {}  # 每一招上次怎麼集氣的
var marks: Array = []  # 地上的裂縫 (view/fx_ground.gd)
var loose: Array = []  # 不跟著圈的零件: [Art.Prop, 位置, 幾秒了]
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
var glows: Array[Control] = [Control.new(), Control.new()]  # 夜色上面再畫一次會發光的特效 (火、電、聖光), 晚上才不會被壓暗。第二層是 2 人分割畫面時 2P 那一側的
var edge := Control.new()  # 畫面邊緣的紅 (貼在螢幕上, 不跟著鏡頭)
var hurt_t := 0.0
var hurt_who := 0  # 這次紅邊是哪幾位受傷 (第 i 位 = 1 << i); 2 人分割畫面時只閃在那個人的半邊
var host: Game  # draw_edge 要問現在畫面怎麼分 (view/split.gd)
# 紅邊、夜裡發光的特效只留分隔線的一側 (和 view/split.gd 的 MASK 同一條線): side 0 = 整個螢幕, -1 = 只留 1P 那一側, 1 = 只留 2P 那一側
const EDGE_SIDE := """
shader_type canvas_item;
uniform vec2 view_size = vec2(1280.0, 800.0);
uniform vec2 normal = vec2(1.0, 0.0);
uniform float side = 0.0;
void fragment() {
	if (side != 0.0 && dot((SCREEN_UV - 0.5) * view_size, normal) * side < 0.0) {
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
	glows[0].draw.connect(draw_glow.bind(0))
	glows[1].draw.connect(draw_glow.bind(1))
	edge.draw.connect(draw_edge)
	var shader := Shader.new()
	shader.code = EDGE_SIDE
	for c: Control in glows + [edge]:
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mat := ShaderMaterial.new()
		mat.shader = shader
		c.material = mat
		layer.add_child(c)


func clear(sim: Sim) -> void:
	Units.fallen.clear()  # 上一局倒下的頭目不留到下一局
	flying.clear()
	bolts.clear()
	rings.clear()
	late.clear()
	doomed.clear()
	loose.clear()
	marks.clear()
	charges.clear()
	Cast.clear()
	pond_at.clear()
	jolt = 0.0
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


# 這一幀有砲塔的炸彈正要丟到這裡: 扣血照舊當下算, 數字、閃白、碎塊等落地才出現 (沙子軒 12/27)
static func bombed(sim: Sim, at: Vector2) -> bool:
	for b in sim.bursts:
		if b.size() > 4 and str(b[4]).begins_with("砲塔") and at.distance_to(b[0]) < b[1]:
			return true
	return false


# 怪現在該不該閃白: 炸彈還在飛就先不閃, 落地那一下才閃
func flash_of(e: Sim.Enemy) -> float:
	var got := e.flash
	for b in rings:
		if b.tag == "砲塔" and b.age < 0.1 and b.pos.distance_squared_to(e.pos) < b.r * b.r:
			got = 0.1 - b.age if b.age >= 0.0 else 0.0
	return got


# 點睛的小細節 (沙子軒 12/27: 精細一點, 不要花俏): 火苗上飄起來的火星、冰上閃一下的亮點、爆炸後慢慢落下的灰
var garnish_t := 0.0
func garnish(delta: float) -> void:
	garnish_t += delta
	if garnish_t < 0.07 or not Sprites.on:
		return
	garnish_t = 0.0
	if bit_alive > MAX_BITS / 2:
		return
	var some := 0
	for b in rings:
		if b.age < 0.05 or b.props.is_empty() or some >= 4:
			continue
		var p: Art.Prop = b.props[randi() % b.props.size()]
		if p.hid != 0 or b.age < p.delay or (b.age - p.delay) * p.fps > p.count * p.loops:
			continue
		some += 1
		var at := b.pos + p.at
		if p.id.begins_with("flame"):
			var hot := Color("d8a0ff") if p.id == "flame_violet" else Color("9fd8ff") if p.id == "flame_blue" else EMBER
			emit(GLINT, at + Vector2(randf_range(-4, 4), -16), Vector2(randf_range(-14, 14), randf_range(-60, -30)), randf_range(0.5, 1.0), 2.0, hot)
		elif p.id == "ice" or p.id == "u_crystal" or p.id == "ice_lean" or p.id == "u_shard":
			spill("star", at + Vector2(randf_range(-5, 5), randf_range(-26, -8) * (2.2 if p.id.begins_with("u_") else 1.0)), 2 + randi() % 2, Color("f4fdff"))
		elif p.id.begins_with("blast") and b.age > 0.3:
			emit(SHARD, b.pos + Vector2(randf_range(-0.8, 0.8) * b.r, randf_range(-70, -30)), Vector2(randf_range(-10, 10), randf_range(16, 30)), randf_range(0.9, 1.4), 2.0, Color("5a5058") if randf() < 0.6 else Color("ff8a3a"))


func settle(delta: float) -> void:
	for l: Array in late:
		l[0] -= delta
		if l[0] <= 0.0:
			if l[1][1] is String:
				die(l[1][0], l[1][1], l[1][2], late.size() > 6, l[1][3])
			else:
				add_num(l[1][0], l[1][1])
	late = late.filter(func(l: Array) -> bool: return l[0] > 0.0)
	for d: Array in doomed:
		d[0] -= delta
	doomed = doomed.filter(func(d: Array) -> bool: return d[0] > 0.0)


func take(g: Game) -> void:
	var sim := g.sim
	heroes_at = standing(sim)
	for s in sim.shots:
		add_shot(s[0], s[1], s[2] if s.size() > 2 else "")
	for b in sim.bursts:
		add_ring(b[0], b[1], b[2] if b.size() > 2 else Color(1.0, 0.6, 0.2), b[3] if b.size() > 3 else 0.25, b[4] if b.size() > 4 else "", b[5] if b.size() > 5 else 0.0)
	var count := 0
	for h in sim.hits:
		if bombed(sim, h[0]):
			late.append([LOB, h])
			continue
		if count < NUMS_PER_FRAME:
			add_num(h[0], h[1])
			if count < 2:  # 打中的地方閃一個小十字
				var spot: Vector2 = h[0] + Vector2(randf_range(-6, 6), randf_range(-8, 4))
				if Sprites.on:
					spill("hit", spot, 1 + randi() % 3)
				else:
					emit(CROSS, spot, Vector2.ZERO, 0.12, 9.0, Color.WHITE)
		count += 1
	var crowd := sim.deaths.size() > 2 or bit_alive > 60
	for d in sim.deaths:
		if bombed(sim, d[0]) and not d[1] in HASTY and not Enemies.is_boss(d[1]):
			late.append([LOB, d])
			var body := Sim.Enemy.new()
			body.pos = d[0]
			body.kind = d[1]
			body.elite = d[2]
			body.hp = 1.0
			body.max_hp = 1.0
			Units.mind(body).born = 0.0
			doomed.append([LOB, body])
			continue
		die(d[0], d[1], d[2], crowd, d[3])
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


# 事件名字「飛刀+&落雷」裡 & 後面那把的顏色; 沒有合體是透明
static func mix_of(tag: String) -> Color:
	return MIX.get(tag.get_slice("&", 1), Color.TRANSPARENT) if "&" in tag else Color.TRANSPARENT


# 這一招是不是滿級、還沒進化的武器放的 (多人時看離得最近的那位)
func maxed(tag: String, at: Vector2) -> bool:
	if host == null or not D.WEAPONS.has(tag):
		return false
	var sim := host.sim
	var bag: Dictionary = sim.weapons
	var near := at.distance_squared_to(sim.hero)
	for m: Dictionary in sim.mates:
		if at.distance_squared_to(m.hero) < near:
			near = at.distance_squared_to(m.hero)
			bag = m.weapons
	return bag.get(tag, 0) >= D.WEAPON_MAX_LV


func hit_hard(tag: String) -> void:
	if jolt_cd <= 0.0 and Art.Ult.JOLT.has(tag):
		jolt = Art.Ult.JOLT[tag]
		jolt_cd = Art.Ult.JOLT_GAP


func add_shot(from: Vector2, to: Vector2, tag: String) -> void:
	var s := Shot.new()
	s.mix = mix_of(tag)
	tag = tag.get_slice("&", 0)
	s.big = tag.ends_with("+")
	s.tag = tag.trim_suffix("+")
	s.from = from
	s.to = to
	s.seed = randf() * 100.0
	s.full = not s.big and maxed(s.tag, from)
	var dist := from.distance_to(to)
	if MUZZLE.has(s.tag) and not (host != null and host.settings.calm):  # 塔開火: 塔口往目標噴兩三點火光, 才看得出是哪座塔在打
		var dir := from.direction_to(to)
		if s.tag == "砲塔":  # 丟的是炸彈: 塔口只冒一小股煙, 落地才炸 (沙子軒 12/27)
			for i in 2:
				spill("puff", from + dir * randf_range(6, 14), 2 + randi() % 2, Color(0.8, 0.78, 0.76, 0.6), dir * randf_range(10, 40) + Vector2(0, -16))
		else:
			for i in 3:
				emit(GLINT, from + dir * 10.0, (dir.rotated(randf_range(-0.6, 0.6)) * randf_range(60, 140)), randf_range(0.12, 0.2), 5.0, MUZZLE[s.tag])
			spill("zap" if s.tag == "雷塔" else "hit_ice" if s.tag == "冰霜塔" else "hit", from + dir * 12.0, 2 + randi() % 2)
			if s.big:  # 滿級的塔: 塔口炸開一團
				spill("zap_gold" if s.tag == "雷塔" else "hit_ice" if s.tag == "冰霜塔" else "hit", from + dir * 14.0, 0)
	match s.tag:
		"飛刀":
			s.life = clampf(dist / 1700.0, 0.07, 0.16)
		"箭塔":
			s.life = clampf(dist / 1500.0, 0.07, 0.2)
		"冰霜塔":
			s.life = clampf(dist / 1100.0, 0.08, 0.25)
		"十字弩":
			s.life = clampf(dist / 1500.0, 0.12, 0.24)
			if s.big and (rings.is_empty() or rings[-1].tag != "羅盤" or rings[-1].pos != from or rings[-1].age > 0.0):  # 八支箭同時射, 腳下只畫一個羅盤
				add_ring(from, 92.0, GOLD, 0.5, "羅盤+", 0.0)
		"長矛":
			s.life = 0.34 if s.big else 0.24
			if s.big:  # 三叉戟: 刺過去的路上炸起水柱
				for i in 4:
					spill("puff", from.lerp(to, 0.2 + 0.2 * i), 0, Color("9fe8f4", 0.7), Vector2(0, -14), 0.03 * i)
				spill("u_geyser", from.lerp(to, randf_range(0.42, 0.58)), -1, Color.WHITE, Vector2.ZERO, 0.08)
		"迴旋鏢":
			s.life = 0.6
			if s.big:  # 雙月刃: 飛到最遠的地方亮起一輪滿月
				spill("u_moon", to, -1, Color(1, 1, 1, 0.62), Vector2.ZERO, 0.14)
		"隕石":
			s.life = 0.14
		"砲塔":
			s.life = LOB
		"毒霧塔":
			s.life = 0.24
		"攻城蟲":
			s.life = 0.3
		"落雷":
			s.life = 0.2
			bolts.append(s)
			if s.big:  # 雷暴: 劈下來的柱子多留一下
				s.life = 0.32
			add_ring(to, 34.0 if s.big else 26.0, Color("fff3a0"), 0.2, "落點", 0.0)
			return
		"連鎖閃電", "雷塔":
			s.life = 0.26 if s.big else 0.16
			bolts.append(s)
			if s.big and (sure(s.tag) or randf() < (0.25 if s.tag == "連鎖閃電" else 0.5)):  # 電到的地方炸開一顆電球
				spill("u_plasma" if s.tag == "連鎖閃電" else "u_clap_gold", to + Vector2(0, 0 if s.tag == "連鎖閃電" else 8))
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
	b.mix = mix_of(tag)
	tag = tag.get_slice("&", 0)
	b.big = tag.ends_with("+")
	b.tag = tag.trim_suffix("+")
	b.pos = pos
	b.r = r
	b.color = color
	b.life = life
	b.dir = dir
	b.seed = randf() * TAU
	b.busy = rings.size()
	b.kind = last_way.get(tag, 0) + 1 + randi() % 2  # 每種魔法陣有 3 個圖案, 不會連兩次一樣
	last_way[tag] = b.kind % 3
	b.full = not b.big and maxed(b.tag, pos)
	if b.big and not b.tag in ["隕石", "砲塔"]:  # 這兩種等落地才震 (boom)
		hit_hard(b.tag)
	if b.mix.a > 0.0:  # 合體: 圈的外緣噴出另一把顏色的碎片
		for i in 8:
			var out := Vector2.from_angle(b.seed + TAU * i / 8.0)
			emit(SHARD, pos + out * r * 0.75, out * randf_range(60, 130) + Vector2(0, -70), randf_range(0.4, 0.6), 8.0 if i % 2 == 0 else 6.0, b.mix)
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
			b.age = -LOB
			if not flying.is_empty() and flying[-1].tag == "砲塔":  # 從哪邊飛來的, 碎石就往另一邊噴
				b.dir = flying[-1].from.direction_to(pos).angle()
			b.life = 0.4
		"冰碎":  # D-053 提議中: 和砲彈同時落地, 冰屑在 boom() 裡噴
			b.age = -LOB
			b.life = 0.1
		"熄火":  # D-057 提議中: 塔的火撲滅了, 一小股灰煙往上飄 (方的像素, 不是圓的煙)
			for i in 9:
				emit(SHARD, pos + Vector2(randf_range(-14, 14), randf_range(-34, 0)), Vector2(randf_range(-14, 14), randf_range(-70, -35)), randf_range(0.5, 0.9), 8.0 if i % 2 == 0 else 6.0, color if i % 3 > 0 else color.darkened(0.3))
			return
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
		"爆囊":  # 爆囊蟲爆開: 一灘桃紅的濺液
			b.life = 0.4
			for i in 8:
				var a := TAU * i / 8.0 + randf_range(-0.2, 0.2)
				emit(SHARD, pos, Vector2.from_angle(a) * randf_range(90, 170), randf_range(0.25, 0.4), 6.0, Units.DANGER if i % 2 == 0 else Units.DANGER_CORE)
		"猛獁":  # 猛獁最後一吼 (D-054 提議中): 嘴前噴一口氣, 戰車四周的土往外掀
			for i in 8:
				emit(SMOKE, pos + mouth() + Vector2(30, randf_range(-14, 2)), Vector2(randf_range(90, 260), randf_range(-60, 40)), randf_range(0.4, 0.7), 14.0, DUST)
			for i in 40:
				var out := Vector2.from_angle(TAU * i / 40.0 + randf_range(-0.08, 0.08))
				emit(SMOKE, pos + out * r * randf_range(0.35, 0.75), out * randf_range(160, 320), randf_range(0.5, 0.9), randf_range(12, 20), DUST)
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
	if Sprites.on:
		var end := Art.fill(b)
		if end > 0.0:
			b.life = end
	rings.append(b)
	if b.age >= 0.0:
		Floor.plant(self, b.tag, b.big, pos, r)


# 大招的招牌每一輪至少出現一次 (只靠機率的話有時整輪都沒有)
var pond_at := {}  # 毒池的位置 -> 什麼時候開始的 (漫開用)
var showed := {}  # 哪一招 -> 上次出現招牌的時間
func sure(tag: String) -> bool:
	if clock - showed.get(tag, -9.0) < 0.3:
		return false
	showed[tag] = clock
	return true


# 放一個零件在地圖上 (打中的火花、煙、冰屑)
func spill(id: String, at: Vector2, size := -1, tint := Color.WHITE, vel := Vector2.ZERO, delay := 0.0) -> void:
	if not Sprites.on:
		return
	if loose.size() >= Art.MAX_LOOSE:
		loose.pop_front()
	var p := Art.prop(id, Vector2.ZERO, delay, size, tint)
	p.vel = vel
	loose.append([p, at, 0.0])


# 爆炸落地的那一下: 碎石和煙 (砲彈、隕石等到飛到了才放)
func boom(b: Ring) -> void:
	if b.tag == "冰碎":  # 凍住的怪被砲塔炸碎: 往上噴幾塊白的、淡藍的冰屑
		for i in 7:
			var a := b.seed + TAU * i / 7.0
			emit(SHARD, b.pos + Vector2.from_angle(a) * 8.0, Vector2.from_angle(a) * randf_range(110, 190) + Vector2(0, -130), randf_range(0.45, 0.65), 8.0 if i % 2 == 0 else 6.0, Color.WHITE if i % 3 == 0 else ICE)
		return
	var rock := Color("6b5a4a") if b.tag != "自爆蟲" else Units.DANGER
	var many := 6 if b.big else 4
	if b.big:
		hit_hard(b.tag)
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
func die(pos: Vector2, kind: String, elite: bool, crowd: bool, kb := Vector2.ZERO) -> void:  # kb: 死前被打飛的速度, 七成碎片往那邊噴
	var color: Color = Draw.ENEMY_COLORS.get(kind, Color("6a3c8e"))
	var boss: bool = D.ENEMIES.get(kind, {}).get("boss", false)
	var size: float = D.ENEMIES[kind].size if D.ENEMIES.has(kind) else 12.0
	var many := 20 if boss else (8 if elite else (1 if crowd else 3))
	var push := 2.0 if boss else (1.5 if elite else 1.0)
	for i in many:
		var a := randf() * TAU
		if kb != Vector2.ZERO and randf() < 0.7:  # 每片自己抽: 一次死很多隻時每隻只有 1 片
			a = kb.angle() + randf_range(-0.4, 0.4)
		var tint := color.lightened(0.25) if i % 3 == 1 else color  # 不混亮藍色的碎片: 會被看成經驗
		emit(SHARD, pos + Vector2.from_angle(a) * size * 0.4, Vector2.from_angle(a) * randf_range(60, 190) * push + Vector2(0, -70), randf_range(0.3, 0.5) * push, randf_range(5, 8) * push, tint)
	for i in (8 if boss else (3 if elite else (0 if crowd else 1))):
		emit(SMOKE, pos + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * size * 0.6 * push, Vector2(randf_range(-15, 15), randf_range(-45, -20)), randf_range(0.35, 0.6) * push, size * 0.9, Color(color.darkened(0.2).lerp(Color(0.85, 0.85, 0.9), 0.4), 0.4))
	if boss:
		Units.fell(pos, kind)
	if not boss:
		var tint := Color(color.lerp(Color(0.86, 0.84, 0.9), 0.45), 0.8)
		for i in (4 if elite else (1 if crowd else 2)):
			spill("puff", pos + Vector2(randf_range(-0.6, 0.6), randf_range(-0.5, 0.3)) * size, (randi() % 2 if elite else 1 + randi() % 3), tint, Vector2(randf_range(-20, 20), randf_range(-26, -6)) + kb * 0.1, randf() * 0.06)
	if elite and not boss:
		add_ring(pos, size * 3.5, GOLD, 0.4, "", 0.0)


# 撿到經驗或養分: 英雄身上一顆往上的光點 (原本還有一個縮進去的小圈; 連續撿的時候英雄身上一直閃, 拿掉)
func got(at: Vector2, color: Color) -> void:
	emit(GLINT, at + Vector2(randf_range(-10, 10), -14), Vector2(0, -60), 0.35, 5.0, color.lightened(0.4))
	spill("star", at + Vector2(randf_range(-12, 12), randf_range(-26, -8)), 1 + randi() % 3, color.lightened(0.3), Vector2(0, -20))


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
	for c in glows:
		c.modulate.a = Draw.Night.dark_now * (0.4 if g.settings.calm else 1.0)  # 減少閃光: 夜裡也不要那麼亮
		c.queue_redraw()
	var sim := g.sim
	jolt = maxf(0.0, jolt - 30.0 * delta)
	jolt_cd -= delta
	clock += delta
	settle(delta)
	garnish(delta)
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
			Floor.plant(self, b.tag, b.big, b.pos, b.r)
		if b.age < b.life:
			rings[keep] = b
			keep += 1
	rings.resize(keep)
	keep = 0
	for l: Array in loose:
		l[2] += delta
		if l[2] < l[0].delay + Art.life(l[0].id):
			loose[keep] = l
			keep += 1
	loose.resize(keep)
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
	Floor.tick(self, delta)
	if Draw.Camp.seated():  # 扎營時冷卻停住, 集到一半的光球和蓄力姿勢不要卡著
		charges.clear()
		Cast.clear()
	elif Sprites.on:
		Charge.tick(self, sim, delta)
		Cast.tick(sim, delta)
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
		if deep and Draw.Deck.SADDLE.has_point(feet - sim.beast):  # 站在巨獸背上: 灰塵跟著高台往上、趴下往下 (和 Draw.lower() 一樣)
			feet.y += Draw.Stage.Actor.down - Draw.Stage.Actor.lift(feet.x - sim.beast.x)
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


# 冰霜塔打中: 冰順著射來的方向, 往敵人後面一根接一根竄出去, 越後面散得越開 (沙子軒 12/27)
func frost_run(s: Shot) -> void:
	if not Sprites.on:
		return
	var dir := s.from.direction_to(s.to)
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT
	var n := 9 if s.big else 5
	var all: Array = []
	for i in n:
		var far := 6.0 + i * (13.0 if s.big else 12.0)
		var wide := (3.0 + i * 2.6) * (1.3 if s.big else 1.0)
		for k in (1 if i == 0 else 2 if s.big or i % 2 else 1):
			var side := randf_range(-1.0, 1.0) if k == 0 else -signf(all[-1][0].dot(dir.orthogonal())) * randf_range(0.4, 1.0)
			all.append([dir * far + dir.orthogonal() * side * wide, i])
	all.sort_custom(func(a: Array, b: Array) -> bool: return a[0].y < b[0].y)  # 前面的蓋住後面的
	for a: Array in all:
		var i: int = a[1]
		var side_view := absf(dir.x) > 0.38  # 幾乎直直往上或往下射: 斜的看不出方向, 用直的
		var id := "ice_lean" if side_view else "ice"
		var size := clampi(1 - i / 3 + randi() % 2, 0, 2)
		if s.big and i % 3 == 1:  # 永凍塔: 中間夾幾根比怪還高的
			id = "u_shard" if side_view else "u_crystal"
			size = -1
		spill(id, s.to + a[0] + Vector2(0, 8), size, Color.WHITE, Vector2.ZERO, i * 0.028)
		loose[-1][0].flip = dir.x < 0.0
		if i % 2:
			spill("puff", s.to + a[0], 2 + randi() % 2, Color(Art.FROST, 0.6), dir * 30.0, i * 0.028)


# 飛的東西到了: 冰碎開、毒液濺開、石頭砸在巨獸身上
func land(s: Shot) -> void:
	if s.mix.a > 0.0:  # 合體: 飛到底爆一小撮另一把的顏色
		for i in 3:
			emit(SHARD, s.to, Vector2.from_angle(randf() * TAU) * randf_range(60, 130) + Vector2(0, -60), 0.35, 6.0, s.mix)
	match s.tag:
		"飛刀", "箭塔", "十字弩", "長矛":
			if s.big and s.tag == "長矛":
				spill("u_geyser", s.to)
				Floor.plant(self, "長矛", true, s.to, 30.0)
			elif s.big and (s.tag != "飛刀" or sure("飛刀") or randf() < 0.4):  # 千刃一秒射十幾把, 不用每把都爆
				spill("u_crit_ice" if s.tag == "飛刀" else "u_crit", s.to + Vector2(0, 46), -1, Color.WHITE, Vector2.ZERO, randf() * 0.07)
			else:
				spill("hit_ice" if s.big else "hit", s.to, 0 if s.big or s.full else 1 + randi() % 2)
				for i in 3:  # 打穿過去: 火花往箭飛的方向噴
					emit(GLINT, s.to, s.from.direction_to(s.to).rotated(randf_range(-0.45, 0.45)) * randf_range(90, 210), randf_range(0.14, 0.24), 4.0, ICE if s.big and s.tag == "飛刀" else EMBER)
				if s.big:  # 沒爆大的那幾把: 濺起冰屑
					spill("ice", s.to + Vector2(0, 8), 3 + randi() % 4)
					for i in 4:
						emit(GLINT, s.to, Vector2.from_angle(randf() * TAU) * randf_range(50, 130), 0.3, 6.0, Color.WHITE if i % 2 == 0 else ICE)
		"冰霜塔":
			spill("hit_ice", s.to, 0)
			if s.big:
				Floor.plant(self, "冰霜塔", true, s.to, 34.0)
			frost_run(s)
			spill("puff", s.to, 1, Color(Art.FROST, 0.7))
			for i in (6 if s.big else 4):
				emit(GLINT, s.to, Vector2.from_angle(randf() * TAU) * randf_range(40, 110), 0.3, 6.0, Color.WHITE if i % 2 == 0 else ICE)
		"毒霧塔":
			add_ring(s.to, 0.0, VENOM, 0.7, "毒地", 0.0)  # 地上留一灘毒 (沙子軒 #246 的圖), 慢慢淡掉
			for i in 5:
				emit(SHARD, s.to, Vector2.from_angle(randf() * TAU) * randf_range(50, 120) + Vector2(0, -80), 0.35, 5.0, VENOM)
			if s.big:  # 瘟疫塔: 毒彈炸得更開
				for i in 9:  # 往上噴的毒液滴
					spill("bubble", s.to + Vector2.from_angle(randf() * TAU) * randf_range(6, 40), -1, Color.WHITE, Vector2(randf_range(-70, 70), -randf_range(40, 130)), randf() * 0.12)
		"攻城蟲":
			spill("hit", s.to + Vector2(0, -20), 0)
			for i in 4:
				spill("puff", s.to + Vector2(randf_range(-22, 22), randf_range(-34, -6)), randi() % 3, Color(Art.EARTH, 0.7), Vector2(randf_range(-30, 30), -12), randf() * 0.08)
				spill("stone", s.to + Vector2(randf_range(-10, 10), -22), -1, Color.WHITE, Vector2(randf_range(-90, 90), randf_range(-90, -20)))
			for i in 5:
				emit(SHARD, s.to + Vector2(0, -20), Vector2.from_angle(randf() * TAU) * randf_range(60, 150) + Vector2(0, -90), 0.4, 6.0, Color("8a7a5a"))
			emit(SMOKE, s.to + Vector2(0, -20), Vector2(0, -30), 0.5, 16.0, Color(0.5, 0.45, 0.4, 0.5))


# ---- 畫 ----

# 全部的特效都用下面這幾個畫: 對齊 PX 的格子, 沒有平滑的圓和斜線。
# 半透明的顏色疊兩次會變深, 所以每一格只畫一次。圓、環、弧先算好每一列從哪格到哪格, 做成網格存起來重複用
const PX := 1.0  # 一格多大: 比角色和地面 (2) 細一倍, 特效才看得到細節 (沙子軒 12/27)
const ART := 2.0  # 毒池那幾張圖一格多大
static var shapes := {}  # 圓 Vector2i(寬, 高)、環 Vector3i(寬, 高, 粗)、弧 Vector4i(寬, 高和粗, 從第幾步, 幾步) -> 網格
const SHAPES_MAX := 2500
static var last_shapes := {}  # 上一批: 這一幀可能還在畫, 晚一批才丟 (馬上丟的話那些圖這一幀會不見)
const STEPS := 96  # 弧的角度分成幾步


# 橢圓的第 j 列從哪一格開始 (左右對稱); 沒有這一列回傳 -1
static func edge_at(n: int, m: int, j: int) -> int:
	if j < 0 or j >= m or n <= 0:
		return -1
	var y := (j + 0.5 - m / 2.0) / (m / 2.0)
	var x := roundi(n / 2.0 - n / 2.0 * sqrt(maxf(0.0, 1.0 - y * y)) + 0.12)
	return x if n - x > x else -1


static func rows_mesh(rows: PackedInt32Array) -> ArrayMesh:  # 三個一組: 第幾列、從哪格、到哪格 (不含)
	var at := PackedVector2Array()
	for i in range(0, rows.size(), 3):
		var a := Vector2(rows[i + 1], rows[i]) * PX
		var b := Vector2(rows[i + 2], rows[i] + 1) * PX
		at.append_array([a, Vector2(b.x, a.y), b, a, b, Vector2(a.x, b.y)])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = at
	var mesh := ArrayMesh.new()
	if not at.is_empty():
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


static func keep(key: Variant, rows: PackedInt32Array) -> ArrayMesh:
	if shapes.size() >= SHAPES_MAX:
		last_shapes = shapes
		shapes = {}
	shapes[key] = rows_mesh(rows)
	return shapes[key]


static func cells(r: float, px := PX) -> int:  # 半徑 r 的圓直徑幾格 (大的兩格兩格變, 不用存那麼多)
	var n := maxi(1, roundi(2.0 * r / px))
	return n if n < 24 else n / 2 * 2 if n < 60 else n / 4 * 4


static func place(at: Vector2, n: int, m: int, px := PX) -> Transform2D:
	return Transform2D(0.0, Vector2(px, px), 0.0, (at / px - Vector2(n, m) / 2.0).floor() * px)


# 實心圓; flat: 壓扁成橢圓 (0.5 = 高度一半)
static func dot(g: CanvasItem, at: Vector2, r: float, color: Color, flat := 1.0) -> void:
	if color.a <= 0.01 or r <= 0.2:
		return
	var n := cells(r)
	var m := maxi(1, roundi(n * flat))
	var mesh: ArrayMesh = shapes.get(Vector2i(n, m))
	if mesh == null:
		var rows := PackedInt32Array()
		for j in m:
			var x := edge_at(n, m, j)
			if x >= 0:
				rows.append_array([j, x, n - x])
		mesh = keep(Vector2i(n, m), rows)
	g.draw_mesh(mesh, null, place(at, n, m), color)


# 環上每一列的格子: 外圓挖掉內圓
static func ring_rows(n: int, m: int, t: int) -> PackedInt32Array:
	var rows := PackedInt32Array()
	var u := clampi(roundi(t * float(m) / n), 1, t)
	for j in m:
		var x := edge_at(n, m, j)
		if x < 0:
			continue
		var hole := edge_at(n - 2 * t, m - 2 * u, j - u)
		if hole < 0:
			rows.append_array([j, x, n - x])
		else:
			rows.append_array([j, x, t + hole, j, n - t - hole, n - x])
	return rows


# 一整圈; wide: 多粗; px: 一格多大 (大招的圈用 2, 跟角色一樣粗的格子)
static func ring(g: CanvasItem, at: Vector2, r: float, color: Color, wide: float, flat := 1.0, px := PX) -> void:
	if color.a <= 0.01 or r <= 0.2:
		return
	var n := cells(r + wide / 2.0, px)
	var m := maxi(1, roundi(n * flat))
	var key := Vector3i(n, m, maxi(1, roundi(wide / px)))
	var mesh: ArrayMesh = shapes.get(key)
	if mesh == null:
		mesh = keep(key, ring_rows(n, m, key.z))
	g.draw_mesh(mesh, null, place(at, n, m, px), color)


# 弧上每一列的格子: 圓環裡角度落在第 from 步起 span 步的那些。只看弧佔的那一小塊 (整圈的格子很多, 每幀一格一格算會頓)
static func arc_rows(n: int, m: int, t: int, from: int, span: int, flat: float) -> PackedInt32Array:
	var mid := Vector2(n, m) / 2.0
	var low := mid * 2.0
	var high := Vector2.ZERO
	for i in span + 1:
		var way := Vector2.from_angle((from + i) * TAU / STEPS) * Vector2(1.0, flat)
		for far: float in [n / 2.0, maxf(0.0, n / 2.0 - t)]:
			low = low.min(mid + way * far)
			high = high.max(mid + way * far)
	low -= Vector2(2, 2)
	high += Vector2(2, 2)
	var rows := PackedInt32Array()
	var whole := ring_rows(n, m, t)
	var a0 := from * TAU / STEPS
	var a1 := (from + span) * TAU / STEPS
	for i in range(0, whole.size(), 3):
		if whole[i] < low.y or whole[i] > high.y:
			continue
		var y := (whole[i] + 0.5 - mid.y) / flat
		var cut := [whole[i + 1], whole[i + 2]]  # 這一列被弧的兩條邊切成最多三段, 每段看中間那格在不在弧裡
		for a: float in [a0, a1]:
			if absf(sin(a)) > 0.0001 and y * sin(a) > 0.0:
				cut.append(clampi(roundi(mid.x + y * cos(a) / sin(a)), whole[i + 1], whole[i + 2]))
		cut.sort()
		for k in cut.size() - 1:
			if cut[k + 1] > cut[k] and fposmod(Vector2((cut[k] + cut[k + 1]) / 2.0 - mid.x, y).angle() / TAU * STEPS - from, STEPS) < span:
				rows.append_array([whole[i], cut[k], cut[k + 1]])
	return rows


# 一段弧: 從角度 from 到 to
static func arc(g: CanvasItem, at: Vector2, r: float, from: float, to: float, color: Color, wide: float, flat := 1.0, px := PX) -> void:
	if to - from >= TAU - 0.01:
		ring(g, at, r, color, wide, flat, px)
		return
	var n := cells(r + wide / 2.0, px)
	var span := roundi((to - from) / TAU * STEPS)
	if color.a <= 0.01 or span < 1:
		return
	var m := maxi(1, roundi(n * flat))
	var t := maxi(1, roundi(wide / px))
	var key := Vector4i(n, m * 256 + t, posmod(roundi(from / TAU * STEPS), STEPS), span)
	var mesh: ArrayMesh = shapes.get(key)
	if mesh == null:
		mesh = keep(key, arc_rows(n, m, t, key.z, span, flat))
	g.draw_mesh(mesh, null, place(at, n, m, px), color)


# 一條線 (含起點那格, 不含終點那格, 接著畫下一段才不會疊到)
static func stroke(g: CanvasItem, from: Vector2, to: Vector2, color: Color, wide: float) -> void:
	if color.a <= 0.01:
		return
	g.draw_multiline(stroke_points(from, to, wide), color, maxi(1, roundi(wide / PX)) * PX)


static func stroke_points(from: Vector2, to: Vector2, wide: float) -> PackedVector2Array:
	var a := (from / PX).floor()
	var d := (to / PX).floor() - a
	var up := absf(d.y) > absf(d.x)  # 陡的線: 直的和橫的對調來算
	if up:
		a = Vector2(a.y, a.x)
		d = Vector2(d.y, d.x)
	var long := maxi(1, int(absf(d.x)))
	var way := signf(d.x) if d.x != 0.0 else 1.0
	var t := maxi(1, roundi(wide / PX))
	var thick := t * PX
	var rows := int(absf(d.y))
	var points := PackedVector2Array()
	for k in rows + 1:  # 同一列的格子一次畫
		var i0 := 0 if k == 0 else ceili((k - 0.5) * long / rows)
		var i1 := long if k == rows else mini(long, ceili((k + 0.5) * long / rows))
		if i1 <= i0:
			continue
		var y := (a.y + k * signf(d.y) - t / 2) * PX + thick / 2.0
		var x0 := (a.x + (i0 if way > 0.0 else 1 - i1)) * PX
		var x1 := x0 + (i1 - i0) * PX
		points.append(Vector2(y, x0) if up else Vector2(x0, y))
		points.append(Vector2(y, x1) if up else Vector2(x1, y))
	return points


var bolt_cut := Rect2()  # 閃電打到車或巨獸後面: 穿過這一塊的那幾段不畫
func strokes(g: CanvasItem, color: Color, wide: float) -> void:  # path 裡一段接一段
	for i in path.size() - 1:
		if bolt_cut.has_point((path[i] + path[i + 1]) / 2.0):
			continue
		stroke(g, path[i], path[i + 1], color, wide)


# 尖端朝 angle 的三角形: 底在 at, 長 length, 底的一半寬 half
static func spike(g: CanvasItem, at: Vector2, angle: float, length: float, half: float, color: Color) -> void:
	if color.a <= 0.01 or length < 1.0:
		return
	var tip := Vector2.from_angle(angle) * length
	var side := Vector2.from_angle(angle + PI / 2.0) * half
	var p := [at + side, at - side, at + tip]
	var up := absf(tip.y) > absf(tip.x)  # 順著長的那邊一格一格切, 每一刀從哪到哪
	for i in 3:
		p[i] = p[i] / PX if not up else Vector2(p[i].y, p[i].x) / PX
	var points := PackedVector2Array()
	for x in range(floori(minf(p[0].x, minf(p[1].x, p[2].x))), ceili(maxf(p[0].x, maxf(p[1].x, p[2].x)))):
		var lo := INF
		var hi := -INF
		for i in 3:
			var a: Vector2 = p[i]
			var b: Vector2 = p[(i + 1) % 3]
			if (a.x - x - 0.5) * (b.x - x - 0.5) < 0.0:
				var y := a.y + (b.y - a.y) * (x + 0.5 - a.x) / (b.x - a.x)
				lo = minf(lo, y)
				hi = maxf(hi, y)
		if hi < lo:
			continue
		lo = floorf(lo + 0.5)
		hi = maxf(lo + 1.0, floorf(hi + 0.5))
		points.append((Vector2(lo, x + 0.5) if up else Vector2(x + 0.5, lo)) * PX)
		points.append((Vector2(hi, x + 0.5) if up else Vector2(x + 0.5, hi)) * PX)
	if not points.is_empty():
		g.draw_multiline(points, color, PX)


static var sharp := {}
static func crisp(tex: Texture2D) -> Texture2D:  # 放大 2 倍也不糊
	if not sharp.has(tex):
		sharp[tex] = Sprites.crisp(tex)
	return sharp[tex]


static func nearest(pics: Dictionary, r: float) -> int:  # 大小挑最接近的那張 (不縮放)
	var best := 9999
	for size: int in pics:
		if absf(size - r) < absf(best - r):
			best = size
	return best


# 一塊方形 (邊長 size)
static func px(g: CanvasItem, at: Vector2, size: float, color: Color) -> void:
	if color.a <= 0.01:
		return
	var n := maxf(1.0, roundf(size / PX))
	g.draw_rect(Rect2((at / PX - Vector2(n, n) / 2.0 + Vector2(0.5, 0.5)).floor() * PX, Vector2(n, n) * PX), color)


# 從 at 往上的光柱: 寬 wide、高 tall, 越上面越淡, 中間一條亮芯
static func beam(g: CanvasItem, at: Vector2, wide: float, tall: float, color: Color, core: Color) -> void:
	var foot := (at / PX).floor() * PX
	var part := roundf(tall / 8.0 / PX) * PX
	for w: Array in [[wide, Color(color, color.a * 0.4)], [wide * 0.72, Color(color, color.a * 0.5)], [wide * 0.45, Color(color, color.a * 0.6)], [wide / 4.0, core]]:  # 從外到裡一層層亮, 邊緣才不會是一塊長方形
		var half := roundf(w[0] / 2.0 / PX) * PX
		if half <= 0.0 or w[1].a <= 0.01:
			continue
		for k in 8:
			g.draw_rect(Rect2(foot.x - half, foot.y - part * (k + 1), half * 2.0, part), Color(w[1], w[1].a * (1.0 - k / 8.0)))


static func rnd(x: float) -> float:
	return fposmod(sin(x * 12.9898) * 43758.5453, 1.0)


# 拉車巨獸的嘴在哪 (相對巨獸位置): 大吼從這裡出來
static func mouth() -> Vector2:
	return Draw.Stage.Actor.MOUTH.get(Draw.Stage.Actor.animal, Sprites.HORSE_AT) if Sprites.back else Sprites.HORSE_AT


static func ease_out(t: float) -> float:
	return 1.0 - (1.0 - t) * (1.0 - t)


# 毒池: 一窪真的池塘, 畫在怪的腳下 (view/draw.gd 在畫怪之前呼叫)。從中間漫開, 快沒了就縮回去; 裡面的怪和人下半身沉下去 (view/wade.gd)
func zones(g: Game, now: float) -> void:
	Floor.draw(self, g)
	Depth.start(g)
	if Sprites.on:
		for b in rings:
			Art.Ult.mark(g, b)
			if flat(b) and not Depth.onboard(b.pos):
				under(g, b)
	Wade.ponds.clear()
	var here := {}
	var wet: Array = []  # 畫好的池子 [位置, 現在多大]
	for z in g.sim.zones:
		var at: Vector2 = z.pos
		here[at] = true
		if not pond_at.has(at):
			pond_at[at] = clock
		var r: float = z.r
		var grow := mini(int((clock - pond_at[at]) * 16.0), int(z.t * 14.0))
		var size: float = r * [0.34, 0.62, 0.85, 1.0][clampi(grow, 0, 3)]
		Wade.add_pond(at, size, z.t)
		if at.distance_to(g.camera.position) > 1100.0 / g.camera.zoom.x + r:
			continue
		var fade := minf(1.0, z.t / 0.25)
		if not Sprites.on:
			dot(g, at, r, Color(0.1, 0.32, 0.12, 0.34 * fade))
			ring(g, at, r, Color(0.65, 1.0, 0.3, 0.45 * fade), 2)
			continue
		if wet.any(func(p: Array) -> bool: return at.distance_to(p[0]) + size <= p[1] + 4.0):  # 整個在另一窪裡面: 水面連成一片, 不要在水中央又冒出一圈岸
			continue
		wet.append([at, size])
		var kind := int(rnd(at.x) * 9.0) % POND_KINDS
		var col := grow if grow < POND_GROW else POND_GROW + (int(now * 5.0) + kind) % POND_LOOP
		var tex: Texture2D = crisp(POOLS[nearest(POOLS, r)])
		var part := tex.get_size() / Vector2(POND_GROW + POND_LOOP, POND_KINDS)
		g.draw_texture_rect_region(tex, Rect2((at / ART - part / 2.0).floor() * ART, part * ART), Rect2(Vector2(col, kind) * part, part), Color(1, 1, 1, fade))
		Art.pool(g, at, r * 0.86, now, fade * 0.9)
		var mix := mix_of(z.get("look", ""))
		if mix.a > 0.0:  # 合體: 水裡混著另一把顏色的泡泡
			for i in 6:
				var t := now * 1.3 + rnd(i + at.y)
				var key := floorf(t) * 3.1 + i * 7.3
				dot(g, at + Vector2.from_angle(rnd(key) * TAU) * r * 0.75 * sqrt(rnd(key + 0.6)) + Vector2(0, -5.0 * fposmod(t, 1.0)), 2.0 + 2.0 * rnd(key + 1.4), Color(mix, 0.85 * fade * (1.0 - fposmod(t, 1.0))))
		var plague: bool = r >= 90.0 and "毒霧塔" in str(z.get("src", ""))
		if grow >= POND_GROW and (plague or "毒池+" in str(z.get("look", ""))):  # 整池漫開了才伸出來
			Art.haunt(Depth, at, r, now, fade, "u_skull" if plague else "u_hands", 1 if plague else 3)
	if pond_at.size() > here.size():
		for at: Vector2 in pond_at.keys():
			if not here.has(at):
				pond_at.erase(at)


# 掉進毒池: 毒液往上濺一圈。big: 多大一隻
func plop(at: Vector2, big: float) -> void:
	if loose.size() > Art.MAX_LOOSE * 0.7:  # 一大群一起掉進去, 不用每隻都濺
		return
	for i in 3 + int(3.0 * big):
		spill("bubble", at + Vector2(randf_range(-10, 10) * big, randf_range(-3, 3)), 1 + randi() % 3, Color.WHITE, Vector2(randf_range(-60, 60), randf_range(-90, -35)) * big)
	for i in 5:
		emit(SHARD, at, Vector2(randf_range(-90, 90), randf_range(-190, -90)) * lerpf(0.7, 1.0, big), randf_range(0.3, 0.5), randf_range(2, 4), VENOM if i % 2 else Color("d8ff8a"))


# 底下那一層貼在地上 (焦黑、結霜、地上的圈)
static func flat(b: Ring) -> bool:
	return b.age >= 0.0 and not b.props.is_empty() and b.tag in Depth.FLAT


func under(g: CanvasItem, b: Ring) -> void:
	if not b.big or not Art.Ult.ground(self, g, b, host != null and host.settings.calm):
		var t := b.age / b.life
		ground(g, b, t, ease_out(t), 1.0 - t)


# 戰車後面的: 戰車還沒畫之前先畫, 就會被擋住
func draw_back(g: Game, now: float) -> void:
	Depth.collect(self, host != null and host.settings.calm)
	Depth.draw(self, g, Depth.back)
	Charge.draw(self, g, func(at: Vector2) -> bool: return not Depth.hidden(at))
	axes(g, g.sim, now, false, 1)
	draw_bits(g, false, 1)


# 蓋在戰車、巨獸、人上面的; 有前後的零件和飛的東西由 Draw.depth 一排一排畫 (view/fx_depth.gd)
func draw(g: Game, now: float) -> void:
	for b in rings:
		if b.age < 0.0:
			continue
		if b.props.is_empty() or not Sprites.on:
			draw_ring(g, b, now)
		elif not flat(b) or Depth.onboard(b.pos):
			under(g, b)
	Charge.draw(self, g, Depth.hidden)
	axes(g, g.sim, now, false, -1)
	for s in bolts:
		if s.tag != "落雷":
			draw_bolt(g, s)
	draw_bits(g, false, -1)
	beast_bar(g)
	if g.settings.numbers and not over_night():  # 設定裡可以關掉傷害數字
		draw_nums(g)


# 夜裡再畫一次會發光的特效。who: 2 人分割畫面時照第幾位玩家的鏡頭畫, 只露出他那一側
const LIT := ["寒霜", "火環", "隕石", "砲塔", "自爆蟲", "頭目", "落雷", "落點", "聖光", "升級", "寶箱", "蓋塔", "修補塔", "血鐮", "震地錘", "旋風", "羅盤", ""]
func draw_glow(who: int) -> void:
	var cut := host.split.active()
	if Draw.Night.dark_now <= 0.02 or not host.started or host.town.visible or (who == 1 and not cut):
		return
	var glow := glows[who]
	clip(glow, (1.0 if who == 1 else -1.0) if cut else 0.0)
	glow.draw_set_transform_matrix((host.split.view if who == 1 else host.get_viewport()).get_canvas_transform())
	var now := Time.get_ticks_msec() / 1000.0
	var cam: Camera2D = host.split.cam if who == 1 else host.camera
	var view := Rect2(cam.position + cam.offset - glow.size / 2.0 / cam.zoom, glow.size / cam.zoom)
	Floor.draw(self, glow, true)
	Art.dim = Color(0.88, 0.74, 0.62, clampf(Draw.Night.dark_now * 1.5 - 0.3, 0.0, 1.0))
	Depth.draw(self, glow, Depth.over)  # 站在車和巨獸前面的石頭、手: 夜裡的光會把車身的花紋印上去, 看起來像透明的, 蓋回來
	Art.dim = Color.WHITE
	for b in rings:
		if Sprites.on:
			Art.Ult.mark(glow, b, 0.45)
		if b.age >= 0.0 and view.grow(b.r + 80.0).has_point(b.pos) and b.tag in LIT and (b.age < b.life * 0.6 or not b.tag in ["隕石", "砲塔", "自爆蟲", "頭目"]):  # 爆炸的後半是煙, 不會發光
			draw_ring(glow, b, now)
	for s in flying:
		if (s.tag in ["隕石", "冰霜塔", "攻城蟲"] or s.big) and view.grow(80.0).has_point(s.from.lerp(s.to, s.age / s.life)) and not Depth.hidden(Depth.shot_foot(s)):
			draw_fly(glow, s)
	Charge.draw(self, glow, Depth.hidden)
	axes(glow, host.sim, now, true, -1)
	for s in bolts:
		if view.grow(80.0).intersects(Rect2(s.from, s.to - s.from).abs()):
			draw_bolt(glow, s)
	for b in host.sim.bolts:  # 怪的酸液: 夜裡更要看得到
		acid(glow, b.pos)
	for l: Array in loose:
		if Art.lit(l[0].id) and view.grow(40.0).has_point(l[1]):
			Art.cut = Depth.cover(Depth.foot_of(l[0], l[1], l[2]))
			Art.play(glow, l[0], l[1], l[2])
	Art.cut = Rect2()
	for w: Array in Units.warned:  # 沒開 2.5D 的夜裡: 預告圈在腳前面的那半圈
		Units.ring(glow, w[0], w[1], true)
	draw_bits(glow, true, -1)
	if cut:  # 火星和螢光: 不分割時由 view/weather.gd 的 over_night 畫
		var dark: float = Draw.Night.dark_now
		Draw.Weather.both(glow, host.sim, now, Draw.Weather.views_of([host.split.cam if who == 1 else host.camera], glow.size), dark, dark)


const AXE_BIG := Vector2(72, 72)  # 風暴斧畫多大 (判定範圍不變)
# 旋斧: 繞著英雄轉的斧頭, 後面拖一段弧; 進化 (風暴斧) 變大、雙刃、拖橘色的火
func axes(g: CanvasItem, sim: Sim, now: float, lit := false, layer := 0) -> void:  # lit: 夜裡發光的那一層, 只畫風暴斧
	for who in sim.party():
		sim.swap(who)
		if sim.down <= 0.0 and sim.weapons.has("旋斧") and (not lit or sim.evolved.has("旋斧")):
			var n: int = sim.weapons["旋斧"]
			var big: bool = sim.evolved.has("旋斧")
			var reach := sim.axe_reach()
			var scale := 2.1 if big else 1.7
			var mix: Color = MIX.get(Weapons.partner(sim, "旋斧"), Color.TRANSPARENT)
			for i in n:
				var a := now * 6.0 + TAU * i / n
				var at := sim.hero + Vector2.from_angle(a) * reach
				if layer != 0 and Depth.hidden(at + FEET, Depth.onboard(sim.hero)) != (layer > 0):  # layer: 1 只畫車後面的, -1 只畫前面的
					continue
				arc(g, sim.hero, reach, a - (1.0 if big else 0.6), a, Color(FIRE if big else STEEL, 0.22), 10.0 if big else 6.0)
				if big:
					arc(g, sim.hero, reach, a - 0.5, a, Color(EMBER, 0.4), 4.0)
					if Sprites.on:  # 風暴斧: 後面一串大小不一的火
						if not host.settings.calm:  # 斧頭之間連著閃電, 一圈都是雷
							var next := a - TAU / n
							for k in 4:
								if Art.rnd(floorf(now * 9.0) + k * 2.3 + i * 5.1) < 0.45:  # 斷斷續續, 不是一圈電線
									continue
								jag(sim.hero + Vector2.from_angle(lerpf(next, a, k / 4.0)) * reach, sim.hero + Vector2.from_angle(lerpf(next, a, (k + 1) / 4.0)) * reach, floorf(now * 20.0) + k * 5.1 + i, 9.0)
								strokes(g, Color(0.2, 0.6, 1.0, 0.5), 10.0)
								strokes(g, Color(0.9, 1.0, 1.0, 0.95), 4.0)
						arc(g, sim.hero, reach - 16.0, a - 0.5, a - 0.15, Color(0.6, 0.9, 1.0, 0.3), 4.0, 1.0, 2.0)  # 帶起來的風
						arc(g, sim.hero, reach + 18.0, a - 0.6, a, Color(1.0, 0.85, 0.5, 0.4), 4.0, 1.0, 2.0)
						for k in range(6, 0, -1):  # 斧頭後面一條大火
							var lag := a - k * 0.09
							Art.put(g, "flame", int(Art.rnd(floorf(now * 14.0) + k + i * 3.0) * 12.0) / 4 * 4 + k / 3, 2 + k, sim.hero + Vector2.from_angle(lag) * reach + Vector2(0, 8))
						for k in range(6, 0, -1):
							var back := a - k * 0.13
							var flick := floorf(now * 18.0) + k * 3.0 + i
							Art.put(g, "flame", int(Art.rnd(flick) * 3.0) * 4 + 3, 3 + k, sim.hero + Vector2.from_angle(back) * (reach + (Art.rnd(flick + 0.4) - 0.5) * 14.0))
				if mix.a > 0.0:  # 合體: 斧頭外側多拖一道另一把的顏色
					arc(g, sim.hero, reach + 12.0, a - 0.8, a, Color(mix, 0.7), 4.0)
				var spin := now * 14.0 + i
				if art(g, "axe", big, at, AXE_BIG if big and Sprites.on else Vector2.ZERO, spin):  # 有圖就畫圖 (自己轉), 後面的弧照畫
					continue
				var along := Vector2.from_angle(spin)
				stroke(g, at - along * 9.0 * scale, at + along * 9.0 * scale, WOOD, 2.5 * scale)
				for side: float in ([-1.0, 1.0] if big else [1.0]):
					var head := at + along * 5.0 * scale
					var out := along.orthogonal() * side
					spike(g, head + out * 8.0 * scale, out.angle() + PI, 8.0 * scale, 6.0 * scale, Color("ff8a4a") if big else Color("9aa3b5"))  # 斧刃: 靠柄的地方窄, 刃口寬
					stroke(g, head + out * 8.0 * scale - along * 6.0 * scale, head + out * 8.0 * scale + along * 6.0 * scale, Color.WHITE if not big else EMBER, 3.0)
		sim.swap(who)


# V2 的武器特效圖 (assets/v2/fx_*.png; big: 進化後的 _evo): 中心放在 at, 畫成 size 大 (不給就照原尺寸), 轉 angle。
# 素材圖關掉或圖不見回傳 false, 由呼叫的人用程式畫
func art(g: CanvasItem, id: String, big: bool, at: Vector2, size := Vector2.ZERO, angle := 0.0, color := Color.WHITE) -> bool:
	if not Sprites.on:
		return false
	var tex := fine(id, big) if not id.begins_with("v2_") else Sprites.sheet(id + ("_evo" if big else ""))  # v2_ 開頭: 直接是圖的名字
	if tex == null:
		return false
	if size == Vector2.ZERO:
		size = tex.get_size()
	var n := Vector2i(cells(size.x / 2.0), cells(size.y / 2.0))
	var turn := posmod(roundi(angle / TAU * TURNS), TURNS)
	var key := Vector4i(n.x, n.y, turn, hash(tex))
	var out: Texture2D = baked.get(key)
	if out == null:
		out = bake(tex, n, turn)
		if out == null:
			return false
		if baked.size() >= BAKED_MAX:
			last_baked = baked
			baked = {}
		baked[key] = out
	var full := Vector2i(out.get_size())
	g.draw_texture_rect(out, Rect2(place(at, full.x, full.y).origin, Vector2(full) * PX), false, color)
	return true


# 武器特效的原圖 (沒有粗化成 2×2 的那張)
static var fines := {}
static func fine(id: String, big: bool) -> Texture2D:
	var file := "res://assets/v2/fx_%s%s.png" % [id, "_evo" if big else ""]
	if not fines.has(file):
		fines[file] = load(file) if ResourceLoader.exists(file) else null
	return fines[file]


# 把圖縮放、轉好角度, 重新對到格子上 (直接放大或轉的話, 像素會變粗變斜)。做過的留著
const TURNS := 24  # 一圈轉幾格
const BAKED_MAX := 600
static var baked := {}
static var last_baked := {}  # 上一批, 和 last_shapes 一樣晚一批才丟
static var sources := {}  # 原圖 -> 它的像素 (每次都跟顯示卡要會頓)
static func bake(tex: Texture2D, n: Vector2i, turn: int) -> Texture2D:
	if not sources.has(tex):
		var raw: Image = (tex.diffuse_texture if tex is CanvasTexture else tex).get_image()
		if raw == null or raw.is_empty():
			return null
		raw = raw.duplicate()
		if raw.is_compressed():
			raw.decompress()
		raw.convert(Image.FORMAT_RGBA8)
		sources[tex] = raw
	var img: Image = sources[tex].duplicate()
	img.resize(n.x, n.y, Image.INTERPOLATE_NEAREST)
	if turn != 0:
		var from := img.get_data().to_int32_array()
		var side := ceili(Vector2(n).length())
		var to := PackedInt32Array()
		to.resize(side * side)
		var along := Vector2.from_angle(-TAU * turn / TURNS)  # 往回轉, 找這一格原本在圖的哪裡
		for y in side:
			for x in side:
				var v := Vector2(x + 0.5 - side / 2.0, y + 0.5 - side / 2.0)
				var ax := floori(v.x * along.x - v.y * along.y + n.x / 2.0)
				var ay := floori(v.x * along.y + v.y * along.x + n.y / 2.0)
				if ax >= 0 and ay >= 0 and ax < n.x and ay < n.y:
					to[y * side + x] = from[ay * n.x + ax]
		img = Image.create_from_data(side, side, false, Image.FORMAT_RGBA8, to.to_byte_array())
	return Sprites.crisp(ImageTexture.create_from_image(img))


# 素材圖模式下, 飛出去的東西用素材包的圖 (view/sprites.gd 的 SHOTS); 沒有圖就回傳 false, 由呼叫的人用程式畫
func sprite_shot(g: CanvasItem, tag: String, at: Vector2, dir: Vector2) -> bool:
	var img := Sprites.pick(Sprites.SHOTS, tag)
	if img.is_empty():
		return false
	Sprites.put(g, img, at, dir.x < 0.0)
	return true


# 飛的東西後面拖的零件
func trail(g: CanvasItem, s: Shot, at: Vector2, dir: Vector2, t: float) -> void:
	var now := s.age
	match s.tag:
		"隕石":
			at = s.from.lerp(s.to, t * t)
			Art.tail(g, "flame_blue" if s.big else "flame", at, dir, 60.0, 4, s.seed, now, Color.WHITE, 12.0)
			Art.tail(g, "lick_blue" if s.big else "lick", at, dir, 120.0, 14, s.seed, now, Color.WHITE, 26.0)
		"砲塔":
			var lift := Vector2(0, -sin(t * PI) * 58.0)
			Art.tail(g, "puff", at + lift, dir, 46.0, 4, s.seed, now, Color(0.75, 0.73, 0.72, 0.5))
			if s.big:
				Art.tail(g, "lick", at + lift, dir, 40.0, 6, s.seed, now, Color.WHITE, 10.0)
		"冰霜塔":
			Art.tail(g, "star", at, dir, 60.0, 6, s.seed, now, Art.FROST, 16.0)
		"毒霧塔":
			Art.tail(g, "bubble", at + Vector2(0, -sin(t * PI) * 44.0), dir, 40.0, 4, s.seed, now, Color.WHITE, 14.0)
		"攻城蟲":
			Art.tail(g, "puff", at + Vector2(0, -sin(t * PI) * 70.0 - 20.0 * t), dir, 50.0, 5, s.seed, now, Color(Art.EARTH, 0.55), 14.0)
		"飛刀", "箭塔", "十字弩", "長矛":
			if s.big:
				Art.tail(g, "star", at, dir, 70.0, 5, s.seed, now, ICE if s.tag == "飛刀" else Color("9fe8f4") if s.tag == "長矛" else GOLD, 16.0)
				if s.tag == "箭塔":  # 連弩塔: 整支箭都在燒
					Art.tail(g, "flame", at, dir, 50.0, 4, s.seed, now, Color.WHITE, 8.0)
					Art.tail(g, "lick", at, dir, 110.0, 12, s.seed, now, Color.WHITE, 18.0)
			elif s.full:
				Art.tail(g, "star", at, dir, 50.0, 3, s.seed, now, Color.WHITE, 12.0)


func draw_fly(g: CanvasItem, s: Shot) -> void:
	var t := s.age / s.life
	var dir := s.from.direction_to(s.to)
	var angle := dir.angle()
	var at := s.from.lerp(s.to, t)
	if s.mix.a > 0.0:  # 合體: 兩旁多兩道另一把顏色的光
		var head := at
		match s.tag:  # 這三種不是等速直直飛 (和下面的算法一樣)
			"長矛":
				head = s.from.lerp(s.to, ease_out(minf(1.0, t * 1.6)))
			"迴旋鏢":
				head = s.from.lerp(s.to, sin(t * PI))
			"隕石":
				head = s.from.lerp(s.to, t * t)
		for side: float in [-1.0, 1.0]:
			var off := dir.orthogonal() * side
			stroke(g, head - dir * 58.0 + off * 12.0, head - dir * 8.0 + off * 6.0, Color(s.mix, 0.75), 4.0)
	if Sprites.on:
		if s.tag in ["箭塔", "冰霜塔", "毒霧塔", "十字弩", "飛刀"] and not g is Control:  # 飛在半空: 地上一小塊影子跟著, 快到時變近
			stroke(g, at + Vector2(0, 20.0 - 10.0 * t) - dir * 7.0, at + Vector2(0, 20.0 - 10.0 * t) + dir * 5.0, Color(0, 0, 0, 0.2), 3.0)
		trail(g, s, at, dir, t)
	match s.tag:
		"飛刀":
			var k := 2.0 if s.big else 1.6
			stroke(g, at - dir * (44.0 if s.big else 26.0), at - dir * 6.0, Color(ICE if s.big else GOLD, 0.45), 3.0 * k)
			if s.big:  # 千刃: 每一把旁邊跟著一排冰藍色的刀影
				stroke(g, at - dir * 90.0, at - dir * 6.0, Color(1, 1, 1, 0.7), 1.0)
				if Sprites.on:
					for i in 4:
						var off := dir.orthogonal() * (12.0 + 12.0 * (i / 2)) * (1.0 if i % 2 else -1.0) - dir * (18.0 + 20.0 * (i / 2) + 10.0 * rnd(s.seed + i))
						stroke(g, at + off - dir * 40.0, at + off - dir * 8.0, Color(0.6, 0.85, 1.0, 0.55), 1.0)
						art(g, "knife", false, at + off, Vector2(28, 28), angle - 0.45, Color(0.55, 0.82, 1.0, 0.7))
			if not art(g, "knife", s.big, at, Vector2(32, 32) if not s.big else Vector2.ZERO, angle - (0.45 if not s.big else 0.0)):  # V2 的刀尖朝右下 (約 26 度); 千刃的扇形朝右
				stroke(g, at - dir * 10.0 * k, at - dir * 3.0 * k, WOOD, 4.0 * k)
				spike(g, at - dir * 4.0 * k, angle, 15.0 * k, 4.0 * k, STEEL)
		"箭塔":
			if s.big:
				stroke(g, at - dir * 56.0, at - dir * 20.0, Color(GOLD, 0.5), 4.0)
			if not art(g, "v2_shot_arrow", false, at - dir * 8.0, Vector2(46, 46) if s.big else Vector2(32, 32), angle):  # 沙子軒 #246 的箭 (朝右, 放大 2 倍), 跟著方向轉
				stroke(g, at - dir * 24.0, at + dir * 2.0, WOOD, 3.0)
				stroke(g, at - dir * 27.0, at - dir * 19.0, Color("e8e2d0"), 7.0)
				spike(g, at, angle, 12.0, 6.0, GOLD if s.big else STEEL)
		"十字弩":  # 弩箭: 粗短的木桿、鐵頭、後面兩片尾羽; 八方弩多一道金色的拖尾
			var trail := 70.0 if s.big else 40.0
			if s.big and Sprites.on:  # 八方弩: 一道道光束
				stroke(g, s.from.lerp(at, 0.25), at, Color(1.0, 0.69, 0.13, 0.38 * (1.0 - t * 0.6)), 14.0)
				stroke(g, s.from.lerp(at, 0.4), at, Color(1.0, 0.96, 0.75, 0.8 * (1.0 - t * 0.6)), 4.0)
			stroke(g, at - dir * trail, at - dir * 8.0, Color(GOLD if s.big else Color("e8e2d0"), 0.4 * (1.0 - t * 0.5)), 4.0 if s.big else 3.0)
			if not art(g, "crossbow", false, at - dir * 8.0, Vector2.ZERO, angle, GOLD.lerp(Color.WHITE, 0.5) if s.big else Color.WHITE):  # V2 弩箭朝右, 跟著方向轉 (八方弩的圖是一整圈, 不是單支箭, 不用)
				stroke(g, at - dir * 26.0, at, Color("3a2416"), 7.0)
				stroke(g, at - dir * 26.0, at, WOOD, 4.0)
				for side: float in [-1.0, 1.0]:
					stroke(g, at - dir * 26.0, at - dir * 18.0 + dir.orthogonal() * side * 7.0, Color("c8402a") if s.big else Color("e8e2d0"), 3.0)
				spike(g, at + dir * 4.0, angle, 13.0, 8.0, GOLD if s.big else STEEL)
		"冰霜塔":
			stroke(g, at - dir * 34.0, at - dir * 4.0, Color(ICE, 0.45), 6.0)
			if not sprite_shot(g, s.tag, at, dir):
				spike(g, at, angle, 16.0, 7.0, ICE)
				spike(g, at, angle + PI, 12.0, 7.0, Color("d8f4ff"))
			if s.big:
				stroke(g, at - dir * 6.0, at + dir * 8.0, Color.WHITE, 2.0)
		"長矛":
			var head := s.from.lerp(s.to, ease_out(minf(1.0, t * 1.6)))
			var fade := 1.0 - t
			var tint := (Color("30c8e0") if Sprites.on else GOLD) if s.big else STEEL
			if s.big and Sprites.on:  # 三叉戟: 一整條水龍衝過去
				stroke(g, s.from, head, Color(0.03, 0.3, 0.5, 0.4 * fade), 40.0)
				for i in 3:
					jag(s.from, head, s.seed + i * 9.0 + floorf(s.age * 24.0), 13.0)
					strokes(g, Color([Color("1298c4"), Color("7ceaf0"), Color.WHITE][i], 0.85 * fade), [10.0, 6.0, 2.0][i])
				for i in 2:  # 矛尖的衝擊波
					arc(g, head - dir * 26.0 * i, 34.0 - 8.0 * i, angle - 1.2, angle + 1.2, Color(0.8, 1.0, 1.0, 0.8 * fade), 4.0)
			stroke(g, s.from, head, Color(tint, 0.35 * fade), 10.0 if s.big else 7.0)
			stroke(g, s.from, head, Color(1, 1, 1, 0.6 * fade), 2.0)
			if art(g, "spear", s.big, head - dir * 26.0, Vector2(64, 24 if s.big else 16) * 1.25, angle, Color(1, 1, 1, minf(1.0, fade * 3.0))):  # V2 的矛朝右
				pass
			else:
				stroke(g, head - dir * 70.0, head, Color(WOOD, minf(1.0, fade * 3.0)), 5.0)
				spike(g, head, angle, 24.0, 8.0, Color(tint, minf(1.0, fade * 3.0)))
			if s.big and not Sprites.on:  # 三叉戟: 兩邊各多一根尖
				for side: float in [-1.0, 1.0]:
					spike(g, head - dir * 2.0 + dir.orthogonal() * side * 10.0, angle, 17.0, 5.0, Color(tint, minf(1.0, fade * 3.0)))
		"迴旋鏢":
			var home := s.from if t < 0.5 or host.sim.party() > 1 else s.from.lerp(host.sim.hero, (t - 0.5) * 2.0)  # 回程追著英雄現在的位置
			for ghost in 3:  # 後面兩個越來越淡的殘影
				var gt := maxf(0.0, t - ghost * 0.05)
				var where := home.lerp(s.to, sin(gt * PI))
				var spin := gt * 30.0 + s.seed
				var alpha := 1.0 if ghost == 0 else 0.35 / ghost
				if s.big and Sprites.on:  # 雙月刃: 比人還大的彎月, 後面拖一圈刀光
					Art.put(g, "crescent", 0, posmod(roundi(spin / TAU * 24.0), 24), where, Color(1, 1, 1, alpha))
					arc(g, where, 56.0, spin - 1.9, spin + 0.2, Color(0.83, 0.82, 1.0, 0.45 * alpha), 2.0)
					arc(g, where, 50.0, spin - 1.3, spin + 0.2, Color(0.71, 0.69, 0.96, 0.4 * alpha), 5.0)
					if ghost == 0:
						Art.put(g, "star", int(s.seed) * 4, int(s.age * 18.0) % 9, where + Vector2.from_angle(spin + 0.9) * 48.0)
					continue
				if art(g, "boomerang", s.big, where, Vector2(36, 36), spin, Color(1, 1, 1, alpha)):
					continue
				if s.big:  # 雙月刃: 淡紫色的彎月
					arc(g, where, 20.0, spin, spin + PI * 1.2, Color(0.72, 0.62, 1.0, alpha), 9.0)
					arc(g, where, 23.0, spin + 0.2, spin + PI, Color(1, 1, 1, alpha), 3.0)
				else:
					var arm := Vector2.from_angle(spin)
					stroke(g, where, where + arm * 20.0, Color(Color("e8b86a"), alpha), 7.0)
					stroke(g, where, where + arm.rotated(1.9) * 20.0, Color(Color("b8813a"), alpha), 7.0)
					if ghost == 0:
						dot(g, where, 4.5, Color("fff0c8"))
		"隕石":
			at = s.from.lerp(s.to, t * t)
			var hot := Color("9fd0ff") if s.big else FIRE
			var size := 13.0 if s.big else 10.0
			if not Sprites.on:
				stroke(g, at - dir * 90.0, at, Color(hot, 0.35), size * 1.6)
				stroke(g, at - dir * 60.0, at, Color(EMBER if not s.big else Color.WHITE, 0.7), size * 0.6)
			if s.big and Sprites.on:  # 進化後是藍色的火: 石頭外面包著一團
				var now := Time.get_ticks_msec() / 1000.0
				Art.tail(g, "puff", at, dir, 260.0, 14, s.seed, now, Color(0.3, 0.5, 0.95, 0.5), 46.0)
				Art.tail(g, "flame_blue", at + Vector2(0, 14), dir, 210.0, 18, s.seed, now, Color.WHITE, 34.0)
				Art.tail(g, "lick_blue", at, dir, 250.0, 16, s.seed + 3.0, now, Color.WHITE, 52.0)
				Art.tail(g, "star", at, dir, 280.0, 8, s.seed + 5.0, now, Color("c8e8ff"), 60.0)
				for i in 3:
					Art.put(g, "blast_blue", int(s.seed) * 4, 2 + int(s.age * 30.0 + i) % 3, at - dir * 22.0 * i)
				Art.put(g, "stone", int(s.seed) * 4, int(s.age * 24.0) % 8, at)
			elif not art(g, "meteor", s.big, at - dir * 10.0, Vector2.ZERO, angle - 0.95):  # V2 的隕石往右下 (約 55 度) 掉
				dot(g, at, size + 3.0, hot)
				dot(g, at + dir * 2.0, size - 2.0, Color("5a3a2a") if not s.big else Color("e8f4ff"))
			ring(g, s.to, 18.0, Color(hot, 0.5 * t), 2.0)  # 落點先亮一圈
		"砲塔":
			var lift := Vector2(0, -sin(t * PI) * 58.0)
			dot(g, at + Vector2(0, 6), 7.0 - 3.0 * sin(t * PI), Color(0, 0, 0, 0.32), 0.5)  # 地上的影子: 飛越高越小
			if not sprite_shot(g, s.tag, at + lift, dir):
				dot(g, at + lift, 8.0 if s.big else 6.0, Color("2e2f38"))
				dot(g, at + lift + Vector2(-2, -2), 2.0, Color("8a8f9c"))
			Art.put(g, "star", int(s.seed), int(s.age * 30.0) % 4, at + lift + Vector2(4, -8), Color("ffd45e"))  # 引信的火花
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
			dot(g, at + arc, 12.0, Units.DANGER_EDGE)
			dot(g, at + arc, 10.0, Units.DANGER)
			dot(g, at + arc, 7.0, Color("7a6a4a"))
			dot(g, at + arc + Vector2(-2, -2), 3.0, Color("a89a72"))


# 電: 每 0.04 秒換一次鋸齒, 外面一層光、裡面一條亮芯
func draw_bolt(g: CanvasItem, s: Shot) -> void:
	if g is Control or s.tag != "落雷":
		Art.cut = Depth.cover(s.to)
		bolt_cut = Art.cut
		if s.tag != "落雷" and Depth.wagon.has_point(s.from) and bolt_cut.has_point(s.from):  # 車上的塔往車後面打: 只有後面的欄杆擋得到
			bolt_cut.size.y = Depth.RAIL
	bolt(g, s)
	Art.cut = Rect2()
	bolt_cut = Rect2()


func bolt(g: CanvasItem, s: Shot) -> void:
	var t := s.age / s.life
	var fade := 1.0 - t
	if s.tag == "":  # 沒說是誰打的: 一條線
		stroke(g, s.from, s.to, Color(GOLD, fade), 3)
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
		glow = Color("ff9a2a") if s.big else Color("b98cff")  # 雷暴塔: 金色的電
		core = Color("fff6c0") if s.big else Color("f0e0ff")
		wide = 6.0 if s.big else 3.0
		amp = 14.0 if s.big else 9.0
	elif s.big:  # 雷霆鎖鏈
		glow = Color("3f8cff")
		core = Color.WHITE
		wide = 6.0
		amp = 14.0
	var frame := 0.0 if host.settings.calm else floorf(s.age / 0.04)  # 減少閃光: 電的形狀不跟著翻
	if s.big and Sprites.on:  # 大招: 主幹粗一倍, 旁邊再纏兩條
		if s.tag == "落雷":
			if not bolt_cut.has_area():
				beam(g, s.to, 58.0 * fade, 320.0, Color(glow, 0.34 * fade), Color(1, 1, 1, 0.5 * fade))
			wide = 10.0
		for i in 2:
			jag(s.from, s.to, s.seed + frame * 2.9 + 20.0 * (i + 1), amp * 1.9)
			strokes(g, Color(glow, 0.75 * fade), 4.0)
			strokes(g, Color(core, 0.8 * fade), 2.0)
	jag(s.from, s.to, s.seed + frame * 3.7, amp)
	strokes(g, Color(glow, (0.5 if s.big else 0.28) * fade), wide * 2.5)
	strokes(g, Color(core, minf(1.0, fade * 1.6)), wide)
	if Sprites.on:  # 岔出去的小電: 幾條、從哪裡岔、多長都不一樣, 每次翻新
		var trunk := path.duplicate()
		for i in (4 if s.big else 2) + (1 if s.tag == "落雷" else 0):
			var key := s.seed + frame * 1.9 + i * 11.3
			var from := trunk[1 + int(rnd(key) * (trunk.size() - 2))]
			var out := (s.to - s.from).normalized().rotated((0.5 + rnd(key + 1.0) * 0.8) * (1.0 if rnd(key + 2.0) > 0.5 else -1.0))
			jag(from, from + out * (14.0 + 50.0 * rnd(key + 3.0) * rnd(key + 4.0)), key, amp * 0.6)
			strokes(g, Color(core, 0.85 * fade), PX if rnd(key + 5.0) > 0.3 else PX * 2.0)
	elif s.big or s.tag == "落雷":  # 中間岔出一小段
		var mid := path[path.size() / 2]
		var out := (s.to - s.from).normalized().rotated(0.9 if rnd(s.seed) > 0.5 else -0.9)
		jag(mid, mid + out * (50.0 + 40.0 * rnd(s.seed + 1.0)), s.seed + frame * 5.1, amp * 0.6)
		strokes(g, Color(core, 0.8 * fade), wide * 0.5)
	if s.mix.a > 0.0:  # 合體: 旁邊纏一條另一把顏色的電
		jag(s.from, s.to, s.seed + frame * 2.3 + 40.0, amp * 2.0)
		strokes(g, Color(s.mix, minf(1.0, fade * 1.4)), wide)
	if Sprites.on:
		if s.tag != "落雷":  # 落雷打到地上另外有「落點」
			Art.put(g, "zap", int(rnd(s.seed) * 8.0), int(t * 6.0), s.to)
		return
	spark(g, s.to, (8.0 + wide * 2.5) * (0.5 + 0.5 * fade), Color(core, fade), Color(glow, 0.7 * fade))


# 打中的那一點: 十字的星芒, 中間一小塊亮
static func spark(g: CanvasItem, at: Vector2, r: float, core: Color, halo: Color) -> void:
	dot(g, at, r * 0.45, halo)
	for d: Vector2 in [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]:
		px(g, at + d * r * 0.6, 4.0, halo)
		px(g, at + d * r, 2.0, core)
	px(g, at, 6.0, core)


# 怪吐的酸液: 深色邊、桃紅、中間的亮芯
func acid(g: CanvasItem, at: Vector2) -> void:
	if Sprites.on:
		var now := Time.get_ticks_msec() / 1000.0
		Art.put(g, "blob", int(now * 3.0), int(now * 12.0) % 6, at)
		return
	dot(g, at, 8.0, Units.DANGER_EDGE)
	dot(g, at, 6.0, Units.DANGER)
	dot(g, at, 2.0, Units.DANGER_CORE)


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


# 同一道刀光, 用烤好的紋路 (刀刃、一絲絲的血、破碎的尾巴) 沿著弧貼上去
static func blade(g: CanvasItem, at: Vector2, r: float, from: float, to: float, long: float, thick: float, alpha: float) -> void:
	const PARTS := 26
	var sweep := minf(long, to - from)
	if sweep <= 0.02 or alpha <= 0.01:
		return
	var tex := Art.pic(0)
	var all: Array = Art.Atlas.FRAMES["slash"]
	var size := tex.get_size()
	var spots := PackedVector2Array()
	var uvs := PackedVector2Array()
	var index := PackedInt32Array()
	for i in PARTS + 1:
		var way := Vector2.from_angle(to - sweep * i / PARTS)
		spots.append_array([at + way * r, at + way * r * (1.0 - thick)])
		var u: float = (all[0] + 0.5 + (all[2] - 1.0) * i / PARTS) / size.x
		uvs.append_array([Vector2(u, (all[1] + 0.5) / size.y), Vector2(u, (all[1] + all[3] - 0.5) / size.y)])
		if i > 0:
			var k := i * 2
			index.append_array([k - 2, k - 1, k, k - 1, k + 1, k])
	RenderingServer.canvas_item_add_triangle_array(g.get_canvas_item(), index, spots, PackedColorArray([Color(1, 1, 1, alpha)]), uvs, PackedInt32Array(), PackedFloat32Array(), tex.get_rid())


# 一道彎月形的刀光: 刀頭在 to, 往回拖 long 那麼長 (不超過 from); 中段最厚 (半徑的 thick 倍), 頭尾收尖, 越後面越暗
static func slash(g: CanvasItem, at: Vector2, r: float, from: float, to: float, long: float, thick: float, alpha: float) -> void:
	const SHAPE := [0.35, 0.75, 1.0, 0.95, 0.8, 0.6, 0.4, 0.2]  # 刀頭到刀尾
	var head := roundi(to / TAU * STEPS / 2.0) * 2  # 兩步兩步走: 存起來的弧少一半, 看不出差別
	var part := maxi(1, roundi(minf(long, to - from) / TAU * STEPS / SHAPE.size()))
	for k in SHAPE.size():
		var a := float(head - (k + 1) * part) * TAU / STEPS
		var b := float(head - k * part) * TAU / STEPS
		if a < from - 0.02:
			return
		var wide := maxf(PX, r * thick * SHAPE[k])
		var dim := 1.0 - k / 9.0
		arc(g, at, r - wide / 2.0, a, b, Color(Color("a3102e").lerp(Color("e8304a"), dim), 0.62 * alpha * dim), wide)
		arc(g, at, r - wide * 0.2, a, b, Color(Color("ff6a72"), 0.8 * alpha * dim), wide * 0.4)
		arc(g, at, r - PX / 2.0, a, b, Color(1.0, 0.92, 0.9, alpha * dim), PX * (2.0 if k < 5 else 1.0))


# 零件底下、貼著地面的那一層: 打得到多遠的圈、地上的裂縫、刀光。零件本身是隨機的, 這一層讓範圍看得準
# 地上一片淡淡的顏色: 濃淡不均、邊緣是碎的 (不是一塊平的圓)
func haze(g: CanvasItem, at: Vector2, r: float, color: Color, kind := 0) -> void:
	if color.a <= 0.01 or r < 4.0:
		return
	var all: Array = Art.Atlas.FRAMES["haze"]
	var k := posmod(kind, 2) * 6
	var part := Vector2(all[k + 2], all[k + 3])
	var big := (part * r / 128.0).round()
	g.draw_texture_rect_region(Art.pic(2), Rect2((at - big / 2.0).floor(), big), Rect2(Vector2(all[k], all[k + 1]), part), color)


func ground(g: CanvasItem, b: Ring, t: float, grow: float, fade: float) -> void:
	var at := b.pos
	var quick := clampf(b.age / 0.35, 0.0, 1.0)  # 衝擊波比零件早結束
	var wave := ease_out(quick)
	var gone := 1.0 - quick
	match b.tag:
		"火環":
			haze(g, at, Art.front(b.r, b.age), Color(0.16, 0.05, 0.02, 0.3 * fade), int(b.seed * 9.0))  # 只有火, 不畫圈: 燒過的地黑一點
		"寒霜":
			haze(g, at, b.r * wave, Color(0.8, 0.95, 1.0, 0.2 * fade), int(b.seed * 9.0))
		"血鐮":
			var s := clampf(b.age / 0.26, 0.0, 1.0)
			if s < 1.0:
				var sweep := TAU if b.big else TAU / 3.0
				var start := b.dir - (0.0 if b.big else sweep / 2.0)
				var tip := start + sweep * ease_out(minf(1.0, s * 1.7))
				var dim := minf(1.0, (1.0 - s) * 1.6)
				blade(g, at, b.r, start, tip, 2.6 if b.big else 1.7, 0.32, dim)
				for i in 5:  # 刀光旁邊幾道長短不一的細線
					var a := start + (tip - start) * rnd(b.seed + i)
					arc(g, at, b.r * (0.62 + 0.33 * rnd(b.seed + i * 2.3)), maxf(start, a - 0.2 - 0.5 * rnd(b.seed + i * 3.7)), a, Color(Color("ff6a72"), 0.7 * dim), PX)
		"自爆蟲":  # 怪的爆炸才留一圈: 要看得出炸到哪
			ring(g, at, b.r * (0.35 + 0.65 * wave), Color(Units.DANGER, 0.7 * gone), 4.0)
		"落雷":
			ring(g, at, b.r * wave, Color(1, 1, 1, gone), 2.0)
		"旋風":
			for i in (5 if b.big else 4):  # 一道道往中間收的風, 遠近長短都不同
				var rr := b.r * (1.0 - 0.75 * rnd(b.seed + i)) * (1.0 - 0.3 * t)
				var a := b.seed + i * 1.7 + b.age * (7.0 + 5.0 * rnd(b.seed + i * 2.1))
				arc(g, at, rr, a, a + 0.8 + 1.6 * rnd(b.seed + i * 3.3), Color(Color("dff5ec"), 0.6 * minf(1.0, fade * 2.0)), PX if i % 2 == 0 else PX * 2.0)
		"聖光":
			haze(g, at, b.r * wave, Color(1.0, 0.95, 0.6, 0.1 * fade), int(b.seed * 9.0))
			ring(g, at, b.r * wave, Color(Color("fff3a0"), 0.6 * fade), 2.0)
		"爆囊":
			ring(g, at, b.r * (0.4 + 0.6 * wave), Color(Units.DANGER, 0.8 * gone), 2.0)
		"修補塔", "治療者", "偷", "鐵殼":
			ring(g, at + Vector2(0, -10 if b.tag != "治療者" else 0), b.r * (0.4 + 0.6 * wave), Color(b.color, 0.8 * gone), 2.0)
		"頭目":
			for i in 3:
				var lag := clampf(b.age * 1.8 - i * 0.2, 0.0, 1.0)
				ring(g, at, b.r * (0.3 + 1.2 * ease_out(lag)), Color(FIRE.lerp(Color.WHITE, i * 0.3), 1.0 - lag), 8.0 - i * 2.0)
		"猛獁":
			for i in 3:
				var out := ease_out(clampf(t * 1.5 - i * 0.2, 0.0, 1.0))
				if out > 0.0:
					ring(g, (at + Sprites.HORSE_AT).lerp(at, out * out), b.r * out, Color(b.color, 0.9 * (1.0 - out)), 6.0 - i * 2.0)
		"升級", "寶箱", "蓋塔", "":
			ring(g, at + Vector2(0, 8 if b.tag == "蓋塔" else 0), b.r * (0.3 + 0.7 * wave), Color(GOLD if b.tag in ["升級", "蓋塔"] else b.color, 0.85 * gone), 4.0, 0.5 if b.tag == "蓋塔" else 1.0)


func draw_ring(g: CanvasItem, b: Ring, now: float) -> void:
	var t := b.age / b.life
	var fade := 1.0 - t
	var grow := ease_out(t)
	var at := b.pos
	if b.mix.a > 0.0 and not Sprites.on:  # 合體: 六段另一把顏色的弧跟著往外轉 (有圖的時候 add_ring 噴的碎片就看得出來)
		for i in 6:
			var a := b.seed + TAU * i / 6.0 + t * 1.5
			arc(g, at, b.r * (0.35 + 0.5 * grow), a, a + 0.55, Color(b.mix, 0.85 * fade), 6.0)
	if not b.props.is_empty() and Sprites.on:
		var on := Depth.onboard(at)
		if on or not flat(b) or not Depth.touches(at, b.r):  # 夜裡再畫一次: 地上的光不要蓋到車和巨獸身上
			under(g, b)
		for p: Art.Prop in b.props:
			if p.glow and b.age >= p.delay:
				Art.cut = Depth.shade(p.hid)
				Art.play(g, p, at, b.age, 0.92, host != null and host.settings.calm)
		Art.cut = Rect2()
		return
	match b.tag:
		"火環":  # 一圈往外燒的火: 橘色的圈、圈上一根根火舌
			var r := b.r * (0.3 + 0.7 * grow)
			fade = (1.0 - t * t) * 0.45  # 半透明: 火圈就畫在英雄和巨獸身上, 太實會把他們整個蓋住 (Mac 實機檢查問題 7)
			dot(g, at, r, Color(1.0, 0.5, 0.1, 0.05 * (1.0 - t)))
			ring(g, at, r, Color(Color("ff4a1a") if b.big else FIRE, fade), 7.0 if b.big else 5.0)
			ring(g, at, r - 4.0, Color(EMBER, fade), 2.0)
			if b.big:  # 煉獄環: 裡面再一圈慢一拍的火
				ring(g, at, r * 0.62, Color(FIRE, 0.6 * fade), 4.0)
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
			dot(g, at, r, Color(0.8, 0.95, 1.0, 0.14 * fade))
			ring(g, at, r, Color(ICE, 0.7 * fade), 3.0)
			if b.big:
				arc(g, at, r * 0.7, b.seed, b.seed + TAU, Color(1, 1, 1, 0.8 * fade), 2.0)
				ring(g, at, r, Color(ICE, 0.6 * fade), 2.0)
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
			slash(g, at, b.r, start, edge_a, 2.6 if b.big else 1.7, 0.2 if b.big else 0.3, minf(1.0, fade * 1.6))
			if b.big:
				ring(g, at, b.r, Color(BLOOD, 0.5 * fade), 2.0)
				dot(g, at, b.r, Color(0.6, 0.05, 0.12, 0.08 * fade))
		"隕石", "砲塔", "自爆蟲":  # 爆炸: 先白一下, 火球, 往外的圈, 地上留一塊焦黑
			var hot: Color = Units.DANGER if b.tag == "自爆蟲" else (Color("9fd0ff") if b.tag == "隕石" and b.big else FIRE)
			var r := b.r * (0.35 + 0.65 * grow)
			if t > 0.25 and not g is Control:
				dot(g, at, b.r * 0.7, Color(0.1, 0.07, 0.07, 0.24 * fade))
			if b.tag == "砲塔" and b.big:  # 震地砲: 地面裂開、多一圈土色的震波
				ring(g, at, r * 1.15, Color(0.55, 0.4, 0.25, 0.8 * fade), 4.0)
				for i in 7:
					var a := b.seed + TAU * i / 7.0
					jag(at + Vector2.from_angle(a) * b.r * 0.15, at + Vector2.from_angle(a) * b.r * (0.5 + 0.5 * grow), b.seed + i, 6.0)
					strokes(g, Color(0.2, 0.13, 0.08, 0.8 * fade), 3.0)
			if t < 0.35:
				dot(g, at, b.r * (0.5 + t), Color(1.0, 0.97, 0.8, 0.5 * (1.0 - t / 0.35)))
			dot(g, at, r * 0.75, Color(hot, 0.35 * fade * fade))
			dot(g, at, r * 0.45, Color(EMBER, 0.45 * fade * fade))
			ring(g, at, r, Color(hot, 0.7 * fade), 5.0)
			if b.tag == "隕石":
				for i in 8:
					var a := b.seed + TAU * i / 8.0
					spike(g, at + Vector2.from_angle(a) * r * 0.9, a, (18.0 if b.big else 12.0) * fade, 5.0, Color(hot, fade))
		"落雷":  # 雷暴落點爆開: 紫白的電圈
			var r := b.r * (0.4 + 0.6 * grow)
			dot(g, at, r, Color(0.8, 0.7, 1.0, 0.16 * fade))
			ring(g, at, r, Color(1, 1, 1, fade), 3.0)
			for i in 6:  # 往外竄的小電
				var a := b.seed + TAU * i / 6.0
				jag(at + Vector2.from_angle(a) * r * 0.45, at + Vector2.from_angle(a) * r * 1.1, b.seed + i, 7.0)
				strokes(g, Color(Color("b98cff"), fade), 3.0)
		"震地錘":  # 錘子敲地: 貼地壓扁的土色震波, 中間一圈亮白; 地裂多兩圈和往外裂開的地縫
			art(g, "hammer", b.big, at + Vector2(0, 10), Vector2(b.r * 1.6, b.r * (0.9 if b.big else 1.05)), 0.0, Color(1, 1, 1, minf(1.0, fade * 1.5)))  # V2 地上裂開的那塊
			var low := at + Vector2(0, 10)
			var r := b.r * (0.25 + 0.75 * grow)
			dot(g, low, r, Color(0.45, 0.33, 0.2, 0.22 * fade), 0.5)
			ring(g, low, r, Color(Color("d8c49a"), 0.85 * fade), 6.0, 0.5)
			if t < 0.3:
				dot(g, low, b.r * 0.35, Color(1.0, 0.96, 0.85, 0.5 * (1.0 - t / 0.3)), 0.5)
			if b.big:
				for i in 2:
					var lag := clampf(t * 1.3 - 0.15 * (i + 1), 0.0, 1.0)
					ring(g, low, b.r * (0.2 + 0.9 * ease_out(lag)), Color(Color("b08a5a"), 0.7 * (1.0 - lag)), 4.0, 0.5)
				for i in 6:
					var a := b.seed + TAU * i / 6.0
					var tip := Vector2.from_angle(a) * Vector2(1, 0.5) * b.r * (0.4 + 0.6 * grow)
					jag(low, low + tip, b.seed + i, 7.0)
					strokes(g, Color(0.22, 0.14, 0.08, 0.85 * fade), 3.0)
					strokes(g, Color(1.0, 0.6, 0.25, 0.5 * fade), 1.0)
		"猛獁":  # 吼聲: 三圈從猛獁嘴邊推出去, 推到底就是清怪的範圍。只有線、不鋪滿顏色, 不會整片閃一下
			for i in 3:
				var out := ease_out(clampf(t * 1.5 - i * 0.2, 0.0, 1.0))
				if out > 0.0:
					ring(g, (at + mouth()).lerp(at, out * out), b.r * out, Color(b.color, 0.9 * (1.0 - out)), 6.0 - i * 2.0)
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
				arc(g, at, rr, a, a + 2.2, Color(Color("dff5ec"), 0.75 * fade), 4.0 - i * 0.6)
				arc(g, at, rr * 0.85, a + 0.6, a + 1.8, Color(Color("8fc9b4"), 0.6 * fade), 3.0)
			if b.big:
				for k in 5:
					var y := -k * 22.0
					var w := r * (0.25 + 0.12 * k)
					var a := spin * 1.3 + k
					arc(g, at + Vector2(sin(now * 6.0 + k) * 4.0, y), w, a, a + 4.0, Color(Color("dff5ec"), 0.55 * fade), 4.0, 0.35)
		"偷":  # 牠頭上亮一圈綠光
			ring(g, at + Vector2(0, -10), b.r * (0.5 + 0.5 * grow), Color(Color("8cff7a"), fade), 3.0)
		"鐵殼":
			ring(g, at + Vector2(0, -8), b.r * (0.4 + 0.6 * grow), Color(1, 1, 1, 0.8 * fade), 2.0)
		"爆囊":  # 地上一灘濺開的酸液, 慢慢褪掉
			dot(g, at + Vector2(0, 8), b.r * (0.4 + 0.6 * grow), Color(Units.DANGER, 0.35 * fade), 0.5)
			ring(g, at + Vector2(0, 8), b.r * (0.5 + 0.7 * grow), Color(Units.DANGER, 0.8 * fade), 3.0, 0.5)
		"冰碎":  # 只有冰屑 (boom), 不畫圈
			pass
		"落點":  # 雷打到地上的那一下
			dot(g, at + Vector2(0, 6), b.r * (0.5 + 0.5 * grow), Color(b.color, 0.6 * fade), 0.45)
			ring(g, at + Vector2(0, 6), b.r * (0.6 + 0.6 * grow), Color(1, 1, 1, fade), 2.0, 0.45)
		"聖光":  # 巨獸身上往外的金光: 一圈圈光暈加放射的光芒
			var r := b.r * (0.3 + 0.7 * grow)
			dot(g, at, r, Color(1.0, 0.95, 0.6, 0.08 * fade))
			for i in (18 if b.big else 10):  # 圈上一道道往上的光, 一前一後亮起來
				var u := clampf(t * 1.5 - 0.5 * rnd(i * 3.7 + b.seed), 0.0, 1.0)
				var glow_ := sin(u * PI)
				beam(g, at + Vector2.from_angle(b.seed + TAU * i / (18.0 if b.big else 10.0)) * b.r * (0.62 + 0.36 * rnd(i * 1.3 + b.seed)), 12.0, (70.0 + 60.0 * rnd(i * 2.9)) * (0.4 + 0.6 * u), Color(1.0, 0.92, 0.55, 0.42 * glow_), Color(1, 1, 1, 0.6 * glow_))
			ring(g, at, r, Color(Color("fff3a0"), 0.7 * fade), 3.0)
			if b.big:  # 天使庇護: 多一圈白光
				ring(g, at, r * 0.75, Color(1, 1, 1, 0.8 * fade), 3.0)
				ring(g, at, r * 1.06, Color(GOLD, 0.5 * fade), 2.0)
			var n := 12 if b.big else 8
			for i in n:
				var a := b.seed + TAU * i / n
				var dir := Vector2.from_angle(a)
				spike(g, at + dir * r * 0.35, a, r * (0.6 if i % 2 == 0 else 0.4), 5.0 if b.big else 4.0, Color(1.0, 0.95, 0.65, 0.22 * fade))
		"修補塔":  # 塔上一圈綠光
			ring(g, at + Vector2(0, -14), b.r * (0.3 + 0.7 * grow), Color(GOLD.lerp(HEAL, 0.6) if b.big else HEAL, fade), 3.0)
			art(g, "v2_shot_heal", false, at + Vector2(0, -24.0 - 16.0 * grow), Vector2.ZERO, 0.0, Color(1, 1, 1, fade))  # 沙子軒 #246 的回血圖往上飄
			dot(g, at + Vector2(0, -14), b.r * 0.5 * fade, Color(HEAL, 0.35 * fade))
		"毒地":  # 毒霧塔打到的地上留一灘毒, 慢慢淡掉
			if not Sprites.on:  # 有圖的時候地上就是池塘
				dot(g, at, 14.0, Color(VENOM, 0.4 * fade))
		"治療者":
			ring(g, at, b.r * (0.4 + 0.6 * grow), Color(b.color, 0.8 * fade), 3.0)
			dot(g, at, b.r * (0.4 + 0.6 * grow), Color(b.color, 0.1 * fade))
		"頭目":  # 頭目倒下: 整片白光加三圈往外的震波
			dot(g, at, b.r * (0.4 + grow), Color(1.0, 0.95, 0.8, 0.5 * fade * fade))
			for i in 3:
				var lag := clampf(t * 1.4 - i * 0.2, 0.0, 1.0)
				ring(g, at, b.r * (0.3 + 1.2 * ease_out(lag)), Color(FIRE.lerp(Color.WHITE, i * 0.3), 1.0 - lag), 9.0 - i * 2.0)
		"升級":  # 一道往上的金光加往外的圈
			var w := 34.0 * fade
			beam(g, at + Vector2(0, 10), w, 180.0, Color(1.0, 0.9, 0.5, 0.45 * fade), Color(1, 1, 1, 0.7 * fade))
			ring(g, at, b.r * grow, Color(GOLD, fade), 5.0)
			ring(g, at, b.r * grow * 0.7, Color(1, 1, 1, 0.7 * fade), 2.0)
		"寶箱":  # 開寶箱: 一道光柱加往外的圈; 顏色和粗細看開到什麼 (進化最亮最粗、3 樣金色、1 樣銅色)
			var w := (46.0 if b.big else 30.0) * fade
			beam(g, at + Vector2(0, 10), w, 230.0, Color(b.color, 0.48 * fade), Color(1, 1, 1, (0.8 if b.big else 0.6) * fade))
			var r := b.r * (0.4 + 0.6 * grow)
			dot(g, at, r, Color(b.color.lightened(0.3), 0.22 * fade))
			ring(g, at, r, Color(b.color, 0.8 * fade), 4)
		"蓋塔":  # 塔腳一圈金光, 塔身亮一下
			ring(g, at + Vector2(0, 8), b.r * grow, Color(GOLD, fade), 4.0, 0.5)
			beam(g, at + Vector2(0, 10), 28.0, 150.0 * fade + 30.0, Color(1.0, 0.92, 0.6, 0.4 * fade), Color(1, 1, 1, 0.3 * fade))
		_:  # 沒說是誰放的 (開寶箱、震波、沙漏…): 一個往外的圈
			var r := b.r * (0.4 + 0.6 * grow)
			dot(g, at, r, Color(b.color.lightened(0.3), 0.22 * fade))
			ring(g, at, r, Color(b.color, 0.8 * fade), 4)


func draw_bits(g: CanvasItem, lit := false, side := 0) -> void:  # lit: 只畫自己會發光的光點
	if bit_alive <= 0:
		return
	for i in MAX_BITS:
		var life := bit_life[i]
		var age_ := bit_age[i]
		if age_ >= life or lit and bit_kind[i] != GLINT:
			continue
		var t := age_ / life
		var p := bit_pos[i]
		if side != 0 and (Depth.zone.has_point(p) and Depth.hidden(p + FEET)) != (side > 0):
			continue
		var c := bit_color[i]
		var size := bit_size[i]
		match bit_kind[i]:
			SHARD:
				var s := size * (1.0 - 0.6 * t)
				px(g, p, s, c)
			SMOKE:
				if Sprites.on and size > 4.5:
					Art.put(g, "puff", i / 4 * 4 + (0 if size > 15.0 else 1 if size > 11.0 else 2 if size > 7.0 else 3), int(t * 10.0), p, Color(c, minf(1.0, c.a * 1.3)))
					continue
				dot(g, p, size * (0.5 + t), Color(c, c.a * (1.0 - t)))
			GLINT:
				var s := size * (1.0 - t) + 1.0
				px(g, p, s, Color(c, minf(1.0, 2.0 - 2.0 * t)))
			PLUS:
				var a := minf(1.0, 2.0 - 2.0 * t)
				var q := p.floor()
				var h := maxf(2.0, roundf(size / 4.0)) * 2.0  # 一臂多長
				for edge_: Array in [[1.0, Color(DARK, a * 0.7)], [0.0, Color(c, a)]]:  # 先畫深色的邊, 再畫裡面
					var e: float = edge_[0]
					g.draw_rect(Rect2(q.x - 1.0 - e, q.y - h - e, 2.0 * (1.0 + e), 2.0 * (h + e)), edge_[1])
					g.draw_rect(Rect2(q.x - h - e, q.y - 1.0 - e, h - 1.0, 2.0 * (1.0 + e)), edge_[1])
					g.draw_rect(Rect2(q.x + 1.0 + e, q.y - 1.0 - e, h - 1.0, 2.0 * (1.0 + e)), edge_[1])
			CROSS:
				var reach := size * (0.5 + 0.5 * t)
				var a := 1.0 - t
				stroke(g, p - Vector2(reach, reach), p + Vector2(reach, reach), Color(c, a), 2.0)
				stroke(g, p - Vector2(reach, -reach), p + Vector2(reach, -reach), Color(c, a), 2.0)
			CLAW:  # 三道斜的爪痕
				var a := minf(1.0, 2.0 - 2.0 * t)
				for k in 3:
					var from := p + Vector2(-8.0 + k * 8.0, -size * 0.6)
					stroke(g, from, from + Vector2(-size * 0.5, size * 1.2) * minf(1.0, t * 4.0), Color(c, a), 3.0)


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
		var size := UI.PIXEL  # 像素字: 字級用一個字的格數 (UI.PIXEL) 的倍數, 數字才清楚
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


# 這一層只留分隔線的哪一側 (見 EDGE_SIDE)
func clip(c: Control, side: float) -> void:
	var mat := c.material as ShaderMaterial
	mat.set_shader_parameter("side", side)
	mat.set_shader_parameter("view_size", c.size)
	mat.set_shader_parameter("normal", host.split.toward())


# 英雄受傷: 畫面四邊往內淡掉的紅
func draw_edge() -> void:
	if hurt_t <= 0.0:
		return
	var a := clampf(hurt_t / 0.35, 0.0, 1.0) * (0.28 if host.settings.calm else 0.55)
	clip(edge, edge_side())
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
