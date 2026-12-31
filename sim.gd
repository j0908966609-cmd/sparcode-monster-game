extends RefCounted
# 遊戲狀態和每幀的主流程 (不碰畫面和節點, 方便無頭測試)
# 各功能的細節在 logic/ 底下, 一個功能一個檔案

const D := preload("res://data.gd")
const Hero := preload("res://logic/hero.gd")
const Deck := preload("res://logic/deck.gd")
const Climb := preload("res://logic/climb.gd")
const Trig := preload("res://logic/trig.gd")
const Enemies := preload("res://logic/enemies.gd")
const Weapons := preload("res://logic/weapons.gd")
const Gather := preload("res://logic/gather.gd")
const Collide := preload("res://logic/collide.gd")
const Terrain := preload("res://logic/terrain.gd")
const Levelup := preload("res://logic/levelup.gd")
const Towers := preload("res://logic/towers.gd")
const Works := preload("res://logic/works.gd")
const Chest := preload("res://logic/chest.gd")
const Meta := preload("res://logic/meta.gd")
const Pickups := preload("res://logic/pickups.gd")
const Npc := preload("res://logic/npc.gd")
const Bet := preload("res://logic/bet.gd")
const Early := preload("res://logic/early.gd")
const Parts := preload("res://logic/parts.gd")
const Route := preload("res://logic/route.gd")
const Trip := preload("res://logic/trip.gd")

class Enemy:
	var kind: String
	var pos: Vector2
	var hp: float
	var max_hp: float
	var flash := 0.0
	var kb := Vector2.ZERO
	var cd := 0.0
	var awake := false  # 白天的怪醒來前在原地等
	var slow := 0.0  # 被寒霜減速的剩餘秒數
	var slow_mul := 1.0  # 減速時的速度倍率
	var iced := false  # 現在的減速是不是冰霜塔凍的 (D-053 提議中: 砲塔炸到會冰碎)
	var freeze := 0.0  # 被沙漏停住的剩餘秒數 (不動、不咬、不吐)
	var climb := 0  # D-063 提議中: 爬樓梯爬到哪了 (logic/climb.gd 的 enum)
	var dizzy := 0.0  # 被踢下樓梯, 還要暈幾秒
	var elite := false  # 精英: 血多、不會被擊退, 死掉掉寶箱
	var bound := false  # 破石像叫醒的 (D-058 提議中): 精英死掉不掉寶箱, 全部打完才由石像掉一個
	var loot := 0  # 竊食蟲偷走的養分 (打死掉回來)
	var stage := 0  # 空王打到第幾段 (0～2)
	var rush := 0  # 角獸王的衝撞做到哪 (logic/enemies.gd 的 WINDUP、RUSH、DIZZY; 0 = 沒有)
	var rush_t := 0.0  # 預告或撞暈還剩幾秒
	var rush_warn := 0.0  # 這次預告總共幾秒 (畫面算路線長到哪)
	var rush_from := Vector2.ZERO  # 從哪裡、往哪個方向、衝多遠: 預告開始時就固定
	var rush_dir := Vector2.ZERO
	var rush_len := 0.0
	var rush_gone := 0.0  # 已經衝了多遠
	var rush_left := 0  # 後面還要連衝幾次
	var rush_hit: Array[int] = []  # 這一次已經撞過哪幾位玩家

class Tower:
	var kind: String
	var slot: int
	var lv := 1
	var cd := 0.0
	var fire := 0.0  # D-057 提議中: 著火, 再幾秒會燒到隔壁 (0 = 沒著火)
	var douse := 0.0  # 有人在旁邊撲滅了幾秒
	var caught := false  # 這把火是隔壁燒過來的

class Bolt:  # 吐酸者的酸液
	var pos: Vector2
	var vel: Vector2
	var t := 3.0

var rng := RandomNumberGenerator.new()

var state := "play"  # play / won / lost
var outro := 0.0  # 過關後還剩幾秒進結算 (D-091 提議中): 黑潮退去, 可以走動, 不打怪、不採集
var bodies: Array[Rect2] = []  # 倒下的頭目腳底佔的方框: 會擋路 (D-091 提議中)
var night := false
var day := 1
var clock := 0.0
var endless := false  # 無盡模式 (提議中): 撐過最後一晚也不過關, 一直打到戰車被攻破; 每局開始時 game.gd 設定
var biters := 0  # 這一步有幾隻怪在打戰車 (最多 D.BEAST_BITERS): 音樂和咬木頭的聲音照這個變緊
var late := false  # 頭目局最後一晚時鐘走完了、頭目還活著 (加時): 之後頭目一死就天亮, 不等下一次每 5 秒的檢查
var rest := 0.0  # D-038 休整還剩幾秒 (白天時鐘走完後是入夜前的備戰, 天亮後是出發前的整頓)
var bet := 0  # D-056 提議中: 今晚加碼幾級 (logic/bet.gd)
var bet_t := 0.0  # 全隊在圖騰的圈裡站了幾秒
var early_t := 0.0  # D-061 提議中: 全隊在提早開打的圈裡站了幾秒 (logic/early.gd)
var wave_cd := 0.0
var spawn_cd := 0.0
var fill_cd := 0.0  # 夜晚怪太少時, 多久後補下一隻
var events_done: Array[String] = []  # 這個夜晚已經發生過的事件
var alert := ""  # 事件提示 (給畫面顯示)
var alert_t := 0.0  # 提示還要顯示幾秒
var squad: Array[Enemy] = []  # 最近一次衝鋒隊的那幾隻 (只給畫面指方向; 平常每波也有衝鋒者, 不能只看種類)

