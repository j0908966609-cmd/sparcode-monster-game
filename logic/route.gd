extends RefCounted
# 遠征路線 (D-050 提議中): 一局是一張往上分岔的路線圖, 走完一個節點 (一個晝夜) 選下一個, 所有的路最後都到頭目。
# 這裡只產生路線圖和回答「從這裡可以去哪」, 還沒有接進遊戲

const D := preload("res://data.gd")


# 照種子產生一張路線圖 (同一個種子每次都一樣)。maps: 這位玩家開放了的地圖
# 回傳一串節點, 編號就是在這一串裡的位置: {"layer": 第幾層, "slot": 這一層由左到右第幾個, "map": 地圖, "kind": 種類, "next": [可以去的節點編號]}
# 第一個是起點, 最後一個是頭目 (next 是空的)
static func make(seed_value: int, maps: Array) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var open := maps.filter(func(m: String) -> bool: return D.MAPS.has(m))
	if open.is_empty():
		open = [D.MAP]
	var kinds := D.ROUTE_KINDS.keys()
	var layers := []  # 每一層的節點編號
	var nodes := []
	for layer in D.ROUTE_LAYERS:
		var pairs := []  # 同一層的節點兩兩不一樣 (地圖或種類至少一個不同), 選路才有得選
		for m: String in open:
			for k: String in kinds:
				pairs.append([m, k])
		var width := 1 if layer == 0 else mini(rng.randi_range(2, D.ROUTE_WIDTH), pairs.size())
		var row := []
		for slot in width:
			var pick: Array = [D.MAP if open.has(D.MAP) else open[0], D.ROUTE_START] if layer == 0 else pairs.pop_at(rng.randi() % pairs.size())
			row.append(nodes.size())
			nodes.append({"layer": layer, "slot": slot, "map": pick[0], "kind": pick[1], "next": []})
		layers.append(row)
	layers.append([nodes.size()])
	nodes.append({"layer": D.ROUTE_LAYERS, "slot": 0, "map": nodes[0].map, "kind": D.ROUTE_BOSS, "next": []})
	for layer in D.ROUTE_LAYERS:
		link(nodes, layers[layer], layers[layer + 1], rng)
	return nodes


# 把下面一層接到上面一層: 兩邊都從最左邊開始, 每一步往右走下面、上面或兩邊一起, 走到的那一對連起來。
# 這樣每個節點都有路進來、有路出去, 線也不會交叉
static func link(nodes: Array, from: Array, to: Array, rng: RandomNumberGenerator) -> void:
	var i := 0
	var j := 0
	nodes[from[0]].next.append(to[0])
	while i < from.size() - 1 or j < to.size() - 1:
		var step := rng.randi() % 3  # 0: 下面往右, 1: 上面往右, 2: 一起
		if i == from.size() - 1:
			step = 1
		elif j == to.size() - 1:
			step = 0
		if step != 1:
			i += 1
		if step != 0:
			j += 1
		nodes[from[i]].next.append(to[j])


# 從 at 這個節點可以去的節點編號 (頭目之後沒有了)
static func choices(route: Array, at: int) -> Array:
	return route[at].next if at >= 0 and at < route.size() else []


static func is_boss(route: Array, at: int) -> bool:
	return at == route.size() - 1
