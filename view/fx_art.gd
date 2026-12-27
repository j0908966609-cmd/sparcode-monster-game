# 用小零件拼出來的特效 (零件: assets/fx/pixelfx/, pixelfx 的畫法烤的; 一點 = 畫面 2, 和角色、地面一樣粗)。
# 每次放招都重新抽: 哪裡火大、哪裡火小、哪幾種長相、早一點還是晚一點冒出來, 所以同一招沒有兩次一樣, 每個方位也不一樣。
# 只有畫面: 半徑和傷害照 logic/, 最外圈一定落在真正打得到的範圍上。素材圖關掉時不用這裡, 照 view/fx.gd 用程式畫。
const Atlas := preload("res://view/fx_atlas.gd")
const Sprites := preload("res://view/sprites.gd")
const TEX := [preload("res://assets/fx/pixelfx/atlas.png"), preload("res://assets/fx/pixelfx/ultimate.png"), preload("res://assets/fx/pixelfx/ground.png"), preload("res://assets/fx/pixelfx/coarse.png")]  # 小零件、最終形態的大招、地上的裂縫、一點 = 2 的 (翅膀、手、水柱、魔法陣、光球)
const Ult := preload("res://view/fx_ult.gd")
const Charge := preload("res://view/fx_charge.gd")

const SPREAD := 0.28  # 火圈推到最外面要幾秒
const GLOW := ["flame", "flame_blue", "lick", "lick_blue", "blast", "blast_blue", "blast_pink", "zap", "zap_gold", "hit", "hit_ice", "beam", "star", "flame_violet", "lick_violet",
	"u_pillar", "u_void", "u_nuke", "u_clap", "u_clap_gold", "u_plasma", "u_wings", "u_blood", "u_moon", "u_flake", "u_geyser", "u_spring", "u_crit", "u_crit_ice", "u_crystal", "u_shard", "ice_lean", "u_skull", "u_hands", "u_cloud", "ice", "crescent", "pop_fire", "pop_violet", "pop_blue", "pop_ice", "pop_venom", "pop_blood", "pop_earth", "pop_wind", "pop_gold", "pop_storm"]  # 夜裡會發光的
# 看得到自己的角色優先 (兩位成員試玩 12/28): 越大、越實的零件越透明; 場上越多招越淡; 蓋在英雄身上的再淡一截
const FADE := {"ice": 0.45, "ice_lean": 0.45, "u_crystal": 0.45, "u_shard": 0.45, "blast_blue": 0.75, "blast": 0.8, "u_pillar": 0.6, "u_void": 0.7, "u_nuke": 0.65, "u_earth": 0.8, "u_wings": 0.6, "u_cloud": 0.5, "wind": 0.7, "wind_big": 0.6,
	"u_plasma": 0.6, "u_geyser": 0.6, "u_spring": 0.7, "u_flake": 0.6, "u_blood": 0.7, "u_moon": 0.6, "u_crit": 0.7, "u_crit_ice": 0.7, "u_skull": 0.75, "u_hands": 0.8, "crescent": 0.7, "puff": 0.7, "beam": 0.65}
const FADE_REST := 0.9
const KEEP := ["blob"]  # 怪吐的酸液要看得清楚, 不變淡
const BODY := Rect2(-22, -44, 44, 64)  # 英雄身體占多大 (相對位置)
const OVER_BODY := 0.3
static var thin := 1.0  # 這一幀多淡 (view/fx.gd 的 zones 每幀算)
static var bodies: Array[Rect2] = []  # 每位英雄的身體在哪
static func fade(id: String) -> float:
	return 1.0 if id in KEEP else FADE.get(id, FADE_REST)


# 場上這麼多圈的時候要多淡: 5 圈以內照常, 越多越淡
static func thin_of(rings: int) -> float:
	return lerpf(1.0, 0.75, clampf((rings - 5) / 15.0, 0.0, 1.0))


const MAX_LOOSE := 90  # 不跟著圈的零件 (打中的火花、煙) 最多幾個
const EARTH := Color("c9ad84")
const FROST := Color("cdefff")
const HOLY := Color("fff0a8")
const GREEN := Color("8cff9a")


class Prop:
	var hid := 0  # 被誰擋住: 0 沒有、1 戰車、2 巨獸 (view/fx_depth.gd 每 0.1 秒算一次)
	var id := ""
	var v := 0  # 第幾種長相
	var at := Vector2.ZERO  # 離中心多遠
	var delay := 0.0
	var flip := false
	var tint := Color.WHITE
	var vel := Vector2.ZERO
	var fall := 0.0  # 往下掉多快
	var run := 0.0  # > 0: 跟著火圈往外跑, 跑到這麼遠就熄
	var loops := 1.0  # 動畫播幾遍
	var hop := 0.0  # > 0: 往上彈的速度, 落地再彈兩下、滾一下停住, 腳下有影子
	# 查好的表 (一幀要畫上千個, 每次都查會頓)
	var info: Array = []
	var spots: Array = []
	var count := 1
	var fps := 1.0
	var glow := false
	var soft := false