var sight := Vector2.ZERO  # 螢幕比 16:10 寬或高時, 鏡頭往左右、上下看得到多遠: 怪也不生在這裡面 (D-078 提議中; game.gd 設定)
var beast := Vector2.ZERO
var beast_hp := 0.0
var beast_max := 0.0
var stored := 0  # 巨獸身上的養分
var slots := D.BASE_SLOTS  # 能蓋塔的格子數 (戰車等級, logic/meta.gd 的 wagon)
var ride := 0.0  # 這一步戰車往前走了多少 (站在車上的人跟著走, logic/deck.gd)
var wagon_lv := 0  # 戰車等級 (0 = Lv1): 塔位畫在哪、車身多長 (D.WAGON_SLOTS、D.WAGON_BODY)
var beast_armor := 0.0  # 巨獸受到的傷害減幾成 (戰車等級)
var rails := 0  # 這局加了幾次護欄 (logic/works.gd)
var parts_on := false  # D-060 提議中: 這局天亮有沒有車廂件三選一 (遊戲出城時打開; 測試和機器人預設沒有)
var parts: Array[String] = []  # 這局裝上車的車廂件 (logic/parts.gd)
var shelf: Array[String] = []  # 非空: 天亮了, 等玩家從這三個挑一個 (遊戲暫停)
var part_t := 0.0  # 寒霧、尖刺下一次還要幾秒
var roared := false  # 猛獁最後一吼 (D-054 提議中) 這局吼過沒
var cargo_cap := D.CARGO_CAP  # 馬車能裝的木頭、石頭各幾個 (戰車等級)

var hero := Vector2.ZERO
var hero_hp := 0.0
var hero_max := 0.0
var hero_speed := 0.0
var down := 0.0
var carried := 0
var magnet := 0.0
var power := 1.0  # 傷害倍率
var armor := 0.0  # 受到的傷害減少比例
var haste := 1.0  # 武器冷卻變快的倍率
var regen := 0.0  # 每秒回血
var tower_power := 0.0  # 塔的傷害加成 (被動「築塔」; 大家共用)
var rail := 0.0  # D-063 提議中: 在甲板邊往外推了幾秒 (logic/deck.gd)
var air := 0.0  # 跳下車還要幾秒落地
var air_from := Vector2.ZERO  # 從哪裡跳、落在哪 (腳底, 相對巨獸)
var air_to := Vector2.ZERO
var kills := 0
var dealt := {}  # 這局每把武器、每座塔打出多少傷害 {dealt_key(): 傷害}, 只給結算畫面看, 不影響結果
var source := ""  # 現在是誰在打 (寫進 dealt 的鍵); 空的就不記 (震波、地形)
var actor := 0  # 現在輪到第幾位 (0 = 1P); 跟著 swap 換
var slain := {}  # 這局每種怪打倒幾隻 {種類: 隻數}, 一局結束記進圖鑑 (logic/meta.gd note_codex), 不影響結果
var boss_run := false  # 這局有頭目
var threat := 0  # 威脅等級: 打倒頭目的次數, 越高怪越強
var boss_killed := false
var hero_kind := "獵人"
var difficulty := "普通"
var locked: Array = []  # 還沒在鐵匠鋪解鎖的武器, 不會出現在升級選項

var level := 1
var xp := 0
var route: Array = []  # 遠征路線 (D-050 提議中, logic/route.gd): 空的 = 沒有開, 整局同一張地圖
var node := 0  # 現在在路線的哪個節點
var trail: Array = [0]  # 走過的節點 (含現在這個)
var fork: Array = []  # 非空: 天亮了, 等玩家選下一個節點 (遊戲暫停)
var picks: Array[String] = []  # 非空代表升級三選一中 (遊戲暫停)
var loot_bones := 0  # 這局從寶箱拿到的獸骨, 結算時加進去
var rerolls := 0  # 這局還能重抽升級選項幾次
var weapons := {}  # 名稱 -> 等級
var passives := {}  # 名稱 -> 等級
var evolved := {}  # 已進化的武器 (名稱 -> true)
var fused := {}  # 合體的武器 (D-062 提議中): 第一把 -> 第二把。兩把都還在 weapons 裡照常攻擊, 只是合佔一格
var loot: Array[String] = []  # 開寶箱拿到的東西, 非空代表開箱畫面中 (遊戲暫停)
var elite_done := false  # 這個白天／夜晚的精英已經出過
var weapon_cd := {}
var axe_tick := 0.0
var boss_kind: String = D.BOSS  # 這局頭目是哪一隻 (遊戲出城時照進度輪流; 測試和機器人預設角獸王)
var weapon_slots := 4  # 最多帶幾把武器 (收容所的「操練」+1)

