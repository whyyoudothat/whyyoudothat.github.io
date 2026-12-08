class_name DixiView
extends Node2D
## Zeichnet ein Dixi inkl. Dreckstufe, Fliegen, Gestankwolken, Tür und Fortschritt.

const COLORS: Array[Color] = [Color("3fa7d6"), Color("5ccf6b"), Color("ff9f43"), Color("a77bdb")]
const W := 128.0
const H := 176.0

var dixi: Dixi
var world: World
var hovered: bool = false
var _t: float = 0.0
var _splats: Array[Vector3] = []
var _pop: float = 0.0
var _sparkle: float = 0.0
var _tag: Label
## Oberkante des Dixis (für Schild, Balken, Pfeil). Hängt vom Bild ab.
var _top: float = H + 26.0
var _real: bool = false


func setup(p_world: World, p_dixi: Dixi) -> void:
	world = p_world
	dixi = p_dixi
	position = dixi.pos
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234 + dixi.index * 77
	for i in 14:
		_splats.append(Vector3(rng.randf_range(-48, 48), rng.randf_range(-150, -14), rng.randf_range(5, 13)))
	_tag = UiTheme.outlined_label("", 22, Color.WHITE, 8)
	_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tag.size = Vector2(220, 30)
	_tag.position = Vector2(-110, -_top - 56)
	add_child(_tag)


func pop() -> void:
	_pop = 1.0
	_sparkle = 1.6


func _process(delta: float) -> void:
	_t += delta
	_pop = maxf(0.0, _pop - delta * 3.0)
	_sparkle = maxf(0.0, _sparkle - delta)
	var s := 1.0 + sin(_pop * PI) * (0.025 if _real else 0.12)
	scale = Vector2(1.0 + (s - 1.0) * 0.6, s)
	_update_tag()
	_tag.position.y = -_top - (48.0 if _real else 56.0)
	queue_redraw()


func _update_tag() -> void:
	var st: int = dixi.stage()
	var stage: Dictionary = world.data.stage(st)
	if st == 0:
		_tag.text = tr(str(stage["name"]))
		_tag.add_theme_color_override("font_color", Color("bdf5ff"))
	else:
		var reward: float = float(stage["reward"]) * world.mod("reward_mult")
		_tag.text = "%s  %s" % [tr(str(stage["name"])), Fmt.money(reward)]
		var colors: Array[Color] = [Color.WHITE, Color("fff2a8"), Color("ffc46b"), Color("b6ff6b")]
		_tag.add_theme_color_override("font_color", colors[st])
	_tag.modulate.a = 1.0 if hovered or st >= 2 or dixi.progress > 0.0 else 0.75


func _is_dirtiest() -> bool:
	for d in world.dixis:
		if d.dirt > dixi.dirt + 0.001:
			return false
	return dixi.stage() > 0


func _occupied() -> bool:
	return dixi.occupant != null


func _being_cleaned() -> bool:
	for a: Actor in [world.player] + world.workers:
		if a.task_dixi == dixi and a.state == Actor.State.WORKING:
			return true
	return false


func _sprite(st: int) -> Texture2D:
	var h := _sprite_height() * 1.15
	if _being_cleaned() and not _occupied():
		var open := Art.first(["dixi_open_%d" % st, "dixi_open"] as Array[String], h)
		if open != null:
			return open
	# Fehlt das Bild einer Schmutzstufe, nimm die nächstsaubere.
	var ids: Array[String] = []
	for i in range(st, -1, -1):
		ids.append("dixi_%d" % i)
	return Art.first(ids, h)


func _sprite_height() -> float:
	return Art.num("dixi_height", 290.0) * Art.depth_scale(position.y)


