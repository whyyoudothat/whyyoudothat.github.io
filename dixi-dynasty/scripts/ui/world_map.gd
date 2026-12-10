class_name WorldMap
extends Control
## Karte (Taste M): Gelände von oben, Straßen, Gebiete, Spieler und Transporter.

const SPAN := 1000.0  ## gezeigter Bereich in Metern (Mitte = 0,0)
const RES := 320

var world: World
var van: Van3D
var player_yaw: Callable
static var _tex: ImageTexture
static var _img: Image
static var _task: int = -1


## Karte im Hintergrund vorberechnen (beim Spielstart), damit M nicht ruckelt.
static func prerender() -> void:
	finish_task()
	_tex = null
	_img = null
	if Space.terrain != null:
		_task = WorkerThreadPool.add_task(func() -> void: _img = _render())


static func finish_task() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _tex == null and Space.terrain != null:
		finish_task()
		if _img == null:
			_img = _render()
		_tex = ImageTexture.create_from_image(_img)


func _process(_delta: float) -> void:
	queue_redraw()


static func _render() -> Image:
	var td := Space.terrain
	var img := Image.create(RES, RES, false, Image.FORMAT_RGB8)
	for y in RES:
		for x in RES:
			var wx := (float(x) / RES - 0.5) * SPAN
			var wz := (float(y) / RES - 0.5) * SPAN
			var h := td.height_at(wx, wz)
			var m := td.mask_at(wx, wz)
			var c := Color(0.46, 0.56, 0.3).lerp(Color(0.62, 0.6, 0.45), clampf(h / 60.0, 0.0, 1.0))
			c = c.lerp(Color(0.22, 0.33, 0.18), clampf(m.a * 1.4, 0.0, 1.0))
			c = c.lerp(Color(0.62, 0.58, 0.5), clampf(m.g, 0.0, 1.0) * 0.6)
			if h < WorldLayout.WATER_Y:
				c = Color(0.25, 0.42, 0.55).lerp(Color(0.15, 0.28, 0.4), clampf((WorldLayout.WATER_Y - h) / 4.0, 0.0, 1.0))
			# Schummerung aus der Neigung
			var hx := td.height_at(wx + 3.0, wz) - h
			var hz := td.height_at(wx, wz + 3.0) - h
			c = c.darkened(clampf((hx + hz) * 0.05, -0.15, 0.25))
			img.set_pixel(x, y, c)
	return img


func _to_map(m: Vector2, rect: Rect2) -> Vector2:
	return rect.position + (m / SPAN + Vector2(0.5, 0.5)) * rect.size


