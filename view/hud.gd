extends RefCounted
# 戰鬥中畫面上的資訊：左上狀態 (血、經驗、武器、養分)、上方時間和頭目、右下小地圖、下方蓋塔列和提示（選單在 view/menu.gd）

const D := preload("res://data.gd")
const Resonance := preload("res://logic/resonance.gd")
const Sim := preload("res://sim.gd")
const Game := preload("res://game.gd")
const Draw := preload("res://view/draw.gd")
const UI := preload("res://view/ui.gd")
const Tips := preload("res://view/tips.gd")

const LOW := 0.35  # 巨獸血量低於這個比例就全畫面警告
const BUILD_KEYS := ["箭塔", "砲塔", "冰霜塔", "雷塔", "毒霧塔", "修補塔"]  # 鍵盤 1～6 (game.gd) 各蓋哪種塔
const BUILD_PADS := ["A", "B", "X", "Y", "LB", "RB"]  # 手把 (logic/pad.gd)
const BOSS_NOTE := 4.5  # 頭目出現的那行字顯示幾秒

static var boss_at := -1  # 頭目是什麼時候出現的 (毫秒); -1 = 場上沒有頭目


# 每幀整理左下角要講的話 (倒下、隊友的塔位、蓋塔失敗的原因); 塔位的選項改畫成下方的蓋塔列 (build_bar)
static func update(g: Game) -> void:
	var sim := g.sim
	g.hud.visible = g.started
	g.hint.get_parent().visible = false  # 左下的字改由 overlay 自己畫 (字變短時框才會跟著縮)

	var tips := PackedStringArray()
	if sim.down > 0.0:
		tips.append("倒下了，%d 秒後在巨獸旁復活" % ceili(sim.down))
	for who in range(1, sim.party()):  # D-019 提議中: 隊友的提示接在後面
		var m: Dictionary = sim.mates[who - 1]
		var keys := "Insert Home PageUp / Delete End PageDown（或 7 8 9 0 - =）" if who == 1 else "手把 A B X Y LB RB"
		if m.down > 0.0:
			tips.append("%dP 倒下了，%d 秒後在巨獸旁復活" % [who + 1, ceili(m.down)])
		elif sim.slot_near(who) >= 0:
			var t2: Sim.Tower = sim.tower_at(sim.slot_near(who))
			if t2 == null:
				tips.append("%dP 塔位：%s 蓋塔" % [who + 1, keys])
			elif t2.lv < D.TOWER_MAX_LV:
				tips.append("%dP：按同一組鍵升級 %s（%d）" % [who + 1, t2.kind, sim.upgrade_cost(t2)])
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

	# 巨獸快倒了: 畫面邊緣紅框閃爍 (輸贏看巨獸, 不能只靠左上角的血條)
	if low:
		var pulse := 0.6 + 0.3 * sin(now * 6.7)
		for i in 5:  # 往內漸淡的幾圈, 怪滿場時也看得到
			c.draw_rect(Rect2(Vector2.ONE * (4 + i * 8), size - Vector2.ONE * (8 + i * 16)), Color(1.0, 0.15, 0.15, pulse * (1.0 - i / 5.0)), false, 8.0)

	# 最上面一整條：經驗 (這類遊戲的習慣: 一眼看得到離下次升級多遠)
	c.draw_rect(Rect2(0, 0, size.x, 7), UI.WELL)
	c.draw_rect(Rect2(0, 0, size.x * clampf(float(sim.xp) / maxf(sim.need(), 1.0), 0.0, 1.0), 7), UI.XP)

	status(g, Vector2(10, 14), now, low)
	for who in range(1, sim.party()):  # D-019 提議中: 右上依序是 2P～4P
		sim.swap(who)
		mate(c, sim, Vector2(size.x - 310, 14 + 86 * (who - 1)), who)
		sim.swap(who)

	marks(g)
	var y := phase(c, sim, now)
	if boss != null:
		y = boss_bar(c, boss, y)
	messages(c, sim, boss, now, y, low)
	minimap(g)

	var bottom := size.y - 10.0
	var slot := sim.slot_near_hero()
	if slot >= 0 and sim.state == "play" and sim.down <= 0.0:
		bottom = build_bar(g, slot, bottom)
	var bar_left := size.x / 2 - 316  # 蓋塔列的左緣; 2 人分割畫面時蓋塔列在 1P 那一半 (view/split.gd), 有顯示才需要讓
	if g.split.active():
		bar_left = g.split.pane(g, 0).get_center().x - 316 if bottom < size.y - 10.0 else INF
	lines(c, g.hint.text, Time.get_ticks_msec() < g.note_until, bar_left)
	tip(g, bottom)
	offers(g)


