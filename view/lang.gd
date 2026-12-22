extends Translation
# 英文版: 遊戲裡的中文照舊寫在各檔案, 畫到畫面上時才換成英文 (view/en.gd 的對照表)。
# 選單的按鈕、標籤會自己翻; 畫在畫面上的字 (UI.label 等) 經過 TranslationServer.translate。
# 對照表裡有 %d、%s 的句子當成樣板: 組好的句子 (例如「第 3 晚」) 會比對樣板再填回數字和名字。

const EN := preload("res://view/en.gd")
const SPEC := "%[-+ 0#]*[0-9]*(?:\\.[0-9]+)?[dsf]"

static var one: Translation
static var templates: Array = []  # [比對用的 RegEx, 英文]
static var cache := {}
static var words := {}  # 對照表, 加上去掉頭尾空白的版本 (程式裡接起來的片段常帶空白)


# 切換語言: "en" 英文, 其他都是中文
static func use(english: bool) -> void:
	if one == null:
		one = load("res://view/lang.gd").new()
		one.locale = "en"
		build()
	TranslationServer.remove_translation(one)
	if english:
		TranslationServer.add_translation(one)
	TranslationServer.set_locale("en" if english else "zh_TW")


static func build() -> void:
	for k: String in EN.WORDS:
		words[k] = EN.WORDS[k]
	for k: String in EN.WORDS:
		var bare := k.strip_edges().trim_prefix("　").trim_suffix("　").strip_edges()
		if bare != "" and not words.has(bare):
			words[bare] = String(EN.WORDS[k]).strip_edges()
	var spec := RegEx.create_from_string(SPEC)
	var keys: Array = EN.WORDS.keys().filter(func(k: String) -> bool: return spec.search(k.replace("%%", "")) != null)
	keys.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())  # 長的先比, 比較準
	for k: String in keys:
		var parts := spec.sub(k.replace("%%", "\u0001"), "\u0002", true).split("\u0002")
		var pattern := "(?s)^"
		for i in parts.size():
			pattern += ("(.+?)" if i > 0 else "") + quote(parts[i].replace("\u0001", "%"))
		templates.append([RegEx.create_from_string(pattern + "$"), EN.WORDS[k]])


static func quote(s: String) -> String:
	var out := ""
	for ch in s:
		out += ("\\" + ch) if ch in "\\.^$|?*+()[]{}" else ch
	return out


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


static func english(s: String) -> String:
	if not has_cjk(s):
		return s
	if words.has(s):
		return words[s]
	for t: Array in templates:
		var m: RegExMatch = t[0].search(s)
		if m:
			return fill(t[1], Array(m.strings.slice(1)).map(english))
	if "\n" in s:
		return "\n".join(Array(s.split("\n")).map(english))
	if "　" in s.strip_edges():  # 兩句用全形空白接起來的: 各翻各的
		return "  ".join(Array(s.split("　")).map(english))
	return pieces(s)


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


const PUNCT := {"，": ", ", "：": ": ", "、": ", ", "！": "!", "（": " (", "）": ")", "　": "  ", "〈": "<", "〉": ">", "・": " · ", "；": "; ", "？": "?", "～": "-", "／": "/", "「": "\"", "」": "\"", "…": "..."}


# 對照表沒有整句: 一段一段換 (標點換成英文的, 中文詞查表, 查不到留中文)
static func pieces(s: String) -> String:
	var out := ""
	var word := ""
	for ch in s + " ":
		if ch.unicode_at(0) >= 0x3000 and not PUNCT.has(ch):
			word += ch
			continue
		if word != "":
			out += words.get(word, word)
			word = ""
		out += PUNCT.get(ch, ch)
	return out.substr(0, out.length() - 1)