func _draw() -> void:
	var st: int = dixi.stage()
	var tex := _sprite(st)
	_real = tex != null
	if _real:
		_draw_real(tex, st)
		return
	_top = H + 26.0
	var base: Color = COLORS[dixi.index % COLORS.size()]
	var shake := Vector2.ZERO
	if dixi.occupant is Actor and (dixi.occupant as Actor).task == Actor.Task.POOP:
		shake = Vector2(sin(_t * 47.0) * 3.0, sin(_t * 31.0) * 1.5)
	elif dixi.occupant is Guest:
		shake = Vector2(sin(_t * 23.0) * 1.0, 0)
	draw_set_transform(shake)
	Paint.shadow(self, Vector2(0, 4), W * 0.62, 20)
	if hovered:
		Paint.rrect(self, Rect2(-W / 2 - 10, -H - 34, W + 20, H + 46), 22, Color(1, 0.85, 0.3, 0.35), 0.0)
	# Korpus
	Paint.rrect(self, Rect2(-W / 2, -H, W, H), 12, base)
	# Seitenkanten (leichte 3D-Wirkung)
	draw_rect(Rect2(-W / 2 + 4, -H + 6, 10, H - 10), base.lightened(0.18))
	draw_rect(Rect2(W / 2 - 14, -H + 6, 10, H - 10), base.darkened(0.15))
	# Dach
	Paint.rrect(self, Rect2(-W / 2 - 8, -H - 26, W + 16, 34), 14, base.lightened(0.35))
	Paint.rrect(self, Rect2(W / 2 - 34, -H - 40, 16, 18), 4, Color("d9d9e3"), 3.0)
	# Tür
	var door := Rect2(-W / 2 + 18, -H + 30, W - 36, H - 36)
	var open := _being_cleaned() and not _occupied()
	if open:
		Paint.rrect(self, door, 8, Color("2a1f2d"))
		draw_rect(Rect2(door.position + Vector2(8, door.size.y - 48), Vector2(door.size.x - 16, 40)), Color("e8e2d8"))
		draw_circle(door.position + Vector2(door.size.x / 2, door.size.y - 36), 16, Color("51463a"))
		Paint.rrect(self, Rect2(door.position.x - 30, door.position.y, 26, door.size.y), 6, base.darkened(0.2))
	else:
		Paint.rrect(self, door, 8, base.darkened(0.18))
		draw_rect(Rect2(door.position + Vector2(10, 12), Vector2(6, door.size.y - 24)), base.darkened(0.05))
		Paint.circle(self, door.position + Vector2(door.size.x - 14, door.size.y / 2 + 6), 6, Color("e8e2d8"), 3.0)
		# Lüftungsschlitze
		for i in 3:
			draw_line(door.position + Vector2(24, 14 + i * 9), door.position + Vector2(door.size.x - 24, 14 + i * 9), base.darkened(0.4), 3.0, true)
	# Frei / Besetzt
	var occ_col := Color("ff5d5d") if _occupied() else Color("6bd36b")
	Paint.rrect(self, Rect2(-20, -H + 8, 40, 16), 6, occ_col, 3.0)
	_draw_dirt(st, door, open)
	draw_set_transform(Vector2.ZERO)
	_draw_overlays(st)


## Echtes Bild statt Platzhalter: realistische Fliegen und Gestank-Dunst.
func _draw_real(tex: Texture2D, st: int) -> void:
	var h := _sprite_height()
	_top = h
	var shake := Vector2.ZERO
	if dixi.occupant is Actor and (dixi.occupant as Actor).task == Actor.Task.POOP:
		shake = Vector2(sin(_t * 47.0) * 2.0, 0)
	elif dixi.occupant is Guest:
		shake = Vector2(sin(_t * 23.0) * 0.7, 0)
	var w := h * float(tex.get_width()) / float(tex.get_height())
	Art.soft_shadow(self, Vector2(0, 2), w * 0.55, 16)
	var tint := Color(1.12, 1.12, 1.1) if hovered else Color.WHITE
	Art.draw_feet(self, tex, h, Transform2D(0.0, shake), tint)
	# Frei/Besetzt-Lämpchen oben auf dem Dach
	var occ_col := Color("e53935") if _occupied() else Color("43a047")
	draw_circle(Vector2(0, -h + 6), 7.0, Color(0, 0, 0, 0.6), true, -1.0, true)
	draw_circle(Vector2(0, -h + 6), 5.0, occ_col, true, -1.0, true)
	# Fliegen: kleine dunkle Punkte mit Flügel-Schimmer
	var flies: int = [0, 2, 5, 9][st]
	for i in flies:
		var ph := float(i) * 1.7 + dixi.index
		var p := Vector2(sin(_t * (1.1 + i * 0.23) + ph) * w * 0.55, -h * 0.55 + cos(_t * (1.7 + i * 0.19) + ph * 2.0) * h * 0.35)
		draw_circle(p, 2.6, Color(0.05, 0.05, 0.05, 0.9), true, -1.0, true)
		var flap := absf(sin(_t * 60.0 + i))
		draw_circle(p + Vector2(-2, -2), 2.2 * flap, Color(1, 1, 1, 0.35), true, -1.0, true)
		draw_circle(p + Vector2(2, -2), 2.2 * flap, Color(1, 1, 1, 0.35), true, -1.0, true)
	# Gestank: dezenter, aufsteigender Dunst
	if st >= 2:
		var n: int = 3 if st == 2 else 6
		for i in n:
			var rise := fmod(_t * 18.0 + i * 23.0, 90.0)
			var p := Vector2(sin(i * 2.3 + _t * 0.7) * w * 0.3, -h * 0.35 - rise)
			draw_circle(p, 24.0 + rise * 0.3, Color(0.55, 0.62, 0.25, 0.07 * (1.0 - rise / 90.0)), true, -1.0, true)
	_draw_overlays(st)


