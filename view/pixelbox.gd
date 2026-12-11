extends StyleBox
# 像素風的框: 選單的按鈕、面板 (StyleBox) 和戰鬥介面直接畫的面板 (paint) 都用這一個畫法, 看起來才一致。
# 一格 = P 個畫面單位, 和素材圖放大 2 倍後的一格一樣大:
#   最外一圈黑邊 (四個角缺一格, 是方角不是圓角) → 一圈邊框色 → 底色;
#   底色的上緣亮一格、下緣暗一格, 看起來有厚度; 按鈕下面多一條影子, 按下去時影子不見、亮暗對調, 像被壓下去。

const P := 2.0  # 一格幾個畫面單位
const OUT := Color(0.03, 0.02, 0.05)  # 最外圈的黑邊

var bg_color := Color.BLACK:
	set(v):
		bg_color = v
		emit_changed()
var border_color := Color.WHITE:
	set(v):
		border_color = v
		emit_changed()
var shadow := false  # 下面多一條影子 (按鈕)
var sunk := false  # 按下去的樣子
var ring := false  # 只畫一圈亮框 (手把和鍵盤選到的按鈕), 不畫底
var outset := Vector4.ZERO  # 往外多畫多少: 左、上、右、下 (選到的亮框要框在按鈕和影子外面)


func _get_draw_rect(rect: Rect2) -> Rect2:
	return rect.grow_individual(outset.x, outset.y, outset.z, outset.w)


func _draw(to: RID, rect: Rect2) -> void:
	rect = _get_draw_rect(rect)
	if ring:
		notched(to, rect, border_color, P)
		return
	paint(to, rect, bg_color, border_color, shadow and not sunk, sunk)


# 一圈 w 寬、四個角缺一格的框
static func notched(to: RID, r: Rect2, color: Color, w: float) -> void:
	var rs := RenderingServer
	rs.canvas_item_add_rect(to, Rect2(r.position + Vector2(P, 0), Vector2(r.size.x - P * 2.0, w)), color)
	rs.canvas_item_add_rect(to, Rect2(r.position + Vector2(P, r.size.y - w), Vector2(r.size.x - P * 2.0, w)), color)
	rs.canvas_item_add_rect(to, Rect2(r.position + Vector2(0, P), Vector2(w, r.size.y - P * 2.0)), color)
	rs.canvas_item_add_rect(to, Rect2(r.position + Vector2(r.size.x - w, P), Vector2(w, r.size.y - P * 2.0)), color)
	if w > P:  # 粗框: 角落那一格往內補上, 轉角才不會破洞
		for c in [Vector2(P, P), Vector2(r.size.x - P * 2.0, P), Vector2(P, r.size.y - P * 2.0), Vector2(r.size.x - P * 2.0, r.size.y - P * 2.0)]:
			rs.canvas_item_add_rect(to, Rect2(r.position + c, Vector2(P, P)), color)


# 整個框畫在 to 上。r 會先對齊到整數單位, 邊才不會糊
static func paint(to: RID, rect: Rect2, bg: Color, edge: Color, drop := false, pressed := false) -> void:
	var rs := RenderingServer
	var r := Rect2(rect.position.round(), rect.size.round())
	if r.size.x < P * 4.0 or r.size.y < P * 4.0:
		rs.canvas_item_add_rect(to, r, bg)
		return
	var a := bg.a
	if drop:  # 影子: 黑邊往下多兩格
		rs.canvas_item_add_rect(to, Rect2(r.position + Vector2(P, r.size.y), Vector2(r.size.x - P * 2.0, P * 2.0)), Color(OUT, 0.8 * a))
	rs.canvas_item_add_rect(to, r.grow_individual(-P, 0, -P, 0), Color(OUT, a))  # 黑邊: 先鋪滿 (四個角不鋪), 再蓋邊框和底
	rs.canvas_item_add_rect(to, r.grow_individual(0, -P, 0, -P), Color(OUT, a))
	var inner := r.grow(-P)
	rs.canvas_item_add_rect(to, inner, Color(edge, edge.a * a))
	var fill := inner.grow(-P)
	rs.canvas_item_add_rect(to, fill, bg)
	var light := Color(bg.lightened(0.12), a)
	var dark := Color(bg.darkened(0.45), a)
	rs.canvas_item_add_rect(to, Rect2(fill.position, Vector2(fill.size.x, P)), dark if pressed else light)
	rs.canvas_item_add_rect(to, Rect2(fill.position + Vector2(0, fill.size.y - P), Vector2(fill.size.x, P)), light if pressed else dark)
