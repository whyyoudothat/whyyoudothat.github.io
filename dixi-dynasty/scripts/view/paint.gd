class_name Paint
extends RefCounted
## Zeichen-Helfer für den einheitlichen Cartoon-Stil: flache Farben,
## dicke dunkle Konturen, weiche Schatten. Ersetzt fehlende Sprites.

const INK := Color("2b2233")
const OUTLINE := 4.0
const SHADOW := Color(0.1, 0.15, 0.05, 0.28)


static func rounded_rect_points(r: Rect2, radius: float, seg: int = 5) -> PackedVector2Array:
	var pts := PackedVector2Array()
	radius = minf(radius, minf(r.size.x, r.size.y) * 0.5)
	var corners := [
		[r.position + Vector2(r.size.x - radius, radius), -PI / 2.0],
		[r.position + Vector2(r.size.x - radius, r.size.y - radius), 0.0],
		[r.position + Vector2(radius, r.size.y - radius), PI / 2.0],
		[r.position + Vector2(radius, radius), PI],
	]
	for c: Array in corners:
		var center: Vector2 = c[0]
		var start: float = c[1]
		for i in seg + 1:
			var a := start + (PI / 2.0) * float(i) / seg
			pts.append(center + Vector2(cos(a), sin(a)) * radius)
	return pts


static func ellipse_points(center: Vector2, rx: float, ry: float, seg: int = 28) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in seg:
		var a := TAU * float(i) / seg
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


## Gefülltes Polygon mit Kontur.
static func shape(ci: CanvasItem, pts: PackedVector2Array, fill: Color, outline: float = OUTLINE, line_col: Color = INK) -> void:
	ci.draw_colored_polygon(pts, fill)
	if outline > 0.0:
		var closed := pts.duplicate()
		closed.append(pts[0])
		ci.draw_polyline(closed, line_col, outline, true)


static func rrect(ci: CanvasItem, r: Rect2, radius: float, fill: Color, outline: float = OUTLINE, line_col: Color = INK) -> void:
	shape(ci, rounded_rect_points(r, radius), fill, outline, line_col)


static func circle(ci: CanvasItem, c: Vector2, radius: float, fill: Color, outline: float = OUTLINE, line_col: Color = INK) -> void:
	if outline > 0.0:
		ci.draw_circle(c, radius + outline * 0.5, line_col, true, -1.0, true)
	ci.draw_circle(c, radius - outline * 0.5, fill, true, -1.0, true)


static func ellipse(ci: CanvasItem, c: Vector2, rx: float, ry: float, fill: Color, outline: float = OUTLINE, line_col: Color = INK) -> void:
	shape(ci, ellipse_points(c, rx, ry), fill, outline, line_col)


static func shadow(ci: CanvasItem, c: Vector2, rx: float, ry: float) -> void:
	ci.draw_colored_polygon(ellipse_points(c, rx, ry, 20), SHADOW)


static func line(ci: CanvasItem, a: Vector2, b: Vector2, color: Color, width: float, outline: float = OUTLINE) -> void:
	if outline > 0.0:
		ci.draw_line(a, b, INK, width + outline * 2.0, true)
		ci.draw_circle(a, (width + outline * 2.0) * 0.5, INK, true, -1.0, true)
		ci.draw_circle(b, (width + outline * 2.0) * 0.5, INK, true, -1.0, true)
	ci.draw_line(a, b, color, width, true)
	ci.draw_circle(a, width * 0.5, color, true, -1.0, true)
	ci.draw_circle(b, width * 0.5, color, true, -1.0, true)


## Fortschrittsbalken (Welt-Overlays).
static func bar(ci: CanvasItem, center: Vector2, width: float, height: float, ratio: float, fill: Color) -> void:
	var r := Rect2(center - Vector2(width, height) * 0.5, Vector2(width, height))
	rrect(ci, r, height * 0.5, Color("3d3346"), 3.0)
	if ratio > 0.01:
		var inner := Rect2(r.position + Vector2(3, 3), Vector2(maxf(height - 6.0, (width - 6.0) * clampf(ratio, 0.0, 1.0)), height - 6.0))
		rrect(ci, inner, (height - 6.0) * 0.5, fill, 0.0)
		ci.draw_rect(Rect2(inner.position + Vector2(4, 2), Vector2(maxf(0.0, inner.size.x - 8.0), 3)), Color(1, 1, 1, 0.35))


## Kleine Fliege (für dreckige Dixis).
static func fly(ci: CanvasItem, p: Vector2, t: float) -> void:
	var wing := 0.6 + 0.4 * sin(t * 60.0)
	ci.draw_colored_polygon(ellipse_points(p + Vector2(-3, -3), 4.0, 2.5 * wing, 8), Color(1, 1, 1, 0.75))
	ci.draw_colored_polygon(ellipse_points(p + Vector2(3, -3), 4.0, 2.5 * wing, 8), Color(1, 1, 1, 0.75))
	ci.draw_circle(p, 3.2, INK, true, -1.0, true)


static func star_points(c: Vector2, r_out: float, r_in: float, points: int = 4, rot: float = 0.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in points * 2:
		var a := rot + PI * float(i) / points - PI / 2.0
		var r := r_out if i % 2 == 0 else r_in
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	return pts
