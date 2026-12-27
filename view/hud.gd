extends RefCounted
# 戰鬥中畫面上的資訊：左上狀態 (血、經驗、武器、養分)、上方時間和頭目、右下小地圖、下方蓋塔列和提示（選單在 view/menu.gd）

const D := preload("res://data.gd")
const Levelup := preload("res://logic/levelup.gd")
const Resonance := preload("res://logic/resonance.gd")
const Sim := preload("res://sim.gd")
const Game := preload("res://game.gd")
const Draw := preload("res://view/draw.gd")
const UI := preload("res://view/ui.gd")
const Cards := preload("res://view/cards.gd")
const Tips := preload("res://view/tips.gd")
const Works := preload("res://logic/works.gd")
const Towers := preload("res://logic/towers.gd")
const Cinema := preload("res://view/cinema.gd")
const Weapons := preload("res://logic/weapons.gd")

const LOW := 0.35  # 巨獸血量低於這個比例就全畫面警告
const BUILD_KEYS := ["箭塔", "砲塔", "冰霜塔", "雷塔", "毒霧塔", "修補塔"]  # 鍵盤 1～6 (game.gd) 各蓋哪種塔
const NAG := 5.0  # 升級選項出現幾秒還沒選, 小框開始閃



# 每幀整理左下角要講的話 (倒下、隊友的塔位、蓋塔失敗的原因); 塔位的選項改畫成下方的蓋塔列 (build_bar)
static func update(g: Game) -> void:
	var sim := g.sim
	g.hud.visible = g.started
	if not g.started:
		Cinema.reset()  # 一局結束後 HUD 不畫了, Cinema.watch 跑不到: 上一局停在夜裡的話, 下一局開場會跳出「天亮了」的字卡
	g.hint.get_parent().visible = false  # 左下的字改由 overlay 自己畫 (字變短時框才會跟著縮)

	var tips := PackedStringArray()
	if sim.down > 0.0:
		tips.append("倒下了，%d 秒後復活" % ceili(sim.down))
	for who in range(1, sim.party()):  # D-019 提議中: 隊友的提示接在後面
		var m: Dictionary = sim.mates[who - 1]
		if m.down > 0.0:
			tips.append("%dP 倒下了，%d 秒後復活" % [who + 1, ceili(m.down)])
		elif sim.slot_near(who) >= 0:
			var t2: Sim.Tower = sim.tower_at(sim.slot_near(who))
			if t2 == null:
				tips.append("%dP 蓋塔：%s" % [who + 1, " ".join(build_keys(g, who))])  # 照這個人實際用鍵盤還是手把寫, 和下面的蓋塔列一致
			elif t2.lv < D.TOWER_MAX_LV:
				tips.append("%dP 按 %s 升級%s，%d 養分" % [who + 1, build_keys(g, who)[0], t2.kind, sim.upgrade_cost(t2)])
	for who in sim.party():  # D-033 提議中: 站在馬車的木頭石頭堆旁, 寫工事的按鍵和價格
		sim.swap(who)
		var here := Works.near(sim)
		sim.swap(who)
		if here:
			var keys := build_keys(g, who)
			var parts := PackedStringArray()
			for kind in D.WORK_KEYS:
				var cost: Array = D.WORKS[D.WORK_KEYS[kind]].cost
				parts.append("%s %s（木 %d%s）" % [keys[BUILD_KEYS.find(kind)], D.WORK_KEYS[kind], cost[0], "、石 %d" % cost[1] if cost[1] > 0 else ""])
			tips.append("%s工事：%s" % ["%dP " % (who + 1) if sim.party() > 1 else "", "　".join(parts)])
	if Time.get_ticks_msec() < g.note_until:  # 蓋塔失敗的原因, 暫時蓋過其他的
		tips = PackedStringArray([g.note])
	g.hint.text = "\n".join(tips)


# ---- 戰鬥時常駐的資訊 ----

static func overlay(g: Game) -> void:
	var c := g.hud
	var sim := g.sim
	var size := c.size
	var now := Time.get_ticks_msec() / 1000.0
	var boss := sim.boss()
	var low := sim.state == "play" and sim.beast_hp < sim.beast_max * LOW
	Cinema.watch(g, now)
	Cinema.draw(c, now)  # 天黑、天亮、頭目出現的字卡和上下黑邊 (view/cinema.gd), 畫在面板底下

	# 巨獸快倒了: 畫面邊緣紅框閃爍 (輸贏看巨獸, 不能只靠左上角的血條)
	if low:
		var pulse := 0.6 if g.settings.calm else 0.6 + 0.3 * sin(now * 6.7)  # 減少閃光: 固定亮度
		for i in 5:  # 往內漸淡的幾圈, 怪滿場時也看得到
			c.draw_rect(Rect2(Vector2.ONE * (4 + i * 8), size - Vector2.ONE * (8 + i * 16)), Color(1.0, 0.15, 0.15, pulse * (1.0 - i / 5.0)), false, 8.0)

	# 最上面一整條：經驗 (這類遊戲的習慣: 一眼看得到離下次升級多遠)
	c.draw_rect(Rect2(0, 0, size.x, 7), UI.WELL)
	c.draw_rect(Rect2(0, 0, size.x * clampf(float(sim.xp) / maxf(sim.need(), 1.0), 0.0, 1.0), 7), UI.XP)

	status(g, Vector2(10, 14), now, low)
	for who in range(1, sim.party()):  # D-019 提議中: 右上依序是 2P～4P
		sim.swap(who)
		mate(c, sim, Vector2(size.x - 310, 14 + MATE_STEP * (who - 1)), who)
		sim.swap(who)

	marks(g)
	var y := phase(c, sim, now)
	if boss != null:
		y = boss_bar(c, boss, y)
	messages(c, sim, boss, wave(now, 8.0, g.settings.calm), y, low)
	minimap(g)

	var bottom := size.y - 10.0
	for who in sim.party():  # 每個站在塔位上的人各一條蓋塔列 (寫他自己的按鍵), 由下往上疊
		sim.swap(who)
		var slot := sim.slot_near_hero()
		if slot >= 0 and sim.state == "play" and sim.down <= 0.0:
			bottom = build_bar(g, who, slot, bottom)
		sim.swap(who)
	lines(c, g.hint.text, Time.get_ticks_msec() < g.note_until)
	tip(g, bottom)
	offers(g, bottom)


# 左上: 英雄血和等級、巨獸血、武器和被動的小圖、養分。戰鬥中只留要一直看的; 擊殺、木頭石頭在暫停頁和結算
const PANEL := Vector2(264, 224)
const MATE := Vector2(300, 84)  # 右上隊友的小框
const MATE_STEP := 98.0  # 一格隊友佔多高 (木框會往外長 8)
const PixelBox := preload("res://view/pixelbox.gd")
const ORB_EDGE := Color("1d5238")
const SUN := preload("res://assets/ui/icon_sun.png")
const MOON := preload("res://assets/ui/icon_moon.png")
const PIN := preload("res://assets/ui/icon_pin.png")
const BOSS_ART := preload("res://assets/ui/ui_bar_boss.png")