static var pics: Array[Texture2D] = []


static func pic(i: int) -> Texture2D:
	if pics.is_empty():
		for tex: Texture2D in TEX:
			pics.append(Sprites.crisp(tex))
	return pics[i]


static func life(id: String) -> float:
	return Atlas.PIECES[id][2] / Atlas.PIECES[id][3]


static func lit(id: String) -> bool:
	return id in GLOW


# 畫一個零件的第 frame 格, 原點放在 at。每一格的圖裁過, 大小不一樣
static var dim := Color.WHITE  # 夜裡再畫一次不會發光的東西 (石頭、冰屑、手): 整張調暗
static var cut := Rect2()  # 夜裡再畫一次時, 被戰車或巨獸擋住的那一塊 (世界座標) 不畫
static func put(g: CanvasItem, id: String, v: int, frame: int, at: Vector2, tint := Color.WHITE, flip := false) -> void:
	if Atlas.PIECES[id][0] != 2:  # 地上的裂縫在腳下, 不用淡
		tint.a *= fade(id) * thin
	stamp(g, Atlas.PIECES[id], Atlas.FRAMES[id], v, frame, at, tint, flip)


static func stamp(g: CanvasItem, a: Array, all: Array, v: int, frame: int, at: Vector2, tint: Color, flip: bool) -> void:
	tint *= dim
	var k: int = (posmod(v, a[1]) * a[2] + clampi(frame, 0, a[2] - 1)) * 6
	var part := Vector2(all[k + 2], all[k + 3])
	var off := Vector2(-all[k + 4] - part.x if flip else all[k + 4], all[k + 5])
	var dot := 2.0  # 一點多大: 和角色、地面同一種格子
	var box := Rect2((at / dot).floor() * dot + off * dot, part * dot)
	if a[0] != 2:
		for r in bodies:
			if box.intersects(r):
				tint.a *= OVER_BODY
				break
	if cut.has_area() and box.intersects(cut):
		for r: Rect2 in outside(box, cut):
			var from := (r.position - box.position) / dot
			if flip:
				from.x = part.x - from.x - r.size.x / dot
			g.draw_texture_rect_region(pic(a[0]), Rect2(r.position, r.size * Vector2(-1 if flip else 1, 1)), Rect2(Vector2(all[k], all[k + 1]) + from, r.size / dot), tint)
		return
	g.draw_texture_rect_region(pic(a[0]), Rect2(box.position, box.size * Vector2(-1 if flip else 1, 1)), Rect2(Vector2(all[k], all[k + 1]), part), tint)


# box 扣掉 hole 剩下的幾塊
static func outside(box: Rect2, hole: Rect2) -> Array[Rect2]:
	var h := box.intersection(hole)
	var got: Array[Rect2] = []
	for r: Rect2 in [Rect2(box.position, Vector2(box.size.x, h.position.y - box.position.y)), Rect2(box.position.x, h.end.y, box.size.x, box.end.y - h.end.y),
			Rect2(box.position.x, h.position.y, h.position.x - box.position.x, h.size.y), Rect2(h.end.x, h.position.y, box.end.x - h.end.x, h.size.y)]:
		if r.has_area():
			got.append(r)
	return got


const PULL := 620.0  # 石塊往下掉多快
static func hop_time(up: float) -> float:  # 彈三下總共幾秒 (每一下的速度是上一下的 0.42)
	return 2.0 * up * (1.0 + 0.42 + 0.42 * 0.42) / PULL


static func hop_at(up: float, a: float) -> float:  # 第 a 秒離地多高
	for i in 3:
		var t := 2.0 * up / PULL
		if a < t:
			return up * a - PULL * a * a / 2.0
		a -= t
		up *= 0.42
	return 0.0


