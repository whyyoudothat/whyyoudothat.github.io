extends SceneTree
## Ruckel-Test (headless): Die Spielfigur fährt mit Transporter-Tempo über die
## Karte (Festwiese, Kirmes, Weinfest, Bauernhof, Badesee) und misst jeden
## Frame. Findet Spitzen durch Nachladen, Aufbauen oder teure Skripte.
## Die Grafikkarte zählt hier nicht mit (headless), nur die Arbeit der CPU.
##   godot --headless -s res://tools/hitch_test.gd

const SPEED := 22.0  ## m/s, etwa 80 km/h
const WARMUP := 6.0  ## s nach dem Start nicht werten (Laden, Vorladen)
const LIMIT_MS := 25.0  ## so lang darf ein einzelner Frame höchstens dauern
const ROUTE: Array[Vector2] = [
	Vector2(12, 10), Vector2(48, 64), Vector2(140, 200), Vector2(232, 318),
	Vector2(60, 150), Vector2(-120, 60), Vector2(-275, 40), Vector2(-200, -200),
	Vector2(-90, -405), Vector2(0, 0),
]

var _fails: int = 0
var _t: float = 0.0
var _scene: Node
var _started: bool = false
var _dist: float = 0.0  ## gefahrene Strecke (m)
var _last_us: int = 0
var _times: Array[float] = []
var _spikes: Array[String] = []
var _done: bool = false


func _initialize() -> void:
	for p: String in [SaveSystem.SAVE_PATH, SaveSystem.TMP_PATH, SaveSystem.BACKUP_PATH]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


func _check(ok: bool, what: String) -> void:
	print(("  ok    " if ok else "  FEHLER ") + what)
	if not ok:
		_fails += 1


func _process(delta: float) -> bool:
	_t += delta
	var now := Time.get_ticks_usec()
	var frame_ms := float(now - _last_us) / 1000.0 if _last_us > 0 else 0.0
	_last_us = now
	if not _started:
		_started = true
		var game: Node = root.get_node("/root/Game")
		game.set_meta("no_story", true)
		game.call("new_game")
		return false
	if _scene == null:
		if current_scene != null and current_scene.name == "GameScene" and _t > 1.0:
			_scene = current_scene
			_t = 0.0
		return false
	if _done:
		return true
	var p: Object = _scene.get("world").get("player")
	var pos: Vector2 = (p.get("pos") as Vector2) / 100.0
	if _t > 2.0:
		# entlang der Strecke fahren; die Stelle folgt nur aus der gefahrenen
		# Strecke, damit Zäune und Häuser die Figur nicht aufhalten
		_dist += SPEED * delta
		var at := _route_point(_dist)
		if not at.is_finite():
			_finish()
			return false
		pos = at
		p.set("pos", pos * 100.0)
		p.set("target_pos", pos * 100.0)
	if _t > WARMUP and frame_ms > 0.0:
		_times.append(frame_ms)
		if frame_ms > LIMIT_MS:
			_spikes.append("%.1f ms bei (%.0f, %.0f), t=%.1f s" % [frame_ms, pos.x, pos.y, _t])
	return false


## Punkt nach d Metern auf der Strecke, INF am Ende.
func _route_point(d: float) -> Vector2:
	var left := d
	for i in ROUTE.size() - 1:
		var seg := ROUTE[i + 1] - ROUTE[i]
		if left <= seg.length():
			return ROUTE[i] + seg.normalized() * left
		left -= seg.length()
	return Vector2.INF


func _finish() -> void:
	_done = true
	var sorted := _times.duplicate()
	sorted.sort()
	var n := sorted.size()
	var total := 0.0
	for v: float in sorted:
		total += v
	var avg := total / maxf(float(n), 1.0)
	var p99: float = sorted[int(n * 0.99)] if n > 0 else 0.0
	var worst: float = sorted[n - 1] if n > 0 else 0.0
	print("Frames: %d, Schnitt %.2f ms, 99 %% unter %.2f ms, längster %.2f ms" % [n, avg, p99, worst])
	for s in _spikes.slice(0, 10):
		print("  Spitze: " + s)
	_check(n > 200, "Strecke gefahren (%d Frames)" % n)
	_check(_spikes.size() <= 2, "höchstens 2 Frames über %.0f ms (%d)" % [LIMIT_MS, _spikes.size()])
	_check(worst < 60.0, "kein Frame über 60 ms (%.1f ms)" % worst)
	print("hitch_test fertig, Fehler: %d" % _fails)
	quit(1 if _fails > 0 else 0)