static func wave(now: float, speed: float, calm: bool) -> float:  # 忽明忽暗 0～1; 設定「減少閃光」時固定
	return 0.5 if calm else 0.5 + 0.5 * sin(now * speed)


static func status(g: Game, at: Vector2, now: float, low: bool) -> void:
	var c := g.hud
	var sim := g.sim
	UI.panel(c, Rect2(at, PANEL))
	var x := at.x + 10
	var calm: bool = g.settings.calm
	var blink := wave(now, 9.0, calm)

	# 英雄: 頭像、血 (數字寫在條上)、等級 (經驗看畫面最上面那一整條)
	var hurt := sim.hero_hp < sim.hero_max * 0.3 and sim.down <= 0.0
	UI.icon(c, sim.hero_kind, Vector2(x, at.y + 8), 36, UI.BAD if hurt else UI.BRONZE)
	var hero_bar := Rect2(x + 44, at.y + 12, 138, 28)
	UI.bar(c, hero_bar, sim.hero_hp / maxf(sim.hero_max, 1.0), UI.HP.lerp(UI.BAD, blink) if hurt else UI.HP)
	UI.bar_number(c, hero_bar, str(ceili(maxf(sim.hero_hp, 0.0))), UI.SMALL)
	UI.label(c, Vector2(x + 186, at.y + 33), "Lv%d" % sim.level, UI.TEXT, UI.XP, HORIZONTAL_ALIGNMENT_RIGHT, 58)

	# 巨獸: 輸贏看牠, 血條比英雄的粗、數字比較大; 快倒了整列閃紅
	var by := at.y + 50
	var bitten := now - g.bitten_at < BITTEN_SHOW  # 剛被咬: 整列閃一下紅, 不在畫面裡也知道戰車在掉血
	if low:
		c.draw_rect(Rect2(at.x + 3, by - 4, PANEL.x - 6, 44), Color(1.0, 0.15, 0.15, 0.18 + 0.22 * blink))
	elif bitten:
		c.draw_rect(Rect2(at.x + 3, by - 4, PANEL.x - 6, 44), Color(1.0, 0.15, 0.15, 0.12 if calm else 0.22 * (1.0 - (now - g.bitten_at) / BITTEN_SHOW)))
	UI.icon(c, "巨獸", Vector2(x, by), 36, UI.BAD if low else UI.BRONZE)
	var beast_bar := Rect2(x + 44, by + 1, 200, 34)
	UI.bar(c, beast_bar, sim.beast_hp / maxf(sim.beast_max, 1.0), UI.BAD.lerp(Color.WHITE, 0.5 * blink) if low else UI.BEAST)
	if not sim.roared:  # D-054 提議中: 血條上緣的小缺口 = 掉到這裡猛獁會大吼一次; 吼過就沒了
		var notch := beast_bar.position + Vector2(roundf(beast_bar.size.x * D.ROAR_AT / 2.0) * 2.0, 0)
		for i in 3:
			c.draw_rect(Rect2(notch + Vector2(-5 + i * 2, -4 + i * 2), Vector2(10 - i * 4, 2)), UI.INK)
	UI.bar_number(c, beast_bar, "%d / %d" % [ceili(maxf(sim.beast_hp, 0.0)), int(sim.beast_max)], UI.TEXT)

	# 武器一排、被動一排: 一格一個, 右下角是等級; 正在和塔共鳴的武器是金框加 ◆
	gear_row(c, sim, sim.weapons, sim.weapon_slots, Vector2(x, at.y + 94), 40, true)
	gear_row(c, sim, sim.passives, D.PASSIVE_SLOTS, Vector2(x, at.y + 140), 36, false)

	# 養分: 身上的要帶回巨獸才會變成背上的 (蓋塔花的是背上的)
	var ny := at.y + 182
	c.draw_rect(Rect2(at.x + 3, ny, PANEL.x - 6, 1), UI.LINE)
	orb(c, Vector2(x + 7, ny + 17))
	UI.label(c, Vector2(x + 20, ny + 23), "身上", UI.SMALL, UI.DIM)
	UI.label(c, Vector2(x + 58, ny + 24), str(sim.carried), UI.TEXT, UI.FOOD if sim.carried > 0 else UI.DIM)
	UI.label(c, Vector2(x + 108, ny + 23), "→", UI.SMALL, UI.DIM)
	UI.label(c, Vector2(x + 138, ny + 23), "車上", UI.SMALL, UI.DIM)
	UI.label(c, Vector2(x + 176, ny + 24), str(sim.stored), UI.TEXT, UI.BRIGHT)


# 一排武器或被動的小格子 (空的欄位也畫出來, 看得出還能帶幾個)。回傳有沒有哪一格正在共鳴
static func gear_row(c: Control, sim: Sim, have: Dictionary, slots: int, at: Vector2, px: float, weapons: bool) -> bool:
	var any := false
	var i := 0
	var waiting := Weapons.loose(sim) if weapons else []  # 兩把進化過的在等: 下一個寶箱就合體
	for cell: String in (Weapons.cells(sim) if weapons else have.keys()):
		var id := cell.get_slice("＋", 0)
		var p := at + Vector2(i * (px + 4.0), 0)
		var star: bool = weapons and sim.evolved.has(id)
		var tuned: bool = weapons and (Resonance.weapon_mul(sim, id) > 1.0 or Resonance.weapon_mul(sim, cell.get_slice("＋", cell.get_slice_count("＋") - 1)) > 1.0)  # 正在和塔共鳴 (合體的兩把有一把在共鳴就算)
		any = any or tuned
		UI.icon(c, cell, p, px, UI.BRIGHT if tuned else UI.LINE, star)
		if tuned:
			UI.frame(c, Rect2(p, Vector2(px, px)).grow(1.0), UI.BRIGHT)
			if px >= 36.0:  # 小格子放不下, 金框就夠了
				UI.outlined(c, p + Vector2(1, 14), "◆", UI.SMALL, UI.BRIGHT)
		if weapons and (Weapons.can_evolve(sim, id) or (waiting.size() >= 2 and waiting.find(id) in [0, 1])):  # 滿級又有配對的被動: 下一個寶箱就進化 (或合體), 外面多一圈會閃的白框
			var pulse := 0.45 + 0.55 * absf(sin(Time.get_ticks_msec() / 1000.0 * 4.0))
			UI.frame(c, Rect2(p, Vector2(px, px)).grow(3.0), Color(UI.INK, pulse), 2.0)
		var top: bool = have[id] >= (D.WEAPON_MAX_LV if weapons else D.PASSIVE_MAX_LV)
		c.draw_rect(Rect2(p + Vector2(px - 14.0, px - 18.0), Vector2(13, 17)), Color(UI.WELL, 0.9))  # 等級墊一塊深色, 壓在圖上也看得清楚
		UI.label(c, p + Vector2(px - 14.0, px - 4.0), "★" if star else str(have[id]), UI.SMALL, UI.BRIGHT if star or top else UI.INK, HORIZONTAL_ALIGNMENT_CENTER, 13)
		i += 1
	for j in range(i, slots):
		var r := Rect2(at + Vector2(j * (px + 4.0), 0), Vector2(px, px))
		c.draw_rect(r, Color(UI.WELL, 0.6))
		UI.frame(c, r, Color(UI.LINE, 0.6))
	return any