func _draw() -> void:
	var vp := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, vp), Color(0, 0, 0, 0.55))
	var side := minf(vp.x, vp.y) - 120.0
	var rect := Rect2((vp - Vector2(side, side)) / 2.0, Vector2(side, side))
	draw_rect(rect.grow(6.0), Color(0.93, 0.91, 0.85))
	if _tex != null:
		draw_texture_rect(_tex, rect, false)
	var font := UiTheme.main_font()
	# Straßen
	if Space.terrain != null:
		for rp: Dictionary in Space.terrain.road_paths:
			var kind: String = rp["kind"]
			var pts := PackedVector2Array()
			for p: Vector2 in (rp["path"] as PackedVector2Array):
				pts.append(_to_map(p, rect))
			var col := Color(0.95, 0.95, 0.9) if kind != "track" else Color(0.55, 0.42, 0.28)
			var w := 3.0 if kind == "highway" else (2.0 if kind != "track" else 1.2)
			# nur der Teil innerhalb der Karte
			for i in range(1, pts.size()):
				var seg := _clip(pts[i - 1], pts[i], rect)
				if seg.is_empty():
					continue
				if kind == "highway":
					draw_line(seg[0], seg[1], Color(0.95, 0.7, 0.2), w + 2.0, true)
				draw_line(seg[0], seg[1], col, w, true)
	# Gebiete
	for i in world.sites.size():
		var s: Dictionary = world.sites[i]
		var c := Vector2(s["center"][0], s["center"][1]) / Space.PX_PER_M
		var p := _to_map(c, rect)
		var open := world.site_unlocked[i]
		var col := Color(0.2, 0.75, 0.35) if open else Color(0.45, 0.45, 0.45)
		draw_circle(p, 9.0, Color(0.05, 0.05, 0.05))
		draw_circle(p, 7.0, col)
		var name_txt := tr(str(s["name"]))
		if not open:
			name_txt += "  (" + Fmt.money(float(s.get("unlock_cost", 0.0))) + ")"
		var fs := 20
		var ts := font.get_string_size(name_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		var at := p + Vector2(-ts.x / 2.0, -16.0)
		draw_string_outline(font, at, name_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color(0, 0, 0, 0.8))
		draw_string(font, at, name_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE if open else Color(0.85, 0.85, 0.85))
	# Transporter
	if van != null:
		var vpp := _to_map(van.pos, rect)
		draw_rect(Rect2(vpp - Vector2(7, 7), Vector2(14, 14)), Color(0.05, 0.05, 0.05))
		draw_rect(Rect2(vpp - Vector2(5, 5), Vector2(10, 10)), Color(0.55, 0.32, 0.12))
		draw_string_outline(font, vpp + Vector2(10, 6), tr("MAP_VAN"), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 5, Color(0, 0, 0, 0.8))
		draw_string(font, vpp + Vector2(10, 6), tr("MAP_VAN"), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 0.9, 0.7))
	# Spieler (Pfeil in Blickrichtung)
	var pm := world.player.pos / Space.PX_PER_M
	var pp := _to_map(pm, rect)
	var yaw: float = player_yaw.call() if player_yaw.is_valid() else 0.0
	var fwd := Vector2(-sin(yaw), -cos(yaw))
	var right := Vector2(-fwd.y, fwd.x)
	var tri := PackedVector2Array([pp + fwd * 14.0, pp - fwd * 8.0 + right * 8.0, pp - fwd * 4.0, pp - fwd * 8.0 - right * 8.0])
	draw_colored_polygon(tri, Color(1.0, 0.85, 0.2))
	draw_polyline(tri + PackedVector2Array([tri[0]]), Color(0, 0, 0), 2.0, true)
	# Titel und Legende
	var title := tr("MAP_TITLE")
	draw_string_outline(font, rect.position + Vector2(10, 34), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, 8, Color(0, 0, 0, 0.8))
	draw_string(font, rect.position + Vector2(10, 34), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color.WHITE)
	var eggs := tr("MAP_EGGS") % [world.state.eggs_found.size(), EasterEggs.ALL.size()]
	draw_string_outline(font, rect.position + Vector2(10, rect.size.y - 14), eggs, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 6, Color(0, 0, 0, 0.8))
	draw_string(font, rect.position + Vector2(10, rect.size.y - 14), eggs, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 0.9, 0.6))


## Strecke a-b auf das Rechteck zuschneiden (Liang-Barsky). Leer, wenn außerhalb.
static func _clip(a: Vector2, b: Vector2, r: Rect2) -> PackedVector2Array:
	var t0 := 0.0
	var t1 := 1.0
	var d := b - a
	var checks: Array = [[-d.x, a.x - r.position.x], [d.x, r.end.x - a.x], [-d.y, a.y - r.position.y], [d.y, r.end.y - a.y]]
	for c: Array in checks:
		var pp: float = c[0]
		var qq: float = c[1]
		if absf(pp) < 0.00001:
			if qq < 0.0:
				return PackedVector2Array()
			continue
		var t := qq / pp
		if pp < 0.0:
			t0 = maxf(t0, t)
		else:
			t1 = minf(t1, t)
		if t0 > t1:
			return PackedVector2Array()
	return PackedVector2Array([a + d * t0, a + d * t1])