# 救 NPC (D-018 提議中), 規則在 logic/npc.gd
var npc_on := false  # 這局有沒有 NPC (遊戲出城時打開; 測試和機器人預設沒有)
var known: Array = []  # 之前已經救回城鎮的
var rescued: Array = []  # 這局救到的
var sites: Array[Dictionary] = []  # D-029 提議中: 野外的破屋和牢籠 {pos, kind, who, t, state ("closed" 還關著 / "follow" 救出來跟著走), guarded}
# D-058 提議中: 神龕、破石像也在 sites 裡, state 是 "closed" 還沒碰 / "awake" 石像醒著 (foes: 還活著的怪) / "done" 用過了; 神龕多一格 boon (D.SHRINE_BOONS 的鍵)
var site_next := 0.0  # 下一處出現在哪個 x (0 = 還沒開始)
var site_count := 0  # 這局出現過幾處 (D.SITE_KINDS 輪流)
var riders: Array[String] = []  # 這局坐上馬車的人 (畫在馬車上; 士兵讓塔變強)
var citizens := 0  # 這局救回的一般國民 (回城後可以派工, D-020 提議中)
var captor: Enemy = null  # 抓著藥師的擄人怪
var captor_done := false

var enemies: Array[Enemy] = []
var towers: Array[Tower] = []
var bolts: Array[Bolt] = []
var crystals: Array[Dictionary] = []  # {pos, hp, kind}; kind: 沒有 = 養分晶簇, "樹"、"石" (D-025 提議中)
# 凱昀 12/15 (提議中): 森林的樹也都能砍, 砍完留樹樁。樹的位置照畫面怎麼排 (view/draw.gd 畫的時候填進 woods), 模擬只看這份
var walls := {}  # 名字 -> 腳底佔的方框: 畫面上擋路的岩壁、廢墟、大石頭 (view/draw.gd 填, 沒有畫面時是空的; D-072 提議中)
var woods := {}  # Vector2i(位置) -> 位置: 畫面上有的森林樹 (沒有畫面時是空的)
var cut := {}  # Vector2i(位置) -> 剩的血; <= 0 是樹樁
var grown := 0  # 這局長過幾個晶簇 (決定哪幾個旁邊有樹、石頭)
var wood := 0  # 這局採到的木頭、石頭, 結束時帶回王城 (D-025 提議中)
var stone := 0
var map: String = D.MAP  # 這局的地圖 (遊戲出城時照城門選的; reset 回預設)
var mud: Array[Vector2] = []  # 黑潮沼澤的泥沼中心, 照 x 排好
var trip := 0.0  # 正在去下一站 (D-090 提議中, logic/trip.gd): 走了幾秒; 0 = 沒有
var pace := 0.0  # 路上走多快
var hurry := false  # 按了鍵: 走更快
var was := {}  # 上一站 {map, node, y}: seam 以左還是上一站的地
var seam := 0.0
var bend := Vector2.ZERO  # 路從哪裡彎到哪裡
var road_to := 0.0  # 新的一站巨獸走的高度
var mud_x := 0.0  # 泥沼長到哪裡了
var vents: Array[Vector2] = []  # 灰燼荒原的火裂縫中心, 照 x 排好
var vent_x := 0.0
var vent_clock := 0.0  # 這一輪過了幾秒 (logic/terrain.gd 的 vent_state)
var gems: Array[Vector2] = []  # 經驗
var orbs: Array[Vector2] = []  # 養分
var zones: Array[Dictionary] = []  # 毒池 {pos, r, t, dps, tick}
var chests: Array[Vector2] = []  # 地上的寶箱
var pickups: Array[Dictionary] = []  # 地上道具 {pos, kind}

