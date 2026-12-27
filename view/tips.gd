extends RefCounted
# 新手提示: 第一次遇到某件事時, 畫面下方出現一句話 (不暫停遊戲)。每句只出現一次, 記在存檔裡; 設定頁可以重置
# 只管畫面上的字, 不影響玩法

const D := preload("res://data.gd")
const SaveDir := preload("res://logic/save_dir.gd")
const Sim := preload("res://sim.gd")
const Works := preload("res://logic/works.gd")
const Towers := preload("res://logic/towers.gd")
const Bet := preload("res://logic/bet.gd")
const Early := preload("res://logic/early.gd")
const Deck := preload("res://logic/deck.gd")
const Weapons := preload("res://logic/weapons.gd")
const Codex := preload("res://view/codex.gd")
const NOWHERE := Vector2.INF
const SAVE := "user://meta.cfg"  # 預設和 game.gd 同一個檔, 自己用 [tips] 這一段

# 提示的句子: 一句話一件事, 畫面上已經看得到的不重複講 (快天黑的大字在 view/hud.gd)。順序就是優先順序: 同時符合好幾個時先講前面的
# 講某樣東西的, 小字直接出現在那樣東西旁邊 (spot); 其他的在畫面下方一行
const ALL := {
	"夜晚": "天黑了，守在戰車旁邊。戰車被攻破就輸了",
	"黃昏": "天黑前把身上的養分帶回戰車",
	"塔著火": "塔著火就不會打，站到旁邊 2 秒撲滅它",
	"倒下": "倒下不算輸，等幾秒就會復活。戰車還在就能繼續",
	"進化": "條件湊齊了，再開一個寶箱就會進化",
	"寶箱": "走過去打開：武器變強，條件湊齊的會進化",
	"加碼": "全員站進圖騰的圈 3 秒：今晚更難，寶箱更多",
	"提早開打": "提早開打：全員站到巨獸前的綠圈 3 秒，換養分",
	"道具:烤肉": "烤肉：碰到就回血",
	"道具:磁石": "磁石：地上的經驗全部飛過來",
	"道具:震波": "震波：炸掉附近的怪",
	"道具:沙漏": "沙漏：附近的怪停住幾秒",
	"移動": "WASD 移動，武器會自己打。跟著戰車走",
	"晶簇": "走到綠色晶簇旁邊，會自己敲碎它",
	"神龕": "站進神龕的圈裡 3 秒，全隊都會變強",
	"破石像": "碰了會叫醒一群怪，打完有寶箱",
	"破屋": "有人躲在裡面：在屋前待 3 秒，再帶他回馬車",
	"牢籠": "有人被關著：在旁邊待 3 秒打開，再帶他回馬車",
	"樹石": "靠近樹和石頭會自己採。拿來修車，剩的帶回王城",
	"身上養分": "把養分帶回戰車旁邊，會自動存起來",
	"蓋塔": "養分夠了：走樓梯上戰車，在方格按 1～6 蓋塔",
	"塔:箭塔": "箭塔：射得快，一次打一隻",
	"塔:砲塔": "砲塔：會爆炸，怪擠在一起時最好用",
	"塔:冰霜塔": "冰霜塔：讓怪變慢，砲塔再炸更痛",
	"塔:雷塔": "雷塔：電流會跳到旁邊的怪",
	"塔:毒霧塔": "毒霧塔：在地上留毒，怪走過一直扣血",
	"塔:修補塔": "修補塔：不打怪，幫戰車回血",
	"共鳴": "待在戰車附近，塔和配對的武器都會變強",  # 金色圈只在走出範圍時才畫 (view/draw.gd): 蓋完塔人就在車上, 這時叫人「待在圈裡」畫面上沒有圈
	"操塔": "站在塔旁邊，那座塔會打得更快",
	"車上": "站在車上，地面的怪打不到你，會改去咬戰車",
	"跳車": "在車邊一直往外走，就會跳下車",
	"工事": "木頭石頭夠了：到馬車的木頭堆修車、加護欄",
}
# 第一次遇到這些怪時, 在牠旁邊寫牠會做什麼 (句子用圖鑑的)。爬行者、重甲看就知道, 不用講
const FOES := ["衝鋒者", "吐酸者", "分裂者", "自爆蟲", "治療者", "飛蝠", "鑽地蟲", "攻城蟲", "竊食蟲", "爆囊蟲", "鐵殼蟲", "擄人怪", "角獸王", "深淵母巢", "酸霧女王"]
# 升級畫面最下面的小字: 每次升級講一句, 講完就沒有了
const CARDS := {
	"升級": "每次升級選一張卡：拿新的，或把手上的變強",
	"卡片配對": "武器升到滿級，身上有配對的被動，再開寶箱就會進化",
	"卡片星號": "有 ★ 的卡，是你的武器進化要用的",
	"卡片共鳴": "有 ◆ 的武器，蓋對應的塔會一起變強",
	"卡片格數": "武器和被動的格子有限，先拿能配成一對的",
	"卡片重抽": "三張都不想要就重抽，每局次數有限",
}
const URGENT := ["夜晚", "黃昏", "塔著火"]  # 這幾句等不得: 別的句子講到一半也直接換過去
const SHOW := 7.0  # 一句話顯示幾秒
const GAP := 5.0  # 兩句話之間隔幾秒 (句子多, 不要一句接一句)
const SEE := 380.0  # 晶簇離英雄多近算「看到了」

