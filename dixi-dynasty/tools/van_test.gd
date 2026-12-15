extends SceneTree
## Transporter-Test (headless): Anlassen, Gas, Gänge, Lenken (Wanken),
## Handbremse (Driften), Bremsen (Nase taucht ein), Aufprall, Aussteigen.
##   godot --headless -s res://tools/van_test.gd

var _fails: int = 0
var _t: float = 0.0
var _phase: String = "start"
var _phase_t: float = 0.0
var _van: Node3D
var _scene: Node
var _started: bool = false
var _max: Dictionary = {}
var _max_frame_ms: float = 0.0
var _yaw0: float = 0.0


func _initialize() -> void:
	for p: String in [SaveSystem.SAVE_PATH, SaveSystem.TMP_PATH, SaveSystem.BACKUP_PATH]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


func _check(ok: bool, what: String) -> void:
	print(("  ok    " if ok else "  FEHLER ") + what)
	if not ok:
		_fails += 1


func _go(p: String) -> void:
	_phase = p
	_phase_t = 0.0
	_max.clear()


func _key(action: String, on: bool) -> void:
	if on:
		Input.action_press(action)
	else:
		Input.action_release(action)


func _track(k: String, v: float) -> void:
	_max[k] = maxf(float(_max.get(k, -INF)), v)


func _blocked(p: Vector2) -> bool:
	var w: Object = _scene.get("world")
	var env: Object = _scene.get("world3d").get("env")
	var ow: Object = env.get("ow")
	if (w.call("bounds_clamp", p * 100.0) as Vector2) / 100.0 != p:
		return true
	if float(ow.call("height_at", p.x, p.y)) < WorldLayout.WATER_Y + 0.6:
		return true
	for o: Array in env.call("obstacles_near", p):
		if (p - (o[0] as Vector2)).length() < float(o[1]) + 3.0:
			return true
	for dx: Object in w.get("dixis"):
		if (p - (dx.get("pos") as Vector2) / 100.0).length() < 4.0:
			return true
	return false


## Freie Strecke suchen: 75 m ohne Hindernis, Wasser oder Weltrand.
func _free_spot() -> void:
	for gx in range(-30, 31, 3):
		for gz in range(-30, 31, 3):
			var c := Vector2(gx * 10.0, gz * 10.0)
			for k in 8:
				var yaw := TAU * k / 8.0
				var dir := Vector2(sin(yaw), cos(yaw))
				var ok := true
				for i in 38:
					if _blocked(c + dir * float(i) * 2.0):
						ok = false
						break
				if ok:
					_van.set("pos", c)
					_van.set("yaw", yaw)
					print("  Strecke: ", c, " Richtung ", snappedf(yaw, 0.01))
					return
	print("  keine freie Strecke gefunden")


