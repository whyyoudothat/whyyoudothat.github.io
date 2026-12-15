class_name Ambience
extends Node3D
## Der Geräusch-Teppich der Welt, damit es nie tot still ist:
## - Wind: im Freien und auf Hügeln lauter, im Wald leiser
## - Blätterrauschen und Waldklang, je mehr Bäume in der Nähe stehen
## - Dorf-Geräusche am Dorfplatz, Wellen am Seeufer, Baustellenlärm
## - leises Gemurmel an belebten Orten und ab und zu ein Lachen aus der Menge
## Alles wird weich überblendet, im Dixi und im Transporter gedämpft.

const VILLAGE := Vector2(-110, -68)
const CONSTRUCTION := Vector3(150, 3, -126)
## Belebte Orte mit leisem Gemurmel: [Position, Hörweite (unit_size), Lautstärke]
const MURMUR := [
	[Vector3(-110, 2.0, -68), 7.0, -15.0],  # Dorfplatz
	[Vector3(-96, 2.0, -48), 5.0, -19.0],  # vor dem Gasthaus
	[Vector3(312, 2.0, -252), 6.0, -16.0],  # Rastplatz
	[Vector3(-280, 2.0, -272), 6.0, -17.0],  # Hafen
	[Vector3(150, 2.0, -120), 4.0, -21.0],  # Bauarbeiter
	[Vector3(-14, 2.0, 12), 6.0, -16.0],  # Festwiese, Rand
	[Vector3(46, 2.0, 50), 8.0, -13.0],  # Kirmes, Budengasse
	[Vector3(-88, 1.0, -408), 6.0, -17.0],  # Badesee
	[Vector3(-26, 2.0, -400), 5.0, -19.0],  # Campingplatz
	[Vector3(232, 2.0, 308), 7.0, -15.0],  # Weinfest
	[Vector3(-276, 2.0, 52), 7.0, -15.0],  # Hoffest
]
## Grund-Klänge (überall hörbar, Lautstärke je nach Ort)
const BEDS := ["wind", "wind_trees", "leaves", "forest", "town", "lake"]
const TREE_CELL := 20.0
const MUTE_DB := -70.0

var env: FestivalEnv
var _beds: Dictionary = {}  ## id -> AudioStreamPlayer
var _target: Dictionary = {}  ## id -> Ziel-Lautstärke (dB)
var _sample_t: float = 0.0
var _laugh_t: float = 6.0
var _trees: Dictionary = {}  ## Vector2i -> Anzahl Bäume im 20-m-Feld
var _rng := RandomNumberGenerator.new()
## Messwerte (auch für Tests)
var tree_near: float = 0.0
var water_near: float = 0.0
var openness: float = 1.0


func setup(p_env: FestivalEnv) -> void:
	env = p_env
	_rng.randomize()
	for id: String in BEDS:
		var stream := Audio.loop_stream(id)
		if stream == null:
			continue
		var p := AudioStreamPlayer.new()
		p.stream = stream
		p.bus = &"SFX"
		p.volume_db = MUTE_DB
		add_child(p)
		p.play(_rng.randf() * maxf(0.0, stream.get_length() - 1.0))
		_beds[id] = p
		_target[id] = MUTE_DB
	# Gemurmel an belebten Orten (echte Aufnahme, leise und weich im Raum)
	for spot: Array in MURMUR:
		_spot("crowd", spot[0], spot[1], spot[2], 90.0)
	_spot("construction", CONSTRUCTION, 14.0, -7.0, 170.0)
	if env.ow != null and env.ow.trees != null:
		for t: Array in env.ow.trees.trunks:
			var c := _cell(t[0])
			_trees[c] = int(_trees.get(c, 0)) + 1


func _spot(id: String, at: Vector3, unit: float, vol: float, max_d: float) -> void:
	var stream := Audio.loop_stream(id)
	if stream == null:
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = stream
	p.bus = &"SFX"
	p.unit_size = unit
	p.volume_db = vol
	p.max_distance = max_d
	p.attenuation_filter_cutoff_hz = 3500.0
	p.position = at
	add_child(p)
	p.play(_rng.randf() * maxf(0.0, stream.get_length() - 1.0))


