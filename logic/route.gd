extends RefCounted
# 遠征路線 (D-050 提議中): 一局是一張往上分岔的路線圖, 走完一個節點 (一個晝夜) 選下一個, 所有的路最後都到頭目。
# 這裡只產生路線圖和回答「從這裡可以去哪」; 每種節點差在哪裡在 data.gd 的 ROUTE_KINDS

const D := preload("res://data.gd")


# 照種子產生一張路線圖 (同一個種子每次都一樣)。maps: 這位玩家開放了的地圖
# 回傳一串節點, 編號就是在這一串裡的位置: {"layer": 第幾層, "slot": 這一層由左到右第幾個, "map": 地圖, "kind": 種類, "next": [可以去的節點編號]}
# 第一個是起點, 最後一個是頭目 (next 是空的)。第 k 層有 k + 1 個節點, 各通到上一層左右兩個: 每次天亮都有兩條路可以選, 線也不會交叉。
# 同一層的種類都不一樣, 兩條路才有得選; 也不會和下面通過來的那兩個一樣, 不會連走兩站同一種
static func make(seed_value: int, maps: Array) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var open := maps.filter(func(m: String) -> bool: return D.MAPS.has(m))
	if open.is_empty():
		open = [D.MAP]
	var home: String = D.MAP if open.has(D.MAP) else open[0]
	var boss := D.ROUTE_LAYERS * (D.ROUTE_LAYERS + 1) / 2
	var nodes := []
	var below := []  # 下面一層的種類
	for layer in D.ROUTE_LAYERS:
		var kinds := []
		while kinds.is_empty() or range(below.size()).any(func(i: int) -> bool: return below[i] in [kinds[i], kinds[i + 1]]):
			kinds = D.ROUTE_KINDS.keys().filter(func(k: String) -> bool: return k != D.ROUTE_START)
			for i in kinds.size():  # 用自己的亂數洗牌: 同一個種子每次都一樣
				kinds.append(kinds.pop_at(rng.randi() % (kinds.size() - i)))
		below = [] if layer == 0 else kinds.slice(0, layer + 1)
		for slot in layer + 1:
			var up := nodes.size() + layer + 1  # 上一層左邊那個
			nodes.append({"layer": layer, "slot": slot,
				"map": home if layer == 0 else open[rng.randi() % open.size()],
				"kind": D.ROUTE_START if layer == 0 else kinds[slot],
				"next": [up, up + 1] if layer < D.ROUTE_LAYERS - 1 else [boss]})
	nodes.append({"layer": D.ROUTE_LAYERS, "slot": 0, "map": home, "kind": D.ROUTE_BOSS, "next": []})
	return nodes


# 從 at 這個節點可以去的節點編號 (頭目之後沒有了)
static func choices(route: Array, at: int) -> Array:
	return route[at].next if at >= 0 and at < route.size() else []


static func is_boss(route: Array, at: int) -> bool:
	return at == route.size() - 1