func _process(delta: float) -> bool:
	_t += delta
	_phase_t += delta
	if _t > 3.0:
		_max_frame_ms = maxf(_max_frame_ms, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
	if not _started:
		_started = true
		var game: Node = root.get_node("/root/Game")
		game.set_meta("no_story", true)
		game.set_meta("test_look", true)
		game.call("new_game")
		return false
	if _van == null:
		if current_scene != null and current_scene.name == "GameScene" and _t > 1.5:
			_scene = current_scene
			_van = _scene.get("van")
			_free_spot()
			_van.call("enter")
			_go("start")
		return _t > 30.0
	var spd: float = _van.get("speed")
	var vel: Vector2 = _van.get("vel")
	var yaw: float = _van.get("yaw")
	var fwd := Vector2(sin(yaw), cos(yaw))
	var lat := absf(vel.dot(Vector2(fwd.y, -fwd.x)))
	if is_nan(spd) or not vel.is_finite():
		_check(false, "Tempo ist NaN")
		return true
	match _phase:
		"start":
			_key("move_up", true)
			if _phase_t > 1.0:
				if bool(root.get_node("/root/Audio").call("has_sound", "car_start")):
					_check(spd < 0.2, "beim Anlassen fährt er noch nicht los (%.2f m/s)" % spd)
				_go("start2")
		"start2":
			if _phase_t > 0.6:
				_check(bool(_van.get("_engine_on")), "Motor läuft nach dem Anlassen")
				_go("accel")
		"accel":
			_track("gear", float(_van.get("_gear")))
			_track("pitch", -float(_van.get("_pitch")))
			if _phase_t > 4.0:
				_check(spd > 9.0, "Gas: nach 4 s %.1f m/s (soll > 9)" % spd)
				_check(float(_max["gear"]) >= 3.0, "Gänge schalten hoch (Gang %d)" % int(_max["gear"]))
				_check(float(_max["pitch"]) > 0.008, "Nase hebt sich beim Gasgeben (%.3f rad)" % float(_max["pitch"]))
				_key("move_left", true)
				_yaw0 = yaw
				_go("turn")
		"turn":
			_track("roll", float(_van.get("_roll")))
			if _phase_t > 1.2:
				var dyaw := wrapf(yaw - _yaw0, -PI, PI)
				_check(float(_max["roll"]) > 0.02, "Karosserie wankt in der Kurve nach außen (%.3f rad)" % float(_max["roll"]))
				_check(dyaw > 0.3, "Links lenken dreht nach links (%.2f rad)" % dyaw)
				_key("jump", true)
				_go("drift")
		"drift":
			_track("lat", lat)
			var skid: AudioStreamPlayer3D = _van.get("_skid")
			_track("skid", skid.volume_db if skid.playing else -80.0)
			if _phase_t > 1.0:
				_check(float(_max["lat"]) > 1.5, "Handbremse: Heck rutscht (quer %.1f m/s)" % float(_max["lat"]))
				if skid.stream != null:
					_check(float(_max["skid"]) > -30.0, "Reifen quietschen (%.0f dB)" % float(_max["skid"]))
				_key("jump", false)
				_key("move_left", false)
				_key("move_up", false)
				_key("move_down", true)
				_go("brake")
		"brake":
			_track("dip", float(_van.get("_pitch")))
			if spd < 0.5 or _phase_t > 4.0:
				_check(float(_max["dip"]) > 0.015, "Bremsen: Nase taucht ein (%.3f rad)" % float(_max["dip"]))
				_check(_phase_t < 3.5, "Bremsweg in %.1f s" % _phase_t)
				_key("move_down", false)
				_go("view")
		"view":
			_van.call("toggle_view")
			_check(bool(_van.get("cockpit")), "V schaltet auf Fahrersicht")
			_van.call("toggle_view")
			# mit 9 m/s auf ein Dixi zu
			var dixis: Array = _scene.get("world").get("dixis")
			if dixis.is_empty():
				_go("exit")
			else:
				var dpos: Vector2 = (dixis[0] as Object).get("pos") / 100.0 + Vector2(0, -0.58)
				_van.set("yaw", 0.0)
				_van.set("pos", dpos - Vector2(0, 5.0))
				_van.set("vel", Vector2(0, 9.0))
				_key("move_up", true)
				_go("wall")
		"wall":
			_track("back", -spd)
			if _phase_t > 1.5:
				_key("move_up", false)
				_check(float(_max["back"]) > 0.3, "Aufprall: Wagen prallt zurück (%.1f m/s)" % float(_max["back"]))
				var dpos: Vector2 = ((_scene.get("world").get("dixis") as Array)[0] as Object).get("pos") / 100.0 + Vector2(0, -0.58)
				var gap := (_van.get("pos") as Vector2).distance_to(dpos)
				_check(gap > 1.6, "steckt nicht im Dixi (Abstand %.2f m)" % gap)
				_go("exit")
		"exit":
			_van.call("exit")
			_check(not bool(_van.get("driving")), "Aussteigen")
			_check(_max_frame_ms < 60.0, "kein Ruckeln: längster Frame %.1f ms" % _max_frame_ms)
			_go("done")
		"done":
			if _phase_t > 1.5:
				print("van_test fertig, Fehler: %d" % _fails)
				return true
	return _t > 60.0
