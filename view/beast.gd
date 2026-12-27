extends RefCounted
# 巨獸 (或 D-027 提議中的戰車: 有戰車圖就畫戰車) 和背上的塔。白天走路時身體有起伏; 晚上趴下休息 (腳收起來、眼睛半閉, 被咬的時候會睜開);
# 受傷時殼上出現裂痕 (血量 60% 以下)、再傷就冒煙 (30% 以下, 一處); 空的塔位是一塊石座。只管畫面, 不影響玩法。
# 圖的格子見 assets/beast/make_beast.py, 遊戲裡放大 3 倍。

const D := preload("res://data.gd")
const Alive := preload("res://view/alive.gd")
const Sim := preload("res://sim.gd")
const Game := preload("res://game.gd")
const Sprites := preload("res://view/sprites.gd")
const Draw := preload("res://view/draw.gd")
const Units := preload("res://view/units.gd")
const UI := preload("res://view/ui.gd")
const Towers := preload("res://logic/towers.gd")

const CRACKED := 0.6  # 血量比例低於這個: 殼上有裂痕
const BROKEN := 0.3  # 低於這個: 裂痕更多、冒煙
const LIE_DOWN := 1.2  # 趴下 (或站起來) 要幾秒
const DROP := 12.0  # 趴下時身體往下沉多少
const SMOKE := [Vector2(-150, -40), Vector2(60, -76), Vector2(118, 24)]  # 現在只用中間那一處  # 冒煙的地方 (相對巨獸中心)
const WAGON_SMOKE := [Vector2(-170, 10), Vector2(40, -70), Vector2(170, 20)]  # 戰車冒煙的地方 (Lv5; 小車照比例往車頭縮)
const FRONT := 259.0  # 每一級戰車的車頭 (拉桿) 都在這 (相對巨獸位置, view/sprites.gd 的 WAGON_LV_AT)
const BUILT := &"built"  # 記在塔身上: 畫面第一次看到它的時間 (剛蓋好時從上面落下來)
const LAST_CD := &"last_cd"  # 記在塔身上: 上一幀的冷卻; 冷卻突然變長 = 剛開火
const FIRED := &"fired"  # 記在塔身上: 上次開火的時間
const KICK := 3.0  # 開火時塔往下頓幾像素 (後座力)
const KICK_TIME := 0.14  # 頓下去再彈回來要幾秒

static var rest := 0.0  # 0 = 站著走, 1 = 趴著
static var last_frame := 0.0
static var last_hp := 0.0
static var alarm := 0.0  # 剛被咬: 眼睛睜開幾秒


# D-029 提議中: 戰車前面的馬車和拉車的馬; 車上坐著這局救回來的人 (木頭、石頭堆由 cargo() 畫在馬車後段)
static func cart(g: Game, b: Vector2, now: float, walking: bool) -> void:
	var sim := g.sim
	var tex := Sprites.sheet("cart")
	if tex == null:
		return
	Units.oval(g, b + Vector2(Sprites.HORSE_AT.x - 150.0, 122), 170.0, 30.0, Color(0, 0, 0, 0.22))
	var trot := Vector2(0, -2.0 if walking and sin(now * 9.0) > 0.0 else 0.0)
	Sprites.put(g, Sprites.horse(), b + Sprites.HORSE_AT + trot, true)
	g.draw_texture_rect(tex, Rect2((b + Sprites.CART_AT).round(), tex.get_size() * Sprites.scale_of("cart")), false)
	for i in range(Alive.off(g), mini(sim.riders.size(), Sprites.CART_SEATS.size())):
		var who: String = sim.riders[i]
		var img := Sprites.pick(Sprites.PEOPLE, who if Sprites.PEOPLE.has(who) else "國民")
		var bob := Vector2(0, -1.0 if walking and sin(now * 9.0 + i) > 0.0 else 0.0)
		Sprites.put(g, img, b + Sprites.CART_SEATS[i] + bob, false)