# 給畫面用的事件 (每幀由畫面讀走後清空)
var shots: Array = []  # [起點, 終點, 誰打的 (武器或塔的名字, 進化／滿級多一個「+」; 可省略)]
var hits: Array = []  # [位置, 傷害, 受擊聲 (sfx.gd 的名字)]
var pops: Array[Vector2] = []  # 怪死掉的位置
var deaths: Array = []  # 和 pops 一一對應: [位置, 種類, 是不是精英, 被打飛的速度 (沒被擊退是零)], 畫面照這個決定碎片的顏色、大小和往哪噴
var bursts: Array = []  # [位置, 半徑, 顏色, 秒數, 誰放的, 方向] (後四格可省略)
var sounds: Array[String] = []
var got: Array = []  # [什麼, 位置]: 這一步誰撿到經驗 ("gem")、養分 ("orb")、把養分交給戰車 ("store"), 畫面的特效要畫在那位玩家身上
var quake := 0.0
var hero_hit := 0.0
var guard := 0.0  # 復活後還剩幾秒不會受傷 (D-043 提議中)
var vacuum := 0.0  # 天亮時地上的經驗寶石全部飛向英雄, 剩餘秒數


func reset(seed_value := 0, upgrades := {}, boss := false, threat_level := 0, locked_weapons: Array = [], hero_name := "獵人", difficulty_name := "普通", map_name: String = D.MAP) -> void:  # upgrades: 局外強化等級
	mates.clear()
	dealt = {}
	source = ""
	actor = 0
	party_hp = 1.0
	party_count = 1.0
	herd = []
	elsewhere = 0
	owed = [0]
	seen_level = 1
	npc_on = false
	known = []
	rescued = []
	sites = []
	site_next = 0.0
	site_count = 0
	riders = []
	citizens = 0
	captor = null
	captor_done = false
	weapon_slots = D.WEAPON_SLOTS
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	state = "play"
	hero_kind = hero_name
	difficulty = difficulty_name
	night = false
	day = 1
	clock = D.DAY_LEN
	wave_cd = 0.0
	spawn_cd = 2.0
	beast = Vector2.ZERO
	beast_max = D.BEAST_HP
	slots = D.BASE_SLOTS
	wagon_lv = 0
	beast_armor = 0.0
	rails = 0
	parts_on = false
	parts = []
	shelf = []
	part_t = 0.0
	roared = false
	cargo_cap = D.CARGO_CAP
	beast_hp = beast_max
	stored = 0
	hero = Vector2(0, 140)
	hero_max = D.HEROES[hero_kind].hp
	hero_hp = hero_max
	hero_speed = D.HEROES[hero_kind].speed
	down = 0.0
	guard = 0.0
	rail = 0.0
	air = 0.0
	carried = 0
	magnet = D.MAGNET
	power = 1.0
	armor = 0.0
	haste = 1.0
	regen = 0.0
	tower_power = 0.0
	kills = 0
	slain = {}
	boss_run = boss
	boss_kind = D.BOSS
	threat = threat_level
	boss_killed = false
	locked = locked_weapons
	level = 1
	xp = 0
	picks = []
	rerolls = D.REROLLS
	loot_bones = 0
	weapons = {D.HEROES[hero_kind].weapon: int(D.HEROES[hero_kind].get("weapon_lv", 1))}
	weapon_cd = {}
	passives = {}
	evolved = {}
	fused = {}
	loot = []
	if D.HEROES[hero_kind].has("passive"):  # 工兵: 開局就有被動
		Levelup.add_passive(self, D.HEROES[hero_kind].passive)
	elite_done = false
	chests = []
	enemies = []
	towers = []
	bolts = []
	gems = []
	orbs = []
	crystals = []
	grown = 0
	wood = 0
	stone = 0
	route = []
	node = 0
	fork = []
	was = {}
	trip = 0.0
	pace = 0.0
	Terrain.dry = Vector2.INF
	map = map_name  # 開局那一段的晶簇、樹、石頭要照這張地圖長 (平原的湖不能擋到別張地圖的)
	mud.clear()
	mud_x = beast.x - 1600.0
	vents.clear()
	vent_x = beast.x - 1600.0
	vent_clock = 0.0
	zones = []
	pickups = []
	woods = {}
	walls = {}
	bodies = []
	outro = 0.0
	cut = {}
	fill_cd = 0.0
	events_done = []
	alert = ""
	alert_t = 0.0
	squad = []
	rest = 0.0
	late = false
	bet = 0
	bet_t = 0.0
	biters = 0
	early_t = 0.0
	vacuum = 0.0
	quake = 0.0
	hero_hit = 0.0
	mate_moves = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
	Gather.spawn_crystals(self, beast.x + 200, beast.x + 1400)
	Meta.apply(self, upgrades)


func paused() -> bool:
	return (state != "play" and outro <= 0.0) or choosing() or not loot.is_empty() or not shelf.is_empty() or not fork.is_empty()


# 有人還沒選升級: 大家一起停下來等 (D-073 提議中, 原本多人不暫停)
func choosing() -> bool:
	return range(party()).any(func(p: int) -> bool: return not offer(p).is_empty())


