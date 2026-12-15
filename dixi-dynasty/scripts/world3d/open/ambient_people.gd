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
## Altherren-Kick im Stadion: ein Ball, der zwischen den Spielern hin und her geht
var _ball: MeshInstance3D
var _ball_pos := Vector2(-190, 192)
var _ball_vel := Vector2.ZERO
var _kick_cd: float = 0.0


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
		{"rect": Rect2(-216, 177, 52, 30), "count": 8, "mode": "kick"},
	]
	for a: Dictionary in Places3D.PEOPLE_AREAS:
		areas.append(a.duplicate())
	for a in areas:
		a["people"] = []
	_ball = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.11
	sm.height = 0.22
	sm.radial_segments = 16
	sm.rings = 8
	_ball.mesh = sm
	var bm := StandardMaterial3D.new()
	bm.albedo_color = Color(0.95, 0.95, 0.93)
	bm.roughness = 0.45
	_ball.material_override = bm
	_ball.visible = false
	add_child(_ball)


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
		if a["mode"] == "kick":
			_ball.visible = not people.is_empty()
			if _ball.visible:
				_update_ball(a, people, delta)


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
	# Zuschauer und Arbeiter legen gleich los, Spaziergänger stehen erst kurz
	p["anim_t"] = _rng.randf() * (1.5 if mode in ["crowd", "stands", "work"] else 10.0)
	p["home"] = Vector2(_rng.randf_range(-9, 9), _rng.randf_range(-6, 6))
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
	if _ground(q) < WorldLayout.WATER_Y + 0.15:
		return false  # nicht durch Teiche laufen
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
		"kick":
			_update_kicker(a, p, h, delta)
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


## Der Spieler, der dem Ball am nächsten ist, läuft hin; die anderen halten ihren
## Abstand (jeder hat einen eigenen Versatz zum Ball). Nach einem Tor wird gejubelt.
func _update_kicker(a: Dictionary, p: Dictionary, h: Human3D, delta: float) -> void:
	var r: Rect2 = a["rect"]
	var pos := Vector2(h.position.x, h.position.z)
	if float(p.get("cheer", 0.0)) > 0.0:
		p["cheer"] = float(p["cheer"]) - delta
		h.play("cheer_01")
		return
	if float(p["anim_t"]) <= 0.0:
		p["anim_t"] = _rng.randf_range(4.0, 9.0)
		p["home"] = Vector2(_rng.randf_range(-10, 10), _rng.randf_range(-7, 7))
	var home: Vector2 = p["home"]
	var t := _ball_pos if p.get("chase", false) else (_ball_pos + home).clamp(r.position, r.end)
	var to := t - pos
	if to.length() > (0.35 if p.get("chase", false) else 1.2):
		var sp := float(p["speed"]) * (1.75 if p.get("chase", false) else 1.2)
		pos += to.normalized() * minf(sp * delta, to.length())
		h.position = Vector3(pos.x, _ground(pos), pos.y)
		var anim := "walk_fast_01" if sp > 1.5 else "walk_neutral_01"
		h.play(anim, clampf(sp / maxf(h.walk_speed(anim), 0.1), 0.8, 1.8))
		h.face(Vector3(to.x, 0, to.y), delta, 7.0)
	else:
		h.play("idle_neutral_01")
		var b := _ball_pos - pos
		h.face(Vector3(b.x, 0, b.y), delta, 4.0)


func _update_ball(a: Dictionary, people: Array, delta: float) -> void:
	var r: Rect2 = a["rect"]
	var c: Vector3 = Sites3D.STADIUM_C
	_kick_cd -= delta
	_ball_vel *= exp(-0.8 * delta)
	_ball_pos += _ball_vel * delta
	# Tor? (Torlinie bei ±32 m, Pfosten bei ±3,66 m)
	if absf(_ball_pos.x - c.x) > 31.5 and absf(_ball_pos.y - c.z) < 3.4:
		for p: Dictionary in people:
			p["cheer"] = _rng.randf_range(2.5, 4.0)
		Audio.play_at("horn", Vector3(_ball_pos.x, 1.0, _ball_pos.y), self, -8.0, 0.1, 10.0, 120.0)
		_ball_pos = Vector2(c.x, c.z)
		_ball_vel = Vector2.ZERO
		_kick_cd = 3.0
	var lo := Vector2(c.x - 32.0, r.position.y)
	var hi := Vector2(c.x + 32.0, r.end.y)
	if _ball_pos.x < lo.x or _ball_pos.x > hi.x:
		_ball_vel.x = -_ball_vel.x * 0.5
	if _ball_pos.y < lo.y or _ball_pos.y > hi.y:
		_ball_vel.y = -_ball_vel.y * 0.5
	_ball_pos = _ball_pos.clamp(lo, hi)
	# Nächster Spieler jagt den Ball und spielt ab, sobald er dran ist
	var best: Dictionary = {}
	var best_d := INF
	for p: Dictionary in people:
		p["chase"] = false
		var n: Node3D = p["node"]
		var d := Vector2(n.position.x, n.position.z).distance_to(_ball_pos)
		if d < best_d:
			best_d = d
			best = p
	if best.is_empty():
		return
	best["chase"] = true
	if _kick_cd <= 0.0 and best_d < 0.55 and float(best.get("cheer", 0.0)) <= 0.0:
		var dir := Vector2.ZERO
		if _rng.randf() < 0.25:
			# Torschuss aufs nähere Tor, mit Streuung
			var gx := c.x + (32.5 if _ball_pos.x > c.x else -32.5)
			dir = Vector2(gx, c.z + _rng.randf_range(-5.0, 5.0)) - _ball_pos
		else:
			var other: Dictionary = people[_rng.randi() % people.size()]
			var on: Node3D = other["node"]
			dir = Vector2(on.position.x, on.position.z) - _ball_pos
			if dir.length() < 3.0:
				dir = Vector2.from_angle(_rng.randf() * TAU) * 8.0
		_ball_vel = dir.normalized() * clampf(dir.length() * 0.9, 5.0, 11.0)
		_kick_cd = 1.0
		(best["node"] as Human3D).play("idle_neutral_01")
		Audio.play_at("thud", Vector3(_ball_pos.x, 0.2, _ball_pos.y), self, -10.0, 0.15, 6.0, 60.0)
	var y := _ground(_ball_pos) + 0.11
	_ball.position = Vector3(_ball_pos.x, y, _ball_pos.y)
	if _ball_vel.length() > 0.05:
		var axis := Vector3(_ball_vel.y, 0, -_ball_vel.x).normalized()
		_ball.rotate(axis, _ball_vel.length() * delta / 0.11)
