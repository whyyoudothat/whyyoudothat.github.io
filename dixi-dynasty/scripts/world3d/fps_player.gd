class_name FpsPlayer
extends Node3D
## Ich-Perspektive: Kamera in den Augen der Spielfigur, Maus zum Umschauen, WASD zum Laufen.
## Die Bewegung selbst rechnet weiter die Spiel-Logik (World); hier wird nur übersetzt
## und die Kamera samt Händen, Beinen und Effekten gezeigt.

const REACH_M := 2.4
const LOOK_LIMIT := 1.45

var world: World
var world3d: FestWorld
var camera: Camera3D
var view_model: ViewModel
## false, solange die Maus frei ist (Shop offen, Menü)
var look_enabled: bool = true
## Das Dixi im Fadenkreuz (in Reichweite) oder null.
var target: Dixi3D = null
var sensitivity: float = 0.0024
var yaw: float = 0.0
var pitch: float = -0.08
var _bob: float = 0.0
var _ground_y: float = 0.0
var _last_dry := Vector2.INF
var _shake: float = 0.0
var _fall: float = 0.0
var _sick: float = 0.0
var _smoke_timer: float = 0.0
var _clean_input: bool = false
var _was_inside: bool = false
## Wasserstrahl des Hochdruckreinigers (dünne Fäden) und Sprühnebel am Aufprall
var _jet: CPUParticles3D
var _mist_timer: float = 0.0


func setup(p_world: World, p_world3d: FestWorld, ui_parent: Node) -> void:
	world = p_world
	world3d = p_world3d
	world.player_reach = REACH_M * Space.PX_PER_M
	camera = Camera3D.new()
	camera.fov = 72.0
	camera.near = 0.05
	camera.far = 400.0
	add_child(camera)
	camera.make_current()
	view_model = ViewModel.new()
	ui_parent.add_child(view_model)
	view_model.setup(world)
	world3d.player_effect.connect(_on_effect)
	_make_jet()
	# Blick zu den Dixis
	var to := Space.to3(world.dixis[1].door_pos()) - Space.to3(world.player.pos) if world.dixis.size() > 1 else Vector3.FORWARD
	yaw = atan2(-to.x, -to.z)
	_update_camera(0.0)


func _unhandled_input(event: InputEvent) -> void:
	if not look_enabled:
		return
	if event is InputEventMouseMotion:
		var m := event as InputEventMouseMotion
		yaw -= m.relative.x * sensitivity
		pitch = clampf(pitch - m.relative.y * sensitivity, -LOOK_LIMIT, LOOK_LIMIT)
		view_model.sway(m.relative)


## Bewegungs- und Putz-Eingaben an die Spiel-Logik geben (vor world.tick).
func feed_input(clean_held: bool) -> void:
	_clean_input = clean_held
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down") if look_enabled else Vector2.ZERO
	var fwd := Vector3(-sin(yaw), 0, -cos(yaw))
	var right := Vector3(cos(yaw), 0, -sin(yaw))
	var dir := right * v.x + fwd * -v.y
	world.input_move = Vector2(dir.x, dir.z)
	target = _find_target()
	var p := world.player
	if clean_held and target != null and v.length_squared() < 0.01:
		if p.task != Actor.Task.CLEAN or p.task_dixi != target.dixi:
			world.player_clean_at(target.dixi)
		world.input_hold = true
	else:
		world.input_hold = false
		if p.task == Actor.Task.CLEAN and (target == null or p.task_dixi != target.dixi or not clean_held):
			world.player_stop_task()


func _find_target() -> Dixi3D:
	if camera == null:
		return null
	var from := camera.global_position
	var dir := -camera.global_transform.basis.z
	var hit := world3d.dixi_on_ray(from, dir, REACH_M + 0.6)
	if hit == null:
		return null
	if world.player.pos.distance_to(hit.dixi.door_pos()) > world.player_reach:
		return null
	return hit


