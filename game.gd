extends Node2D
# 輸入、聲音、畫面效果的計時。邏輯在 sim.gd + logic/, 繪圖和文字在 view/

const D := preload("res://data.gd")
const Sim := preload("res://sim.gd")
const Sfx := preload("res://sfx.gd")
const Music := preload("res://music.gd")
const Ambience := preload("res://view/ambience.gd")
const Draw := preload("res://view/draw.gd")
const Lang := preload("res://view/lang.gd")
const Hud := preload("res://view/hud.gd")
const UI := preload("res://view/ui.gd")
const Night := preload("res://view/night.gd")
const Weather := preload("res://view/weather.gd")
const Cam := preload("res://view/cam.gd")
const Cinema := preload("res://view/cinema.gd")
const Camp := preload("res://view/camp.gd")
const CampScene := preload("res://view/camp_scene.gd")
const Burn := preload("res://view/burn.gd")
const Lab := preload("res://view/lab.gd")
const Ending := preload("res://view/ending.gd")
const Opening := preload("res://view/opening.gd")
const Meta := preload("res://logic/meta.gd")
const Achieve := preload("res://logic/achieve.gd")
const Records := preload("res://logic/records.gd")
const Calendar := preload("res://logic/calendar.gd")
const Works := preload("res://logic/works.gd")
const Parts := preload("res://logic/parts.gd")
const Menu := preload("res://view/menu.gd")
const WindowInfo := preload("res://view/window.gd")
const Town := preload("res://view/town.gd")
const Pad := preload("res://logic/pad.gd")
const Npc := preload("res://logic/npc.gd")
const Perf := preload("res://view/perf.gd")
const Fx := preload("res://view/fx.gd")
const Tips := preload("res://view/tips.gd")
const Terrain := preload("res://logic/terrain.gd")
const Resonance := preload("res://logic/resonance.gd")
const Split := preload("res://view/split.gd")
const Stage := preload("res://view/stage.gd")
const SaveDir := preload("res://logic/save_dir.gd")
const SAVE := "user://meta.cfg"
const SPEAKER_DB := -8.0  # 每個音效喇叭的音量; 個別聲音再加 sfx.gd 的 GAIN

var save_path := SAVE  # 測試會換成別的檔案, 不動到玩家的存檔
const CHEAT_SAVE := "user://meta_cheat.cfg"  # 破解版自己的存檔 (12/15 測畫面用): 和正常遊玩的分開
const LAB_SAVE := "user://meta_lab.cfg"  # 測試版自己的存檔
var lab: Lab  # 測試版 (雙擊「測試版」, godot --path . -- lab) 的測試面板 (view/lab.gd); 平常是 null
var cheat := false  # 雙擊「破解版」(godot --path . -- cheat) 開的: 養成的資源用不完 (Meta.cheat)
const MAX_STEP := 0.1  # 一幀最多算這麼久的戰鬥: 視窗被拖著或電腦卡住幾秒後回來, 不會一口氣把那幾秒的移動和傷害全算進去

var sim := Sim.new()
const MAX_PLAYERS := 2  # F2 最多切到幾人。3～4 人先藏起來 (D-075 提議中), 程式都還在, 改回 4 就能選
var players := 1  # D-019 提議中: 下一局幾人 (1～MAX_PLAYERS), 在城鎮按 F2 切換
var mate_face := [false, false, false]  # 2P～4P 面向左邊
const P2_BUILD := {KEY_INSERT: "箭塔", KEY_HOME: "砲塔", KEY_PAGEUP: "冰霜塔", KEY_DELETE: "雷塔", KEY_END: "毒霧塔", KEY_PAGEDOWN: "修補塔", KEY_KP_1: "箭塔", KEY_KP_2: "砲塔", KEY_KP_3: "冰霜塔", KEY_KP_4: "雷塔", KEY_KP_5: "毒霧塔", KEY_KP_6: "修補塔"}  # D-019 提議中: 2P 蓋塔的備用鍵: 方向鍵正上方 Insert Home PageUp / Delete End PageDown (同一個鍵盤兩人時右手不用離開方向鍵)、小鍵盤 1–6; 主要的鍵在 keys (預設 7 8 9 0 - =, 設定裡可以改); 被改成別的動作的鍵就不算
const BINDS := ["上", "下", "左", "右", "箭塔", "砲塔", "冰霜塔", "雷塔", "毒霧塔", "修補塔"]  # 設定裡可以改的鍵 (1P 的移動和蓋塔)
const P2_BINDS := ["2P上", "2P下", "2P左", "2P右", "2P箭塔", "2P砲塔", "2P冰霜塔", "2P雷塔", "2P毒霧塔", "2P修補塔"]  # 2P 用鍵盤時的同一組 (順序和 BINDS 一樣)
const DEFAULT_KEYS := {"上": KEY_W, "下": KEY_S, "左": KEY_A, "右": KEY_D, "箭塔": KEY_1, "砲塔": KEY_2, "冰霜塔": KEY_3, "雷塔": KEY_4, "毒霧塔": KEY_5, "修補塔": KEY_6,
	"2P上": KEY_UP, "2P下": KEY_DOWN, "2P左": KEY_LEFT, "2P右": KEY_RIGHT, "2P箭塔": KEY_7, "2P砲塔": KEY_8, "2P冰霜塔": KEY_9, "2P雷塔": KEY_0, "2P毒霧塔": KEY_MINUS, "2P修補塔": KEY_EQUAL}
const BLOCKED_KEYS := [KEY_ESCAPE, KEY_F2, KEY_ENTER, KEY_KP_ENTER]  # 選單、暫停、換人數要用的鍵不能拿去綁
const SOLO_PICK_KEYS := {KEY_1: 0, KEY_2: 1, KEY_3: 2, KEY_Z: 0, KEY_X: 1, KEY_C: 2, KEY_R: -1, KEY_V: -1}  # 1P 選升級的鍵 (-1 = 重抽); 多人時畫面上寫 Z X C V
const MATE_PICK_KEYS := {KEY_COMMA: [1, 0], KEY_PERIOD: [1, 1], KEY_SLASH: [1, 2], KEY_SHIFT: [1, -1]}  # D-019 提議中: 多人升級的鍵 [第幾位, 第幾個選項 (-1 = 重抽)]; 3P、4P 用手把 A B X / Y
var seats := {}  # 多人: 哪支手把是第幾位玩家的 (見 pad_seats)
var mate_pad := true  # 2P 最近用的是手把 (不是方向鍵): 畫面上的按鍵提示照這個顯示。有分到手把時先當作用手把
const PICK_LOCK := 350  # 升級選項剛出現、剛選完的一瞬間不收按鍵 (毫秒)
var picked_at := [0, 0, 0, 0]  # 每人上一次選好升級的時間 (毫秒): 選升級和蓋塔共用同一顆鍵時, 剛選完的一瞬間不蓋塔
var offer_at := [0, 0, 0, 0]  # 多人: 每人的升級選項出現的時間 (毫秒), 剛出現的一瞬間不收按鍵
var offer_was := [[], [], [], []]  # 每人上一幀看到的升級選項: 寶箱把選項換掉時也要重新上鎖, 不然連按會選到還沒看到的
var started := false
var camera := Camera2D.new()
var hud := Control.new()  # 血條、計時、小地圖畫在這上面 (view/hud.gd)
var hint := Label.new()
var sparks := Control.new()  # 夜色上面: 火星、螢光這些自己會發光的小點, 晚上才不會被夜色蓋掉 (view/weather.gd)
var shade := ColorRect.new()

var fx := Fx.new()  # 戰鬥特效 (view/fx.gd): 讀 sim 的事件, 自己計時
var split := Split.new()  # 2 人的鏡頭 (view/split.gd): 靠近共用一個畫面, 離遠切成左右兩半

