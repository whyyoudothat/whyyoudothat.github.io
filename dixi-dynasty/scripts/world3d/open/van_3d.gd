class_name Van3D
extends Node3D
## Der Firmenwagen „Scheiß-Manfred": ein hoher Kastenwagen mit Kackhaufen-Logo.
## F = ein-/aussteigen, W/S = Gas/Bremse, A/D = lenken, Leertaste = Hupe.
## Fährt auf dem Gelände (Höhe + Neigung aus der Höhenkarte), prallt an Hindernissen ab.

const K = preload("res://scripts/world3d/open/build_kit.gd")
const LEN := 5.9
const WID := 2.02
const WHEELBASE := 3.66
const MAX_SPEED := 17.0  ## m/s (gut 60 km/h)
const REVERSE_SPEED := 5.5
const ENTER_DIST := 3.4

var world: World
var world3d: FestWorld
var driving: bool = false
var pos := Vector2.ZERO  ## Meter
var yaw: float = 0.0  ## 0 = Front zeigt nach +z
var speed: float = 0.0
var steer: float = 0.0
var camera: Camera3D
var _body: Node3D
var _wheels: Array[Node3D] = []
var _front_wheels: Array[Node3D] = []
var _wheel_spin: float = 0.0
var _prompt: Label3D
var _cam_yaw: float = 0.0
var _cam_pitch: float = 0.28
var _engine: AudioStreamPlayer3D
var _horn: AudioStreamPlayer3D
var _brake_mat: StandardMaterial3D
var _save_t: float = 0.0
var _dist_acc: float = 0.0
var _tilt := Basis()
var _dice: Node3D


func setup(p_world: World, p_world3d: FestWorld) -> void:
	world = p_world
	world3d = p_world3d
	var st := world.state
	if st.van_pos.is_finite():
		pos = st.van_pos / Space.PX_PER_M
		yaw = st.van_yaw
	else:
		var vs: Array = world.location.get("van_start", [-1150, 1600])
		pos = Vector2(float(vs[0]), float(vs[1])) / Space.PX_PER_M
		yaw = PI
	_build()
	camera = Camera3D.new()
	camera.fov = 70.0
	camera.near = 0.1
	camera.far = 4000.0
	camera.current = false
	add_child(camera)
	camera.top_level = true
	_engine = AudioStreamPlayer3D.new()
	_engine.stream = Audio.loop_stream("engine")
	_engine.bus = &"SFX"
	_engine.unit_size = 8.0
	_engine.volume_db = -8.0
	_body.add_child(_engine)
	_horn = AudioStreamPlayer3D.new()
	_horn.stream = Audio.sfx_stream("horn")
	_horn.bus = &"SFX"
	_horn.unit_size = 25.0
	_body.add_child(_horn)
	_place(0.0)


# --------------------------------------------------------------------------
# Modell
# --------------------------------------------------------------------------

