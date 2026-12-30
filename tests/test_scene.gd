extends SceneTree
# 場景測試: godot --headless --path . -s tests/test_scene.gd
# 用真的 main.tscn (game.gd + 選單 + 城鎮 + 繪圖) 把遊戲從城鎮玩到結算再回城鎮, 中間只要有任何腳本錯誤就算失敗。
# tests/run_tests.gd 測的是 sim 和 logic 的規則; 這裡抓的是「規則沒錯, 但接到畫面、選單、存檔時出錯」:
# 例如選單頁用到不存在的欄位、繪圖程式打錯字、壞掉的存檔讓城鎮打不開、暫停時時間還在走。
# 無頭模式沒有畫面, 但 _draw 照樣會跑, 所以 view/ 裡的腳本錯誤也抓得到 (畫得好不好看要自己開遊戲看)。
# 存檔寫在 user://_test_scene.cfg, 不會動到玩家的存檔。

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Meta := preload("res://logic/meta.gd")
const Bot := preload("res://tests/bot.gd")
const Cinema := preload("res://view/cinema.gd")
const Night := preload("res://view/night.gd")

const SAVE := "user://_test_scene.cfg"
const DT := 1.0 / 30.0

var failed := 0
var g: Node  # game.gd
var catcher := Catcher.new()


# 接住 Godot 印出來的錯誤 (腳本錯誤和引擎錯誤), 測試才知道畫面程式有沒有出事
class Catcher extends Logger:
	var errors: Array[String] = []

	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array) -> void:
		if error_type == ERROR_TYPE_WARNING:
			return
		errors.append("%s:%d %s: %s %s" % [file, line, function, code, rationale])


# 野外的東西排一次就記著重複用 (view/draw.gd 的 decor): 樹倒的那一刻要重排, 換成樹樁, 也不能再記成可以砍的樹
func decor_checks() -> void:
	var view := load("res://view/draw.gd")
	await frames(2)
	check(not view.stands.is_empty(), "王國平原的開頭看得到森林")
	if view.stands.is_empty():
		return
	var k := view.stands.keys()[0] as Vector2i
	g.sim.cut[k] = 1.0
	await frames(2)
	check(g.sim.woods.has(k), "砍到一半的樹還站著")
	g.sim.cut[k] = 0.0
	g.sim.woods.erase(k)
	await frames(2)
	check(not g.sim.woods.has(k) and not view.stands.has(k), "樹倒了馬上換成樹樁, 不會一直站著")
	g.sim.cut.erase(k)


