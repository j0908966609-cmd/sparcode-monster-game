extends RefCounted
# 遠征路線 (D-050 提議中): 一局是一張往上分岔的路線圖, 走完一個節點 (一個晝夜) 選下一個, 所有的路最後都到頭目。
# 這裡只產生路線圖和回答「從這裡可以去哪」; 每種節點差在哪裡在 data.gd 的 ROUTE_KINDS

const D := preload("res://data.gd")


# 照種子產生一張路線圖 (同一個種子每次都一樣)。maps: 這位玩家開放了的地圖
# 回傳一串節點, 編號就是在這一串裡的位置: {"layer": 第幾層, "slot": 這一層由左到右第幾個, "map": 地圖, "kind": 種類, "next": [可以去的節點編號]}
# 第一個是起點, 最後一個是頭目 (next 是空的)。岔路故意不對稱 (D-083 提議中): 每一層有幾站、每一站通到幾站 (1～3) 每局不同, 線不會交叉。
# 起點一定有得選; 只有一條路的站不會連著兩個 (到頭目那一步不算)。同一層的種類都不一樣, 也不會連走兩站同一種
static func make(seed_value: int, maps: Array) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var open := maps.filter(func(m: String) -> bool: return D.MAPS.has(m))
	if open.is_empty():
		open = [D.MAP]
	var home: String = D.MAP if open.has(D.MAP) else open[0]
	var web := []
	var kinds := []
	while kinds.is_empty():  # 有的岔路排不出不重複的種類: 整張重排
		web = tangle(rng)
		kinds = [] if web.is_empty() else name_all(web, rng)
	var nodes := []
	for layer in D.ROUTE_LAYERS:
		var paths: Array = web[layer]
		var up := nodes.size() + paths.size()  # 上一層最左邊那個的編號
		for slot in paths.size():
			nodes.append({"layer": layer, "slot": slot,
				"map": home if layer == 0 else open[rng.randi() % open.size()],
				"kind": kinds[layer][slot],
				"next": paths[slot].map(func(t: int) -> int: return up + t)})
	nodes.append({"layer": D.ROUTE_LAYERS, "slot": 0, "map": home, "kind": D.ROUTE_BOSS, "next": []})
	return nodes


# 每一層由左到右是哪幾種; 試幾次都排不出來就回傳空的
static func name_all(web: Array, rng: RandomNumberGenerator) -> Array:
	var out := [[D.ROUTE_START]]
	for layer in range(1, D.ROUTE_LAYERS):
		var tries := 0
		while out.size() == layer:
			var kinds := D.ROUTE_KINDS.keys().filter(func(k: String) -> bool: return k != D.ROUTE_START)
			for i in kinds.size():  # 用自己的亂數洗牌: 同一個種子每次都一樣
				kinds.append(kinds.pop_at(rng.randi() % (kinds.size() - i)))
			if not clash(web[layer - 1], out[-1], kinds):
				out.append(kinds.slice(0, web[layer].size()))
			tries += 1
			if tries > 40:
				return []
	return out


# 每一層每一站通到上一層的第幾站 (由左到右)。排出來的不合用就回傳空的, 再排一次
static func tangle(rng: RandomNumberGenerator) -> Array:
	var sizes := [1]
	for layer in range(1, D.ROUTE_LAYERS):
		sizes.append(2 + rng.randi() % (3 if layer == 2 else 2))
	sizes.append(1)
	var web := []
	for layer in D.ROUTE_LAYERS:
		var paths := []
		var at := 0  # 上一層接到第幾站了
		for slot: int in sizes[layer]:
			if slot > 0 and at < sizes[layer + 1] - 1 and rng.randi() % 2 == 0:
				at += 1  # 不和左邊那站共用
			var last: bool = slot == sizes[layer] - 1
			var to := sizes[layer + 1] - 1 if last else mini(at + rng.randi() % 3, sizes[layer + 1] - 1) as int
			paths.append(range(at, to + 1))
			at = to
		web.append(paths)
	var single := 0
	var mirrored := true
	for layer in D.ROUTE_LAYERS - 1:
		var paths: Array = web[layer]
		for slot in paths.size():
			var ways: int = paths[slot].size()
			if ways > 3 or (layer == 0 and ways < 2):
				return []
			if ways == 1:
				single += 1
				if layer + 1 < D.ROUTE_LAYERS - 1 and web[layer + 1][paths[slot][0]].size() == 1:
					return []
			mirrored = mirrored and ways == paths[paths.size() - 1 - slot].size()
	return [] if single == 0 or mirrored else web


# 有沒有哪一站和它通到的站是同一種
static func clash(paths: Array, below: Array, kinds: Array) -> bool:
	for i in paths.size():
		for t: int in paths[i]:
			if below[i] == kinds[t]:
				return true
	return false


# 從 at 這個節點可以去的節點編號 (頭目之後沒有了)
static func choices(route: Array, at: int) -> Array:
	return route[at].next if at >= 0 and at < route.size() else []


static func is_boss(route: Array, at: int) -> bool:
	return at == route.size() - 1
