class_name PuddleView
extends Node2D
## Eine Pfütze (rutschig!).

var puddle: Puddle
var _pts: PackedVector2Array
var _spawn: float = 0.0


func setup(p: Puddle) -> void:
	puddle = p
	position = p.pos
	var rng := RandomNumberGenerator.new()
	rng.seed = p.seed_value
	_pts = PackedVector2Array()
	# Flache, unregelmäßige Lache (von der Seite gesehen stark gestaucht).
	var bumps: Array[float] = []
	for i in 6:
		bumps.append(rng.randf_range(0.8, 1.15))
	for i in 32:
		var a := TAU * i / 32.0
		var k := float(i) / 32.0 * 6.0
		var b := lerpf(bumps[int(k) % 6], bumps[(int(k) + 1) % 6], k - floorf(k))
		var r := p.radius * b
		_pts.append(Vector2(cos(a) * r * 1.35, sin(a) * r * 0.38))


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
	# Nasser, dunkler Rand im Gras, dann trübe gelbliche Flüssigkeit und ein matter Himmelsglanz.
	var wet := PackedVector2Array()
	for pt in _pts:
		wet.append(pt * 1.18)
	draw_colored_polygon(wet, Color(0.12, 0.16, 0.04, 0.32))
	draw_colored_polygon(_pts, Color(0.42, 0.4, 0.16, 0.45))
	var inner := PackedVector2Array()
	for pt in _pts:
		inner.append(pt * 0.72 + Vector2(0, -1))
	draw_colored_polygon(inner, Color(0.6, 0.55, 0.22, 0.28))
	var r := puddle.radius
	draw_colored_polygon(Paint.ellipse_points(Vector2(-r * 0.3, -r * 0.1), r * 0.55, r * 0.06, 14), Color(0.92, 0.95, 1.0, 0.28))