# 一個活了 age 秒的零件
static func play(g: CanvasItem, p: Prop, base: Vector2, age: float, alpha := 1.0, calm := false) -> void:
	var a := age - p.delay
	if a < 0.0:
		return
	alpha *= thin
	var n := p.count
	var f := int(a * p.fps)
	if f >= n * p.loops:
		return
	if p.hop > 0.0:
		var roll := minf(a, hop_time(p.hop))  # 停下來就不再轉
		var foot := base + p.at + p.vel * (roll - 0.25 * roll * roll / hop_time(p.hop))
		var up := hop_at(p.hop, a)
		alpha *= clampf((life(p.id) * p.loops - a) * 4.0, 0.0, 1.0)
		if not g is Control:  # 影子: 越高越淡越小
			var high := clampf(up / 60.0, 0.0, 1.0)
			put(g, "shade", 0, int(high * 4.0), foot + Vector2(0, 2), Color(0, 0, 0, 0.36 * alpha * lerpf(1.0, 0.35, high)))
		stamp(g, p.info, p.spots, p.v, int(roll * p.fps) % n, foot - Vector2(0, up + 2.0), Color(p.tint, p.tint.a * alpha), p.flip)
		return
	var at := base + p.at + p.vel * a + Vector2(0, 0.5 * p.fall * a * a)
	if p.run > 0.0:
		if age > SPREAD:
			return
		at = base + p.at.normalized() * front(p.run, age)
	if calm:
		if p.id.begins_with("blast"):
			f = maxi(f, 3)
		elif p.id == "beam" or p.id.begins_with("u_"):
			alpha *= 0.5
	if p.soft:  # 龍捲風、烏雲、月亮: 慢慢出現 (月亮往上升)、慢慢散掉
		var up := clampf(a * 6.0, 0.0, 1.0)
		alpha *= up * clampf((n * p.loops / p.fps - a) * 4.0, 0.0, 1.0)
		if p.id == "u_blood" or p.id == "u_moon":
			at.y += 26.0 * (1.0 - up) * (1.0 - up)
	stamp(g, p.info, p.spots, p.v, f % n, at, Color(p.tint, p.tint.a * alpha), p.flip)


static func draw(g: CanvasItem, props: Array, base: Vector2, age: float, only_lit: bool, alpha := 1.0, calm := false) -> void:  # calm: 減少閃光, 爆炸不先白一下、光柱淡一點
	for p: Prop in props:
		if (p.glow or not only_lit) and age >= p.delay and (age - p.delay) * p.fps < p.count * p.loops + 1.0:
			play(g, p, base, age, alpha, calm)


static func front(r: float, age: float) -> float:
	return r * (0.22 + 0.78 * (1.0 - pow(1.0 - clampf(age / SPREAD, 0.0, 1.0), 3.0)))


# ---- 組合 ----

static var last_v := {}  # 招牌零件 -> 上次用第幾種
static func prop(id: String, at: Vector2, delay := 0.0, size := -1, tint := Color.WHITE) -> Prop:  # size: 0 最大 ～ 3 最小, -1 隨便
	var p := Prop.new()
	p.id = id
	p.at = at
	p.delay = maxf(0.0, delay)
	p.tint = Color(tint, tint.a * fade(id))
	p.flip = randf() < 0.5
	p.info = Atlas.PIECES[id]
	p.spots = Atlas.FRAMES[id]
	p.count = p.info[2]
	p.fps = p.info[3]
	p.glow = lit(id)
	p.soft = id in ["wind", "wind_big", "u_cloud", "u_blood", "u_moon", "u_plasma"]
	var kinds: int = p.info[1]
	p.v = randi() % kinds if size < 0 or kinds < 4 else size + 4 * (randi() % (kinds / 4))
	if id.begins_with("u_") and kinds > 1:  # 大招的招牌: 不會連兩次同一種
		if p.v == last_v.get(id, -1):
			p.v = (p.v + 1) % kinds
		last_v[id] = p.v
	return p


# 一圈裡哪邊旺、哪邊弱: 兩個隨機的波疊起來 (0 ～ 1)
static func uneven() -> Callable:
	var a := randf() * TAU
	var b := randf() * TAU
	var n := 2 + randi() % 2
	var m := 5 + randi() % 3
	return func(angle: float) -> float: return clampf(0.5 + 0.34 * sin(angle * n + a) + 0.26 * sin(angle * m + b), 0.0, 1.0)


# 照旺的程度挑大小: 旺的地方多半是大的, 弱的地方是小的, 偶爾反過來
static func size_of(heat: float) -> int:
	return clampi(roundi((1.0 - heat) * 3.0 + randf_range(-0.9, 0.9)), 0, 3)


# 沿著一圈擺, 間隔忽密忽疏
static func circle(out: Array, id: String, r: float, gap: float, delay: float, heat: Callable, tint := Color.WHITE, wobble := 5.0) -> void:
	var a := randf() * TAU
	var end := a + TAU
	while a < end:
		var h: float = heat.call(a)
		out.append(prop(id, Vector2.from_angle(a) * (r - randf() * wobble), delay + randf_range(-0.03, 0.07), size_of(h), tint))
		a += gap / r * randf_range(0.55, 1.5) * (1.35 - 0.6 * h)


static func scatter(out: Array, id: String, n: int, r: float, from: float, to: float, size := -1, tint := Color.WHITE) -> void:
	for i in n:
		out.append(prop(id, Vector2.from_angle(randf() * TAU) * r * sqrt(randf()), randf_range(from, to), size, tint))