static func draw(g: Game, now: float) -> void:
	var sim := g.sim
	var b := sim.beast
	var dt := clampf(now - last_frame, 0.0, 0.1)
	last_frame = now
	var walking := not sim.night and sim.state == "play"
	rest = move_toward(rest, 0.0 if walking else 1.0, dt / LIE_DOWN)
	if sim.beast_hp < last_hp - 0.001:
		alarm = 1.5
	alarm = maxf(0.0, alarm - dt)
	last_hp = sim.beast_hp
	var lie := rest * rest * (3.0 - 2.0 * rest)  # 趴下的過程: 慢慢開始、慢慢結束
	var stride := sin(now * 3.0) * 8.0 * (1.0 - lie)
	# 身體的高低: 走路時每踏一步沉一下; 趴著時跟著呼吸慢慢起伏
	var body := roundf(lie * DROP + (1.0 - lie) * absf(cos(now * 3.0)) * -3.0 + lie * sin(now * 1.4) * 1.5)
	var look := Sprites.wagon(sim.wagon_lv + 1)  # 戰車工坊 0 級 = 戰車 Lv1
	var wagon: Texture2D = look[0] if not look.is_empty() else null
	var art := Sprites.sheet("beast")
	var hurt := sim.beast_hp / sim.beast_max
	var smoke := SMOKE
	if Draw.Stage.live != null:  # 2.5D: 立體的戰車和猛獁 (view/actor.gd); 猛獁和人、樹排前後, 由 Draw.depth 貼
		var actor: Draw.Stage.Actor = g.stage.actor
		actor.pose(b, sim.wagon_lv, lie, now, dt, Units.dark, hurt, alarm > 0.0)
		actor.paint_wagon(g)
		Draw.FxDepth.shine(g.fx, g, true)
		slots(g, now, Vector2(0, -actor.bob), art)
		parts(g, Vector2(0, -actor.bob))
		if Units.dark > 0.15:  # 天黑: 前面兩根角柱點起火把
			var body2: Rect2 = D.WAGON_BODY[sim.wagon_lv]
			for x: float in [body2.position.x + 2.0, body2.end.x - 10.0]:
				var k := 4 if x > 0.0 else 3
				var fire := Draw.torch(now, k)
				var foot := (b + Vector2(x, 28.0 - actor.bob)).round()
				g.stage.cast_img(fire, Draw.box_of(fire, foot), false, 0, 98.0, false, true)
				Sprites.put(g, fire, foot)
				Draw.embers(g, foot + Vector2(0, -44), now, k)
				g.stage.flame(foot + Vector2(0, -38), 46.0, Draw.FLAME)
		flames(g, now, Vector2(0, -actor.bob))
		smoking(g, now, hurt, WAGON_SMOKE[1])
		health(g, now, hurt)
		return
	if wagon != null:  # D-027 提議中: 戰車取代巨獸; 走路時上下顛一格 (巨龜的起伏、趴下、裂痕都不套用)
		body = 1.0 if walking and sin(now * 9.0) > 0.0 else 0.0
		var long: float = wagon.get_size().x * look[2] / (304.0 * Sprites.WAGON_LV_SCALE)  # 和 Lv5 比有多長: 影子和冒煙的地方跟著縮 (車頭對齊, 往車尾縮)
		smoke = WAGON_SMOKE.map(func(p: Vector2) -> Vector2: return Vector2(FRONT - (FRONT - p.x) * long, p.y))
		Units.oval(g, b + Vector2(FRONT - (FRONT - 24.0) * long, 112), 215.0 * long, 40.0, Color(0, 0, 0, 0.25))
		g.draw_texture_rect(wagon, Rect2((b + look[1] + Vector2(0, body)).round(), wagon.get_size() * look[2]), false)
		stairs(g, b + Vector2(0, body))
		cart(g, b + Vector2(0, body), now, walking)
	else:
		Units.oval(g, b + Vector2(0, 70), 170.0 + 10.0 * lie, 51.0 + 4.0 * lie, Color(0, 0, 0, 0.25 + 0.07 * lie))
	if wagon != null:
		pass
	elif art != null:  # 素材圖: 腳、頭、身體三塊
		for i in 4:
			var x := -116.0 + i * 76.0
			var lift := stride * (1.0 if i % 2 == 0 else -1.0)
			g.draw_texture_rect_region(art, Rect2((b + Vector2(x - 21 + lift, 44 - maxf(0.0, lift))).round(), Vector2(42, 66)), Rect2(144, 40, 14, 22))
		var sleepy := lie > 0.6 and alarm <= 0.0
		var nod := sin(now * 1.5) * 4.0 * (1.0 - lie) + sin(now * 1.4 - 0.6) * 2.0 * lie
		g.draw_texture_rect_region(art, Rect2((b + Vector2(119 - 4.0 * lie, -63 + nod + body + 12.0 * lie)).round(), Vector2(120, 108)), Rect2(144, 80 if sleepy else 0, 40, 36))
		var shell := Rect2(b.round() + Vector2(-240, -126 + body), Vector2(432, 240))
		g.draw_texture_rect_region(art, shell, Rect2(0, 0, 144, 80))
		if hurt < CRACKED:
			g.draw_texture_rect_region(art, shell, Rect2(0, 80, 144, 80))
		if hurt < BROKEN:
			var ember := 0.75 + 0.25 * sin(now * 5.0)  # 縫裡的紅光一明一暗
			g.draw_texture_rect_region(art, shell, Rect2(0, 160, 144, 80), Color(ember, ember, ember))
	else:
		var leg := Color("6b4a2f")
		for i in 4:
			var x := -110.0 + i * 70.0
			var lift := stride * (1.0 if i % 2 == 0 else -1.0)
			g.draw_rect(Rect2(b + Vector2(x - 14 + lift, 30 - maxf(0.0, lift)), Vector2(28, 50)), leg)
		var shell_color := Color("8a6a45").lerp(Color("5a3a30"), clampf((CRACKED - hurt) / CRACKED, 0.0, 1.0) * 0.6)  # 受傷: 殼的顏色變暗變紅
		g.draw_set_transform(b + Vector2(0, body), 0, Vector2(1, 0.62))
		g.draw_circle(Vector2.ZERO, 150, shell_color)
		g.draw_circle(Vector2(0, -10), 128, Color("a2825a"))
		g.draw_set_transform(Vector2.ZERO)
		var head := b + Vector2(175, -10 + body + sin(now * 1.5) * 4.0 * (1.0 - lie))
		g.draw_circle(head, 42, Color("8a6a45"))
		if lie > 0.6 and alarm <= 0.0:
			g.draw_line(head + Vector2(11, -10), head + Vector2(25, -10), Color("ffd45e"), 3.0)  # 眼睛閉起來
		else:
			g.draw_circle(head + Vector2(18, -10), 7, Color("ffd45e"))
		g.draw_rect(Rect2(b + Vector2(-210, -8 + body), Vector2(60, 18)), Color("8a6a45"))
	cargo(g, Vector2(0, body), wagon != null)
	slots(g, now, Vector2(0, body), art)
	if wagon != null:
		parts(g, Vector2(0, body))
	flames(g, now, Vector2(0, body))
	smoking(g, now, hurt, smoke[1] + Vector2(0, body))
	health(g, now, hurt)


