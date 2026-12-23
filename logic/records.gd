# 戰績: 打得最好的 10 局 (本機排行榜), 存在 progress.records。只看資料, 不碰節點
# 排名: 過關的在前, 再比撐過幾天, 再比難度 (難的在前), 再比擊殺

const D := preload("res://data.gd")
const Meta := preload("res://logic/meta.gd")

const KEEP := 10


static func entry(hero: String, map_name: String, difficulty: String, party: int, days: int, kills: int, level: int, won: bool, date: String) -> Dictionary:
	return {"hero": hero, "map": map_name, "difficulty": difficulty, "party": party, "days": days, "kills": kills, "level": level, "won": won, "date": date}


static func better(a: Dictionary, b: Dictionary) -> bool:
	if a.won != b.won:
		return a.won
	if a.days != b.days:
		return a.days > b.days
	var levels: Array = D.DIFFICULTIES.keys()
	if a.difficulty != b.difficulty:
		return levels.find(a.difficulty) > levels.find(b.difficulty)
	return a.kills > b.kills


# 存檔裡的戰績: 長得不對的 (名字已經不存在、型別不對) 丟掉, 排好、只留前 KEEP 名
static func clean(raw: Variant) -> Array:
	var out := []
	if not raw is Array:
		return out
	for r in raw:
		if not r is Dictionary or not D.HEROES.has(r.get("hero")) or not D.MAPS.has(r.get("map")) or not D.DIFFICULTIES.has(r.get("difficulty")):
			continue
		var won = r.get("won")
		out.append(entry(r.hero, r.map, r.difficulty, clampi(Meta.whole(r.get("party"), 1), 1, 4),
			maxi(0, Meta.whole(r.get("days"), 0)), maxi(0, Meta.whole(r.get("kills"), 0)), maxi(1, Meta.whole(r.get("level"), 1)),
			won is bool and won, str(r.get("date", ""))))
	out.sort_custom(better)
	return out.slice(0, KEEP)


# 記一筆, 回傳排第幾名 (1 起算); 沒擠進前 KEEP 名回 0
static func add(progress: Dictionary, e: Dictionary) -> int:
	var list := clean(progress.get("records"))
	var rank := list.size() + 1
	for i in list.size():
		if better(e, list[i]):
			rank = i + 1
			break
	list.insert(rank - 1, e)
	progress.records = list.slice(0, KEEP)
	return rank if rank <= KEEP else 0