var sounds := {}
var speakers: Array[AudioStreamPlayer] = []
var speaker_id: Array[String] = []  # 每個喇叭現在 (或上一次) 播的是哪個聲音
var speaker_at: Array[float] = []  # 每個喇叭什麼時候開始播的
var last_played := {}
var gem_step := 0  # 連著撿經驗第幾顆 (撿經驗的聲音一顆比一顆高)
var gem_at := -9.0
const SPEAKERS := 14
const NOISE_SPEAKERS := 8  # 戰鬥雜音 (優先度 0) 最多同時佔幾個喇叭
var music: Music
var heard := not OS.has_feature("web")  # 網頁版: 玩家按過鍵或點過畫面, 瀏覽器才准出聲, 音樂等到那時才開始
var beast_was := 0.0  # 上一幀巨獸的血量 (被咬的聲音用)
var bitten_at := -100.0  # 戰車上一次掉血的時間 (秒): 畫面邊緣指出戰車在哪、血條閃一下 (view/hud.gd)
var down_was: Array = []  # 上一幀每個人是不是倒著 (1P 在前, 隊友照順序): 有人復活的那一刻播音效
var vent_was := "idle"  # 火裂縫上一幀的狀態: 發紅、噴火時各響一聲
var link_was := false  # 上一幀有沒有塔在共鳴: 接上時響一聲
var was_night := false
const VENT_HEAR := 700.0  # 離火裂縫多近聽得到它發紅、噴火
var face_left := false

# 局外養成
var progress := {"bones": 0, "lv": {}, "runs": 0, "threat": 0, "unlocked": [], "heroes": [], "hero": "獵人", "wins": 0, "difficulty": "普通", "map": D.MAP, "rescued": [], "perks": [], "cleared": [], "citizens": 0, "jobs": {}, "wood": 0, "stone": 0, "build": {}, "codex": {"weapons": [], "evolved": [], "passives": [], "slain": {}, "hurt": {}}, "best": {"kills": 0, "level": 0, "days": 0}, "maps": {}, "endless": false, "clock": Calendar.START}  # clock: 王城的日期和時間 (logic/calendar.gd, 提議中); endless: 無盡模式開關 (提議中); wood、stone、build: D-025 提議中; codex: 圖鑑
const HITSTOP := {"elite": 0.08, "boss": 0.3, "down": 0.12}  # 打擊感: 精英死、頭目死、英雄倒下時遊戲放慢幾幀 (秒)
const HITSTOP_SPEED := 0.1  # 放慢時遊戲時間走多快
var hitstop := 0.0  # 還要放慢幾秒 (真實時間); 設定關掉「畫面震動」也一起關
var last_chests := 0  # 上一幀地上的寶箱數: 變多 = 有精英剛死
var last_boss := false  # 上一幀頭目死了沒
var last_reward := -1  # 這局結算拿到的獸骨, -1 = 還沒結算
var story_end := false  # 第一次打倒空王: 天亮那幾秒走完再播結局
var last_shard := 0  # 這局拿到新的王冠碎片: 現在一共幾塊 (0 = 沒有新的)
var last_threat := false  # 這局結算時威脅等級有沒有升 (結算畫面寫出來)
var last_haul := [0, 0]  # 這局帶回的 [木頭, 石頭] (D-025 提議中)
var last_found: Array = []  # 這局第一次記進圖鑑的名字 (結算畫面寫出來)
var last_best: Array = []  # 這局破了哪幾項個人紀錄 (結算畫面那格標「新紀錄」)
var last_achieved: Array = []  # 這局新拿到的成就名字 (結算畫面寫出來)
var last_run := {}  # 上一局打得怎樣 (收容所的人看這個說話, logic/talk.gd); 這次開遊戲還沒打過是空的
var last_rank := 0  # 這局在戰績排第幾名 (0 = 沒進前 10 名)
var last_map := ""  # 這局在這張地圖、這個難度的新成績 (結算畫面寫出來), 沒有就空字串
var loot_at := 0  # 開箱畫面要在這個時間 (毫秒) 才跳出來
var menu_lock := 0  # 這個時間 (毫秒) 之前, 升級和開箱畫面不收按鍵
var main_menu: CanvasLayer
var camp_scene: Control
var stage: Stage = null  # 2.5D 的影子和立體模型 (沒有畫面的自動測試是 null)
var town: CanvasLayer
var keys := DEFAULT_KEYS.duplicate()  # 動作 -> physical_keycode, 存在存檔的 [keys]
var pad_keys := Pad.DEFAULT_KEYS.duplicate()  # 手把蓋塔鈕 (所有手把共用): 塔 -> 按鈕, 存在存檔的 [pad]
var settings := {"sfx": 80, "music": 60, "fullscreen": false, "sprites": true, "shake": 100, "numbers": true, "view3d": true, "english": false, "calm": false, "hints": true}  # hints: 遊戲提示 (view/tips.gd); sprites: 畫素材圖 (預設開; 設定裡關掉就畫色塊); shake: 畫面震動的強度 0～100 (0 也關掉打擊停頓); numbers: 傷害數字; english: 英文版; calm: 減少閃光 (光敏感的玩家: 電不閃爍、爆炸不照亮周圍、受傷紅邊淡一半)
var perf: Perf  # 效能量測模式 (view/perf.gd); 一般啟動是 null
var tips := Tips.new()  # 新手提示 (view/tips.gd): 講過哪些、現在顯示哪一句


# 螢幕比 1280×800 寬或高時, 怪也不能生在多出來的地方: 半個畫面再多留一群怪散開的半徑, 多人的鏡頭會拉遠, 留更多 (D-078 提議中)
func fit_sight() -> void:
	var half := get_viewport_rect().size / 2.0
	sim.sight = half + Vector2.ONE * (D.DAY_PACK_SPREAD + (90.0 if players > 1 else 10.0)) if half.x > 641.0 or half.y > 401.0 else Vector2.ZERO


func _ready() -> void:
	get_viewport().size_changed.connect(fit_sight)
	fit_sight()
	if OS.get_cmdline_user_args().has("cheat"):
		cheat = true
		save_path = CHEAT_SAVE
	if OS.get_cmdline_user_args().has("route"):  # 雙擊「測遠征」: 存檔也和正常遊玩的分開
		route_test = true
		save_path = CHEAT_SAVE
	if OS.get_cmdline_user_args().has("lab"):
		save_path = LAB_SAVE
	add_child(camera)
	Input.joy_connection_changed.connect(pads_changed)  # D-019 提議中: 插拔手把時更新城鎮和城門的手把分配
	var back := CanvasLayer.new()
	back.layer = 1
	add_child(back)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.color = Color(0.05, 0.03, 0.15, 1.0)
	shade.visible = false
	Night.setup(shade)
	back.add_child(shade)
	sparks.set_anchors_preset(Control.PRESET_FULL_RECT)
	sparks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sparks.draw.connect(func() -> void:
		Weather.over_night(self, Night.dark_now)
		fx.draw_over_night(sparks))
	back.add_child(sparks)
	if DisplayServer.get_name() != "headless":
		stage = Stage.new()
		add_child(stage)  # 要在分割畫面前面: 小畫面照順序畫, 影子和水先畫好, 2P 那半才不會慢一格
	split.setup(self, back)
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	camp_scene = CampScene.new(self)
	layer.add_child(camp_scene)  # 扎營選路的畫面: 在 HUD 底下
	sparks.draw.connect(func() -> void: Draw.over_night(self, Night.dark_now))
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.draw.connect(func() -> void: Hud.overlay(self))
	layer.add_child(hud)
	fx.setup(self)
	frame(layer, PanelContainer.new(), hint, UI.SMALL, Control.PRESET_BOTTOM_LEFT)
	sounds = Sfx.all()
	sounds.merge(Ambience.shots())
	Music.bus("Sfx", "Master")
	if not OS.has_feature("web") and AudioServer.get_bus_effect_count(0) == 0:
		AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new())  # 保險: 很多大聲的同時響也不會破音 (網頁版不支援效果器, 靠上面的規則)
	for i in SPEAKERS:
		var speaker := AudioStreamPlayer.new()
		speaker.volume_db = SPEAKER_DB
		speaker.bus = "Sfx"
		add_child(speaker)
		speakers.append(speaker)
		speaker_id.append("")
		speaker_at.append(0.0)
	music = Music.new()
	add_child(music)
	add_child(Ambience.new())
	get_tree().node_added.connect(wire_button)  # 選單和城鎮的按鈕都接上按下的聲音
	get_viewport().gui_focus_changed.connect(focus_moved)
	load_progress()
	pad_setup()
	sim.reset(0, progress.lv)
	town = Town.new(self)
	add_child(town)
	main_menu = Menu.new(self)
	add_child(main_menu)
	add_child(WindowInfo.new(self))  # 視窗最小尺寸、右下角的版本字樣
	if save_path == SAVE and not FileAccess.file_exists(SAVE) and not OS.get_cmdline_user_args().has("perf"):  # 全新的存檔: 先看開場
		add_child(Opening.new())
		save_progress()  # 有存檔了, 下次不再播
	if OS.get_cmdline_user_args().has("perf"):  # 雙擊「量效能」: 自動跑一段量測
		perf = Perf.new(self)
		add_child(perf)
	if OS.get_cmdline_user_args().has("lab"):
		lab = Lab.new(self)
		add_child(lab)
	enter_town.call_deferred()  # 一打開就在城鎮


