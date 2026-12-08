class_name PersonPainter
extends RefCounted
## Zeichnet eine Cartoon-Figur (Spieler, Mitarbeiter, Gäste) – Füße auf (0,0).

enum Hat { NONE, CAP, HARDHAT, HAIR, BUN }
enum Face { NORMAL, HAPPY, PUKE, DIZZY, DISGUST, STRAIN }

const SKIN_TONES: Array[Color] = [Color("ffd6b0"), Color("f1b98c"), Color("d39a6a"), Color("a8714a"), Color("7a4f33")]


static func draw(ci: CanvasItem, o: Dictionary) -> void:
	var facing: float = o.get("facing", 1.0)
	var walk: float = o.get("walk", 0.0)
	var walking: bool = o.get("walking", false)
	var scrub: float = o.get("scrub", -1.0)
	var lean: float = o.get("lean", 0.0)
	var squash: float = o.get("squash", 1.0)
	var size: float = o.get("size", 1.0)
	var shirt: Color = o.get("shirt", Color("ff7a45"))
	var pants: Color = o.get("pants", Color("3b4a6b"))
	var skin: Color = o.get("skin", SKIN_TONES[0])
	var green: float = o.get("green", 0.0)
	skin = skin.lerp(Color("a6d85a"), clampf(green, 0.0, 1.0) * 0.75)
	var base: Transform2D = o.get("xform", Transform2D.IDENTITY)
	ci.draw_set_transform_matrix(base)
	Paint.shadow(ci, Vector2.ZERO, 26.0 * size, 9.0 * size)
	var bob := absf(sin(walk)) * 4.0 if walking else 0.0
	ci.draw_set_transform_matrix(base * Transform2D(lean, Vector2(size / squash, size * squash), 0.0, Vector2(0, -bob)))
	# Beine
	var lift := sin(walk) * 6.0 if walking else 0.0
	Paint.rrect(ci, Rect2(-15, -28 - maxf(lift, 0.0), 12, 28), 5, pants, 3.5)
	Paint.rrect(ci, Rect2(3, -28 - maxf(-lift, 0.0), 12, 28), 5, pants, 3.5)
	var boots: bool = o.get("boots", false)
	if boots:
		Paint.rrect(ci, Rect2(-17, -12 - maxf(lift, 0.0), 16, 12), 4, Color("ffd23c"), 3.5)
		Paint.rrect(ci, Rect2(1, -12 - maxf(-lift, 0.0), 16, 12), 4, Color("ffd23c"), 3.5)
	# Körper
	Paint.rrect(ci, Rect2(-22, -66, 44, 44), 17, shirt)
	ci.draw_rect(Rect2(-14, -60, 6, 30), shirt.lightened(0.2))
	# Hinterer Arm
	var back_hand := Vector2(-facing * 26, -36 + sin(walk + PI) * (5.0 if walking else 0.0))
	Paint.line(ci, Vector2(-facing * 14, -56), back_hand, shirt, 9.0, 3.0)
	Paint.circle(ci, back_hand, 6.5, skin, 3.0)
	# Kopf
	var head := Vector2(facing * 2.0, -90)
	Paint.circle(ci, head, 24, skin)
	_draw_face(ci, head, facing, o.get("face", Face.NORMAL), o.get("mask", 0), o.get("cig", false))
	_draw_hat(ci, head, facing, o.get("hat", Hat.NONE), o.get("hat_color", Color("e74c3c")))
	# Vorderer Arm + Werkzeug
	var hand := Vector2(facing * 26, -38 + sin(walk) * (5.0 if walking else 0.0))
	if scrub >= 0.0:
		hand = Vector2(facing * (30 + sin(scrub * 18.0) * 10.0), -52 + cos(scrub * 18.0) * 8.0)
	var tool: int = o.get("tool", -1)
	if tool >= 0:
		_draw_tool(ci, hand, facing, tool, scrub >= 0.0)
	Paint.line(ci, Vector2(facing * 14, -56), hand, shirt, 9.0, 3.0)
	Paint.circle(ci, hand, 6.5, skin, 3.0)
	ci.draw_set_transform_matrix(base)


