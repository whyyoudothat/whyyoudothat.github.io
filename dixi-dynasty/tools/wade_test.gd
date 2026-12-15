extends SceneTree
## Waten-Test (headless): vom Badestrand ins Wasser laufen. Man kommt knietief
## hinein, wird langsamer und geht nie tiefer als erlaubt.
##   godot --headless -s res://tools/wade_test.gd

var _fails: int = 0
var _t: float = 0.0
var _phase_t: float = 0.0
var _scene: Node
var _started: bool = false
var _max_depth: float = 0.0
var _land_speed: float = 0.0
var _water_speed: float = 99.0
var _last := Vector2.INF


func _initialize() -> void:
	for p: String in [SaveSystem.SAVE_PATH, SaveSystem.TMP_PATH, SaveSystem.BACKUP_PATH]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


func _check(ok: bool, what: String) -> void:
	print(("  ok    " if ok else "  FEHLER ") + what)
	if not ok:
		_fails += 1


func _floor(p: Vector2) -> float:
	return float(_scene.get("world3d").get("env").get("ow").call("height_at", p.x, p.y))


func _process(delta: float) -> bool:
	_t += delta
	if not _started:
		_started = true
		var game: Node = root.get_node("/root/Game")
		game.set_meta("no_story", true)
		game.set_meta("test_look", true)
		game.call("new_game")
		return false
	if _scene == null:
		if current_scene != null and current_scene.name == "GameScene" and _t > 1.5:
			_scene = current_scene
			# Strand suchen: Punkt am See, von dem aus es ins Wasser geht
			var beach := Vector2(-90.0, -405.0)
			var best_dir := Vector2.ZERO
			var best_drop := 0.0
			for k in 16:
				var d := Vector2(sin(TAU * k / 16.0), cos(TAU * k / 16.0))
				var drop := _floor(beach) - _floor(beach + d * 14.0)
				if drop > best_drop:
					best_drop = drop
					best_dir = d
			if best_dir == Vector2.ZERO:
				print("  kein Ufer gefunden")
				return true
			var start := beach
			# bis kurz vor die Wasserkante
			for i in 40:
				if _floor(start + best_dir * 0.5) < WorldLayout.WATER_Y + 0.3:
					break
				start += best_dir * 0.5
			start -= best_dir * 4.0
			var p: Object = _scene.get("world").get("player")
			p.set("pos", start * 100.0)
			p.set("target_pos", start * 100.0)
			var fps: Object = _scene.get("fps")
			fps.set("yaw", atan2(-best_dir.x, -best_dir.y))
			fps.set("pitch", 0.0)
			Input.action_press("move_up")
			_phase_t = 0.0
		return _t > 30.0
	_phase_t += delta
	var pm: Vector2 = (_scene.get("world").get("player").get("pos") as Vector2) / 100.0
	var depth := maxf(0.0, WorldLayout.WATER_Y - _floor(pm))
	if _last.is_finite():
		var spd := pm.distance_to(_last) / maxf(delta, 0.0001)
		if _phase_t > 0.8 and _phase_t < 1.4 and depth <= 0.0:
			_land_speed = maxf(_land_speed, spd)
		if depth > 0.4 and spd > 0.05:
			_water_speed = minf(_water_speed, spd)
	_last = pm
	_max_depth = maxf(_max_depth, depth)
	if _phase_t > 9.0:
		Input.action_release("move_up")
		_check(_max_depth > 0.25, "man kommt ins Wasser (%.2f m tief)" % _max_depth)
		_check(_max_depth < 0.66, "aber nicht tiefer als knietief (%.2f m)" % _max_depth)
		if _water_speed < 99.0 and _land_speed > 0.0:
			_check(_water_speed < _land_speed * 0.8, "im Wasser langsamer (%.1f statt %.1f m/s)" % [_water_speed, _land_speed])
		print("wade_test fertig, Fehler: %d" % _fails)
		return true
	return _t > 40.0
