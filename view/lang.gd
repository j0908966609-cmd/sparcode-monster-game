extends Translation
# 英文版: 遊戲裡的中文照舊寫在各檔案, 畫到畫面上時才換成英文 (view/en.gd 的對照表)。
# 選單的按鈕、標籤會自己翻; 畫在畫面上的字 (UI.label 等) 經過 TranslationServer.translate。
# 對照表裡有 %d、%s 的句子當成樣板: 組好的句子 (例如「第 3 晚」) 會比對樣板再填回數字和名字。

const EN := preload("res://view/en.gd")
const Weapons := preload("res://logic/weapons.gd")
const SPEC := "%[-+ 0#]*[0-9]*(?:\\.[0-9]+)?[dsf]"

static var one: Translation
static var on := false
static var templates: Array = []  # [中文樣板切成的字段, 每個空格的種類 (d f s), 英文]
static var cache := {}
static var words := {}  # 對照表, 加上去掉頭尾空白的版本 (程式裡接起來的片段常帶空白)


# 切換語言: "en" 英文, 其他都是中文
static func use(english: bool) -> void:
	if one == null:
		one = load("res://view/lang.gd").new()
		one.locale = "en"
		build()
	elif english == on:  # 拖音量也會走到這裡: 沒換語言就不要重排整個介面
		return
	on = english
	TranslationServer.remove_translation(one)
	if english:
		TranslationServer.add_translation(one)
	TranslationServer.set_locale("en" if english else "zh_TW")


static func build() -> void:
	for k: String in EN.WORDS:
		words[k] = EN.WORDS[k]
	var fuse := EN.FUSE.keys()  # 合體武器的名字: 105 種組合, 用兩把各一個字拼出來
	for i in fuse.size():
		for j in range(i + 1, fuse.size()):
			words[Weapons.fuse_name(Weapons.fuse_key(fuse[i], fuse[j]))] = "%s %s" % [EN.FUSE[fuse[i]][0], EN.FUSE[fuse[j]][1]]
	for k: String in EN.WORDS:
		var bare := k.strip_edges().lstrip("　").rstrip("　").strip_edges().trim_suffix("：")
		var en := String(EN.WORDS[k]).strip_edges().trim_suffix(":")
		if bare.begins_with("（") and bare.ends_with("）"):
			bare = bare.substr(1, bare.length() - 2)
			en = en.trim_prefix("(").trim_suffix(")")
		if bare != "" and not words.has(bare):
			words[bare] = en
	var spec := RegEx.create_from_string(SPEC)
	var keys: Array = words.keys().filter(func(k: String) -> bool: return spec.search(k.replace("%%", "")) != null)
	keys.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())  # 長的先比, 比較準
	for k: String in keys:
		var raw := k.replace("%%", "\u0001")
		var kinds := spec.search_all(raw).map(func(m: RegExMatch) -> String: return m.get_string().right(1))
		var parts := Array(spec.sub(raw, "\u0002", true).split("\u0002")).map(func(p: String) -> String: return p.replace("\u0001", "%"))
		templates.append([parts, kinds, words[k], "\n" in k, "　" in k.strip_edges()])


func _get_message(src: StringName, _context: StringName) -> StringName:
	var s := String(src)
	if not cache.has(s):
		if cache.size() > 5000:  # 數字一直變的字 (倒數、血量) 會一直塞進來
			cache.clear()
		cache[s] = english(s)
	return cache[s]


static func has_cjk(s: String) -> bool:
	for ch in s:
		if ch.unicode_at(0) >= 0x3000:
			return true
	return false