func _build() -> void:
	_body = Node3D.new()
	add_child(_body)
	var paint := K.col(Color(0.94, 0.94, 0.93), 0.32, 0.15)
	var dark := K.col(Color(0.08, 0.08, 0.09), 0.7)
	var trim := K.col(Color(0.18, 0.18, 0.2), 0.55)
	var chrome := K.col(Color(0.8, 0.8, 0.82), 0.2, 1.0)
	var glass := K.glass()
	# Kasten (Laderaum, Hochdach)
	K.box(_body, Vector3(0, 1.55, -0.75), Vector3(WID, 2.1, 4.1), paint)
	K.box(_body, Vector3(0, 2.62, -0.8), Vector3(WID - 0.12, 0.06, 3.9), K.col(Color(0.9, 0.9, 0.9), 0.4))
	# Fahrerhaus mit schräger Front
	K.box(_body, Vector3(0, 1.25, 1.75), Vector3(WID, 1.5, 1.2), paint)
	var hood := K.box(_body, Vector3(0, 1.02, 2.55), Vector3(WID - 0.04, 0.42, 0.85), paint)
	hood.rotation.x = 0.12
	var wind := K.box(_body, Vector3(0, 1.95, 2.0), Vector3(WID - 0.14, 0.95, 0.05), glass, 0.0, false)
	wind.rotation.x = -0.55
	var roof_front := K.box(_body, Vector3(0, 2.38, 1.55), Vector3(WID, 0.55, 0.9), paint)
	roof_front.rotation.x = -0.35
	# Seitenfenster vorne
	for s: float in [-1.0, 1.0]:
		K.box(_body, Vector3(s * (WID / 2.0 + 0.005), 1.85, 1.62), Vector3(0.02, 0.62, 0.95), glass, 0.0, false)
		# Spiegel
		K.box(_body, Vector3(s * (WID / 2.0 + 0.18), 1.75, 2.05), Vector3(0.1, 0.28, 0.18), dark, 0.0, false)
	# Stoßstangen, Grill, Scheinwerfer
	K.box(_body, Vector3(0, 0.48, 2.98), Vector3(WID + 0.04, 0.32, 0.2), trim)
	K.box(_body, Vector3(0, 0.8, 2.96), Vector3(1.2, 0.34, 0.06), dark, 0.0, false)
	K.box(_body, Vector3(0, 0.48, -2.82), Vector3(WID + 0.04, 0.3, 0.18), trim)
	var head := StandardMaterial3D.new()
	head.albedo_color = Color(1, 1, 0.95)
	head.emission_enabled = true
	head.emission = Color(1, 0.96, 0.85)
	head.emission_energy_multiplier = 1.5
	_brake_mat = StandardMaterial3D.new()
	_brake_mat.albedo_color = Color(0.55, 0.02, 0.02)
	_brake_mat.emission_enabled = true
	_brake_mat.emission = Color(1, 0.05, 0.02)
	_brake_mat.emission_energy_multiplier = 0.4
	for s: float in [-1.0, 1.0]:
		K.box(_body, Vector3(s * 0.78, 0.92, 2.97), Vector3(0.36, 0.18, 0.06), head, 0.0, false)
		K.box(_body, Vector3(s * 0.88, 1.2, -2.83), Vector3(0.18, 0.5, 0.05), _brake_mat, 0.0, false)
	# Hecktüren-Fuge und Griffe
	K.box(_body, Vector3(0, 1.5, -2.81), Vector3(0.02, 1.9, 0.02), dark, 0.0, false)
	K.box(_body, Vector3(0.18, 1.35, -2.82), Vector3(0.16, 0.04, 0.04), chrome, 0.0, false)
	# Kennzeichen
	for z: float in [3.09, -2.92]:
		var plate := K.box(_body, Vector3(0, 0.5, z), Vector3(0.52, 0.12, 0.02), K.col(Color(0.95, 0.95, 0.93), 0.4), 0.0, false)
		plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		K.label(_body, "UPB - KK 100", Vector3(0, 0.5, z + (0.012 if z > 0.0 else -0.012)), 22, Color(0.05, 0.05, 0.05), 0.0 if z > 0.0 else PI)
	# Kackhaufen-Logo vorne (statt Markenzeichen) und an den Seiten
	_poop_logo(_body, Vector3(0, 0.82, 3.0), 0.0, 0.16)
	for s: float in [-1.0, 1.0]:
		var rot := s * PI / 2.0
		var side := s * (WID / 2.0 + 0.012)
		_poop_logo(_body, Vector3(side, 1.75, -0.2), rot, 0.42)
		var name_l := K.label(_body, "SCHEISS-MANFRED", Vector3(side, 1.95, -1.6), 120, Color(0.36, 0.2, 0.08), rot)
		name_l.outline_size = 0
		K.label(_body, "Dixi-Service · Wir machen den Scheiß weg!", Vector3(side, 1.55, -1.6), 46, Color(0.15, 0.15, 0.15), rot)
		K.label(_body, "☎ 0800 / KACKE-1", Vector3(side, 1.2, -1.6), 52, Color(0.15, 0.15, 0.15), rot)
		# Zierstreifen
		K.box(_body, Vector3(side, 0.82, -0.2), Vector3(0.01, 0.08, 5.6), K.col(Color(0.45, 0.26, 0.1), 0.5), 0.0, false)
	K.label(_body, "Abstand halten –\nwir haben geladen!", Vector3(0, 1.62, -2.83), 42, Color(0.2, 0.15, 0.1), PI)
	# Dachträger mit Leiter
	for x: float in [-0.75, 0.75]:
		K.box(_body, Vector3(x, 2.7, -0.8), Vector3(0.05, 0.06, 3.6), chrome, 0.0, false)
	# Querträger und eine flach liegende Alu-Leiter
	var alu := K.col(Color(0.72, 0.73, 0.75), 0.35, 0.9)
	for z: float in [-2.3, -1.2, -0.1, 0.8]:
		K.box(_body, Vector3(0, 2.74, z), Vector3(1.6, 0.04, 0.06), chrome, 0.0, false)
	for x: float in [0.0, 0.42]:
		K.box(_body, Vector3(x, 2.79, -0.9), Vector3(0.05, 0.06, 3.0), alu, 0.0, false)
	for i in 10:
		K.box(_body, Vector3(0.21, 2.79, -2.3 + i * 0.31), Vector3(0.42, 0.025, 0.03), alu, 0.0, false)
	# Heckfenster, Trittstufe
	for s: float in [-1.0, 1.0]:
		K.box(_body, Vector3(s * 0.45, 2.22, -2.815), Vector3(0.66, 0.5, 0.02), glass, 0.0, false)
	K.box(_body, Vector3(0, 0.3, -2.95), Vector3(0.7, 0.05, 0.25), K.col(Color(0.15, 0.15, 0.16), 0.6), 0.0, false)
	# Plüschwürfel am Innenspiegel (Tuning-Upgrade)
	_dice = Node3D.new()
	_dice.position = Vector3(0.0, 2.12, 1.85)
	_body.add_child(_dice)
	K.box(_dice, Vector3(0, -0.07, 0), Vector3(0.005, 0.14, 0.005), K.col(Color(0.9, 0.9, 0.9), 0.8), 0.0, false)
	for i in 2:
		var die := K.box(_dice, Vector3(-0.045 + i * 0.09, -0.19, 0), Vector3(0.08, 0.08, 0.08), K.col(Color(0.95, 0.35, 0.65), 1.0), 0.4 + i, false)
		die.rotation.x = 0.3 * i
	_dice.visible = false
	# Räder
	for wz: float in [1.95, -1.71]:
		for s: float in [-1.0, 1.0]:
			var w := Node3D.new()
			w.position = Vector3(s * 0.88, 0.37, wz)
			_body.add_child(w)
			var spin := Node3D.new()
			spin.name = "spin"
			w.add_child(spin)
			var tyre := K.cyl(spin, Vector3.ZERO, 0.37, 0.24, K.col(Color(0.05, 0.05, 0.05), 0.85), 18)
			tyre.rotation.z = PI / 2.0
			var rim := K.cyl(spin, Vector3(s * 0.1, 0, 0), 0.22, 0.06, chrome, 10)
			rim.rotation.z = PI / 2.0
			K.box(spin, Vector3(s * 0.13, 0, 0), Vector3(0.02, 0.36, 0.06), dark, 0.0, false)
			_wheels.append(w)
			if wz > 0.0:
				_front_wheels.append(w)
		# Radkästen
		K.box(_body, Vector3(0, 0.62, wz), Vector3(WID + 0.03, 0.12, 0.95), dark, 0.0, false)
	_prompt = Label3D.new()
	_prompt.text = tr("VAN_ENTER")
	_prompt.font_size = 56
	_prompt.pixel_size = 0.004
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.outline_size = 12
	_prompt.position = Vector3(0, 3.2, 0)
	_prompt.no_depth_test = true
	_prompt.visible = false
	add_child(_prompt)


