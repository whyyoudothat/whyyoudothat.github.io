extends SceneTree
## Umstoß-Test (headless): Spielfigur läuft in eine Dose und einen Leitkegel,
## der Transporter fährt einen Kegel um. Prüft Wegrutschen, Kippen, Ruhe danach.
##   godot --headless -s res://tools/kick_test.gd

var _fails: int = 0
var _t: float = 0.0
var _phase: String = "start"
var _phase_t: float = 0.0
var _scene: Node
var _kick: Node3D
var _item: Object
var _from := Vector3.ZERO
var _started: bool = false
var _max_tilt: float = 0.0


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
	_max_tilt = 0.0


## Spielfigur 2 m vor das Ding stellen; sie läuft dann mit 5 m/s hindurch.
func _place_player(it: Object) -> void:
	var w: Object = _scene.get("world")
	var p: Object = w.get("player")
	var ip: Vector3 = it.get("pos")
	p.set("pos", Vector2(ip.x - 2.0, ip.z) * 100.0)
	p.set("target_pos", p.get("pos"))
	_kick.set("_last_player", Vector2.INF)


func _floor(p: Vector2) -> float:
	var env: Object = _scene.get("world3d").get("env")
	return float(env.get("ow").call("height_at", p.x, p.y))


func _walk(delta: float) -> void:
	var p: Object = _scene.get("world").get("player")
	p.set("pos", (p.get("pos") as Vector2) + Vector2(5.0 * delta * 100.0, 0.0))
	p.set("target_pos", p.get("pos"))


func _process(delta: float) -> bool:
	_t += delta
	_phase_t += delta
	if not _started:
		_started = true
		var game: Node = root.get_node("/root/Game")
		game.set_meta("no_story", true)
		game.call("new_game")
		return false
	if _kick == null:
		if current_scene != null and current_scene.name == "GameScene" and _t > 1.5:
			_scene = current_scene
			_kick = _scene.get("world3d").get("env").get("kick")
			var n: int = (_kick.get("items") as Array).size()
			_check(n > 20, "Dinge zum Umstoßen verteilt (%d)" % n)
			# freie Stelle für eigene Test-Dinge
			_item = _kick.call("spawn", "can", Vector2(-40.0, 60.0), 0.0)
			_from = _item.get("pos")
			_place_player(_item)
			_go("can")
		return _t > 30.0
	match _phase:
		"can":
			_max_tilt = maxf(_max_tilt, float(_item.get("tilt")))
			if _phase_t < 0.8:
				_walk(delta)
			# 7 s: eine weit gerollte Dose braucht etwas, bis sie liegt (plus 0,6 s Ruhe)
			if _phase_t > 7.0:
				var moved := Vector2((_item.get("pos") as Vector3).x - _from.x, (_item.get("pos") as Vector3).z - _from.z)
				_check(moved.x > 1.5 and moved.x < 14.0, "Dose fliegt beim Rennen ein paar Meter weg (%.2f m)" % moved.x)
				_check(_max_tilt > 1.0, "Dose kippt um (%.2f rad)" % _max_tilt)
				var v3: Vector3 = _item.get("vel")
				_check(not bool(_item.get("awake")), "Dose kommt zur Ruhe (Tempo %.2f m/s, Kippen %.2f rad/s, Höhe %.2f)" % [Vector2(v3.x, v3.z).length(), float(_item.get("tilt_v")), v3.y])
				_check((_item.get("pos") as Vector3).y > _floor(Vector2((_item.get("pos") as Vector3).x, (_item.get("pos") as Vector3).z)) - 0.05, "Dose liegt auf dem Boden, nicht darunter")
				_item = _kick.call("spawn", "cone", Vector2(-40.0, 66.0), 0.0)
				_from = _item.get("pos")
				_place_player(_item)
				_go("cone_slow")
		"cone_slow":
			# langsam anschubsen: Kegel wackelt, fällt aber nicht
			_max_tilt = maxf(_max_tilt, float(_item.get("tilt")))
			if _phase_t < 0.35:
				var p: Object = _scene.get("world").get("player")
				p.set("pos", (p.get("pos") as Vector2) + Vector2(1.2 * delta * 100.0, 0.0))
			if _phase_t > 2.5:
				_check(float(_item.get("tilt")) < 0.05, "Kegel bleibt bei leichtem Stoß stehen (%.2f rad, max %.2f)" % [float(_item.get("tilt")), _max_tilt])
				_place_player(_item)
				_go("cone")
		"cone":
			_max_tilt = maxf(_max_tilt, float(_item.get("tilt")))
			if _phase_t < 0.8:
				_walk(delta)
			if _phase_t > 3.0:
				_check(_max_tilt > 1.0, "Kegel fällt beim Rennen um (%.2f rad)" % _max_tilt)
				var van: Node3D = _scene.get("van")
				_item = _kick.call("spawn", "cone", Vector2(-40.0, 72.0), 0.0)
				_from = _item.get("pos")
				van.set("pos", Vector2(-48.0, 72.0))
				van.set("yaw", PI * 0.5)
				van.call("enter")
				van.set("_start_t", 0.0)
				van.set("vel", Vector2(10.0, 0.0))
				van.set("speed", 10.0)
				_go("van")
		"van":
			var van2: Node3D = _scene.get("van")
			van2.set("vel", Vector2(10.0, 0.0))
			if _phase_t > 1.6:
				var moved2 := Vector2((_item.get("pos") as Vector3).x - _from.x, (_item.get("pos") as Vector3).z - _from.z).length()
				_check(moved2 > 4.0, "Transporter schleudert den Kegel weg (%.1f m)" % moved2)
				_check((_item.get("pos") as Vector3).is_finite(), "keine kaputten Zahlen")
				van2.call("exit")
				_go("done")
		"done":
			print("kick_test fertig, Fehler: %d" % _fails)
			return true
	return _t > 40.0