func enter_town() -> void:
	if started:
		Burn.over(self, get_viewport_rect().size * Vector2(0.5, 0.6), Burn.TRAVEL)
	Camp.stage = ""  # 扎營到一半暫停、放棄這局: 不清掉的話城鎮的按鍵會被當成「跳過扎營」
	Camp.sat = false
	started = false
	main_menu.visible = false
	town.open()


func start_run() -> void:
	Burn.over(self, town.door("城門") if town.visible else get_viewport_rect().size * Vector2(0.5, 0.6), Burn.TRAVEL)
	Camp.stage = ""
	story_end = false
	fit_sight()
	var routed := route_on and Meta.has_route(progress)
	sim.reset(0, progress.lv, Meta.boss_next(progress), progress.threat, Meta.locked(progress), progress.hero, progress.difficulty, D.MAP if routed else progress.map)
	if routed:  # D-050 提議中: 遠征路線, 從王國平原出發, 每天亮選下一站
		sim.begin_route(D.MAPS.keys().filter(func(m: String) -> bool: return Meta.has_map(progress, m)))
	sim.boss_kind = Meta.route_boss(progress) if routed else Meta.boss_kind(progress)  # 路線每局都有頭目
	sim.endless = not routed and progress.get("endless", false) == true and Meta.has_endless(progress)  # D-048 提議中; 遠征路線有終點, 不接無盡
	sim.npc_on = true  # D-018 提議中: 救 NPC
	sim.parts_on = true  # D-060 提議中: 天亮車廂件三選一
	sim.known = progress.rescued.duplicate()
	Npc.apply_perks(sim, progress.perks)
	sim.stored += D.MINE_STORED * int(progress.jobs.get("礦工", 0))  # D-020 提議中: 礦工
	var wall: int = progress.build.get("城牆", 0)  # D-025 提議中: 王城的城牆讓巨獸更耐打
	sim.beast_max *= 1.0 + D.WALL_HP * wall
	Meta.wagon(sim, progress.build.get("戰車工坊", 0))
	sim.beast_hp = sim.beast_max
	if players > 1:
		sim.add_mates(players - 1, [Meta.mate_hero(progress)])
	last_reward = -1
	loot_at = 0  # 上一局開箱畫面還沒跳出來就結束或放棄的話, 不要留到這一局
	tips.new_run()  # 上一局講到一半的新手提示也是
	was_night = sim.night  # 上一局在夜裡結束的話, 不要一開場就播天亮音效
	beast_was = sim.beast_hp
	down_was = []
	bitten_at = -100.0  # 上一局最後被咬的閃紅和箭頭不要帶進新的一局
	note_until = 0
	Cam.at = Vector2(INF, INF)  # 鏡頭位置和遠近都直接切到新的一局 (上一局 3、4 人拉遠的話, 不要再慢慢拉回來)
	clear_fx()
	Weather.leave(Calendar.clean(progress.get("clock")))
	load("res://view/ground.gd").dress(Calendar.worn(Weather.left))
	seats = {}  # 手把座位照這一局的人數重排 (pad_seats)
	started = true
	main_menu.visible = false
	town.visible = false
	if lab != null:
		lab.fresh_run()


func assign_job(job: String, change: int) -> void:  # D-020 提議中: 收容所派工
	if Meta.assign(progress, job, change):
		save_progress()


func buy_perk(n: String) -> void:  # D-018 提議中: 收容所用獸骨買救回的人開放的強化
	if Meta.buy_perk(progress, n):
		save_progress()
		play("buy")


func choose_map(m: String) -> void:
	if Meta.has_map(progress, m):
		progress.map = m
		route_on = false
		save_progress()


var route_test := false  # 雙擊「測遠征」(godot --path . -- route) 開的: 遠征路線先選好, 出城後按 F9 直接跳到天亮選路
var route_on := false  # 城門選了「遠征路線」(D-050 提議中, 試玩用: 不存檔, 每次開遊戲要再選)


func choose_route() -> void:
	route_on = Meta.has_route(progress)


func take_route(i: int) -> void:  # 選路畫面選了第 i 條路
	if locked() or i < 0 or i >= sim.fork.size():
		return
	play("take")
	main_menu.visible = false
	Camp.leave(self, i)


func set_out(i: int) -> void:  # 收好營地 (或沒有扎營), 真的走到下一站
	sim.go(i)
	Cinema.was_night = false  # 不用再跳「天亮了」: 到了才跳站名


func take_part(i: int) -> void:  # D-060 提議中: 車廂件選了第 i 個; 最後面那一個是「先不裝」
	if locked() or i < 0 or i > sim.shelf.size() or sim.shelf.is_empty():
		return
	if i == sim.shelf.size():
		sim.shelf = []
		play("take")
	elif not Parts.fit(sim, i):  # 木頭、石頭不夠
		play("deny")
		return
	hold()
	main_menu.visible = false


func choose_difficulty(d: String) -> void:
	if Meta.has_difficulty(progress, d):
		progress.difficulty = d
		save_progress()


func toggle_endless() -> void:  # 城門: 無盡模式開關 (提議中)
	if Meta.has_endless(progress):
		progress.endless = not progress.get("endless", false)
		save_progress()


func choose_hero(h: String) -> void:  # 城門選英雄, 沒解鎖就先花獸骨解鎖
	if not Meta.has_hero(progress, h) and not Meta.unlock_hero(progress, h):
		return
	progress.hero = h
	save_progress()


func choose_mate(h: String) -> void:  # 2P 選英雄 (2 人時), 解鎖的錢一起付
	if not Meta.has_mate(progress, h) and not Meta.unlock_hero(progress, h):
		return
	progress.mate = h
	save_progress()


func unlock(w: String) -> void:
	if Meta.unlock(progress, w):
		save_progress()
		play("buy")


func buy(id: String) -> void:
	if Meta.buy(progress, id):
		save_progress()
		play("buy")