# 衝擊波: 一堆小零件跟著往外推到打得到的地方就停 (每一招用自己的東西, 不是一圈線)
static func rush(out: Array, id: String, r: float, gap: float, tint := Color.WHITE) -> void:
	var n := maxi(10, roundi(TAU * r / gap))
	for i in n:
		var p := prop(id, Vector2.from_angle(TAU * (i + randf() * 0.9) / n), 0.0, -1, tint)
		p.run = r * randf_range(0.8, 0.97)
		out.append(p)


# 地在燒: 火燒過去的地方留下一叢一叢, 外面密、裡面疏, 邊緣有進有出 (不是一條圓線); 腳邊留空才看得到自己
static func blaze(out: Array, id: String, r: float, heat: Callable, thick: float) -> void:
	for i in roundi(r / 9.0 * thick):  # 一叢: 中間一朵大的, 旁邊幾朵小的
		var a := TAU * (i + randf()) / roundi(r / 9.0 * thick)
		var h: float = heat.call(a)
		var far := r * (randf_range(0.72, 0.97) if randf() < 0.45 + 0.35 * h else randf_range(0.34, 0.8))
		var at := Vector2.from_angle(a) * far
		var n := 2 + roundi(5.0 * h * randf())
		var late := 0.04 + 0.2 * far / r + randf() * 0.08
		for k in n:
			var off := Vector2(randf_range(-1, 1) * 7.0 * sqrt(n), randf_range(-1, 1) * 4.0 * sqrt(n))
			if (at + off).length() > r - 3.0:
				off = -at.normalized() * randf() * 10.0
			var p := prop(id, at + off, late + absf(off.x) * 0.006, clampi((0 if h > 0.5 else 1) + mini(k, 2) + randi() % 2, 0, 3))
			p.loops = randf_range(0.8, 1.4)
			out.append(p)


# 冰從中間往外一路竄: 好幾條, 每條一根接一根, 往外面斜, 越外面越大
static func rays(out: Array, r: float, n: int, big: bool) -> void:
	var a := randf() * TAU
	for i in n:
		a += TAU / n * randf_range(0.7, 1.3)
		var dir := Vector2.from_angle(a)
		var bend := randf_range(-0.35, 0.35)
		var steps := roundi(r / 19.0)
		for k in range(2, steps + 1):
			var u := float(k) / steps
			var side := absf(dir.x) > 0.38
			var tall := big and k == steps
			var id := ("u_shard" if side else "u_crystal") if tall else ("ice_lean" if side else "ice")
			var p := prop(id, dir.rotated(bend * u) * r * minf(u, 0.86 if tall else 0.94), u * 0.2 + randf() * 0.02, -1 if tall else clampi(3 - int(u * 2.6) + randi() % 2, 0, 3))
			p.flip = dir.x < 0.0
			out.append(p)


# 往外噴的 (石塊、塵土)
static func fling(out: Array, id: String, n: int, r: float, speed: float, delay := 0.0, tint := Color.WHITE, fall := 0.0, lift := 0.0) -> void:
	var a := randf() * TAU
	for i in n:
		a += TAU / n * randf_range(0.6, 1.4)
		var p := prop(id, Vector2.from_angle(a) * r * randf_range(0.6, 1.0), delay + randf() * 0.06, -1, tint)
		p.vel = Vector2.from_angle(a) * speed * randf_range(0.5, 1.3) + Vector2(0, -lift * randf_range(0.6, 1.2))
		p.fall = fall
		if id == "stone":  # 石塊: 真的飛起來再落地
			p.vel = Vector2.from_angle(a) * Vector2(1, 0.8) * speed * randf_range(0.3, 0.8)
			p.hop = clampf(lift * randf_range(0.7, 1.5), 60.0, 280.0)
			p.fall = 0.0
			p.loops = (hop_time(p.hop) + randf_range(0.2, 0.5)) / life(id)
		out.append(p)


# 一次爆炸: 中間幾團大的、外面一圈大小不一的, 時間錯開; 塵土和石塊往外噴
static func blow(out: Array, id: String, r: float, heavy: bool) -> void:
	out.append(prop(id, Vector2(randf_range(-0.12, 0.12), randf_range(-0.12, 0.12)) * r, 0.0, 0))
	var n := clampi(roundi(r * r / 420.0), 6, 34)  # 照面積算, 才填得滿炸到的範圍
	for i in n:
		var d := sqrt((i + randf()) / n)  # 0 中間 ～ 1 最外面, 從裡往外炸開
		var size := 0 if d < 0.75 and randf() < 0.65 else 1 if randf() < 0.6 else 2 + randi() % 2
		var reach: float = [22.0, 16.0, 11.0, 7.0][size]  # 這一團多大, 最外面的才不會超出去太多
		out.append(prop(id, Vector2.from_angle(i * 2.4 + randf_range(-0.7, 0.7)) * maxf(0.0, r - reach) * d, d * randf_range(0.02, 0.1), size))
	fling(out, "puff", clampi(roundi(r / 10.0), 4, 11), r * 0.7, r * 0.7, 0.04, Color(EARTH, 0.75))
	fling(out, "stone", 11 if heavy else 7, r * 0.25, r * 2.0, 0.0, Color.WHITE, 520.0, 130.0)
	kick(out, r, 10 if heavy else 6)
	smoulder(out, r, 7 if heavy else 4)


