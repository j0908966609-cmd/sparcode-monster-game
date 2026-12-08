extends SceneTree
# 自我檢查: Godot_console.exe --headless --path . -s test.gd

var failed := 0

func check(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", what)

# 走到下一個空格再蓋
func to_free(g) -> void:
	for x in range(-3, 4):
		for y in range(-2, 3):
			if g.cell_free(Vector2(x, y) * g.CELL):
				g.board_pos = Vector2(x, y) * g.CELL
				return

func _initialize() -> void:
	var g = load("res://main.gd").new()
	g.reset()
	g.player = Vector2(600, 0)
	g.nodes = [{"pos": Vector2(600, 0), "kind": "木", "value": 12, "hits": 4, "shake": 0.0, "look": 0}]
	g.step(0.1, Vector2.RIGHT * 0.001)
	check(g.nodes[0].hits == 4, "移動中不採集")
	g.step(0.1, Vector2.ZERO)
	check(g.carried["木"] == 0 and g.swing > 0, "要揮幾下才拿得到")
	for i in 20:
		g.step(0.1, Vector2.ZERO)
	check(g.carried["木"] == 12 and g.stock["木"] == 0, "野外採集只進背包")
	g.player = Vector2(0, 60)
	g.step(0.01, Vector2.ZERO)
	check(g.stock["木"] == 12 and g.carried["木"] == 0, "回背上入庫")
	g.stock["石"] = 2
	g.build("箭塔")
	check(g.turrets.is_empty(), "在地面不能蓋")
	g.board()
	check(g.aboard, "靠近巨獸可以上龍背")
	var clock_before: float = g.clock
	g.step(1.0, Vector2.ZERO)
	check(g.clock == clock_before, "建造中時間暫停")
	g.board_pos = Vector2.ZERO
	g.build("箭塔")
	check(g.turrets.is_empty(), "主堡上不能蓋")
	to_free(g)
	g.stock["石"] = 0
	g.build("箭塔")
	check(g.turrets.is_empty() and g.stock["木"] == 12, "缺石頭蓋不了也不扣")
	g.stock["石"] = 2
	g.build("箭塔")
	check(g.turrets.size() == 1 and g.stock["木"] == 4 and g.stock["石"] == 0, "蓋箭塔扣資源")
	g.stock = {"木": 10, "石": 6, "礦": 2}
	g.fort = 50.0
	g.upgrade_fort()
	check(g.fort_lv == 2 and g.fort == 300.0 and g.stock["礦"] == 0 and g.tower_cap() == 6, "主堡升級")
	g.stock = {"木": 99, "石": 99, "礦": 99}
	g.build("砲塔")
	check(g.turrets.size() == 1, "同一格不能蓋兩個")
	for i in 10:
		to_free(g)
		g.build("砲塔")
	check(g.turrets.size() == 6, "塔有上限")
	g.board_pos = g.STAIRS
	g.step(0.01, Vector2.ZERO)
	check(not g.aboard and g.near_beast(), "走下樓梯回地面")
	g.monsters = [{"pos": Vector2(900, 0), "hp": 1.0}, {"pos": Vector2(940, 0), "hp": 1.0}]
	g.shoot(Vector2(800, 0), 280, 5, 70)
	check(g.monsters.is_empty(), "砲塔炸一片")
	g.monsters = []
	var x: float = g.beast.x
	for i in 100:
		g.step(0.1, Vector2.ZERO)
	check(g.beast.x > x + 200, "白天巨獸往前走")
	check(g.monsters.is_empty(), "白天沒有怪")
	g.clock = 0.0
	g.step(0.01, Vector2.ZERO)
	check(g.night and g.wave == 1 and g.monsters.size() == 10, "入夜第一波")
	x = g.beast.x
	g.wave_cd = 0.0
	g.step(0.01, Vector2.ZERO)
	check(g.wave == 2 and g.beast.x == x, "夜晚一波接一波, 巨獸停下")
	g.gems = []
	g.clock = 0.0
	g.step(0.01, Vector2.ZERO)
	check(g.day == 2 and not g.night and g.monsters.is_empty(), "天亮黑潮退去")
	g.picks = []
	g.hp = 0.0
	g.carried["石"] = 5
	g.step(0.01, Vector2.ZERO)
	check(g.down > 0 and g.carried["石"] == 0, "倒下掉資源")
	g.fort = 0.0
	g.step(0.01, Vector2.ZERO)
	check(g.ended != "", "主堡毀掉結束")
	g.reset()
	g.monsters = [{"pos": g.player + Vector2(100, 0), "hp": 1.0}]
	g.attack(0.01)
	check(g.monsters.is_empty() and g.gems.size() == 1, "打死掉經驗")
	check(g.pops.size() == 1, "打死有碎片")
	var tough := {"pos": g.player + Vector2(40, 0), "hp": 999.0}
	g.monsters = [tough]
	g.hurt(tough, 10, g.player)
	check(tough.flash > 0 and tough.kb.x > 0, "被打會閃白、往後退")
	var spot0: Vector2 = tough.pos
	g.step(0.1, Vector2.ZERO)
	check(tough.pos.x > spot0.x - 1, "擊退蓋過追玩家")
	g.monsters = []
	g.gems = []
	for i in g.need():
		g.gems.append(g.player)
	g.collect(0.01)
	check(g.level == 2 and g.picks.size() == 3, "撿滿經驗升級三選一")
	var before: float = g.clock
	g.step(1.0, Vector2.ZERO)
	check(g.clock == before, "選升級時暫停")
	g.picks = ["旋斧", "落雷", "力量"]
	g.pick(0)
	check(g.weapons["旋斧"] == 1 and g.picks.is_empty(), "拿到新武器")
	g.monsters = [{"pos": g.player + Vector2(40, 0), "hp": 1.0}]
	g.cds["弓"] = 9.0
	g.attack(0.01)
	check(g.monsters.is_empty(), "旋斧砍得到")
	g.weapons = {"落雷": 1}
	g.monsters = [{"pos": g.player + Vector2(300, 0), "hp": 1.0}]
	g.attack(0.01)
	check(g.monsters.is_empty(), "落雷劈得到")
	g.update_hud()
	# 地形
	g.reset()
	g.rivers = []
	g.patches = [{"pos": Vector2(1000, 0), "kind": "沼澤", "r": 96.0}, {"pos": Vector2(2000, 0), "kind": "岩石", "r": 56.0}]
	check(g.travel(Vector2(1000, 0), Vector2(10, 0)) == Vector2(1005, 0), "沼澤走比較慢")
	check(g.travel(Vector2(1940, 0), Vector2(30, 0)).distance_to(Vector2(2000, 0)) >= 55.9, "岩石穿不過")
	g.patches = [{"pos": Vector2(1000, 0), "kind": "熔岩", "r": 96.0}]
	g.player = Vector2(1000, 0)
	g.step(0.5, Vector2.ZERO)
	check(g.hp < g.max_hp, "熔岩扣血")
	# 角色
	g.reset()
	g.selecting = true
	g.step(1.0, Vector2.ZERO)
	check(g.clock == g.DAY_LEN, "選角色時暫停")
	for id in g.HEROES:
		g.reset()
		g.choose_hero(id)
		g.monsters = [{"pos": g.player + Vector2(100, 0), "hp": 5.0}]
		g.use_skill()
		check(g.skill_cd > 0 and (g.monsters.is_empty() or g.frozen > 0), id + "技能有效")
		g.update_hud()
	var spot: Vector2 = g.monsters[0].pos
	g.cds = {"弓": 99.0, "旋斧": 99.0, "落雷": 99.0}
	g.step(0.1, Vector2.ZERO)
	check(g.monsters[0].pos == spot, "冰封的怪不動")
	# NPC
	g.reset()
	g.patches = []
	g.stock = {"木": 99, "石": 99, "礦": 99}
	g.board()
	for id in ["商人屋", "兵營", "弓手屋"]:
		to_free(g)
		g.build_house(id)
	check(g.houses.size() == 2, "房屋上限跟主堡等級")
	var stone: int = g.stock["石"]
	g.board_pos = g.houses[0].pos
	g.trade(0)
	check(g.stock["石"] == stone + 3, "和商人交易")
	g.board_pos = Vector2(180, 120)
	g.trade(0)
	check(g.stock["石"] == stone + 3, "離商人太遠不能交易")
	g.night = true
	g.board()
	g.leave()
	g.board()
	check(not g.aboard, "晚上不能上龍背")
	g.night = false
	g.run_houses(0.1)
	check(g.soldiers.size() == 1, "兵營招兵")
	g.monsters = [{"pos": Vector2(200, 80), "hp": 20.0}]
	for i in 80:
		g.run_houses(0.1)
	check(g.monsters.is_empty(), "士兵打怪")
	g.houses = [{"pos": Vector2(0, 80), "kind": "弓手屋", "cd": 0.0}]
	g.soldiers = []
	g.monsters = [{"pos": Vector2(100, 80), "hp": 1.0}]
	g.run_houses(0.1)
	check(g.monsters.is_empty(), "弓手屋射怪")
	g.update_hud()
	g.reset()
	g.patches = []
	g.rivers = [1000.0]
	var wet: Vector2 = Vector2(g.river_x(1000.0, 400.0), 400)
	check(g.terrain_at(wet) == "湖" and g.travel(wet, Vector2(0, 10)).y < 406, "河裡走得慢")
	g.rivers = [0.0]
	check(g.travel(Vector2(0, 60), Vector2(0, 10)) == Vector2(0, 70), "巨獸腳下過河不受影響")
	g.rivers = []
	g.patches = [{"pos": Vector2(2000, 0), "kind": "高台", "r": g.CLIFF_R}]
	check(g.travel(Vector2(1860, 0), Vector2(40, 0)).distance_to(Vector2(2000, 0)) >= g.CLIFF_R - 0.1, "高台爬不上去")
	g.free()
	print("failed: ", failed)
	quit(1 if failed else 0)