static func _draw_face(ci: CanvasItem, head: Vector2, facing: float, face: int, mask: int, cig: bool) -> void:
	var eye_y := head.y - 4.0
	var ex := head.x + facing * 4.0
	match face:
		Face.DIZZY:
			for side: float in [-1.0, 1.0]:
				var c := Vector2(ex + side * 9.0, eye_y)
				ci.draw_line(c + Vector2(-4, -4), c + Vector2(4, 4), Paint.INK, 3.0, true)
				ci.draw_line(c + Vector2(-4, 4), c + Vector2(4, -4), Paint.INK, 3.0, true)
		Face.PUKE, Face.STRAIN:
			for side: float in [-1.0, 1.0]:
				var c := Vector2(ex + side * 9.0, eye_y)
				ci.draw_polyline(PackedVector2Array([c + Vector2(-5 * side, -4), c + Vector2(4 * side, 0), c + Vector2(-5 * side, 4)]), Paint.INK, 3.0, true)
		Face.HAPPY:
			for side: float in [-1.0, 1.0]:
				ci.draw_arc(Vector2(ex + side * 9.0, eye_y + 2), 5.0, PI, TAU, 8, Paint.INK, 3.0, true)
		_:
			for side: float in [-1.0, 1.0]:
				var c := Vector2(ex + side * 9.0, eye_y)
				ci.draw_circle(c, 6.0, Color.WHITE, true, -1.0, true)
				ci.draw_circle(c, 6.0, Paint.INK, false, 2.0, true)
				ci.draw_circle(c + Vector2(facing * 2.0, 0.5), 3.0, Paint.INK, true, -1.0, true)
				if face == Face.DISGUST:
					ci.draw_rect(Rect2(c.x - 7, c.y - 7, 14, 6), Color("a6d85a"))
	var mouth := Vector2(ex, head.y + 11)
	if mask > 0:
		_draw_mask(ci, head, facing, mask)
	else:
		match face:
			Face.PUKE:
				Paint.ellipse(ci, mouth + Vector2(facing * 3, 0), 7, 6, Color("5a2030"), 2.5)
			Face.DISGUST:
				ci.draw_line(mouth + Vector2(-7, 0), mouth + Vector2(7, -2), Paint.INK, 3.0, true)
				Paint.ellipse(ci, mouth + Vector2(3, 5), 4, 5, Color("ff7a8a"), 2.0)
			Face.HAPPY:
				ci.draw_arc(mouth + Vector2(0, -4), 7.0, 0.2, PI - 0.2, 10, Paint.INK, 3.0, true)
			Face.STRAIN:
				ci.draw_line(mouth + Vector2(-6, 0), mouth + Vector2(6, 0), Paint.INK, 3.5, true)
			_:
				ci.draw_arc(mouth + Vector2(0, -5), 6.0, 0.4, PI - 0.4, 8, Paint.INK, 3.0, true)
	if cig:
		var a := mouth + Vector2(facing * 8, 2)
		var b := a + Vector2(facing * 16, 3)
		ci.draw_line(a, b, Paint.INK, 7.0, true)
		ci.draw_line(a, b, Color.WHITE, 4.0, true)
		ci.draw_circle(b, 3.0, Color("ff7a30"), true, -1.0, true)