func load_progress() -> void:
	if save_path == SAVE and not OS.has_feature("web"):
		SaveDir.adopt(SaveDir.old_dirs(OS.get_data_dir()), OS.get_user_data_dir())  # 改名前的舊存檔搬過來 (D-030)
	tips.read(save_path)  # 新手提示講過哪些: 和進度同一個檔 (破解版、測試各用各的)
	var cfg := ConfigFile.new()
	var err := SaveDir.read(cfg, save_path)
	if err == OK and SaveDir.lost_progress(cfg):
		err = ERR_PARSE_ERROR
	if err == OK:
		progress.bones = Meta.whole(cfg.get_value("meta", "bones", 0), 0)
		var lv = cfg.get_value("meta", "lv", {})
		if lv is Dictionary:
			progress.lv = lv
		progress.runs = Meta.whole(cfg.get_value("meta", "runs", 0), 0)
		progress.threat = Meta.whole(cfg.get_value("meta", "threat", 0), 0)
		var got = cfg.get_value("meta", "unlocked", [])
		if got is Array:
			progress.unlocked = got
		var heroes = cfg.get_value("meta", "heroes", [])
		if heroes is Array:
			progress.heroes = heroes
		var pick = str(cfg.get_value("meta", "hero", "獵人"))
		progress.wins = Meta.whole(cfg.get_value("meta", "wins", 0), 0)
		for key in ["rescued", "perks", "cleared"]:  # 救回的 NPC、收容所買的強化 (D-018 提議中)、過關過的難度
			var list = cfg.get_value("meta", key, [])
			if list is Array:
				progress[key] = list
		progress.citizens = Meta.whole(cfg.get_value("meta", "citizens", 0), 0)  # D-020 提議中: 救回的國民和派工
		var jobs = cfg.get_value("meta", "jobs", {})
		if jobs is Dictionary:
			progress.jobs = jobs
		progress.wood = Meta.whole(cfg.get_value("meta", "wood", 0), 0)  # D-025 提議中
		progress.stone = Meta.whole(cfg.get_value("meta", "stone", 0), 0)
		var built = cfg.get_value("meta", "build", {})
		if built is Dictionary:
			progress.build = built
		progress.codex = cfg.get_value("meta", "codex", {})  # 長得不對的交給下面的 Meta.clean
		progress.best = cfg.get_value("meta", "best", {})
		progress.maps = cfg.get_value("meta", "maps", {})
		var level = str(cfg.get_value("meta", "difficulty", "普通"))
		progress.difficulty = level if D.DIFFICULTIES.has(level) and Meta.has_difficulty(progress, level) else "普通"
		var map_name = str(cfg.get_value("meta", "map", D.MAP))
		progress.map = map_name if D.MAPS.has(map_name) and Meta.has_map(progress, map_name) else D.MAP
		progress.endless = cfg.get_value("meta", "endless", false) == true
		progress.clock = Calendar.clean(cfg.get_value("meta", "clock", Calendar.START))
		progress.hero = pick if D.HEROES.has(pick) and Meta.has_hero(progress, pick) else "獵人"
		progress.mate = cfg.get_value("meta", "mate", "")  # 2P 選的英雄; 空的 = 還沒選
		progress.achieved = cfg.get_value("meta", "achieved", [])
		progress = Meta.clean(progress)  # 型別不對、名字已經不存在、超出範圍的內容丟掉 (舊存檔、手動改過的存檔)
		progress.records = Records.clean(cfg.get_value("meta", "records", []))  # 戰績 (舊存檔沒有: 空的)
		var volumes := read_volumes(cfg)
		settings.sfx = volumes[0]
		settings.music = volumes[1]
		var full = cfg.get_value("settings", "fullscreen", false)
		settings.fullscreen = full is bool and full
		var art = cfg.get_value("settings", "sprites", true)  # 舊存檔沒有這一欄: 當成開
		settings.sprites = not art is bool or art
		settings.shake = read_shake(cfg.get_value("settings", "shake", 100))
		for key in ["numbers", "view3d", "hints"]:  # 舊存檔沒有、或型別不對: 當成開
			var on = cfg.get_value("settings", key, true)
			settings[key] = not on is bool or on
		var en = cfg.get_value("settings", "english", false)  # 舊存檔沒有、或型別不對: 中文
		settings.english = en is bool and en
		var calm = cfg.get_value("settings", "calm", false)  # 舊存檔沒有、或型別不對: 照常閃
		settings.calm = calm is bool and calm
		keys = read_keys(cfg)
		pad_keys = Pad.clean(cfg.get_value("pad", "keys", {}))
	elif FileAccess.file_exists(save_path):  # 存檔壞到讀不出來: 從頭開始, 但先留一份, 不然下次存檔就把它蓋掉了
		SaveDir.keep_bad(save_path)
	if cheat:
		progress = Meta.cheat(progress)
	if route_test:  # 不用先過關: 當作過關過一次 (別的地圖都開), 城門先選好遠征路線
		progress.wins = maxi(int(progress.wins), 1)
		route_on = true
	apply_settings()


# 存檔裡改過的鍵。舊存檔沒有、型別不對、或兩個動作搶同一個鍵: 那個動作用預設鍵
static func read_keys(cfg: ConfigFile) -> Dictionary:
	var out := DEFAULT_KEYS.duplicate()
	for action in BINDS + P2_BINDS:
		var code = cfg.get_value("keys", action, DEFAULT_KEYS[action])
		if code is int and code > 0 and not BLOCKED_KEYS.has(code):
			out[action] = code
	var taken: Array = out.values()
	for action in BINDS + P2_BINDS:
		if taken.count(out[action]) > 1:
			out[action] = DEFAULT_KEYS[action]
	return out


# 把 action 換成 code; 別的動作原本用這個鍵就換成 action 原本的鍵 (不會有兩個動作同一個鍵)
func bind_key(action: String, code: int) -> void:
	for other in BINDS + P2_BINDS:
		if other != action and keys[other] == code:
			keys[other] = keys[action]
	keys[action] = code
	save_progress()


func bind_pad(tower: String, button: int) -> void:
	Pad.bind(pad_keys, tower, button)
	save_progress()


static func key_name(code: int) -> String:
	return OS.get_keycode_string(code)


# 存檔裡的畫面震動強度 (0～100)。舊存檔是開關: 開 = 100、關 = 0; 型別不對的當成 100
static func read_shake(v: Variant) -> int:
	if v is bool:
		return 100 if v else 0
	return clampi(Meta.whole(v, 100), 0, 100)


# 存檔裡的 [音效, 音樂] 音量。舊存檔只有一個 volume: 兩個都用它; 什麼都沒有就用預設
static func read_volumes(cfg: ConfigFile) -> Array:
	var has_old := cfg.has_section_key("settings", "volume")
	var old := Meta.whole(cfg.get_value("settings", "volume", 80), 80)  # 型別不對的 (手動改壞的存檔) 當成沒有這一欄
	var music_default := old if has_old else 60
	return [clampi(Meta.whole(cfg.get_value("settings", "sfx", old), old), 0, 100), clampi(Meta.whole(cfg.get_value("settings", "music", music_default), music_default), 0, 100)]


func save_progress() -> void:
	if cheat:  # 破解版: 花掉的資源存檔前補回來 (買東西、蓋房子之後都會存檔)
		progress = Meta.cheat(progress)
	var cfg := ConfigFile.new()
	SaveDir.read(cfg, save_path)  # 保留檔案裡其他段落
	cfg.set_value("meta", "bones", progress.bones)
	cfg.set_value("meta", "lv", progress.lv)
	cfg.set_value("meta", "runs", progress.runs)
	cfg.set_value("meta", "threat", progress.threat)
	cfg.set_value("meta", "unlocked", progress.unlocked)
	cfg.set_value("meta", "heroes", progress.heroes)
	cfg.set_value("meta", "hero", progress.hero)
	cfg.set_value("meta", "mate", progress.get("mate", ""))
	cfg.set_value("meta", "wins", progress.wins)
	cfg.set_value("meta", "difficulty", progress.difficulty)
	cfg.set_value("meta", "map", progress.map)
	cfg.set_value("meta", "rescued", progress.rescued)
	cfg.set_value("meta", "perks", progress.perks)
	cfg.set_value("meta", "cleared", progress.cleared)
	cfg.set_value("meta", "citizens", progress.citizens)
	cfg.set_value("meta", "jobs", progress.jobs)
	cfg.set_value("meta", "wood", progress.wood)
	cfg.set_value("meta", "stone", progress.stone)
	cfg.set_value("meta", "build", progress.build)
	cfg.set_value("meta", "codex", progress.codex)
	cfg.set_value("meta", "best", progress.best)
	cfg.set_value("meta", "maps", progress.maps)
	cfg.set_value("meta", "endless", progress.get("endless", false))
	cfg.set_value("meta", "clock", progress.get("clock", Calendar.START))
	Achieve.note(progress)  # 局外買東西、解鎖英雄也可能做到成就; 成就上線前的舊存檔第一次存檔時補上 (都不寫在結算畫面)
	cfg.set_value("meta", "achieved", progress.achieved)
	cfg.set_value("meta", "records", progress.get("records", []))
	cfg.set_value("settings", "volume", settings.sfx)  # 舊版遊戲只讀這一欄
	cfg.set_value("settings", "sfx", settings.sfx)
	cfg.set_value("settings", "music", settings.music)
	cfg.set_value("settings", "fullscreen", settings.fullscreen)
	cfg.set_value("settings", "sprites", settings.sprites)
	cfg.set_value("settings", "shake", settings.shake)
	cfg.set_value("settings", "numbers", settings.numbers)
	cfg.set_value("settings", "view3d", settings.view3d)
	cfg.set_value("settings", "english", settings.english)
	cfg.set_value("settings", "calm", settings.calm)
	cfg.set_value("settings", "hints", settings.hints)
	for action in BINDS + P2_BINDS:
		cfg.set_value("keys", action, keys[action])
	cfg.set_value("pad", "keys", pad_keys)
	if SaveDir.write(cfg, save_path) != OK:
		push_error("存檔失敗（%s）：這次的進度沒有寫進去" % save_path)