# 養分的小綠球: 圓角的一顆, 左上一格亮點 (一格 2 個畫面單位)
static func orb(c: Control, at: Vector2, r := 6.0) -> void:
	var p := PixelBox.P
	at = at.round()
	r = roundf(r / p) * p
	c.draw_rect(Rect2(at - Vector2(r - p, r), Vector2(r - p, r) * 2.0), ORB_EDGE)
	c.draw_rect(Rect2(at - Vector2(r, r - p), Vector2(r, r - p) * 2.0), ORB_EDGE)
	c.draw_rect(Rect2(at - Vector2(r - p, r - p), Vector2(r - p, r - p) * 2.0), UI.FOOD)
	c.draw_rect(Rect2(at + Vector2(p - r, r - p * 2.0), Vector2((r - p) * 2.0, p)), UI.FOOD.darkened(0.25))
	c.draw_rect(Rect2(at - Vector2(r - p, r - p), Vector2(p, p) * (2.0 if r > 5.0 else 1.0)), Color(0.88, 1.0, 0.92))


# D-019 提議中: 隊友的小框 (sim 已經換成這位隊友): 血、身上養分、武器和被動
static func mate(c: Control, sim: Sim, at: Vector2, who: int) -> void:
	var color: Color = Draw.PLAYER_COLORS[who]
	UI.panel(c, Rect2(at, MATE), color)
	UI.icon(c, sim.hero_kind, at + Vector2(14, 12), 30, UI.BRONZE)
	UI.label(c, at + Vector2(52, 35), "%dP" % (who + 1), UI.TEXT, color)
	var hp := Rect2(at + Vector2(88, 14), Vector2(136, 26))
	UI.bar(c, hp, sim.hero_hp / maxf(sim.hero_max, 1.0), color)
	UI.bar_number(c, hp, str(ceili(maxf(sim.hero_hp, 0.0))), UI.SMALL)
	orb(c, at + Vector2(240, 27), 5.0)
	UI.label(c, at + Vector2(252, 34), str(sim.carried), UI.TEXT, UI.FOOD if sim.carried > 0 else UI.DIM)
	var px := 30.0 if sim.weapon_slots <= 4 else 26.0  # 多一格武器欄時縮一點才放得下
	gear_row(c, sim, sim.weapons, sim.weapon_slots, at + Vector2(14, 46), px, true)
	gear_row(c, sim, sim.passives, 0, at + Vector2(14 + (px + 4.0) * sim.weapon_slots + 8, 46), px, false)


# 寶箱、可以救的人在畫面外時, 在畫面邊緣指出方向
const BITTEN_SHOW := 1.2  # 戰車掉血後, 血條閃紅和畫面邊緣的「戰車被咬」箭頭留幾秒

static func marks(g: Game) -> void:
	var c := g.hud
	var sim := g.sim
	var size := c.size
	var chest := "寶箱・能進化" if evolve_ready(sim) else "寶箱・能合體" if fuse_ready(sim) else "寶箱"
	var list := sim.chests.map(func(at: Vector2) -> Array: return [at, chest, UI.BRIGHT])
	var lit := Towers.burning(sim)
	if not lit.is_empty():  # D-057 提議中: 塔在畫面外著火。和「戰車被咬」指同一個地方, 只寫一個才不會疊字
		list.append([sim.slot_pos(lit[0].slot), "塔著火", UI.BAD])
	elif Time.get_ticks_msec() / 1000.0 - g.bitten_at < BITTEN_SHOW:  # 戰車在畫面外被咬: 指出戰車在哪
		list.append([sim.beast, "戰車被咬", UI.BAD])
	var squad: Array = sim.squad.filter(func(e: Sim.Enemy) -> bool: return e.hp > 0.0) if sim.alert_t > 0.0 and sim.alert == "衝鋒隊！" else []
	if not squad.is_empty():  # 跳字的那幾秒: 指出衝鋒隊從哪一側來 (用還活著的平均位置, 進到畫面就不指了)
		list.append([squad.reduce(func(sum: Vector2, e: Sim.Enemy) -> Vector2: return sum + e.pos, Vector2.ZERO) / squad.size(), "衝鋒隊", UI.BAD])
	# D-029 提議中: 破屋、牢籠、被抓走的人都不標箭頭, 要玩家自己找
	if sim.party() > 2:  # 3、4 人共用一個畫面, 鏡頭拉到最遠還是可能有人走出去: 指出他在哪 (寫幾 P, 不只靠顏色)
		for who in sim.party():
			list.append([sim.hero if who == 0 else sim.mates[who - 1].hero, "%dP" % (who + 1), Draw.PLAYER_COLORS[who]])
	if g.split.active():  # 2 人分割畫面 (view/split.gd): 沒有固定的「自己那一塊的邊緣」, 改成在每個人身邊指方向
		for who in 2:
			var me: Vector2 = sim.hero if who == 0 else sim.mates[0].hero
			var anchor: Vector2 = g.split.to_screen(g, me, who)
			for mark: Array in list:
				if g.split.sees(g, mark[0], who, 40.0):
					continue
				var dir: Vector2 = (mark[0] - me).normalized()
				arrow(c, anchor + dir * 84.0, dir, mark[1], mark[2])
		return
	var half := size / 2.0 - Vector2(40, 40)
	for mark: Array in list:
		var off: Vector2 = (mark[0] - g.camera.position) * g.camera.zoom.x  # 換成螢幕上的距離 (多人鏡頭拉遠時才不會畫面裡看得到還指箭頭)
		if absf(off.x) < half.x and absf(off.y) < half.y:
			continue
		var at: Vector2 = size / 2.0 + off * minf(half.x / maxf(absf(off.x), 1.0), half.y / maxf(absf(off.y), 1.0))
		for box: Rect2 in [Rect2(0, 0, 284, 248), Rect2(size.x / 2 - 290, 0, 580, 150), Rect2(size.x - 250, size.y - 170, 250, 170), Rect2(size.x - 320, 0, 320, 20 + MATE_STEP * sim.mates.size()), Rect2(size.x / 2 - 320, size.y - 140, 640, 140)]:
			for i in 40:  # 會壓到左上面板、計時、小地圖、蓋塔列的話往畫面中間退
				if not box.has_point(at):
					break
				at = at.move_toward(size / 2.0, 12.0)
		arrow(c, at, off.normalized(), mark[1], mark[2])