## Comic-freies, „seriöses" Firmenlogo: braune Kackhaufen-Spirale in einem Kreis.
func _poop_logo(parent: Node3D, at: Vector3, rot: float, size: float) -> void:
	var logo := Node3D.new()
	logo.position = at
	logo.rotation.y = rot
	parent.add_child(logo)
	var disc := K.cyl(logo, Vector3.ZERO, size, 0.012, K.col(Color(0.98, 0.86, 0.35), 0.5), 24)
	disc.rotation.x = PI / 2.0
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var brown := K.col(Color(0.38, 0.22, 0.09), 0.45)
	var tiers := [[0.0, -0.35, 0.62], [0.0, -0.05, 0.46], [0.0, 0.22, 0.3]]
	for t: Array in tiers:
		var tor := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.radius = size * 0.16
		cap.height = size * float(t[2]) * 2.0
		tor.mesh = cap
		tor.material_override = brown
		tor.position = Vector3(0, size * float(t[1]), 0.02)
		tor.rotation.z = PI / 2.0
		tor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		logo.add_child(tor)
	var tip := MeshInstance3D.new()
	var tm := SphereMesh.new()
	tm.radius = size * 0.13
	tm.height = size * 0.3
	tip.mesh = tm
	tip.material_override = brown
	tip.position = Vector3(size * 0.05, size * 0.42, 0.02)
	logo.add_child(tip)