const PART_X := [-56.0, 56.0, -96.0, 96.0]  # 裝上的車廂件掛在車身前面, 樓梯的左右兩邊


# D-060 提議中: 這局裝上的車廂件, 一件一塊牌子
static func parts(g: Game, shift: Vector2) -> void:
	for i in mini(g.sim.parts.size(), PART_X.size()):
		var at := (g.sim.beast + Vector2(D.WAGON_STAIRS[g.sim.wagon_lv] + PART_X[i], 58.0) + shift).round()
		UI.icon(g, D.PARTS[g.sim.parts[i]].icon, at - Vector2(17, 17), 34.0, UI.BRONZE)


# 沒開 2.5D 時的樓梯 (D-055 提議中): 從小方塊戰車的圖剪樓梯那一塊貼上來, 位置和 logic/deck.gd 一樣
static func stairs(g: Game, at: Vector2) -> void:
	var name := "wagon%d" % (g.sim.wagon_lv + 1)
	var from: Vector2 = Draw.Stage.Actor.MODELS.get_meta(name).at  # 圖的左上角在哪 (方塊)
	var box := Rect2(D.WAGON_STAIRS[g.sim.wagon_lv] - 21.0, 36.0, 42.0, 134.0)
	var part := Rect2(((box.position - Vector2(0, Draw.Stage.Actor.GROUND)) / 2.0 - from).floor(), box.size / 2.0)
	g.draw_texture_rect_region(Draw.Stage.Actor.TEX[name][0], Rect2((from + part.position) * 2.0 + Vector2(0, Draw.Stage.Actor.GROUND) + at.round(), box.size), part)


