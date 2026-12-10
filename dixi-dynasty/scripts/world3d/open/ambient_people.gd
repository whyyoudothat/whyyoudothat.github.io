class_name AmbientPeople
extends Node3D
## Leben in der Welt: Dorfbewohner schlendern über den Marktplatz, Fans feiern vor
## der Festivalbühne, Bauarbeiter schaffen auf der Baustelle, Zuschauer im Stadion.
## Nur in der Nähe der Kamera werden echte 3D-Menschen erzeugt.

const NEAR := 110.0
const FAR := 140.0

## mode: walk = zwischen Zufallspunkten schlendern, crowd = stehen und jubeln (Blick zu look),
## work = Bauarbeiter (arbeiten/stehen), stands = Zuschauer auf festen Plätzen
var areas: Array[Dictionary] = []
var env: FestivalEnv
var _rng := RandomNumberGenerator.new()


func setup(p_env: FestivalEnv) -> void:
	env = p_env
	_rng.seed = 99
	areas = [
		{"rect": Rect2(-134, -86, 46, 34), "count": 9, "mode": "walk"},
		{"rect": Rect2(176, 152, 30, 20), "count": 16, "mode": "crowd", "look": Vector3(191, 2, 186)},
		{"rect": Rect2(128, -146, 44, 40), "count": 4, "mode": "work"},
		{"rect": Rect2(-262, -292, 60, 14), "count": 5, "mode": "walk"},
		{"rect": Rect2(288, -266, 26, 26), "count": 4, "mode": "walk"},
		{"rect": Rect2(-160, 128, 60, 16), "count": 4, "mode": "walk"},
		{"rect": Rect2(-215, 214, 50, 6), "count": 26, "mode": "stands", "side": 1.0, "look": Sites3D.STADIUM_C},
		{"rect": Rect2(-215, 158, 50, 8), "count": 20, "mode": "stands", "side": -1.0, "look": Sites3D.STADIUM_C},
	]
	for a in areas:
		a["people"] = []


func _process(delta: float) -> void:
	if not Human3D.has_people():
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var cp := Vector2(cam.global_position.x, cam.global_position.z)
	var made := 0
	for a in areas:
		var r: Rect2 = a["rect"]
		var d := cp.distance_to(r.get_center()) - r.size.length() * 0.5
		var people: Array = a["people"]
		if d < NEAR and people.size() < int(a["count"]) and made < 2:
			people.append(_spawn(a))
			made += 1
		elif d > FAR and not people.is_empty():
			for p: Dictionary in people:
				(p["node"] as Node3D).queue_free()
			people.clear()
		for p: Dictionary in people:
			_update(a, p, delta)


func _spawn(a: Dictionary) -> Dictionary:
	var mode: String = a["mode"]
	var pool: Array[String] = []
	for n in Human3D.available():
		var construction := n.begins_with("Construction")
		if (mode == "work") == construction:
			pool.append(n)
	if pool.is_empty():
		pool = Human3D.available()
	var h := Human3D.new()
	add_child(h)
	h.setup(pool[_rng.randi() % pool.size()])
	var start := _random_point(a)
	var p := {"node": h, "target": _random_point(a, start), "wait": _rng.randf_range(0.0, 4.0), "speed": _rng.randf_range(1.0, 1.4)}
	if mode == "stands":
		# Sitzreihen der Südtribüne: Stufen steigen nach Süden an
		var k := _rng.randi_range(1, 9)
		var c: Vector3 = Sites3D.STADIUM_C
		var side: float = a.get("side", 1.0)
		var x := _rng.randf_range(-22.0, 22.0)
		if side < 0.0 and absf(x) < 6.5:
			x = signf(x + 0.01) * _rng.randf_range(6.5, 22.0)  # Spielertunnel freilassen
		var inner := Sites3D.STAND_RZ * pow(1.0 - pow(absf(x) / Sites3D.STAND_RX, 4.0), 0.25)
		var z := c.z + side * (inner + (k + 0.5) * Sites3D.STAND_STEP_R * 40.0)
		h.position = Vector3(c.x + x, 0.6 + k * 0.62, z)
	else:
		h.position = Vector3(start.x, _ground(start), start.y)
	var look: Variant = a.get("look")
	if look != null:
		var dir: Vector3 = (look as Vector3) - h.position
		h.rotation.y = atan2(dir.x, dir.z) + _rng.randf_range(-0.3, 0.3)
	else:
		h.rotation.y = _rng.randf() * TAU
	p["anim_t"] = _rng.randf() * 10.0
	return p