var full_applied := false  # 上一次照設定切過的全螢幕開關 (遊戲一開始是視窗)


func apply_settings() -> void:
	Lang.use(settings.english)
	for pair: Array in [["Sfx", settings.sfx], ["Music", settings.music]]:
		var bus := AudioServer.get_bus_index(pair[0])
		if bus >= 0:
			AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(pair[1], 1) / 100.0))
			AudioServer.set_bus_mute(bus, pair[1] == 0)
	var full := DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
	if not OS.has_feature("web") and settings.fullscreen != full_applied and full != settings.fullscreen:  # 設定的全螢幕開關改了才切: 拖音量也會走到這裡, 不要把放到最大的視窗、或用系統按鈕 (macOS 綠色按鈕) 進的全螢幕縮回去
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if settings.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	full_applied = settings.fullscreen


# 設定頁打開時: 全螢幕開關照視窗現在的樣子 (用系統按鈕進出全螢幕時, 設定裡的值沒跟著變, 開關會顯示反了)
func sync_fullscreen() -> bool:
	if not OS.has_feature("web"):
		settings.fullscreen = DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
		full_applied = settings.fullscreen
	return settings.fullscreen


func _notification(what: int) -> void:  # 切到別的視窗時自動暫停, 回來才不會發現巨獸已經倒了
	# 桌機版收到的是 APPLICATION_FOCUS_OUT, 網頁版只會收到 WM_WINDOW_FOCUS_OUT, 兩個都接
	if what != NOTIFICATION_APPLICATION_FOCUS_OUT and what != NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		return
	if main_menu != null and started and not main_menu.visible and not (lab != null and lab.opened()):  # 測試面板開著本來就停著
		pause_run()


func pause_run() -> void:
	play("pause")
	main_menu.visible = true
	main_menu.show_page("pause")


# 火裂縫的聲音只在有人站得夠近 (看得到) 時響, 免得整張地圖的裂縫一起吵
func vent_near() -> bool:
	var spots: Array[Vector2] = [sim.hero]
	for m in sim.mates:
		spots.append(m.hero)
	for at in spots:
		for v in sim.vents:
			if at.distance_to(v) < VENT_HEAR:
				return true
	return false


func resume_run() -> void:
	main_menu.visible = false


func pads_changed(_device: int, _connected: bool) -> void:
	town.refresh()
	if main_menu.visible and main_menu.current == "gate":
		main_menu.fill_gate_note()


func locked() -> bool:  # 升級或開箱畫面剛跳出來的一瞬間不收按鍵
	return Time.get_ticks_msec() < menu_lock


func choose(i: int) -> void:  # 單人的升級三選一
	choose_for(0, i)


# 升級: 第 who 位玩家選第 i 個 (-1 = 重抽)。大家都選完才繼續 (D-073 提議中)
func choose_for(who: int, i: int) -> void:
	if sim.offer(who).is_empty():  # 自己選好了: 1P 幫沒有手把的人選, 不然會一直停在這裡
		var rest := range(sim.party()).filter(func(p: int) -> bool: return no_pad(p) and not sim.offer(p).is_empty())
		if who > 0 or rest.is_empty():
			return
		who = rest[0]
	var now := Time.get_ticks_msec()
	if locked() or now < offer_at[who] + PICK_LOCK or i >= sim.offer(who).size():
		return
	var page: Node = main_menu.draft if main_menu.visible and main_menu.current == "levelup" else null
	if page != null and page.rolling(who):  # 動畫還沒跑完: 先全部停下來給他看, 再按一次才選
		page.stop(who)
		offer_at[who] = now - PICK_LOCK / 2
		return
	if i < 0:
		if not sim.reroll(who):
			return
		play("reroll")
	else:
		sim.pick(i, who)
		play("pick")
		picked_at[who] = now
	offer_at[who] = now  # 下一組選項接著出現時也先鎖一下, 連按不會誤選
	if page == null:
		return
	if sim.choosing():
		page.deal(who)
	else:
		main_menu.visible = false  # 還有寶箱的話, _process 會接著顯示
		for p in sim.party():
			picked_at[p] = now


# 3P、4P 只能用手把: 沒接的人選不了升級
func no_pad(who: int) -> bool:
	return who >= 2 and sim.party() > who and not uses_pad(who)


func take_loot() -> void:  # 開箱畫面按「收下」
	if locked():
		return
	sim.take_loot()
	play("take")
	hold()
	main_menu.visible = false


func hold() -> void:  # 開箱頁、路線圖底下等著的升級選項現在才看得到: 重新上鎖, 連按不會順便選走一張
	for p in sim.party():
		offer_at[p] = Time.get_ticks_msec()
		picked_at[p] = offer_at[p]  # 收下、選路和蓋塔也是同一顆鍵 (1、A): 剛按完的一瞬間不蓋塔


func quit_run() -> void:  # 放棄這局, 不給獸骨 (看過的武器和怪還是記進圖鑑)
	if started and sim.state == "won" and sim.outro > 0.0:  # 已經過關了, 還在走最後幾秒: 直接看結算 (第一次打倒空王的結局也在那裡播)
		sim.outro = 0.0
		main_menu.visible = false
		return
	if started and sim.state == "play" and (lab == null or lab.demo == null):  # 招式展示場不算一局
		Meta.note_codex(progress, sim)
		save_progress()
	enter_town()


func frame(layer: CanvasLayer, panel: PanelContainer, label: Label, size: int, where: int) -> void:
	panel.add_theme_stylebox_override("panel", UI.flat(Color(UI.BG, 0.85), UI.GOLD, 10.0))
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color("f4ecd8"))
	panel.add_child(label)
	layer.add_child(panel)
	panel.set_anchors_and_offsets_preset(where, Control.PRESET_MODE_MINSIZE, 10)
	if where == Control.PRESET_BOTTOM_LEFT:
		panel.grow_vertical = Control.GROW_DIRECTION_BEGIN


