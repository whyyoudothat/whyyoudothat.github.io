class_name FunEvents
extends Node3D
## Kleine Späße in der Welt: Klopapierrollen, die der Wind über die Wiese rollt,
## und der Geräuschteppich (Festlärm) an den belebten Orten.

var env: FestivalEnv
var _rolls: Array[Dictionary] = []
var _next_roll: float = 8.0
var _next_bird: float = 3.0
var _rng := RandomNumberGenerator.new()
var _paper: StandardMaterial3D
var _core: StandardMaterial3D


func setup(p_env: FestivalEnv) -> void:
	env = p_env
	_rng.randomize()
	_paper = StandardMaterial3D.new()
	_paper.albedo_color = Color(0.96, 0.96, 0.93)
	_paper.roughness = 0.9
	_paper.cull_mode = BaseMaterial3D.CULL_DISABLED
	_core = StandardMaterial3D.new()
	_core.albedo_color = Color(0.6, 0.48, 0.33)
	# Festlärm: Wiese und Festivalbühne
	for spot: Array in [[Vector3(7, 2, 0), 9.0, -8.0], [Vector3(191, 3, 160), 16.0, -4.0], [Vector3(-190, 8, 192), 14.0, -12.0]]:
		var p := AudioStreamPlayer3D.new()
		p.stream = Audio.loop_stream("crowd")
		p.bus = &"SFX"
		p.unit_size = spot[1]
		p.volume_db = spot[2]
		p.max_distance = 160.0
		p.position = spot[0]
		add_child(p)
		p.play(_rng.randf() * 3.0)
	# Die Band spielt (hört man schon von Weitem dumpf über die Wiese)
	var band := AudioStreamPlayer3D.new()
	band.stream = Audio.loop_stream("concert")
	band.bus = &"SFX"
	band.unit_size = 22.0
	band.volume_db = -7.0
	band.max_distance = 280.0
	band.position = Vector3(191, 6, 180)
	add_child(band)
	band.play()


func _process(delta: float) -> void:
	_birds(delta)
	_next_roll -= delta
	if _next_roll <= 0.0:
		_next_roll = _rng.randf_range(25.0, 60.0)
		_spawn_roll()
	for r: Dictionary in _rolls.duplicate():
		var n: Node3D = r["node"]
		var t: float = float(r["t"]) + delta
		r["t"] = t
		var dir: Vector2 = r["dir"]
		var sp: float = float(r["speed"]) * (0.7 + 0.5 * sin(t * 1.3))
		var pos: Vector2 = r["pos"] + dir * sp * delta
		if _blocked(pos):
			# hängt an einem Hindernis fest und flattert nur noch
			r["speed"] = 0.0
			pos = r["pos"]
		r["pos"] = pos
		var y := env.ow.height_at(pos.x, pos.y) + 0.055 + absf(sin(t * 3.1)) * 0.05
		n.position = Vector3(pos.x, y, pos.y)
		n.rotation.y = atan2(dir.x, dir.y)
		(n.get_node("roll") as Node3D).rotation.x += sp * delta / 0.055
		# Papierfahne wird länger
		var tail: MeshInstance3D = n.get_node("tail")
		var len_m := minf(t * 0.35, 3.5)
		tail.scale = Vector3(1, 1, len_m)
		tail.position = Vector3(0, -0.05, -len_m * 0.5)
		if t > float(r["life"]):
			n.queue_free()
			_rolls.erase(r)


## Vögel zwitschern draußen in der Landschaft (nicht mitten im Festlärm).
func _birds(delta: float) -> void:
	_next_bird -= delta
	if _next_bird > 0.0:
		return
	_next_bird = _rng.randf_range(3.0, 10.0)
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var c := cam.global_position
	for loud: Vector3 in [Vector3(7, 0, 0), Vector3(191, 0, 170), Vector3(-190, 0, 192)]:
		if Vector2(c.x - loud.x, c.z - loud.z).length() < 45.0:
			return
	var a := _rng.randf() * TAU
	var at := c + Vector3(cos(a), 0, sin(a)) * _rng.randf_range(12.0, 30.0)
	at.y = env.ow.height_at(at.x, at.z) + _rng.randf_range(4.0, 9.0)
	var id: String = ["bird", "bird2", "bird3"][_rng.randi() % 3]
	Audio.play_at(id, at, self, -12.0, 0.15, 14.0, 90.0)


func _blocked(q: Vector2) -> bool:
	if env.ow.height_at(q.x, q.y) < WorldLayout.WATER_Y + 0.1:
		return true
	for o: Array in env.obstacles_near(q):
		if q.distance_to(o[0]) < float(o[1]) + 0.1:
			return true
	return false


func _spawn_roll() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var c := Vector2(cam.global_position.x, cam.global_position.z)
	var dir := Vector2.from_angle(_rng.randf() * TAU)
	var start := c - dir * 18.0 + Vector2(-dir.y, dir.x) * _rng.randf_range(-6.0, 6.0)
	var n := Node3D.new()
	add_child(n)
	var roll := Node3D.new()
	roll.name = "roll"
	n.add_child(roll)
	var cyl := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.055
	cm.bottom_radius = 0.055
	cm.height = 0.1
	cm.radial_segments = 14
	cyl.mesh = cm
	cyl.material_override = _paper
	cyl.rotation.z = PI / 2.0
	roll.add_child(cyl)
	var core := MeshInstance3D.new()
	var corem := CylinderMesh.new()
	corem.top_radius = 0.02
	corem.bottom_radius = 0.02
	corem.height = 0.102
	core.mesh = corem
	core.material_override = _core
	core.rotation.z = PI / 2.0
	roll.add_child(core)
	var tail := MeshInstance3D.new()
	tail.name = "tail"
	var q := QuadMesh.new()
	q.size = Vector2(0.1, 1.0)
	q.orientation = PlaneMesh.FACE_Y
	tail.mesh = q
	tail.material_override = _paper
	n.add_child(tail)
	_rolls.append({"node": n, "pos": start, "dir": dir, "speed": _rng.randf_range(1.2, 2.4), "t": 0.0, "life": 30.0})