func step(delta: float, move: Vector2) -> void:
	own_picks()
	if paused():
		return
	if trip > 0.0:
		Trip.run(self, delta)
		return
	if state != "play":
		walk_out(delta, move)
		return
	if not was.is_empty() and beast.x > bend.y + 3500.0:  # 上一站的地已經在後面很遠
		was = {}
	tick_clock(delta)
	ride = D.BEAST_PACE * delta if not night and rest <= 0.0 else 0.0  # 休整時戰車停著
	if ride > 0.0:
		beast.x += ride
		Gather.grow_ahead(self)
	Terrain.grow(self)
	Terrain.burn(self, delta)

	Hero.move(self, delta, move)
	for p in range(1, party()):
		swap(p)
		Hero.move(self, delta, mate_moves[p - 1])
		swap(p)
	Enemies.spawn(self, delta)
	Enemies.spawn_elite(self)
	move_enemies(delta)
	Enemies.move_bolts(self, delta)
	for p in range(1, party()):  # 酸液也打得到隊友
		var m: Dictionary = mates[p - 1]
		for b in bolts:
			if m.down <= 0.0 and b.t > 0.0 and b.pos.distance_to(m.hero) < 16:
				swap(p)
				Hero.hurt(self, D.ENEMIES["吐酸者"].hit)
				swap(p)
				b.t = 0.0
	if party() > 1:
		bolts = bolts.filter(func(b: Bolt) -> bool: return b.t > 0.0)  # 打到隊友的那一顆馬上消失, 下一步才不會再打到 1P
	if down <= 0.0 and air <= 0.0:  # 跳下車還沒落地: 不能攻擊、採集
		Weapons.attack(self, delta)
		Gather.gather(self, delta)
		Gather.collect(self, delta)
		var mine := loot.size()
		Chest.open_near(self)
		if party() > 1:  # 多人: 1P 開的也標是誰的 (原本只有隊友的有標, 同時開箱時一張有寫 2P、一張什麼都沒寫)
			for j in range(mine, loot.size()):
				loot[j] = "1P：" + loot[j]
	for p in range(1, party()):
		swap(p)
		if down <= 0.0 and air <= 0.0:
			Weapons.attack(self, delta)
			Gather.gather(self, delta)
			Gather.collect(self, delta)
			var seen := loot.size()
			Chest.open_near(self)
			for j in range(seen, loot.size()):
				loot[j] = "%dP：" % (p + 1) + loot[j]
		hero_hit = maxf(0.0, hero_hit - delta)
		swap(p)
	Towers.run(self, delta)
	Weapons.tick_zones(self, delta)
	Collide.free_loot(self)
	Pickups.run(self, delta)
	Npc.run(self, delta)
	Bet.run(self, delta)
	Early.run(self, delta)
	Parts.run(self, delta)
	alert_t = maxf(0.0, alert_t - delta)
	hero_hit = maxf(0.0, hero_hit - delta)
	vacuum = maxf(0.0, vacuum - delta)
	quake = maxf(0.0, quake - 30.0 * delta)
	if not roared and state == "play" and beast_hp > 0.0 and beast_hp < beast_max * D.ROAR_AT:  # 已經歸零就來不及吼, 照下一行算輸
		roar()
	if beast_hp <= 0.0 and state == "play":  # 最後一晚天亮的那一步已經過關, 同一步戰車被咬到 0 不改判成輸
		state = "lost"
	own_picks()


# 猛獁最後一吼 (D-054 提議中): 清掉戰車周圍的怪, 一局一次。被吼掉的怪照平常給經驗和擊殺數
func roar() -> void:
	roared = true
	bursts.append([beast, D.ROAR_REACH, Color("e8dcc4"), 0.8, "猛獁"])
	quake = maxf(quake, 12.0)
	Enemies.announce(self, "巨獸大吼！", "boss")  # 遊戲的像素字沒有「獁」這個字
	Pickups.clear_around(self, beast, D.ROAR_REACH, D.ROAR_ELITE)


# 時鐘: 休整中時鐘停著; 白天走完先備戰 DUSK_REST 秒才入夜
func tick_clock(delta: float) -> void:
	if late and night and boss() == null:  # 加時中打倒頭目: 馬上天亮 (原本最多再等 5 秒, 這段時間還在出怪, 戰車被攻破會判成輸)
		dawn()
		return
	if rest > 0.0:
		rest -= delta
		if rest <= 0.0:
			rest = 0.0
			if clock <= 0.0:  # 備戰結束
				dusk()
		return
	clock -= delta
	if clock <= 0.0:
		if night:
			dawn()
		elif D.DUSK_REST > 0.0:
			clock = 0.0
			rest = D.DUSK_REST
		else:
			dusk()


# 現在是哪一種休整: "dusk" 入夜前的備戰、"dawn" 天亮後的整頓、"" 沒有
func resting() -> String:
	if rest <= 0.0 or night or trip > 0.0:
		return ""
	return "dusk" if clock <= 0.0 else "dawn"