# 左上: 英雄血、經驗、巨獸血、武器和被動的小圖、養分
static func status(g: Game, at: Vector2, now: float, low: bool) -> void:
	var c := g.hud
	var sim := g.sim
	UI.panel(c, Rect2(at, Vector2(338, 222)))
	var x := at.x + 12
	var blink := 0.5 + 0.5 * sin(now * 9.0)

	# 英雄: 頭像、血、等級和經驗
	UI.icon(c, sim.hero_kind, Vector2(x, at.y + 12), 36, UI.BRONZE)
	var hurt := sim.hero_hp < sim.hero_max * 0.3 and sim.down <= 0.0
	UI.label(c, Vector2(x + 46, at.y + 27), "英雄", 15, UI.BAD if hurt else UI.INK)
	UI.bar(c, Rect2(x + 82, at.y + 13, 168, 18), sim.hero_hp / maxf(sim.hero_max, 1.0), UI.HP.lerp(UI.BAD, blink) if hurt else UI.HP)
	UI.label(c, Vector2(x + 256, at.y + 27), "%d/%d" % [ceili(maxf(sim.hero_hp, 0.0)), int(sim.hero_max)], 14)
	UI.label(c, Vector2(x + 46, at.y + 47), "Lv%d" % sim.level, 14, UI.XP)
	UI.bar(c, Rect2(x + 82, at.y + 38, 168, 10), float(sim.xp) / maxf(sim.need(), 1.0), UI.XP)
	UI.label(c, Vector2(x + 256, at.y + 48), "%d/%d" % [sim.xp, sim.need()], 13, UI.DIM)

	# 巨獸: 輸贏看牠, 血條比英雄的粗; 快倒了整列閃紅
	var by := at.y + 60
	if low:
		c.draw_rect(Rect2(at.x + 3, by - 4, 332, 44), Color(1.0, 0.15, 0.15, 0.18 + 0.22 * blink))
	UI.icon(c, "巨獸", Vector2(x, by), 36, UI.BAD if low else UI.BRONZE)
	UI.label(c, Vector2(x + 46, by + 24), "巨獸", 15, UI.BAD if low else UI.BEAST)
	UI.bar(c, Rect2(x + 82, by + 6, 168, 24), sim.beast_hp / maxf(sim.beast_max, 1.0), UI.BAD.lerp(Color.WHITE, 0.5 * blink) if low else UI.BEAST)
	UI.label(c, Vector2(x + 256, by + 24), "%d/%d" % [ceili(maxf(sim.beast_hp, 0.0)), int(sim.beast_max)], 14, UI.BAD if low else UI.INK)

	# 武器: 一格一把, 右下角是等級; 正在和塔共鳴的金框加 ◆
	var wy := at.y + 108
	UI.label(c, Vector2(x, wy + 22), "武器", 14, UI.DIM)
	var linked := gear_row(c, sim, sim.weapons, sim.weapon_slots, Vector2(x + 34, wy), 34, true)
	if linked:
		UI.label(c, Vector2(at.x + 12, wy + 22), "◆ 共鳴中", 14, UI.BRIGHT, HORIZONTAL_ALIGNMENT_RIGHT, 314)
	var py := wy + 40
	UI.label(c, Vector2(x, py + 20), "被動", 14, UI.DIM)
	UI.label(c, Vector2(at.x + 12, py + 20), "木頭 %d　石頭 %d" % [sim.wood, sim.stone], 14, UI.DIM, HORIZONTAL_ALIGNMENT_RIGHT, 314)  # 這局砍到的 (D-025 提議中)
	gear_row(c, sim, sim.passives, D.PASSIVE_SLOTS, Vector2(x + 34, py), 30, false)

	# 養分: 身上的要帶回巨獸才會變成背上的 (蓋塔花的是背上的)
	var ny := py + 38
	c.draw_rect(Rect2(at.x + 3, ny, 332, 1), UI.LINE)
	orb(c, Vector2(x + 7, ny + 17))
	UI.label(c, Vector2(x + 20, ny + 23), "身上養分", 14, UI.DIM)
	UI.label(c, Vector2(x + 82, ny + 24), str(sim.carried), 18, UI.FOOD if sim.carried > 0 else UI.DIM)
	UI.label(c, Vector2(x + 116, ny + 23), "→", 14, UI.DIM)
	UI.label(c, Vector2(x + 140, ny + 23), "背上養分", 14, UI.DIM)
	UI.label(c, Vector2(x + 202, ny + 24), str(sim.stored), 18, UI.BRIGHT)
	UI.label(c, Vector2(at.x + 12, ny + 23), "擊殺 %d" % sim.kills, 14, UI.DIM, HORIZONTAL_ALIGNMENT_RIGHT, 314)


