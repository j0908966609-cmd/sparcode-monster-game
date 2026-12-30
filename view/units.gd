extends RefCounted
# 英雄和怪的本體: 走路的彈跳、每種怪自己的小動作、剛出現時從地面冒出來、腳下的影子。只管畫面, 不影響玩法。
# 效能: 最後一晚同屏 300 隻怪, 所以一般的怪每隻每幀只畫影子和身體兩次; 多出來的 (光圈、描邊、閃爍) 只有少數幾種怪才畫。

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Game := preload("res://game.gd")
const Deck := preload("res://logic/deck.gd")
const Sprites := preload("res://view/sprites.gd")
const Draw := preload("res://view/draw.gd")
const Enemies := preload("res://logic/enemies.gd")
const Climb := preload("res://logic/climb.gd")
const Wade := preload("res://view/wade.gd")
const Cast := preload("res://view/cast.gd")

const RISE := 0.45  # 怪從地面冒出來要幾秒
const MIND := &"mind"  # 記在怪身上 (只有畫面用, sim 不讀): 下面的 Mind
const TURN_GAP := 8.0  # 目標要偏到另一邊這麼遠才轉身: 目標剛好在正上、正下方時不會每一幀左右翻來翻去
const SHADOW := Color(0, 0, 0, 0.25)
const GHOST := Color(1.0, 0.35, 0.3, 0.4)
const GHOST_ELITE := Color(1.0, 0.75, 0.3, 0.42)
const GOLD := Color("ffd45e")
const BOSS_RIM := Color(0.62, 0.05, 0.12)
const ICE := Color(0.62, 0.89, 1.0, 0.6)
const FLASH := Color(1, 1, 1, 0.5)
const FLASH_CALM := Color(1.0, 0.85, 0.75, 0.2)  # 設定「減少閃光」: 被打到只蓋淡淡一層
const FLASH_SHOW := 0.05  # sim 的 flash 從 0.1 秒倒數; 只有前半段畫白 (閃一下就好)

# 每種怪走路的樣子: hop 跳多高 (乘上放大倍數), pace 步伐快慢, sway 左右扭多少
const MOVES := {
	"爬行者": {"hop": 1.0, "pace": 1.6, "sway": 1.0},  # 小碎步, 邊走邊抖
	"重甲": {"hop": 1.0, "pace": 0.55, "sway": 0.0},  # 一步一頓
	"衝鋒者": {"hop": 2.0, "pace": 1.0, "sway": 0.0},
	"吐酸者": {"hop": 0.0, "pace": 0.8, "sway": 3.0},  # 蛇: 不跳, 左右扭
	"分裂者": {"hop": 0.5, "pace": 0.7, "sway": 0.0},
	"自爆蟲": {"hop": 1.5, "pace": 1.4, "sway": 0.0},
	"治療者": {"hop": 1.0, "pace": 0.8, "sway": 1.0},
	"飛蝠": {"hop": 0.0, "pace": 1.0, "sway": 0.0},
	"鑽地蟲": {"hop": 0.5, "pace": 1.0, "sway": 2.0},
	"攻城蟲": {"hop": 0.7, "pace": 0.8, "sway": 0.0},
}
const WINDUP := 0.6  # 出手前幾秒開始預告
const WINDUP_KINDS := ["攻城蟲", "深淵母巢", "酸霧女王"]  # 腳下的圈從小長到滿, 長滿就出手
# 怪的攻擊 (酸液、丟的石頭、預告圈、快爆的蟲) 都用這一套: 亮桃紅, 外面一格深色邊, 裡面有亮芯。自己的武器和塔不要用這個顏色
const DANGER := Color("ff2f92")
const DANGER_EDGE := Color("3a0626")
const DANGER_CORE := Color("ffe6f3")
const ROUTE := DANGER  # 會傷人的路線
const ROUTE_RIM := DANGER_EDGE
const ROUTE_FEET := Vector2(0, 16)  # 路線畫在英雄腳底的高度: 腳踩在外面就真的撞不到
const WALK := {"hop": 1.0, "pace": 1.0, "sway": 0.0}  # 表裡沒有的怪