func dusk() -> void:
	night = true
	clock = D.NIGHT_LEN
	wave_cd = 1.0
	elite_done = false
	fill_cd = 0.0
	events_done = []
	if boss_run and day == D.NIGHTS_TO_WIN:  # 無盡模式第 6 晚以後不再出頭目
		Enemies.add(self, boss_kind, beast + Trig.from_angle(rng.randf() * TAU) * 700)
		sounds.append("boss")


func boss() -> Enemy:
	for e in enemies:
		if Enemies.is_boss(e.kind):
			return e
	return null


func dawn() -> void:
	if day >= D.NIGHTS_TO_WIN:
		if boss() != null:  # 頭目還活著, 天不會亮
			clock = 5.0
			late = true
			return
		if not endless:
			Towers.calm(self)
			state = "won"
			night = false
			late = false
			clock = D.DAY_LEN
			outro = D.OUTRO
			for e in enemies:  # 黑潮退去, 剩下的怪化成灰 (不算擊殺)
				deaths.append([e.pos, e.kind, false, Vector2.ZERO])
			enemies = []
			bolts = []
			zones = []
			picks = []  # 沒選的升級不擋住這幾秒
			squad = []
			return
		late = false
	Towers.calm(self)
	night = false
	day += 1
	vacuum = D.DAWN_VACUUM  # 黑潮退去, 塔在夜裡打下的經驗全部收回來
	clock = D.DAY_LEN
	rest = D.DAWN_REST
	elite_done = false
	enemies = enemies.filter(func(e: Enemy) -> bool: return e.elite or near_anyone(e.pos, 400.0))  # 黑潮退去, 只留身邊的 (每位玩家身邊的都算) 和精英
	for e in enemies:
		if e.elite:
			e.awake = true  # 夜裡沒打倒的精英白天繼續追
	bolts = []
	Parts.offer(self)
	Bet.pay(self)
	fork = Route.choices(route, node)  # 只有一條路 (例如接下來是頭目) 也停下來給玩家看走到哪了


# 過關後的幾秒: 戰車在晨光裡繼續走, 大家可以走動
func walk_out(delta: float, move: Vector2) -> void:
	outro = maxf(0.0, outro - delta)
	ride = D.BEAST_PACE * delta
	beast.x += ride
	Gather.grow_ahead(self)
	Terrain.grow(self)
	for p in party():
		swap(p)
		Hero.move(self, delta, move if p == 0 else mate_moves[p - 1])
		swap(p)
	hero_hit = maxf(0.0, hero_hit - delta)
	quake = maxf(0.0, quake - 30.0 * delta)


# 擋住英雄的方框: 岩壁、廢墟和倒下的頭目
func solids() -> Array:
	return walls.values() + bodies


# 跑在最前面的那位玩家的 x (倒下的不算; 都倒下就用巨獸的)
func lead_x() -> float:
	var lead := hero.x if down <= 0.0 else beast.x
	for m: Dictionary in mates:
		if m.down <= 0.0:
			lead = maxf(lead, (m.hero as Vector2).x)
	return lead


# at 離任何一位玩家 reach 以內 (不管現在換進來的是誰)
func near_anyone(at: Vector2, reach: float) -> bool:
	if at.distance_to(hero) < reach:
		return true
	for m: Dictionary in mates:
		if at.distance_to(m.hero) < reach:
			return true
	return false


func clear_events() -> void:
	shots = []
	hits = []
	pops = []
	deaths = []
	bursts = []
	sounds = []
	got = []


# ---- 給畫面和測試用的捷徑 (實際做法在 logic/) ----

# dealt 的鍵: 第幾位玩家的哪把武器; who = -1 是車上的塔
static func dealt_key(who: int, name: String) -> String:
	return ("塔" if who < 0 else str(who)) + "|" + name


func add_enemy(kind: String, pos: Vector2) -> void:
	Enemies.add(self, kind, pos)


func add_elite(kind: String, pos: Vector2) -> void:
	Enemies.add_elite(self, kind, pos)


# 開遠征路線 (reset 之後叫): 這一局照路線圖走, 每天亮選下一個節點, 最後一晚一定有頭目。maps: 這位玩家開放了的地圖
func begin_route(maps: Array) -> void:
	route = Route.make(rng.randi(), maps)
	node = 0
	trail = [0]
	fork = []
	boss_run = true


# 現在這個節點的數值 (data.gd ROUTE_KINDS); 沒走路線、頭目那一站是空的 = 都照平常
func here() -> Dictionary:
	return {} if route.is_empty() else D.ROUTE_KINDS.get(route[node].kind, {})


# 選路: 去 fork 裡的第 i 個節點 (logic/trip.gd: 騎巨獸過去, 前面照新的一站長)
func go(i: int) -> void:
	if i < 0 or i >= fork.size():
		return
	trail.append(fork[i])  # 營地紙地圖上走過的路 (view/camp_scene.gd)
	Trip.start(self, i)