# 一排武器或被動的小格子 (空的欄位也畫出來, 看得出還能帶幾個)。回傳有沒有哪一格正在共鳴
static func gear_row(c: Control, sim: Sim, have: Dictionary, slots: int, at: Vector2, px: float, weapons: bool) -> bool:
	var any := false
	var i := 0
	for id: String in have:
		var p := at + Vector2(i * (px + 4.0), 0)
		var star: bool = weapons and sim.evolved.has(id)
		var tuned: bool = weapons and Resonance.weapon_mul(sim, id) > 1.0  # 正在和塔共鳴
		any = any or tuned
		UI.icon(c, id, p, px, UI.BRIGHT if tuned else UI.LINE, star)
		if tuned:
			UI.frame(c, Rect2(p, Vector2(px, px)).grow(1.0), UI.BRIGHT)
			UI.outlined(c, p + Vector2(1, 11), "◆", 11, UI.BRIGHT)
		var top: bool = have[id] >= (D.WEAPON_MAX_LV if weapons else D.PASSIVE_MAX_LV)
		c.draw_rect(Rect2(p + Vector2(px - 12.0, px - 14.0), Vector2(11, 13)), Color(UI.WELL, 0.85))  # 等級墊一塊深色, 壓在圖上也看得清楚
		UI.label(c, p + Vector2(px - 12.0, px - 3.0), "★" if star else str(have[id]), 13, UI.BRIGHT if star or top else UI.INK, HORIZONTAL_ALIGNMENT_CENTER, 11)
		i += 1
	for j in range(i, slots):
		var r := Rect2(at + Vector2(j * (px + 4.0), 0), Vector2(px, px))
		c.draw_rect(r, Color(UI.WELL, 0.6))
		UI.frame(c, r, Color(UI.LINE, 0.6))
	return any


# 養分的小綠球
static func orb(c: Control, at: Vector2, r := 6.0) -> void:
	c.draw_rect(Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0), UI.FOOD.darkened(0.45))
	c.draw_rect(Rect2(at - Vector2(r, r) + Vector2(2, 2), Vector2(r, r) * 2.0 - Vector2(4, 4)), UI.FOOD)


# D-019 提議中: 隊友的小框 (sim 已經換成這位隊友): 血、身上養分、武器和被動
static func mate(c: Control, sim: Sim, at: Vector2, who: int) -> void:
	var color: Color = Draw.PLAYER_COLORS[who]
	UI.panel(c, Rect2(at, Vector2(300, 80)))
	c.draw_rect(Rect2(at + Vector2(3, 3), Vector2(4, 74)), color)
	UI.icon(c, sim.hero_kind, at + Vector2(14, 10), 28, UI.BRONZE)
	UI.label(c, at + Vector2(48, 30), "%dP" % (who + 1), 15, color)
	UI.bar(c, Rect2(at + Vector2(76, 14), Vector2(136, 18)), sim.hero_hp / maxf(sim.hero_max, 1.0), color)
	UI.label(c, at + Vector2(218, 28), "%d/%d" % [ceili(maxf(sim.hero_hp, 0.0)), int(sim.hero_max)], 14)
	gear_row(c, sim, sim.weapons, sim.weapon_slots, at + Vector2(14, 46), 26, true)
	gear_row(c, sim, sim.passives, 0, at + Vector2(14 + 30.0 * sim.weapon_slots + 8, 46), 26, false)
	orb(c, at + Vector2(262, 59), 5.0)
	UI.label(c, at + Vector2(272, 65), str(sim.carried), 15, UI.FOOD if sim.carried > 0 else UI.DIM)