static var now := 0.0
static var hero_n := 0  # 這一幀畫到第幾位英雄
static var hero_last := [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
static var hero_step := [0.0, 0.0, 0.0, 0.0]  # 走了多遠 (換成步伐的相位)
static var hero_walk := [0.0, 0.0, 0.0, 0.0]  # 0 = 站著, 1 = 在走 (中間慢慢過渡)
static var last_frame := 0.0
# 凱昀 12/15: 動作不要卡 -> 走路動畫照「真的走過多遠」換格 (往左、斜著走都往前播; 原本照座標算, 往左走會倒著播、斜走會停住)
static var walked := {}  # key -> [上一幀的位置, 走過的距離]
static var walked_now := {}  # 這一幀畫到的 (下一幀變成 walked; 沒畫到的就丟掉)
static var npc_n := 0  # 這一幀畫到第幾個跟著走的人
# 影子的方向: 白天太陽在左上方, 影子往右下偏一點; 天黑後主要的光是巨獸的燈, 影子改成背對巨獸往外拉長
const SUN := Vector2(0.16, 0.05)  # 白天影子往右下偏多少 (乘上影子的大小)
const LAMP_PUSH := 0.4  # 夜晚影子背對巨獸偏多少 (乘上影子的大小)
const LAMP_REACH := 420.0  # 離巨獸這麼遠以外, 夜晚就沒有明顯的影子方向
static var lamp := Vector2.ZERO  # 巨獸的位置 (夜晚的主要光源)
static var dark := 0.0  # 現在多暗 (view/night.gd 的 dark_now)
static var frame_dt := 0.0
static var ready := false  # 這一幀有沒有怪的素材圖可以畫


# 每幀畫世界之前叫一次
# 影子相對腳底要偏多少。size: 影子的半寬
static func cast(feet: Vector2, size: float) -> Vector2:
	var day := SUN * size * (1.0 - dark)
	var away := feet - lamp
	var d := away.length()
	if d < 1.0 or d > LAMP_REACH:
		return day
	var k := (1.0 - d / LAMP_REACH) * dark
	return day + away / d * size * LAMP_PUSH * k


# 畫面替一隻怪記的事。收成一個物件: 幾百隻怪每隻每幀都要查, 分開記很花時間
class Mind:
	var born := -1.0  # 畫面第一次看到牠的時間
	var left := false  # 現在朝左
	var turned := false  # 朝哪邊決定過了沒
	var at := Vector2.ZERO  # 最後一次畫在哪
	var gone := 0.0  # 走過多遠
	var tick := -9  # 最後一次是第幾幀畫的
	var goal := Vector2.INF  # 往哪裡去
	var turn := 0  # 輪到第幾幀才重想

static var tick := 0


static func mind(e: Object) -> Mind:
	if e.has_meta(MIND):
		return e.get_meta(MIND)
	var m := Mind.new()
	m.turn = e.get_instance_id() & 3
	e.set_meta(MIND, m)
	return m


# 這隻怪走了多遠; 上一幀沒畫到 (在畫面外) 就從 start 重新算, 同一幀再問一次答案一樣
static func gone(m: Mind, p: Vector2, start: float) -> float:
	if m.tick == tick:
		return m.gone
	m.gone = m.gone + minf(p.distance_to(m.at), 40.0) if m.tick == tick - 1 else start  # 被傳送、擊退太遠不算走路
	m.at = p
	m.tick = tick
	return m.gone


static func begin(time: float) -> void:
	tick += 1
	ready = Sprites.on and not Sprites.pick(Sprites.ENEMIES, "爬行者").is_empty()  # 順便確定圖載好了
	frame_dt = clampf(time - last_frame, 0.0, 0.1)
	last_frame = time
	now = time
	hero_n = 0
	npc_n = 0
	walked = walked_now
	walked_now = {}
	warned.clear()


# 這個 key 走了多遠、這一幀有沒有在走: [距離, 有沒有動]。start: 第一次看到時從哪個相位開始 (每隻錯開)
static func walked_by(key: Variant, p: Vector2, start := 0.0) -> Array:
	var last: Array = walked.get(key, walked_now.get(key, [p, start]))
	var moved := minf(p.distance_to(last[0]), 40.0)  # 被傳送、擊退太遠不算走路
	walked_now[key] = [p, last[1] + moved]
	return [last[1] + moved, moved > 0.05]


# 畫一格圖, 腳底中間在 feet。w、h: 畫面上的寬高 (壓扁拉長用); show: 從地面露出多少 (1 = 整隻)
# f: 第幾格動畫 (V2 素材才有; 舊的格子圖只有一格)
static func stamp(g: CanvasItem, img: Dictionary, feet: Vector2, w: float, h: float, flip: bool, color: Color, white := false, show := 1.0, f := 0) -> void:
	var tex: Texture2D = Sprites.whites.get(img.sheet, Sprites.textures[img.sheet]) if white else Sprites.textures[img.sheet]
	var src := Sprites.region(img, f)
	src.size.y *= show
	if Sprites.spots.has(tex):
		src.position += Sprites.spots[tex]
		tex = Sprites.atlas
	var corner := Vector2(roundf(feet.x - w / 2.0), roundf(feet.y - h * show))
	g.draw_texture_rect_region(tex, Rect2(corner, Vector2(-w if flip != img.get("faces_left", false) else w, h * show)), src, color)


# 實心橢圓 (影子、光圈、眼睛): 一格一格的像素橢圓 (凱昀 12/12: 影子要看得出是像素的), 每種大小算一次存起來
static var ovals := {}


static func oval(g: Game, at: Vector2, rx: float, ry: float, color: Color) -> void:
	if ghost:
		return
	if rx < 0.5 or ry < 0.5:
		return
	var r := cells(rx, ry)
	if Sprites.spots.has(r):  # 怪腳下的影子: 在大圖上
		g.draw_texture_rect_region(Sprites.atlas, Rect2((at - Vector2(r) * 2.0).round(), r * 4), Rect2(Sprites.spots[r], r * 2), color)
		return
	var tex: Texture2D = ovals.get(r)
	if tex == null:
		if ovals.size() > 1500:  # 一直變大小的 (爆開的光圈) 會一直多出新的, 太多就清掉重算
			ovals.clear()
		tex = Sprites.crisp(ImageTexture.create_from_image(oval_img(r)))
		ovals[r] = tex
	g.draw_texture_rect(tex, Rect2((at - Vector2(r) * 2.0).round(), r * 4), false, color)


# 橢圓的半徑是幾格 (一格 2×2, 和圖的像素一樣粗)
static func cells(rx: float, ry: float) -> Vector2i:
	return Vector2i(maxi(1, roundi(rx / 2.0)), maxi(1, roundi(ry / 2.0)))


static func oval_img(r: Vector2i) -> Image:
	var img := Image.create(r.x * 2, r.y * 2, false, Image.FORMAT_RGBA8)
	for y in r.y * 2:
		for x in r.x * 2:
			if ((x + 0.5 - r.x) / r.x) ** 2 + ((y + 0.5 - r.y) / r.y) ** 2 <= 1.0:
				img.set_pixel(x, y, Color.WHITE)
	return img


# 每種怪腳下的影子 (sprite 裡 2.5D 那一圈): 大小 -> 圖, 和怪的圖一起放進大圖
static func shadows() -> Dictionary:
	var out := {}
	for kind: String in D.ENEMIES:
		for size: float in [D.ENEMIES[kind].size, D.ENEMIES[kind].size * D.ELITE_SIZE]:
			var r := cells(size * 0.8, size * 0.28)
			out[r] = oval_img(r)
	return out


# 出手前的圈: 一格 2×2 的像素橢圓, 由外往內: 深色邊、亮芯、桃紅、中間淡。r: 橫的和直的各幾格; front: 只畫前半圈 (腳的前面)
static var rings := {}
static var warned: Array = []  # 這一幀畫了哪些預告圈 [位置, 幾格]: 關掉 2.5D 的夜裡在夜色上面再畫一次 (view/fx.gd 的 draw_glow)


static func ring(g: CanvasItem, at: Vector2, r: Vector2i, front := false) -> void:
	if r.x < 2 or r.y < 2:
		return
	var tex: Texture2D = rings.get(r)
	if tex == null:
		var img := Image.create(r.x * 2, r.y * 2, false, Image.FORMAT_RGBA8)
		var inside := func(x: int, y: int, k: int) -> bool: return r.y > k and ((x + 0.5 - r.x) / (r.x - k)) ** 2 + ((y + 0.5 - r.y) / (r.y - k)) ** 2 <= 1.0
		for y in r.y * 2:
			for x in r.x * 2:
				if inside.call(x, y, 0):
					img.set_pixel(x, y, Color(DANGER, 0.5) if inside.call(x, y, 3) else DANGER if inside.call(x, y, 2) else DANGER_CORE if inside.call(x, y, 1) else DANGER_EDGE)
		tex = Sprites.crisp(ImageTexture.create_from_image(img))
		rings[r] = tex
	var cut := Vector2(0, r.y) if front else Vector2.ZERO
	g.draw_texture_rect_region(tex, Rect2((at / 2.0).round() * 2.0 - Vector2(r) * 2.0 + cut * 2.0, (Vector2(r) * 2.0 - cut) * 2.0), Rect2(cut, Vector2(r) * 2.0 - cut))


# 牠快出手了嗎: 0 = 還沒, 1 = 長滿、這一刻出手 (咬車的名額滿了就停在 1 等)。照 logic/enemies.gd move() 什麼時候會倒數
static func windup(sim: Sim, e: Sim.Enemy, goal: Vector2) -> float:
	if not e.awake and not sim.night:
		return 0.0
	if e.kind == "攻城蟲" and (goal != sim.beast or e.pos.distance_to(sim.beast) >= D.SIEGE_RANGE):
		return 0.0  # 還沒走到丟得到的地方: 倒數停著
	return clampf(1.0 - e.cd / WINDUP, 0.0, 1.0)


static func windup_ring(g: Game, feet: Vector2, size: float, k: float) -> void:
	var r := Vector2i((Vector2(size * 1.2, size * 0.5) * k).round())
	ring(g, feet, r)
	if Draw.Stage.live != null:
		g.stage.sheen(feet, r.x * 4.0, Color(1.0, 0.7, 0.72), r.y * 4.0)  # 夜裡圈的範圍照得和白天一樣亮
	else:
		warned.append([feet, r])


# 每種怪畫的時候要查的東西, 第一次遇到時查好存起來 (每隻怪每幀都查好幾張表太花時間)
class Look:
	var size: float  # 碰撞半徑
	var img: Dictionary  # 素材圖 (沒有就是空的)
	var hop: float
	var pace: float
	var sway: float
	var boss: bool
	var chase: bool
	var left: bool  # 圖本來就朝左
	var aims: bool  # 每一幀都要知道牠往哪裡去 (出手前的圈、快爆的亮光)
	var winds: bool
	var fly: bool
	# 有圖以後才知道的 (dress)
	var tex: Texture2D
	var blank := 0  # 圖下面空幾排
	var base: Vector2  # 畫出來多大
	var big: Vector2  # 精英多大
	var shots: Array[Rect2] = []  # 每一格動畫在圖上哪裡
	var beats: float  # 12/15 八格版: 一輪走路走一樣遠、拍翅一樣快, 格數多一倍就換得快一倍
	var paper: Texture2D  # 畫在畫面上用的圖 (大圖)
	var spot := Vector2.ZERO  # 在大圖的哪裡

static var looks := {}


static func look(kind: String) -> Look:
	var l: Look = looks.get(kind)
	if l == null:
		l = Look.new()
		var info: Dictionary = D.ENEMIES[kind]
		var move: Dictionary = MOVES.get(kind, WALK)
		l.size = info.size
		l.img = Sprites.ENEMIES.get(kind, Sprites.nothing)
		l.hop = move.hop
		l.pace = move.pace
		l.sway = move.sway  # 原本誤寫成 l.sway = l.sway, 每種怪的左右扭都變成 0
		l.boss = info.get("boss", false)
		l.chase = info.chase
		l.left = l.img.get("faces_left", false)
		l.winds = kind in WINDUP_KINDS
		l.aims = l.winds or kind == "自爆蟲" or kind == D.LAST_BOSS
		l.fly = kind == "飛蝠"
		looks[kind] = l
	return l


static func dress(l: Look) -> void:
	var img := l.img
	l.tex = Sprites.textures[img.sheet]
	l.blank = Draw.Stage.blank(img)
	l.base = Sprites.dims(img)
	l.big = l.base * D.ELITE_SIZE if img.has("frame") else Vector2.ONE * Sprites.CELL * roundi(img.scale * D.ELITE_SIZE)  # 舊的格子圖照整數倍放大, 才不會有粗細不一的像素
	for i in int(img.get("frames", 1)) if img.has("frame") else 1:
		l.shots.append(Sprites.region(img, i))
	l.beats = img.get("frames", 4) / 4.0
	l.paper = Sprites.atlas if Sprites.spots.has(l.tex) else l.tex
	l.spot = Sprites.spots.get(l.tex, Vector2.ZERO)


# 頭目出招的圖 (Sprites.BOSS_ACTS), 和走路的圖一樣先查好存起來
static func pose(kind: String, act: String) -> Look:
	var name := kind + "/" + act
	var l: Look = looks.get(name)
	if l == null:
		l = Look.new()
		l.img = Sprites.BOSS_ACTS[kind][act]
		l.left = l.img.get("faces_left", false)
		dress(l)
		looks[name] = l
	return l


# later: 這幾隻先不畫 (站在樹後面或前面, 要和樹一起照腳底排前後, view/draw.gd 等一下一隻一隻畫)
static func enemies(g: Game, seen: Rect2, later := {}) -> void:
	corpses(g)
	for e in g.sim.enemies:
		if not later.has(e):
			enemy(g, e, seen)


# 怪的腳底大約在哪一排 (排前後用): 圖的下緣; 沒有圖的照身體大小
static func feet_y(e: Sim.Enemy) -> float:
	var l := look(e.kind)
	var h: float = Sprites.dims(l.img).y if Sprites.on and not l.img.is_empty() else l.size * 2.0
	return e.pos.y + h * (D.ELITE_SIZE if e.elite else 1.0) * 0.5 + (FLY_HIGH if e.kind == "飛蝠" and Draw.Stage.live != null else 0.0)  # 飛蝠在 3D 裡站在哪, 排前後就照哪裡, 光才不會照錯東西


const FLY_HIGH := 28.0  # 2.5D: 飛蝠的影子照再高這麼多算
static var ghost := false  # 2.5D: 怪被猛獁擋住時只畫淡淡的影子 (加上閃光、血條、偷走的養分), 蓋在猛獁上面
static var posts := {}  # 招式展示場的木樁 (logic/showcase.gd): 畫成稻草人, 不畫成怪; 平常是空的


static func post(g: Game, e: Sim.Enemy) -> void:
	var feet := e.pos + Vector2(0, 20)
	oval(g, feet, 13.0, 4.0, Color(0, 0, 0, 0.3))
	var color := Color.WHITE
	if e.slow > 0.0 or e.freeze > 0.1:  # 被寒霜減速、被震地錘定住
		color = Color("9fd8ff")
	if e.flash > FLASH_SHOW and not g.settings.calm:
		color = Color(1.7, 1.7, 1.7)
	var shake := roundf(sin(now * 60.0) * 2.0) if e.flash > 0.0 else 0.0
	if Sprites.on:
		stamp(g, {"sheet": "v2_scarecrow", "frame": Vector2i(32, 48)}, feet + Vector2(shake, 0), 32, 48, false, color)
	else:
		g.draw_rect(Rect2(feet + Vector2(shake - 5, -40), Vector2(10, 40)), Color("8a6240") * color)
		g.draw_rect(Rect2(feet + Vector2(shake - 15, -30), Vector2(30, 6)), Color("8a6240") * color)


static func enemy(g: Game, e: Sim.Enemy, seen: Rect2) -> void:
	if posts.has(e):
		if not ghost:
			post(g, e)
		return
	var m := mind(e)
	if m.born < 0.0:
		m.born = now
	var l := look(e.kind)
	var size := l.size
	if e.elite:
		size *= D.ELITE_SIZE  # 精英大一圈
	if not seen.grow(40.0 if size < 20.0 else size * 1.5 + 12.0).has_point(e.pos):  # 一般大小的怪 (含影子、血條) 超出 40 就整隻在畫面外
		return
	if ready and not l.img.is_empty():
		sprite(g, e, l, size, m)
	else:
		blob(g, e, size, m.born)
	if e.rush == Enemies.DIZZY:
		dizzy(g, e.pos + Vector2(0, -size * 1.5))


# 角獸王要衝的路線: 預告時從腳下往前長, 長滿就衝, 衝完才收掉。寬度就是真的會撞到人的寬度
static func routes(g: Game) -> void:
	for e in g.sim.enemies:
		var far := route_now(e)
		if far > 0.0:
			route(g, e.rush_from + ROUTE_FEET, e.rush_dir, far, look(e.kind).size + Enemies.TOUCH)


# 路線現在長到多遠 (0 = 沒有路線)
static func route_now(e: Sim.Enemy) -> float:
	if e.rush != Enemies.WINDUP and e.rush != Enemies.RUSH:
		return 0.0
	var k := 1.0 - e.rush_t / e.rush_warn if e.rush == Enemies.WINDUP else 1.0
	return (e.rush_len + look(e.kind).size + Enemies.TOUCH) * k


# 夜裡路線上每隔一段一盞紅光的位置
static func route_lights(sim: Sim) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for e in sim.enemies:
		var far := route_now(e)
		var d := 60.0
		while d < far:
			out.append(e.rush_from + ROUTE_FEET + e.rush_dir * d)
			d += 120.0
	return out


# 一條斜的路, 一排一排畫在 2×2 的格子上: 外面一格深色, 往內兩格亮邊, 中間淡淡一層
static func route(g: Game, from: Vector2, dir: Vector2, length: float, half: float) -> void:
	var color := ROUTE.lightened(0.15 * dark)  # 夜裡靠紅光照亮 (view/night.gd), 這裡只調亮一點
	var layers: Array[PackedVector2Array] = []
	for inset: float in [-2.0, 0.0, 4.0]:
		var side := dir.orthogonal() * (half - inset)
		var a := from + dir * inset
		var b := from + dir * maxf(length - inset, inset)
		layers.append(PackedVector2Array([a + side, b + side, b - side, a - side]))
	var box := Rect2(layers[0][0], Vector2.ZERO)
	for p in layers[0]:
		box = box.expand(p)
	var y := floorf(box.position.y / 2.0) * 2.0
	while y < box.end.y:
		var o := across(layers[0], y + 1.0)
		var m := across(layers[1], y + 1.0)
		var i := across(layers[2], y + 1.0)
		if m.y <= m.x:
			m = Vector2(o.y, o.y)
		if i.y <= i.x:
			i = Vector2(m.y, m.y)
		for part: Array in [[o.x, m.x, ROUTE_RIM], [m.x, i.x, color], [i.x, i.y, Color(color, 0.25)], [i.y, m.y, color], [m.y, o.y, ROUTE_RIM]]:
			if part[1] > part[0]:
				g.draw_rect(Rect2(part[0], y, part[1] - part[0], 2.0), part[2])
		y += 2.0


# 這一排在四邊形裡面從哪到哪 (對齊 2 單位的格子); 沒碰到就是空的
static func across(quad: PackedVector2Array, y: float) -> Vector2:
	var x0 := INF
	var x1 := -INF
	for n in 4:
		var a := quad[n]
		var b := quad[(n + 1) % 4]
		if (a.y <= y) != (b.y <= y):
			var x := lerpf(a.x, b.x, (y - a.y) / (b.y - a.y))
			x0 = minf(x0, x)
			x1 = maxf(x1, x)
	return Vector2(roundf(x0 / 2.0), roundf(x1 / 2.0)) * 2.0 if x1 > x0 else Vector2.ZERO


# 撞暈: 頭上三顆小星星慢慢繞
static func dizzy(g: Game, at: Vector2) -> void:
	for i in 3:
		var a := now * 4.0 + TAU * i / 3.0
		var p := ((at + Vector2(cos(a) * 26.0, sin(a) * 8.0)) / 2.0).round() * 2.0
		for r: Rect2 in [Rect2(-6, -2, 12, 4), Rect2(-2, -6, 4, 12)]:
			g.draw_rect(Rect2(p + r.position, r.size).grow(2.0), ROUTE_RIM)
		for r: Rect2 in [Rect2(-6, -2, 12, 4), Rect2(-2, -6, 4, 12)]:
			g.draw_rect(Rect2(p + r.position, r.size), GOLD)


# 鑽地蟲在地下時的土堆; 一邊走一邊抖
static func mound(g: Game, p: Vector2, size: float, alpha: float) -> void:
	var shake := sin(p.x * 0.5 + p.y * 0.4)
	oval(g, p + Vector2(0, size * 0.5), size * 1.15, size * 0.5, Color(0.3, 0.2, 0.12, alpha))
	oval(g, p + Vector2(shake * 2.0, size * 0.3), size * 0.8, size * 0.42 + shake, Color(0.5, 0.36, 0.22, alpha))
	oval(g, p + Vector2(-size * 0.2 - shake, size * 0.15), size * 0.3, size * 0.16, Color(0.64, 0.48, 0.3, alpha))


# 牠現在往哪裡去, 圖就朝哪邊。和 logic/enemies.gd move() 同一套規則 (那邊改了這裡要跟著改):
# 夜晚「會追的種類」英雄夠近才追 (飛蝠看得比較遠), 白天醒著的怪不分種類打比較近的那個; 倒下的人不追; 偷到養分的竊食蟲往反方向逃
static func heading(sim: Sim, e: Sim.Enemy, chaser: bool) -> Vector2:
	if e.climb >= Climb.STAIRS:  # 在樓梯上、車上: 朝車上離牠最近的人
		var foe := Climb.prey(Climb.riders(sim), e.pos + Deck.FEET - sim.beast)
		return sim.beast if foe.is_empty() else sim.beast + foe[1] - Deck.FEET
	var who := sim.chaser(e) if sim.party() > 1 else 0  # 多人: 牠追的是哪一位, 就朝那一位
	var chased: Vector2 = sim.hero if who == 0 else sim.mates[who - 1].hero
	var p := e.pos
	if e.kind == "竊食蟲" and e.loot > 0:
		return p + (p - chased)
	if e.rush > 0:  # 預告、衝、撞暈時一直朝著衝的方向
		return p + e.rush_dir * 100.0
	if (sim.down if who == 0 else sim.mates[who - 1].down) > 0.0 or Deck.out_of_reach(sim, chased, e.kind):
		return sim.beast
	var far := p.distance_to(chased)
	if sim.night:
		return chased if chaser and far < (D.FLYER_CHASE if e.kind == "飛蝠" else D.CHASE_RANGE) else sim.beast
	return chased if far < p.distance_to(sim.beast) else sim.beast


# 怪朝左嗎: 目標在左邊夠遠就朝左、右邊夠遠就朝右, 差不多正上正下時維持原本的方向
static func facing(e: Object, dx: float) -> bool:
	return face(mind(e), dx)


static func face(m: Mind, dx: float) -> bool:
	if not m.turned:
		m.turned = true
		m.left = dx < 0.0
	if m.left and dx > TURN_GAP or not m.left and dx < -TURN_GAP:
		m.left = not m.left
	return m.left


# 頭目現在做哪個動作 (Sprites.BOSS_ACTS 的名字): 衝撞, 或這個階段的招式
static func act_name(e: Sim.Enemy) -> String:
	return "rush" if e.rush > 0 else "skill%d" % e.stage


# 頭目出招畫到第幾格; -1 = 沒在出招 (或沒有圖), 照常走路
static func acting(e: Sim.Enemy, wind: float, up: bool) -> int:
	if Sprites.pick(Sprites.BOSS_ACTS.get(e.kind, {}), act_name(e)).is_empty():
		return -1
	if e.rush == Enemies.WINDUP:
		return 0 if e.rush_t > e.rush_warn * 0.5 else 1
	if e.rush > 0:
		return 2 if e.rush == Enemies.RUSH else 3
	if wind > 0.0:
		return 0 if wind < 0.5 else 1
	var since: float = (D.BROOD_EVERY if e.kind == "深淵母巢" or e.stage == 1 else D.RING_EVERY) - e.cd  # 出手以後過了幾秒
	return 2 if up and since < 0.35 else 3 if up and since < 0.6 else -1


const FALL_STEP := 0.24  # 倒下一格幾秒
const FALL_LIE := 3.5  # 倒好以後躺幾秒再淡掉
static var boss_flip := false
static var fallen: Array = []  # 倒下的頭目: [腳底, 種類, 朝左嗎, 什麼時候]


static func fell(pos: Vector2, kind: String) -> void:
	if not Sprites.pick(Sprites.BOSS_ACTS.get(kind, {}), "fall").is_empty():
		fallen.append([pos + Vector2(0, Sprites.dims(Sprites.ENEMIES[kind]).y * 0.5), kind, boss_flip, now])


static func corpses(g: Game) -> void:
	for i in range(fallen.size() - 1, -1, -1):
		var c: Array = fallen[i]
		var img: Dictionary = Sprites.BOSS_ACTS[c[1]].fall
		var t: float = now - c[3]
		var full: float = img.frames * FALL_STEP
		if t < 0.0 or t > full + FALL_LIE + 1.0:
			fallen.remove_at(i)
			continue
		var f := mini(floori(t / FALL_STEP), img.frames - 1)
		var size := Sprites.dims(img)
		var feet: Vector2 = c[0] + Vector2(0, img.get("drop", 0))
		oval(g, c[0], size.x * 0.4, size.x * 0.12, Color(SHADOW, 0.2))
		stamp(g, img, feet, size.x, size.y, c[2], Color(1, 1, 1, clampf(full + FALL_LIE + 1.0 - t, 0.0, 1.0)), false, 1.0, f)


# 用素材圖畫一隻怪。圖只有一個朝向: 朝目標左右翻面; 動作照走過的距離算, 所以停住或被沙漏定住時就不動
static func sprite(g: Game, e: Sim.Enemy, l: Look, size: float, m: Mind) -> void:
	var born := m.born
	var sim := g.sim
	var p := e.pos
	var kind := e.kind
	var img := l.img
	var boss := l.boss
	if l.tex == null:
		dress(l)
	if l.aims or e.rush > 0 or m.tick != tick - 1 or (tick + m.turn) & 3 == 0:  # 其他的輪流想, 四幀一次
		m.goal = heading(sim, e, l.chase)
	var goal := m.goal
	var wind := windup(sim, e, goal) if l.winds or kind == D.LAST_BOSS and e.stage > 0 else 0.0
	var act := acting(e, wind, e.awake or sim.night) if boss else -1
	var art := pose(kind, act_name(e)) if act >= 0 else l  # 現在畫哪張圖: 頭目出招時換成那個動作的
	img = art.img
	var base := art.big if e.elite else art.base
	var px: float = base.y  # 高
	var pw: float = base.x  # 寬
	var scale := px / Sprites.CELL  # 跳多高、晃多大照圖的大小算
	var flip := face(m, goal.x - p.x)
	if boss:
		boss_flip = flip
	var feet := p + Vector2(0, (l.base.y if boss else px) * 0.5)  # 頭目的腳底照走路圖算: 換成出招的圖時人不會往上跳
	var w := pw
	var h := px
	var show := 1.0
	var still := e.freeze > 0.0 or e.dizzy > 0.0
	var step: float = gone(m, p, born * 97.0) * 0.22 * l.pace
	var lift := absf(sin(step)) * l.hop * scale  # 離地多高
	var shade := size
	if not e.awake and not sim.night and not still:  # 白天在路上等的怪: 站著慢慢呼吸
		h = px * (1.0 + 0.04 * sin(now * 2.5 + born * 9.0))
	match kind:
		"爬行者":  # 最常見的放最前面
			feet.x += sin(step * 2.3) * l.sway
		"鑽地蟲":
			var out := (D.BURROW_OUT - Enemies.dig_gap(sim, p)) / 36.0  # 鑽出地面: 鑽出來的那一刻開始, 再走一小段路慢慢露出全身 (和 sim 看同一個距離)
			if out < 1.0:
				mound(g, p, size, 1.0)
				if out <= 0.0:
					return
				show = out
			feet.x += sin(step) * l.sway
		"飛蝠":
			if not still:
				lift = 10.0 + sin(now * 5.0 + born * 7.0) * 4.0  # 飄在半空, 上下浮
				h = px * (1.0 + 0.1 * sin(now * 20.0 + born * 3.0))  # 拍翅膀
			else:
				lift = 10.0
			shade = size * 0.6
		"吐酸者":
			feet.x += sin(step) * l.sway
			if e.cd > 0.0 and e.cd < 0.3 and not still:  # 快吐了: 鼓起來
				w = pw * 1.15
				h = px * 1.15
		"分裂者":
			if not still:
				var wobble := sin(now * 5.0 + born * 5.0) * 0.08  # 一團軟軟的, 一直在抖
				w = pw * (1.0 + wobble)
				h = px * (1.0 - wobble)
		"衝鋒者":
			if not still and not e.awake and not sim.night:
				feet.x += sin(now * 55.0 + born) * 1.5  # 還沒衝出去: 蓄力發抖 (原本貼著巨獸咬的時候也抖, 一群一起抖很亂)
		"治療者":
			var charge := 1.0 - clampf(e.cd / D.HEAL_EVERY, 0.0, 1.0)  # 快要補血時光圈變亮
			oval(g, feet, size * 2.3, size * 1.1, Color(0.45, 1.0, 0.6, 0.13 + 0.05 * sin(now * 3.0 + born) + 0.22 * charge * charge * charge))
			feet.x += sin(step) * l.sway
		"重甲":
			if e.awake or sim.night:
				h = px * (1.0 - 0.06 * maxf(0.0, cos(step * 2.0)))  # 落地時壓一下
		"竊食蟲":
			feet.x += sin(step * (2.0 if e.loot > 0 else 1.0)) * l.sway
		"爆囊蟲":  # 鼓鼓的囊一脹一縮; 血越少脹得越快, 腳下越紅 (快爆了)
			var hurt := 1.0 - e.hp / e.max_hp
			if not still:
				var pump := sin(now * (3.0 + 9.0 * hurt) + born * 5.0) * (0.05 + 0.07 * hurt)
				w = pw * (1.0 + pump)
				h = px * (1.0 + pump)
			oval(g, feet, size * (1.4 + 0.5 * hurt), size * 0.6, Color(DANGER, 0.12 + 0.28 * hurt))
		"攻城蟲":
			if e.cd > D.SIEGE_EVERY - 0.2 and not still:  # 剛丟出石頭: 往後一縮
				w = pw * 1.12
				h = px * 0.88
			feet.x += ceilf(wind * 2.0) * (2.0 if flip else -2.0)  # 快丟了: 整隻往後退 2 格像素
		_:
			if boss and not still:
				var breath := sin(now * 2.2) * 0.03  # 頭目: 慢慢地呼吸
				w = pw * (1.0 - breath)
				h = px * (1.0 + breath)
				lift *= 0.6
				oval(g, feet, size * 2.1, size * 0.8, Color(0.8, 0.05, 0.1, 0.3 + 0.12 * sin(now * 3.0)))  # 腳下一圈暗紅
	if wind > 0.0:
		windup_ring(g, feet, size, wind)
	if still:
		lift = minf(lift, 10.0) if kind == "飛蝠" else 0.0
	var high := 0.0  # 樓梯、甲板離地多高 (2.5D 的影子)
	if e.climb >= Climb.STAIRS:
		var up := Deck.rise(sim, p + Deck.FEET - sim.beast)
		high = Draw.Stage.Actor.DECK * up
		if e.climb == Climb.FALL:  # 被踢下去: 先彈起來一點再掉下去
			lift = 18.0 * sin(PI * clampf(up * 2.0, 0.0, 1.0))
	var age := now - born
	var tint := Color.WHITE
	var beat := l.beats
	var fly := l.fly
	var f := 0 if still else floori(step * 0.65 * beat)  # 走路動畫: 照走過的距離換格, 停住就停在第一格
	if act >= 0:
		f = act
		lift = 0.0
	if kind == "飛蝠" and not still:
		f = floori((now * 8.0 + born * 5.0) * beat)  # 一直拍翅膀
	if age < RISE and kind != "鑽地蟲":  # 剛出現: 飛蝠從上面淡入, 其他的從地面冒出來, 腳邊揚起一圈土
		var t := age / RISE
		tint.a = minf(1.0, t * 2.0)
		if kind == "飛蝠":
			lift += (1.0 - t) * 30.0
		else:
			show = t * (2.0 - t)
			lift = 0.0
			oval(g, feet, size * (0.8 + t), size * (0.3 + 0.3 * t), Color(0.42, 0.32, 0.2, 0.5 * (1.0 - t)))
	var under := 0.0
	if not ghost and not fly and (Wade.deep(feet) > 0.0 or not Wade.sunk.is_empty()):
		under = Wade.sink(g, e.get_instance_id(), feet, minf(Wade.HERO, px * 0.32), now, frame_dt)
	if under > 0.0:  # 踩在水裡: 只畫水面以上
		lift = 0.0
		show = minf(show, 1.0 - under / h)
	var shot := art.shots[posmod(f, art.shots.size())]
	if ghost:
		pass
	elif Draw.Stage.live != null:  # 2.5D: 真的影子, 腳下只留一小圈淡的
		# 飛蝠: 圖不動 (打得到的位置就在圖上), 只有影子照飛得更高算, 離身體遠一點才看得出在飛
		if not fly and under <= 0.0:
			oval(g, feet + Vector2(0, -px * 0.06), shade * 0.8, shade * 0.28, Color(SHADOW, 0.14))
		var src := shot  # 和 cast_img 一樣, 只是空幾排、哪張圖先記好了
		var cut := art.blank if show >= 1.0 else 0
		var tall := h * show
		if cut > 0:
			tall -= cut * tall / src.size.y
		src.size.y = src.size.y * show - cut
		g.stage.cast(art.tex, src, Rect2(feet.x - w / 2.0, feet.y - lift - h * show, w, tall), flip != art.left, lift + high + (FLY_HIGH if fly else 0.0))
	elif under <= 0.0:
		oval(g, feet + Vector2(0, -px * 0.06) + cast(feet, shade), shade, shade * 0.35, SHADOW)
	feet.y -= lift
	if ghost:
		pass
	elif e.elite:  # 精英: 腳下一圈金光, 沿著外形描金邊
		oval(g, p + Vector2(0, px * 0.44), size * 1.5, size * 0.55, Color(1.0, 0.83, 0.37, 0.25))
		rim(g, img, feet, w, h, flip, GOLD, 4.0, show, f)
	elif boss:  # 頭目: 暗紅的邊
		rim(g, img, feet, w, h, flip, BOSS_RIM, 4.0, show, f)
	if ghost:
		tint = GHOST_ELITE if e.elite else GHOST
		tint.a *= 1.0 + 0.7 * dark  # 夜色會蓋在上面: 濃一點才看得到
	if ghost:
		stamp(g, img, feet, w, h, flip, tint, true, show, f)
	else:  # 和 stamp 一樣, 只是要查的都先記好了
		g.draw_texture_rect_region(art.paper, Rect2(roundf(feet.x - w / 2.0), roundf(feet.y - h * show), -w if flip != art.left else w, h * show), Rect2(shot.position + art.spot, Vector2(shot.size.x, shot.size.y * show)), tint)
	var calm: bool = g.settings.calm
	var flash: float = g.fx.flash_of(e)
	if flash > FLASH_SHOW and not calm:  # 被打到閃白: 蓋一層半透明的白 (原本整隻全白 0.1 秒; 範圍武器一次打一群時, 一片白塊看不出是什麼怪)
		stamp(g, img, feet, w, h, flip, FLASH, true, show, f)
	elif e.slow > 0.0 or e.freeze > 0.0:  # 被寒霜減速、被沙漏定住: 蓋一層半透明的淺藍
		stamp(g, img, feet, w, h, flip, ICE, true, show, f)
	elif kind == "自爆蟲":
		stamp(g, img, feet, w, h, flip, Color(DANGER.lightened(0.25), 0.75 * fuse(sim, p, goal, l.size)), true, show, f)  # 快爆了: 越近越亮, 不閃
	elif calm and flash > 0.0:  # 減少閃光: 排在最後, 才不會和冰、自爆蟲的亮光換來換去
		stamp(g, img, feet, w, h, flip, FLASH_CALM, true, show, f)
	if under > 0.0:
		Wade.line(g, feet, size * 1.6)
	if e.dizzy > 0.0 and not ghost:  # 暈了: 頭上三顆小星星慢慢繞
		for i in 3:
			var turn := now * 5.0 + TAU * i / 3.0
			var at := (feet + Vector2(cos(turn) * 14.0, -h - 4.0 + sin(turn) * 4.0)).snapped(Vector2(2, 2))
			g.draw_rect(Rect2(at - Vector2(2, 0), Vector2(6, 2)), GOLD)
			g.draw_rect(Rect2(at - Vector2(0, 2), Vector2(2, 6)), GOLD)
			if Draw.Stage.live != null and dark > 0.0:  # 夜裡也看得清楚
				g.stage.shine(Rect2(at - Vector2(2, 2), Vector2(6, 6)))
	if kind == "竊食蟲" and e.loot > 0:  # 偷到養分: 背上一顆發亮的養分, 追上去打死就掉回來
		var bag := feet + Vector2(0, -h - 8.0 + sin(now * 10.0) * 2.0)
		g.fx.dot(g, bag, 11.0, Color(0.55, 1.0, 0.6, 0.3))
		g.fx.dot(g, bag, 6.0, Color("5dffa0"))
		g.fx.px(g, bag + Vector2(-2, -2), 4.0, Color.WHITE)
	if e.hp < e.max_hp and e.elite:  # 只有精英有血條 (原本重甲也有: 後期一群重甲, 滿畫面都是血條)
		Draw.bar(g, p + Vector2(0, -px / 2.0 - 12), size * 2, e.hp / e.max_hp, Color("ff6a6a"))


# 自爆蟲多快要爆了: 0 = 還遠, 1 = 到了會爆的距離。打車時量到車身邊緣 (和 logic/enemies.gd move() 同一個距離)
static func fuse(sim: Sim, p: Vector2, goal: Vector2, size: float) -> float:
	var near := p.distance_to(Enemies.bite_aim(sim, p, size) if goal == sim.beast else goal)
	return clampf(inverse_lerp(170.0, size + 30.0, near), 0.0, 1.0)


# 沿著外形描一圈邊: 把剪影往八個方向各移 thick 畫一次, 圖再畫在上面
static func rim(g: CanvasItem, img: Dictionary, feet: Vector2, w: float, h: float, flip: bool, color: Color, thick: float, show: float, f := 0) -> void:
	if not Sprites.whites.has(img.sheet):
		return
	for x in [-thick, 0.0, thick]:
		for y in [-thick, 0.0, thick]:
			if x != 0.0 or y != 0.0:
				stamp(g, img, feet + Vector2(x, y), w, h, flip, color, true, show, f)


# 沒有素材圖時的色塊怪 (對照表裡沒有的怪、或設定把素材圖關掉)
static func blob(g: Game, e: Sim.Enemy, size: float, born: float) -> void:
	var kind := e.kind
	var p := e.pos
	if kind == "鑽地蟲" and Enemies.dig_gap(g.sim, p) > D.BURROW_OUT:
		mound(g, p, size, 1.0)
		return
	var color: Color = Draw.ENEMY_COLORS[kind]
	if e.slow > 0.0 or e.freeze > 0.0:
		color = color.lerp(Color("9fe3ff"), 0.6)  # 被寒霜減速
	if e.flash > FLASH_SHOW:
		color = color.lerp(Color.WHITE, 0.2 if g.settings.calm else 0.6)
	var age := now - born
	color.a = clampf(age / RISE, 0.0, 1.0)  # 剛出現: 淡入
	oval(g, p + Vector2(0, size), size, size * 0.35, Color(0, 0, 0, 0.25 * color.a))
	if kind in WINDUP_KINDS or kind == D.LAST_BOSS and e.stage > 0:
		windup_ring(g, p + Vector2(0, size), size, windup(g.sim, e, heading(g.sim, e, look(kind).chase)))
	if e.freeze <= 0.0:
		p.y -= (10.0 + sin(now * 5.0 + born * 7.0) * 4.0) if kind == "飛蝠" else absf(sin(p.x * 0.2 + p.y * 0.13)) * 3.0
	if kind == D.BOSS or kind == D.LAST_BOSS or kind == D.BOSS_MINION:  # 頭上的角
		for side in [-1.0, 1.0]:
			g.draw_colored_polygon(PackedVector2Array([p + Vector2(side * size * 0.3, -size * 0.7), p + Vector2(side * size * 0.9, -size * 1.5), p + Vector2(side * size * 0.75, -size * 0.45)]), Color("f1e3c4"))
	var heavy := kind == "重甲"
	if heavy:
		g.draw_rect(Rect2(p - Vector2(size, size), Vector2(size, size) * 2), color)
		if e.elite:  # 精英: 金色外框
			g.draw_rect(Rect2(p - Vector2(size, size), Vector2(size, size) * 2), GOLD, false, 4.0)
	else:
		oval(g, p, size, size, color)
		if e.elite:
			g.draw_arc(p, size, 0, TAU, 32, GOLD, 4.0)
	var eye := maxf(2.0, size * 0.18)
	oval(g, p + Vector2(-size * 0.35, -size * 0.2), eye, eye, Color("8ff0ff"))
	oval(g, p + Vector2(size * 0.35, -size * 0.2), eye, eye, Color("8ff0ff"))
	if e.hp < e.max_hp and e.elite:
		Draw.bar(g, e.pos + Vector2(0, -size - 10), size * 2, e.hp / e.max_hp, Color("ff6a6a"))


const JUMP_ARC := 22.0  # 跳下車時往上彈多高
const HERO_RIM := Color("1a1420")  # 英雄外面一格深色的邊: 衣服是棕色的, 站在草叢、泥土路上會看不到自己在哪


static var shown := {}  # 第幾位 -> 這一幀身體怎麼畫的 [圖, 腳的位置, 寬高, 朝左, 露出多少, 第幾格, 顏色]


# 招太多的時候, 把英雄描上自己顏色的邊、在特效上面再畫一次, 隨時看得到自己在哪 (兩位成員試玩 12/28)。much: 多明顯 (0 ～ 1)
static func on_top(g: CanvasItem, party: int, much: float, tint := Color.WHITE) -> void:
	if much <= 0.01:
		return
	for who: int in shown:
		if who >= party:
			continue
		var a: Array = shown[who]
		rim(g, a[0], a[1], a[2].x, a[2].y, a[3], Color(Draw.PLAYER_COLORS[who], much), 2.0, a[4], a[5])
		stamp(g, a[0], a[1], a[2].x, a[2].y, a[3], a[6] * tint, false, a[4], a[5])


# 英雄的身體和影子 (血條和武器由 view/draw.gd 接著畫)。走路時一步一跳、左右晃; 站著時慢慢呼吸; 面向移動的方向; 被打到染紅
static func hero(g: Game) -> void:
	var sim := g.sim
	var who := mini(hero_n, 3)
	hero_n += 1
	shown.erase(who)
	var p := sim.hero
	var moved: float = p.distance_to(hero_last[who])
	hero_last[who] = p
	if moved > 200.0:  # 被傳送 (倒下後回到巨獸身邊、新的一局): 不算走路
		moved = 0.0
	hero_step[who] += moved * 0.052
	hero_walk[who] = move_toward(hero_walk[who], 1.0 if moved > 0.01 else 0.0, frame_dt * 8.0)
	var walk: float = hero_walk[who]
	var fall := 1.0 - sim.air / D.JUMP_TIME  # 跳下車 (D-063 提議中): 0 起跳 ～ 1 落地
	if sim.air > 0.0:
		walk = 1.0
		hero_step[who] = PI * 0.25  # 空中停在跨步那一格
	var hop: float = absf(sin(hero_step[who])) * 4.0 * walk if sim.air <= 0.0 else JUMP_ARC * 4.0 * fall * (1.0 - fall)
	var under := 0.0 if sim.air > 0.0 else Wade.sink(g, who, p + Vector2(0, 16), Wade.HERO, now, frame_dt, true)
	if sim.air > 0.0:  # 影子先畫在要落地的地方
		oval(g, sim.beast + sim.air_to, 6.0 + 6.0 * fall, 2.0 + 2.5 * fall, Color(0, 0, 0, 0.16))
	elif under > 0.0:  # 踩在水裡: 沒有影子, 也不跳
		hop = 0.0
	elif Draw.Stage.live != null:
		oval(g, p + Vector2(0, 16), 12.0 - hop * 0.6, 4.5 - hop * 0.2, Color(0, 0, 0, 0.16))
	else:
		oval(g, p + Vector2(0, 16) + cast(p + Vector2(0, 16), 15.0), 15.0 - hop * 0.6, 5.5 - hop * 0.2, Color(0, 0, 0, 0.3))
	if sim.party() > 1 and not Draw.Camp.seated():
		feet_mark(g, p + Vector2(0, 16), who)
	var hurt := sim.hero_hit > 0.15
	var calm: bool = g.settings.calm
	if sim.guard > 0.0 and not calm and fmod(now, 0.2) < 0.1:  # 剛復活不會受傷: 一閃一閃
		return
	var body := Color("ff5a5a") if hurt else Color.WHITE
	if sim.guard > 0.0 and calm:  # 減少閃光: 固定半透明
		body.a = 0.5
	var img := Sprites.pick(Sprites.HEROES, sim.hero_kind)
	var work := working(sim) if walk < 0.5 else []
	var swing := Sprites.pick(Sprites.HERO_GATHER, sim.hero_kind) if not work.is_empty() else {}
	var act := Cast.now(who) if sim.air <= 0.0 and not Draw.Camp.seated() else []
	var pose := Sprites.pick(Sprites.HERO_CAST[act[0]], sim.hero_kind) if not act.is_empty() else {}
	if not pose.is_empty():
		swing = {}
	if not img.is_empty():
		if not swing.is_empty():
			img = swing
		var size := Sprites.dims(img)
		var breath := sin(now * 2.6 + who) * 0.03 * (1.0 - walk)
		var show := 1.0 - under / size.y
		var steps: int = img.get("frames", 6) - 2  # 走路有幾格: 頭尾是站和倒地 (12/15 八格版 10 格: 走 1-8 格)
		var f := 1 + posmod(floori(hero_step[who] / PI * steps / 2.0), steps) if walk > 0.5 else 0  # 站: 第 0 格
		var lean := 0.0 if img.has("frame") else sin(hero_step[who]) * 0.08 * walk  # 新圖自己有走路動作, 不用再搖
		var left: bool = g.face_left
		if not pose.is_empty():  # 放招: 上半身換成放招的動作, 腳照走
			img = pose
			size = Sprites.dims(img)
			show = 1.0 - under / size.y
			f = act[1] * Cast.LEGS + f
			if walk < 0.5 and Cast.acts[who].aim != 0.0:  # 站著: 面向最近的怪
				left = Cast.acts[who].aim < 0.0
		if not swing.is_empty():  # 站著敲東西: 揮斧頭 (前 6 格) 或十字鎬 (後 6 格); 邊走邊敲照舊走路
			f = posmod(floori(now * 10.0), 6) + (0 if work[1] == "樹" else 6)
			left = work[0].x < p.x
		if Draw.Stage.live != null:
			g.stage.cast_img(img, Rect2(p + Vector2(-size.x / 2.0, 16.0 - hop - size.y * show), size * Vector2(1, show)), left, f, hop + Draw.Stage.Actor.deck(sim), true, false, false, 0.0, show)
		g.draw_set_transform(p + Vector2(0, 16.0 - hop), lean)
		rim(g, img, Vector2.ZERO, size.x * (1.0 - breath), size.y * (1.0 + breath), left, HERO_RIM, 2.0, show, f)
		stamp(g, img, Vector2.ZERO, size.x * (1.0 - breath), size.y * (1.0 + breath), left, body, false, show, f)
		g.draw_set_transform(Vector2.ZERO)
		if not Draw.Camp.seated():
			shown[who] = [img, p + Vector2(0, 16.0 - hop), size, left, show, f, body]
		if not swing.is_empty() and f % 6 >= 2:  # 第 2 格敲到: 碎屑從工具那頭噴出來
			Sprites.put(g, Sprites.pick(Sprites.CHIPS, "樹" if work[1] == "樹" else "石"), p + Vector2(-26.0 if left else 26.0, 4), left, Color.WHITE, false, 0, f % 6 - 2)
		if under > 0.0:
			Wade.line(g, p + Vector2(0, 16), 24.0)
		if dark > LANTERN_DARK:
			lantern(g, p + Vector2(-12.0 if g.face_left else 12.0, 6.0 - hop + under * 0.5), hero_step[who] * walk, (dark - LANTERN_DARK) / (1.0 - LANTERN_DARK))
	else:
		var color: Color = Color("ff5a5a") if hurt else Draw.HERO_COLORS[sim.hero_kind]  # 佔位: 之後換英雄美術
		color.a = body.a
		g.draw_circle(p + Vector2(0, -hop), 15, color)
		g.draw_circle(p + Vector2(-6 if g.face_left else 6, -4 - hop), 4, Color.WHITE)


# 英雄正在敲什麼: [位置, "樹"／"石"／""(晶簇)], 沒有就是空的。範圍和 logic/gather.gd 一樣
static func working(sim: Sim) -> Array:
	for c in sim.crystals:
		if sim.hero.distance_to(c.pos) < 46:
			return [c.pos, c.get("kind", "")]
	for k: Vector2i in sim.woods:
		if sim.hero.distance_to(sim.woods[k]) < 46 and sim.cut.get(k, 1.0) > 0.0:
			return [sim.woods[k], "樹"]
	return []


# 凱昀 12/15: 晚上英雄手上提一盞油燈 (光圈由 view/night.gd 的英雄燈光畫)。走路時跟著步伐輕輕晃
# 有 Codex 畫的油燈圖 (#255, 4 格火焰在晃) 就用圖; 沒有 (素材圖關掉) 用一格 2×2 的像素畫
const LANTERN_DARK := 0.15  # 比這暗就拿出來
const LANTERN_FRAME := Color("3a2418")
const LANTERN_GLOW := Color("ffd27a")
const LANTERN_IMG := {"油燈": {"sheet": "v2_hand_lantern", "frame": Vector2i(16, 16), "frames": 4, "scale": 1}}
static func lantern(g: Game, hand: Vector2, step: float, on: float) -> void:
	var at := (hand + Vector2(roundf(sin(step) * 1.0) * 2.0, 0.0)).snapped(Vector2(2, 2))
	var a := clampf(on * 2.0, 0.0, 1.0)
	var img := Sprites.pick(LANTERN_IMG, "油燈")
	if Draw.Stage.live != null:
		g.stage.flame(at + Vector2(0, -1), 26.0, Draw.FLAME)
		g.stage.shine(Rect2(at + Vector2(-2, -5), Vector2(4, 6)))
	if not img.is_empty():
		Sprites.put(g, img, at + Vector2(0, -2), false, Color(1, 1, 1, a), false, 0, floori(now * 6.0))
		return
	g.draw_rect(Rect2(at + Vector2(-2, -10), Vector2(4, 2)), Color(LANTERN_FRAME, a))  # 提把
	g.draw_rect(Rect2(at + Vector2(-4, -8), Vector2(8, 2)), Color(LANTERN_FRAME, a))  # 蓋子
	g.draw_rect(Rect2(at + Vector2(-4, -6), Vector2(8, 8)), Color(LANTERN_FRAME, a))  # 框
	g.draw_rect(Rect2(at + Vector2(-2, -4), Vector2(4, 4)), Color(LANTERN_GLOW, a))  # 火光
	g.draw_rect(Rect2(at + Vector2(-2, -4), Vector2(2, 2)), Color(1, 1, 0.9, a))  # 最亮的芯
	g.draw_rect(Rect2(at + Vector2(-4, 2), Vector2(8, 2)), Color(LANTERN_FRAME, a))  # 底


# 多人時腳下的記號: 1P 圓、2P 菱形、3P 三角、4P 方形, 用自己的顏色。分不清顏色的玩家看形狀也認得出自己
const FEET_SHAPES := [[], [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)], [Vector2(0, -1), Vector2(0.87, 0.5), Vector2(-0.87, 0.5)], [Vector2(-0.75, -0.75), Vector2(0.75, -0.75), Vector2(0.75, 0.75), Vector2(-0.75, 0.75)]]
const FEET_SIZE := Vector2(20, 8)  # 壓扁的: 看起來是畫在地上


static func feet_mark(g: Game, at: Vector2, who: int) -> void:
	var color := Color(Draw.PLAYER_COLORS[who], 0.85)
	var shape: Array = FEET_SHAPES[who]
	if shape.is_empty():
		g.fx.ring(g, at, FEET_SIZE.x, color, 2.0, FEET_SIZE.y / FEET_SIZE.x)
		return
	for i in shape.size():
		g.fx.stroke(g, at + shape[i] * FEET_SIZE, at + shape[(i + 1) % shape.size()] * FEET_SIZE, color, 2.0)