func _process(delta: float) -> void:
	if lab != null and lab.opened():  # 測試面板開著: 遊戲整個停住, 也不要在後面跳出升級、開箱
		return
	var pads := Input.get_connected_joypads()
	var seated := pad_seats() if sim.party() > 1 else {}
	for p in range(1, sim.party()):  # D-019 提議中: 2P 用方向鍵, 手把先給沒有鍵盤的 3P、4P (見 pad_owners)
		var v := Vector2.ZERO
		if p == 1:
			v = Vector2(float(Input.is_physical_key_pressed(keys["2P右"])) - float(Input.is_physical_key_pressed(keys["2P左"])), float(Input.is_physical_key_pressed(keys["2P下"])) - float(Input.is_physical_key_pressed(keys["2P上"])))
			if v != Vector2.ZERO:
				mate_pad = false
		for device in pads:
			if seated.get(device, -1) != p:
				continue
			var stick := pad_move(device)
			if p == 1 and stick != Vector2.ZERO:
				mate_pad = true
			v += stick
		sim.mate_moves[p - 1] = v.limit_length(1.0)
		if v.x != 0.0:
			mate_face[p - 1] = v.x < 0.0
	var solo := sim.party() == 1 and (lab == null or lab.demo == null)  # 招式展示場: 方向鍵用來換武器, 走路用 WASD
	var move := Vector2(
		float(Input.is_physical_key_pressed(keys.右) or solo and Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(keys.左) or solo and Input.is_key_pressed(KEY_LEFT)),
		float(Input.is_physical_key_pressed(keys.下) or solo and Input.is_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(keys.上) or solo and Input.is_key_pressed(KEY_UP)))
	if solo:
		move = Pad.merge(move, Input.get_connected_joypads().map(pad_move))  # 單人: 接著的每支手把都能控制英雄
	else:
		move = move.normalized()  # D-019 提議中: 多人時手把給隊友 (見 pad_owners)
	if move.x != 0.0:
		face_left = move.x < 0.0
	if perf != null:
		perf.step(delta)  # 量測模式自己呼叫 sim.step 並計時
	elif started and not main_menu.visible and Camp.stage == "":
		var step := minf(delta, MAX_STEP)
		if hitstop > 0.0:
			hitstop -= delta
			step *= HITSTOP_SPEED
		if lab != null:
			lab.hold(step)
		var going := sim.trip > 0.0
		sim.step(step, move)
		if going and sim.trip <= 0.0:  # 到了下一站
			Cinema.arrive(sim.route[sim.node], Time.get_ticks_msec() / 1000.0, sim.day)
			hold()
		tips.on = settings.hints and (lab == null or lab.demo == null)
		tips.step(sim, 0.0 if sim.paused() else step)  # 提示顯示的秒數跟著遊戲時間走: 單人選升級、開箱時遊戲停著, 提示不倒數
	if sim.paused() or (started and main_menu.visible):
		sim.quake = maxf(0.0, sim.quake - 30.0 * delta)  # 暫停時 (升級、開箱、Esc 選單) 模擬不跑, 震動也要停下來
	if sim.state != "play" and last_reward < 0:
		last_reward = Meta.farmed(progress, Meta.reward(sim))  # D-020 提議中: 農夫
		progress.bones += last_reward
		last_haul = Meta.haul(progress, sim.wood, sim.stone)  # D-025 提議中: 木頭、石頭帶回王城
		progress.wood += last_haul[0]
		progress.stone += last_haul[1]
		var good: bool = sim.state == "won"
		play("win" if good else "lose")
		progress.runs += 1
		progress.clock = Calendar.returned(Calendar.clean(progress.get("clock")), sim.day)
		for n in sim.rescued:  # D-018 提議中: 這局救到的人住進收容所
			if not progress.rescued.has(n):
				progress.rescued.append(n)
		progress.citizens += sim.citizens
		if sim.state == "won":
			progress.wins += 1
			if not progress.cleared.has(sim.difficulty):  # 在哪些難度過關過 (惡夢要先過困難)
				progress.cleared.append(sim.difficulty)
		last_threat = sim.boss_killed and (sim.route.is_empty() or progress.runs % D.BOSS_EVERY == 0)  # 路線每局都有頭目: 怪永久變強的速度還是和平常一樣, 每 BOSS_EVERY 局最多一次
		if last_threat:
			progress.threat += 1
		var shards := Meta.shards(progress).size()
		var ended := Meta.ended(progress)
		last_found = Meta.note_codex(progress, sim)
		last_shard = Meta.shards(progress).size() if Meta.shards(progress).size() > shards else 0
		if Meta.ended(progress) and not ended:  # 第一次打倒空王: 先看結局, 看完底下就是結算
			story_end = true
		last_best = Meta.note_best(progress, sim.kills, sim.level, sim.day if good else sim.day - 1)
		var map_days: int = D.NIGHTS_TO_WIN if good else sim.day - 1
		last_map = Meta.map_news(sim.map, sim.difficulty, map_days) if Meta.note_map(progress, sim.map, sim.difficulty, map_days) else ""
		last_achieved = Achieve.note(progress)
		last_run = {"won": good, "days": map_days, "boss": sim.boss_killed, "story": "ended" if Meta.ended(progress) and not ended else "" if last_shard == 0 else "whole" if last_shard == D.BOSSES.size() else "shard"}
		last_rank = Records.add(progress, Records.entry(sim.hero_kind, sim.map, sim.difficulty, sim.party(), map_days, sim.kills, sim.level, good, Time.get_date_string_from_system()))
		save_progress()
	if started and sim.state != "play" and sim.outro <= 0.0:  # 一局結束, 進結算畫面
		started = false
		if story_end:
			story_end = false
			add_child(Ending.new(progress.rescued, progress.citizens))
		main_menu.visible = true
		main_menu.show_result()
	elif started and not main_menu.visible and not sim.loot.is_empty():
		if loot_at == 0:
			loot_at = Time.get_ticks_msec() + 450  # 先讓開箱的光圈和震動跑一下再跳出畫面
		elif Time.get_ticks_msec() >= loot_at:
			loot_at = 0
			main_menu.visible = true
			main_menu.show_loot()
	elif started and not main_menu.visible and not sim.shelf.is_empty():  # 先挑車廂件再選路
		main_menu.visible = true
		main_menu.show_parts()
	elif started and not main_menu.visible and not sim.fork.is_empty():
		Camp.tick(self)
	elif started and not main_menu.visible and sim.choosing():
		main_menu.visible = true
		main_menu.show_levelup()
	for p in sim.party():
		var now_offer := sim.offer(p)
		if now_offer.is_empty():
			offer_at[p] = 0
		elif offer_at[p] == 0:
			offer_at[p] = Time.get_ticks_msec()
		elif now_offer != offer_was[p]:  # 選項整組換了 (寶箱把裡面的東西升滿, 重新出一次): 和剛出現一樣先鎖一下
			offer_at[p] = Time.get_ticks_msec()
		offer_was[p] = now_offer.duplicate()
	take_events()
	age_fx(delta)
	if sim.night != was_night:
		play("dusk" if sim.night else "dawn")
		was_night = sim.night
	if started and sim.state == "play":
		if sim.beast_hp < beast_was - 0.001:
			if Time.get_ticks_msec() / 1000.0 - last_played.get("bite", -9.0) >= Sfx.bite_gap(sim.biters):  # 一直被咬也只是一口一口, 咬的怪越多越密
				play("bite")
			bitten_at = Time.get_ticks_msec() / 1000.0
		if sim.beast_hp < sim.beast_max * 0.25 and not main_menu.visible and not sim.paused():
			play("warn")  # 巨獸快倒了: 心跳聲一直響到血量回來 (單人升級、開寶箱等著選的時候遊戲是停的, 和按暫停一樣不響)
		var downs: Array = [sim.down > 0.0]  # 原本只看 1P: 2P～4P 復活沒有聲音
		for m: Dictionary in sim.mates:
			downs.append(m.down > 0.0)
		for i in mini(downs.size(), down_was.size()):
			if down_was[i] and not downs[i]:
				play("revive")
				break
		var vent := Terrain.vent_state(sim) if vent_near() else "idle"
		if vent != vent_was and vent != "idle":
			play("vent_warn" if vent == "warn" else "vent_on")
		var link := not Resonance.linked(sim).is_empty()
		if link and not link_was:
			play("link")
		beast_was = sim.beast_hp
		down_was = downs
		vent_was = vent
		link_was = link
	var track := "town"
	if not started and town.visible and music.streams.has(town.room.song()):
		track = town.room.song()  # 在屋子裡: 每間有自己的音樂
	if started:
		track = "day" if not sim.night else "boss" if sim.boss() != null else "night"
	elif main_menu.visible and main_menu.current == "result":
		track = ""  # 結算畫面: 讓過關或失敗的那一聲自己響完
	music.tick(delta, track, heard, Music.loudness(sim) if started else 1.0)
	click_sound()
	Cam.follow(self, delta)
	Night.update(self, shade, Time.get_ticks_msec() / 1000.0)
	sparks.queue_redraw()
	Hud.update(self)
	hud.queue_redraw()
	queue_redraw()
	if Time.get_ticks_msec() < note_until:  # 蓋塔失敗的原因, 暫時蓋過左下的提示
		hint.text = note


# D-019 提議中: 第 i 支手把給第幾位玩家 (1 = 2P)。1P、2P 有鍵盤 (WASD、方向鍵), 所以手把先給 3P、4P, 多的才給 2P
# 例: 3 人 1 支手把 → 給 3P; 2 人 1 支手把 → 給 2P (方向鍵也能用)
static func pad_owners(party: int) -> Array:
	var order: Array = range(2, party)
	if party >= 2:
		order.append(1)
	return order


# 這支手把是第幾位玩家的 (0 = 1P); 多人時沒分到的手把回傳 -1
func pad_player(device: int) -> int:
	if sim.party() == 1:
		return 0
	return pad_seats().get(device, -1)