# 寶箱、可以救的人在畫面外時, 在畫面邊緣指出方向
static func marks(g: Game) -> void:
	var c := g.hud
	var sim := g.sim
	var size := c.size
	var list := sim.chests.map(func(at: Vector2) -> Array: return [at, "寶箱", UI.BRIGHT])
	if not sim.trapped.is_empty():  # D-018 提議中
		list.append([sim.trapped.pos, sim.trapped.who, Color("7fe0ff")])
	if sim.captor != null:
		list.append([sim.captor.pos, "藥師", Color("7fe0ff")])
	for pair: Array in pairs(list, g.split.sights(g)):  # 2 人分割畫面時左右兩半各指各的 (view/split.gd)
		var mark: Array = pair[0]
		var area: Rect2 = pair[1][0]
		var half := area.size / 2.0 - Vector2(40, 40)
		var off: Vector2 = mark[0] - pair[1][1]
		if absf(off.x) < half.x and absf(off.y) < half.y:
			continue
		var at: Vector2 = area.get_center() + off * minf(half.x / maxf(absf(off.x), 1.0), half.y / maxf(absf(off.y), 1.0))
		for box: Rect2 in [Rect2(0, 0, 360, 246), Rect2(size.x / 2 - 290, 0, 580, 150), Rect2(size.x - 250, size.y - 170, 250, 170), Rect2(size.x - 320, 0, 320, 20 + 86 * sim.mates.size()), Rect2(size.x / 2 - 320, size.y - 130, 640, 130)]:
			for i in 40:  # 會壓到左上面板、計時、小地圖、蓋塔列的話往畫面中間退
				if not box.has_point(at):
					break
				at = at.move_toward(area.get_center(), 12.0)
		var dir := off.normalized()
		c.draw_colored_polygon(PackedVector2Array([at + dir * 16, at + dir.orthogonal() * 9, at - dir.orthogonal() * 9]), mark[2])
		UI.outlined(c, at - dir * 22 + Vector2(-16, 5), mark[1], 14, mark[2])


# 每個要指的東西配上螢幕上的每一塊畫面 [東西, 畫面]
static func pairs(list: Array, sights: Array) -> Array:
	var out := []
	for sight in sights:
		for mark in list:
			out.append([mark, sight])
	return out


# 上方中間：第幾天、白天還是夜晚、倒數。快天黑時整塊變橘色閃。回傳下面可以接著畫的 y
static func phase(c: Control, sim: Sim, now: float) -> float:
	var size := c.size
	var top := Rect2(size.x / 2 - 130, 14, 260, 62)
	var dusk := not sim.night and sim.clock < Tips.DUSK_WARN and sim.state == "play"
	var blink := 0.5 + 0.5 * sin(now * 8.0)
	var color: Color = UI.NIGHT if sim.night else UI.DUSK.lerp(UI.BAD, blink * 0.6) if dusk else UI.DAY
	UI.panel(c, top, color if dusk else UI.BRONZE)
	if dusk:
		c.draw_rect(top.grow(-3.0), Color(UI.DUSK, 0.10 + 0.12 * blink))
	# 太陽或月亮
	var sun := top.position + Vector2(26, 26)
	if sim.night:
		c.draw_circle(sun, 11, UI.NIGHT)
		c.draw_circle(sun + Vector2(5, -4), 9, Color(UI.BG, 1.0))
	else:
		c.draw_circle(sun, 9, color)
		for i in 8:
			var ray := Vector2.from_angle(i * TAU / 8.0)
			c.draw_line(sun + ray * 12, sun + ray * 15, color, 2.0)
	var name := "第 %d 晚" % sim.day if sim.night else "第 %d 天" % sim.day
	UI.label(c, top.position + Vector2(48, 24), name, 18, color)
	UI.label(c, top.position + Vector2(48, 42), "夜晚　共 %d 晚" % D.NIGHTS_TO_WIN if sim.night else "白天", 13, UI.DIM)
	UI.label(c, top.position + Vector2(0, 38), str(ceili(sim.clock)), 30, color, HORIZONTAL_ALIGNMENT_RIGHT, top.size.x - 40)
	UI.label(c, top.position + Vector2(top.size.x - 36, 38), "秒", 14, UI.DIM)
	var total := D.NIGHT_LEN if sim.night else D.DAY_LEN
	UI.bar(c, Rect2(top.position.x + 10, top.position.y + 48, top.size.x - 20, 8), sim.clock / total, color)
	# 一排小格: 總共要撐幾晚、已經過了幾晚
	var pips := D.NIGHTS_TO_WIN
	var px := size.x / 2 - (pips * 16 - 6) / 2.0
	for i in pips:
		var r := Rect2(px + i * 16, top.end.y + 5, 10, 6)
		var done: bool = i + 1 < sim.day or sim.state == "won"
		c.draw_rect(r, UI.NIGHT if done else UI.DAY if i + 1 == sim.day and not sim.night else UI.NIGHT.lerp(Color.WHITE, blink * 0.5) if i + 1 == sim.day else Color(UI.WELL, 0.85))
		UI.frame(c, r, Color(0, 0, 0, 0.6))
	if sim.difficulty != "普通":
		UI.outlined(c, Vector2(px + pips * 16 + 4, top.end.y + 13), sim.difficulty, 13, UI.DIM)
	return top.end.y + 18