func _draw_dirt(st: int, door: Rect2, open: bool) -> void:
	if st == 0:
		return
	var count: int = [0, 4, 8, 14][st]
	var col: Color = [Color.TRANSPARENT, Color(0.45, 0.3, 0.15, 0.55), Color(0.42, 0.3, 0.1, 0.7), Color(0.36, 0.42, 0.1, 0.8)][st]
	for i in count:
		var sp: Vector3 = _splats[i]
		var p := Vector2(sp.x, sp.y)
		if open and door.has_point(p):
			continue
		draw_colored_polygon(Paint.ellipse_points(p, sp.z, sp.z * 0.75, 10), col)
	if st >= 2:
		# Grüne Suppe unter der Tür
		var ooze := Color("9ccc3c") if st == 3 else Color(0.55, 0.45, 0.2)
		var w := 34.0 if st == 2 else 58.0
		Paint.ellipse(self, Vector2(0, 8), w, 10, ooze, 3.0)
		if st == 3:
			# Biohazard-Aufkleber
			var c := Vector2(W / 2 - 30, -H + 56)
			Paint.shape(self, Paint.star_points(c, 17, 17, 3, PI), Color("ffd23c"), 3.0)
			draw_circle(c + Vector2(0, 3), 5, Paint.INK, true, -1.0, true)


func _draw_overlays(st: int) -> void:
	if not _real:
		_draw_cartoon_stink(st)
	_draw_progress(st)


func _draw_cartoon_stink(st: int) -> void:
	# Fliegen
	var flies: int = [0, 1, 3, 6][st]
	for i in flies:
		var ph := float(i) * 1.7 + dixi.index
		var p := Vector2(sin(_t * (1.3 + i * 0.21) + ph) * 70.0, -H * 0.55 + cos(_t * (1.9 + i * 0.17) + ph * 2.0) * 60.0)
		Paint.fly(self, p, _t + i)
	# Gestankwolken
	if st >= 2:
		var lines: int = 2 if st == 2 else 4
		var green := Color(0.6, 0.85, 0.2, 0.75)
		for i in lines:
			var x := -36.0 + i * (72.0 / maxf(1.0, lines - 1))
			var pts := PackedVector2Array()
			var rise := fmod(_t * 30.0 + i * 13.0, 40.0)
			for k in 7:
				var y := -H - 30 - k * 9.0 - rise
				pts.append(Vector2(x + sin(k * 0.9 + _t * 4.0 + i) * 7.0, y))
			draw_polyline(pts, Color(green, green.a * (1.0 - rise / 40.0)), 5.0, true)


func _draw_progress(st: int) -> void:
	# Putz-Fortschritt
	if dixi.progress > 0.0 and st > 0:
		var need: float = float(world.data.stage(st)["clean_time"])
		Paint.bar(self, Vector2(0, -_top - (10.0 if _real else 30.0)), 120, 14, dixi.progress / need, Color("7fe0ff"))
	# Erste Schritte: hüpfender Pfeil über dem dreckigsten Dixi
	if world.state.stat("cleans") < 1 and _is_dirtiest():
		if _real:
			# Schlichter Hinweis-Pfeil (Warnweste-Gelb, dünner dunkler Rand)
			var y := -_top - 92.0 + sin(_t * 5.0) * 4.0
			var pts := PackedVector2Array([Vector2(-12, y), Vector2(12, y), Vector2(12, y + 16),
				Vector2(24, y + 16), Vector2(0, y + 38), Vector2(-24, y + 16), Vector2(-12, y + 16)])
			Paint.shape(self, pts, UiTheme.GOLD, 2.0, Color(0, 0, 0, 0.7))
		else:
			var y := -_top - 88.0 + sin(_t * 6.0) * 6.0
			Paint.shape(self, PackedVector2Array([Vector2(-22, y), Vector2(22, y), Vector2(22, y + 22),
				Vector2(38, y + 22), Vector2(0, y + 56), Vector2(-38, y + 22), Vector2(-22, y + 22)]), UiTheme.GOLD, 4.0)
	# Glitzern nach dem Putzen
	if _sparkle > 0.0:
		for i in 6:
			var a := float(i) / 6.0 * TAU + _t
			var r := 60.0 + (1.6 - _sparkle) * 40.0
			var p := Vector2(cos(a) * r, -_top * 0.5 + sin(a) * r * 0.8)
			var size := 12.0 * minf(1.0, _sparkle)
			if _real:
				draw_circle(p, size * 0.3, Color(1, 1, 1, 0.6 * minf(1.0, _sparkle)), true, -1.0, true)
			else:
				draw_colored_polygon(Paint.star_points(p, size, size * 0.35, 4, _t * 3.0), Color(1, 0.95, 0.5, minf(1.0, _sparkle)))