## Nach world.tick: Hindernisse, Kamera, Hände.
func after_tick(delta: float) -> void:
	_push_out_of_obstacles()
	_update_camera(delta)
	var p := world.player
	var walking := p.state == Actor.State.WALKING and world.input_move.length_squared() > 0.01
	var tool_id := str(world.data.tools[world.state.tool_tier]["id"])
	view_model.update_view(delta, {
		"pitch": pitch,
		"walking": walking,
		"bob": _bob,
		"cleaning": p.state == Actor.State.WORKING,
		"tool": tool_id,
		"smoking": p.cig_active > 0.0 or p.state == Actor.State.SMOKING,
		"inside": p.state == Actor.State.IN_DIXI,
		"fallen": _fall,
		"stench": clampf(p.stench / world.data.num("stench", "max", 100.0), 0.0, 1.0),
		"mask": world.state.mask_tier,
		"sick": _sick,
		"boots": world.state.upgrade_level("rubber_boots") > 0,
		"target_text": _target_text(),
		"target_progress": _target_progress(),
	})
	var spraying := p.state == Actor.State.WORKING and target != null and tool_id in ["pressure_washer", "vacuum_truck"]
	if spraying:
		_spray(delta)
	elif _jet.emitting:
		_jet.emitting = false
	_smoke_timer -= delta
	if p.cig_active > 0.0 and _smoke_timer <= 0.0:
		_smoke_timer = 0.9
		# an der Glut der Kippe im Bild (siehe ViewModel)
		var vp := get_viewport().get_visible_rect().size
		world3d.burst(camera.project_position(vp * Vector2(0.37, 0.66), 0.45), "cig")


func _target_text() -> String:
	if target == null:
		return ""
	var d := target.dixi
	var st := d.stage()
	if d.occupant != null:
		return tr("HINT_CTX_OCCUPIED")
	if st == 0:
		return tr("STAGE_CLEAN")
	var info: Dictionary = world.data.stage(st)
	var reward: float = world.dixi_reward(d, st)
	var line := "%s  ·  %s" % [tr(str(info["name"])), Fmt.money(reward)]
	if world.player.state != Actor.State.WORKING:
		line += "\n" + tr("FPS_HOLD_TO_CLEAN")
	return line


func _target_progress() -> float:
	if target == null or target.dixi.stage() == 0:
		return 0.0
	var need := float(world.data.stage(target.dixi.stage())["clean_time"])
	return clampf(target.dixi.progress / maxf(need, 0.01), 0.0, 1.0)


func _push_out_of_obstacles() -> void:
	var p := world.player
	var m := p.pos / Space.PX_PER_M
	for o: Array in world3d.env.obstacles_near(m):
		var c: Vector2 = o[0]
		var r: float = float(o[1]) + 0.3
		var d := m - c
		if d.length() < r:
			m = c + (d.normalized() if d.length() > 0.001 else Vector2.DOWN) * r
	p.pos = world.bounds_clamp(m * Space.PX_PER_M)
	# Nicht in den See laufen: an der letzten trockenen Stelle stehen bleiben
	if Space.terrain != null and Space.ground(p.pos) < WorldLayout.WATER_Y + 0.15:
		if _last_dry.is_finite():
			p.pos = _last_dry
			p.target_pos = p.pos
	else:
		_last_dry = p.pos
	if p.state == Actor.State.WALKING and p.target_pos.distance_to(p.pos) > 60.0:
		p.target_pos = p.pos