# 有沒有哪位玩家的武器已經能進化 (開到寶箱就會進化), 寶箱的箭頭就多寫「能進化」
static func evolve_ready(sim: Sim) -> bool:
	for who in sim.party():
		var w: Dictionary = sim.weapons if who == 0 else sim.mates[who - 1].weapons
		var done: Dictionary = sim.evolved if who == 0 else sim.mates[who - 1].evolved
		var has: Dictionary = sim.passives if who == 0 else sim.mates[who - 1].passives
		for id in w:
			if w[id] >= D.WEAPON_MAX_LV and not done.has(id) and D.EVOLVE_WITH.has(id) and has.has(D.EVOLVE_WITH[id]):
				return true
	return false


# 有沒有哪位玩家開到寶箱就會合體 (身上有兩把進化過、還沒合體的武器)
static func fuse_ready(sim: Sim) -> bool:
	var ready := false
	for who in sim.party():
		sim.swap(who)
		ready = ready or Weapons.loose(sim).size() >= 2
		sim.swap(who)
	return ready


# 一個指方向的小三角加名字
static func arrow(c: Control, at: Vector2, dir: Vector2, text: String, color: Color) -> void:
	c.draw_set_transform(at.round(), dir.angle())
	c.draw_texture(PIN, -PIN.get_size() / 2.0, color.lerp(Color.WHITE, 0.25))
	c.draw_set_transform(Vector2.ZERO)
	# 字寫在箭頭的內側 (往畫面裡面), 長一點的字 (「寶箱・能進化」) 也不會跑出畫面
	text = TranslationServer.translate(text)  # 先翻再量寬度: 英文比較長, 照中文的寬度會被切掉
	var w := UI.font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL).x + 2.0
	var mid := at - dir * 24.0 - Vector2(dir.x * w * 0.5, dir.y * 6.0)
	var x := clampf(mid.x - w * 0.5, 4.0, c.size.x - w - 4.0)
	UI.outlined(c, Vector2(x, mid.y + 6.0), text, UI.SMALL, color, HORIZONTAL_ALIGNMENT_CENTER, w)


# 上方中間：第幾天 (太陽) 或第幾晚 (月亮)、倒數、一排格子 (一格一天, 現在這格照時間填滿, 格子裡的細線是天黑的時候)。
# 快天黑時整塊變橘色閃。回傳下面可以接著畫的 y
static func phase(c: Control, sim: Sim, now: float) -> float:
	var size := c.size
	var top := Rect2(size.x / 2 - 112, 14, 224, 68)
	var dusk := not sim.night and sim.clock < Tips.DUSK_WARN and sim.state == "play"
	var blink := 0.5 + 0.5 * sin(now * 8.0)
	var color: Color = UI.NIGHT if sim.night else UI.DUSK.lerp(UI.BAD, blink * 0.6) if dusk else UI.DAY
	UI.panel(c, top, color if dusk else UI.BRONZE)
	if dusk:
		c.draw_rect(top.grow(-3.0), Color(UI.DUSK, 0.10 + 0.12 * blink))
	# 太陽或月亮
	var sun := top.position + Vector2(26, 24)
	UI.glyph(c, MOON if sim.night else SUN, sun)
	var rest := sim.resting()  # D-038 休整: 時鐘停著, 改顯示休整倒數
	var title := "第 %d 晚" % sim.day if sim.night else "備戰" if rest == "dusk" else "整頓" if rest == "dawn" else "第 %d 天" % sim.day
	UI.label(c, top.position + Vector2(48, 31), title, UI.TEXT, color)
	UI.label(c, top.position + Vector2(0, 35), str(ceili(sim.rest if rest != "" else sim.clock)), UI.HEAD, color, HORIZONTAL_ALIGNMENT_RIGHT, top.size.x - 14)
	# 一格一天: 過完的整格亮, 現在這格白天的部分填到現在、天黑後接著填夜晚的顏色
	var days := maxi(D.NIGHTS_TO_WIN, sim.day)  # 無盡模式 (提議中) 過了第 5 天, 一天多一格
	var whole := D.DAY_LEN + D.NIGHT_LEN
	var w := (top.size.x - 20.0 - 4.0 * (days - 1)) / days
	for i in days:
		var r := Rect2(top.position.x + 10 + i * (w + 4.0), top.position.y + 44, w, 8)
		var split := floorf(w * D.DAY_LEN / whole)
		c.draw_rect(r, UI.WELL)
		if i + 1 < sim.day or sim.state == "won":
			c.draw_rect(r, UI.NIGHT.darkened(0.25))
		elif i + 1 == sim.day:
			var day_part := 1.0 if sim.night else 1.0 - sim.clock / D.DAY_LEN
			c.draw_rect(Rect2(r.position, Vector2(split * clampf(day_part, 0.0, 1.0), r.size.y)), UI.DAY if sim.night else color)
			if sim.night:
				c.draw_rect(Rect2(r.position + Vector2(split, 0), Vector2((w - split) * clampf(1.0 - sim.clock / D.NIGHT_LEN, 0.0, 1.0), r.size.y)), UI.NIGHT)
		if i + 1 >= sim.day and sim.state != "won":
			c.draw_rect(Rect2(r.position + Vector2(split, 0), Vector2(1, r.size.y)), Color(UI.NIGHT, 0.7))
		UI.frame(c, r, Color(0, 0, 0, 0.6))
	return top.end.y + 6


# 上方：頭目的名字和大血條
static func boss_bar(c: Control, boss: Sim.Enemy, y: float) -> float:
	var w := 560.0
	var x := c.size.x / 2 - w / 2
	shout(c, y + 20, w, "頭目　" + boss.kind, UI.TEXT, Color("ff8a8a"))
	var r := Rect2(x, y + 26, w, 32)  # 兩端是骷髏, 中間的槽拉長 (Codex 的圖, 放大 2 倍)
	PixelBox.wood(c.get_canvas_item(), r, BOSS_ART, Vector4(40, 12, 40, 10), Color.WHITE)
	var well := Rect2(r.position + Vector2(40, 12), Vector2(w - 80.0, 10))
	c.draw_rect(well, UI.WELL)
	var full := roundf(well.size.x * clampf(boss.hp / maxf(boss.max_hp, 1.0), 0.0, 1.0) / 2.0) * 2.0
	c.draw_rect(Rect2(well.position, Vector2(full, 10)), Color("d94a4a"))
	c.draw_rect(Rect2(well.position, Vector2(full, 2)), Color("ff8a7a"))
	c.draw_rect(Rect2(well.position + Vector2(0, 8), Vector2(full, 2)), Color("8f2b32"))
	for i in range(1, 4):  # 每四分之一一條刻度
		c.draw_rect(Rect2(well.position.x + roundf(well.size.x * i / 8.0) * 2.0, well.position.y, 2, 10), Color(0, 0, 0, 0.45))
	return r.end.y + 8