# 快撐不住才冒煙, 只冒一處 (原本 60% 以下就冒、30% 以下冒三處; 血量看血條就夠了)
static func smoking(g: Game, now: float, hurt: float, from: Vector2) -> void:
	if hurt >= BROKEN:
		return
	for k in 3:
		var t := fmod(now * 0.45 + k / 3.0, 1.0)  # 一團煙從冒出來到散掉
		var at := g.sim.beast + from + Vector2(sin(now * 1.3 + k * 2.0) * 6.0 - 26.0 * t, -64.0 * t)
		Units.oval(g, at, 7.0 + 13.0 * t, 7.0 + 13.0 * t, Color(0.16, 0.14, 0.15, 0.32 * (1.0 - t) * minf(1.0, t * 6.0)))


# 2.5D: 猛獁背上的東西 (救回來的人、木頭、石頭), 貼完猛獁再畫
const PACK_WOOD := Vector2(328, -84)
const PACK_STONE := Vector2(328, -50)
const PACK_SEATS := [Vector2(376, -120), Vector2(400, -120), Vector2(423, -120), Vector2(372, -76), Vector2(397, -76), Vector2(421, -76)]  # 前後兩排, 都站在平台的欄杆裡面
const PACK_NOTE := Vector2(320, -44)  # 木頭有幾個寫在前面的欄杆上 (寫在木頭堆腳下會被石頭堆蓋住), 石頭的在右邊


static func pack(g: Game, now: float) -> void:
	var sim := g.sim
	var actor: Draw.Stage.Actor = g.stage.actor
	var low := Vector2(0, actor.down)
	var up := Draw.Stage.Actor.SADDLE - actor.down
	var note := sim.beast.round() + PACK_NOTE + low
	pile(g, 0, sim.wood, sim.beast.round() + PACK_WOOD + low, up, note)
	pile(g, 1, sim.stone, sim.beast.round() + PACK_STONE + low, up, note + Vector2(48, 0))
	for i in range(Alive.off(g), mini(sim.riders.size(), PACK_SEATS.size())):
		var who: String = sim.riders[i]
		var nod := Vector2(0, -1.0 if actor.still < 0.15 and sin(now * 9.0 + i) > 0.0 else 0.0)
		var img := Sprites.pick(Sprites.PEOPLE, who if Sprites.PEOPLE.has(who) else "國民")
		var at: Vector2 = sim.beast.round() + PACK_SEATS[i] + low + nod
		g.stage.cast_img(img, Draw.box_of(img, at), false, 0, up)
		for side: Vector2 in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 2)]:  # 深色外框: 人和木地板顏色太像
			Sprites.put(g, img, at + side, false, Color("2a1f24"), true)
		Sprites.put(g, img, at, false)


const LOW := 0.35  # 血量低於這個比例: 血條變紅、一閃一閃 (和 view/hud.gd 的全畫面警告同一個門檻)
const NOTCH := 100.0  # 血條上每多少血一格刻度


