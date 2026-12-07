extends SceneTree
# 自我檢查: Godot_console.exe --headless --path . -s test.gd

var failed := 0

func check(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", what)

func _initialize() -> void:
	var g = load("res://main.gd").new()
	g.reset()
	g.player = Vector2(600, 0)
	g.nodes = [{"pos": Vector2(600, 0), "value": 12}]
	g.step(0.01, Vector2.ZERO)
	check(g.carried == 12 and g.stock == 0, "野外採集只進背包")
	g.player = Vector2(0, 60)
	g.step(0.01, Vector2.ZERO)
	check(g.stock == 12 and g.carried == 0, "回背上入庫")
	g.build_turret()
	check(g.turrets.size() == 1 and g.stock == 2, "蓋砲塔扣資源")
	g.clock = 0.0
	g.step(0.01, Vector2.ZERO)
	check(g.night, "白天結束進夜晚")
	g.clock = 0.0
	g.step(0.01, Vector2.ZERO)
	check(g.day == 2 and g.choosing and not g.night, "天亮換地圖並三選一")
	g.choose(0)
	check(g.damage == 15.0 and not g.choosing, "升級攻擊")
	g.build_turret()
	check(g.walking > 0 and g.turrets.size() == 1, "出發後巨獸行走中")
	for i in 60:
		g.step(0.1, Vector2.ZERO)
	check(g.beast == g.TRAVEL or g.beast.distance_to(g.TRAVEL) < 1.0, "巨獸和主堡前進一段")
	check(g.walking == 0.0 and g.on_back(), "玩家跟著巨獸走")
	g.hp = 0.0
	g.carried = 5
	g.step(0.01, Vector2.ZERO)
	check(g.down > 0 and g.carried == 0, "倒下掉資源")
	g.fort = 0.0
	g.step(0.01, Vector2.ZERO)
	check(g.ended != "", "主堡毀掉結束")
	g.free()
	print("failed: ", failed)
	quit(1 if failed else 0)