# 上方中間的大字: 快天黑、巨獸快倒了、頭目出現、夜晚事件。一行一行往下排, 不會疊在一起
static func messages(c: Control, sim: Sim, boss: Sim.Enemy, blink: float, y: float, low: bool) -> void:
	if sim.state != "play":
		return
	var room := c.size.x - (580.0 if sim.party() == 1 else 644.0)  # 左邊是自己的面板, 右邊是隊友的
	var rest := sim.resting()
	if rest == "dusk":  # D-038 入夜前的備戰
		y += 34
		shout(c, y, room, "黑潮 %d 秒後來襲：蓋塔、補給，回戰車旁邊！" % ceili(sim.rest), UI.HEAD, Color(UI.DUSK, 0.75 + 0.25 * blink))
	elif rest == "dawn":  # 天亮後的整頓
		y += 34
		shout(c, y, room, "天亮了，整頓一下：戰車 %d 秒後出發" % ceili(sim.rest), UI.HEAD, UI.DAY)
	elif not sim.night and sim.clock < Tips.DUSK_WARN:
		y += 34
		shout(c, y, room, "快天黑了，回戰車旁邊！", UI.HEAD, Color(UI.DUSK, 0.75 + 0.25 * blink))
	if low:
		y += 34
		shout(c, y, room, "戰車快撐不住了！回去清怪", UI.HEAD, Color(1.0, 0.35 + 0.2 * blink, 0.3))
	# 頭目出現的那一刻改在 view/cinema.gd 的字卡講
	if sim.alert_t > 0.0:  # 夜晚事件 (包圍、衝鋒隊)
		var fade := clampf(sim.alert_t / 0.5, 0.0, 1.0)
		y += 48
		shout(c, y, room, sim.alert, UI.HUGE, Color(1.0, 0.45, 0.4, fade))


# 一行大字, 後面墊一塊深色底: 底下剛好是戰車的血條或火光時也讀得到。比 room 寬 (英文版) 就縮小字級
static func shout(c: Control, y: float, room: float, s: String, size: int, color: Color) -> void:
	var w := INF
	while w > room and size >= UI.SMALL:
		w = UI.font().get_string_size(TranslationServer.translate(s), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 28.0
		size -= 6  # 字級要是 6 的倍數 (view/ui.gd)
	size += 6
	UI.panel(c, Rect2(roundf((c.size.x - w) / 4.0) * 2.0, y - size + 2.0, w, size + 6.0), Color(color, color.a * 0.55), 0.78 * color.a)
	UI.outlined(c, Vector2(0, y), s, size, color, HORIZONTAL_ALIGNMENT_CENTER, c.size.x)


const MAP_EDGE := Vector2(13, 13)  # 點不要壓在木框上


# 右下：小地圖, 以巨獸為中心
static func minimap(g: Game) -> void:
	var c := g.hud
	var sim := g.sim
	var size := c.size
	var map := Rect2(size.x - 230, size.y - 150, 220, 140)
	UI.panel(c, map)
	var span := Vector2(2400, 1520)  # 小地圖涵蓋的世界範圍
	var to_map := func(p: Vector2) -> Vector2:
		var v: Vector2 = (p - sim.beast) / span * map.size + map.get_center()
		return v.clamp(map.position + MAP_EDGE, map.end - MAP_EDGE)
	for cr in sim.crystals:
		c.draw_rect(Rect2(to_map.call(cr.pos) - Vector2(1.5, 1.5), Vector2(3, 3)), UI.FOOD)
	for chest in sim.chests:
		c.draw_rect(Rect2(to_map.call(chest) - Vector2(4, 4), Vector2(8, 8)), UI.BRIGHT, false, 2.0)  # 空心框, 和實心的精英分開
	for site in sim.sites:  # D-029 提議中: 只標已經救出來、跟著走的人 (還沒找到的不標)
		if site.state == "follow":
			g.fx.dot(c, to_map.call(site.pos), 4.0, Color("7fe0ff"))
	var center := map.get_center()  # 怪最多: 不經過 to_map, 同一個算式直接寫在迴圈裡
	var low := map.position + MAP_EDGE
	var high := map.end - MAP_EDGE
	var beast := sim.beast
	for e in sim.enemies:
		var dot := 4.0 if D.ENEMIES[e.kind].get("boss", false) else 2.5 if e.elite else 1.0
		var at: Vector2 = ((e.pos - beast) / span * map.size + center).clamp(low, high)
		c.draw_rect(Rect2(at - Vector2(dot, dot), Vector2(dot, dot) * 2), UI.BRIGHT if e.elite else UI.BAD)
	for item in sim.pickups:  # 地上道具
		g.fx.dot(c, to_map.call(item.pos), 2.0, Color.WHITE)
	g.fx.dot(c, to_map.call(sim.beast), 6.0, UI.BEAST)
	g.fx.dot(c, to_map.call(sim.hero), 4.0, UI.HP)
	for who in range(1, sim.party()):
		g.fx.dot(c, to_map.call(sim.mates[who - 1].hero), 4.0, Draw.PLAYER_COLORS[who])


# 第 who 位玩家蓋塔的六個鍵 (畫面上寫的字)
static func build_keys(g: Game, who: int) -> Array:
	var binds: Array = Game.P2_BINDS if who == 1 else Game.BINDS  # 設定裡可以改 (2P 的 Insert Home PageUp… 備用鍵畫面上不寫)
	var mine: Array = binds.slice(4).map(func(kind: String) -> String: return Game.key_name(g.keys[kind]))
	if g.sim.party() == 1:
		return mine
	if g.uses_pad(who) or who >= 2:  # 3P、4P 只能用手把: 沒接也寫手把的鍵, 不要寫成 2P 的鍵盤鍵 (按了動的是 2P)
		return pad_names(g)
	return mine


# 手把的六顆蓋塔鈕 (設定裡可以改, 所有手把共用), 照 BUILD_KEYS 的塔排
static func pad_names(g: Game) -> Array:
	return BUILD_KEYS.map(func(kind: String) -> String: return Game.Pad.label(g.pad_keys[kind]))


# 第 who 位玩家選升級的鍵 [第一個, 第二個, 第三個, 重抽]
static func pick_keys(g: Game, who: int) -> Array:
	if g.sim.party() == 1 and not g.uses_pad(who):
		return SOLO_KEYS
	return PAD_PICKS if g.uses_pad(who) or who >= 2 else PICK_KEYS[who]


# 一個按鍵的小方塊 (寬度照字的長短)。回傳方塊的寬
static func keycap(c: Control, at: Vector2, text: String, color := UI.GOLD) -> float:
	var w := maxf(20.0, UI.font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL).x + 8.0)
	var key := Rect2(at, Vector2(w, 22))
	c.draw_rect(key, UI.WELL)
	UI.frame(c, key, UI.BRONZE)
	UI.label(c, key.position + Vector2(0, 17), text, UI.SMALL, color, HORIZONTAL_ALIGNMENT_CENTER, key.size.x)
	return w