# --------------------------------------------------------------------------
# Steuerung
# --------------------------------------------------------------------------

func can_enter(player_m: Vector2) -> bool:
	return not driving and player_m.distance_to(pos) < ENTER_DIST


func enter() -> void:
	driving = true
	_cam_yaw = 0.0
	camera.current = true
	_engine.play()
	Audio.play("door", 0.05)
	world.player.target_pos = world.player.pos
	_prompt.visible = false


## Aussteigen: links neben der Fahrertür. Gibt die Blickrichtung (yaw) zurück.
func exit() -> float:
	driving = false
	speed = 0.0
	camera.current = false
	_engine.stop()
	Audio.play("door", 0.05)
	var fwd := Vector2(sin(yaw), cos(yaw))
	var left := Vector2(fwd.y, -fwd.x)
	var out := pos + left * (WID / 2.0 + 0.9) + fwd * 1.2
	world.player.pos = world.bounds_clamp(out * Space.PX_PER_M)
	world.player.target_pos = world.player.pos
	_save()
	return yaw + PI


func horn() -> void:
	if not _horn.playing:
		_horn.play()


func look(rel: Vector2) -> void:
	_cam_yaw = clampf(_cam_yaw - rel.x * 0.004, -PI, PI)
	_cam_pitch = clampf(_cam_pitch + rel.y * 0.003, 0.05, 0.9)


func _process(delta: float) -> void:
	_dice.visible = world.state.upgrade_level("van_tuning") > 0
	if _dice.visible:
		_dice.rotation.x = sin(Time.get_ticks_msec() * 0.004) * 0.15 - speed * 0.01
	if driving:
		_drive(delta)
	else:
		var pm := world.player.pos / Space.PX_PER_M
		_prompt.visible = pm.distance_to(pos) < ENTER_DIST + 2.0
		_prompt.modulate = Color(1, 1, 1) if pm.distance_to(pos) < ENTER_DIST else Color(1, 1, 1, 0.55)
		speed = move_toward(speed, 0.0, delta * 8.0)
	_place(delta)


func _drive(delta: float) -> void:
	var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	var throttle := 0.0
	var turn := 0.0
	if captured:
		throttle = Input.get_axis("move_down", "move_up")
		turn = Input.get_axis("move_right", "move_left")
	var top := MAX_SPEED * maxf(world.mod("van_speed"), 0.5)
	if throttle > 0.0:
		speed = move_toward(speed, top, delta * (4.5 if speed >= 0.0 else 12.0))
	elif throttle < 0.0:
		speed = move_toward(speed, -REVERSE_SPEED, delta * (10.0 if speed > 0.0 else 4.0))
	else:
		speed = move_toward(speed, 0.0, delta * 2.5)
	_brake_mat.emission_energy_multiplier = 3.0 if throttle < 0.0 and speed > 0.5 else 0.4
	var steer_max := lerpf(0.55, 0.2, clampf(absf(speed) / top, 0.0, 1.0))
	steer = move_toward(steer, turn * steer_max, delta * 2.2)
	# Fahrradmodell: Drehrate aus Lenkwinkel und Tempo
	yaw += speed * tan(steer) / WHEELBASE * delta
	var fwd := Vector2(sin(yaw), cos(yaw))
	var before := pos
	pos += fwd * speed * delta
	_collide()
	var moved := pos.distance_to(before)
	_dist_acc += moved
	if _dist_acc > 5.0:
		world.state.add_stat("van_m", _dist_acc)
		_dist_acc = 0.0
	# Spielfigur fährt mit
	world.player.pos = pos * Space.PX_PER_M
	world.player.target_pos = world.player.pos
	_engine.pitch_scale = 0.75 + absf(speed) / top * 1.1
	_engine.volume_db = -10.0 + absf(throttle) * 3.0
	_save_t += delta
	if _save_t > 3.0:
		_save_t = 0.0
		_save()


