class_name FestivalBackground
extends Node2D
## Die Festwiese: Gras, Zaun, Bäume, Bierzelt, Maibaum, Wimpelketten.
## Alles mit Code gezeichnet (Platzhalter für echte Hintergrund-Grafik).

const GRASS := Color("7cc45a")
const GRASS_DARK := Color("6ab04c")
const WOOD := Color("c68642")

var show_sign: bool = true
var _tufts: Array[Vector3] = []
var _flowers: Array[Vector3] = []
var _t: float = 0.0


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in 260:
		_tufts.append(Vector3(rng.randf_range(-700, 2600), rng.randf_range(-300, 1500), rng.randf_range(0.7, 1.3)))
	for i in 70:
		_flowers.append(Vector3(rng.randf_range(-700, 2600), rng.randf_range(320, 1500), float(rng.randi() % 4)))


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-1200, -800, 4400, 2800), GRASS)
	# Hintergrund hinter dem Zaun
	draw_rect(Rect2(-1200, -800, 4400, 1090), GRASS_DARK)
	for i in 14:
		var x := -300.0 + i * 170.0
		Paint.circle(self, Vector2(x, 150 + (i % 3) * 25), 95 + (i % 4) * 12, Color("5a9a40").darkened(0.05 * (i % 3)), 0.0)
	# Platten-Trampelfläche vor den Dixis
	draw_colored_polygon(Paint.ellipse_points(Vector2(720, 560), 560, 150, 40), Color("8fbf5a"))
	draw_colored_polygon(Paint.ellipse_points(Vector2(720, 545), 470, 105, 40), Color("a3b866"))
	# Grasbüschel & Blumen
	for t in _tufts:
		var p := Vector2(t.x, t.y)
		var s := t.z
		var col := GRASS_DARK if t.y > 290 else Color("4f8a38")
		draw_polyline(PackedVector2Array([p + Vector2(-6, 0) * s, p + Vector2(-3, -9) * s, p, p + Vector2(3, -10) * s, p + Vector2(6, 0) * s]), col, 3.0, true)
	var flower_cols: Array[Color] = [Color("fff4e0"), Color("ffd23c"), Color("ff8fab"), Color("a29bfe")]
	for f in _flowers:
		var p := Vector2(f.x, f.y)
		for k in 5:
			var a := TAU * k / 5.0
			draw_circle(p + Vector2(cos(a), sin(a)) * 4.0, 3.2, flower_cols[int(f.z)], true, -1.0, true)
		draw_circle(p, 2.5, Color("ffb142"), true, -1.0, true)
	_draw_fence()
	_draw_maypole(Vector2(1310, 360))
	_draw_tree(Vector2(1440, 340), 1.1)
	_draw_tree(Vector2(-10, 400), 1.25)
	_draw_bunting()
	_draw_tent(Vector2(250, 830))
	if show_sign:
		_draw_sign(Vector2(190, 300))


func _draw_fence() -> void:
	for i in 26:
		var x := -400.0 + i * 90.0
		Paint.rrect(self, Rect2(x - 8, 232, 16, 72), 5, WOOD)
	Paint.rrect(self, Rect2(-420, 248, 2800, 14), 5, WOOD.lightened(0.1), 3.0)
	Paint.rrect(self, Rect2(-420, 278, 2800, 14), 5, WOOD.lightened(0.1), 3.0)


func _draw_tree(base: Vector2, s: float) -> void:
	Paint.shadow(self, base + Vector2(0, 6), 70 * s, 18 * s)
	Paint.rrect(self, Rect2(base.x - 14 * s, base.y - 90 * s, 28 * s, 92 * s), 8, Color("8b5a2b"))
	Paint.circle(self, base + Vector2(-38, -120) * s, 58 * s, Color("4f9a3a"))
	Paint.circle(self, base + Vector2(40, -125) * s, 55 * s, Color("4f9a3a"))
	Paint.circle(self, base + Vector2(0, -165) * s, 66 * s, Color("5cb046"))
	draw_circle(base + Vector2(-18, -190) * s, 18 * s, Color(1, 1, 1, 0.15), true, -1.0, true)


func _draw_maypole(base: Vector2) -> void:
	Paint.shadow(self, base, 40, 10)
	Paint.rrect(self, Rect2(base.x - 10, base.y - 420, 20, 424), 6, Color("f5f0e6"))
	for i in 14:
		var y := base.y - 410 + i * 30.0
		draw_line(Vector2(base.x - 9, y), Vector2(base.x + 9, y + 14), Color("3f7fd6"), 6.0, true)
	# Kranz
	Paint.ellipse(self, Vector2(base.x, base.y - 330), 46, 12, Color("4f9a3a"))
	for i in 6:
		var a := _t * 0.8 + i * TAU / 6.0
		var end := Vector2(base.x + cos(a) * 60.0, base.y - 250 + sin(a) * 8.0)
		var cols: Array[Color] = [Color("e74c3c"), Color("ffd23c"), Color("3f7fd6")]
		draw_line(Vector2(base.x + cos(a) * 44.0, base.y - 330), end, cols[i % 3], 4.0, true)