# 巨獸頭上的血條和背上存的養分: 看車子就知道還剩多少, 不用去看左上角。
# 血條粗一點、有刻度 (一格 100 血), 血少變紅會閃; 底下一顆綠點加數字是背上存了多少養分 (蓋塔用的)
static func health(g: Game, now: float, hurt: float) -> void:
	var sim := g.sim
	var corner := (sim.beast + Draw.BEAST_BAR_AT).round()
	var size := Draw.BEAST_BAR
	var low := hurt < LOW and sim.state == "play"
	if Draw.Stage.live != null and Units.dark > 0.0:
		g.stage.shine(Rect2(corner - Vector2(3, 3), size + Vector2(6, 6)))
	var blink := 0.5 + 0.5 * sin(now * 9.0)
	g.draw_rect(Rect2(corner - Vector2(3, 3), size + Vector2(6, 6)), Color("14101c"))
	g.draw_rect(Rect2(corner, size), Color("3a2a30"))
	var color := Color("e8433a").lerp(Color("ffd0c0"), blink * 0.6) if low else Color("ffb347")
	g.draw_rect(Rect2(corner, Vector2(size.x * clampf(hurt, 0.0, 1.0), size.y)), color)
	var n := int(sim.beast_max / NOTCH)
	for i in range(1, n + 1 if n <= 30 else 0):  # 血量上限高到刻度擠成一片就不畫
		var x := roundf(size.x * i * NOTCH / sim.beast_max)
		if x < size.x - 1.0:
			g.draw_rect(Rect2(corner + Vector2(x, 0), Vector2(1, size.y)), Color(0.08, 0.06, 0.11, 0.55))
	g.draw_rect(Rect2(corner - Vector2(3, 3), size + Vector2(6, 6)), Color("e8433a") if low and blink > 0.5 else Color("6b5a3a"), false, 1.0)
	var at := corner + Vector2(size.x + 12, size.y / 2.0)
	g.draw_rect(Rect2(at - Vector2(6, 6), Vector2(12, 12)), UI.FOOD.darkened(0.45))
	g.draw_rect(Rect2(at - Vector2(4, 4), Vector2(8, 8)), UI.FOOD)
	UI.outlined(g, at + Vector2(11, 6), str(sim.stored), UI.SMALL, UI.INK)


# 塔位: 空的畫石座, 有人站在旁邊時亮起來、上面的加號跳動; 有塔的畫塔。shift: 跟著巨獸身體的起伏一起動
const CARGO_WOOD := Vector2(-124, 22)  # 木頭堆、石頭堆在車上的位置 (相對巨獸; 甲板左右兩端, 不擋塔位)
const CARGO_STONE := Vector2(126, 22)
const CARGO_WIDE := 2  # 一排幾個
const CARGO_ROWS := 7  # 最多疊幾排 (再多就不往上長了, 數字看左上角)
const CARGO_PER := [3, 2]  # 多少木頭畫一根、多少石頭畫一塊 (一棵樹給 3、一塊石頭給 2: 每敲完一個就多一個)


# 這局採到的木頭、石頭堆在車上, 拿越多疊越高 (只是畫面; 數字在左上角)。巨龜沒有甲板, 堆在背上兩側
static func cargo(g: Game, shift: Vector2, on_wagon: bool) -> void:
	var sim := g.sim
	for k in 2:
		var at: Vector2 = (CARGO_WOOD if k == 0 else CARGO_STONE) * (Vector2.ONE if on_wagon else Vector2(0.62, 1.0) ) + sim.beast + shift
		if on_wagon and Sprites.sheet("cart") != null:  # D-029 提議中: 有馬車就堆在馬車上
			at = (Sprites.CART_WOOD if k == 0 else Sprites.CART_STONE) + sim.beast + shift
		pile(g, k, sim.wood if k == 0 else sim.stone, at)