func check(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", what)


# 到目前為止不該有任何錯誤; allow: 這一段預期會出現的錯誤訊息片段 (例如故意餵壞掉的存檔)
func no_errors(where: String, allow := "") -> void:
	var bad := catcher.errors.filter(func(e: String) -> bool: return allow == "" or not e.contains(allow))
	check(bad.is_empty(), "%s: 不該有腳本錯誤, 卻有 %d 個, 第一個: %s" % [where, bad.size(), bad[0] if not bad.is_empty() else ""])
	catcher.errors.clear()


func frames(n: int) -> void:
	for i in n:
		await process_frame


func boot() -> void:
	g = load("res://main.tscn").instantiate()
	g.save_path = SAVE
	g.tips.keep = false  # 新手提示 (view/tips.gd) 跟著 save_path 讀寫: 測試裡不寫回去
	root.add_child(g)
	await frames(3)
	check(g.tips.path == SAVE, "新手提示讀寫的是這次用的存檔 (%s), 不是玩家的" % g.tips.path)


func reboot() -> void:
	root.remove_child(g)
	g.free()
	await boot()


func page() -> String:
	return g.main_menu.current if g.main_menu.visible else "town" if g.town.visible else "play" if g.started else "?"


# 按下畫面上看得到、文字含 label 的按鈕
func press(node: Node, label: String) -> bool:
	for b: Button in node.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and (b.text.contains(label) or b.tooltip_text.contains(label)):
			if not b.disabled:
				b.pressed.emit()
			return not b.disabled
	return false


func key(code: int) -> void:
	for down in [true, false]:
		var ev := InputEventKey.new()
		ev.physical_keycode = code
		ev.keycode = code
		ev.pressed = down
		Input.parse_input_event(ev)
		await frames(2)


# 每個選單頁都打開一次 (包含還沒開放的), 畫一幀
func tour_pages() -> void:
	for id in g.main_menu.pages:
		if id in ["levelup", "loot", "result", "parts", "route"]:
			continue  # 這幾頁要有戰鬥中的資料, 在 play() 裡測
		g.main_menu.visible = true
		g.main_menu.show_page(id)
		await frames(2)
	g.main_menu.show_page("main")
	g.main_menu.back()
	await frames(1)


# 每一頁在中文、英文、1 人和 4 人、什麼都解鎖時, 整個框都要在畫面內
func fit_tests() -> void:
	var keep: Dictionary = g.progress.duplicate(true)
	var players: int = g.players
	var screen := Rect2(Vector2.ZERO, g.get_viewport_rect().size)
	for english: bool in [false, true]:
		g.settings.english = english
		g.apply_settings()
		for full: bool in [false, true]:
			g.progress = Meta.clean({"bones": 99999, "wins": 5, "runs": 30, "threat": 3, "rescued": D.NPCS.keys(), "citizens": 9, "unlocked": D.UNLOCKS.keys(), "heroes": D.HEROES.keys()} if full else {})
			g.players = 4 if full else 1
			for id: String in g.main_menu.pages:
				if id in ["levelup", "loot", "result", "parts", "route", "pause"]:
					continue
				g.main_menu.visible = true
				g.main_menu.show_page(id)
				await frames(3)
				var frame: Rect2 = g.main_menu.stack.get_parent().get_global_rect()
				check(screen.encloses(frame), "選單「%s」整個在畫面內 (%s, %s): %s" % [id, "英文" if english else "中文", "全解鎖 4 人" if full else "新存檔 1 人", frame])
	g.settings.english = false
	g.apply_settings()
	g.progress = keep
	g.players = players
	g.main_menu.show_page("main")
	g.main_menu.back()
	g.save_progress()
	await frames(1)


# 開城鎮裡的一頁 (城門、酒館…)。直接叫選單, 不經過城鎮的建築按鈕, 城鎮畫面怎麼改都不影響這個測試
func open_page(id: String) -> void:
	g.main_menu.visible = true
	g.main_menu.show_page(id)
	await indoors()


# 從城鎮走城門出城
func leave_town(hero: String, level: String, map: String, players: int) -> void:
	g.players = players
	await open_page("gate")
	press(g.main_menu, hero)
	press(g.main_menu, level)
	press(g.main_menu, map)
	check(press(g.main_menu, "出城"), "城門有「出城」可以按")
	await frames(1)
	var s: Sim = g.sim
	check(g.started and page() == "play", "出城後開始戰鬥 (在 %s)" % page())
	check(s.hero_kind == hero and s.difficulty == level and s.map == map and s.party() == players, "照城門選的出城: %s %s %s %d 人 (實際 %s %s %s %d 人)" % [hero, level, map, players, s.hero_kind, s.difficulty, s.map, s.party()])


# 升級畫面的抽獎動畫直接跑完, 剛出現的那一下鎖也解開
func settle() -> void:
	g.menu_lock = 0
	for p in g.sim.party():
		g.offer_at[p] = 1
		if page() == "levelup":
			g.main_menu.draft.stop(p)


# 升級和開箱畫面跳出來就照機器人的選法按掉; 多人每個人都選
func answer_menus(bots: Array) -> void:
	var s: Sim = g.sim
	if page() == "levelup":
		settle()
	if page() == "loot":
		g.menu_lock = 0
		g.take_loot()
	elif page() == "parts":
		g.menu_lock = 0
		g.take_part(0 if g.Parts.block(s, s.shelf[0]) == "" else s.shelf.size())
	for p in s.party():
		if not s.offer(p).is_empty():
			s.swap(p)
			var i: int = bots[p].choose(s)
			s.swap(p)
			settle()
			g.choose_for(p, i)


# 每一步之後都該成立的事 (和 tests/test_invariants.gd 互補: 那邊查擊殺和資源, 這邊查數值沒壞、怪沒跑丟、數量沒爆)
func sim_problem(s: Sim) -> String:
	if not s.hero.is_finite() or not s.beast.is_finite() or is_nan(s.hero_hp) or is_nan(s.beast_hp) or is_nan(s.clock):
		return "英雄或巨獸的數值不是有效數字"
	if s.hero_hp > s.hero_max + 0.01 or s.beast_hp > s.beast_max + 0.01:
		return "血量超過上限"
	if s.enemies.size() > D.ENEMY_CAP + 20:  # 精英、頭目、擄人怪不受上限限制, 留一點空間
		return "同屏 %d 隻怪, 超過上限 %d" % [s.enemies.size(), D.ENEMY_CAP]
	for e in s.enemies:
		if not e.pos.is_finite() or is_nan(e.hp) or e.hp <= 0.0:
			return "%s的位置或血量壞了" % e.kind
		if e.kind == "竊食蟲" and e.loot > 0:
			continue  # 偷到養分的竊食蟲會一直往外逃 (每秒 105, 半分鐘多就超過 4000), 不是跑丟; 要不要讓牠逃遠後消失等成員決定
		if e.pos.distance_to(s.beast) > 4000.0:
			return "%s離巨獸 %d 遠" % [e.kind, int(e.pos.distance_to(s.beast))]
	for m in s.mates:
		if not m.hero.is_finite() or is_nan(m.hero_hp) or m.hero_hp > m.hero_max + 0.01:
			return "隊友的數值壞了"
		if m.weapons.size() - m.fused.size() > s.weapon_slots or m.passives.size() > D.PASSIVE_SLOTS:
			return "隊友的武器或被動超過格數"
		for w in m.weapons:
			if m.weapons[w] > D.WEAPON_MAX_LV:
				return "隊友的%s超過滿級" % w
	for w in s.weapons:
		if s.weapons[w] > D.WEAPON_MAX_LV:
			return "%s超過滿級" % w
	if s.weapons.size() - s.fused.size() > s.weapon_slots or s.passives.size() > D.PASSIVE_SLOTS:
		return "武器或被動超過格數"
	if s.stored < 0 or s.carried < 0 or s.xp < 0 or s.day < 1 or s.day > D.NIGHTS_TO_WIN:
		return "資源或天數超出範圍"
	return ""


# 用機器人把現在這局玩到 until 秒或分出勝負。大部分的步數直接推 sim (快), 每 every 步讓真的 _process 和繪圖跑一幀
func play(until: float, every := 20, knock_down := false) -> void:
	var s: Sim = g.sim
	var bots: Array = []
	for p in s.party():
		bots.append(Bot.new())
	var t := 0.0
	var steps := 0
	var waited := 0  # 連續幾幀卡在暫停 (升級或開箱畫面沒被處理掉)
	var problem := ""
	var seen := {}
	while s.state == "play" and t < until and waited < 200:
		answer_menus(bots)
		if s.paused():
			waited += 1
			await process_frame
			continue
		waited = 0
		for p in range(1, s.party()):
			s.swap(p)
			var dir: Vector2 = bots[p].move(s)
			s.swap(p)
			s.mate_moves[p - 1] = dir
		var clock := s.clock
		var rest := s.rest
		var phase := [s.day, s.night]
		s.step(DT, bots[0].move(s))
		t += DT
		steps += 1
		if problem == "":
			problem = sim_problem(s)
			if problem == "" and s.state == "play" and not s.paused() and phase == [s.day, s.night] and s.clock >= clock and clock > 5.0 and not (s.rest < rest):  # 休整時時鐘停著 (D-038)
				problem = "時間沒有前進"
			if problem != "":
				problem += " (第 %d 秒)" % int(t)
		for e in s.enemies:
			seen[e.kind] = true
		if knock_down and steps % 900 == 450:  # 多人: 輪流讓一位隊友倒下
			var m: Dictionary = s.mates[(steps / 900) % s.mates.size()]
			m.hero_hp = 0.0
		g.take_events()
		if steps % every == 0:
			await process_frame
	check(waited < 200, "升級或開箱畫面卡住出不來 (在 %s, 選項 %s, 寶箱 %s)" % [page(), s.picks, s.loot])
	check(problem == "", "戰鬥中的不變量: %s" % problem)
	await frames(3)
	print("  %s %s %s %d 人: %s 第 %d 天, %d 秒, 等級 %d, 擊殺 %d, 遇過 %d 種怪" % [s.hero_kind, s.map, s.difficulty, s.party(), s.state, s.day, int(t), s.level, s.kills, seen.size()])


# 等到 ok 成立, 最多等 3 秒
func wait_for(ok: Callable) -> void:
	var until := Time.get_ticks_msec() + 3000
	while not ok.call() and Time.get_ticks_msec() < until:
		await process_frame


# 2 人: 靠近共用一個畫面 (不拉遠), 走遠先拉遠, 再遠用斜線分成兩塊各跟各的, 誰在哪一側畫面就在哪一側; 1、3、4 人不分割 (view/split.gd)
func split_checks(players: int) -> void:
	var s: Sim = g.sim
	var sp = g.split
	if players != 2:
		check(not sp.active() and not sp.shown.visible and sp.view.render_target_update_mode == SubViewport.UPDATE_DISABLED, "%d 人: 不走分割畫面" % players)
		return
	var size: Vector2 = g.get_viewport_rect().size
	var mate: Dictionary = s.mates[0]
	s.hero = s.beast + Vector2(-100, 140)
	mate.hero = s.hero + Vector2(200, 0)
	await wait_for(func() -> bool: return not sp.active() and g.camera.position.distance_to((s.hero + mate.hero) / 2.0) < 3.0)
	check(not sp.active() and not sp.shown.visible, "2 人靠近: 共用一個畫面")
	check(g.camera.zoom == Vector2.ONE and g.camera.position.distance_to((s.hero + mate.hero) / 2.0) < 3.0, "2 人靠近: 鏡頭在兩人中間, 不拉遠 (鏡頭 %s 倍率 %s)" % [g.camera.position, g.camera.zoom])
	for gap: Vector2 in [Vector2(1500, 300), Vector2(-1500, -200), Vector2(100, 1400)]:  # 2P 在右、在左、在下
		mate.hero = s.hero + gap
		var want: Vector2 = size / 2.0 + sp.lean(s.hero, mate.hero, size / sp.ZOOM_OUT) * sp.ZOOM_OUT
		await wait_for(func() -> bool: return sp.active() and sp.to_screen(g, mate.hero, 1).distance_to(want) < 3.0)
		await frames(2)
		check(sp.active() and sp.shown.visible and sp.view.render_target_update_mode == SubViewport.UPDATE_ALWAYS, "2 人離遠 %s: 分成兩塊" % gap)
		check(is_equal_approx(g.camera.zoom.x, sp.ZOOM_OUT) and sp.cam.zoom == g.camera.zoom, "2 人離遠 %s: 兩個畫面維持拉遠的倍率 (%s %s)" % [gap, g.camera.zoom, sp.cam.zoom])
		var p1: Vector2 = sp.to_screen(g, s.hero, 0)
		var p2: Vector2 = sp.to_screen(g, mate.hero, 1)
		check((p2 - p1).normalized().dot(gap.normalized()) > 0.85, "2 人離遠 %s: 2P 的畫面在他實際所在的那一側 (%s %s)" % [gap, p1, p2])
		check(sp.sees(g, s.hero, 0) and sp.sees(g, mate.hero, 1) and not sp.sees(g, mate.hero, 0), "2 人離遠 %s: 各自看得到自己, 1P 的畫面裡沒有 2P" % gap)
		check((g.get_viewport().get_canvas_transform() * s.hero).distance_to(p1) < 3.0, "2 人離遠 %s: 1P 的換算和實際畫面一致" % gap)
		check(sp.eye(g) != g.camera and sp.eye(g).zoom.x < 1.0, "2 人離遠 %s: 「畫面外不畫」的範圍涵蓋兩個畫面" % gap)
		# 受傷的紅邊: 誰受傷就只閃誰那一側
		for who: int in [1, 2, 3]:
			g.fx.hurt_who = who
			g.fx.hurt_t = 0.35
			await frames(1)
			var mat := g.fx.edge.material as ShaderMaterial
			var want_side: float = [-1.0, 1.0, 0.0][who - 1]
			check(g.fx.edge_side() == want_side and mat.get_shader_parameter("side") == want_side and (mat.get_shader_parameter("normal") as Vector2).is_equal_approx(sp.toward()), "2 人離遠 %s: 受傷的是 %s, 紅邊只閃那一側 (side %s, 該是 %s)" % [gap, ["1P", "2P", "兩人"][who - 1], mat.get_shader_parameter("side"), want_side])
		g.fx.hurt_who = 0
		g.fx.hurt_t = 0.0
	mate.hero = s.hero + Vector2(1000, 0)  # 比原本的分割門檻遠一點: 拉遠, 不分割
	await wait_for(func() -> bool: return not sp.active() and g.camera.zoom.x < 0.95)
	check(not sp.active() and g.camera.zoom.x < 0.95 and g.camera.zoom.x >= sp.ZOOM_OUT - 0.001, "2 人走遠一點: 先拉遠, 還是一個畫面 (倍率 %s)" % g.camera.zoom)
	mate.hero = s.hero + Vector2(200, 0)
	await wait_for(func() -> bool: return not sp.active() and g.camera.zoom == Vector2.ONE)
	check(not sp.active() and not sp.shown.visible and sp.eye(g) == g.camera, "2 人再靠近: 合回一個畫面")
	g.fx.hurt_who = 1
	g.fx.hurt_t = 0.35
	await frames(1)
	check(g.fx.edge_side() == 0.0 and (g.fx.edge.material as ShaderMaterial).get_shader_parameter("side") == 0.0, "2 人共用一個畫面: 受傷的紅邊照舊閃整個螢幕")
	g.fx.hurt_who = 0
	g.fx.hurt_t = 0.0
	mate.hero = s.hero + Vector2(60, 0)


# 4 人的夜晚: 畫面上的晶簇都分得到光 (原本光源上限 16, 戰車 + 4 人之後只剩 11 個給晶簇, 有爆炸時更少)
func light_checks() -> void:
	var s: Sim = g.sim
	var keep := [s.night, s.clock, s.crystals.duplicate(), s.hero]
	s.night = true
	s.clock = 30.0
	s.hero = s.beast + Vector2(0, 160)
	for i in s.mates.size():
		s.mates[i].hero = s.hero + Vector2(60 * (i + 1), 0)
	s.crystals.clear()
	# 12 個: 實際玩畫面上最多量到 8 個; 巨獸 1 + 英雄 4 + 閃光最多 6 + 晶簇 12 = 23, 不管當下有幾個爆炸都放得進 24 格
	for i in 12:
		s.crystals.append({"pos": s.hero + Vector2(-330 + 60 * i, -220 if i % 2 == 0 else 120), "hp": D.CRYSTAL_HP})
	await wait_for(func() -> bool: return g.camera.position.distance_to(s.hero) < 200.0)
	await frames(2)
	var mat := g.shade.material as ShaderMaterial
	var count: int = mat.get_shader_parameter("count")
	var lights: PackedVector2Array = mat.get_shader_parameter("lights")
	var squash: PackedFloat32Array = mat.get_shader_parameter("squash")
	var to_screen: Transform2D = g.get_viewport().get_canvas_transform()
	var lit := 0  # 一顆一顆對: 只數光源總數的話, 剛好有爆炸的閃光也會湊到數
	for c: Dictionary in s.crystals:
		var spot: Vector2 = to_screen * ((c.pos as Vector2) + Vector2(0, 16))
		for i in count:
			if lights[i].distance_to(spot) < 2.0 and is_equal_approx(squash[i], Night.CRYSTAL_FLAT):
				lit += 1
				break
	var Art := load("res://view/draw.gd")
	var lean := func(sheet: String) -> float:
		return range(90).map(func(k: int) -> float: return Art.wind(g, [0.0, Vector2.ZERO, {"sheet": sheet, "frame": Vector2i(48, 64)}, Color.WHITE, Callable()], k * 0.1)).max()
	var calm: bool = g.settings.calm
	g.settings.calm = false
	var wade := load("res://view/wade.gd")
	var ground := load("res://view/ground.gd")
	if not ground.river_img.is_empty():  # 踩水: 要有水的地圖才量得到
		var mid: float = ground.river_at(s.hero.x)[1]
		var wet := Vector2.INF
		for y in range(200, 620, 10):
			for x in range(-200, 201, 10):
				if wet == Vector2.INF and wade.deep(Vector2(mid + x, ground.last_road + y)) == 1.0:
					wet = Vector2(mid + x, ground.last_road + y)
		check(wet != Vector2.INF, "踩水: 河中間是深的")
		check(wade.deep(Vector2(mid, ground.last_road)) == 0.0, "踩水: 橋上不算水")
		wade.sunk.clear()
		check(wade.sink(g, "t", wet, 20.0, 0.0, 1.0) == 20.0 and wade.waves.size() > 0, "踩水: 深的地方下半身沉下去, 留一圈波紋")
		check(wade.sink(g, "t", Vector2(mid, ground.last_road), 20.0, 0.0, 1.0) == 0.0 and not wade.sunk.has("t"), "踩水: 上岸就全身露出來")
	else:
		print("踩水: 這張地圖沒有水, 沒量")
	var alive := load("res://view/alive.gd")  # 世界有反應: 草、痕跡、鳥
	var grass: Vector2 = s.hero + Vector2(14, 16)
	alive.walk(g, 0.0)
	check(alive.lean(grass, grass.y) >= 1.0 and alive.lean(grass - Vector2(28, 0), grass.y) <= -1.0, "腳邊的草往兩旁倒")
	check(alive.lean(grass + Vector2(5000, 0), grass.y) == 0.0, "離人遠的草不動")
	alive.marks.clear()
	for k in 60:
		alive.mark(Vector2(k * 100.0, ground.last_road), 60.0, false, 0.0)
	check(alive.marks.size() <= alive.MOST and alive.marks.size() > 20, "焦黑的痕跡最多 %d 塊" % alive.MOST)
	var some: int = alive.marks.size()
	alive.mark(alive.marks[-1][0] + Vector2(5, 0), 60.0, false, 0.0)
	check(alive.marks.size() == some, "同一個地方再炸一次不會疊成兩塊")
	alive.marks.clear()
	check(range(40).any(func(k: int) -> bool: return alive.flock(g, k).size() >= 3) and range(40).all(func(k: int) -> bool: return alive.flock(g, k).size() <= 5), "鳥一群最多 5 隻")
	check(alive.scare(g, s.hero + Vector2(60, 16), false) != Vector2.INF and alive.scare(g, s.beast + Vector2(3000, 0), false) == Vector2.INF and alive.scare(g, s.beast + Vector2(3000, 0), true) != Vector2.INF, "人靠近或備戰開始, 鳥才飛走")
	var night := load("res://view/night.gd")  # 天亮的薄霧、停車時的營火
	check(night.mist_at(0.0) == 0.0 and night.mist_at(2.0) == 1.0 and night.mist_at(night.MIST) == 0.0, "天亮的薄霧: 浮起來再散掉")
	var kept := [s.night, s.clock, s.rest, s.riders.duplicate()]
	s.night = false
	s.clock = 0.0
	s.rest = 5.0
	s.riders.assign(["獵戶", "遊民", "老兵", "士兵", "藥師"])
	alive.camp_at = s.beast + Vector2(170, 230)
	alive.glow = 1.0
	alive.camp(g)
	check(not load("res://view/sprites.gd").on or alive.off(g) == 4 and g.Draw.tall.has("camp3") and not g.Draw.tall.has("camp4"), "停車時最多 4 個救回來的人圍著營火")
	s.rest = 0.0
	alive.glow = 0.0
	alive.camp(g)
	check(alive.off(g) == 0, "出發後營火收起來, 人回到車上")
	s.night = kept[0]
	s.clock = kept[1]
	s.rest = kept[2]
	s.riders.assign(kept[3])
	check(lean.call("v2_tree_m") >= 1.0 and lean.call("v2_stump_tree_m") == 0.0, "2.5D 的風: 樹會被推, 樹樁不會")
	g.settings.calm = true
	check(lean.call("v2_tree_m") == 0.0, "開了「減少閃光」: 樹不跟著風動")
	g.settings.calm = calm
	if g.stage != null and g.stage.awake:
		var eye = g.stage.eyes[0]
		var sizes := [0.7, 0.77, 0.73, 0.85, 0.77].map(func(zoom: float) -> int:
			eye.look(Vector2.ZERO, Vector2(1280, 800), zoom)
			return eye.view.size.x)
		check(sizes[1] == sizes[0] and sizes[2] == sizes[0] and sizes[3] < sizes[0] and sizes[4] == sizes[3], "2.5D: 鏡頭在換圖的分界來回時不會一直重開 (%s)" % [sizes])
	if g.stage != null and g.stage.awake:  # 夜裡火光外面只剩剪影的只有怪
		var bug := Sim.Enemy.new()
		bug.kind = "爬行者"
		bug.pos = s.hero + Vector2(80, 0)
		s.enemies.append(bug)
		await frames(3)
		var sheets: Dictionary = load("res://view/sprites.gd").textures
		var shy := func(sheet: String) -> bool:
			return g.stage.seats[sheets[sheet]].batch.lit.material_override.get_shader_parameter("shy") == g.stage.SHY
		var others: Array = sheets.keys().filter(func(id: String) -> bool: return g.stage.seats.has(sheets[id]) and not id.begins_with("v2_enemy") and not id.begins_with("v2_boss"))
		check(shy.call(load("res://view/sprites.gd").ENEMIES["爬行者"].sheet) and not others.is_empty() and not others.any(shy), "2.5D 的夜晚: 火光外只剩剪影的只有怪 (別的 %d 種照舊)" % others.size())
		s.enemies.erase(bug)
	if g.stage != null and g.stage.awake:  # 2.5D 開著 (有畫面時才會): 燈在 view/stage.gd
		lit = 0
		for c: Dictionary in s.crystals:
			lit += int(g.stage.glows.any(func(l: Array) -> bool: return l[0] == (c.pos as Vector2) + Vector2(0, 20)))
		var gems := s.gems.duplicate()
		var chests := s.chests.duplicate()
		s.chests.assign([s.hero + Vector2(-270, 60)])
		s.gems.assign([s.hero + Vector2(-240, 0), s.hero + Vector2(-300, 0)])
		await frames(2)
		check(g.stage.sheen_n >= 2, "2.5D 的夜晚: 地上的經驗自己發光 (%d 片光斑)" % g.stage.sheen_n)
		check(g.stage.glows.any(func(l: Array) -> bool: return l[0] == s.chests[0] + Vector2(0, 26)), "2.5D 的夜晚: 寶箱旁邊有光")
		s.gems.assign(gems)
		s.chests.assign(chests)
	check(lit == 12 and count <= Night.LIGHTS, "4 人的夜晚: 畫面上 12 個晶簇每一個都有光 (有光的 %d 個, 光源共 %d 個)" % [lit, count])
	s.night = keep[0]
	s.clock = keep[1]
	s.crystals.assign(keep[2])
	s.hero = keep[3]
	await frames(2)


# 聲音: 隊友復活也有復活的聲音 (原本只有 1P 有); 剛換曲就要安靜時, 音樂直接淡出, 不會先變大聲
func hitstop_checks() -> void:  # 打擊停頓: 精英死 (寶箱變多) 放慢一下; 關掉畫面震動就不放慢
	var s: Sim = g.sim
	var keep: int = g.settings.shake
	for on in [true, false]:
		g.settings.shake = 100 if on else 0
		g.hitstop = 0.0
		g.take_events()
		s.chests.append(s.hero)
		g.take_events()
		check((g.hitstop > 0.0) == on, "精英死掉的打擊停頓: 畫面震動%s時%s" % ["開" if on else "關", "有" if on else "沒有"])
		s.chests.pop_back()
		g.take_events()
	g.hitstop = 0.0
	g.settings.shake = keep


func sound_checks() -> void:
	var s: Sim = g.sim
	var mate: Dictionary = s.mates[0]
	mate.hero_hp = 0.0
	mate.down = 0.3
	await frames(3)
	g.last_played.erase("revive")
	await wait_for(func() -> bool: return mate.down <= 0.0)
	await frames(2)
	check(mate.down <= 0.0 and g.last_played.has("revive"), "2 人: 隊友復活有復活的聲音")
	var music: Node = g.music
	if music.streams.has("day") and music.streams.has("night"):
		var keep := [music.live, music.on_air.duplicate(), music.gain.duplicate()]
		music.live = 0
		music.on_air = ["day", ""]
		music.gain = [1.0, 0.0]
		music.tick(0.0, "night", true)  # 白天曲換夜晚曲
		music.tick(0.5, "night", true)  # 換到一半 (夜晚曲淡入到 1/3) 就結算: 要安靜了
		var at_cut: float = music.gain[music.live]
		var quiet_at := -1.0
		for i in 30:
			music.tick(0.1, "", true)
			if quiet_at < 0.0 and music.gain[0] <= 0.0 and music.gain[1] <= 0.0:
				quiet_at = 0.1 * (i + 1)
		check(music.live == 1 and at_cut < 0.4 and music.gain[1] <= 0.0 and quiet_at > 0.0 and quiet_at <= 1.1, "剛換曲就要安靜: 新的那首直接淡出, 不會先淡入到最大聲 (%.1f 秒後全靜, 該在 1.1 秒內)" % quiet_at)
		for p: AudioStreamPlayer in music.players:
			p.stop()
		music.live = keep[0]
		music.on_air = ["", ""]
		music.gain = [0.0, 0.0]
		var own := AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))
		music.tick(0.0, "night", true, 0.4)
		music.tick(10.0, "night", true, 0.4)  # 夜曲淡入完了, 音量也降到底
		var low := AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music%d" % music.live))
		music.tick(0.1, "night", true, 0.9)
		var step: float = music.level - 0.4
		music.tick(10.0, "night", true, 0.9)  # 怪圍上來: 淡入完之後照樣會變大聲
		var high := AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music%d" % music.live))
		check(absf(low - linear_to_db(0.4)) < 0.1 and absf(high - linear_to_db(0.9)) < 0.1 and step > 0.0 and step < 0.05, "夜曲淡入完後音量跟著戰況慢慢變 (%.1f 到 %.1f dB, 0.1 秒只變 %.3f)" % [low, high, step])
		music.tick(0.1, "", true)
		check(music.level == 0.9, "要安靜時照現在的音量淡出, 不會先變大聲")
		check(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")) == own, "戰況只動曲子自己的音量, 玩家設定的音樂音量不變")
		for p: AudioStreamPlayer in music.players:
			p.stop()
		music.live = keep[0]
		music.on_air = ["", ""]
		music.gain = [0.0, 0.0]
		music.level = 1.0
	for id: String in ["hit", "hit_shell", "hit_big"]:  # 三種受擊聲共用間隔: 剛播過其中一種, 另外兩種馬上來都不播
		g.last_played.clear()
		for p: AudioStreamPlayer in g.speakers:  # 前一輪的受擊聲還在響, 會先碰到「同時最多 2 個」
			p.stop()
		g.play(id)
		var at: float = g.last_played.get("hit", -1.0)
		var before: int = g.speaker_at.count(at)
		for other: String in ["hit", "hit_shell", "hit_big"]:
			g.play(other)
		check(at >= 0.0 and before >= 1 and g.last_played.hit == at and g.speaker_at.count(at) == before, "剛播過 %s: 其他受擊聲不會馬上疊上去" % id)
	for p: AudioStreamPlayer in g.speakers:
		p.stop()
	for id: String in ["hit", "hit_shell", "hit_big"]:  # 間隔都過了, 同時還是最多 2 個 (三種合起來算)
		g.last_played.clear()
		g.play(id)
	check(g.playing_count() == 2 and not g.last_played.has("hit"), "三種受擊聲合起來同時最多響 2 個 (現在 %d 個)" % g.playing_count())
	s.clear_events()
	s.hits = [[Vector2.ZERO, 1.0, "hit"], [Vector2.ZERO, 1.0, "hit_shell"]]
	check(g.hit_voice() == "hit_shell", "同一幀打到軟的和硬殼的: 播硬殼的")
	s.clear_events()
	no_errors("聲音")


# 狀態剛好在邊界的時候: 上一局的東西不要帶進新的一局、選項換掉或剛看得到時先鎖一下
func calm_run(players: int) -> Sim:
	g.players = players
	g.start_run()
	await frames(2)
	var s: Sim = g.sim
	s.wave_cd = 999.0
	s.spawn_cd = 999.0
	s.fill_cd = 999.0
	s.elite_done = true
	s.enemies.clear()
	return s


func edge_state_tests() -> void:
	var s := await calm_run(1)
	g.bitten_at = Time.get_ticks_msec() / 1000.0  # 上一局最後一刻戰車被咬, 還有蓋塔失敗的字
	g.note_until = Time.get_ticks_msec() + 5000
	g.start_run()  # 結算頁一解鎖就按「再來一局」
	await frames(2)
	check(Time.get_ticks_msec() / 1000.0 - g.bitten_at > 5.0 and g.note_until == 0, "新的一局不帶上一局「戰車被咬」的閃紅和蓋塔失敗的字")
	# 4 人拉遠的鏡頭 → 回城 → 1 人出城: 一開場就是 1 人的遠近
	s = await calm_run(4)
	s.mates[0].hero = s.hero + Vector2(-300, -900)
	s.mates[1].hero = s.hero + Vector2(300, 900)
	await frames(30)
	var far: float = g.camera.zoom.x
	g.pause_run()
	g.quit_run()
	await frames(3)
	s = await calm_run(1)
	var first: float = g.camera.zoom.x
	await frames(60)
	var want: float = g.camera.zoom.x  # 停下來以後 1 人該有的遠近
	check(far < want - 0.2 and absf(first - want) < 0.02, "4 人拉遠 (%.2f) 後開 1 人的新局, 鏡頭一開場就是 %.2f (實際 %.2f)" % [far, want, first])
	# 單人: 升級和寶箱同一步, 開箱頁收下後馬上再按一次 1, 不會順便選走還沒看到的升級卡
	s.xp = s.need() - 1
	s.gems.append(s.hero)
	s.chests.append(s.hero)
	var until := Time.get_ticks_msec() + 3000
	while page() != "loot" and Time.get_ticks_msec() < until:
		await process_frame
	var shown: Array = s.picks.duplicate()
	g.menu_lock = 0
	await key(KEY_1)
	await key(KEY_1)
	check(s.loot.is_empty() and shown.size() == 3 and s.picks == shown, "單人升級和開箱同時: 收下後馬上再按 1 不會選走升級卡 (選項 %s → %s)" % [shown, s.picks])
	await wait_for(func() -> bool: return page() == "levelup" and Time.get_ticks_msec() >= maxi(g.menu_lock, g.offer_at[0] + g.PICK_LOCK) and not g.main_menu.draft.rolling(0))
	await key(KEY_1)
	check(s.picks.is_empty() and page() == "play", "單人升級和開箱同時: 等一下再按 1 就選得到 (剩 %s)" % [s.picks])
	g.pause_run()
	g.quit_run()
	await frames(3)
	# 單人站在空塔位上: 按 1 收下寶箱, 手快再按一次 1 不會順便蓋一座箭塔
	s = await calm_run(1)
	s.stored = 9999
	s.hero = s.slot_pos(1)
	s.chests.append(s.hero)
	until = Time.get_ticks_msec() + 3000
	while page() != "loot" and Time.get_ticks_msec() < until:
		await process_frame
	g.menu_lock = 0
	await key(KEY_1)
	await key(KEY_1)
	check(s.loot.is_empty() and s.towers.is_empty(), "站在塔位上收下寶箱後馬上再按 1, 不會多蓋一座塔 (蓋了 %d 座)" % s.towers.size())
	g.pause_run()
	g.quit_run()
	await frames(3)
	# 多人: 1P 選項等著時開寶箱, 選項整組重抽: 換掉的那一刻先鎖一下, 不會選到還沒看到的
	s = await calm_run(2)
	s.level += 1
	await frames(2)
	await wait_for(func() -> bool: return g.offer_at[0] > 0 and Time.get_ticks_msec() >= g.offer_at[0] + g.PICK_LOCK)  # 選項出現時的鎖已經過了
	var before: Array = s.offer(0).duplicate()
	s.chests.append(s.hero)
	until = Time.get_ticks_msec() + 3000
	while s.loot.is_empty() and Time.get_ticks_msec() < until:
		await process_frame
	await frames(1)
	var after: Array = s.offer(0).duplicate()
	g.choose_for(0, 0)
	check(before.size() == 3 and (after == before or s.offer(0) == after), "2 人: 寶箱把升級選項換掉 (%s → %s), 馬上按不會選走新的那組" % [before, after])
	g.pause_run()
	g.quit_run()
	await frames(3)
	no_errors("狀態邊界")


# 結算畫面 → 回城鎮
# D-060 提議中: 天亮先跳車廂件三選一, 再跳選路; 連按不會連下一頁也選走, 也不會多蓋一座塔
func parts_checks() -> void:
	for players in [1, 2]:
		var s := await calm_run(players)
		s.begin_route([D.MAP])
		s.wood = 9  # 裝不起瞭望台
		s.stone = 9
		s.stored = 9999
		s.hero = s.slot_pos(1)
		s.dusk()
		s.dawn()
		s.shelf.assign(["瞭望台", "藥草箱", "鐵皮外殼"])
		await frames(3)
		check(page() == "parts", "%d 人: 天亮先挑車廂件 (在 %s)" % [players, page()])
		await key(KEY_2)
		check(s.parts.is_empty() and page() == "parts", "%d 人: 車廂件剛跳出來的一瞬間不收按鍵" % players)
		g.menu_lock = 0
		await key(KEY_1)
		check(s.parts.is_empty() and page() == "parts", "%d 人: 裝不起的按了沒有用" % players)
		await key(KEY_2)
		await wait_for(func() -> bool: return page() == "route")
		check(not g.Camp.seated() or s.hero.distance_to(g.Camp.fire) < 120.0, "%d 人: 扎營時大家坐在營火旁" % players)
		check(s.parts == ["藥草箱"] and s.wood == 1 and page() == "route" and s.node == 0, "%d 人: 裝好接著選路, 連按不會連路也選走 (%s, 在 %s)" % [players, s.parts, page()])
		g.menu_lock = 0
		await key(KEY_UP)
		check(g.main_menu.route_focus in s.fork, "%d 人: 還沒選時按上也會選到一站" % players)
		var stops: Array = g.main_menu.pages["route"].get_children()
		var hit := stops.size() == s.fork.size()
		for i in stops.size():
			for j in stops.size():
				hit = hit and stops[j]._has_point(g.camp_scene.at(s.fork[i]) - stops[j].position) == (i == j)
		check(hit, "%d 人: 每個圓章的中心只點得到自己那一站" % players)
		await key(KEY_1)
		await key(KEY_1)
		await wait_for(func() -> bool: return s.node > 0)
		check(page() == "play" and s.node > 0 and s.towers.is_empty(), "%d 人: 選完路回到戰鬥, 沒有多蓋一座塔" % players)
		check(g.main_menu.middle.visible or not g.main_menu.visible, "%d 人: 選完路, 別的選單頁照常顯示" % players)
		s.dusk()
		s.dawn()
		s.shelf.assign(["鐵皮外殼", "寒霧箱", "尖刺護板"])
		s.fork = []
		await frames(3)
		g.menu_lock = 0
		await key(KEY_4)
		check(page() == "play" and s.shelf.is_empty() and s.parts.size() == 1 and s.wood == 1, "%d 人: 可以先不裝 (在 %s)" % [players, page()])
		s.dusk()
		s.dawn()
		s.shelf.clear()
		await wait_for(func() -> bool: return g.Camp.seated())
		g.pause_run()
		g.quit_run()
		await frames(3)
		check(page() == "town" and g.Camp.stage == "" and not g.camp_scene.visible, "%d 人: 扎營到一半回城鎮, 營地收乾淨" % players)
		await key(KEY_ESCAPE)
		check(page() == "main", "%d 人: 回城鎮後 Esc 有反應 (在 %s)" % [players, page()])
		g.main_menu.back()
	g.sim.begin_route([D.MAP])  # 走過的站: 中間漏記的照圖補上
	g.sim.node = 4
	g.main_menu.walked()
	check(g.main_menu.trail.size() == 3 and g.main_menu.trail[0] == 0 and g.main_menu.trail[2] == 4, "路線圖: 走過的路接得起來 (%s)" % [g.main_menu.trail])
	no_errors("車廂件三選一")


# 換地圖的路上升級 (出發時收走地上的經驗): 選升級的鍵不能被「按任意鍵走快一點」吃掉, 不然單人會卡死; 過關後的幾秒離開直接看結算
func trip_keys() -> void:
	await leave_town("獵人", "普通", D.MAP, 1)
	var s: Sim = g.sim
	s.begin_route([D.MAP])
	s.dusk()
	s.dawn()
	s.go(0)
	s.shelf.clear()
	s.loot.clear()
	var three: Array[String] = ["力量", "腳程", "磁力"]
	s.picks = three
	await frames(2)
	g.picked_at[0] = -9999
	g.offer_at[0] = -9999
	await key(KEY_SPACE)
	check(s.trip > 0.0 and not s.picks.is_empty() and not s.hurry, "換地圖: 升級等著選時, 別的鍵不算加快")
	settle()  # 整頁三選一的轉盤先停下來、鎖解開 (D-073), 不然第一次按 1 只是停轉
	await key(KEY_1)
	check(s.picks.is_empty() and s.passives.get("力量", 0) == 1, "換地圖: 路上可以選升級")
	await key(KEY_SPACE)
	check(s.hurry, "換地圖: 選完再按任意鍵走快一點")
	s.trip = 0.0
	s.day = D.NIGHTS_TO_WIN
	s.night = true
	s.dawn()
	g.story_end = false
	await frames(2)
	check(s.state == "won" and s.outro > 0.0, "過關: 還在走最後幾秒")
	g.pause_run()
	g.quit_run()
	await back_to_town("過關後的幾秒離開")
	no_errors("換地圖的路上")


func back_to_town(label: String) -> void:
	while g.sim.outro > 0.0:  # 過關後的幾秒 (D-091 提議中) 走完才有結算
		g.sim.step(DT, Vector2.ZERO)
	await frames(3)
	check(page() == "result" and not g.started and g.last_reward >= 0, "%s: 結束後進結算畫面 (在 %s)" % [label, page()])
	var tall: float = g.main_menu.middle.get_child(0).size.y
	check(tall <= g.get_viewport().get_visible_rect().size.y, "%s: 結算頁放得進畫面 (高 %d)" % [label, tall])
	var until := Time.get_ticks_msec() + 3000  # 結算剛跳出來的 0.8 秒按鈕先鎖著 (怕手還按著就跳走)
	var home_ok := false
	while not home_ok and Time.get_ticks_msec() < until:
		await process_frame
		home_ok = press(g.main_menu, "回城鎮")
	check(home_ok, "%s: 結算畫面有「回城鎮」, 鎖一下之後按得下去" % label)
	await frames(2)
	check(page() == "town", "%s: 回到城鎮 (在 %s)" % [label, page()])


func flow_tests() -> void:
	g.settings.sprites = true
	await leave_town("獵人", "普通", D.MAP, 1)
	var s: Sim = g.sim
	s.enemies.clear()
	s.hero = s.slot_pos(0)
	s.stored = 500
	var opts: Array[String] = ["力量", "腳程", "磁力"]
	s.picks = opts
	await frames(2)
	await key(KEY_4)
	check(s.paused() and s.towers.is_empty() and s.stored == 500, "單人升級選項等著選 (遊戲暫停) 時按 4 不會蓋塔 (塔 %d 座, 養分 %d)" % [s.towers.size(), s.stored])
	check(page() == "levelup" and g.main_menu.draft.rolling(0), "升級跳出整頁三選一, 先跑抽獎動畫")
	g.menu_lock = 0
	g.offer_at[0] = 1
	await key(KEY_1)
	check(s.picks.size() == 3 and not g.main_menu.draft.rolling(0), "動畫還在跑就按 1: 先停下來給看, 不會選走")
	settle()
	await key(KEY_1)
	check(s.picks.is_empty() and s.passives.has("力量") and s.towers.is_empty(), "選項在等時按 1 是選升級, 不是蓋塔 (選項 %s, 塔 %d 座)" % [s.picks, s.towers.size()])
	g.picked_at[0] = Time.get_ticks_msec()
	await key(KEY_1)
	check(s.towers.is_empty(), "剛選完升級的一瞬間再按 1, 不會多蓋一座塔")
	g.picked_at[0] = 0
	await key(KEY_1)
	check(s.towers.size() == 1 and s.towers[0].kind == "箭塔", "過了那一瞬間, 按 1 照常蓋箭塔 (塔 %d 座)" % s.towers.size())
	g.fx.rings.clear()
	await key(KEY_1)
	check(s.towers[0].lv == 2 and g.fx.rings.any(func(r) -> bool: return r.tag == "蓋塔"), "升級塔的當下就有金圈 (塔 Lv%d, 圈 %d 個)" % [s.towers[0].lv, g.fx.rings.size()])
	# 暫停時畫面不該一直震、新手提示不該偷偷倒數
	s.quake = 12.0
	g.pause_run()
	await frames(40)
	check(page() == "pause" and s.quake < 12.0, "按 Esc 暫停後震動會停下來 (在 %s, 震動 %.1f)" % [page(), s.quake])
	g.resume_run()
	await frames(2)
	g.tips.showing = "移動"
	g.tips.left = 5.0
	var hp_was := s.beast_hp
	s.picks = opts
	await frames(2)
	s.beast_hp = s.beast_max * 0.1  # 戰車快倒了: 平常心跳聲會一直響
	g.last_played.erase("warn")
	await frames(30)
	check(s.paused() and g.tips.showing == "移動" and is_equal_approx(g.tips.left, 5.0), "單人選升級 (遊戲暫停) 時新手提示不倒數 (剩 %.2f 秒)" % g.tips.left)
	check(not g.last_played.has("warn"), "單人選升級 (遊戲暫停) 時心跳聲不響, 和按暫停一樣")
	settle()
	await key(KEY_2)
	await frames(10)
	check(s.picks.is_empty() and g.tips.left < 5.0, "選完繼續玩, 提示接著倒數 (剩 %.2f 秒)" % g.tips.left)
	check(g.last_played.has("warn"), "選完繼續玩, 戰車還是快倒了: 心跳聲回來")
	s.beast_hp = hp_was
	# 夜裡輸掉 → 結算
	s.night = true
	s.clock = 30.0
	await frames(4)
	s.beast_hp = 0.0
	await frames(4)
	check(page() == "result", "夜裡戰車被攻破進結算 (在 %s)" % page())
	await key(KEY_F2)
	check(g.players == 1, "結算畫面按 F2 不會偷偷換人數 (變成 %d 人)" % g.players)
	await back_to_town("流程")
	var keep: Dictionary = g.progress.duplicate(true)  # 派了工的國民在城裡走的是那份工作的人 (農夫、礦工...), 沒派工的還是一般國民
	g.progress.citizens = 4
	g.progress.rescued = []
	g.progress.jobs = {"農夫": 1, "礦工": 2}
	var names: Array = g.town.walker_names()
	check(names == ["農夫", "礦工", "礦工", "國民"], "城裡走的人: 派工的換成工人 (%s)" % [names])
	g.progress = keep
	await open_page("gate")
	await key(KEY_F2)
	check(g.players == 2, "城門按 F2 照常換人數 (%d 人)" % g.players)
	await key(KEY_F2)
	check(g.players == 1, "2 人再按 F2 回到 1 人, 選不到 3、4 人 (%d 人)" % g.players)
	await key(KEY_F2)
	g.main_menu.back()
	await leave_town("獵人", "普通", D.MAP, 1)
	await frames(3)
	check(Cinema.kind == "", "上一局在夜裡結束, 下一局開場不會跳出天亮的字卡 (字卡 %s, 第 %d 天)" % [Cinema.kind, Cinema.day])
	g.quit_run()
	await frames(2)
	check(page() == "town", "放棄後回到城鎮 (在 %s)" % page())


# 真正送入 Viewport 的滑鼠／鍵盤／手把事件，避免只直接呼叫 use() 而漏掉路由。
# headless實體視窗只有64×64，滑鼠以viewport座標push，避免再套一次canvas stretch。
func hub_click(at: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = at
	motion.global_position = at
	root.push_input(motion, true)
	await frames(1)
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.position = at
		ev.global_position = at
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		root.push_input(ev, true)
		await frames(2)


func hub_pad(button: int) -> void:
	for down in [true, false]:
		var ev := InputEventJoypadButton.new()
		ev.device = 0
		ev.button_index = button
		ev.pressed = down
		Input.parse_input_event(ev)
		await frames(2)


# 沿公開的位置表找真正命中指定建築的像素，不硬編點位以掩蓋 alpha／重疊錯誤。
func hub_hit_point(id: String) -> Vector2:
	var rect: Rect2 = g.town.building_rect(id)
	for y in range(int(rect.end.y) - 2, int(rect.position.y), -2):
		for x in range(int(rect.position.x) + 1, int(rect.end.x), 2):
			var p: Vector2 = g.town.native_to_screen(Vector2(x + 0.5, y + 0.5))
			if g.town.hit_test(p) == id:
				return p
	check(false, "王城一覽: 有至少一個未被其他建築遮住的實心像素 " + id)
	return Vector2(-1, -1)


func hub_select_with_keys(id: String) -> void:
	g.town.close_panel()  # 開著升級面板時左右鍵不換建築: 先走出來
	for i in D.TOWN_HUB_LAYOUT.size() + 1:  # 沒有預設選取: 第一下只是亮起上次那棟
		if g.town.near() == id:
			return
		await key(KEY_RIGHT)
	check(g.town.near() == id, "王城一覽: 方向鍵可以巡覽到 " + id)


# 選取框現在在哪顆按鈕上 (回傳按鈕上的字)
func held_text() -> String:
	var held := g.get_viewport().gui_get_focus_owner()
	return (held as Button).text if held is Button else ""


# 把選取框往下移到文字含 label 的按鈕再按確定
func key_to(label: String) -> void:
	for i in 12:
		if held_text().contains(label):
			break
		await key(KEY_DOWN)
	check(held_text().contains(label), "方向鍵走得到「%s」 (停在「%s」)" % [label, held_text()])
	await key(KEY_ENTER)


# 從子頁按返回: 回到進來的那一頁, 選取框回到剛才按的那顆 (不是第一顆)
func back_focus_tests() -> void:
	await key(KEY_ESCAPE)
	check(page() == "main" and held_text() == "回到城鎮", "王城按 Esc: 主選單, 選取框在第一顆")
	g.settings.fullscreen = true  # 設定說全螢幕, 視窗其實不是 (用系統按鈕退出全螢幕; 無畫面測試的視窗一定是視窗模式)
	await key_to("設定")
	check(page() == "settings", "主選單 → 設定")
	var full_box: CheckButton = g.main_menu.pages["settings"].find_children("*", "CheckButton", true, false).filter(func(b: CheckButton) -> bool: return b.has_meta("fullscreen"))[0]
	check(not full_box.button_pressed and not g.settings.fullscreen, "設定頁的全螢幕開關照視窗現在的樣子 (勾選=%s)" % full_box.button_pressed)
	await key(KEY_ESCAPE)
	check(page() == "main" and held_text() == "設定", "設定按返回: 選取框回到「設定」 (在 %s 的「%s」)" % [page(), held_text()])
	await key(KEY_UP)
	await key(KEY_UP)
	check(held_text() == "說明", "主選單往上兩顆是說明 (停在「%s」)" % held_text())
	await key(KEY_ENTER)
	check(page() == "help" and held_text() != "", "主選單 → 說明")
	await key_to("操作和按鍵")
	check(page() == "controls", "說明 → 操作和按鍵")
	await key(KEY_ESCAPE)
	check(page() == "help" and held_text() == "操作和按鍵", "從說明頁進操作和按鍵, 返回是回說明頁, 不是跳回主選單 (在 %s 的「%s」)" % [page(), held_text()])
	await key(KEY_ESCAPE)
	check(page() == "main" and held_text() == "說明", "說明按返回: 回主選單, 選取框在「說明」 (在 %s 的「%s」)" % [page(), held_text()])
	await key_to("操作和按鍵")
	await key(KEY_ESCAPE)
	check(page() == "main" and held_text() == "操作和按鍵", "從主選單直接進操作和按鍵: 返回是回主選單 (在 %s 的「%s」)" % [page(), held_text()])
	await key(KEY_ESCAPE)
	check(page() == "town", "主選單按 Esc 回王城")
	no_errors("返回時的選取框")


# 城門: 選取框移到還沒開放的選項上, 那一排底下會寫它是什麼、怎麼開放 (原本只有滑鼠移上去才看得到)
func gate_explain_tests() -> void:
	var keep: Dictionary = g.progress.duplicate(true)
	g.progress = Meta.clean({"bones": 120})
	await open_page("gate")
	var menu: Node = g.main_menu
	var rest := [menu.notes["英雄"].text, menu.notes["難度"].text, menu.notes["地圖"].text]
	check(rest[0] == D.HEROES["獵人"].note, "城門: 平常英雄那排底下寫現在選的獵人")
	for c: Array in [[menu.hero_row, "術士", "英雄", ["150 獸骨", "現在有 120", D.HEROES["術士"].note], 0], [menu.hero_row, "鬥士", "英雄", ["100 獸骨", "按確定就解鎖"], 0], [menu.diff_row, "困難", "難度", ["過關一次後開放", D.DIFFICULTIES["困難"].note], 1], [menu.map_row, "黑潮沼澤", "地圖", ["過關一次，或打倒一隻頭目後開放", D.MAPS["黑潮沼澤"].note], 2]]:
		var hit: Button = null
		for b: Button in (c[0] as Node).find_children("*", "Button", true, false):
			if b.get_meta("pick", "") == c[1]:
				hit = b
		check(hit != null, "城門: 找得到「%s」的按鈕" % c[1])
		if hit == null:
			continue
		hit.grab_focus()
		await frames(1)
		var shown: String = menu.notes[c[2]].text
		check((c[3] as Array).all(func(part: String) -> bool: return shown.contains(part)), "城門: 選取框移到「%s」, 底下寫它是什麼、怎麼開放 (寫的是「%s」)" % [c[1], shown.replace("\n", "／")])
		await key(KEY_DOWN)
		check(menu.notes[c[2]].text == rest[c[4]], "城門: 選取框移開「%s」, 說明換回現在選的 (寫的是「%s」)" % [c[1], menu.notes[c[2]].text])
	check(g.progress.bones == 120 and g.progress.hero == "獵人", "城門: 只是移動選取框, 沒有買也沒有換英雄")
	await key(KEY_ESCAPE)
	g.progress = keep
	g.save_progress()
	g.town.refresh()
	no_errors("城門的選項說明")


# 城門: 2 人玩時 1P、2P 各選各的英雄
func gate_pick_tests() -> void:
	var keep: Dictionary = g.progress.duplicate(true)
	var players: int = g.players
	g.progress = Meta.clean({"bones": 150})
	g.players = 1
	await open_page("gate")
	var menu: Node = g.main_menu
	var tile := func(who: int, h: String) -> Button:
		for b: Button in menu.hero_row.find_children("*", "Button", true, false):
			if b.text == h and b.get_meta("who") == who:
				return b
		return null
	check(tile.call(0, "獵人") != null and tile.call(1, "獵人") == null, "城門: 1 人玩只有一排英雄")
	await key(KEY_F2)
	await frames(2)
	check(tile.call(1, "鬥士").button_pressed and tile.call(0, "獵人").button_pressed, "城門: 換成 2 人, 兩邊各一排, 2P 預設鬥士")
	check(menu.notes["英雄"].text.contains("1P 獵人") and menu.notes["英雄"].text.contains("2P 鬥士"), "城門: 底下寫清楚誰是誰 (%s)" % menu.notes["英雄"].text)
	check(tile.call(1, "工兵").disabled, "城門: 獸骨不夠的 2P 也不能選")
	var row_at := (tile.call(0, "獵人") as Button).global_position.y
	for h: String in D.HEROES:
		for who in 2:
			var b: Button = tile.call(who, h)
			if b.disabled:
				continue
			b.grab_focus()
			await frames(2)
			check(b.global_position.y == row_at, "城門: 選取框移到 %dP %s, 畫面不會上下跳 (%s → %s)" % [who + 1, h, row_at, b.global_position.y])
	tile.call(1, "鬥士").grab_focus()
	check(menu.notes["英雄"].text.contains("不用解鎖"), "城門: 2P 免費用的那位有寫清楚")
	tile.call(1, "術士").grab_focus()
	await key(KEY_ENTER)
	await frames(2)
	check(g.progress.hero == "獵人" and g.progress.mate == "術士" and g.progress.bones == 0, "城門: 2P 解鎖並選術士, 1P 還是獵人")
	var held: Control = g.get_viewport().gui_get_focus_owner()
	check(held == tile.call(1, "術士"), "城門: 選完選取框還在 2P 那排")
	check(press(menu, "出城") and g.sim.hero_kind == "獵人" and g.sim.mates[0].hero_kind == "術士", "城門: 出城後 1P 獵人、2P 術士")
	g.load_progress()
	check(g.progress.mate == "術士", "2P 選的英雄存得起來")
	g.enter_town()
	g.progress = keep
	g.players = players
	g.save_progress()
	g.town.refresh()
	await frames(2)
	no_errors("城門 2P 選英雄")


# 屋子直接燒完 (view/room.gd): 還在燒的時候按鍵只會加快過場, 測試不用真的等
func indoors() -> void:
	await frames(2)
	if g.town.room.coming():
		g.town.room.t = 1.0
		await frames(2)


func outdoors() -> void:
	await wait_for(func() -> bool: return not g.town.room.visible)


# 走進建築: 換成那一間的室內和音樂; 出來就收掉
func room_tests() -> void:
	var town: Node = g.town
	var room: Node = town.room
	var keep: Dictionary = g.progress
	var calm: bool = g.settings.calm
	g.settings.calm = false
	g.progress = Meta.clean({"rescued": D.NPCS.keys(), "citizens": 4})
	town.refresh()
	for id: String in room.PICS:
		town.activate_id(id)
		check(town.panel_id == id or g.main_menu.visible, "走進%s: 當下就打開了" % id)
		var began := Time.get_ticks_msec()
		while room.t < 1.0 and Time.get_ticks_msec() - began < 3000:
			await frames(1)
		check(room.t == 1.0 and room.id == id and room.pic(id) != null and room.visible and room.size == town.scene.size, "走進%s: 換成室內, 鋪滿畫面 (%s, %s)" % [id, room.id, room.size])
		check(g.music.streams.has(room.song()), "%s有自己的音樂 %s" % [id, room.song()])
		if town.panel_id != "":
			town.close_panel()
		else:
			check(g.main_menu.stack.get_parent().modulate.a == 1.0, "走進%s: 選單完全浮出來" % id)
			g.main_menu.back()
		check(room.song() == "", "走出%s: 換回王城的音樂" % id)
		while room.visible and Time.get_ticks_msec() - began < 6000:
			await frames(1)
		check(not room.visible, "走出%s: 室內收掉" % id)
	check(room.ENTER >= 1.0 and room.LEAVE >= 1.0 and room.ENTER <= 2.0 and room.LEAVE <= 2.0, "進出屋子的過場穩穩地燒, 但不超過兩秒")
	# 室內還沒燒出來就連按確定: 只會燒快一點, 不會買到還看不到的東西
	g.progress = Meta.clean({"wood": 999, "stone": 999, "bones": 999})
	town.refresh()
	for id: String in ["伐木場", "酒館"]:
		town.activate_id(id)
		await frames(2)
		await key(KEY_ENTER)
		check(room.rush and g.progress.build.is_empty() and g.progress.bones == 999, "走進%s: 還在燒的時候按確定不會買東西 (%s, 獸骨 %d)" % [id, g.progress.build, g.progress.bones])
		await wait_for(func() -> bool: return not room.coming())
		check(room.t >= room.READY, "走進%s: 按了鍵很快就燒完" % id)
		await key(KEY_ESCAPE)
		check(room.want() == "", "走進%s: Esc 照常走出來" % id)
		await outdoors()
	town.activate_id("伐木場")
	await frames(2)
	await key(KEY_ESCAPE)
	check(town.panel_id == "", "還在燒的時候按 Esc: 直接退回王城")
	await outdoors()
	# 走出來燒到一半又走進同一間: 接著補回去, 不會跳回完整的王城
	town.activate_id("伐木場")
	await indoors()
	await wait_for(func() -> bool: return room.t == 1.0)
	town.close_panel()
	await wait_for(func() -> bool: return room.t < 0.8)
	var half: float = room.t
	town.activate_id("伐木場")
	await frames(1)
	check(half > 0.0 and room.t >= half, "走出來一半又進去: 從那裡接著燒回去 (%.2f → %.2f)" % [half, room.t])
	await key(KEY_RIGHT)
	check(town.panel_id == "伐木場", "升級面板開著時按左右鍵不會走出屋子")
	town.close_panel()
	await outdoors()
	# 關掉素材圖 (沒有室內): 面板照樣看得到
	g.settings.sprites = false
	town.activate_id("伐木場")
	await frames(2)
	check(town.upgrade_panel.visible and town.upgrade_panel.modulate.a == 1.0, "關掉素材圖: 升級面板看得到 (透明度 %.2f)" % town.upgrade_panel.modulate.a)
	town.close_panel()
	g.settings.sprites = true
	await frames(2)
	g.settings.calm = true
	town.activate_id("酒館")
	await frames(2)
	check(room.t == 1.0, "減少閃光: 直接換成室內, 不放動畫")
	g.main_menu.back()
	g.settings.calm = calm
	g.progress = keep
	town.refresh()
	await frames(2)


# 連按確定不會買到沒想買的東西: 買完焦點留在原本那一排; 王城面板開著時按上不會直接建造; Esc 先關面板
func misbuy_tests() -> void:
	var keep: Dictionary = g.progress.duplicate(true)
	# 鐵匠鋪: 往下一排、往右一格買一把, 再連按兩下確定
	g.progress = Meta.clean({"bones": 300})
	await open_page("smith")
	await key(KEY_DOWN)
	await key(KEY_RIGHT)
	var held := g.get_viewport().gui_get_focus_owner()
	var row: String = held.get_meta("row", "") if held != null else ""
	await key(KEY_ENTER)
	var bones_after: int = g.progress.bones
	check(row != "" and g.progress.unlocked == [row] and bones_after < 300, "鐵匠鋪: 選到第二排第二格按確定, 買到的是那一把 (%s, 買到 %s)" % [row, g.progress.unlocked])
	await key(KEY_ENTER)
	await key(KEY_ENTER)
	held = g.get_viewport().gui_get_focus_owner()
	check(g.progress.unlocked == [row] and g.progress.bones == bones_after, "鐵匠鋪: 買完再連按確定, 不會買到別排的武器 (買到 %s, 獸骨 %d)" % [g.progress.unlocked, g.progress.bones])
	check(held != null and held.get_meta("row", "") == row, "鐵匠鋪: 買完焦點留在原本那一排")
	await key(KEY_DOWN)
	check(g.get_viewport().gui_get_focus_owner() != held, "鐵匠鋪: 焦點在不能按的按鈕上, 照樣可以往下移")
	await key(KEY_ESCAPE)
	# 買不起的寫還差多少; 買得起、買過的不寫
	var lacks := func(where: Node) -> Array: return where.find_children("*", "HBoxContainer", true, false).map(func(l: Control) -> String: return l.tooltip_text).filter(func(t: String) -> bool: return t.begins_with("還差"))
	var first: String = D.UNLOCKS.keys()[0]
	g.progress = Meta.clean({"bones": 0, "unlocked": [first]})
	g.progress.bones = Meta.unlock_cost(g.progress, D.UNLOCKS.keys()[1]) - 7
	await open_page("smith")
	var told: Array = lacks.call(g.main_menu.pages.smith)
	check(told.has("還差 7 獸骨") and told.size() == D.UNLOCKS.keys().filter(func(w: String) -> bool: return w != first and Meta.unlock_cost(g.progress, w) > g.progress.bones).size(), "鐵匠鋪: 買不起的每一排都寫還差多少獸骨, 已解鎖的不寫 %s" % [told])
	g.progress = Meta.clean({"bones": 0, "lv": {"重抽": D.META["重抽"].max}})
	g.progress.bones = Meta.cost(g.progress, "利爪") - 2
	await open_page("shop")
	told = lacks.call(g.main_menu.pages.shop)
	check(told.has("還差 2 獸骨") and told.size() == D.META.keys().filter(func(id: String) -> bool: return id != "重抽" and Meta.cost(g.progress, id) > g.progress.bones).size(), "酒館: 買不起的每一排都寫還差多少獸骨, 滿級的不寫 %s" % [told])
	# 酒館: 買到滿級之後再按
	g.progress = Meta.clean({"bones": 500, "lv": {"重抽": D.META["重抽"].max - 1}})
	await open_page("shop")
	for i in 2:  # 三欄: 重抽在右邊那欄最下面
		await key(KEY_RIGHT)
	for i in D.META.size():
		held = g.get_viewport().gui_get_focus_owner()
		if held != null and held.get_meta("row", "") == "重抽":
			break
		await key(KEY_DOWN)
	await key(KEY_ENTER)
	var lv_after: Dictionary = g.progress.lv.duplicate()
	await key(KEY_ENTER)
	check(lv_after.get("重抽", 0) == D.META["重抽"].max and g.progress.lv == lv_after, "酒館: 買到滿級後再按確定, 不會買到別的強化 (%s)" % [g.progress.lv])
	await key(KEY_ESCAPE)
	# 王城: 面板開著時按上、W 不會建造; Enter 才會; Esc 先關面板
	g.progress = Meta.clean({"wood": 999, "stone": 999})
	g.town.refresh()
	await frames(2)
	await hub_select_with_keys("伐木場")
	await key(KEY_ENTER)
	await indoors()
	check(g.town.panel_id == "伐木場" and g.town.level("伐木場") == 0, "王城: 第一下確定只開面板")
	await key(KEY_UP)
	await key(KEY_W)
	check(g.town.level("伐木場") == 0 and g.progress.wood == 999, "王城: 面板開著時按上或 W 不會直接建造 (Lv%d, 木頭 %d)" % [g.town.level("伐木場"), g.progress.wood])
	await key(KEY_ESCAPE)
	check(page() == "town" and g.town.panel_id == "", "王城: 面板開著時 Esc 先關面板, 不是開選單 (在 %s, 面板 %s)" % [page(), g.town.panel_id])
	check(g.town.shown() == "", "王城: 關掉面板後沒有選取")
	await hub_select_with_keys("伐木場")
	await key(KEY_ENTER)
	await indoors()
	await key(KEY_ENTER)
	check(g.town.level("伐木場") == 1, "王城: 開面板後再按 Enter 照常建造")
	await key(KEY_ESCAPE)
	await key(KEY_ESCAPE)
	check(page() == "main", "王城: 面板關著時 Esc 照常開選單")
	await key(KEY_ESCAPE)
	g.progress = keep
	g.save_progress()
	g.town.refresh()
	await frames(2)
	no_errors("連按確定不誤買")


# 16:9、21:9、4:3 的螢幕: 畫面跟著變寬、變高 (不留黑邊), 王城的建築都還在畫面裡、點得到
func screen_shape_tests() -> void:
	var keep := root.size
	for size: Vector2i in [Vector2i(1920, 1080), Vector2i(2560, 1080), Vector2i(1366, 768), Vector2i(1024, 768), Vector2i(1280, 800)]:
		root.size = size
		await frames(3)
		var seen: Vector2 = g.get_viewport_rect().size
		check(absf(seen.aspect() - Vector2(size).aspect()) < 0.01 and seen.x >= 1280.0 and seen.y >= 800.0, "%s: 畫面填滿整個視窗 (畫面 %s)" % [size, seen])
		check(g.town.view_native().grow(0.1).encloses(Rect2(0, 0, 640, 400)), "%s: 整個王城都看得到 (%s)" % [size, g.town.view_native()])
		for entry: Dictionary in D.TOWN_HUB_LAYOUT:
			hub_hit_point(entry.id)
	root.size = keep
	await frames(3)
	no_errors("各種螢幕比例")


# 王城一覽：點擊、巡覽、原有選單、升級價格／上限，以及關素材圖時的備援。
func town_tests() -> void:
	var town: Node = g.town
	var old_sprites: bool = g.settings.sprites
	g.settings.sprites = true
	town.refresh()
	await frames(3)
	await screen_shape_tests()
	for entry: Dictionary in D.TOWN_HUB_LAYOUT:
		var bottom: Vector2 = town.native_to_screen(entry.pos)
		check(bottom.y < town.bar.position.y, "王城一覽: 底列不遮住建築 " + entry.id)
	var menus := {"城門": "gate", "酒館": "shop", "鐵匠鋪": "smith", "收容所": "shelter", "城堡": "throne"}
	for id: String in menus:
		await hub_click(hub_hit_point(id))
		var shut: bool = id == "收容所"
		check(page() == ("town" if shut else menus[id]), "王城一覽: 滑鼠點%s開原選單或拒絕未開放建築 (在 %s)" % [id, page()])
		if shut:
			check(town.deny_until > Time.get_ticks_msec(), "王城一覽: 未救人時收容所有拒絕提示")
		else:
			await key(KEY_ESCAPE)
			check(page() == "town", "王城一覽: Esc 從%s回王城" % id)
	# 解救後，同一個位置真的能開收容所選單。
	g.progress.rescued = ["獵戶"]
	town.refresh()
	await frames(1)
	await hub_click(hub_hit_point("收容所"))
	check(page() == "shelter", "王城一覽: 救回第一人後收容所開放")
	await key(KEY_ESCAPE)
	g.progress.rescued = []
	town.refresh()

	# 鏡頭: 現在的底圖不夠寬, 推右搖桿不動; 換成比較寬的底圖就慢慢移, 選畫面外的建築會跟過去
	var look := InputEventJoypadMotion.new()
	look.axis = JOY_AXIS_RIGHT_X
	look.axis_value = 1.0
	town.handle_input(look)
	town._move_view(1.0)
	check(town._pan == 0.0, "王城鏡頭: 底圖不夠寬時推右搖桿不動")
	var land: Texture2D = town._textures["hub_land"]
	town._textures["hub_land"] = ImageTexture.create_from_image(Image.create(960, 400, false, Image.FORMAT_RGBA8))
	town._move_view(1.0)
	var one: float = town._pan
	for i in 10:
		town._move_view(1.0)
	check(one > 20.0 and one < 200.0 and absf(town.view_native().end.x - 960.0) < 1.5, "王城鏡頭: 底圖比較寬時慢慢移, 停在底圖的邊 (一秒 %d 格, 看到 %s)" % [one, town.view_native()])
	look.axis_value = 0.0
	town.handle_input(look)
	await hub_select_with_keys("城門")
	for i in 10:
		town._move_view(1.0)
	check(town.view_native().grow(1.0).encloses(town.building_rect("城門")), "王城鏡頭: 用方向鍵選到畫面外的建築, 鏡頭跟過去")
	town._textures["hub_land"] = land
	town._move_view(1.0)
	check(town._pan == 0.0, "王城鏡頭: 換回原本的底圖回到正中間")

	# 王座廳: 鍵盤、手把都進得去, 沒解鎖的故事不能按, 打倒頭目之後可以重看
	await hub_select_with_keys("城堡")
	await key(KEY_ENTER)
	var hall: Control = g.main_menu.throne
	var stories := func(open: bool) -> int: return g.main_menu.pages.throne.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.disabled != open).size()
	check(page() == "throne" and hall.visible and hall.said.text != "", "王座廳: 鍵盤選城堡、Enter 進去, 國王有說話")
	check(stories.call(true) == 2 and stories.call(false) == 5, "王座廳: 一開始只能重看開場 (其他五個還沒解鎖)")
	await key(KEY_ESCAPE)
	check(page() == "town" and not hall.is_visible_in_tree(), "王座廳: Esc 回王城")
	var slain: Dictionary = g.progress.codex.slain
	g.progress.codex.slain = {"角獸王": 1}
	await hub_pad(JOY_BUTTON_A)  # 走出來時沒有選取 (main 的新規則): 第一下先亮起城堡, 第二下才進去
	await hub_pad(JOY_BUTTON_A)
	check(page() == "throne" and stories.call(true) == 3, "王座廳: 手把 A 進得去, 打倒角獸王後多一段可以重看")
	for b: Button in g.main_menu.pages.throne.find_children("*", "Button", true, false):
		if b.text == "角獸王":
			b.pressed.emit()
	check(hall.who.text == "角獸王" and hall.said.text == g.main_menu.Codex.LORE["角獸王"], "王座廳: 重看頭目的記載")
	g.progress.codex.slain = slain
	await key(KEY_ESCAPE)

	# 城門的拱門中間、還沒蓋東西的空地也點得到
	for spot: Array in [["城門", Vector2(88, 268)], ["伐木場", Vector2(520, 222)], ["採石場", Vector2(520, 345)]]:
		check(town.hit_test(town.native_to_screen(spot[1])) == spot[0], "王城一覽: 點%s的空地 (或拱門中間) 也算點到它" % spot[0])

	# 透明範圍不應因矩形包圍盒而攔截點擊。
	var transparent := Vector2(-1, -1)
	for entry: Dictionary in D.TOWN_HUB_LAYOUT:
		var rect: Rect2 = town.building_rect(entry.id)
		for p: Vector2 in [rect.position + Vector2.ONE, rect.position + Vector2(rect.size.x - 2, 1)]:
			var screen: Vector2 = town.native_to_screen(p)
			if town.hit_test(screen) == "":
				transparent = screen
				break
		if transparent.x >= 0:
			break
	check(transparent.x >= 0, "王城一覽: 找得到建築矩形內未被遮住的透明角落")
	if transparent.x >= 0:
		var before: String = town.selected_id
		await hub_click(transparent)
		check(page() == "town" and town.selected_id == before, "王城一覽: 點透明角落不開選單也不改選取")

	# 沒有預設選取: 滑鼠指到哪棟就亮哪棟, 移開就沒有; 走出屋子也不會跳回城門
	town.open()
	check(town.shown() == "" and not town.selection_label.visible, "王城一覽: 一進來沒有選任何建築")
	var move := InputEventMouseMotion.new()
	move.position = hub_hit_point("鐵匠鋪")
	move.global_position = move.position
	move.relative = Vector2(4, 0)
	root.push_input(move, true)
	await frames(1)
	check(town.shown() == "鐵匠鋪" and town.selection_label.visible, "王城一覽: 滑鼠指到哪棟就亮哪棟")
	await hub_click(move.position)
	await key(KEY_ESCAPE)
	check(page() == "town" and town.shown() == "", "王城一覽: 走出屋子後沒有選取 (在 %s)" % town.shown())
	await key(KEY_ENTER)
	check(page() == "town" and town.shown() == "鐵匠鋪", "王城一覽: 沒選就按確定, 先亮上次那棟, 不直接進去")
	move = move.duplicate()
	move.position = Vector2(root.get_visible_rect().size.x * 0.5, 4)  # 天空
	move.global_position = move.position
	root.push_input(move, true)
	await frames(1)
	check(town.shown() == "", "王城一覽: 滑鼠移到空的地方就沒有選取")
	# 換語言來回一次, 標題的框要縮回原本的長度
	var short: float = town.title.size.x
	g.settings.english = true
	g.apply_settings()
	await frames(3)
	var long: float = town.title.size.x
	var ui = load("res://view/ui.gd")
	check(ui.wide("王城", 24) == ui.font().get_string_size("Royal City", HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x, "提示框照翻譯後的字量寬度, 英文不會超出框")
	g.settings.english = false
	g.apply_settings()
	await frames(3)
	check(long > short and town.title.size.x == short, "王城一覽: 切回中文後標題的框縮回來 (%d → %d → %d)" % [short, long, town.title.size.x])

	await hub_select_with_keys("城門")
	var gate_id: String = town.selected_id
	await key(KEY_RIGHT)
	check(town.selected_id != gate_id, "王城一覽: 方向鍵真的換選取，沒有被 game 路由吞掉")
	await key(KEY_LEFT)
	check(town.selected_id == gate_id, "王城一覽: 方向鍵反向能回到原建築")
	await key(KEY_ENTER)
	check(page() == "gate", "王城一覽: Enter 開選中的城門")
	await key(KEY_ESCAPE)
	await hub_select_with_keys("城門")
	await hub_pad(JOY_BUTTON_DPAD_RIGHT)
	check(town.selected_id != gate_id, "王城一覽: 手把方向鍵換選取")
	await hub_pad(JOY_BUTTON_DPAD_LEFT)
	check(town.selected_id == gate_id, "王城一覽: 手把方向鍵反向換回")
	await hub_pad(JOY_BUTTON_A)
	check(page() == "gate", "王城一覽: 手把 A 直接開城門，沒有只移動焦點")
	await key(KEY_ESCAPE)
	await hub_select_with_keys("城門")
	var axis := InputEventJoypadMotion.new()
	axis.device = 0
	axis.axis = JOY_AXIS_LEFT_X
	axis.axis_value = 0.9
	Input.parse_input_event(axis)
	await frames(2)
	check(town.selected_id != gate_id, "王城一覽: 手把左搖桿真的換選取")
	axis.axis_value = 0.0
	Input.parse_input_event(axis)
	await frames(1)


	for id: String in D.TOWN_BUILDS:
		await hub_select_with_keys(id)
		await key(KEY_ENTER)
		await indoors()
		check(town.panel_id == id and page() == "town", "王城一覽: 選%s只開升級面板" % id)
		g.progress.wood = 0
		g.progress.stone = 0
		g.progress.build[id] = 0
		town.refresh()
		await frames(1)
		check(town.upgrade_button.get_meta("unaffordable", false), "王城一覽: %s材料不足時按鈕是灰色狀態" % id)
		town.deny_until = 0
		await hub_click(town.upgrade_button.get_global_rect().get_center())
		check(g.progress.build[id] == 0 and town.deny_until > Time.get_ticks_msec(), "王城一覽: %s不足時實際點擊不扣錢、有拒絕提示" % id)
		g.progress.wood = 999
		g.progress.stone = 999
		town.refresh()
		var top: int = D.TOWN_BUILDS[id].cost.size()
		for lv in top:
			var cost: Array = Meta.build_cost(g.progress, id)
			var wood_before: int = g.progress.wood
			var stone_before: int = g.progress.stone
			await hub_click(town.upgrade_button.get_global_rect().get_center())
			check(g.progress.build[id] == lv + 1 and g.progress.wood == wood_before - cost[0] and g.progress.stone == stone_before - cost[1], "王城一覽: %s第%d級按原價格建造／升級" % [id, lv + 1])
			check(town.wallet["木頭"].text == str(g.progress.wood), "王城一覽: 升級後資源列即時更新")
		var wood_at_top: int = g.progress.wood
		var stone_at_top: int = g.progress.stone
		town.deny_until = 0
		await hub_click(town.upgrade_button.get_global_rect().get_center())
		check(g.progress.build[id] == top and g.progress.wood == wood_at_top and g.progress.stone == stone_at_top and town.deny_until > Time.get_ticks_msec(), "王城一覽: %s滿級不再扣款、有拒絕提示" % id)

	# 備援色塊仍能被真滑鼠點到，且走原本頁面。
	g.settings.sprites = false
	town.refresh()
	await frames(2)
	await hub_select_with_keys("城門")
	await key(KEY_ENTER)
	check(page() == "gate", "王城一覽: 關素材圖後鍵盤仍能出征")
	await key(KEY_ESCAPE)
	await hub_click(hub_hit_point("鐵匠鋪"))
	check(page() == "smith", "王城一覽: 關素材圖後色塊仍可直接點選")
	await key(KEY_ESCAPE)
	g.settings.sprites = old_sprites
	g.progress.wood = 0
	g.progress.stone = 0
	g.progress.build = {}
	g.progress.rescued = []
	g.save_progress()
	town.refresh()
	no_errors("王城一覽：真輸入事件、透明命中、升級與備援")

# 測試版的面板 (view/lab.gd): 每一頁都開得起來、放得下, 開局、改到一半、快捷鍵都有用, 而且存在自己的檔
func lab_tests() -> void:
	const FILE := "user://_test_lab.cfg"
	DirAccess.remove_absolute(FILE)
	var keep: Dictionary = g.progress.duplicate(true)
	var players: int = g.players
	check(g.lab == null, "平常開遊戲沒有測試面板")
	await key(KEY_T)
	check(page() == "town", "平常按 T 沒有反應")
	g.lab = g.Lab.new(g)
	g.lab.file = FILE
	g.add_child(g.lab)
	await frames(2)
	var lab = g.lab
	var screen := Rect2(Vector2.ZERO, g.get_viewport_rect().size)
	await key(KEY_T)
	check(lab.opened(), "測試版: 按 T 打開面板")
	for i in lab.TABS.size():
		lab.show_tab(i)
		await frames(3)
		check(screen.encloses((lab.body.get_parent().get_parent() as Control).get_global_rect()), "測試面板「%s」整個在畫面內" % lab.TABS[i])
	lab.show_tab(4)
	press(lab, "全部升滿")
	check(g.progress.build.size() == D.TOWN_BUILDS.size() and Meta.shards(g.progress).is_empty(), "測試面板: 王城全部升滿")
	press(lab, "全新的存檔")
	check(g.progress.build.is_empty() and g.progress.bones == 0, "測試面板: 王城回到全新")
	lab.show_tab(1)
	press(lab, "全部進化")
	lab.show_tab(0)
	lab.plan.day = 4
	lab.plan.players = 2
	lab.plan.mate = "工兵"
	press(lab, "存這裡")
	check(press(lab, "用這些設定開局"), "測試面板: 可以開局")
	await frames(3)
	var s: Sim = g.sim
	check(page() == "play" and not lab.opened() and s.day == 4 and s.evolved.size() == D.WEAPONS.size(), "測試面板: 從第 4 天帶著全部進化的招式開始 (第 %d 天, %d 把)" % [s.day, s.evolved.size()])
	check(s.party() == 2 and s.hero_kind == "獵人" and s.mates[0].hero_kind == "工兵", "測試面板: 1P、2P 各選各的英雄")
	await key(KEY_G)
	check(lab.on.hero and lab.on.wagon, "測試版: G 不會死")
	await key(KEY_N)
	check(s.resting() == "dusk", "測試版: N 跳到入夜前")
	await key(KEY_N)
	check(s.night, "測試版: 再按 N 入夜")
	await key(KEY_F)
	check(Engine.time_scale == 2.0, "測試版: F 換遊戲速度")
	lab.set_speed(1.0)
	# 開著面板: 時間停住, 按鍵不會傳到遊戲
	await key(KEY_T)
	var clock: float = s.clock
	await key(KEY_1)
	await key(KEY_N)
	check(s.clock == clock and s.night and s.towers.is_empty(), "測試面板開著時遊戲停住, 按鍵不會傳到遊戲")
	lab.plan.weapons = {"寒霜": 3}
	lab.plan.level = 20
	check(press(lab, "套用到這一局"), "測試面板: 可以套用到這一局")
	check(s == g.sim and s.weapons == {"寒霜": 3} and s.level == 20 and s.night, "測試面板: 打到一半換招式, 其他照舊")
	# 升級的三選一開著時也能用
	await key(KEY_T)
	lab.show_tab(3)
	press(lab, "升一級")
	await frames(3)
	check(page() == "levelup", "測試面板: 升一級跳出三選一 (在 %s)" % page())
	await key(KEY_T)
	lab.show_tab(3)
	press(lab, "叫出來")
	check(s.enemies.size() >= 10, "測試面板: 叫怪出來")
	await key(KEY_T)
	lab.show_tab(2)
	press(lab, "套用到這一局")
	await frames(3)
	check(page() == "play" and s.picks.is_empty(), "測試面板: 套用後三選一收掉")
	# 遠征: 天亮選路; 再照上次的設定重來
	await key(KEY_T)
	lab.show_tab(0)
	press(lab, "正要選路")
	await frames(3)
	check(not g.sim.fork.is_empty() and g.sim.day == 3, "測試面板: 直接到第 3 天選路")
	var old: Sim = g.sim
	old.kills = 77
	await key(KEY_B)
	check(g.sim.kills == 77, "測試版: 打到一半只按一下 B 不會重開")
	await key(KEY_B)
	await frames(2)
	check(g.sim.kills == 0 and not g.sim.fork.is_empty() and g.sim.day == 3 and g.Camp.stage in ["", "in"], "測試版: 按 B 照上次的設定重來")
	# 直接過關: 照常結算; 結算畫面也能按 B 再來
	await key(KEY_T)
	lab.show_tab(3)
	press(lab, "直接過關")
	await frames(3)
	check(page() == "result", "測試面板: 直接過關進結算 (在 %s)" % page())
	await key(KEY_B)
	await frames(2)
	check(page() == "play", "測試版: 結算畫面按 B 再來一局 (在 %s)" % page())
	# 招式展示場
	await key(KEY_T)
	lab.show_tab(5)
	lab.demo_set.levels = [1, 6]
	g.players = 2
	check(press(lab, "寒霜"), "展示場: 可以按一把開始")
	await frames(3)
	check(page() == "play" and lab.demo != null and lab.demo.weapon() == "寒霜" and g.sim.party() == 1 and g.players == 2, "展示場: 從寒霜開始, 只有一個人, 不改原本的人數")
	check(lab.plate.visible and screen.encloses(lab.plate.get_global_rect()), "展示場: 牌子在畫面內 %s" % lab.plate.get_global_rect())
	await key(KEY_RIGHT)
	check(lab.demo.weapon() == "迴旋鏢" and lab.demo.lv == 1, "展示場: → 換下一把")
	await key(KEY_UP)
	check(lab.demo.lv == 2, "展示場: ↑ 換等級")
	await key(KEY_SPACE)
	check(lab.demo.paused, "展示場: 空白鍵停在這把")
	await key(KEY_N)
	await frames(2)
	check(g.sim.night, "展示場: N 換夜晚")
	await key(KEY_T)
	check(lab.opened() and not lab.running(), "展示場: T 打開設定, 不會有「套用到這一局」")
	await key(KEY_T)
	var runs: int = g.progress.runs
	g.sim.stored = 99
	g.sim.hero = g.sim.slot_pos(0)
	g.try_build("砲塔")
	check(g.sim.towers.is_empty(), "展示場: 數字鍵不會蓋塔")
	lab.Alive.marks.append([g.sim.hero, 40.0, false, INF, 0])
	await key(KEY_RIGHT)
	await frames(3)
	check(lab.Alive.marks.is_empty(), "展示場: 換武器時焦痕一起清掉")
	lab.Alive.marks.append([g.sim.hero, 40.0, false, INF, 0])
	var book: String = str(g.progress.get("codex", {}))
	g.quit_run()
	await frames(2)
	check(page() == "town" and lab.demo == null and lab.Alive.marks.is_empty() and str(g.progress.get("codex", {})) == book, "展示場: 放棄這局不會記進圖鑑, 焦痕不留")
	lab.begin_show("隕石")
	await frames(2)
	await key(KEY_ESCAPE)
	await frames(2)
	check(page() == "town" and lab.demo == null and lab.Units.posts.is_empty() and g.progress.runs == runs, "展示場: Esc 回王城, 不算一局 (在 %s)" % page())
	await key(KEY_B)
	await frames(2)
	check(page() == "play" and lab.demo == null and not g.sim.enemies.any(func(e: Sim.Enemy) -> bool: return e.max_hp >= 1000000.0), "展示場離開後: B 照常開局")
	# 存在自己的檔
	var other = g.Lab.new(g)
	other.file = FILE
	other.load_file()
	check(other.slots[0].day == 4 and other.slots[0].weapons.size() == D.WEAPONS.size() and other.start.routed and other.demo_set.levels == [1, 6], "測試面板: 常用設定和上次的開局下次還在")
	other.free()
	g.remove_child(lab)
	lab.free()
	g.lab = null
	check(Engine.time_scale == 1.0, "測試版關掉: 速度回到正常")
	g.route_on = false
	g.players = players
	g.progress = keep
	g.save_progress()
	g.enter_town()
	DirAccess.remove_absolute(FILE)
	await frames(2)
	no_errors("測試面板")


func _initialize() -> void:
	OS.add_logger(catcher)
	run()


func run() -> void:
	var t0 := Time.get_ticks_msec()
	DirAccess.remove_absolute(SAVE)
	for tail in ["", "2", "3", "4", "5", "6", "7", "8"]:  # 壞掉的存檔每次留一份 .bad、.bad2…
		DirAccess.remove_absolute(SAVE + ".bad" + tail)

	# ---- 1. 空白存檔: 一打開在城鎮, 每個選單頁都開得起來 ----
	await boot()
	check(page() == "town" and g.progress.bones == 0, "第一次打開在城鎮, 沒有獸骨")
	await tour_pages()
	await fit_tests()
	no_errors("空白存檔逛選單")
	await town_tests()
	await misbuy_tests()
	await room_tests()
	await back_focus_tests()
	await gate_explain_tests()
	await gate_pick_tests()
	await edge_state_tests()
	await parts_checks()
	await lab_tests()

	# ---- 2. 單人完整一局: 城門 → 戰鬥 → 輸 → 結算 → 城鎮 ----
	await leave_town("獵人", "普通", D.MAP, 1)
	var s: Sim = g.sim
	# 暫停: 時間不動; 失焦: 自動暫停
	await frames(5)
	await key(KEY_ESCAPE)
	var clock := s.clock
	await frames(5)
	check(page() == "pause" and s.clock == clock, "Esc 暫停, 時間不動")
	var hurt_cells := 0
	for label: Label in g.main_menu.pause_build.find_children("*", "Label", true, false):
		hurt_cells += int(label.text.begins_with("傷害 ") and not label.text.contains("%"))
	check(hurt_cells == s.weapons.size(), "暫停頁每把武器寫這局打出的傷害 (%d 把, %d 格)" % [s.weapons.size(), hurt_cells])
	check(press(g.main_menu, "設定") and page() == "settings", "暫停 → 設定")
	var slider: HSlider = g.main_menu.pages["settings"].find_children("*", "HSlider", true, false)[0]
	slider.value = 0
	check(g.settings.sfx == 0, "音效音量拉到 0")
	slider.value = 55
	check(g.settings.sfx == 55, "音效音量調回來")
	for toggle: CheckButton in g.main_menu.pages["settings"].find_children("*", "CheckButton", true, false):
		if toggle.text == "素材圖":
			toggle.button_pressed = false  # 接下來這一局用色塊畫
		elif toggle.text == "傷害數字":
			toggle.button_pressed = false
	(g.main_menu.pages["settings"].find_children("*", "HSlider", true, false)[2] as HSlider).value = 0  # 第三條是畫面震動
	check(not g.settings.sprites, "設定可以關掉素材圖")
	check(g.settings.shake == 0 and not g.settings.numbers, "設定可以關掉畫面震動和傷害數字 %s" % [g.settings])
	s.quake = 10.0
	await frames(2)
	check(g.camera.offset == Vector2.ZERO, "關掉畫面震動: 鏡頭不晃 %s" % [g.camera.offset])
	await key(KEY_ESCAPE)
	check(page() == "pause", "設定按 Esc 回暫停 (在 %s)" % page())
	await key_to("圖鑑")
	check(page() == "codex", "暫停 → 圖鑑 (用方向鍵)")
	await key(KEY_ESCAPE)
	check(page() == "pause" and held_text() == "圖鑑", "圖鑑按返回: 回暫停頁, 選取框在「圖鑑」 (在 %s 的「%s」)" % [page(), held_text()])
	await key(KEY_ESCAPE)
	check(page() == "play", "再按 Esc 繼續 (在 %s)" % page())
	await frames(3)
	check(s.clock < clock, "繼續後時間前進")
	# 兩個寶箱疊在一起同時打開、各開到 3 樣: 6 張卡排成兩排, 整個框還在畫面裡 (原本排成一排, 寬 1750, 第 5、6 張在畫面外)
	for n: int in [4, 6, 8]:
		s.loot.clear()
		for i in n:
			s.loot.append("飛刀 Lv%d" % (i + 2))
		await wait_for(func() -> bool: return page() == "loot")
		await frames(2)
		var frame: Rect2 = g.main_menu.stack.get_parent().get_global_rect()
		check(page() == "loot" and Rect2(Vector2.ZERO, g.get_viewport_rect().size).encloses(frame), "開寶箱一次 %d 樣: 整個框在畫面內 (%s)" % [n, frame])
		await wait_for(func() -> bool: return not g.locked())  # 剛跳出來會先鎖一下, 免得正在按的鍵誤收
		g.take_loot()
		await frames(2)
		check(page() == "play" and s.loot.is_empty(), "開寶箱一次 %d 樣: 收下後回到戰鬥" % n)
	g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(page() == "pause", "視窗失焦自動暫停")
	g.resume_run()
	# 卡住幾秒後的那一幀 (視窗被拖著、電腦忙不過來): 不能一口氣把那幾秒的戰鬥算完
	clock = s.clock
	g._process(5.0)
	check(clock - s.clock <= 0.101, "一幀卡了 5 秒, 遊戲時間最多只前進 0.1 秒 (前進了 %.2f 秒)" % (clock - s.clock))
	# 蓋塔失敗的提示
	s.hero = s.slot_pos(0)
	await wait_for(func() -> bool: return Time.get_ticks_msec() >= g.picked_at[0] + g.PICK_LOCK)  # 剛收下寶箱的一瞬間不蓋塔
	await key(KEY_1)
	check(s.towers.is_empty() and g.note.contains("養分不夠"), "養分不夠按蓋塔有提示")
	s.hero = s.beast + Vector2(0, 140)
	await play(2000.0)
	check(s.state != "play", "機器人單人普通難度一局會結束")
	await back_to_town("單人")
	check(g.progress.runs == 1 and g.progress.bones == g.last_reward, "結算的獸骨加進進度")
	var map_days: int = D.NIGHTS_TO_WIN if s.state == "won" else s.day - 1
	check(g.progress.maps.get(s.map, {}).get(s.difficulty, 0) == map_days, "這張地圖這個難度的成績記下來 %s" % [g.progress.maps])
	no_errors("單人一局 (色塊)")

	# ---- 3. 存檔: 重開遊戲進度還在; 壞掉的存檔不會讓遊戲打不開 ----
	g.progress.bones += 5000
	g.progress.rescued = D.NPCS.keys()
	g.progress.codex.slain[D.CAPTOR] = 1  # 救回藥師一定打倒過牠; 上面那局太早輸就沒有, 讀檔時會被補上 (logic/meta.gd)
	g.progress.citizens = 4
	for door in ["shop", "smith", "shelter"]:  # 酒館、鐵匠鋪、收容所: 把買得起的都買一輪
		await open_page(door)
		var bought := 0
		while bought < 40 and press(g.main_menu, "獸骨"):
			bought += 1
			await frames(1)
		check(bought > 0, "%s有東西可以買" % door)
		while press(g.main_menu, "＋"):
			await frames(1)
		g.main_menu.back()
		check(page() == "town", "%s返回城鎮" % door)
	check(g.progress.lv.size() == D.META.size() and g.progress.unlocked.size() == D.UNLOCKS.size() and g.progress.perks.size() == D.NPCS.size() and Meta.idle(g.progress) == 0, "三間店都買得到東西: %s" % [g.progress])
	g.main_menu.visible = true  # 改按鍵頁: 手把的蓋塔鈕 (按真的手把鈕)
	g.main_menu.show_page("keys")
	await frames(2)
	g.main_menu.start_bind("pad:箭塔")
	check(g.main_menu.key_buttons["pad:箭塔"].text == "按手把的鈕…", "改手把鈕: 等著按新的鈕")
	for down in [true, false]:
		var rb := InputEventJoypadButton.new()
		rb.button_index = JOY_BUTTON_RIGHT_SHOULDER
		rb.pressed = down
		Input.parse_input_event(rb)
		await frames(2)
	check(g.pad_keys.箭塔 == JOY_BUTTON_RIGHT_SHOULDER and g.pad_keys.修補塔 == JOY_BUTTON_A and g.main_menu.key_buttons["pad:箭塔"].text == "RB" and g.main_menu.key_buttons["pad:修補塔"].text == "A", "改手把鈕: 箭塔改成 RB, 原本 RB 的修補塔換成 A %s" % [g.pad_keys])
	g.main_menu.start_bind("pad:砲塔")
	await key(KEY_ESCAPE)
	check(g.pad_keys.砲塔 == JOY_BUTTON_B and g.main_menu.waiting == "", "改手把鈕時按 Esc: 取消, 不改")
	g.main_menu.show_page("main")
	g.main_menu.back()
	g.choose_hero("術士")
	g.settings.sprites = true
	g.save_progress()
	var before: Dictionary = g.progress.duplicate(true)
	await reboot()
	check(g.pad_keys.箭塔 == JOY_BUTTON_RIGHT_SHOULDER and g.pad_keys.修補塔 == JOY_BUTTON_A, "重開遊戲手把的蓋塔鈕還在 %s" % [g.pad_keys])
	g.pad_keys = g.Pad.DEFAULT_KEYS.duplicate()
	check(g.progress.clock >= before.clock and g.progress.clock < before.clock + 0.2, "重開遊戲王城的時間接著走 %s %s" % [before.clock, g.progress.clock])
	before.clock = g.progress.clock  # 開著王城時會一直走
	check(g.progress == before, "重開遊戲進度還在\n  之前 %s\n  之後 %s" % [before, g.progress])
	check(g.settings.sfx == 55 and g.settings.sprites and g.settings.shake == 0 and not g.settings.numbers, "重開遊戲設定還在 %s" % [g.settings])
	g.settings.shake = 100
	g.settings.numbers = true
	no_errors("存檔再載入")
	var good := FileAccess.get_file_as_string(SAVE)
	var broken := {
		"空檔案": "",
		"亂碼": "\u0001\u0002 not a config [[[ = = \n\"",
		"寫到一半斷掉": good.substr(0, good.length() / 2),
		"型別全錯": "[meta]\nbones=[1, 2]\nlv=\"x\"\nruns={}\nthreat=\"高\"\nunlocked=3\nheroes=\"術士\"\nhero=5\nwins=[]\ndifficulty=3\nmap=[\"a\"]\nrescued={}\nperks=7\ncleared=\"困難\"\ncitizens=\"many\"\njobs=[]\n[settings]\nvolume=\"loud\"\nfullscreen=\"no\"\nsprites=[]\nshake=\"關\"\nnumbers=3\n",
		"內容不合理": "[meta]\nbones=-50\nlv={\n\"堅韌\": 99,\n\"舊強化\": 3,\n\"利爪\": \"高\",\n\"厚甲\": -4\n}\nruns=-7\nunlocked=[\"不存在\", 5]\nheroes=[\"不存在\"]\nhero=\"術士\"\ndifficulty=\"惡夢\"\nmap=\"黑潮沼澤\"\nrescued=[\"不存在\", 4, \"獵戶\"]\nperks=[\"不存在\"]\ncitizens=2\njobs={\n\"農夫\": \"x\",\n\"礦工\": 99\n}\n[settings]\nvolume=900\n",
		"檔頭壞掉 (只剩設定)": "garbage[meta]\nbones=9\n[settings]\nsfx=20\n",
		"舊版 (只有幾欄)": "[meta]\nbones=50\nlv={\n\"堅韌\": 1\n}\nruns=3\n",
	}
	for label: String in broken:
		var f := FileAccess.open(SAVE, FileAccess.WRITE)
		f.store_string(broken[label])
		f.close()
		await reboot()
		check(page() == "town", "存檔「%s」: 遊戲照樣開在城鎮" % label)
		await tour_pages()
		await leave_town("獵人", "普通", D.MAP, 1)
		check(g.sim.beast_hp > 0.0 and g.sim.hero_hp > 0.0, "存檔「%s」: 出城時英雄和巨獸都活著" % label)
		await frames(3)
		g.quit_run()
		await frames(1)
		no_errors("存檔「%s」" % label, "ConfigFile parse error")
	check(g.progress.bones == 50 and g.progress.lv == {"堅韌": 1} and g.progress.runs == 3 and g.progress.hero == "獵人", "舊版存檔: 有的欄位讀進來, 沒有的用預設 %s" % [g.progress])
	check(FileAccess.get_file_as_string(SAVE + ".bad") != "" and FileAccess.get_file_as_string(SAVE + ".bad2") != "", "讀不出來的存檔會先留一份備份, 第二次壞掉不蓋掉第一份")

	# ---- 4. 三位英雄 × 兩張地圖 × 四個難度都出得了城、打得了一段、畫得出來 ----
	g.progress = Meta.clean({"heroes": D.HEROES.keys(), "wins": 1, "cleared": D.DIFFICULTIES.keys(), "bones": 999})
	var n := 0
	for hero: String in D.HEROES:
		for map: String in D.MAPS:
			for level: String in D.DIFFICULTIES:
				n += 1
				g.settings.sprites = n % 2 == 0
				await leave_town(hero, level, map, 1)
				await play(20.0, 30)
				g.pause_run()
				check(press(g.main_menu, "放棄這局") and page() == "town", "放棄這局回城鎮")
	check(g.progress.runs == 0 and g.progress.bones == 999, "放棄的局不結算")
	# 開箱畫面跳出來前放棄: 下一局的第一個寶箱照樣要先等一下才跳畫面
	await leave_town("獵人", "普通", D.MAP, 1)
	g.sim.chests.append(g.sim.hero)
	await frames(3)
	check(not g.sim.loot.is_empty() and g.loot_at > 0 and page() == "play", "開箱先等一下才跳畫面")
	g.tips.showing = "夜晚"  # 上一局的提示講到一半就放棄
	g.tips.left = 6.9
	g.quit_run()
	await leave_town("獵人", "普通", D.MAP, 1)
	check(g.loot_at == 0 and g.sim.loot.is_empty(), "新的一局不會留著上一局沒開完的寶箱")
	check(g.tips.showing != "夜晚", "新的一局開頭不會還寫著上一局講到一半的提示 (寫著「%s」)" % g.tips.text())
	g.quit_run()
	no_errors("每種英雄、地圖、難度各一段")

	# ---- 開場 (D-071 提議中): 按一下翻一頁, 翻完關掉; Esc 直接關掉; 別的存檔路徑不會自己跳出來 ----
	check(g.get_children().all(func(n: Node) -> bool: return n.get_script() != g.Opening), "開場: 測試的存檔不會自動播")
	for skip: bool in [false, true]:
		var show = g.Opening.new()
		g.add_child(show)
		await frames(2)
		if skip:
			await key(KEY_ESCAPE)
		else:
			for i in g.Opening.PAGES.size():
				check(is_instance_valid(show) and show.page == i, "開場: 第 %d 頁" % (i + 1))
				await key(KEY_SPACE)
		await frames(2)
		check(not is_instance_valid(show), "開場: %s以後會關掉" % ("按 Esc" if skip else "翻完"))
	no_errors("開場")

	# ---- 5. 頭目局: 三隻頭目都會出現、沒打倒天不會亮、打倒後過關 ----
	g.settings.sprites = true
	for i in D.BOSSES.size():
		g.progress.runs = D.BOSS_EVERY * (i + 1) - 1
		var threat: int = g.progress.threat
		await leave_town("鬥士", "簡單", "黑潮沼澤", 1)
		s = g.sim
		check(s.boss_run and s.boss_kind == D.BOSSES[i], "第 %d 次頭目局是%s (實際 %s)" % [i + 1, D.BOSSES[i], s.boss_kind])
		s.day = D.NIGHTS_TO_WIN  # 直接跳到最後一個白天快結束
		s.clock = 0.2
		s.beast_hp = 1.0e9  # 這一段只看頭目的流程, 巨獸不會倒
		s.beast_max = 1.0e9
		await play(D.NIGHT_LEN + 8.0, 15)
		check(s.state == "play" and s.night and s.boss() != null, "%s: 最後一晚過完頭目還在, 天不會亮" % D.BOSSES[i])
		s.hurt(s.boss(), 1.0e9)
		check(s.boss_killed and s.chests.size() >= 1, "%s: 打倒後掉寶箱" % D.BOSSES[i])
		await play(12.0, 15)
		check(s.state == "won", "%s: 打倒後天亮過關 (%s)" % [D.BOSSES[i], s.state])
		await back_to_town("頭目局")
		check(g.progress.threat == threat + 1, "打倒頭目威脅等級 +1")
	no_errors("頭目局")

	# ---- 6. 同螢幕多人: 2、3、4 人, 有人倒下, 各自升級 ----
	g.progress.threat = 0
	for players in [2, 3, 4]:
		g.progress.runs = 0
		g.settings.sprites = players != 3
		await leave_town("獵人", "普通", D.MAP if players != 3 else "黑潮沼澤", players)
		s = g.sim
		# 隊友開寶箱讓武器進化: 開箱畫面照樣跳出來, 有「收下」可以按
		var mate: Dictionary = s.mates[players - 2]
		var weapon: String = mate.weapons.keys()[0]
		mate.weapons[weapon] = D.WEAPON_MAX_LV
		mate.passives[D.EVOLVE_WITH[weapon]] = 1
		s.chests.append(mate.hero)
		var until := Time.get_ticks_msec() + 3000
		while page() != "loot" and Time.get_ticks_msec() < until:
			await process_frame
		check(page() == "loot" and mate.evolved.has(weapon), "%d 人: 隊友開寶箱進化%s, 跳出開箱畫面 (在 %s, 寶箱 %s)" % [players, weapon, page(), s.loot])
		g.menu_lock = 0
		check(press(g.main_menu, "收下") and page() == "play" and s.loot.is_empty(), "%d 人: 開箱畫面有「收下」可以按" % players)
		for i in 30:  # 一開場就給經驗: 每個人都要拿到升級選項
			s.gems.append(s.hero)
		await frames(3)
		var offered := 0
		for p in s.party():
			offered += int(not s.offer(p).is_empty())
		check(offered == players and s.paused() and page() == "levelup", "%d 人: 每個人都有升級選項, 大家一起停下來選 (%d 人有)" % [players, offered])
		await frames(2)
		var draft: Control = g.main_menu.draft
		var screen_box := Rect2(Vector2.ZERO, g.hud.size)
		var boxes: Array = []
		for p in players:
			for c: Control in draft.cards[p]:
				boxes.append(c.get_global_rect())
		var overlap := 0
		for i in boxes.size():
			for j in range(i + 1, boxes.size()):
				overlap += int(boxes[i].intersects(boxes[j]))
		check(boxes.size() == players * 3 and overlap == 0 and boxes.all(func(b: Rect2) -> bool: return screen_box.encloses(b)), "%d 人同時升級: 每人三張卡都在畫面裡、互相不疊 (%d 張, %d 對疊住: %s)" % [players, boxes.size(), overlap, boxes])
		for p in players:  # 3P、4P 沒接手把: 1P 自己選好以後再按就是幫他們選, 不會一直卡住
			for tries in 9:
				if s.offer(p).is_empty():
					break
				settle()
				g.choose_for(p if p < 2 else 0, 0)
			check(s.offer(p).is_empty() and s.choosing() == (p < players - 1), "%d 人: %dP 選得掉%s" % [players, p + 1, ", 由 1P 代選" if p >= 2 else ""])
		check(page() == "play" and not s.paused(), "%d 人: 全部選完就繼續玩 (在 %s)" % [players, page()])
		await split_checks(players)
		if players == 2:
			await sound_checks()
			hitstop_checks()
			await decor_checks()
		if players == 4:
			await light_checks()
		await play(240.0, 20, true)
		var chosen := 0
		for m in s.mates:
			chosen += int(m.weapons.size() + m.passives.size() > 1)
		check(chosen == players - 1, "%d 人: 每位隊友都選到升級" % players)
		for who in players:  # 每個人武器、被動都裝滿, 還各有一把能進化: 暫停頁最高的情況
			s.swap(who)
			s.weapons = {}
			s.evolved = {}
			s.fused = {}
			s.passives = {}
			for w: String in D.EVOLVE_WITH.keys().slice(who, who + s.weapon_slots):
				s.weapons[w] = D.WEAPON_MAX_LV
			s.passives[D.EVOLVE_WITH[s.weapons.keys()[0]]] = 1
			for skill: String in D.PASSIVES:
				if s.passives.size() < D.PASSIVE_SLOTS:
					s.passives[skill] = 1
			s.swap(who)
		await key(KEY_ESCAPE)
		await frames(2)
		var hp_rows := 0
		for label: Label in g.main_menu.pause_build.find_children("*", "Label", true, false):
			hp_rows += int(label.text.contains("P 血量"))
		check(page() == "pause" and hp_rows == players, "%d 人: 暫停頁每人一行能力 (%d 行)" % [players, hp_rows])
		var screen := Rect2(Vector2.ZERO, g.get_viewport_rect().size)
		var cut: Array = []
		for b: Button in g.main_menu.pages["pause"].find_children("*", "Button", true, false):
			if not screen.encloses(b.get_global_rect()):
				cut.append(b.text)
		var frame: Rect2 = g.main_menu.stack.get_parent().get_global_rect()
		check(cut.is_empty() and screen.encloses(frame), "%d 人: 配置全滿時暫停頁還在畫面內, 每顆按鈕都按得到 (外框 %s, 被切到的 %s)" % [players, frame, cut])
		var reached := {held_text(): true}
		for code: int in [KEY_DOWN, KEY_DOWN, KEY_DOWN, KEY_DOWN, KEY_DOWN]:
			await key(code)
			reached[held_text()] = true
		check(reached.size() == 6 and not reached.has(""), "%d 人: 暫停頁 6 顆按鈕用方向鍵都走得到 (走到 %s)" % [players, reached.keys()])
		g.resume_run()
		await frames(2)
		s.beast_hp = 0.0
		await frames(3)
		await back_to_town("%d 人" % players)
	g.players = 1
	no_errors("多人")

	# ---- 7. 流程的小洞: 升級選項等著選時不能蓋塔、夜裡結束後下一局沒有天亮字卡、結算頁按 F2 不換人數 ----
	await flow_tests()
	await trip_keys()
	no_errors("流程")

	DirAccess.remove_absolute(SAVE)
	for tail in ["", "2", "3", "4", "5", "6", "7", "8"]:  # 壞掉的存檔每次留一份 .bad、.bad2…
		DirAccess.remove_absolute(SAVE + ".bad" + tail)
	print("time: %.1fs" % ((Time.get_ticks_msec() - t0) / 1000.0))
	print("failed: ", failed)
	quit(1 if failed else 0)