func _draw_bunting() -> void:
	var poles: Array[Vector2] = [Vector2(20, 250), Vector2(440, 225), Vector2(860, 250), Vector2(1310, 160)]
	var cols: Array[Color] = [Color("e74c3c"), Color("ffd23c"), Color("3f7fd6"), Color("5ccf6b"), Color("ffffff")]
	for i in poles.size() - 1:
		var a := poles[i] + Vector2(0, -70)
		var b := poles[i + 1] + Vector2(0, -70)
		var pts := PackedVector2Array()
		for k in 21:
			var t := float(k) / 20.0
			var p := a.lerp(b, t)
			p.y += sin(t * PI) * 40.0
			pts.append(p)
		draw_polyline(pts, Paint.INK, 3.0, true)
		for k in range(1, 20, 2):
			var p: Vector2 = pts[k]
			var sway := sin(_t * 2.0 + k + i) * 3.0
			Paint.shape(self, PackedVector2Array([p + Vector2(-11, 0), p + Vector2(11, 0), p + Vector2(sway, 26)]), cols[(k + i) % cols.size()], 2.5)
		# Lichterkette
		for k in range(0, 21, 2):
			var p2: Vector2 = pts[k] + Vector2(0, 4)
			var glow := 0.55 + 0.45 * sin(_t * 3.0 + k * 1.3 + i)
			draw_circle(p2, 9.0, Color(1, 0.9, 0.4, 0.25 * glow), true, -1.0, true)
			draw_circle(p2, 4.0, Color(1, 0.95, 0.6, 0.7 + 0.3 * glow), true, -1.0, true)
	for p in poles:
		if p.x < 1300:
			Paint.rrect(self, Rect2(p.x - 6, p.y - 80, 12, 84), 4, WOOD)


func _draw_tent(base: Vector2) -> void:
	var left := base.x - 210
	var right := base.x + 210
	Paint.shadow(self, base + Vector2(0, 6), 240, 26)
	# Wände
	Paint.rrect(self, Rect2(left, base.y - 170, right - left, 172), 10, Color("fff4e0"))
	# Dach mit Streifen
	var roof := PackedVector2Array([Vector2(left - 30, base.y - 160), Vector2(base.x - 60, base.y - 290),
		Vector2(base.x + 60, base.y - 290), Vector2(right + 30, base.y - 160)])
	Paint.shape(self, roof, Color("ffffff"))
	for i in 7:
		var t0 := float(i) / 7.0
		if i % 2 == 0:
			continue
		var t1 := float(i + 1) / 7.0
		var bl := Vector2(lerpf(left - 30, right + 30, t0), base.y - 160)
		var br := Vector2(lerpf(left - 30, right + 30, t1), base.y - 160)
		var tl := Vector2(lerpf(base.x - 60, base.x + 60, t0), base.y - 290)
		var tr_ := Vector2(lerpf(base.x - 60, base.x + 60, t1), base.y - 290)
		draw_colored_polygon(PackedVector2Array([bl, tl, tr_, br]), Color("3f7fd6"))
	var closed := roof.duplicate()
	closed.append(roof[0])
	draw_polyline(closed, Paint.INK, 4.0, true)
	# Wimpelkante
	for i in 12:
		var x := left - 24 + i * 40.0
		Paint.shape(self, PackedVector2Array([Vector2(x, base.y - 162), Vector2(x + 40, base.y - 162), Vector2(x + 20, base.y - 140)]),
			Color("3f7fd6") if i % 2 == 0 else Color("ffffff"), 3.0)
	# Eingang
	Paint.rrect(self, Rect2(base.x - 60, base.y - 120, 120, 122), 30, Color("3a2b3f"))
	draw_rect(Rect2(base.x - 50, base.y - 60, 100, 60), Color(1, 0.8, 0.4, 0.18))
	# Schild
	Paint.rrect(self, Rect2(base.x - 70, base.y - 250, 140, 40), 10, Color("ffd23c"), 3.5)
	_text(Vector2(base.x, base.y - 222), tr("DECO_BEER_TENT"), 24)


func _draw_sign(base: Vector2) -> void:
	Paint.rrect(self, Rect2(base.x - 8, base.y - 40, 16, 60), 4, WOOD)
	Paint.rrect(self, Rect2(base.x - 130, base.y - 110, 260, 80), 14, Color("e8b071"))
	_text(Vector2(base.x, base.y - 58), tr("DECO_VILLAGE_FEST"), 32)


func _text(center: Vector2, text: String, size: int) -> void:
	var f := UiTheme.main_font()
	var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string_outline(f, center - Vector2(w / 2.0, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 6, Paint.INK)
	draw_string(f, center - Vector2(w / 2.0, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color.WHITE)