func _cell(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / TREE_CELL), floori(p.y / TREE_CELL))


func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var c := cam.global_position
	_sample_t -= delta
	if _sample_t <= 0.0:
		_sample_t = 0.4
		_measure(c)
	var k := 1.0 - exp(-1.6 * delta)
	for id: String in _beds:
		var p: AudioStreamPlayer = _beds[id]
		p.volume_db = lerpf(p.volume_db, float(_target[id]), k)
	_laughs(delta, c)


## Was ist um mich herum? Bäume, Wasser, Höhe, Dorf – daraus die Lautstärken.
func _measure(c: Vector3) -> void:
	var here := Vector2(c.x, c.z)
	# Bäume im Umkreis von etwa 30 m
	var n := 0
	var mid := _cell(here)
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			n += int(_trees.get(mid + Vector2i(dx, dz), 0))
	tree_near = clampf(float(n) / 14.0, 0.0, 1.0)
	# Wasser in der Nähe (Ring aus Messpunkten)
	var wet := 0
	var probes := 0
	for r: float in [10.0, 24.0, 40.0]:
		for i in 10:
			var a := TAU * float(i) / 10.0 + r
			var q := here + Vector2(cos(a), sin(a)) * r
			probes += 1
			if env.ow.height_at(q.x, q.y) < WorldLayout.WATER_Y + 0.05:
				wet += 1 if r > 30.0 else 2
	water_near = clampf(float(wet) / float(probes) * 1.6, 0.0, 1.0)
	var ground := env.ow.height_at(here.x, here.y)
	var hill := clampf((ground - 2.0) / 14.0, 0.0, 1.0)
	openness = clampf(1.0 - tree_near * 0.8, 0.0, 1.0)
	var town := clampf(1.0 - (here.distance_to(VILLAGE) - 28.0) / 60.0, 0.0, 1.0)
	_target["wind"] = lerpf(-34.0, -21.0, openness * 0.6 + hill * 0.4) - town * 6.0
	_target["wind_trees"] = lerpf(MUTE_DB, -17.0, sqrt(tree_near)) if tree_near > 0.03 else MUTE_DB
	_target["leaves"] = lerpf(-46.0, -26.0, tree_near) if tree_near > 0.1 else MUTE_DB
	_target["forest"] = lerpf(-38.0, -16.0, (tree_near - 0.4) / 0.6) if tree_near > 0.4 else MUTE_DB
	_target["town"] = lerpf(-44.0, -21.0, town) if town > 0.0 else MUTE_DB
	_target["lake"] = lerpf(-40.0, -14.0, water_near) if water_near > 0.02 else MUTE_DB
	# Im Dixi oder im Transporter hört man draußen nur gedämpft
	var muffle := 0.0
	var pl := env.world.player
	if pl.state == Actor.State.IN_DIXI:
		muffle = 11.0
	elif pl.driving:
		muffle = 7.0
	if muffle > 0.0:
		for id: String in _target:
			_target[id] = float(_target[id]) - muffle


## Ab und zu lacht jemand in einer Gruppe in der Nähe (nie direkt neben dir).
func _laughs(delta: float, c: Vector3) -> void:
	_laugh_t -= delta
	if _laugh_t > 0.0:
		return
	_laugh_t = _rng.randf_range(5.0, 13.0)
	var near: Array[Node3D] = []
	for n: Node in get_tree().get_nodes_in_group(&"human"):
		var h := n as Node3D
		if h == null or not h.is_visible_in_tree():
			continue
		var d := h.global_position.distance_to(c)
		if d > 6.0 and d < 32.0:
			near.append(h)
	if near.size() < 2:
		return
	var who: Node3D = near[_rng.randi() % near.size()]
	var female: bool = who.get("female") == true
	var id := "laugh_f" if female else "laugh_m"
	if not Audio.has_sound(id):
		return
	var head := who.global_position + Vector3(0, 1.6, 0)
	Audio.play_at(id, head, self, _rng.randf_range(-17.0, -10.0), 0.08, 5.0, 60.0)