# 上方：頭目的名字和大血條
static func boss_bar(c: Control, boss: Sim.Enemy, y: float) -> float:
	var w := 560.0
	var x := c.size.x / 2 - w / 2
	UI.outlined(c, Vector2(x, y + 20), "頭目　" + boss.kind, 20, Color("ff8a8a"), HORIZONTAL_ALIGNMENT_CENTER, w)
	var r := Rect2(x, y + 28, w, 20)
	var ratio := clampf(boss.hp / maxf(boss.max_hp, 1.0), 0.0, 1.0)
	c.draw_rect(r.grow(3.0), Color(UI.BG, 0.9))
	UI.frame(c, r.grow(3.0), Color("8a2b2b"))
	UI.bar(c, r, ratio, Color("d94a4a"))
	for i in range(1, 4):  # 每四分之一一條刻度
		c.draw_rect(Rect2(x + w * i / 4.0, r.position.y + 1, 1, r.size.y - 2), Color(0, 0, 0, 0.45))
	UI.outlined(c, Vector2(x, r.position.y + 15), "%d%%" % ceili(ratio * 100.0), 13, UI.INK, HORIZONTAL_ALIGNMENT_CENTER, w)
	return r.end.y + 12


# 上方中間的大字: 快天黑、巨獸快倒了、頭目出現、夜晚事件。一行一行往下排, 不會疊在一起
static func messages(c: Control, sim: Sim, boss: Sim.Enemy, now: float, y: float, low: bool) -> void:
	var size := c.size
	var blink := 0.5 + 0.5 * sin(now * 8.0)
	if sim.state != "play":
		boss_at = -1
		return
	if not sim.night and sim.clock < Tips.DUSK_WARN:
		y += 30
		UI.outlined(c, Vector2(0, y), "快天黑了，回巨獸身邊！", 26, Color(UI.DUSK, 0.75 + 0.25 * blink), HORIZONTAL_ALIGNMENT_CENTER, size.x)
	if low:
		y += 32
		UI.outlined(c, Vector2(0, y), "巨獸快撐不住了！回牠身邊清怪", 26, Color(1.0, 0.35 + 0.2 * blink, 0.3), HORIZONTAL_ALIGNMENT_CENTER, size.x)
	# 頭目出現的瞬間講一次
	if boss == null:
		boss_at = -1
	elif boss_at < 0:
		boss_at = Time.get_ticks_msec()
	if boss != null and Time.get_ticks_msec() - boss_at < BOSS_NOTE * 1000.0:
		var fade := clampf((BOSS_NOTE - (Time.get_ticks_msec() - boss_at) / 1000.0) / 0.6, 0.0, 1.0)
		y += 44
		UI.outlined(c, Vector2(0, y), "頭目%s出現了！" % boss.kind, 38, Color(1.0, 0.4, 0.35, fade), HORIZONTAL_ALIGNMENT_CENTER, size.x)
		y += 28
		UI.outlined(c, Vector2(0, y), "打倒牠，天才會亮", 20, Color(UI.INK, fade), HORIZONTAL_ALIGNMENT_CENTER, size.x)
	if sim.alert_t > 0.0:  # 夜晚事件 (包圍、衝鋒隊)
		var fade := clampf(sim.alert_t / 0.5, 0.0, 1.0)
		y += 48
		UI.outlined(c, Vector2(0, y), sim.alert, 40, Color(1.0, 0.45, 0.4, fade), HORIZONTAL_ALIGNMENT_CENTER, size.x)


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
		return v.clamp(map.position + Vector2(4, 4), map.end - Vector2(4, 4))
	for cr in sim.crystals:
		c.draw_rect(Rect2(to_map.call(cr.pos) - Vector2(1.5, 1.5), Vector2(3, 3)), UI.FOOD)
	for chest in sim.chests:
		c.draw_rect(Rect2(to_map.call(chest) - Vector2(4, 4), Vector2(8, 8)), UI.BRIGHT, false, 2.0)  # 空心框, 和實心的精英分開
	if not sim.trapped.is_empty():  # D-018 提議中: 可以救的人
		c.draw_circle(to_map.call(sim.trapped.pos), 4.5, Color("7fe0ff"))
	if sim.captor != null:
		c.draw_circle(to_map.call(sim.captor.pos), 4.5, Color("7fe0ff"))
	var center := map.get_center()  # 怪最多: 不經過 to_map, 同一個算式直接寫在迴圈裡
	var low := map.position + Vector2(4, 4)
	var high := map.end - Vector2(4, 4)
	var beast := sim.beast
	for e in sim.enemies:
		var dot := 4.0 if D.ENEMIES[e.kind].get("boss", false) else 2.5 if e.elite else 1.0
		var at: Vector2 = ((e.pos - beast) / span * map.size + center).clamp(low, high)
		c.draw_rect(Rect2(at - Vector2(dot, dot), Vector2(dot, dot) * 2), UI.BRIGHT if e.elite else UI.BAD)
	for item in sim.pickups:  # 地上道具
		c.draw_circle(to_map.call(item.pos), 2.0, Color.WHITE)
	c.draw_circle(to_map.call(sim.beast), 6, UI.BEAST)
	c.draw_circle(to_map.call(sim.hero), 3.5, UI.HP)
	for who in range(1, sim.party()):
		c.draw_circle(to_map.call(sim.mates[who - 1].hero), 3.5, Draw.PLAYER_COLORS[who])


