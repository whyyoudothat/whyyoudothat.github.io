class_name ItemIcon
extends Control
## Gezeichnete Icons für Shop, HUD und Aktionen (Platzhalter für echte Icons).

var icon: String = ""
var dim: bool = false
## Optionale Cooldown-"Torte" über dem Icon (0..1).
var pie: float = 0.0
var pie_color: Color = Color(0, 0, 0, 0.4)


func _init(p_icon: String = "", p_size: float = 72.0) -> void:
	icon = p_icon
	custom_minimum_size = Vector2(p_size, p_size)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_icon(p_icon: String) -> void:
	icon = p_icon
	queue_redraw()


## Name des echten Icons: "tool:scrubber" → icon_scrubber, "soap" → icon_soap.
static func art_id(p_icon: String) -> String:
	return "icon_" + (p_icon.get_slice(":", 1) if p_icon.contains(":") else p_icon)


func _draw() -> void:
	var tex := Art.tex(art_id(icon), size.y * 2.0) if icon != "" else null
	if tex != null:
		_draw_real(tex)
		return
	var s := size.x / 72.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(s, s))
	Paint.circle(self, Vector2(36, 36), 33, Color("3a4249") if not dim else Color("2a2f34"), 2.0, Color(1, 1, 1, 0.15))
	var c := Vector2(36, 38)
	match icon.get_slice(":", 0):
		"soap":
			Paint.rrect(self, Rect2(16, 30, 40, 22), 9, Color("ff8fab"))
			for p: Vector3 in [Vector3(24, 22, 7), Vector3(38, 18, 5), Vector3(48, 25, 6)]:
				Paint.circle(self, Vector2(p.x, p.y), p.z, Color("bfe6ff"), 2.5)
		"sneakers":
			Paint.shape(self, PackedVector2Array([Vector2(14, 48), Vector2(18, 28), Vector2(32, 28), Vector2(38, 38), Vector2(58, 42), Vector2(58, 50), Vector2(14, 50)]), Color("4aa8ff"))
			draw_rect(Rect2(14, 47, 44, 5), Color.WHITE)
		"boots":
			Paint.shape(self, PackedVector2Array([Vector2(22, 14), Vector2(40, 14), Vector2(40, 40), Vector2(56, 44), Vector2(56, 56), Vector2(22, 56)]), Color("ffd23c"))
		"cigs":
			Paint.rrect(self, Rect2(20, 20, 32, 36), 4, Color("e74c3c"))
			Paint.rrect(self, Rect2(20, 20, 32, 10), 3, Color.WHITE, 3.0)
			for i in 3:
				Paint.rrect(self, Rect2(25 + i * 8, 10, 6, 14), 2, Color("ffb142"), 2.5)
		"cig":
			Paint.line(self, Vector2(16, 44), Vector2(50, 30), Color.WHITE, 8.0, 3.0)
			Paint.circle(self, Vector2(52, 29), 5, Color("ff7a30"), 2.5)
			for i in 3:
				draw_arc(Vector2(52 + i * 3, 18 - i * 6), 5, 0, PI, 8, Color(0.5, 0.5, 0.55), 3.0, true)
		"jar":
			Paint.rrect(self, Rect2(20, 22, 32, 34), 9, Color(0.75, 0.9, 1.0, 0.9))
			Paint.rrect(self, Rect2(22, 16, 28, 8), 3, Color("c68642"), 3.0)
			for p: Vector2 in [Vector2(30, 46), Vector2(42, 44), Vector2(36, 36)]:
				Paint.circle(self, p, 6, Color("ffc93c"), 2.5)
		"beer":
			Paint.rrect(self, Rect2(18, 22, 30, 34), 5, Color("ffc93c"))
			Paint.circle(self, Vector2(33, 22), 13, Color.WHITE, 3.0)
			draw_arc(Vector2(50, 39), 8, -PI / 2, PI / 2, 10, Paint.INK, 4.0, true)
		"tree":
			Paint.shape(self, PackedVector2Array([Vector2(36, 12), Vector2(54, 40), Vector2(44, 40), Vector2(56, 56), Vector2(16, 56), Vector2(28, 40), Vector2(18, 40)]), Color("5ccf6b"))
			draw_line(Vector2(36, 6), Vector2(36, 14), Paint.INK, 3.0)
		"worker":
			Paint.circle(self, c + Vector2(0, 4), 18, Color("f1b98c"))
			var dome := PackedVector2Array()
			for i in 11:
				var a := PI + PI * float(i) / 10.0
				dome.append(c + Vector2(cos(a) * 20.0, sin(a) * 18.0 - 2.0))
			Paint.shape(self, dome, Color("ffd23c"))
			draw_circle(c + Vector2(-6, 6), 3, Paint.INK)
			draw_circle(c + Vector2(6, 6), 3, Paint.INK)
		"dixi":
			Paint.rrect(self, Rect2(22, 18, 28, 40), 4, Color("2f6fc4"))
			Paint.rrect(self, Rect2(19, 12, 34, 9), 5, Color("eef0ea"))
			Paint.rrect(self, Rect2(27, 26, 18, 28), 2, Color("3f82d8"))
			draw_rect(Rect2(40, 38, 3, 6), Color("2ecc71"))
		"map":
			Paint.shape(self, PackedVector2Array([Vector2(12, 18), Vector2(28, 12), Vector2(44, 18), Vector2(60, 12), Vector2(60, 54), Vector2(44, 60), Vector2(28, 54), Vector2(12, 60)]), Color("e9d8a6"))
			draw_line(Vector2(28, 12), Vector2(28, 54), Color(0, 0, 0, 0.25), 2.0)
			draw_line(Vector2(44, 18), Vector2(44, 60), Color(0, 0, 0, 0.25), 2.0)
			Paint.circle(self, Vector2(38, 34), 7, Color("e74c3c"), 2.5)
		"van":
			Paint.rrect(self, Rect2(10, 24, 52, 24), 6, Color("f2f2ee"))
			Paint.rrect(self, Rect2(44, 26, 14, 10), 2, Color("9ad0ff"))
			Paint.circle(self, Vector2(22, 50), 7, Paint.INK)
			Paint.circle(self, Vector2(50, 50), 7, Paint.INK)
			Paint.circle(self, Vector2(26, 35), 6, Color("7b4a1e"))
		"tool":
			_draw_tool(icon.get_slice(":", 1))
		"mask":
			_draw_mask(icon.get_slice(":", 1))
		"pee":
			Paint.shape(self, PackedVector2Array([Vector2(36, 12), Vector2(52, 38), Vector2(46, 54), Vector2(26, 54), Vector2(20, 38)]), Color("ffe25a"))
			draw_circle(Vector2(30, 40), 4, Color(1, 1, 1, 0.7))
		"poop":
			Paint.ellipse(self, Vector2(36, 52), 20, 8, Color("8d5a3b"))
			Paint.ellipse(self, Vector2(36, 40), 15, 7, Color("9c6644"))
			Paint.ellipse(self, Vector2(36, 29), 9, 6, Color("a9744f"))
			draw_circle(Vector2(31, 41), 2.5, Color.WHITE)
			draw_circle(Vector2(41, 41), 2.5, Color.WHITE)
		"stench":
			Paint.circle(self, c, 20, Color("a6d85a"))
			draw_line(c + Vector2(-10, -6), c + Vector2(-3, -3), Paint.INK, 3.0)
			draw_line(c + Vector2(10, -6), c + Vector2(3, -3), Paint.INK, 3.0)
			Paint.ellipse(self, c + Vector2(0, 9), 6, 4, Color("5a2030"), 2.5)
		"coin":
			Paint.circle(self, c - Vector2(0, 2), 24, Color("ffc93c"))
			Paint.circle(self, c - Vector2(0, 2), 15, Color("ffd96b"), 2.5)
		"lock":
			Paint.rrect(self, Rect2(20, 32, 32, 24), 5, Color("b9b2a6"))
			draw_arc(Vector2(36, 32), 11, PI, TAU, 10, Paint.INK, 5.0, true)
		"menu":
			for i in 3:
				Paint.rrect(self, Rect2(20, 23 + i * 10, 32, 6), 3, Paint.INK, 0.0)
		"trophy":
			Paint.rrect(self, Rect2(22, 14, 28, 26), 10, Color("ffc93c"))
			draw_arc(Vector2(22, 26), 8, PI / 2, PI * 1.5, 10, Paint.INK, 4.0, true)
			draw_arc(Vector2(50, 26), 8, -PI / 2, PI / 2, 10, Paint.INK, 4.0, true)
			Paint.rrect(self, Rect2(32, 40, 8, 10), 2, Color("ffc93c"), 3.0)
			Paint.rrect(self, Rect2(22, 50, 28, 8), 3, Color("c68642"), 3.0)
	if pie > 0.0:
		var pts := PackedVector2Array([Vector2(36, 36)])
		for i in 25:
			var a := -PI / 2.0 + TAU * pie * float(i) / 24.0
			pts.append(Vector2(36, 36) + Vector2(cos(a), sin(a)) * 33.0)
		draw_colored_polygon(pts, pie_color)