static func _draw_mask(ci: CanvasItem, head: Vector2, facing: float, tier: int) -> void:
	match tier:
		1:
			var r := Rect2(head.x - 15 + facing * 3, head.y + 2, 30, 17)
			ci.draw_line(Vector2(r.position.x, r.position.y + 4), Vector2(head.x - 22, head.y - 4), Color.WHITE, 2.5, true)
			ci.draw_line(Vector2(r.end.x, r.position.y + 4), Vector2(head.x + 22, head.y - 4), Color.WHITE, 2.5, true)
			Paint.rrect(ci, r, 6, Color("bfe6ff"), 3.0)
			for k in 2:
				ci.draw_line(r.position + Vector2(5, 6 + k * 5), r.position + Vector2(r.size.x - 5, 6 + k * 5), Color("8cc7ee"), 2.0)
		2:
			Paint.rrect(ci, Rect2(head.x - 17 + facing * 3, head.y, 34, 20), 9, Color("f2f2f2"), 3.0)
			Paint.circle(ci, Vector2(head.x - 8 + facing * 3, head.y + 13), 6, Color("ff9f43"), 3.0)
			Paint.circle(ci, Vector2(head.x + 8 + facing * 3, head.y + 13), 6, Color("ff9f43"), 3.0)
		3:
			Paint.circle(ci, head, 25, Color("556b3a"))
			Paint.circle(ci, head + Vector2(facing * 4 - 9, -4), 7, Color("bfe6ff"), 3.0)
			Paint.circle(ci, head + Vector2(facing * 4 + 9, -4), 7, Color("bfe6ff"), 3.0)
			Paint.circle(ci, head + Vector2(facing * 5, 14), 8, Color("3a4a2a"), 3.0)
		_:
			Paint.circle(ci, head, 31, Color(0.85, 0.95, 1.0, 0.45), 4.0)
			ci.draw_arc(head + Vector2(-8, -8), 18, PI, PI * 1.5, 8, Color(1, 1, 1, 0.8), 4.0, true)


static func _draw_hat(ci: CanvasItem, head: Vector2, facing: float, hat: int, col: Color) -> void:
	match hat:
		Hat.CAP:
			var top := PackedVector2Array()
			for i in 13:
				var a := PI + PI * float(i) / 12.0
				top.append(head + Vector2(cos(a) * 25.0, sin(a) * 22.0 - 6.0))
			Paint.shape(ci, top, col)
			Paint.rrect(ci, Rect2(head.x - facing * 36 - 10, head.y - 12, 20, 9), 4, col.darkened(0.15), 3.0)
			ci.draw_circle(head + Vector2(0, -28), 4, col.lightened(0.3), true, -1.0, true)
		Hat.HARDHAT:
			var dome := PackedVector2Array()
			for i in 13:
				var a := PI + PI * float(i) / 12.0
				dome.append(head + Vector2(cos(a) * 27.0, sin(a) * 24.0 - 5.0))
			Paint.shape(ci, dome, col)
			Paint.rrect(ci, Rect2(head.x - 33, head.y - 10, 66, 9), 4, col.darkened(0.1), 3.0)
		Hat.HAIR:
			var hair := PackedVector2Array()
			for i in 15:
				var a := PI * 0.95 + PI * 1.1 * float(i) / 14.0
				hair.append(head + Vector2(cos(a) * 26.0, sin(a) * 24.0 - 3.0))
			Paint.shape(ci, hair, col)
		Hat.BUN:
			Paint.circle(ci, head + Vector2(-facing * 6, -26), 11, col)
			var hair2 := PackedVector2Array()
			for i in 15:
				var a := PI * 0.95 + PI * 1.1 * float(i) / 14.0
				hair2.append(head + Vector2(cos(a) * 26.0, sin(a) * 24.0 - 3.0))
			Paint.shape(ci, hair2, col)


static func _draw_tool(ci: CanvasItem, hand: Vector2, facing: float, tier: int, active: bool) -> void:
	var tilt := 0.6 if active else 0.25
	match tier:
		0:
			var tip := hand + Vector2(facing * 22, -14 * tilt)
			Paint.line(ci, hand, tip, Color("c68642"), 5.0, 3.0)
			Paint.rrect(ci, Rect2(tip.x - 12, tip.y - 6, 24, 12), 4, Color("ffd23c"), 3.0)
			for k in 4:
				ci.draw_line(Vector2(tip.x - 9 + k * 6, tip.y + 6), Vector2(tip.x - 9 + k * 6, tip.y + 11), Paint.INK, 2.5)
		_:
			var head_pos := hand + Vector2(facing * 34, 26 if not active else -10)
			Paint.line(ci, hand + Vector2(-facing * 26, -30), head_pos, Color("8e9aaf"), 6.0, 3.0)
			Paint.rrect(ci, Rect2(head_pos.x - 18, head_pos.y - 8, 36, 16), 6, Color("4aa8ff"), 3.0)