# 一堆木頭 (k = 0) 或石頭 (k = 1), 旁邊寫有幾個 (note)。up: 2.5D 時堆在離地多高的地方
static func pile(g: Game, k: int, have: int, at: Vector2, up := 0.0, note := at) -> void:
	if have <= 0:
		return
	var sheet := Sprites.sheet("field")
	var left := mini(ceili(float(have) / CARGO_PER[k]), CARGO_WIDE * CARGO_ROWS)
	var row := 0
	while left > 0:
		var n := mini(left, CARGO_WIDE)
		for i in n:
			var spot := (at + Vector2((i - (CARGO_WIDE - 1) / 2.0) * (26.0 if k == 0 else 22.0) + (4.0 if row % 2 == 1 else 0.0), -row * 8.0)).round()
			if sheet != null:
				var cut := Rect2(16, 10, 14, 5) if k == 0 else Rect2(32, 10, 12, 5)
				var box := Rect2(spot - Vector2(cut.size.x, cut.size.y * 2.0), cut.size * 2.0)
				if Draw.Stage.live != null:
					g.stage.cast(sheet, cut, box, false, up + row * 8.0)
				g.draw_texture_rect_region(sheet, box, cut)
			else:
				g.draw_rect(Rect2(spot - Vector2(12, 9), Vector2(24, 8)), Color("bc7c4c") if k == 0 else Color("96a0b2"))
		left -= n
		row += 1
	# 堆旁邊寫有幾個 (堆最高只畫到 CARGO_ROWS 排, 數字才準)
	var icon := Sprites.pick(Sprites.RESOURCE_ICONS, "木頭" if k == 0 else "石頭")
	if not icon.is_empty():  # V2 的木頭、石頭小圖加數字
		Sprites.put(g, icon, (note + Vector2(-14.0, 10.0)).round(), false, Color.WHITE, false, 2)
		UI.outlined(g, (note + Vector2(-2.0, 16.0)).round(), str(have), UI.SMALL, Color("f0c890") if k == 0 else Color("c8d0e0"), HORIZONTAL_ALIGNMENT_LEFT, 60.0)
	else:
		UI.outlined(g, (note + Vector2(-30.0, 16.0)).round(), ("木 %d" if k == 0 else "石 %d") % have, UI.SMALL, Color("f0c890") if k == 0 else Color("c8d0e0"), HORIZONTAL_ALIGNMENT_CENTER, 60.0)


# 塔開火的後座力: 剛開火是 1, KICK_TIME 秒內退回 0。修補塔不是射東西, 不頓
static func kick(t: Object, now: float) -> float:
	var was: float = t.get_meta(LAST_CD, t.cd)
	t.set_meta(LAST_CD, t.cd)
	if t.cd > was + 0.05 and t.kind != "修補塔":
		t.set_meta(FIRED, now)
	return 1.0 - clampf((now - (t.get_meta(FIRED, -100.0) as float)) / KICK_TIME, 0.0, 1.0)


# 2.5D 的塔座: 平放在甲板上的一塊石板, 一格 2 單位 (和別的圖一樣粗), 看得到朝上的面、前緣的厚度和右後方的影子
const SLAB := [
	[Rect2(-14, -12, 34, 2), Color(0.05, 0.03, 0.06, 0.4)], [Rect2(20, -10, 4, 22), Color(0.05, 0.03, 0.06, 0.4)],
	[Rect2(-18, -10, 36, 30), Color("1a120e")], [Rect2(-20, -8, 40, 26), Color("1a120e")],
	[Rect2(-18, -8, 36, 18), Color("96918a")], [Rect2(-16, -6, 32, 14), Color("a39e96")], [Rect2(-18, 10, 36, 2), Color("c0bcb4")],
	[Rect2(-18, 12, 36, 4), Color("77726d")], [Rect2(-18, 16, 36, 2), Color("5a5653")],
	[Rect2(-12, -4, 24, 10), Color("7d7974")], [Rect2(-10, -4, 20, 8), Color("4e4c50")], [Rect2(-10, -4, 20, 2), Color("38353b")],
]