# 多人的手把座位 (哪支手把 → 第幾位玩家)。在城鎮每次照接著的順序重排 (和 pad_text 顯示的一樣);
# 出城後固定下來: 戰鬥中有人的手把拔掉, 其他人的手把不會跟著換人 (Pad.seat)
func pad_seats() -> Dictionary:
	seats = Pad.seat(seats if started else {}, Input.get_connected_joypads(), pad_owners(sim.party()))
	return seats


# 第 who 位玩家 (0 = 1P) 現在是不是用手把: 畫面上的按鍵提示照這個寫。
# 單人: 有接手把就算 (鍵盤和手把的鍵一起寫); 多人: 1P 一定是鍵盤, 3P、4P 一定是手把, 2P 兩種都能用, 看他最近按的是哪一種
func uses_pad(who: int) -> bool:
	var pads := Input.get_connected_joypads()
	if sim.party() == 1:
		return not pads.is_empty()
	var seated := pad_seats()
	return pads.any(func(device: int) -> bool: return seated.get(device, -1) == who) and (who != 1 or mate_pad)


# 現在的手把分配, 給城鎮和城門顯示; 有人沒手把就提醒
func pad_text() -> String:
	var n := Input.get_connected_joypads().size()
	var owners := pad_owners(players)
	var got := PackedStringArray()
	for i in mini(n, owners.size()):
		got.append("手把 %d → %dP" % [i + 1, owners[i] + 1])
	var t := "偵測到 %d 支手把" % n + ("：" + "、".join(got) if not got.is_empty() else "")
	var missing := PackedStringArray()
	for p in range(2, players):
		if not owners.slice(0, n).has(p):
			missing.append("%dP" % (p + 1))
	if not missing.is_empty():
		t += "\n！%s 沒有手把，不能操控" % "、".join(missing)
	return t


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	var code := key.physical_keycode
	if code == KEY_F2 and not started and (not main_menu.visible or main_menu.current == "gate"):  # D-019 提議中: 在城鎮、城門按 F2 切換人數 1→2→1 (結算和其他選單頁看不到人數, 不收)
		players = players % MAX_PLAYERS + 1
		town.refresh()
		play("build" if players > 1 else "deny")
		if main_menu.visible and main_menu.current == "gate":
			main_menu.show_page("gate")
		return
	if main_menu.visible:  # 選單自己處理按鈕, 這裡只管 Esc、升級的數字鍵和開箱的收下
		if main_menu.current == "levelup":
			if SOLO_PICK_KEYS.has(code):
				choose_for(0, SOLO_PICK_KEYS[code])
			elif sim.party() > 1:
				if MATE_PICK_KEYS.has(code) and (code != KEY_SHIFT or key.location == KEY_LOCATION_RIGHT):  # 左 Shift 在 1P 手邊, 不算 2P 重抽
					mate_pad = false
					choose_for(MATE_PICK_KEYS[code][0], MATE_PICK_KEYS[code][1])
			elif code in [KEY_LEFT, KEY_RIGHT, KEY_A, KEY_D, KEY_ENTER, KEY_KP_ENTER]:  # 還沒選到任何一張卡: 先選到第一張, 之後方向鍵移動、Enter 確定
				pad_focus()
		elif main_menu.current == "loot":
			if code in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_1]:
				take_loot()
		elif main_menu.current == "parts":
			if code >= KEY_1 and code <= KEY_1 + sim.shelf.size():
				take_part(code - KEY_1)
			elif code in [KEY_LEFT, KEY_RIGHT, KEY_A, KEY_D, KEY_ENTER, KEY_KP_ENTER]:
				pad_focus()
		elif main_menu.current == "route":  # 一定要選一條才能繼續, Esc 不關
			if code >= KEY_1 and code < KEY_1 + sim.fork.size():
				take_route(code - KEY_1)
			elif code in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_A, KEY_D, KEY_W, KEY_S, KEY_ENTER, KEY_KP_ENTER]:
				pad_focus()
		elif code == KEY_ESCAPE:
			main_menu.back()
		return
	if Camp.stage != "":  # 扎營、收營的幾秒: 按任何鍵跳過
		Camp.skip()
		return
	var choosing: bool = not sim.picks.is_empty() if sim.party() == 1 else MATE_PICK_KEYS.has(code) and not sim.offer(MATE_PICK_KEYS[code][0]).is_empty()
	if started and sim.trip > 0.0 and code != KEY_ESCAPE and not choosing:  # 去下一站的路上: 按任何鍵走更快 (出發時收走地上的經驗常常會升級, 那些鍵要留給選升級)
		sim.hurry = true
		return
	if town.visible:
		if code == KEY_ESCAPE:
			if town.panel_id != "":  # 建築的升級面板開著: Esc 先關面板 (鍵盤原本沒有別的鍵能關)
				town.close_panel()
				return
			main_menu.visible = true
			main_menu.show_page("main")
		return
	if code == KEY_ESCAPE:
		pause_run()
		return
	if route_test and code == KEY_F9 and started and sim.state == "play" and sim.fork.is_empty():  # 測遠征: 不用等一整個晝夜
		if not sim.night:
			sim.dusk()
		sim.dawn()
		return
	if sim.paused() or (sim.party() == 1 and Time.get_ticks_msec() < picked_at[0] + PICK_LOCK):  # 單人升級選項等著選時遊戲暫停, 不能蓋塔; 剛選完的一瞬間也不收 (1 2 3 同時是選升級和蓋塔的鍵, 連按會多蓋一座)
		return
	var mate_kind := mate_build(keys, code) if sim.party() > 1 else ""
	if mate_kind != "":  # D-019 提議中: 2P 在自己站的塔位蓋塔
		mate_pad = false
		sim.swap(1)
		try_build(mate_kind)
		sim.swap(1)
		return
	if Time.get_ticks_msec() < picked_at[0] + PICK_LOCK:  # 多人的 1P 也是: 選路、裝車廂件、收寶箱的 1 連按, 不會多蓋一座塔
		return
	for kind in BINDS.slice(4):
		if code == keys[kind]:
			try_build(kind)
			return


# 2P 按 code 要蓋的塔 ("" = 不是 2P 的蓋塔鍵): 設定裡的鍵, 或還沒被別的動作拿走的備用鍵
static func mate_build(keys: Dictionary, code: int) -> String:
	for i in range(4, BINDS.size()):
		if keys[P2_BINDS[i]] == code:
			return BINDS[i]
	return P2_BUILD.get(code, "") if not keys.values().has(code) else ""


# ---- 手把 (鍵盤在上面的 _unhandled_key_input) ----

func pad_move(device: int) -> Vector2:  # 一支手把的左搖桿加十字鍵
	return Pad.move(
		Vector2(Input.get_joy_axis(device, JOY_AXIS_LEFT_X), Input.get_joy_axis(device, JOY_AXIS_LEFT_Y)),
		Vector2(
			float(Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_RIGHT)) - float(Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_LEFT)),
			float(Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_DOWN)) - float(Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_UP))))


func pad_setup() -> void:  # Godot 內建只有 Enter 和空白鍵能按下選中的按鈕, 加上手把的 A
	var a := InputEventJoypadButton.new()
	a.device = -1  # 每一支手把
	a.button_index = JOY_BUTTON_A
	InputMap.action_add_event("ui_accept", a)