## Freier Punkt im Gebiet. Mit from: nur Ziele, zu denen der gerade Weg frei ist
## (sonst laufen Leute durch Brunnen, Buden und Hauswände).
func _random_point(a: Dictionary, from: Vector2 = Vector2.INF) -> Vector2:
	var r: Rect2 = a["rect"]
	for i in 16:
		var q := r.position + Vector2(_rng.randf() * r.size.x, _rng.randf() * r.size.y)
		if not _free(q):
			continue
		if from != Vector2.INF and not _path_free(from, q):
			continue
		return q
	return from if from != Vector2.INF else r.get_center()


func _free(q: Vector2) -> bool:
	for o: Array in env.obstacles_near(q):
		if q.distance_to(o[0]) < float(o[1]) + 0.8:
			return false
	return true


func _path_free(from: Vector2, to: Vector2) -> bool:
	var n := ceili(from.distance_to(to) / 1.0)
	for i in range(1, n):
		if not _free(from.lerp(to, float(i) / float(n))):
			return false
	return true


func _ground(q: Vector2) -> float:
	return env.ow.height_at(q.x, q.y)


func _update(a: Dictionary, p: Dictionary, delta: float) -> void:
	var h: Human3D = p["node"]
	var mode: String = a["mode"]
	p["anim_t"] = float(p["anim_t"]) - delta
	match mode:
		"crowd", "stands":
			if float(p["anim_t"]) <= 0.0:
				p["anim_t"] = _rng.randf_range(4.0, 9.0)
				var pick: String = ["cheer_01", "cheer_01", "idle_neutral_01", "drink_drinking", "gestic_laugh_low", "idle_look_around_01"][_rng.randi() % 6]
				h.play(pick, _rng.randf_range(0.9, 1.1), _rng.randf() * 3.0)
		"work":
			if float(p["anim_t"]) <= 0.0:
				p["anim_t"] = _rng.randf_range(5.0, 12.0)
				var pick: String = ["work_mid", "work_mid", "idle_neutral_02", "gestic_talk_neutral_01", "idle_cough_01"][_rng.randi() % 5]
				h.play(pick, 1.0, _rng.randf() * 3.0)
		_:
			var t: Vector2 = p["target"]
			var pos := Vector2(h.position.x, h.position.z)
			var to := t - pos
			if float(p["wait"]) > 0.0:
				p["wait"] = float(p["wait"]) - delta
				if float(p["anim_t"]) <= 0.0:
					p["anim_t"] = 6.0
					h.play(["idle_neutral_01", "idle_look_around_01", "gestic_talk_neutral_01", "idle_neutral_02"][_rng.randi() % 4], 1.0, _rng.randf() * 3.0)
				if float(p["wait"]) <= 0.0:
					p["target"] = _random_point(a, pos)
			elif to.length() < 0.3:
				p["wait"] = _rng.randf_range(2.0, 9.0)
				p["anim_t"] = 0.0
			else:
				var sp: float = p["speed"]
				var step := to.normalized() * minf(sp * delta, to.length())
				pos += step
				h.position = Vector3(pos.x, _ground(pos), pos.y)
				h.play("walk_neutral_01" if sp < 1.25 else "walk_fast_01", clampf(sp / maxf(h.walk_speed("walk_neutral_01"), 0.1), 0.7, 1.6))
				h.face(Vector3(step.x, 0, step.y), delta, 6.0)