# 被震起來的草葉: 飛起來, 左右飄著落下
static func kick(out: Array, r: float, n: int) -> void:
	for i in n:
		var a := randf() * TAU
		var p := prop("leaf", Vector2.from_angle(a) * r * randf_range(0.4, 0.95), randf() * 0.08)
		p.vel = Vector2.from_angle(a) * randf_range(20, 70) + Vector2(0, randf_range(-110, -60))
		p.fall = randf_range(130, 190)
		p.loops = randf_range(1.5, 2.2)
		out.append(p)


# 燒過的地方慢半拍冒出來的細煙
static func smoulder(out: Array, r: float, n: int) -> void:
	for i in n:
		var p := prop("puff", Vector2.from_angle(randf() * TAU) * r * sqrt(randf()) * 0.85, randf_range(0.35, 0.75), 2 + randi() % 2, Color(0.42, 0.39, 0.42, 0.5))
		p.vel = Vector2(randf_range(-8, 8), randf_range(-34, -16))
		out.append(p)


# 這個圈要用哪些零件。回傳畫多久 (0: 這種圈不用零件)
static func fill(b: Object) -> float:
	var out: Array = []
	var r: float = b.r
	var big: bool = b.big
	var heat := uneven()
	if big and Ult.fill(b, out):
		return finish(b, out)
	match b.tag:
		"火環":
			blaze(out, "flame", r, heat, 1.3)
			for i in 6:  # 每個方向最外面至少一叢, 才看得出打到哪
				out.append(prop("flame", Vector2.from_angle(TAU * (i + randf_range(0.3, 0.7)) / 6.0) * r * randf_range(0.9, 0.97), SPREAD * 0.8, 3))
			for i in roundi(r / 4.0):  # 跟著火圈推出去的火, 大小不一
				var p := prop("flame", Vector2.from_angle(randf() * TAU), 0.0, randi() % 4)
				p.run = r * randf_range(0.86, 0.98)
				out.append(p)
			scatter(out, "lick", 8, r * 0.9, 0.1, 0.6)
			smoulder(out, r, 6)
		"寒霜":
			rays(out, r, 7, false)
			circle(out, "ice", r * 0.97, 34.0, 0.18, heat, Color.WHITE, 14.0)
			scatter(out, "puff", 8, r * 0.95, 0.0, 0.3, -1, Color(FROST, 0.6))
			scatter(out, "star", 14, r, 0.1, 0.8, -1, FROST)
		"血鐮":
			var sweep := TAU / 3.0
			var from: float = b.dir - sweep / 2.0
			for i in 7:
				var u := randf()
				var p := prop("blood", Vector2.from_angle(from + sweep * u) * r * randf_range(0.6, 0.98), 0.02 + u * 0.12, 1 + randi() % 3)
				p.vel = Vector2.from_angle(from + sweep * u) * randf_range(10, 60)
				out.append(p)
			for i in 4:
				out.append(prop("star", Vector2.from_angle(from + sweep * randf()) * r * randf_range(0.8, 1.0), randf() * 0.15, -1, Color("ff8a90")))
		"隕石":
			blow(out, "blast", r, true)
			scatter(out, "flame", 5, r * 0.75, 0.15, 0.4)
		"砲塔":
			blow(out, "blast", r, false)
		"自爆蟲":
			blow(out, "blast_pink", r, false)
			scatter(out, "pink", 5, r * 0.8, 0.05, 0.2)
		"頭目":
			blow(out, "blast", r * 0.8, true)
			for i in 14:  # 旁邊再接連炸開
				out.append(prop("blast", Vector2.from_angle(randf() * TAU) * r * randf_range(0.4, 0.95), 0.15 + i * 0.03 + randf() * 0.05, randi() % 3))
			fling(out, "stone", 12, r * 0.2, r * 1.6, 0.05, Color.WHITE, 480.0, 160.0)
			fling(out, "puff", 14, r * 0.6, r * 0.8, 0.1, Color(EARTH, 0.7))
			scatter(out, "flame", 10, r * 0.8, 0.3, 0.7)
		"落點":
			out.append(prop("zap" if big else "zap_gold", Vector2(0, 6), 0.0, randi() % 2))
			out.append(prop("hit", Vector2(0, 2), 0.0, 0))
			scatter(out, "zap" if big else "zap_gold", 2, b.r * 0.7, 0.03, 0.1, 2 + randi() % 2)
			fling(out, "stone", 3, 4.0, 80.0, 0.0, Color.WHITE, 520.0, 110.0)
			fling(out, "puff", 3, 10.0, 30.0, 0.03, Color(EARTH, 0.6))
		"震地錘":
			var k := 0
			for q: float in [0.5, 0.7, 0.94]:  # 腳邊留空: 看得到人在砸
				circle(out, "rock", r * q, [90.0, 80.0, 42.0][k], 0.05 * k, heat, Color.WHITE, 14.0)
				k += 1
			fling(out, "stone", 9, r * 0.5, r * 1.1, 0.0, Color.WHITE, 520.0, 150.0)
			kick(out, r, 14)
			fling(out, "puff", 9, r * 0.7, r * 0.5, 0.04, Color(EARTH, 0.75))
		"旋風":
			var p := prop("wind", Vector2(0, r * 0.25), 0.0, -1, Color(1, 1, 1, 0.82))
			p.loops = 1.0
			out.append(p)
			fling(out, "puff", 7, r * 0.9, -r * 0.8, 0.0, Color(EARTH, 0.6))
			for i in 10:  # 葉子從四面八方被捲進去
				var leaf := prop("leaf", Vector2.from_angle(randf() * TAU) * r * randf_range(0.5, 1.0), randf() * 0.3)
				leaf.vel = -leaf.at * randf_range(0.8, 1.5) + leaf.at.orthogonal() * randf_range(0.8, 1.6)
				out.append(leaf)
		"聖光":
			for i in 12:  # 高矮粗細不同的光柱, 一道一道亮起來
				out.append(prop("beam", Vector2.from_angle(randf() * TAU) * r * randf_range(0.45, 0.96), randf() * 0.4, -1, Color(HOLY, 0.85)))
			scatter(out, "star", 12, r, 0.05, 0.6, -1, HOLY)
			scatter(out, "plus", 5, r * 0.6, 0.1, 0.4, -1, GREEN)
		"修補塔":
			for i in 5:
				out.append(prop("plus", Vector2(randf_range(-22, 22), randf_range(-30, 4)), randf() * 0.35, -1, GREEN))
			scatter(out, "star", 5, 24.0, 0.0, 0.4, -1, GREEN)
		"治療者":
			scatter(out, "plus", 10, r * 0.9, 0.0, 0.3, -1, Color("5fd08a"))
			scatter(out, "star", 6, r, 0.0, 0.3, -1, Color("5fd08a"))
		"偷":
			scatter(out, "star", 6, b.r * 0.6, 0.0, 0.3, -1, Color("8cff7a"))
		"鐵殼":
			out.append(prop("hit", Vector2(randf_range(-6, 6), randf_range(-16, -4)), 0.0, 1 + randi() % 3))
		"爆囊":
			out.append(prop("pink", Vector2(0, 8), 0.0, 0))
			scatter(out, "pink", 8, r * 0.9, 0.02, 0.18, 1 + randi() % 3)
		"冰碎":
			out.append(prop("hit_ice", Vector2.ZERO, 0.0, 0))
			scatter(out, "ice", 3, 16.0, 0.0, 0.08, 3)
			fling(out, "puff", 3, 8.0, 30.0, 0.0, Color(FROST, 0.7))
		"毒地":
			for i in 12:  # 地上的毒水有毒池自己畫, 這裡只有濺起來的
				var p := prop("bubble", Vector2.ZERO, randf() * 0.05)
				p.vel = Vector2.from_angle(randf() * TAU) * Vector2(1, 0.6) * randf_range(40, 130) + Vector2(0, -randf_range(60, 150))
				p.fall = 420.0
				out.append(p)
			scatter(out, "bubble", 5, 24.0, 0.1, 0.5)
			scatter(out, "vapour", 2, 14.0, 0.1, 0.3)
		"升級":
			out.append(prop("beam", Vector2(0, 12), 0.0, 0, Color(HOLY, 0.75)))
			for i in 9:
				out.append(prop("beam", Vector2.from_angle(randf() * TAU) * Vector2(1, 0.5) * randf_range(16, 44) + Vector2(0, 12), randf() * 0.3, 1 + randi() % 3, Color(HOLY, 0.8)))
			scatter(out, "star", 14, r * 0.8, 0.05, 0.55, -1, HOLY)
		"寶箱":
			out.append(prop("beam", Vector2(0, 12), 0.0, 0, Color(b.color, 0.85)))
			for i in (16 if big else 8):
				out.append(prop("beam", Vector2.from_angle(randf() * TAU) * Vector2(1, 0.6) * randf_range(20, 90 if big else 55) + Vector2(0, 12), randf() * 0.35, -1, Color(b.color.lightened(randf() * 0.5), 0.8)))
			scatter(out, "star", 26 if big else 14, minf(r, 190.0) * 0.8, 0.0, 0.6, -1, b.color.lightened(0.3))
		"蓋塔":
			for i in 7:
				out.append(prop("beam", Vector2.from_angle(randf() * TAU) * Vector2(1, 0.5) * r * randf_range(0.3, 0.8) + Vector2(0, 8), randf() * 0.2, 1 + randi() % 3, Color(HOLY, 0.75)))
			fling(out, "puff", 8, r * 0.6, 40.0, 0.0, Color(EARTH, 0.7))
			scatter(out, "star", 8, r * 0.8, 0.0, 0.4, -1, HOLY)
		"猛獁":
			fling(out, "puff", 26, r * 0.5, r * 0.55, 0.05, Color(EARTH, 0.6))
			fling(out, "stone", 12, r * 0.3, r * 0.5, 0.05, Color.WHITE, 420.0, 140.0)
		"":
			scatter(out, "star", clampi(roundi(r / 14.0), 4, 30), r, 0.0, 0.35, -1, b.color.lightened(0.4))
		_:
			return 0.0
	if b.full:  # 滿級還沒進化: 比平常多一層火花
		scatter(out, "star", clampi(roundi(r / 8.0), 6, 24), r, 0.0, 0.4, 0, Ult.HUE[b.tag][0] if Ult.HUE.has(b.tag) else Color.WHITE)
		fling(out, "stone" if b.tag == "震地錘" else "hit", 8, r * 0.5, r * 0.9, 0.05)
	return finish(b, out)