func _update_camera(delta: float) -> void:
	var p := world.player
	var walking := p.state == Actor.State.WALKING and world.input_move.length_squared() > 0.01
	if walking:
		_bob += delta * 9.5
	else:
		_bob = lerpf(_bob, roundf(_bob / PI) * PI, minf(1.0, delta * 6.0))
	_shake = maxf(0.0, _shake - delta * 2.5)
	var falling := p.state == Actor.State.SLIPPING
	_fall = move_toward(_fall, 1.0 if falling else 0.0, delta * (5.0 if falling else 1.6))
	var puking := p.state == Actor.State.PUKING
	_sick = move_toward(_sick, 1.0 if puking else 0.0, delta * (3.0 if puking else 0.8))
	# Gelände: Augenhöhe folgt sanft dem Boden (Hügel, Böschungen)
	var gy := Space.ground(p.pos)
	_ground_y = gy if absf(_ground_y - gy) > 3.0 else lerpf(_ground_y, gy, minf(1.0, delta * 12.0))
	var eye := Space.to3(p.pos, Space.EYE_HEIGHT + _ground_y)
	var look_pitch := pitch
	var roll := 0.0
	var inside := p.state == Actor.State.IN_DIXI and p.inside_dixi != null
	if inside:
		# Drinnen sitzen, mit Blick auf die geschlossene Tür
		var d := p.inside_dixi
		eye = Space.to3(d.pos, 1.15) + Vector3(0, 0, -Dixi3D.D + 0.45)
		if not _was_inside:
			yaw = PI
			pitch = -0.15
	_was_inside = inside
	eye.y += sin(_bob * 2.0) * 0.035
	eye.x += cos(_bob) * 0.02 * cos(yaw)
	# Ausgerutscht: hinfallen, Blick in den Himmel
	var f := ease(_fall, -1.8)
	eye.y = lerpf(eye.y, 0.45 + _ground_y, f)
	look_pitch = lerpf(look_pitch, 0.95, f)
	roll = 0.35 * f
	# Kotzen: Kopf nach unten, zittern
	look_pitch = lerpf(look_pitch, -0.95, ease(_sick, -1.6) * 0.9)
	var shake := _shake + _sick * 0.25
	if shake > 0.0:
		var t := Time.get_ticks_msec() / 1000.0
		look_pitch += sin(t * 37.0) * 0.012 * shake
		roll += sin(t * 29.0) * 0.012 * shake
	camera.position = eye
	camera.rotation = Vector3(look_pitch, yaw, roll)


func _make_jet() -> void:
	_jet = CPUParticles3D.new()
	_jet.amount = 160
	_jet.lifetime = 0.2
	_jet.emitting = false
	_jet.spread = 1.4
	_jet.initial_velocity_min = 13.0
	_jet.initial_velocity_max = 16.0
	_jet.gravity = Vector3(0, -5.0, 0)
	_jet.particle_flag_align_y = true
	_jet.scale_amount_min = 0.6
	_jet.scale_amount_max = 1.3
	var streak := CapsuleMesh.new()
	streak.radius = 0.004
	streak.height = 0.24
	streak.radial_segments = 4
	streak.rings = 1
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.88, 0.94, 1.0, 0.42)
	streak.material = m
	_jet.mesh = streak
	world3d.add_child(_jet)


## Strahl von der Düse (unten rechts im Bild) zum Fadenkreuz, Nebel am Aufprall.
func _spray(delta: float) -> void:
	var vp := get_viewport().get_visible_rect().size
	var from := camera.project_position(vp * Vector2(0.6, 0.64), 0.55)
	var fwd := -camera.global_transform.basis.z
	var dist := REACH_M
	if fwd.z < -0.05:
		dist = clampf((target.global_position.z - camera.global_position.z) / fwd.z, 0.4, REACH_M + 0.6)
	var hit := camera.global_position + fwd * dist
	_jet.global_position = from
	_jet.direction = (hit - from).normalized()
	_jet.emitting = true
	_mist_timer -= delta
	if _mist_timer <= 0.0:
		_mist_timer = 0.07
		world3d.burst(hit - fwd * 0.05, "mist", -fwd)


func _on_effect(kind: String) -> void:
	match kind:
		"puke":
			_shake = 1.0
			var at := camera.global_position + Vector3(-sin(yaw), -0.3, -cos(yaw)) * 0.35
			get_tree().create_timer(0.5).timeout.connect(func() -> void:
				world3d.burst(at, "puke", Vector3(-sin(yaw), -0.6, -cos(yaw))))
		"slip":
			_shake = 0.6
		"smoke":
			_smoke_timer = 0.3
