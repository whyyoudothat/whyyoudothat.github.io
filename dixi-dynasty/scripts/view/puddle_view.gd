class_name PuddleView
extends Node2D
## Eine gelbe Pfütze (rutschig!).

var puddle: Puddle
var _pts: PackedVector2Array
var _spawn: float = 0.0


func setup(p: Puddle) -> void:
	puddle = p
	position = p.pos
	var rng := RandomNumberGenerator.new()
	rng.seed = p.seed_value
	_pts = PackedVector2Array()
	for i in 18:
		var a := TAU * i / 18.0
		var r := p.radius * rng.randf_range(0.8, 1.15)
		_pts.append(Vector2(cos(a) * r * 1.3, sin(a) * r * 0.6))


func _process(delta: float) -> void:
	_spawn = minf(1.0, _spawn + delta * 4.0)
	var fade := clampf(puddle.life / 3.0, 0.0, 1.0)
	modulate.a = fade
	var s := ease(_spawn, 0.4) * (0.8 + 0.2 * fade)
	scale = Vector2(s, s)
	queue_redraw()


func _draw() -> void:
	var w := Art.num("puddle_width", 130.0) * puddle.radius / 30.0
	var tex := Art.tex("puddle", w)
	if tex != null:
		var h := w * float(tex.get_height()) / float(tex.get_width())
		draw_texture_rect(tex, Rect2(-w / 2.0, -h / 2.0, w, h), false, Color(1, 1, 1, 0.9))
		return
	draw_colored_polygon(_pts, Color(1.0, 0.86, 0.25, 0.75))
	var closed := _pts.duplicate()
	closed.append(_pts[0])
	draw_polyline(closed, Color(0.85, 0.65, 0.1, 0.8), 3.0, true)
	draw_colored_polygon(Paint.ellipse_points(Vector2(-puddle.radius * 0.4, -puddle.radius * 0.15), puddle.radius * 0.35, puddle.radius * 0.12, 10), Color(1, 1, 1, 0.55))