static func english(s: String, depth := 0) -> String:
	if not has_cjk(s):
		return s
	if words.has(s):
		return words[s]
	var lines := "\n" in s
	var gaps := "　" in s.strip_edges()
	for t: Array in templates if depth < 4 else []:  # 樣板裡再套樣板最多 4 層
		if (lines and not t[3]) or (gaps and not t[4]):
			continue  # 好幾行、好幾段接起來的: 先拆開, 不要整串塞進一個樣板
		if s.begins_with(t[0][0]) and s.ends_with(t[0][-1]):
			var found := []
			split(s, t[0], t[1], 0, t[0][0].length(), [], found)
			var first := []
			for raw: Array in found:  # 「%s%s」這種黏在一起的: 挑每段都翻得出來的切法
				var values := raw.map(func(v: String) -> String: return english(v, depth + 1))
				if not values.any(has_cjk):
					return fill(t[2], values)
				if first.is_empty():
					first = values
			if not found.is_empty():
				return fill(t[2], first)
	for cut: Array in [["\n", "\n"], ["　", "  "], ["：", ": "], ["・", " · "], ["、", ", "]]:
		var at := s.find(cut[0])
		if at > 0 or (at == 0 and cut[0] != "：" and s.length() > 1):  # 一段一段各自翻
			var head := s.substr(0, at)
			if cut[0] == "：":  # 「名字：說明」只切第一個冒號
				return english(head, depth) + cut[1] + english(s.substr(at + 1), depth)
			return cut[1].join(Array(s.split(cut[0])).map(func(part: String) -> String: return english(part, depth)))
	return pieces(s)


# 把 s 照樣板切開: 第 i 個空格從 at 開始, 每種切法翻好放進 found (最多 8 種)
static func split(s: String, parts: Array, kinds: Array, i: int, at: int, got: Array, found: Array) -> void:
	if found.size() >= 8:
		return
	var after: String = parts[i + 1]
	var last := i == kinds.size() - 1
	var ends := range(at + 1, s.length() - after.length() + 1)
	if kinds[i] == "s":
		ends.append(at)  # %s 可以是空的 (例如沒接手把時的「／A」), 最後才試
	for end: int in ends:
		if last and end != s.length() - after.length():
			continue
		if not s.substr(end).begins_with(after):
			continue
		var v := s.substr(at, end - at)
		if (kinds[i] == "d" and not v.is_valid_int()) or (kinds[i] == "f" and not v.is_valid_float()):
			continue
		var next := got + [v]
		if last:
			found.append(next)
		else:
			split(s, parts, kinds, i + 1, end + after.length(), next, found)


# 樣板的英文: {1} {2} 指定第幾個, 不然照順序填進 %d %s
static func fill(en: String, values: Array) -> String:
	if "{1}" in en:
		for i in values.size():
			en = en.replace("{%d}" % (i + 1), values[i])
		return en.replace("%%", "%")
	var spec := RegEx.create_from_string(SPEC)
	var out := ""
	var at := 0
	var i := 0
	for m in spec.search_all(en.replace("%%", "\u0001")):
		out += en.substr(at, m.get_start() - at) + (str(values[i]) if i < values.size() else "")
		at = m.get_end()
		i += 1
	return (out + en.substr(at)).replace("\u0001", "%").replace("%%", "%")


const PUNCT := {"，": ", ", "：": ": ", "、": ", ", "！": "!", "（": " (", "）": ")", "　": "  ", "〈": "<", "〉": ">", "・": " · ", "；": "; ", "？": "?", "～": "-", "／": "/", "「": "\"", "」": "\"", "…": "...", "。": ".", "＋": "+", "－": "-"}


# 對照表沒有整句: 一段一段換 (標點換成英文的, 中文詞查表, 查不到留中文)
static func pieces(s: String) -> String:
	var out := ""
	var word := ""
	for ch in s + " ":
		if ch.unicode_at(0) >= 0x3000 and not PUNCT.has(ch):
			word += ch
			continue
		if word != "":
			out += segment(word)
			word = ""
		out += PUNCT.get(ch, ch)
	return out.substr(0, out.length() - 1)


# 一串中文查不到整句: 從左邊起每次切最長的已知詞 (例如「進化成震地砲」= 進化成 + 震地砲)
static func segment(word: String) -> String:
	if words.has(word):
		return words[word]
	var out: Array = []
	var at := 0
	while at < word.length():
		var end := word.length()
		while end > at + 1 and not words.has(word.substr(at, end - at)):
			end -= 1
		var piece := word.substr(at, end - at)
		if not words.has(piece) and not out.is_empty() and has_cjk(out[-1]):
			out[-1] += piece  # 查不到的字黏回前一段, 不要一字一個空格
		else:
			out.append(words.get(piece, piece))
		at = end
	return " ".join(out)