# 選單裡的上下左右和 A 鍵由 Godot 內建處理 (移動選取框、按下選中的按鈕), 會來到這裡的是沒被按鈕吃掉的
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventJoypadMotion:  # 推搖桿想選按鈕, 但目前沒有按鈕被選中
		if event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down") or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
			pad_focus()
		return
	var pad := event as InputEventJoypadButton  # pad.device 是哪一支手把, 單人先不分
	if pad == null or not pad.pressed:
		return
	var where: String = main_menu.current if main_menu.visible else "town" if town.visible else "play" if started else ""
	if where == "play" and Camp.stage != "":
		Camp.skip()
		return
	if where == "play" and pad_player(pad.device) == 1:
		mate_pad = true
	if where == "levelup":  # A B X 選、Y 重抽
		var who := pad_player(pad.device)
		var i := Pad.pick(pad.button_index)
		if who == 1:
			mate_pad = true
		if who >= 0 and i > Pad.NO_PICK:
			choose_for(who, i)
			return
	var act := Pad.action(pad.button_index, where, Pad.towers(pad_keys))
	if where == "play" and sim.trip > 0.0 and act != "pause":
		sim.hurry = true
		return
	if act == "focus":
		pad_focus()
	elif act == "pause":
		pause_run()
	elif act == "menu":
		main_menu.visible = true
		main_menu.show_page("main")
	elif act == "back":
		main_menu.back()
	elif act.begins_with("build:"):
		var who := pad_player(pad.device)  # D-019 提議中: 多人時蓋在拿這支手把的玩家站的塔位
		if who >= 0 and not sim.paused() and Time.get_ticks_msec() >= picked_at[who] + PICK_LOCK:  # 暫停時、剛選完升級的一瞬間不蓋 (A B X Y 同時是選升級和蓋塔的鍵)
			sim.swap(who)
			try_build(act.trim_prefix("build:"))
			sim.swap(who)


# 目前畫面上沒有按鈕被選中時 (例如從選單回到城鎮), 選第一個能按的, 手把才有地方開始移動
func pad_focus() -> void:
	var page: Node = main_menu.pages[main_menu.current] if main_menu.visible else town if town.visible else null
	if page == null:
		return
	var held := get_viewport().gui_get_focus_owner()
	if held != null and held.is_visible_in_tree() and page.is_ancestor_of(held):
		return
	for b: Button in page.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and not b.disabled and b.focus_mode != Control.FOCUS_NONE:
			b.grab_focus()
			return


# ---- 效果與聲音 ----

func take_events() -> void:
	fx.take(self)
	if settings.shake > 0:
		if sim.boss_killed and not last_boss:
			hitstop = maxf(hitstop, HITSTOP.boss)
		elif sim.chests.size() > last_chests:
			hitstop = maxf(hitstop, HITSTOP.elite)
		if sim.sounds.has("down"):
			hitstop = maxf(hitstop, HITSTOP.down)
	last_chests = sim.chests.size()
	last_boss = sim.boss_killed
	var heard_now := {}  # 同一幀同一種聲音只播一次 (三百隻怪時一幀會有上百個 hit)
	for id in sim.sounds:
		if not heard_now.has(id):
			heard_now[id] = true
			play(hit_voice() if id == "hit" else id)
	sim.clear_events()


# 這一幀打到的怪裡面, 要播哪一種受擊聲。sim.sounds 裡一律只寫 "hit" (模擬指紋會算到它), 種類寫在 sim.hits
func hit_voice() -> String:
	for id: String in Sfx.HITS:
		if sim.hits.any(func(h: Array) -> bool: return h[2] == id):
			return id
	return "hit"


func age_fx(delta: float) -> void:
	fx.age(delta, self)


func clear_fx() -> void:
	fx.clear(sim)
	hitstop = 0.0
	last_chests = 0
	last_boss = false


# ---- 蓋塔失敗的回饋 ----

var note := ""  # 暫時顯示在左下提示列的一句話
var note_until := 0  # 顯示到這個時間 (毫秒)


# 按了蓋塔鍵: 蓋不成而且知道原因, 就播失敗音效並在提示列寫原因
func try_build(kind: String) -> void:
	if lab != null and lab.demo != null:  # 招式展示場不蓋塔
		return
	var why := build_block(sim, kind)
	if sim.build(kind) or why == "":
		return
	note = why
	note_until = Time.get_ticks_msec() + 1800
	play("deny")


# 現在按下去為什麼蓋不成 (或升不了級)。蓋得成, 或不在塔位上, 回傳空字串
static func build_block(s: Sim, kind: String) -> String:
	if Works.near(s):
		return Works.block(s, kind)
	var slot := s.slot_near_hero()
	if slot < 0 or s.state != "play":
		return ""
	var t: Sim.Tower = s.tower_at(slot)
	if t == null:
		var short: int = D.TOWERS[kind].cost - s.stored
		return "車上養分不夠，蓋%s還差 %d" % [kind, short] if short > 0 else ""
	if t.lv >= D.TOWER_MAX_LV:
		return "%s已經滿級，不能再升級" % D.TOWER_EVOLVED[t.kind][0]
	var lack := s.upgrade_cost(t) - s.stored
	return "車上養分不夠，升級%s還差 %d" % [t.kind, lack] if lack > 0 else ""


# 混音: 同一種聲音有最短間隔和同時播放上限 (sfx.gd 的 RULES), 一大群怪同時被打也不會爆音或吵成一片
func play(id: String, _gap := 0.0) -> void:  # _gap 沒有用 (間隔改看 sfx.gd 的 RULES), 留著是因為 view/town.gd 還照舊的寫法傳兩個參數
	if not sounds.has(id):
		return
	var rule := Sfx.rule(id)
	var now := Time.get_ticks_msec() / 1000.0
	var kin := Sfx.share(id)
	if now - last_played.get(kin, -9.0) < rule[0]:
		return
	var free := -1
	var same := 0
	var noise := 0
	var weakest := -1  # 喇叭全滿時, 重要的提示搶走最早開始的雜音
	for i in speakers.size():
		if not speakers[i].playing:
			if free < 0:
				free = i
			continue
		if Sfx.share(speaker_id[i]) == kin:
			same += 1
		if Sfx.rule(speaker_id[i])[2] == 0:
			noise += 1
			if weakest < 0 or speaker_at[i] < speaker_at[weakest]:
				weakest = i
	if same >= rule[1] or (rule[2] == 0 and noise >= NOISE_SPEAKERS):
		return
	if free < 0 and rule[2] >= 2:
		free = weakest
	if free < 0:
		return
	last_played[kin] = now
	if rule[2] >= 2:
		loud_at = Time.get_ticks_msec()
	speaker_id[free] = id
	speaker_at[free] = now
	speakers[free].stream = sounds[id]
	speakers[free].volume_db = SPEAKER_DB + Sfx.gain(id)
	speakers[free].pitch_scale = 1.0 + randf_range(-rule[3], rule[3])
	if id == "gem":  # 連著撿經驗: 一顆比一顆高半音, 最多高八度; 停 0.6 秒就回到原本的音
		gem_step = gem_step + 1 if now - gem_at < 0.6 else 0
		gem_at = now
		speakers[free].pitch_scale = pow(2.0, mini(gem_step, 12) / 12.0)
	speakers[free].play()


func playing_count() -> int:  # 現在有幾個喇叭在響 (測試用)
	var n := 0
	for speaker in speakers:
		n += int(speaker.playing)
	return n


# ---- 選單的聲音 ----

func wire_button(n: Node) -> void:
	if n is BaseButton:
		n.pressed.connect(func() -> void: click_at = Time.get_ticks_msec())


var click_at := -1000  # 上一次按下按鈕的時間 (毫秒)
var click_due := -1  # 還沒配上聲音的那一次按下
var loud_at := -1000  # 上一次播重要提示的時間 (毫秒)
var focus_was: Control


# 按鈕按下去: 這個動作自己有聲音 (買東西、選升級、蓋不成) 就不再疊一聲「喀」
func click_sound() -> void:
	if click_at == click_due:
		return
	click_due = click_at
	if Time.get_ticks_msec() - loud_at > 120:
		play("click")


func focus_moved(to: Control) -> void:  # 鍵盤或手把在按鈕之間移動; 頁面剛打開時自動選第一個不算
	var from := focus_was
	focus_was = to
	if is_instance_valid(from) and from.is_visible_in_tree() and Time.get_ticks_msec() - click_at > 150:
		play("move")


func _input(event: InputEvent) -> void:
	if not heard and event.is_pressed() and (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton or event is InputEventScreenTouch):
		heard = true
	# 王城一覽優先接滑鼠、鍵盤與手把；F2／Esc／Start 留給原有路由。
	if is_instance_valid(town) and town.visible and not main_menu.visible and town.handle_input(event):
		get_viewport().set_input_as_handled()


func _draw() -> void:
	if town.visible:  # 城鎮的畫面把戰場整個蓋住, 不用畫
		if stage != null:
			stage.rest()
		return
	Draw.world(self)