var on := true  # 設定的「遊戲提示」
var seen: Array = []  # 已經講過的
var showing := ""  # 現在顯示的是哪一句 (ALL 的鍵)
var left := 0.0  # 還要顯示幾秒
var wait := 2.0  # 還要等幾秒才講下一句
var keep := true  # 講過的要不要寫進存檔 (測試關掉)
var path := SAVE  # 讀寫哪個存檔: game.gd 讀進度時告訴我 (read), 破解版和測試用的是別的檔


# 從 game.gd 現在用的那個存檔讀「講過哪些」。要等 game.gd 把舊存檔搬過來之後才讀、才寫:
# 先寫的話會在新資料夾生出一個只有 [tips] 的存檔, 舊進度就不會被搬過來了 (logic/save_dir.gd 看到有檔就不搬)
func read(from: String) -> void:
	path = from
	seen = []
	var cfg := ConfigFile.new()
	if SaveDir.read(cfg, path) == OK:
		var got = cfg.get_value("tips", "seen", [])
		if got is Array:
			seen = got


func save() -> void:
	if not keep:
		return
	var cfg := ConfigFile.new()
	SaveDir.read(cfg, path)  # 保留檔案裡其他段落
	cfg.set_value("tips", "seen", seen)
	SaveDir.write(cfg, path)


# 設定頁的「重置新手提示」
func reset() -> void:
	seen = []
	showing = ""
	left = 0.0
	wait = 2.0
	save()


# 新的一局開始: 上一局講到一半的那句不要留到這一局的開頭 (例如夜裡放棄, 下一局白天還寫著「天黑了」)
func new_run() -> void:
	showing = ""
	left = 0.0
	wait = 2.0


# 現在該講哪一句 (還沒講過、而且條件符合的第一句); 沒有就回傳 ""。升級畫面的由選單自己問 (card_tip)
static func due(s: Sim, seen_ids: Array) -> String:
	if s.state != "play":
		return ""
	for id in ALL:
		if not seen_ids.has(id) and fits(s, id):
			return id
	for e: Sim.Enemy in s.enemies:
		if FOES.has(e.kind) and not seen_ids.has("怪:" + e.kind) and e.pos.distance_to(s.hero) < SEE:
			return "怪:" + e.kind
	return ""


# 這句在講哪裡的東西 (世界座標); 沒有特定的東西是 NOWHERE
static func spot(s: Sim, id: String) -> Vector2:
	var what := id.get_slice(":", 1)
	match id.get_slice(":", 0):
		"怪":
			return nearest(s, s.enemies.filter(func(e: Sim.Enemy) -> bool: return e.kind == what).map(func(e: Sim.Enemy) -> Vector2: return e.pos))
		"道具":
			return nearest(s, s.pickups.filter(func(p: Dictionary) -> bool: return p.kind == what).map(func(p: Dictionary) -> Vector2: return p.pos))
		"塔":
			for t: Sim.Tower in s.towers:
				if t.kind == what:
					return s.slot_pos(t.slot)
		"寶箱":
			return nearest(s, s.chests)
		"晶簇":
			return nearest(s, s.crystals.filter(func(c: Dictionary) -> bool: return not c.has("kind")).map(func(c: Dictionary) -> Vector2: return c.pos))
		"樹石":
			return nearest(s, s.crystals.filter(func(c: Dictionary) -> bool: return c.has("kind")).map(func(c: Dictionary) -> Vector2: return c.pos))
		"神龕", "破石像", "破屋", "牢籠":
			return nearest(s, s.sites.filter(func(x: Dictionary) -> bool: return x.kind == id and x.state == "closed").map(func(x: Dictionary) -> Vector2: return x.pos))
		"塔著火":
			var hot: Array = Towers.burning(s)
			return s.slot_pos(hot[0].slot) if not hot.is_empty() and hot[0] is Sim.Tower else NOWHERE
		"工事":
			return s.beast + D.WORKBENCH
	return NOWHERE