static var halo: Texture2D  # 有人在操的塔底下那圈光


# D-053 提議中: 有人在操的塔, 塔腳一圈淡金色的光 (不閃)。一格 2 單位, 一格一色, 往外慢慢淡掉
static func crew_light(g: Game, at: Vector2) -> void:
	if halo == null:
		var img := Image.create(46, 30, false, Image.FORMAT_RGBA8)
		for y in 30:
			for x in 46:
				var far := Vector2((x - 22.5) / 23.0, (y - 14.5) / 15.0).length()
				img.set_pixel(x, y, Color(1.0, 0.88, 0.55, 0.8 * smoothstep(1.0, 0.4, far)))
		halo = Sprites.crisp(ImageTexture.create_from_image(img))
	g.draw_texture_rect(halo, Rect2(at + Vector2(-46, -24), Vector2(92, 60)), false)


const FLAME := Rect2(0, 0, 16, 18)  # 火把圖 (v2_torch_stand) 上面火焰那一塊
const FLAMES := [Vector2(-18, -26), Vector2(-8, -48), Vector2(2, -32), Vector2(-6, -14)]  # 塔上每一撮火的左上角 (相對塔位)


# D-057 提議中: 著火的塔身上幾撮火。火焰慢慢左右換邊, 不閃、不變亮變暗
static func flames(g: Game, now: float, shift: Vector2) -> void:
	var sheet := Sprites.sheet("v2_torch_stand")
	for t in Towers.burning(g.sim):
		var at := (g.sim.slot_pos(t.slot) + shift).round()
		for k in FLAMES.size():
			var box := Rect2(at + FLAMES[k], FLAME.size)
			if sheet == null:
				g.draw_rect(box.grow(-3.0), Color("ff8a2a"))
				continue
			var flip := int(now * 1.6 + k * 0.5) % 2 == 1
			if Draw.Stage.live != null:  # 2.5D: 火自己會亮, 夜裡不變暗
				g.stage.cast(sheet, FLAME, box, flip, Draw.Stage.Actor.DECK, false, true)
				if k == 1:
					g.stage.flame(box.get_center() + Vector2(0, 14), 50.0, Draw.FLAME)
			if flip:  # 寬度給負的就是左右翻面
				box.size.x = -box.size.x
			g.draw_texture_rect_region(sheet, box, FLAME)


# 著火的字和撲滅進度: 畫在英雄和他的血條之後, 站在塔前面撲滅時才不會被自己擋住
static func fire_marks(g: Game, now: float) -> void:
	for t in Towers.burning(g.sim):
		var at := g.sim.slot_pos(t.slot).round()
		if t.douse > 0.0:
			for k in 4:  # 撲滅中: 幾格灰煙往上飄
				var up := fmod(now * 0.9 + k / 4.0, 1.0)
				var side := 6.0 if up < 0.5 else 4.0
				var spot := at + Vector2(-12.0 + k * 8.0, -30.0 - 34.0 * up)
				g.draw_rect(Rect2((spot / 2.0).round() * 2.0, Vector2(side, side)), Color(0.72, 0.7, 0.68, 1.0 - up))
			Draw.bar(g, at + Vector2(0, -49), 36, t.douse / D.FIRE_OUT, Color("9fe3ff"))
		UI.outlined(g, at + Vector2(-30, -55), "著火", UI.SMALL, Color("ffb060"), HORIZONTAL_ALIGNMENT_CENTER, 60.0)