# 路在 x 這裡的高低 (相對巨獸平常走的那條線): 換地圖時往上或往下彎過去 (logic/trip.gd)
func lane(x: float) -> float:
	if was.is_empty():
		return beast.y
	var k := clampf((x - bend.x) / (bend.y - bend.x), 0.0, 1.0)
	return lerpf(was.y, road_to, k * k * (3.0 - 2.0 * k))


func gather_at(spots: Array[Vector2]) -> void:  # 選路前扎營 (view/camp.gd): 大家走到營火旁邊坐下; 倒下的人不動
	if down <= 0.0:
		hero = spots[0]
		air = 0.0
	for i in mates.size():
		if mates[i].down <= 0.0:
			mates[i].hero = spots[i + 1]
			mates[i].air = 0.0


func take_loot() -> void:  # 開箱畫面按「收下」
	loot = []


func hurt(e: Enemy, amount: float, from = null) -> void:
	Enemies.hurt(self, e, amount, from)


func attack(delta: float) -> void:
	Weapons.attack(self, delta)


func axe_reach() -> float:
	return Weapons.axe_reach(self)


func collect(delta: float) -> void:
	Gather.collect(self, delta)


func need() -> int:
	return Levelup.need(self)


# who: 替第幾位玩家選 (0 = 1P)
func pick(i: int, who := 0) -> void:
	own_picks()
	var valid := i >= 0 and i < offer(who).size()
	swap(who)
	Levelup.pick(self, i)
	swap(who)
	if party() > 1 and valid:  # D-019 提議中: 每次升級每人各選一個, 各選各的, 不用等別人
		owed[who] -= 1
	own_picks()


# 第 p 位玩家現在的三選一 (空 = 沒有要選的)
func offer(p: int) -> Array[String]:
	return picks if p <= 0 else mates[p - 1].picks


# ---- 同螢幕多人 (D-019 提議中) ----
# 隊友 (2P～4P) 的英雄變數存在 mates, 每步把一位換進來跑一次現有的英雄規則。經驗共用, 每次升級每人各選一個
const MATE_KEYS := ["hero", "hero_hp", "hero_max", "hero_speed", "down", "carried", "magnet", "power", "armor", "haste", "regen", "weapons", "passives", "evolved", "fused", "weapon_cd", "hero_hit", "hero_kind", "picks", "guard", "actor", "rail", "air", "air_from", "air_to"]
const MAX_PARTY := 4
const PARTY_HP := 0.25  # 每多一人, 怪的血量 +25% (D-041 提議中, 原本 +50%: 兩人簡單的機器人 8 局全輸在第 3 晚)
const PARTY_BEAST := 0.5  # D-041 提議中: 每多一人, 戰車血量 +50% (怪還是會一起咬同一台戰車)
const PARTY_COUNT := 0.0  # 不加數量: 1 人時最後幾晚同屏已經頂到 300 隻上限, 加了也生不出來
var mates: Array[Dictionary] = []  # 空 = 單人
var mate_moves: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var owed: Array[int] = [0]  # 每位玩家還有幾次升級沒選 (0 = 1P)
var seen_level := 1  # own_picks 已經處理到第幾級
var party_hp := 1.0  # 人數讓怪變硬的倍率
var party_count := 1.0  # 人數讓怪變多的倍率
var herd: Array[Enemy] = []  # move_enemies 分群跑的時候, 場上全部的怪 (enemies 暫時只剩一群; 治療者補血要看全部)。平常是空的
var elsewhere := 0  # 分群跑的時候, 不在 enemies 裡的怪有幾隻 (怪的數量上限要算全部)。平常是 0


func party() -> int:
	return 1 + mates.size()


# 多人: 每升一級, 每個人都欠一次選擇; 沒有選項在等的人照自己的武器和被動抽 (撿到經驗的人不一定是要選的人)
# 在 step 開頭和選完時呼叫 (沒有人被換進來的時候)
func own_picks() -> void:
	if party() == 1:
		return
	for lv in level - seen_level:
		for p in party():
			owed[p] += 1
	seen_level = level
	for p in party():
		if owed[p] > 0 and offer(p).is_empty():
			swap(p)
			Levelup.roll(self)
			swap(p)


# 第 p 位玩家 (0 = 1P) 站在哪個塔位上
func slot_near(p: int) -> int:
	swap(p)
	var i := slot_near_hero()
	swap(p)
	return i


