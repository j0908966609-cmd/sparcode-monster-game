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
const SAVE := "user://meta.cfg"  # 預設和 game.gd 同一個檔, 自己用 [tips] 這一段

# 提示的句子: 一句話一件事, 畫面上已經看得到的不重複講 (快天黑的大字在 view/hud.gd)。順序就是優先順序: 同時符合好幾個時先講前面的
const ALL := {
	"夜晚": "天黑了，守在戰車旁邊。戰車被攻破就輸了",
	"黃昏": "天黑前把身上的養分帶回戰車",
	"塔著火": "塔著火就不會打，站到旁邊 2 秒撲滅它",
	"加碼": "全員站進圖騰的圈 3 秒：今晚更難，寶箱更多",
	"提早開打": "提早開打：全員站到巨獸前的綠圈 3 秒，換養分",
	"移動": "WASD 移動，武器會自己打。跟著戰車走",
	"晶簇": "走到綠色晶簇旁邊，會自己敲碎它",
	"神龕": "站進神龕的圈裡 3 秒，全隊都會變強",
	"身上養分": "把養分帶回戰車旁邊，會自動存起來",
	"蓋塔": "養分夠了：走樓梯上戰車，在方格按 1～6 蓋塔",
	"共鳴": "待在戰車附近，塔和配對的武器都會變強",  # 金色圈只在走出範圍時才畫 (view/draw.gd): 蓋完塔人就在車上, 這時叫人「待在圈裡」畫面上沒有圈
	"操塔": "站在塔旁邊，那座塔會打得更快",
	"升級": "每次升級選一張卡：拿新的，或把手上的變強",
	"多人升級": "升級了！按自己角色旁小框裡的鍵選一個",
	"工事": "木頭石頭夠了：到馬車的木頭堆修車、加護欄",
}
const URGENT := ["夜晚", "黃昏", "塔著火"]  # 這幾句等不得: 別的句子講到一半也直接換過去
const SHOW := 8.0  # 一句話顯示幾秒
const GAP := 1.5  # 兩句話之間隔幾秒
const SEE := 380.0  # 晶簇離英雄多近算「看到了」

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


# 現在該講哪一句 (還沒講過、而且條件符合的第一句); 沒有就回傳 ""。升級那兩句由選單和多人的小框自己問 (take)
static func due(s: Sim, seen_ids: Array) -> String:
	if s.state != "play":
		return ""
	for id in ALL:
		if not seen_ids.has(id) and fits(s, id):
			return id
	return ""


static func fits(s: Sim, id: String) -> bool:
	match id:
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
		"多人升級":
			return s.party() > 1 and not s.picks.is_empty()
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


# 這句還沒講過就回傳句子並記成講過 (升級畫面用: 那時遊戲是暫停的, 句子直接寫在畫面上); 講過了回傳 ""
func take(id: String) -> String:
	if seen.has(id):
		return ""
	seen.append(id)
	save()
	return ALL[id]


func text() -> String:
	return ALL.get(showing, "")
