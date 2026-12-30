extends RefCounted
# 介面的測試 (新手提示什麼時候出現、升級卡片寫什麼、結算的獸骨怎麼列)。由 tests/run_tests.gd 呼叫: run(check)

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Meta := preload("res://logic/meta.gd")
const Tips := preload("res://view/tips.gd")
const Cards := preload("res://view/cards.gd")
const Menu := preload("res://view/menu.gd")
const UI := preload("res://view/ui.gd")
const Codex := preload("res://view/codex.gd")
const Hud := preload("res://view/hud.gd")
const RouteMap := preload("res://view/routemap.gd")
const Route := preload("res://logic/route.gd")
const Weapons := preload("res://logic/weapons.gd")
const Units := preload("res://view/units.gd")


static func fresh() -> Sim:
	var s := Sim.new()
	s.reset(1234)
	s.crystals = []
	return s


# 把一隻怪放在英雄和戰車之間的某個情況下, 走一小步: 回傳 [畫面上牠朝左嗎, 牠實際往左走嗎]
static func faces(night: bool, kind: String, hero_off: Vector2, down := 0.0, loot := 0) -> Array:
	var s := fresh()
	s.night = night
	s.clock = 30.0
	s.wave_cd = 999.0
	s.spawn_cd = 999.0
	s.weapons = {}
	var at := s.beast + Vector2(-600, 300)  # 戰車在牠的右上
	s.hero = at + hero_off
	s.down = down
	s.add_enemy(kind, at)
	var e: Sim.Enemy = s.enemies[-1]
	e.awake = true
	e.loot = loot
	var left: bool = Units.heading(s, e, D.ENEMIES[kind].chase).x < e.pos.x
	s.step(1.0 / 30.0, Vector2.ZERO)
	return [left, e.pos.x < at.x, absf(e.pos.x - at.x) > 0.01]


static func facing_tests(check: Callable) -> void:
	# 怪的圖朝哪邊 = 牠實際往哪邊走 (英雄都擺在牠左邊, 戰車在右邊)
	for c: Array in [
		["白天不追人的重甲, 英雄比戰車近: 往英雄走", false, "重甲", Vector2(-120, 0), 0.0, 0],
		["白天的爬行者, 英雄在追的距離外但比戰車近: 往英雄走", false, "爬行者", Vector2(-300, 0), 0.0, 0],
		["夜晚的飛蝠, 英雄在 300 外: 還是追", true, "飛蝠", Vector2(-300, 0), 0.0, 0],
		["夜晚的爬行者, 英雄在 300 外: 去咬戰車", true, "爬行者", Vector2(-300, 0), 0.0, 0],
		["夜晚的爬行者, 英雄很近: 追英雄", true, "爬行者", Vector2(-100, 0), 0.0, 0],
		["夜晚不追人的重甲, 英雄很近: 去咬戰車", true, "重甲", Vector2(-100, 0), 0.0, 0],
		["夜晚英雄倒在旁邊: 去咬戰車", true, "爬行者", Vector2(-100, 0), 5.0, 0],
		["偷到養分的竊食蟲: 往英雄的反方向逃", true, "竊食蟲", Vector2(-100, 0), 0.0, 3],
	]:
		var r: Array = faces(c[1], c[2], c[3], c[4], c[5])
		check.call(r[2] and r[0] == r[1], "怪的朝向: %s (圖朝%s, 實際往%s走%s)" % [c[0], "左" if r[0] else "右", "左" if r[1] else "右", "" if r[2] else ", 沒有動"])


