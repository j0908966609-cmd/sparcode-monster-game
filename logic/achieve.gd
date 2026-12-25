# 本機成就: 一局結束時看進度 (progress) 拿到哪些, 存在 progress.achieved。只看存檔裡的進度, 不碰節點
# 之後接 Steam 成就時用同一組 id (要先有 Steamworks 帳號, #74)

const D := preload("res://data.gd")
const Meta := preload("res://logic/meta.gd")

# [id, 名字, 怎麼拿]; 順序就是成就頁的順序
const LIST := [
	["first_run", "第一次出征", "出城打一局"],
	["first_win", "天亮了", "撐過 5 個夜晚過關一次"],
	["first_boss", "屠獸者", "打倒任何一隻頭目"],
	["all_bosses", "三王落幕", "角獸王、深淵母巢、酸霧女王都打倒過"],
	["kills_1000", "千刃", "一局殺 1000 隻怪"],
	["first_evolve", "蛻變", "第一次進化武器"],
	["evolve_5", "兵器譜", "進化過 5 種武器"],
	["all_heroes", "四人同行", "4 位英雄都解鎖"],
	["all_npcs", "無人落下", "獵戶、藥師、老兵都救回來"],
	["all_maps", "走遍荒野", "3 張地圖都過關過"],
	["nightmare", "噩夢醒來", "在惡夢難度過關"],
	["inferno", "煉獄行者", "在煉獄難度過關"],
]


static func ids() -> Array:
	return LIST.map(func(row: Array) -> String: return row[0])


static func earned(p: Dictionary, id: String) -> bool:
	var book: Dictionary = p.get("codex", {})
	var slain: Dictionary = book.get("slain", {})
	match id:
		"first_run":
			return p.get("runs", 0) >= 1
		"first_win":
			return p.get("wins", 0) >= 1
		"first_boss":
			return D.BOSSES.any(func(b: String) -> bool: return slain.has(b))
		"all_bosses":
			return D.BOSSES.all(func(b: String) -> bool: return slain.has(b))
		"kills_1000":
			return p.get("best", {}).get("kills", 0) >= 1000
		"first_evolve":
			return book.get("evolved", []).size() >= 1
		"evolve_5":
			return book.get("evolved", []).size() >= 5
		"all_heroes":
			return D.HEROES.keys().all(func(h: String) -> bool: return Meta.has_hero(p, h))
		"all_npcs":
			return D.NPCS.keys().all(func(n: String) -> bool: return p.get("rescued", []).has(n))
		"all_maps":
			var rows: Dictionary = Meta.maps(p.get("maps"))
			return D.MAPS.keys().all(func(m: String) -> bool: return rows.get(m, {}).values().any(func(days: int) -> bool: return days >= D.NIGHTS_TO_WIN))
		"nightmare":
			return p.get("cleared", []).has("惡夢")
		"inferno":
			return p.get("cleared", []).has("煉獄")
	return false


# 更新 progress.achieved (存檔裡不認得的 id 丟掉), 回傳這次新拿到的名字 (給結算畫面寫)
static func note(p: Dictionary) -> Array:
	var old = p.get("achieved", [])
	var have: Array = []
	if old is Array:
		have = ids().filter(func(id: String) -> bool: return old.has(id))
	var fresh: Array = []
	for row: Array in LIST:
		if not have.has(row[0]) and earned(p, row[0]):
			have.append(row[0])
			fresh.append(row[1])
	p.achieved = ids().filter(func(id: String) -> bool: return have.has(id))
	return fresh