func _draw_real(tex: Texture2D) -> void:
	var r := Rect2(Vector2.ZERO, size)
	var ts := Vector2(tex.get_size())
	var k := minf(size.x / ts.x, size.y / ts.y) * 0.92
	var d := ts * k
	var tint := Color(0.55, 0.55, 0.55) if dim else Color.WHITE
	draw_texture_rect(tex, Rect2(r.get_center() - d / 2.0, d), false, tint)
	if pie > 0.0:
		var c := r.get_center()
		var pts := PackedVector2Array([c])
		for i in 25:
			var a := -PI / 2.0 + TAU * pie * float(i) / 24.0
			pts.append(c + Vector2(cos(a), sin(a)) * size.x * 0.46)
		draw_colored_polygon(pts, pie_color)


func _draw_tool(id: String) -> void:
	match id:
		"brush", "scrubber":
			Paint.line(self, Vector2(18, 54), Vector2(46, 22), Color("8e9aaf"), 6.0, 3.0)
			Paint.rrect(self, Rect2(38, 10, 24, 16), 6, Color("4aa8ff") if id == "scrubber" else Color("ffd23c"))
		"pressure_washer":
			Paint.rrect(self, Rect2(14, 34, 26, 22), 6, Color("ffd23c"))
			Paint.line(self, Vector2(40, 40), Vector2(60, 20), Color("8e9aaf"), 5.0, 3.0)
			for i in 3:
				draw_line(Vector2(60, 20), Vector2(66 - i * 4, 10 + i * 2), Color("7fe0ff"), 3.0)
		_:
			Paint.rrect(self, Rect2(10, 28, 52, 24), 8, Color("ffffff"))
			Paint.circle(self, Vector2(22, 54), 7, Color("555555"), 3.0)
			Paint.circle(self, Vector2(50, 54), 7, Color("555555"), 3.0)


func _draw_mask(id: String) -> void:
	Paint.circle(self, Vector2(36, 36), 22, Color("f1b98c"))
	var tier: int = {"op_mask": 1, "respirator": 2, "gas_mask": 3, "space_helmet": 4}.get(id, 1)
	match tier:
		1:
			Paint.rrect(self, Rect2(22, 38, 28, 16), 6, Color("bfe6ff"), 3.0)
		2:
			Paint.rrect(self, Rect2(20, 36, 32, 18), 8, Color("f2f2f2"), 3.0)
			Paint.circle(self, Vector2(28, 48), 5, Color("ff9f43"), 2.5)
			Paint.circle(self, Vector2(44, 48), 5, Color("ff9f43"), 2.5)
		3:
			Paint.circle(self, Vector2(36, 36), 23, Color("556b3a"))
			Paint.circle(self, Vector2(28, 32), 6, Color("bfe6ff"), 2.5)
			Paint.circle(self, Vector2(44, 32), 6, Color("bfe6ff"), 2.5)
		_:
			Paint.circle(self, Vector2(36, 36), 28, Color(0.85, 0.95, 1.0, 0.5), 3.5)