# 每次放都換一種節奏 (同時、順著轉一圈、從一側掃過去、外面先、裡面先), 再隨機加一種餘波, 所以同一招連放幾次也不一樣
static func vary(b: Object, out: Array) -> void:
	if not Charge.SPELLS.has(b.tag) and not b.tag in ["砲塔", "震地錘"]:
		return
	var beat := randi() % 5
	var from := randf() * TAU
	var turn := -1.0 if randf() < 0.5 else 1.0
	var late := randf_range(0.1, 0.2)
	for p: Prop in out:
		if p.run > 0.0 or p.hop > 0.0 or p.vel != Vector2.ZERO:
			continue
		if p.id.begins_with("u_") and not p.id in ["u_crystal", "u_shard"]:  # 招牌: 站的位置每次差一點
			p.at += Vector2(randf_range(-9, 9), randf_range(-6, 6))
			continue
		if b.tag == "寒霜" and p.id in ["ice", "ice_lean", "u_shard", "u_crystal"]:  # 冰一定從中間往外竄
			continue
		var far := clampf(p.at.length() / maxf(1.0, b.r), 0.0, 1.0)
		match beat:
			1:
				p.delay += late * fposmod((p.at.angle() - from) * turn, TAU) / TAU
			2:
				p.delay += late * (0.5 + 0.5 * far * cos(p.at.angle() - from))
			3:
				p.delay += late * (1.0 - far)
			4:
				p.delay += late * far
	var look: Array = Charge.SPELLS.get(b.tag + "+" if b.big and Charge.SPELLS.has(b.tag + "+") else b.tag, ["", "flame", Color.WHITE])
	var n: int = 14 if b.big else 6
	match randi() % 4:
		0:  # 往外噴的光點, 疏密不一
			for i in n:
				var way := Vector2.from_angle(from + TAU * (i + randf() * 0.8) / n)
				var p := prop(look[1], way * b.r * 0.25, randf() * 0.08, -1, look[2])
				p.vel = way * b.r * randf_range(1.0, 2.0)
				out.append(p)
		1:  # 繞著圈跑的光點
			for i in n:
				var way := Vector2.from_angle(randf() * TAU)
				var p := prop(look[1], way * b.r * randf_range(0.5, 0.9), randf() * 0.25, -1, look[2])
				p.vel = way.orthogonal() * turn * randf_range(70, 170)
				out.append(p)
		2:  # 慢慢往上飄
			for i in n:
				var p := prop(look[1], Vector2.from_angle(randf() * TAU) * b.r * sqrt(randf()) * 0.9, randf_range(0.15, 0.55), -1, look[2])
				p.vel = Vector2(randf_range(-12, 12), randf_range(-70, -30))
				out.append(p)
		3:  # 慢半拍再閃幾下
			for i in (4 if b.big else 2):
				var spot: Vector2 = Vector2.from_angle(randf() * TAU) * b.r * randf_range(0.3, 0.8)
				var after := randf_range(0.3, 0.6)
				out.append(prop("star", spot, after, 0, look[2]))
				for k in 3:
					var p := prop(look[1], spot, after, -1, look[2])
					p.vel = Vector2.from_angle(randf() * TAU) * randf_range(40, 90)
					out.append(p)