# 下方中間：站在塔位上時的蓋塔列 (呼叫前 sim 已經換成第 who 位玩家)。空塔位列出六種塔 (他自己的按鍵、價格、買不起的壓暗、和身上武器共鳴的金框加 ◆);
# 有塔就寫升級要多少。多人時每個站在塔位上的人各一條, 左邊標是誰的。回傳這一塊的上緣 y
static func build_bar(g: Game, who: int, slot: int, bottom: float) -> float:
	var c := g.hud
	var sim := g.sim
	var t: Sim.Tower = sim.tower_at(slot)
	var w := 612.0
	var x := c.size.x / 2 - w / 2
	var many := sim.party() > 1
	var keys := build_keys(g, who)
	var pads := not many and g.uses_pad(0)  # 單人接了手把: 鍵盤的鍵之外再寫手把的鍵
	# 有升級還沒選: 多人的手把 A B X Y 是選升級, 蓋不了塔; 單人遊戲暫停著, 什麼都蓋不了。這裡 sim 已經換成 who, 他的選項在 sim.picks (sim.offer(who) 會讀到被換出去的 1P)
	var busy := not sim.picks.is_empty() and (not many or g.uses_pad(who))
	var mine: Color = Draw.PLAYER_COLORS[who] if many else UI.BRONZE
	if t != null:
		var box := Rect2(x, bottom - 84, w, 84)
		UI.panel(c, box, mine)
		var top: bool = t.lv >= D.TOWER_MAX_LV
		UI.icon(c, t.kind, box.position + Vector2(16, 16), 52, UI.BRIGHT if top else UI.BRONZE, top)
		var tx := box.position.x + 82
		var name: String = D.TOWER_EVOLVED[t.kind][0] if top else "%s Lv%d" % [t.kind, t.lv]
		UI.label(c, Vector2(tx, box.position.y + 35), ("%dP　" % (who + 1) if many else "") + name, UI.TEXT, UI.BRIGHT if top else UI.INK)
		var has := Resonance.weapon_level(sim, t.kind) > 0  # 身上有配對的武器才亮
		UI.label(c, Vector2(box.position.x, box.position.y + 34), "◆ 和%s共鳴" % "、".join(D.RESONANCE[t.kind]), UI.SMALL, UI.BRIGHT if has else UI.DIM, HORIZONTAL_ALIGNMENT_RIGHT, w - 14)
		if top:
			UI.label(c, Vector2(tx, box.position.y + 63), "滿級：" + D.TOWER_EVOLVED[t.kind][1], UI.SMALL, UI.DIM)
		elif busy:
			UI.label(c, Vector2(tx, box.position.y + 64), "先選完升級，才能用 A B X Y" if many else "先選完升級，才能升級塔", UI.TEXT, UI.BAD)
		else:
			var cost := sim.upgrade_cost(t)
			var can := sim.stored >= cost
			var what: String = "進化成" + D.TOWER_EVOLVED[t.kind][0] if t.lv + 1 >= D.TOWER_MAX_LV else "升級"
			var ask := "按 %s%s %s" % [keys[0], "／" + Game.Pad.label(g.pad_keys[BUILD_KEYS[0]]) if pads else "", what]
			UI.label(c, Vector2(tx, box.position.y + 64), ask, UI.TEXT, UI.GOLD)
			var cx := tx + UI.font().get_string_size(ask, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.TEXT).x + 22
			orb(c, Vector2(cx, box.position.y + 57), 5.0)
			UI.label(c, Vector2(cx + 10, box.position.y + 64), str(cost), UI.TEXT, UI.BRIGHT if can else UI.BAD)  # 不夠是紅字
		return box.position.y - 8

	var box := Rect2(x, bottom - 116, w, 116)
	UI.panel(c, box, mine)
	if busy:
		var free := pad_names(g).filter(func(n: String) -> bool: return not n in ["A", "B", "X", "Y"])  # 不是選升級的鈕: 現在就能蓋
		var wait := ("%dP 先選完升級，才能用 A B X Y 蓋塔（%s 可以）" % [who + 1, " ".join(free)] if not free.is_empty() else "%dP 先選完升級，才能用 A B X Y 蓋塔" % (who + 1)) if many else "先選完升級，才能蓋塔"
		UI.label(c, box.position + Vector2(14, 28), wait, UI.SMALL, UI.BAD)
	else:
		UI.label(c, box.position + Vector2(14, 28), ("%dP 蓋塔" % (who + 1)) if many else "按 %s～%s 蓋塔" % [keys[0], keys[5]], UI.SMALL, mine if many else UI.GOLD)
	var any := false
	for i in BUILD_KEYS.size():
		var kind: String = BUILD_KEYS[i]
		var cost: int = D.TOWERS[kind].cost
		var can := sim.stored >= cost
		var tuned := false  # 身上有和這種塔共鳴的武器
		for wpn in sim.weapons:
			tuned = tuned or D.RESONANCE.get(kind, []).has(wpn)
		any = any or tuned
		var cell := Rect2(box.position.x + 10 + i * 99, box.position.y + 36, 96, 70)
		c.draw_rect(cell, Color("1d1826"))
		# 上面一行: 按鍵、名字、共鳴的 ◆; 下面: 小圖和價格 (單人接了手把再多一個手把的鍵)
		var kw := keycap(c, cell.position + Vector2(4, 4), keys[i])
		UI.label(c, cell.position + Vector2(9 + kw, 21), kind, UI.SMALL, UI.INK)
		UI.icon(c, kind, cell.position + Vector2(4, 28), 38, UI.LINE)
		if tuned:  # 放在圖的左上角 (和左上面板的武器一樣); 放名字後面會壓到三個字的塔
			UI.outlined(c, cell.position + Vector2(5, 42), "◆", UI.SMALL, UI.BRIGHT)
		orb(c, cell.position + Vector2(54, 41 if pads else 47), 5.0)
		UI.label(c, cell.position + Vector2(63, 48 if pads else 54), str(cost), UI.TEXT, UI.BRIGHT if can else UI.BAD)
		if pads:
			UI.label(c, cell.position + Vector2(49, 66), Game.Pad.label(g.pad_keys[kind]), UI.SMALL, UI.GOLD)
		if not can or busy and Game.Pad.pick(g.pad_keys[kind]) != Game.Pad.NO_PICK:  # 買不起, 或手把這顆鍵現在是選升級: 整格壓暗
			c.draw_rect(cell, Color(UI.BG, 0.55))
		UI.frame(c, cell, UI.BRIGHT if tuned and can else UI.LINE)
	if any and not busy:
		UI.label(c, box.position + Vector2(0, 28), "◆ 和你的武器共鳴", UI.SMALL, UI.BRIGHT, HORIZONTAL_ALIGNMENT_RIGHT, w - 14)
	return box.position.y - 8


# 左下：倒下、隊友的塔位、蓋塔失敗的原因
static func lines(c: Control, text: String, warn: bool) -> void:
	if text == "":
		return
	var rows := text.split("\n")
	var w := 0.0
	for row in rows:
		w = maxf(w, UI.font().get_string_size(row, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL).x)
	var box := Rect2(10, c.size.y - 10 - (14 + 24 * rows.size()), w + 24, 14 + 24 * rows.size())
	if box.end.x > c.size.x / 2 - 316:  # 會壓到蓋塔列: 往上移
		box.position.y -= 116
	UI.panel(c, box, UI.BAD if warn else UI.BRONZE)
	for i in rows.size():
		UI.label(c, box.position + Vector2(12, 25 + 24 * i), rows[i], UI.SMALL, UI.INK)


