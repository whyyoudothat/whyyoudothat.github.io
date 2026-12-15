extends SceneTree
## Bewegungs-Test (headless): drückt Tasten im echten Spiel und misst das Gefühl.
## Anlaufen, Abbremsen, Sprinten, Springen, Landen, Schritte, Dixi-Tür, Kamera von hinten.
##   godot --headless -s res://tools/move_test.gd

var _fails: int = 0
var _t: float = 0.0
var _phase: String = "start"
var _phase_t: float = 0.0
var _fps: Node3D
var _world: RefCounted
var _started: bool = false
var _last_pos := Vector2.ZERO
var _samples: Array[float] = []
var _max_h: float = 0.0
var _ground0: float = 0.0
var _land_t: float = -1.0
var _steps0: float = 0.0
var _door: Node3D
var _door_max: float = 0.0
var _door_shut: bool = false
var _max_frame_ms: float = 0.0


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
	_samples.clear()


func _key(action: String, on: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = on
	Input.parse_input_event(ev)
	if on:
		Input.action_press(action)
	else:
		Input.action_release(action)


func _process(delta: float) -> bool:
	_t += delta
	_phase_t += delta
	_max_frame_ms = maxf(_max_frame_ms, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0) if _t > 3.0 else 0.0
	if not _started:
		_started = true
		var game: Node = root.get_node("/root/Game")
		game.set_meta("no_story", true)
		game.set_meta("test_look", true)
		game.call("new_game")
		return false
	if _fps == null:
		if current_scene != null and current_scene.name == "GameScene" and _t > 1.5:
			_fps = current_scene.get("fps")
			_world = current_scene.get("world")
			_last_pos = _world.get("player").get("pos")
			_go("walk")
			_key("move_up", true)
		return _t > 30.0
	var p: Object = _world.get("player")
	var pos: Vector2 = p.get("pos")
	var spd := (pos - _last_pos).length() / 100.0 / maxf(delta, 0.0001)
	_last_pos = pos
	var base: float = float(_world.call("mod", "move_speed")) / 100.0
	match _phase:
		"walk":
			_samples.append(spd)
			if _phase_t > 1.6:
				var t90 := -1.0
				for i in _samples.size():
					if _samples[i] > base * 0.9:
						t90 = i * delta
						break
				print("    Gehen: Endtempo %.2f m/s (Soll %.2f), 90 %% nach %.2f s" % [_samples[-1], base, t90])
				_check(absf(_samples[-1] - base) < 0.25, "Gehtempo erreicht")
				_check(t90 > 0.1 and t90 < 0.55, "weiches, aber zügiges Anlaufen (0,1–0,55 s)")
				_key("move_up", false)
				_go("stop")
		"stop":
			if spd < 0.05 and _samples.is_empty():
				_samples.append(_phase_t)
			if _phase_t > 0.8:
				var t := _samples[0] if not _samples.is_empty() else 9.0
				print("    Stehen nach %.2f s" % t)
				_check(t < 0.45, "Abbremsen unter 0,45 s")
				_key("sprint", true)
				_key("move_up", true)
				_go("sprint")
		"sprint":
			_samples.append(spd)
			if _phase_t > 1.8:
				print("    Sprint: %.2f m/s" % _samples[-1])
				_check(_samples[-1] > base * 1.5, "Sprinten ist schneller")
				_key("sprint", false)
				_key("move_up", false)
				_go("pause")
		"pause":
			if _phase_t > 0.8:
				_ground0 = _floor(pos)
				_steps0 = _fps.get("_step_phase")
				_max_h = 0.0
				_land_t = -1.0
				_key("jump", true)
				_go("jump")
		"jump":
			if _phase_t > 0.05:
				_key("jump", false)
			var h: float = float(_fps.get("_foot_y")) - _floor(pos)
			_max_h = maxf(_max_h, h)
			if _land_t < 0.0 and _phase_t > 0.1 and not bool(_fps.get("_air")):
				_land_t = _phase_t
			if _phase_t > 1.4:
				print("    Sprung: %.2f m hoch, Landung nach %.2f s" % [_max_h, _land_t])
				_check(_max_h > 0.5 and _max_h < 0.7, "Sprunghöhe 0,5–0,7 m")
				_check(_land_t > 0.45 and _land_t < 0.9, "Flugzeit 0,45–0,9 s")
				_go("steps")
				_key("move_up", true)
		"steps":
			if _phase_t > 3.0:
				_key("move_up", false)
				var steps: float = (float(_fps.get("_step_phase")) - _steps0) / PI
				print("    Schritte in 3 s Gehen: %.1f" % steps)
				_check(steps > 8.0 and steps < 14.0, "Schritt-Takt passt zum Tempo (~1,8 Hz)")
				print("    Boden hier: %s" % _kind(pos))
				_go("door")
		"door":
			if _door == null:
				var w3d: Node = current_scene.get("world3d")
				var best := 1e9
				for n: Node3D in w3d.get("dixi_nodes"):
					var dx: Object = n.get("dixi")
					var dp: Vector2 = dx.get("pos")
					if dx.get("occupant") == null and dp.distance_to(pos) < best:
						best = dp.distance_to(pos)
						_door = n
				if _door == null:
					return false  # alle Klos besetzt: kurz warten
				_phase_t = 0.0
				_door.call("player_door", "press")
			if _phase_t > 0.1 and not _door.has_meta("tapped"):
				_door.set_meta("tapped", true)
				_door.call("player_door", "release_tap")
			var occ: Variant = (_door.get("dixi") as Object).get("occupant")
			if occ != null and _door_max < deg_to_rad(95.0):
				# ein Gast war schneller: neues Klo suchen
				_door.remove_meta("tapped")
				_door = null
				_door_max = 0.0
				return false
			_door_max = maxf(_door_max, float(_door.get("door_ang")))
			if _door_max > deg_to_rad(95.0) and float(_door.get("door_ang")) < 0.02:
				_door_shut = true
			if _phase_t > 4.0:
				print("    Tür: max %.0f°, jetzt %.0f°" % [rad_to_deg(_door_max), rad_to_deg(float(_door.get("door_ang")))])
				_check(_door_max > deg_to_rad(95.0), "Tür fliegt beim Antippen auf")
				_check(_door_shut, "Feder knallt die Tür wieder zu")
				_fps.call("set_third_person", true)
				_go("third")
		"third":
			if _phase_t > 1.5:
				var head := Vector3(pos.x / 100.0, float(_fps.get("_foot_vis")) + 1.6, pos.y / 100.0)
				var cam: Camera3D = _fps.get("camera")
				var d := cam.global_position.distance_to(head)
				print("    Kamera hinten: %.2f m vom Kopf" % d)
				_check(d > 1.5 and d < 4.5, "Kamera von hinten mit Abstand")
				_fps.call("set_third_person", false)
				print("    längster Frame (Skripte): %.1f ms" % _max_frame_ms)
				print("Bewegungs-Test: %d Fehler" % _fails)
				return true
	return false


func _floor(pos: Vector2) -> float:
	return float(load("res://scripts/world3d/surface.gd").call("floor_at", pos / 100.0))


func _kind(pos: Vector2) -> String:
	return str(load("res://scripts/world3d/surface.gd").call("kind_at", pos / 100.0))