const CROWD := 6  # 場上超過這麼多圈: 疊在一起看不清小東西, 只留招牌和一部分小零件, 才不會頓
static func finish(b: Object, out: Array) -> float:
	vary(b, out)
	if b.tag == "砲塔" and b.dir != 0.0 or b.tag == "隕石":  # 飛過來的方向: 石塊和塵土多半往前噴
		var push := Vector2.from_angle(b.dir) if b.tag == "砲塔" else Vector2(0.35, 0.94)
		for p: Prop in out:
			if p.vel != Vector2.ZERO:
				p.vel += push * randf_range(20, 90)
	if not b.big and Ult.JOLT.has(b.tag):  # 小招比大招淡一截, 一眼分得出來
		for p: Prop in out:
			p.tint.a *= 0.75
	if b.busy > CROWD and Ult.JOLT.has(b.tag):
		var keep := 0.5 if b.busy < CROWD * 2 else 0.3
		out = out.filter(func(p: Prop) -> bool: return not p.id in ["puff", "stone"])  # 煙和碎石先不要, 疊起來只會變成一片霧
		out = out.filter(func(p: Prop) -> bool: return out.size() < 9 or p.run > 0.0 or p.at.length() > b.r * 0.72 or randf() < keep or (p.id.begins_with("u_") and not p.id in ["u_crystal", "u_shard"]))
	out.sort_custom(func(x: Prop, y: Prop) -> bool: return x.at.y < y.at.y)  # 下面的蓋住上面的
	b.props = out
	var end := 0.0
	for p: Prop in out:
		end = maxf(end, SPREAD if p.run > 0.0 else p.delay + life(p.id) * p.loops)
	return end