# 下方中間：新手提示 (view/tips.gd)。淡入淡出, 不擋操作
static func tip(g: Game, bottom: float) -> void:
	var text: String = g.tips.text()
	if text == "" or g.sim.state != "play":
		return
	var c := g.hud
	var fade := clampf(minf(g.tips.left, Tips.SHOW - g.tips.left) / 0.4, 0.0, 1.0)
	var tw := UI.font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.TEXT).x
	var box := Rect2(c.size.x / 2 - tw / 2 - 22, bottom - 48, tw + 40, 42)
	UI.panel(c, box, UI.BRIGHT, 0.9 * fade)
	c.draw_rect(Rect2(box.position, Vector2(6, box.size.y)), Color(UI.BRIGHT, fade))  # 左邊一條金色: 看得出是提示, 不用再寫「提示」兩個字
	UI.label(c, box.position + Vector2(22, 29), text, UI.TEXT, Color(UI.INK, fade))


# 多人升級 (D-019 提議中): 有選項在等的人, 角色右上方跟著一個小框, 邊打邊用自己的鍵選, 遊戲不暫停。
# 每個選項兩行: 按鍵、名字、新的還是升到幾級; 底下一行寫選了會怎樣。放著幾秒沒選, 小框會閃、角色頭上跳一個箭頭
const PICK_KEYS := [["Z", "X", "C", "V"], [",", ".", "/", "右Shift"]]  # 1P、2P 用鍵盤時 (game.gd 的 MATE_PICK_KEYS)
const PAD_PICKS := ["A", "B", "X", "Y"]  # 用手把時 (logic/pad.gd)
const SOLO_KEYS := ["1", "2", "3", "R"]  # 單人用鍵盤 (game.gd 的 SOLO_PICK_KEYS, Z X C V 也可以)


# 畫面上離 box 原位最近、不碰到 taken 任何一塊的位置 (每 20 像素試一格); 找不到就留在原位
static func free_spot(box: Rect2, taken: Array[Rect2], screen: Vector2) -> Vector2:
	var best := box.position
	var best_d := INF
	for x in range(4, int(screen.x - box.size.x - 3.0), 20):
		for y in range(12, int(screen.y - box.size.y - 3.0), 20):
			var spot := Rect2(Vector2(x, y), box.size)
			var d := spot.position.distance_squared_to(box.position)
			if d < best_d and not taken.any(func(o: Rect2) -> bool: return spot.intersects(o)):
				best = spot.position
				best_d = d
	return best


static var offer_boxes: Array[Rect2] = []  # 這一幀畫了哪些升級小框 (給測試看有沒有疊在一起)


# 小框右邊的標籤: [文字, 底色, 字和框的顏色]。選了就能進化 = 金底; 新的 = 綠; 升級 = 白字寫幾級到幾級。點心沒有標籤
static func offer_chip(card: Dictionary) -> Array:
	if card.get("evolve", "") != "":
		return ["★ 能進化", UI.BRIGHT, UI.BG]
	if card.get("new", false):
		return ["第一次" if card.first else card.tag, Color("1c3a20"), UI.GOOD]
	return [card.tag, UI.WELL, UI.INK]


static func chip_width(text: String) -> float:
	return UI.font().get_string_size(TranslationServer.translate(text), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL).x + 12.0 if text != "" else 0.0


# 一排三格貼在畫面最下面 (單人): 每格上面是鍵、圖、名字, 下面一行說明; 標籤和重抽騎在上緣
static func strip(c: Control, rows: Array, title: String, reroll: String, bottom: float, color: Color) -> Rect2:
	var cells: Array[float] = []
	var total := 0.0
	for row: Array in rows:
		var line: String = row[4] if row[4] != "" else row[3]
		var wide := func(s: String) -> float: return UI.font().get_string_size(TranslationServer.translate(s), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL).x
		cells.append(maxf(maxf(wide.call(line) + 20.0, 72.0 + wide.call(row[1]) + chip_width(row[2][0])), 190.0))
		total += cells[-1]
	var box := Rect2(roundf(c.size.x / 2 - total / 2), bottom - 58, total, 58)
	c.draw_rect(box, Color(UI.BG, 0.86))
	UI.frame(c, box, color, 2.0)
	UI.outlined(c, box.position + Vector2(2, -8), title, UI.SMALL, color)
	if reroll != "":
		UI.outlined(c, box.position + Vector2(0, -8), reroll, UI.SMALL, UI.INK, HORIZONTAL_ALIGNMENT_RIGHT, total - 2)
	var x := box.position.x
	for i in rows.size():
		var row: Array = rows[i]
		var chip: Array = row[2]
		var evolve: bool = chip[1] == UI.BRIGHT
		if evolve:
			c.draw_rect(Rect2(x + 2, box.position.y + 2, cells[i] - 4, 54), Color(UI.BRIGHT, 0.14))
		if i > 0:
			c.draw_rect(Rect2(x, box.position.y + 6, 2, 46), UI.LINE)
		var kw := keycap(c, Vector2(x + 8, box.position.y + 6), row[0], color)
		UI.icon(c, row[1], Vector2(x + 14 + kw, box.position.y + 6), 22, UI.BRIGHT if evolve else UI.LINE)
		UI.label(c, Vector2(x + 42 + kw, box.position.y + 23), row[1], UI.SMALL, UI.INK)
		if chip[0] != "":
			var tw := chip_width(chip[0])
			var at := Rect2(x + cells[i] - 8 - tw, box.position.y + 6, tw, 22)
			c.draw_rect(at, chip[1])
			UI.frame(c, at, UI.LINE if chip[2] == UI.INK else chip[2])
			UI.label(c, at.position + Vector2(0, 17), chip[0], UI.SMALL, chip[2], HORIZONTAL_ALIGNMENT_CENTER, tw)
		UI.label(c, Vector2(x + 10, box.position.y + 48), row[4] if row[4] != "" else row[3], UI.SMALL, UI.GOLD if evolve or row[4] != "" else UI.DIM)
		x += cells[i]
	return box