# 加入 n 位隊友; 局外強化大家都套。chosen: 2P、3P… 各自選的英雄 (可以和別人一樣), 沒選的用排在 1P 後面的
func add_mates(n: int, chosen := []) -> void:
	mates.clear()
	owed.assign(range(mini(n, MAX_PARTY - 1) + 1).map(func(_p: int) -> int: return 0))
	seen_level = level
	var kinds := D.HEROES.keys()
	for p in range(1, mini(n, MAX_PARTY - 1) + 1):
		var kind: String = kinds[(kinds.find(hero_kind) + p) % kinds.size()] if p > chosen.size() else chosen[p - 1]
		var m := {}
		for k in MATE_KEYS:
			m[k] = get(k)
		m.hero = hero + Trig.from_angle(TAU * p / (n + 1)) * 60.0
		m.hero_kind = kind
		m.actor = p
		m.hero_max = hero_max - D.HEROES[hero_kind].hp + D.HEROES[kind].hp  # 保留堅韌加的血量
		m.hero_hp = m.hero_max
		m.hero_speed = hero_speed * D.HEROES[kind].speed / D.HEROES[hero_kind].speed
		m.weapons = {D.HEROES[kind].weapon: int(D.HEROES[kind].get("weapon_lv", 1))}
		m.passives = {}
		m.evolved = {}
		m.fused = {}
		m.weapon_cd = {}
		var none: Array[String] = []
		m.picks = none
		mates.append(m)
		if D.HEROES[kind].has("passive"):
			swap(p)
			Levelup.add_passive(self, D.HEROES[kind].passive)
			swap(p)
	party_hp = 1.0 + PARTY_HP * mates.size()
	party_count = 1.0 + PARTY_COUNT * mates.size()
	var sturdy := 1.0 + PARTY_BEAST * mates.size()  # 戰車血量照人數放大 (王城城牆、戰車工坊的加成在這之前已經算好)
	beast_max *= sturdy
	beast_hp *= sturdy
	if not mates.is_empty():  # 開局那一段的晶簇照人數重長一次 (D-039 提議中: 多人時比較密)
		crystals = []
		grown = 0
		Gather.spawn_crystals(self, beast.x + 200, beast.x + 1400)


# 把第 p 位玩家換到 hero 那組變數 (再呼叫一次換回來); p <= 0 不動
func swap(p: int) -> void:
	if p <= 0:
		return
	var m: Dictionary = mates[p - 1]
	for k in MATE_KEYS:
		var v = get(k)
		set(k, m[k])
		m[k] = v


# 這隻怪這一步追誰 (0 = 1P)。只有真的會追隊友的才分給隊友, 打巨獸的都留在 1P 那群, 咬巨獸的嘴數上限才不會重複算
func chaser(foe: Enemy) -> int:
	var best := 0
	var best_d := INF if down > 0.0 or Deck.out_of_reach(self, hero, foe.kind) else foe.pos.distance_to(hero)
	for p in range(1, party()):
		var m: Dictionary = mates[p - 1]
		var d: float = foe.pos.distance_to(m.hero)
		if m.down <= 0.0 and d < best_d and not Deck.out_of_reach(self, m.hero, foe.kind):
			best = p
			best_d = d
	if best == 0:
		return 0
	if night:
		return best if D.ENEMIES[foe.kind].chase and best_d < (D.FLYER_CHASE if foe.kind == "飛蝠" else D.CHASE_RANGE) else 0  # 和 Enemies.move 用同一個距離
	return best if best_d < foe.pos.distance_to(beast) else 0


# 怪依「追誰」分群, 每群把那位玩家換進來跑一次移動
func move_enemies(delta: float) -> void:
	var bitten := Climb.run(self, delta)  # 已經有幾隻在咬戰車
	if party() == 1:
		biters = Enemies.move(self, delta, bitten)
		return
	var groups: Array = []
	for p in party():
		groups.append([])
	for e in enemies:
		groups[chaser(e)].append(e)
	var kept: Array[Enemy] = []
	herd = enemies
	var waiting := enemies.size()  # 還沒輪到的那幾群有幾隻
	# bitten: 前面幾群已經有幾隻在咬戰車, 接著算。各群各算的話, 這一步被擊退到別群的怪會讓「同時最多 6 隻」多出一口
	for p in party():
		waiting -= groups[p].size()
		elsewhere = kept.size() + waiting
		swap(p)
		enemies = []  # 換一個新的陣列, herd 才留得住全部
		enemies.assign(groups[p])
		bitten = Enemies.move(self, delta, bitten)
		kept.append_array(enemies)
		swap(p)
	biters = bitten
	enemies = kept
	herd = []
	elsewhere = 0


func reroll(who := 0) -> bool:
	swap(who)
	var ok := Levelup.reroll(self)
	swap(who)
	return ok


func slot_pos(i: int) -> Vector2:
	return Towers.slot_pos(self, i)


func slot_near_hero() -> int:
	return Towers.slot_near_hero(self)


func tower_at(slot: int) -> Tower:
	return Towers.tower_at(self, slot)


func upgrade_cost(t: Tower) -> int:
	return Towers.upgrade_cost(t)


func build(kind: String) -> bool:  # 站在馬車的木頭石頭堆旁就是做工事, 不然是蓋塔
	return Works.use(self, kind) if Works.near(self) else Towers.build(self, kind)


func run_towers(delta: float) -> void:
	Towers.run(self, delta)