static func slots(g: Game, now: float, shift: Vector2, art: Texture2D) -> void:
	var sim := g.sim
	var solid := Draw.Stage.live != null
	var crew := Towers.manned(sim)
	for i in sim.slots:
		var at := (sim.slot_pos(i) + shift).round()
		var t: Sim.Tower = sim.tower_at(i)
		if solid:
			for r: Array in SLAB:
				g.draw_rect(Rect2(at + r[0].position, r[0].size), r[1])
		elif art != null:
			g.draw_texture_rect_region(art, Rect2(at + Vector2(-21, -9), Vector2(42, 30)), Rect2(160, 40, 14, 10))
		if t == null:
			var near := sim.slot_near_hero() == i or range(1, sim.party()).any(func(who: int) -> bool: return sim.slot_near(who) == i)
			if art == null:
				g.draw_arc(at, 18, 0, TAU, 20, Color(1, 0.95, 0.7, 0.9 if near else 0.45), 3 if near else 2)
				continue
			g.draw_rect(Rect2(at + Vector2(-10, -2), Vector2(20, 6)) if solid else Rect2(at + Vector2(-9, 0), Vector2(18, 6)), Color(1.0, 0.85, 0.4, 0.75 if near else 0.3))  # 凹槽裡的暖光 (不閃): 這裡可以蓋塔
			if near:  # 有人站在旁邊: 亮一圈, 上面一個跳動的加號
				g.fx.ring(g, at + Vector2(0, 4), 26, Color(1, 0.95, 0.7, 0.6 + 0.3 * sin(now * 6.0)), 4)
				var mark := at + Vector2(0, -20.0 + roundf(sin(now * 6.0) * 3.0))
				Units.oval(g, mark, 11.0, 11.0, Color(0.08, 0.06, 0.11, 0.85))
				g.draw_rect(Rect2(mark + Vector2(-6, -2), Vector2(12, 4)), Color("ffd45e"))
				g.draw_rect(Rect2(mark + Vector2(-2, -6), Vector2(4, 12)), Color("ffd45e"))
			continue
		var built: float = t.get_meta(BUILT, -1.0)
		if built < 0.0:
			built = now
			t.set_meta(BUILT, now)
		if crew.has(i) and t.fire <= 0.0:  # 著火的塔不會打, 不亮「打得更快」的光
			crew_light(g, at)
		var fall := clampf((now - built) / 0.22, 0.0, 1.0)
		var base := at  # 塔腳 (等級的小黃點畫在這, 不跟著落下)
		at.y -= roundf((1.0 - fall) * (1.0 - fall) * 26.0)  # 剛蓋好: 從上面落下來
		at.y += roundf(kick(t, now) * KICK)  # 開火: 往下頓一下再彈回來
		var img := Sprites.pick(Sprites.TOWERS, t.kind)
		if not img.is_empty():  # 素材圖: 一張圖一座塔; 滿級進化換進化的圖、描金邊; 等級的小黃點在塔腳
			if t.lv >= D.TOWER_MAX_LV:
				var evo := Sprites.pick(Sprites.TOWERS_EVO, t.kind)
				if not evo.is_empty():
					img = evo
				Sprites.rim(g, img, at, false, Color("ffd45e"), 2.0)
			if Draw.Stage.live != null:
				g.stage.cast_img(img, Draw.box_of(img, at), false, 0, Draw.Stage.Actor.DECK)
			Sprites.put(g, img, at)
			for l in t.lv:
				g.draw_rect(Rect2(base + Vector2(-15 + l * 11, 12), Vector2(8, 8)), Color("14101c"))
				g.draw_rect(Rect2(base + Vector2(-14 + l * 11, 13), Vector2(6, 6)), Color("ffd45e"))
			continue
		var color: Color = Draw.TOWER_COLORS[t.kind]  # 佔位: 之後換塔的美術
		if t.lv >= D.TOWER_MAX_LV:  # 滿級進化: 更高、頂上加金色
			g.draw_rect(Rect2(at - Vector2(20, 46), Vector2(40, 56)), color.darkened(0.15))
			g.draw_rect(Rect2(at - Vector2(22, 52), Vector2(44, 10)), Color("ffd45e"))
		else:
			g.draw_rect(Rect2(at - Vector2(16, 30), Vector2(32, 40)), color)
		for l in t.lv:
			g.draw_rect(Rect2(at + Vector2(-14 + l * 10, -40), Vector2(7, 7)), Color("ffd45e"))