# 下方中間：站在塔位上時的蓋塔列。空塔位列出六種塔 (按鍵、價格、買不買得起、和身上武器有沒有共鳴); 有塔就寫升級要多少。回傳這一塊的上緣 y
static func build_bar(g: Game, slot: int, bottom: float) -> float:
	var c := g.hud
	var sim := g.sim
	var t: Sim.Tower = sim.tower_at(slot)
	var w := 612.0
	var x := g.split.pane(g, 0).get_center().x - w / 2  # 2 人分割畫面時放在 1P 那一半的中間 (view/split.gd)
	var pads := not Input.get_connected_joypads().is_empty() and sim.party() == 1
	if t != null:
		var box := Rect2(x, bottom - 76, w, 76)
		UI.panel(c, box)
		var top: bool = t.lv >= D.TOWER_MAX_LV
		UI.icon(c, t.kind, box.position + Vector2(12, 12), 52, UI.BRIGHT if top else UI.BRONZE, top)
		var tx := box.position.x + 76
		var name: String = D.TOWER_EVOLVED[t.kind][0] if top else "%s Lv%d" % [t.kind, t.lv]
		UI.label(c, Vector2(tx, box.position.y + 28), name, 20, UI.BRIGHT if top else UI.INK)
		var nx := tx + UI.font().get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 14
		if top:
			UI.label(c, Vector2(nx, box.position.y + 27), "滿級：" + D.TOWER_EVOLVED[t.kind][1], 15, UI.DIM)
		else:
			var cost := sim.upgrade_cost(t)
			var can := sim.stored >= cost
			var what := "進化成%s（%s）" % D.TOWER_EVOLVED[t.kind] if t.lv + 1 >= D.TOWER_MAX_LV else "升級"
			UI.label(c, Vector2(nx, box.position.y + 27), "按 1～6 %s，花 %d 養分%s" % [what, cost, "" if can else "（還差 %d）" % (cost - sim.stored)], 15, UI.INK if can else UI.BAD)
		var has := Resonance.weapon_level(sim, t.kind) > 0
		UI.label(c, Vector2(tx, box.position.y + 56), "◆ 和%s共鳴%s" % ["、".join(D.RESONANCE[t.kind]), "：你有，待在金色圈裡互相加強" if has else "（你還沒有這些武器）"], 14, UI.BRIGHT if has else UI.DIM)
		return box.position.y - 8

	var box := Rect2(x, bottom - 106, w, 106)
	UI.panel(c, box)
	UI.label(c, box.position + Vector2(14, 22), "空塔位：按數字鍵蓋塔", 15, UI.GOLD)
	orb(c, Vector2(box.end.x - 118, box.position.y + 16), 5.0)
	UI.label(c, Vector2(box.end.x - 108, box.position.y + 22), "背上養分 %d" % sim.stored, 15, UI.BRIGHT)
	var any := false
	for i in BUILD_KEYS.size():
		var kind: String = BUILD_KEYS[i]
		var cost: int = D.TOWERS[kind].cost
		var can := sim.stored >= cost
		var tuned := false  # 身上有和這種塔共鳴的武器
		for wpn in sim.weapons:
			tuned = tuned or D.RESONANCE.get(kind, []).has(wpn)
		any = any or tuned
		var cell := Rect2(box.position.x + 10 + i * 99, box.position.y + 30, 96, 66)
		c.draw_rect(cell, Color("1d1826"))
		UI.icon(c, kind, cell.position + Vector2(5, 5), 34, UI.LINE)
		UI.label(c, cell.position + Vector2(44, 19), kind, 14, UI.INK)
		orb(c, cell.position + Vector2(49, 31), 4.0)
		UI.label(c, cell.position + Vector2(57, 36), str(cost), 14, UI.BRIGHT if can else UI.BAD)
		UI.label(c, cell.position + Vector2(6, 59), "按 %d" % (i + 1) + ("／" + BUILD_PADS[i] if pads else ""), 13, UI.GOLD)
		if tuned:
			UI.label(c, cell.position + Vector2(0, 59), "◆ 共鳴", 13, UI.BRIGHT, HORIZONTAL_ALIGNMENT_RIGHT, cell.size.x - 6)
		if not can:  # 買不起: 整格壓暗
			c.draw_rect(cell, Color(UI.BG, 0.55))
		UI.frame(c, cell, UI.BRIGHT if tuned and can else UI.LINE)
	if any:
		UI.label(c, box.position + Vector2(0, 22), "◆ = 和你的武器共鳴", 13, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER, w)
	return box.position.y - 8