static func offers(g: Game, bottom: float) -> void:
	offer_boxes.clear()
	var sim := g.sim
	var c := g.hud
	var now := Time.get_ticks_msec()
	var taken: Array[Rect2] = [Rect2(0, 0, 284, 248), Rect2(c.size.x - 320, 0, 320, 14 + MATE_STEP * sim.mates.size())]  # 已經有東西的地方: 左上面板、右上隊友、前面幾個人的小框
	var heads: Array = []  # 每個有選項的人頭上的提示: [畫面位置, 往上跳多少]
	for who in sim.party():
		var opts := sim.offer(who)
		if opts.is_empty():
			continue
		var keys: Array = pick_keys(g, who)
		var rows: Array = []  # [按鍵, 名字, 標籤 (offer_chip), 選了會怎樣, 多一行的提示]
		sim.swap(who)
		for i in opts.size():
			var id: String = opts[i]
			var card: Dictionary = Cards.pick_info(sim, id, "", g.progress.get("codex", {}))
			var into := Cards.fuse_into(sim, id)
			if card.get("evolve", "") != "":  # 選了就能進化: 比合體的提示更急, 先寫這個
				into = card.evolve
			var swap_in := into != "" and sim.party() > 2  # 3、4 人: 小框再高就會疊在一起, 合體的提示直接代替說明那一行
			rows.append([keys[i], id, offer_chip(card), TranslationServer.translate(into) if swap_in else card.body, "" if swap_in else into])
		var reroll := Levelup.can_reroll(sim)  # 重抽出來還是同一組時不顯示
		var left: int = sim.rerolls
		sim.swap(who)
		var more: int = sim.owed[who] - 1
		var waited: float = (now - g.offer_at[who]) / 1000.0 if g.offer_at[who] > 0 else 0.0
		var nag := waited > NAG
		var blink := 0.5 + 0.5 * sin(now / 1000.0 * 7.0)
		var say := func(s: String) -> String: return TranslationServer.translate(s)  # 標題是拼起來的, 一段一段翻
		var title: String = (say.call("升級，選一個") if sim.party() == 1 else say.call("%dP 升級") % (who + 1)) + (say.call("（還有 %d 次）") % more if more > 0 else "")
		var color: Color = Draw.PLAYER_COLORS[who]
		var hero: Vector2 = g.split.to_screen(g, sim.hero if who == 0 else sim.mates[who - 1].hero, who)  # 世界座標 → 畫面座標 (多人時鏡頭會拉遠; 2 人分割畫面時照自己的鏡頭)
		heads.append([hero, 6.0 * blink if nag else 0.0])
		if sim.party() == 1:
			offer_boxes.append(strip(c, rows, title, say.call("%s 重抽（剩 %d 次）") % [say.call(keys[3]), left] if reroll else "", bottom, color.lerp(UI.BRIGHT, blink) if nag else color))
			continue
		if reroll:
			title += say.call("　%s 重抽 %d") % [say.call(keys[3]), left]
		var slim := sim.party() > 2  # 3、4 人: 只留鍵、圖、名字、標籤, 一個選項一行
		if slim:
			for row: Array in rows:
				row[3] = ""
				row[4] = ""
		var step := 27.0 if slim else 46.0
		var w := maxf(200.0 if slim else 250.0, UI.font().get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL).x + 16.0)  # 標題比選項長時 (「2P 升級（還有 2 次）　U 重抽 2」), 框跟著變寬
		var tall := step * rows.size()
		for row: Array in rows:
			w = maxf(w, 88.0 + UI.font().get_string_size(TranslationServer.translate(row[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL).x + chip_width(row[2][0]))  # 名字和標籤不要碰在一起
			w = maxf(w, 46.0 + UI.font().get_string_size(TranslationServer.translate(row[3]), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL).x + 12.0)
			if row[4] != "":  # 合體的提示 (D-062 提議中) 多佔一行; 先翻再量, 英文比較長
				w = maxf(w, 46.0 + UI.font().get_string_size(TranslationServer.translate(row[4]), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL).x + 12.0)
				tall += 20.0
		var box := Rect2(Vector2.ZERO, Vector2(w, 32 + tall))
		# 1P、3P 靠左邊 (左上面板下面), 2P、4P 靠右邊 (隊友面板下面): 中間看怪和角色的地方空出來
		box.position = Vector2(4.0 if who % 2 == 0 else c.size.x - box.size.x - 4.0, taken[who % 2].end.y + 4.0).round()
		if who > 1 and not offer_boxes.is_empty():
			for other in offer_boxes:
				if box.intersects(other):
					box.position.y = other.end.y + 4.0
		if taken.any(func(o: Rect2) -> bool: return box.intersects(o)):  # 往下排到畫面底還是疊著 (4 人站在一起): 找離原位最近、不碰到別的東西的空位
			box.position = free_spot(box, taken, c.size)
		taken.append(box)
		offer_boxes.append(box)
		c.draw_rect(box, Color(UI.BG, 0.92))
		UI.frame(c, box, color.lerp(UI.BRIGHT, blink) if nag else color, 4.0 if nag else 2.0)
		UI.label(c, box.position + Vector2(8, 21), title, UI.SMALL, color)
		var ry := box.position.y + 30
		for row: Array in rows:
			var chip: Array = row[2]
			var evolve: bool = chip[1] == UI.BRIGHT
			if evolve:  # 整格淡淡一層金色
				c.draw_rect(Rect2(box.position.x + 4, ry - 3, box.size.x - 8, step - 2 + (20 if row[4] != "" else 0)), Color(UI.BRIGHT, 0.14))
			var kw := keycap(c, Vector2(box.position.x + 8, ry), row[0], color)
			var tx := box.position.x + 14 + kw
			UI.icon(c, row[1], Vector2(tx, ry), 22, UI.BRIGHT if evolve else UI.LINE)
			UI.label(c, Vector2(tx + 28, ry + 17), row[1], UI.SMALL, UI.INK)
			if chip[0] != "":
				var tw := chip_width(chip[0])
				var at := Rect2(box.end.x - 8 - tw, ry, tw, 22)
				c.draw_rect(at, chip[1])
				UI.frame(c, at, UI.LINE if chip[2] == UI.INK else chip[2])
				UI.label(c, at.position + Vector2(0, 17), chip[0], UI.SMALL, chip[2], HORIZONTAL_ALIGNMENT_CENTER, tw)
			UI.label(c, Vector2(tx, ry + 38), row[3], UI.SMALL, UI.GOLD if evolve and row[4] == "" else UI.DIM)
			if row[4] != "":
				UI.label(c, Vector2(tx, ry + 58), row[4], UI.SMALL, UI.GOLD)
				ry += 20.0
			ry += step
	# 頭上的小提示: 選項在邊緣, 看著角色也知道可以升級了。大家同一個顏色 (金色), 放著沒選會上下跳
	for h: Array in heads:
		var tip: Vector2 = h[0] + Vector2(0, (-70.0 if sim.party() > 1 else -50.0) * g.camera.zoom.y - 16.0 - h[1])  # 在血條和 1P～4P 上面 (那兩個畫在世界裡, 會跟著鏡頭縮放)
		var half := UI.font().get_string_size(TranslationServer.translate("升級"), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL).x / 2.0  # 英文比較寬
		var spot := Rect2(tip.x - half - 4.0, tip.y - 24.0, half * 2.0 + 8.0, 36.0)
		if taken.any(func(o: Rect2) -> bool: return o.intersects(spot)):  # 會壓到面板、選項或別人的提示就不畫
			continue
		taken.append(spot)
		c.draw_colored_polygon(PackedVector2Array([tip + Vector2(0, 12), tip + Vector2(-9, 0), tip + Vector2(9, 0)]), UI.BRIGHT)
		UI.outlined(c, tip + Vector2(-half, -6), "升級", UI.SMALL, UI.BRIGHT)