static func run(check: Callable) -> void:
	facing_tests(check)
	# 新手提示: 照順序、符合條件才講、講過不再講
	var s := fresh()
	check.call(Tips.due(s, []) == "移動", "新手提示: 開局先講怎麼移動")
	check.call(Tips.due(s, ["移動"]) == "", "新手提示: 沒有新的事就不講話")
	s.crystals = [{"pos": s.hero + Vector2(Tips.SEE + 200, 0), "hp": D.CRYSTAL_HP}]
	check.call(Tips.due(s, ["移動"]) == "", "新手提示: 晶簇還很遠不講")
	s.crystals[0].pos = s.hero + Vector2(Tips.SEE - 50, 0)
	check.call(Tips.due(s, ["移動"]) == "晶簇", "新手提示: 第一次看到晶簇")
	s.carried = 3
	s.sites = [{"pos": s.hero + Vector2(100, 0), "kind": "神龕", "state": "closed"}]
	check.call(Tips.due(s, ["移動", "晶簇"]) == "神龕" and Tips.ALL["神龕"].length() <= 24, "新手提示: 第一次看到神龕")
	s.sites = []
	check.call(Tips.due(s, ["移動", "晶簇"]) == "身上養分", "新手提示: 第一次身上有養分")
	s.stored = Tips.cheapest()
	check.call(Tips.due(s, ["移動", "晶簇", "身上養分"]) == "蓋塔", "新手提示: 背上的養分夠蓋最便宜的塔")
	s.stored = Tips.cheapest() - 1
	check.call(Tips.due(s, ["移動", "晶簇", "身上養分"]) == "", "新手提示: 養分還不夠蓋塔不講")
	var t := Sim.Tower.new()
	t.kind = "箭塔"
	t.slot = 0
	s.towers.append(t)
	check.call(Tips.due(s, ["移動", "晶簇", "身上養分", "蓋塔"]) == "塔:箭塔", "新手提示: 蓋了第一座塔講那種塔會做什麼")
	check.call(Tips.due(s, ["移動", "晶簇", "身上養分", "蓋塔", "塔:箭塔"]) == "共鳴", "新手提示: 接著講共鳴的金色圈")
	s.clock = Tips.DUSK_WARN - 1.0
	check.call(Tips.due(s, ["移動"]) == "黃昏", "新手提示: 快天黑比其他的優先")
	s.night = true
	check.call(Tips.due(s, []) == "夜晚", "新手提示: 第一個夜晚")
	t.fire = D.FIRE_SPREAD
	check.call(Tips.due(s, ["夜晚"]) == "塔著火", "新手提示: 第一次有塔著火")
	s.state = "lost"
	check.call(Tips.due(s, []) == "", "新手提示: 一局結束後不講")
	# 一句一句講: 講完隔一下才講下一句; 快天黑會插隊; 重置後全部重來
	s = fresh()
	var tips := Tips.new()
	tips.keep = false  # 測試不寫存檔
	tips.seen = []
	tips.step(s, 0.1)
	check.call(tips.text() == "", "新手提示: 開局先等一下")
	tips.step(s, 2.0)
	check.call(tips.showing == "移動" and tips.seen == ["移動"] and tips.text() != "", "新手提示: 講第一句並記成講過")
	s.carried = 1
	tips.step(s, Tips.SHOW - 1.0)
	check.call(tips.showing == "移動", "新手提示: 一句還沒講完不換下一句")
	s.clock = 5.0
	tips.step(s, 0.1)
	check.call(tips.showing == "黃昏", "新手提示: 快天黑直接插隊")
	tips.step(s, Tips.SHOW + 0.1)
	check.call(tips.text() == "", "新手提示: 講完就收起來")
	tips.step(s, Tips.GAP + 0.1)
	check.call(tips.showing == "身上養分", "新手提示: 隔一下再講下一句")
	# 旁邊只有樹或石頭 (crystals 裡有 kind 的) 不講「綠色晶簇」
	var woods := fresh()
	woods.crystals = [{"pos": woods.hero + Vector2(60, 0), "hp": 3.0, "kind": "樹"}]
	check.call(Tips.due(woods, ["移動"]) == "樹石", "新手提示: 旁邊只有樹不講晶簇 (講了「%s」)" % Tips.due(woods, ["移動"]))
	woods.crystals.append({"pos": woods.hero + Vector2(-60, 0), "hp": D.CRYSTAL_HP})
	check.call(Tips.due(woods, ["移動"]) == "晶簇", "新手提示: 樹旁邊有真的晶簇照講")
	# 才剛出現就被快天黑插隊的那句: 不算講過, 之後再講; 已經講了大半的就算講過
	for shown: float in [1.5, Tips.SHOW - 2.0]:
		var cut := fresh()
		cut.crystals = [{"pos": cut.hero + Vector2(60, 0), "hp": D.CRYSTAL_HP}]
		var said := Tips.new()
		said.keep = false
		said.seen = ["移動"]
		said.step(cut, 2.1)
		said.step(cut, shown)
		var first := said.showing
		cut.clock = 5.0
		said.step(cut, 0.1)
		check.call(first == "晶簇" and said.showing == "黃昏" and said.seen.has("晶簇") == (shown > Tips.SHOW * 0.5), "新手提示: 「晶簇」出現 %.1f 秒被快天黑插隊, %s (講過的: %s)" % [shown, "算講過" if shown > Tips.SHOW * 0.5 else "不算講過, 之後再講", said.seen])
	# 新的一局: 上一局講到一半的那句收掉, 講過的照樣記著
	tips.showing = "夜晚"
	tips.left = 6.9
	var told: Array = tips.seen.duplicate()
	tips.new_run()
	check.call(tips.text() == "" and tips.left == 0.0 and tips.seen == told, "新手提示: 新的一局開頭不留上一局講到一半的那句")
	var said_cards: Array = []
	for i in Tips.CARDS.size() + 1:
		said_cards.append(tips.card_tip())
	check.call(said_cards[0] == Tips.CARDS["升級"] and said_cards.count("") == 1 and said_cards[-1] == "", "新手提示: 升級畫面每次講一句, 講完就沒有")
	for kind: String in Tips.FOES:
		tips.showing = "怪:" + kind
		check.call(D.ENEMIES.has(kind) and tips.text().length() > kind.length() + 3 and tips.text().length() <= 32, "新手提示: 遇到%s講牠會做什麼 (%s)" % [kind, tips.text()])
	for id: String in Tips.ALL:  # 「道具:」「塔:」後面要真的有這種東西
		var part := id.split(":")
		check.call(part.size() == 1 or D.TOWERS.has(part[1]) or D.PICKUP_WEIGHTS.has(part[1]), "新手提示: 「%s」指的東西存在" % id)
	tips.on = false
	tips.reset()
	tips.step(fresh(), 5.0)
	check.call(tips.text() == "" and tips.card_tip() == "" and tips.seen.is_empty(), "新手提示: 設定關掉就都不出現, 也不算講過")
	tips.on = true
	tips.reset()
	check.call(tips.seen.is_empty() and tips.card_tip() != "", "新手提示: 重置後會重新出現")
	# 讀寫跟著 game.gd 用的那個存檔 (破解版、測試各用各的), 沒被告知之前不碰玩家的存檔
	var tip_dir := OS.get_user_data_dir().path_join("_test_tips")
	DirAccess.make_dir_recursive_absolute(tip_dir)
	var tip_file := tip_dir.path_join("meta.cfg")
	var other := ConfigFile.new()
	other.set_value("meta", "bones", 7)
	other.set_value("tips", "seen", ["移動"])
	other.save(tip_file)
	tips = Tips.new()
	check.call(tips.seen.is_empty() and tips.path == Tips.SAVE, "新手提示: 建立時不讀檔 (等 game.gd 把舊存檔搬好再讀)")
	tips.read(tip_file)
	check.call(tips.seen == ["移動"], "新手提示: 從指定的存檔讀講過哪些 %s" % [tips.seen])
	tips.seen.append("夜晚")
	tips.save()
	other = ConfigFile.new()
	other.load(tip_file)
	check.call(other.get_value("tips", "seen", []) == ["移動", "夜晚"] and other.get_value("meta", "bones", 0) == 7, "新手提示: 寫回同一個存檔, 其他段落留著")
	tips.read(tip_dir.path_join("沒有這個.cfg"))
	check.call(tips.seen.is_empty(), "新手提示: 換到沒有的存檔就當成都沒講過")
	DirAccess.remove_absolute(tip_file)
	DirAccess.remove_absolute(tip_dir)

	# 升級卡片
	s = fresh()
	s.weapons = {"飛刀": 2}
	var card := Cards.pick_info(s, "飛刀", "1")
	check.call(card.tag == "Lv2 → Lv3" and card.body.contains("2 把") and not card.get("new", false), "升級卡片: 已有的武器寫升到幾級、這一級變什麼")
	check.call(card.notes.size() == 2 and card.notes[0][0].contains("箭塔"), "升級卡片: 寫出和哪種塔共鳴、配哪個被動進化")
	card = Cards.pick_info(s, "旋斧", "2")
	check.call(card.tag == "新武器" and card.new and card.body == D.WEAPONS["旋斧"], "升級卡片: 新武器標「新武器」、寫它是做什麼的")
	var seen := Meta.codex({"weapons": ["飛刀"], "passives": ["力量"]})
	card = Cards.pick_info(s, "旋斧", "2", seen)
	check.call(card.tag == "第一次拿到" and card.first and card.new, "升級卡片: 圖鑑裡從沒拿過的武器標「第一次拿到」")
	check.call(Cards.pick_info(s, "力量", "2", seen).tag == "新被動" and not Cards.pick_info(s, "力量", "2", seen).first, "升級卡片: 以前拿過、這局還沒拿的照舊標「新被動」")
	check.call(not Cards.pick_info(s, "急速", "2").first and Cards.pick_info(s, "急速", "2", seen).first, "升級卡片: 沒給圖鑑就不標第一次")
	check.call(not Cards.pick_info(s, "飛刀", "1", Meta.codex({})).first, "升級卡片: 這局已經有的武器不標第一次")
	# 被動欄滿了、進化要的那個被動拿不到: 不要再叫人去配
	var full := Sim.new()
	full.reset(3)
	full.weapons = {"飛刀": 3}
	var pair: String = D.EVOLVE_WITH["飛刀"]
	check.call(Cards.pair_note(full, "飛刀")[0] == "配〈%s〉可以進化" % pair and (Menu.evolve_line(full, "飛刀")[0] as String).contains("拿被動〈%s〉" % pair), "進化提示: 被動欄還有空位時, 叫人去拿配對的被動")
	for p: String in D.PASSIVES:
		if p != pair and full.passives.size() < D.PASSIVE_SLOTS:
			full.passives[p] = 1
	check.call(full.passives.size() == D.PASSIVE_SLOTS and Cards.pair_note(full, "飛刀")[0] == "被動欄滿了，這局不能進化", "進化提示: 被動欄滿了, 卡片不再寫「配〈%s〉可以進化」 (%s)" % [pair, Cards.pair_note(full, "飛刀")[0]])
	check.call((Menu.evolve_line(full, "飛刀")[0] as String).begins_with("被動欄滿了"), "進化提示: 被動欄滿了, 暫停頁不再叫人去拿拿不到的被動 (%s)" % Menu.evolve_line(full, "飛刀")[0])
	full.passives.erase(full.passives.keys()[0])
	full.passives[pair] = 1
	check.call(Cards.pair_note(full, "飛刀")[0] == "升到滿級就能進化", "進化提示: 已經有配對的被動, 照舊寫升到滿級")
	s.weapons["飛刀"] = D.WEAPON_MAX_LV - 1
	check.call(Cards.pick_info(s, "飛刀", "1").tag.ends_with("滿級"), "升級卡片: 升到滿級會寫滿級")
	s.towers.append(t)
	check.call(Cards.pick_info(s, "飛刀", "1").notes[0][0].contains("+%d%%" % roundi(D.RESONANCE_WEAPON * 100)), "升級卡片: 背上有配對的塔就寫加多少傷害")
	card = Cards.pick_info(s, "急速", "3")
	check.call(card.tag == "新被動" and card.body.contains(" → ") and card.notes.size() == 1 and card.notes[0][1] == UI.BRIGHT, "升級卡片: 新被動標「新被動」、寫效果和現在 → 之後; 武器進化要配的被動會標亮")
	check.call(Cards.pick_info(s, "烤肉", "1").body == D.SNACKS["烤肉"], "升級卡片: 烤肉和養分包也有卡片")
	for id in D.WEAPONS.keys() + D.PASSIVES.keys() + D.SNACKS.keys():
		var any := Cards.pick_info(fresh(), id, "1")
		check.call(any.title == id and any.body != "" and UI.MARK.has(id), "升級卡片: %s 有名字、說明和小圖" % id)
	for kind in D.TOWERS:
		check.call(UI.MARK.has(kind), "蓋塔列: %s 有小圖" % kind)
	# 寶箱卡片: 照 logic/chest.gd 寫的那一行字拆出來
	card = Cards.loot_info("飛刀 Lv3")
	check.call(card.icon == "飛刀" and card.tag == "升到 Lv3" and card.body.contains("2 把"), "寶箱卡片: 武器升級")
	card = Cards.loot_info("急速 Lv2")
	check.call(card.icon == "急速" and card.tag == "升到 Lv2" and card.body == D.PASSIVES["急速"], "寶箱卡片: 被動升級")
	card = Cards.loot_info("飛刀 進化成 %s" % D.EVOLVED["飛刀"][0])
	check.call(card.gold and card.title == D.EVOLVED["飛刀"][0] and card.body == D.EVOLVED["飛刀"][1], "寶箱卡片: 進化")
	card = Cards.loot_info("2P：落雷＋飛刀 合體成 雷刃")
	check.call(card.key == "2P" and card.gold and card.title == "雷刃" and card.body.contains("千刃") and card.body.contains("雷暴") and card.notes[0][0].contains("空出一格"), "寶箱卡片: 合體寫出哪兩把合成什麼、空出一格 %s" % [card])
	var mix := fresh()
	mix.weapons = {"飛刀": 5, "落雷": 3}
	mix.evolved = {"飛刀": true}
	check.call(Cards.pick_info(mix, "落雷", "1").notes.any(func(n: Array) -> bool: return n[0] == "進化後和〈千刃〉合成〈雷刃〉，空出一格"), "升級卡片: 寫出進化後和誰合體")
	mix.weapons["落雷"] = 5
	mix.evolved["落雷"] = true
	check.call(Hud.fuse_ready(mix) and Menu.evolve_line(mix, "飛刀")[0].contains("開寶箱就合體"), "合體: 湊齊兩把, 寶箱箭頭和暫停頁都提醒")
	mix.fused = {"飛刀": "落雷"}
	mix.dealt = {Sim.dealt_key(0, "飛刀"): 100.0, Sim.dealt_key(0, "落雷"): 50.0}
	check.call(not Hud.fuse_ready(mix) and Menu.evolve_line(mix, "飛刀")[0] == "〈千刃〉和〈雷暴〉合成一格" and Menu.cell_hurt(mix, 0, "落雷＋飛刀") == 150.0, "合體: 暫停頁寫是哪兩把, 傷害加起來")
	card = Cards.loot_info("2P：旋斧 Lv2")
	check.call(card.key == "2P" and card.icon == "旋斧", "寶箱卡片: 多人時標出是誰開的")
	check.call(Cards.loot_info("獸骨 +%d（帶回城鎮）" % D.CHEST_BONES).title == "獸骨 +%d" % D.CHEST_BONES, "寶箱卡片: 獸骨")

	# 結算畫面列的獸骨: 最後一列要和真的拿到的一樣
	s = fresh()
	s.day = 4
	s.kills = 500
	s.loot_bones = 6
	s.state = "lost"
	var lines := Menu.bone_lines(s, 0)
	check.call(int(lines.back()[1]) == Meta.reward(s) and lines.size() == 4, "結算: 輸的時候列天數、擊殺、寶箱獸骨, 合計和實際拿到的一樣")
	var sum := 0
	for line: Array in lines.slice(0, lines.size() - 1):
		sum += int(line[1])
	check.call(sum == Meta.reward(s), "結算: 普通難度每一列加起來就是合計")
	s.state = "won"
	s.day = D.NIGHTS_TO_WIN
	s.boss_killed = true
	s.difficulty = "困難"
	lines = Menu.bone_lines(s, 2)
	check.call(int(lines.back()[1]) == Meta.farmed({"jobs": {"農夫": 2}}, Meta.reward(s)) and lines.size() == 8, "結算: 過關、頭目、難度、農夫都列出來, 合計和實際拿到的一樣")

	# 結算畫面的傷害: 一萬以下寫整數, 以上寫幾萬
	check.call(Menu.short_num(0.4) == "0" and Menu.short_num(9999.4) == "9999" and Menu.short_num(12345.0) == "1.2萬", "結算: 傷害的寫法 %s %s" % [Menu.short_num(9999.4), Menu.short_num(12345.0)])

	# 升級小框的標籤: 新武器、升級、快能進化 三種分得開
	s = fresh()
	s.weapons = {"飛刀": D.WEAPON_MAX_LV - 1, "旋斧": 1}
	s.passives = {D.EVOLVE_WITH["飛刀"]: 1}
	var tags := ["飛刀", "旋斧", "落雷", D.SNACKS.keys()[0]].map(func(id: String) -> String: return Hud.offer_tag(s, id)[1])
	check.call(tags == ["evolve", "up", "new", ""], "升級小框: 快能進化、升級、新武器、補給各是哪一種標籤 (%s)" % [tags])

	# 遠征路線的地圖: 站不重疊、路不交叉也不壓到別站的圖和名牌; 一站接的兩站, 前面那站比現在高、後面那站比現在低; 同一局每次都一樣
	var messy := []
	for i in 60:
		var r: Array = Route.make(i * 131 + 7, D.MAPS.keys())
		var who: String = (D.BOSSES + [D.LAST_BOSS])[i % 4]
		var wide: int = RouteMap.PAPER.keys()[i % 2]
		var plates: Array = r.map(func(n: Dictionary) -> float: return RouteMap.plate_width("1　" + n.kind))
		var plan := RouteMap.plan(r, who, wide, plates)
		var upper: bool = range(r.size()).all(func(k: int) -> bool: return r[k].next.size() < 2 or (plan.at[r[k].next[0]].y < plan.at[k].y and plan.at[k].y < plan.at[r[k].next[1]].y))
		if not RouteMap.clean(plan) or not upper or plan.at != RouteMap.plan(r, who, wide, plates).at:
			messy.append(i)
	check.call(messy.is_empty(), "路線圖: 60 張都排得開 (排不開的種子 %s)" % [messy])

	# 暫停頁: 每把武器還差什麼才能進化
	s = fresh()
	s.weapons = {"飛刀": 2}
	s.passives = {}
	var need: String = D.EVOLVE_WITH["飛刀"]
	var into: String = D.EVOLVED["飛刀"][0]
	var line := Menu.evolve_line(s, "飛刀")
	check.call(line[0].contains("升到 %d 級" % D.WEAPON_MAX_LV) and line[0].contains(need) and line[0].contains(into) and not line[1], "暫停頁: 等級不夠、少被動時兩個都寫出來 (%s)" % line[0])
	s.weapons["飛刀"] = D.WEAPON_MAX_LV
	line = Menu.evolve_line(s, "飛刀")
	check.call(not line[0].contains("升到") and line[0].contains(need), "暫停頁: 滿級了只寫還少的被動 (%s)" % line[0])
	s.passives[need] = 1
	line = Menu.evolve_line(s, "飛刀")
	check.call(line[0].contains("開寶箱") and line[1], "暫停頁: 條件都湊齊就提醒開寶箱, 標金色 (%s)" % line[0])
	s.evolved["飛刀"] = true
	line = Menu.evolve_line(s, "飛刀")
	check.call(line[0].contains("已進化") and line[0].contains(into), "暫停頁: 進化過的寫已進化 (%s)" % line[0])

	# 圖鑑: 每種怪都有說明; 沒看過的不露名字, 看過的寫名字、說明、怎麼進化或打倒幾隻
	for kind in D.ENEMIES:
		check.call(Codex.NOTES.has(kind) and Codex.NOTES[kind].length() <= 30, "圖鑑: 「%s」有一句說明" % kind)
	var book := Meta.codex({"weapons": ["飛刀"], "evolved": [], "passives": ["急速"], "slain": {"重甲": 7}})
	var all: int = D.WEAPONS.size() + D.EVOLVED.size() + D.PASSIVES.size() + D.ENEMIES.size()
	check.call(Codex.count(book) == [3, all], "圖鑑: 收集數 %s" % [Codex.count(book)])
	var e := Codex.entry(book, "weapons", "飛刀", [])
	check.call(e.name == "飛刀" and e.note.contains(D.EVOLVE_WITH["飛刀"]) and e.note.contains(D.EVOLVED["飛刀"][0]), "圖鑑: 拿過的武器寫怎麼進化 (%s)" % e.note)
	e = Codex.entry(book, "evolved", "飛刀", [])
	check.call(e.name == "？？？" and e.note.contains("開寶箱"), "圖鑑: 拿過武器但還沒進化, 提示怎麼進化 (%s)" % e.note)
	var mixed := Meta.codex({"weapons": ["飛刀"], "evolved": ["飛刀"], "fused": ["落雷＋飛刀"]})
	check.call(Codex.entry(mixed, "evolved", "飛刀", []).note.contains("合體過：〈雷刃〉"), "圖鑑: 進化那格寫合體過什麼 (%s)" % Codex.entry(mixed, "evolved", "飛刀", []).note)
	e = Codex.entry(book, "evolved", "旋斧", [])
	check.call(e.name == "？？？" and not e.note.contains("旋斧"), "圖鑑: 連武器都還沒拿過的進化不露名字 (%s)" % e.note)
	var locked: String = D.UNLOCKS.keys()[0]
	check.call(Codex.entry(book, "weapons", locked, []).note.contains("鐵匠鋪") and not Codex.entry(book, "weapons", locked, [locked]).note.contains("鐵匠鋪"), "圖鑑: 還沒解鎖的武器提示去鐵匠鋪")
	e = Codex.entry(book, "passives", "急速", [])
	check.call(e.note.contains("飛刀"), "圖鑑: 被動寫能讓哪些武器進化 (%s)" % e.note)
	check.call(not Codex.entry(book, "weapons", "飛刀", []).note.contains("傷害"), "圖鑑: 沒記過傷害的武器不寫傷害")
	book.hurt["飛刀"] = 48210
	check.call(Codex.entry(book, "weapons", "飛刀", []).note.ends_with("單局最多打出 4.8萬 傷害。") and Codex.amount(950.4) == "950", "圖鑑: 武器寫單局最多打出多少傷害 (%s)" % Codex.entry(book, "weapons", "飛刀", []).note)
	e = Codex.entry(book, "slain", "重甲", [])
	check.call(e.name == "重甲" and e.note.contains("7 隻"), "圖鑑: 打倒過的怪寫隻數 (%s)" % e.note)
	check.call(Codex.entry(book, "slain", "爬行者", []).name == "？？？", "圖鑑: 沒打倒過的怪不露名字")
	check.call(e.note.begins_with("血量多・速度慢・咬人重。") and Codex.traits("角獸王").begins_with("頭目") and Codex.traits("自爆蟲").contains("不直接咬人"), "圖鑑: 怪的血量、速度、咬人多痛 (%s)" % e.note)
	for id in D.ENEMIES:
		check.call(Codex.traits(id).ends_with("。"), "圖鑑: 每種怪都有特徵 %s" % id)
	var rec := Menu.records_line({"runs": 7, "wins": 2, "codex": {"slain": {"爬行者": 40, "角獸王": 1}}, "best": {"kills": 812, "level": 23, "days": 4}})
	check.call(rec == "出征 7 次・過關 2 次・總共打倒 41 隻　｜　單局最多擊殺 812・最高 Lv 23・最多撐過 4 天" and Menu.records_line({}).begins_with("出征 0 次"), "圖鑑頁的個人紀錄 %s" % rec)
	var st := Sim.new()
	st.reset(1)
	check.call(Menu.stat_line(st) == "血量 %d／%d" % [ceili(st.hero_hp), roundi(st.hero_max)], "暫停頁能力: 一開始只寫血量 %s" % Menu.stat_line(st))
	st.power += 0.3
	st.haste *= 1.1
	st.haste *= 1.1
	st.armor = 0.12
	st.regen = 1.0
	st.hero_speed *= 1.12
	st.magnet += 40.0
	st.tower_power = 0.08
	check.call(Menu.stat_line(st).ends_with("・傷害 +30%・武器冷卻快 21%・受到的傷害 -12%・每秒回 1 點血・移動速度 +12%・撿東西範圍 +40・塔的傷害 +8%"), "暫停頁能力: 加過的都寫出來 %s" % Menu.stat_line(st))
	var pc := Sim.new()
	pc.reset(1)
	var held: Dictionary = pc.passives
	pc.passives["力量"] = 1
	pc.power += 0.15
	var snap := [pc.power, pc.hero_hp, pc.hero_max, pc.beast_max, pc.rerolls, pc.passives.duplicate()]
	check.call(Cards.passive_change(pc, "力量") == "傷害 +15% → +30%", "被動卡: 力量 現在 → 之後 %s" % Cards.passive_change(pc, "力量"))
	check.call(Cards.passive_change(pc, "體魄") == "血量上限 %d → %d" % [roundi(pc.hero_max), roundi(pc.hero_max) + 20], "被動卡: 體魄 %s" % Cards.passive_change(pc, "體魄"))
	check.call(Cards.passive_change(pc, "護甲") == "受到的傷害 -0% → -12%" and Cards.passive_change(pc, "急速") == "武器冷卻快 0% → 10%", "被動卡: 護甲、急速 %s %s" % [Cards.passive_change(pc, "護甲"), Cards.passive_change(pc, "急速")])
	check.call(Cards.passive_change(pc, "飛刀") == "", "武器卡沒有這一行")
	check.call([pc.power, pc.hero_hp, pc.hero_max, pc.beast_max, pc.rerolls, pc.passives] == snap and is_same(pc.passives, held), "被動卡: 算完把 sim 還原 (同一個字典)")
	for id in D.PASSIVES:
		check.call(Cards.passive_change(pc, id).contains(" → "), "每個被動都有現在 → 之後: %s %s" % [id, Cards.passive_change(pc, id)])
	check.call(Cards.pick_info(pc, "力量", "1").body == "傷害 +15% → +30%", "被動卡片內容裡有這一行")
	var ev := Sim.new()
	ev.reset(1)
	ev.weapons = {"飛刀": D.WEAPON_MAX_LV}
	check.call(not Hud.evolve_ready(ev), "寶箱箭頭: 滿級但沒有配對的被動, 不寫能進化")
	ev.passives["急速"] = 1
	check.call(Hud.evolve_ready(ev) and ev.weapons.keys().all(func(w: String) -> bool: return Weapons.can_evolve(ev, w)), "寶箱箭頭: 條件湊齊寫能進化 (和 Weapons.can_evolve 一致)")
	ev.evolved["飛刀"] = true
	check.call(not Hud.evolve_ready(ev), "寶箱箭頭: 已經進化過的不算")
	ev.add_mates(1)
	ev.mates[0].weapons = {"長矛": D.WEAPON_MAX_LV}
	ev.mates[0].passives = {"腳程": 1}
	ev.mates[0].evolved = {}
	check.call(Hud.evolve_ready(ev), "寶箱箭頭: 2P 能進化也算")
	check.call(Menu.found_line([]) == "" and Menu.found_line(["飛刀", "重甲"]) == "圖鑑新收錄：飛刀、重甲" and Menu.found_line(["a", "b", "c", "d", "e", "f", "g"]).ends_with("e 等 7 項"), "結算: 圖鑑新收錄那一行 %s" % Menu.found_line(["a", "b", "c", "d", "e", "f", "g"]))

	# 字級: 介面只用 view/ui.gd 的四級, 最小 16 (畫面縮小後更小的中文字讀不清楚)
	check.call(UI.SMALL >= 16 and UI.TEXT >= 20 and UI.TEXT < UI.HEAD and UI.HEAD < UI.HUGE, "字級: 最小 16、要看的數字 20 以上")
	# 新手提示要短: 一句話一件事
	for id: String in Tips.ALL:
		check.call(Tips.ALL[id].length() <= 24, "新手提示: 「%s」那句不超過 24 個字 (%d 個)" % [id, Tips.ALL[id].length()])