# 左下：倒下、隊友的塔位、蓋塔失敗的原因
static func lines(c: Control, text: String, warn: bool, bar_left: float) -> void:
	if text == "":
		return
	var rows := text.split("\n")
	var w := 0.0
	for row in rows:
		w = maxf(w, UI.font().get_string_size(row, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x)
	var box := Rect2(10, c.size.y - 10 - (14 + 21 * rows.size()), w + 24, 14 + 21 * rows.size())
	if box.end.x > bar_left:  # 會壓到蓋塔列: 往上移
		box.position.y -= 116
	UI.panel(c, box, UI.BAD if warn else UI.BRONZE)
	for i in rows.size():
		UI.label(c, box.position + Vector2(12, 23 + 21 * i), rows[i], 15, UI.INK)


# 下方中間：新手提示 (view/tips.gd)。淡入淡出, 不擋操作
static func tip(g: Game, bottom: float) -> void:
	var text: String = g.tips.text()
	if text == "" or g.sim.state != "play":
		return
	var c := g.hud
	var fade := clampf(minf(g.tips.left, Tips.SHOW - g.tips.left) / 0.4, 0.0, 1.0)
	var tw := UI.font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	var box := Rect2(c.size.x / 2 - tw / 2 - 52, bottom - 46, tw + 72, 40)
	c.draw_rect(box, Color(UI.BG, 0.9 * fade))
	UI.frame(c, box, Color(UI.BRIGHT, fade))
	c.draw_rect(Rect2(box.position, Vector2(40, box.size.y)), Color(UI.BRIGHT, fade))
	UI.label(c, box.position + Vector2(0, 26), "提示", 15, Color(UI.WELL, fade), HORIZONTAL_ALIGNMENT_CENTER, 40)
	UI.label(c, box.position + Vector2(52, 27), text, 18, Color(UI.INK, fade))


# 多人升級 (D-019 提議中): 有選項在等的人, 角色右上方跟著一個小框, 邊打邊用自己的鍵選, 遊戲不暫停
const PICK_KEYS := [["Z", "X", "C", "V"], [",", ".", "/", "右Shift"], ["A", "B", "X", "Y"], ["A", "B", "X", "Y"]]


static func offers(g: Game) -> void:
	var sim := g.sim
	if sim.party() == 1:
		return
	var c := g.hud
	var taken: Array[Rect2] = [Rect2(0, 0, 352, 240), Rect2(c.size.x - 314, 0, 314, 14 + 86 * sim.mates.size())]  # 已經有東西的地方: 左上面板、右上隊友、前面幾個人的小框
	for who in sim.party():
		var opts := sim.offer(who)
		if opts.is_empty():
			continue
		var keys: Array = PICK_KEYS[who]
		var rows: Array = []  # [按鍵, 名字, 新的還是升到幾級]
		sim.swap(who)
		for i in opts.size():
			var id: String = opts[i]
			var tag := ""
			if not D.SNACKS.has(id):
				var lv: int = sim.weapons.get(id, 0) if D.WEAPONS.has(id) else sim.passives.get(id, 0)
				tag = "新" if lv == 0 else "Lv%d" % (lv + 1)
			rows.append([keys[i], id, tag])
		if sim.rerolls > 0 and not opts.all(func(x: String) -> bool: return D.SNACKS.has(x)):
			rows.append([keys[3], "", "重抽（%d）" % sim.rerolls])
		sim.swap(who)
		var more: int = sim.owed[who] - 1
		var title := "%dP 升級" % (who + 1) + ("（再 %d 次）" % more if more > 0 else "")
		var color: Color = Draw.PLAYER_COLORS[who]
		var box := Rect2(Vector2.ZERO, Vector2(176, 28 + 22 * rows.size()))
		var at: Vector2 = g.split.to_screen(g, sim.hero if who == 0 else sim.mates[who - 1].hero, who)  # 世界座標 → 畫面座標 (多人時鏡頭會拉遠; 2 人分割畫面時照自己那一半的鏡頭)
		var area: Rect2 = g.split.pane(g, who)  # 小框留在自己那一半裡面
		box.position = (at + Vector2(20, -box.size.y - 26)).clamp(area.position + Vector2(4, 12), area.end - box.size - Vector2(4, 4)).round()
		for i in 2:  # 大家站在一起時小框會疊住: 往下排開 (排兩輪, 挪開後可能又碰到另一個)
			for other in taken:
				if box.intersects(other):
					box.position.y = minf(other.end.y + 4.0, c.size.y - box.size.y - 4.0)
		taken.append(box)
		c.draw_rect(box, Color(UI.BG, 0.88))
		UI.frame(c, box, color, 2.0)
		UI.label(c, box.position + Vector2(8, 18), title, 13, color)
		for i in rows.size():
			var row: Array = rows[i]
			var ry := box.position.y + 26 + 22 * i
			UI.label(c, Vector2(box.position.x + 8, ry + 15), row[0], 13, color)
			var tx := box.position.x + 8 + maxf(22.0, UI.font().get_string_size(row[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 8.0)
			if row[1] != "":
				UI.icon(c, row[1], Vector2(tx, ry), 20, UI.LINE)
				UI.label(c, Vector2(tx + 25, ry + 15), row[1], 13, UI.INK)
				UI.label(c, Vector2(box.position.x, ry + 15), row[2], 13, UI.BRIGHT if row[2] == "新" else UI.DIM, HORIZONTAL_ALIGNMENT_RIGHT, box.size.x - 8)
			else:
				UI.label(c, Vector2(tx, ry + 15), row[2], 13, UI.DIM)