static func nearest(s: Sim, list: Array) -> Vector2:
	var best := NOWHERE
	for p: Vector2 in list:
		if p.distance_squared_to(s.hero) < minf(best.distance_squared_to(s.hero), SEE * SEE * 2.0):
			best = p
	return best


static func fits(s: Sim, id: String) -> bool:
	if id.contains(":"):
		return spot(s, id) != NOWHERE
	match id:
		"倒下":
			return s.down > 0.0
		"寶箱", "樹石", "破石像", "破屋", "牢籠":
			return spot(s, id) != NOWHERE
		"進化":
			return s.weapons.keys().any(func(w: String) -> bool: return Weapons.can_evolve(s, w))
		"車上":
			return s.night and Deck.deck(s).has_point(s.hero + Deck.FEET - s.beast)
		"跳車":
			return not s.night and not s.towers.is_empty() and Deck.deck(s).has_point(s.hero + Deck.FEET - s.beast)
		"移動":
			return not s.night and s.day == 1
		"晶簇":
			return not s.night and s.crystals.any(func(c: Dictionary) -> bool: return not c.has("kind") and c.pos.distance_to(s.hero) < SEE)  # 樹和石頭也放在 crystals 裡 (有 kind): 旁邊只有樹時不講「綠色晶簇」
		"神龕":
			return s.sites.any(func(x: Dictionary) -> bool: return x.kind == "神龕" and x.state == "closed" and x.pos.distance_to(s.hero) < SEE)
		"身上養分":
			return s.carried > 0
		"蓋塔":
			return s.stored >= cheapest() and s.towers.size() < s.slots
		"共鳴":
			return not s.towers.is_empty()
		"操塔":
			return s.tower_at(s.slot_near_hero()) != null
		"塔著火":
			return not Towers.burning(s).is_empty()
		"黃昏":
			return not s.night and s.clock < DUSK_WARN
		"夜晚":
			return s.night
		"加碼":
			return Bet.open(s)
		"提早開打":
			return Early.open(s) and s.day > 1  # 第一晚先講加碼, 一次教一件事
		"工事":
			return Works.affordable(s)
	return false


const DUSK_WARN := 15.0  # 白天剩幾秒開始提醒快天黑 (HUD 的提醒也用這個)


static func cheapest() -> int:
	var low := 9999
	for kind in D.TOWERS:
		low = mini(low, int(D.TOWERS[kind].cost))
	return low


# 每幀呼叫 (只在遊戲真的在跑的時候): 倒數現在這句, 講完隔一下再講下一句
func step(s: Sim, delta: float) -> void:
	if not on:
		showing = ""
		return
	var id := due(s, seen)
	if showing != "" and not (URGENT.has(id) and not URGENT.has(showing)):
		left -= delta
		if left <= 0.0:
			showing = ""
			wait = GAP
		return
	wait -= delta
	if wait > 0.0 and showing == "":
		return
	if id != "":
		if showing != "" and left > SHOW * 0.5:
			seen.erase(showing)  # 講不到一半就被「快天黑／天黑了」插隊 (最短只出現一兩秒): 不算講過, 之後條件符合再講一次
		showing = id
		left = SHOW
		seen.append(id)
		save()


# 升級畫面最下面的一句 (那時遊戲是暫停的): 還沒講過的第一句, 並記成講過; 都講過或提示關掉是 ""
func card_tip() -> String:
	for id: String in CARDS if on else {}:
		if not seen.has(id):
			seen.append(id)
			save()
			return CARDS[id]
	return ""


func text() -> String:
	if showing.begins_with("怪:"):
		var kind := showing.trim_prefix("怪:")
		return "%s：%s" % [kind, Codex.NOTES[kind].trim_prefix("頭目。").trim_suffix("。")]
	return ALL.get(showing, "")
