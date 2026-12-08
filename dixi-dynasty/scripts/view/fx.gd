class_name Fx
extends RefCounted
## Partikel-Vorlagen (Schaum, Kotze, Rauch, Spritzer, Glitzer) und schwebende Zahlen.

static var _tex_cache: Dictionary = {}


static func blob_texture(soft: bool = false) -> Texture2D:
	var key := "soft" if soft else "blob"
	if _tex_cache.has(key):
		return _tex_cache[key]
	var g := Gradient.new()
	if soft:
		g.set_color(0, Color(1, 1, 1, 0.9))
		g.set_color(1, Color(1, 1, 1, 0.0))
	else:
		g.offsets = PackedFloat32Array([0.0, 0.72, 0.86, 1.0])
		g.colors = PackedColorArray([Color.WHITE, Color.WHITE, Color(1, 1, 1, 0.6), Color(1, 1, 1, 0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 32
	t.height = 32
	_tex_cache[key] = t
	return t


static func _base(amount: int, lifetime: float, one_shot: bool) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.amount = amount
	p.lifetime = lifetime
	p.one_shot = one_shot
	p.explosiveness = 0.9 if one_shot else 0.0
	p.texture = blob_texture()
	p.local_coords = false
	return p


static func _fade_curve() -> Curve:
	var c := Curve.new()
	c.add_point(Vector2(0, 0.6))
	c.add_point(Vector2(0.15, 1.0))
	c.add_point(Vector2(1, 0.0))
	return c


static func _alpha_ramp(col: Color) -> Gradient:
	var g := Gradient.new()
	g.set_color(0, col)
	g.set_color(1, Color(col, 0.0))
	return g


## Dauerhafte Emitter (an/aus über .emitting)
static func foam() -> CPUParticles2D:
	var p := _base(26, 0.7, false)
	p.direction = Vector2(0, -1)
	p.spread = 70.0
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 160.0
	p.gravity = Vector2(0, 260)
	p.scale_amount_min = 0.35
	p.scale_amount_max = 0.8
	p.scale_amount_curve = _fade_curve()
	p.color_ramp = _alpha_ramp(Color(0.92, 0.98, 1.0, 0.95))
	p.emitting = false
	return p


static func puke() -> CPUParticles2D:
	var p := _base(46, 0.75, false)
	p.direction = Vector2(1, 0.2)
	p.spread = 14.0
	p.initial_velocity_min = 170.0
	p.initial_velocity_max = 260.0
	p.gravity = Vector2(0, 700)
	p.scale_amount_min = 0.3
	p.scale_amount_max = 0.7
	p.color = Color("a89a5c")
	p.color_ramp = _alpha_ramp(Color(0.72, 0.66, 0.42, 0.9))
	p.emitting = false
	return p


static func smoke() -> CPUParticles2D:
	var p := _base(8, 1.8, false)
	p.texture = blob_texture(true)
	p.direction = Vector2(0.3, -1)
	p.spread = 20.0
	p.initial_velocity_min = 18.0
	p.initial_velocity_max = 34.0
	p.gravity = Vector2(4, -10)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 0.9
	var c := Curve.new()
	c.add_point(Vector2(0, 0.4))
	c.add_point(Vector2(1, 1.6))
	p.scale_amount_curve = c
	p.color_ramp = _alpha_ramp(Color(0.9, 0.9, 0.92, 0.7))
	p.emitting = false
	return p


static func pee_stream() -> CPUParticles2D:
	var p := _base(30, 0.4, false)
	p.direction = Vector2(0, 1)
	p.spread = 25.0
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 90.0
	p.gravity = Vector2(0, 400)
	p.scale_amount_min = 0.15
	p.scale_amount_max = 0.3
	p.color = Color(0.93, 0.82, 0.35, 0.8)
	p.emitting = false
	return p


## Einmalige Explosionen
static func burst(parent: Node, at: Vector2, kind: String) -> void:
	var p: CPUParticles2D
	match kind:
		"sparkle":
			p = _base(18, 0.9, true)
			p.spread = 180.0
			p.initial_velocity_min = 90.0
			p.initial_velocity_max = 220.0
			p.gravity = Vector2(0, 120)
			p.scale_amount_min = 0.25
			p.scale_amount_max = 0.55
			p.scale_amount_curve = _fade_curve()
			p.color_ramp = _alpha_ramp(Color(1.0, 1.0, 0.95, 0.85))
		"splash":
			p = _base(16, 0.6, true)
			p.direction = Vector2(0, -1)
			p.spread = 60.0
			p.initial_velocity_min = 120.0
			p.initial_velocity_max = 240.0
			p.gravity = Vector2(0, 600)
			p.scale_amount_min = 0.2
			p.scale_amount_max = 0.45
			p.color_ramp = _alpha_ramp(Color(0.93, 0.82, 0.35, 0.75))
		"puke_splat":
			p = _base(20, 0.6, true)
			p.direction = Vector2(0, -1)
			p.spread = 80.0
			p.initial_velocity_min = 80.0
			p.initial_velocity_max = 180.0
			p.gravity = Vector2(0, 500)
			p.scale_amount_min = 0.25
			p.scale_amount_max = 0.5
			p.color_ramp = _alpha_ramp(Color(0.72, 0.66, 0.42, 0.9))
		"stink":
			p = _base(10, 1.4, true)
			p.texture = blob_texture(true)
			p.direction = Vector2(0, -1)
			p.spread = 50.0
			p.initial_velocity_min = 30.0
			p.initial_velocity_max = 70.0
			p.gravity = Vector2(0, -20)
			p.scale_amount_min = 0.8
			p.scale_amount_max = 1.5
			p.color_ramp = _alpha_ramp(Color(0.55, 0.6, 0.3, 0.35))
		"dust":
			p = _base(12, 0.5, true)
			p.texture = blob_texture(true)
			p.spread = 180.0
			p.initial_velocity_min = 40.0
			p.initial_velocity_max = 90.0
			p.scale_amount_min = 0.6
			p.scale_amount_max = 1.0
			p.color_ramp = _alpha_ramp(Color(0.85, 0.8, 0.65, 0.7))
		_:
			return
	p.position = at
	p.z_index = 5
	parent.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


## Schwebender Text (z. B. "+$12") in Weltkoordinaten.
static func float_text(parent: Node, at: Vector2, text: String, color: Color, size: int = 34) -> void:
	var l := UiTheme.outlined_label(text, size, color, 10)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(400, 50)
	l.pivot_offset = Vector2(200, 25)
	l.position = at - Vector2(200, 25)
	l.z_index = 50
	l.scale = Vector2(0.4, 0.4)
	parent.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2(1.15, 1.15), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "scale", Vector2.ONE, 0.1)
	tw.parallel().tween_property(l, "position:y", l.position.y - 90.0, 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.45).set_delay(0.65)
	tw.tween_callback(l.queue_free)