# ---- 一直在動的東西 (每一格現算) ----

static func rnd(x: float) -> float:
	return fposmod(sin(x * 12.9898) * 43758.5453, 1.0)


# 毒池: 泡泡和毒氣輪流從不同的地方冒出來, 每一輪換位置和長相
static func pool(g: CanvasItem, at: Vector2, r: float, now: float, alpha: float) -> void:
	for i in 3 + int(r / 24.0):
		var gas := i % 3 == 0
		var id := "vapour" if gas else "bubble"
		var t := now / life(id) * (0.8 + 0.3 * rnd(i + at.x)) + rnd(i * 3.1 + at.y)
		var key := floorf(t) * 7.7 + i * 1.3 + at.x
		var where := at + Vector2.from_angle(rnd(key) * TAU) * r * 0.85 * sqrt(rnd(key + 0.7))
		put(g, id, int(rnd(key + 1.9) * 8.0), int(fposmod(t, 1.0) * Atlas.PIECES[id][2]), where, Color(1, 1, 1, alpha), rnd(key + 2.3) < 0.5)


# 瘴氣沼: 從毒裡伸出來的手; 瘟疫塔: 冒著綠火的骷髏。每一輪換地方, 毒快沒了就淡掉
static func haunt(depth: Script, at: Vector2, r: float, now: float, alpha: float, id: String, n: int) -> void:
	for i in n:
		var t := now / life(id) + float(i) / n + rnd(at.x + i)
		var key := floorf(t) * 5.3 + i * 2.7 + at.y
		var where := at + Vector2.from_angle(TAU * (i + 0.6 * rnd(key)) / n) * r * (0.55 * rnd(key + 0.4) + 0.12) * (1.0 if n > 1 else 0.3)
		var u := fposmod(t, 1.0)
		depth.put(where, false, [depth.HAND, id, int(rnd(key + 1.1) * 8.0), int(u * Atlas.PIECES[id][2]), where, Color(1, 1, 1, alpha * clampf(minf(u, 1.0 - u) * 8.0, 0.0, 1.0)), rnd(key + 2.1) < 0.5])


# 拖尾: 從 at 往回排, 越後面越舊; 每個的長相和左右偏多少都不同, 而且一直換
static func tail(g: CanvasItem, id: String, at: Vector2, dir: Vector2, long: float, n: int, seed: float, now: float, tint := Color.WHITE, wide := 6.0) -> void:
	var frames: int = Atlas.PIECES[id][2]
	if id.begins_with("lick"):  # 後半段是一顆顆的火星, 放大看像紅球
		frames = 4
	var flick := floorf(now * 18.0)
	for i in range(n - 1, -1, -1):
		var u := (i + rnd(seed + i + flick)) / n
		var off := dir.orthogonal() * (rnd(seed + i * 2.7 + flick) - 0.5) * wide * (0.4 + u)
		put(g, id, int(rnd(seed + i * 5.1 + flick) * 8.0), int(u * frames), at - dir * long * u + off, tint)