func _save() -> void:
	world.state.van_pos = pos * Space.PX_PER_M
	world.state.van_yaw = yaw


func _collide() -> void:
	var fwd := Vector2(sin(yaw), cos(yaw))
	var env := world3d.env
	var hit := false
	for off: float in [-2.1, -0.7, 0.7, 2.1]:
		var c := pos + fwd * off
		for o: Array in env.obstacles_near(c):
			var oc: Vector2 = o[0]
			var r: float = float(o[1]) + WID * 0.5
			var d := c - oc
			var l := d.length()
			if l < r:
				pos += (d / maxf(l, 0.001)) * (r - l)
				hit = true
		for dx in world.dixis:
			var dc := dx.pos / Space.PX_PER_M + Vector2(0, -0.58)
			var d2 := c - dc
			if d2.length() < 0.8 + WID * 0.5:
				pos += d2.normalized() * (0.8 + WID * 0.5 - d2.length())
				hit = true
		# kein Baden im See
		if world3d.env.ow.height_at(c.x, c.y) < WorldLayout.WATER_Y + 0.25:
			pos -= fwd * speed * 0.02
			hit = true
	var clamped := world.bounds_clamp(pos * Space.PX_PER_M) / Space.PX_PER_M
	if clamped != pos:
		pos = clamped
		hit = true
	if hit and absf(speed) > 2.0:
		Audio.play("thud", 0.1, linear_to_db(clampf(absf(speed) / 10.0, 0.2, 1.0)))
		speed *= -0.25
	elif hit:
		speed *= 0.5


## Wagen aufs Gelände setzen: Höhe und Neigung aus vier Radpunkten.
func _place(delta: float) -> void:
	var ow := world3d.env.ow
	var fwd := Vector2(sin(yaw), cos(yaw))
	var right := Vector2(-fwd.y, fwd.x)
	var hf := ow.height_at(pos.x + fwd.x * 1.9, pos.y + fwd.y * 1.9)
	var hb := ow.height_at(pos.x - fwd.x * 1.7, pos.y - fwd.y * 1.7)
	var hl := ow.height_at(pos.x - right.x * 0.9, pos.y - right.y * 0.9)
	var hr := ow.height_at(pos.x + right.x * 0.9, pos.y + right.y * 0.9)
	var y := (hf + hb + hl + hr) / 4.0
	var pitch := atan2(hf - hb, 3.6)
	var roll := atan2(hr - hl, 1.8)
	var target := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -pitch) * Basis(Vector3.FORWARD, roll)
	_tilt = target if delta <= 0.0 else _tilt.slerp(target, minf(1.0, delta * 8.0))
	_body.transform = Transform3D(_tilt, Vector3(pos.x, y, pos.y))
	_prompt.position = Vector3(pos.x, y + 3.3, pos.y)
	# Räder drehen und lenken
	_wheel_spin += speed * delta / 0.37
	for w in _wheels:
		(w.get_node("spin") as Node3D).rotation.x = _wheel_spin
	for w in _front_wheels:
		w.rotation.y = steer
	if driving:
		_update_camera(delta, y)


func _update_camera(delta: float, y: float) -> void:
	var a := yaw + PI + _cam_yaw
	var dist := 8.5
	var off := Vector3(sin(a) * cos(_cam_pitch), sin(_cam_pitch), cos(a) * cos(_cam_pitch)) * dist
	var look_at_p := Vector3(pos.x, y + 1.6, pos.y)
	var want := look_at_p + off
	var gy := world3d.env.ow.height_at(want.x, want.z) + 0.7
	want.y = maxf(want.y, gy)
	if delta <= 0.0 or camera.global_position.distance_to(want) > 30.0:
		camera.global_position = want
	else:
		camera.global_position = camera.global_position.lerp(want, minf(1.0, delta * 6.0))
	camera.look_at(look_at_p, Vector3.UP)
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_cam_yaw = move_toward(_cam_yaw, 0.0, delta * 0.6 * absf(speed) / 6.0)
