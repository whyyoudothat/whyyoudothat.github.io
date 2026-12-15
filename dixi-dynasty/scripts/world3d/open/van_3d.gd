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
## Fahrphysik (Arcade mit Gewicht): Beschleunigung, Bremse, Haftung quer.
const ACCEL := 5.4
const BRAKE := 11.5
const GRIP := 8.0  ## wie schnell seitliches Rutschen abgebaut wird (1/s)
const GRIP_HANDBRAKE := 1.1
const MAX_LAT_ACC := 7.2  ## Haftgrenze quer (m/s²), darüber untersteuert der Wagen
## Schaltpunkte (m/s) für Gang 1..4: der Motorklang folgt der Drehzahl.
const GEAR_TOP: Array[float] = [0.0, 4.4, 8.4, 12.8, 99.0]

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
var vel := Vector2.ZERO  ## Geschwindigkeit in der Welt (m/s)
var yaw_rate: float = 0.0
var handbrake: bool = false
var cockpit: bool = false  ## V: Motorhauben-Sicht statt Kamera hinter dem Wagen
var _shell: Node3D  ## Karosserie (federt), Räder bleiben am Boden
var _roll: float = 0.0
var _roll_v: float = 0.0
var _pitch: float = 0.0
var _pitch_v: float = 0.0
var _heave: float = 0.0
var _heave_v: float = 0.0
var _ground_y: float = 0.0
var _long_acc: float = 0.0
var _gear: int = 1
var _shift_t: float = 0.0
var _rpm: float = 0.0
var _engine_hi: AudioStreamPlayer3D
var _skid: AudioStreamPlayer3D
var _engine_on: bool = false
var _start_t: float = 0.0
var _hit_cd: float = 0.0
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
	# Motor: echte Aufnahmen (tief/hoch), nach Drehzahl überblendet
	var low: AudioStream = Audio.loop_stream("engine_low")
	_engine = _loop_player(low if low != null else Audio.loop_stream("engine"), 8.0)
	_engine_hi = _loop_player(Audio.loop_stream("engine_high"), 8.0)
	_skid = _loop_player(Audio.loop_stream("skid"), 6.0)
	_horn = AudioStreamPlayer3D.new()
	_horn.stream = Audio.sfx_stream("horn")
	_horn.bus = &"SFX"
	_horn.unit_size = 25.0
	_body.add_child(_horn)
	_place(0.0)


func _loop_player(stream: AudioStream, unit: float) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.stream = stream
	p.bus = &"SFX"
	p.unit_size = unit
	p.volume_db = -80.0
	_body.add_child(p)
	return p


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
	# Karosserie federt (Wanken, Nicken), Räder bleiben auf dem Boden
	_shell = Node3D.new()
	_shell.name = "shell"
	_body.add_child(_shell)
	for c in _body.get_children():
		if c != _shell and not _wheels.has(c as Node3D):
			c.reparent(_shell, false)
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
	_door_sound("car_door_open", 0.0)
	_door_sound("car_door_close", 0.75)
	# Anlasser, dann läuft der Motor
	_engine_on = false
	_start_t = 1.3
	if Audio.has_sound("car_start"):
		get_tree().create_timer(0.55).timeout.connect(func() -> void: Audio.play_at("car_start", _body.global_position + _body.global_basis.z * 2.2 + Vector3(0, 0.8, 0), self, -3.0, 0.02, 8.0))
	else:
		_start_t = 0.0
	world.player.target_pos = world.player.pos
	_prompt.visible = false


func _door_sound(id: String, delay: float) -> void:
	if not Audio.has_sound(id):
		id = "door"
	var at := _body.global_position + _body.global_basis.x * (WID * 0.5) + _body.global_basis.z * 1.5 + Vector3(0, 1.2, 0)
	if delay <= 0.0:
		Audio.play_at(id, at, self, -2.0, 0.04, 6.0)
	else:
		get_tree().create_timer(delay).timeout.connect(func() -> void: Audio.play_at(id, at, self, -2.0, 0.04, 6.0))


## V im Wagen: Motorhauben-Sicht <-> Kamera hinter dem Wagen.
func toggle_view() -> void:
	cockpit = not cockpit
	_cam_yaw = 0.0


## Aussteigen: links neben der Fahrertür. Gibt die Blickrichtung (yaw) zurück.
func exit() -> float:
	driving = false
	speed = 0.0
	vel = Vector2.ZERO
	yaw_rate = 0.0
	handbrake = false
	camera.current = false
	if _engine_on and Audio.has_sound("car_stop"):
		Audio.play_at("car_stop", _body.global_position + Vector3(0, 1.0, 0), self, -4.0, 0.03, 8.0)
	_engine_on = false
	_start_t = 0.0
	_engine.stop()
	_engine_hi.stop()
	_skid.stop()
	_door_sound("car_door_open", 0.15)
	_door_sound("car_door_close", 0.95)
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
		vel = vel.move_toward(Vector2.ZERO, delta * 8.0)
		speed = vel.dot(Vector2(sin(yaw), cos(yaw)))
		yaw_rate = 0.0
	_hit_cd = maxf(0.0, _hit_cd - delta)
	_place(delta)


func _drive(delta: float) -> void:
	var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or Game.has_meta("test_look")
	var throttle := 0.0
	var turn := 0.0
	if captured:
		throttle = Input.get_axis("move_down", "move_up")
		turn = Input.get_axis("move_right", "move_left")
	handbrake = captured and Input.is_action_pressed("jump")
	if _start_t > 0.0:
		# Anlasser läuft noch: kein Vortrieb
		_start_t -= delta
		throttle = minf(throttle, 0.0)
	elif not _engine_on:
		_engine_on = true
		_engine.play()
		if _engine_hi.stream != null:
			_engine_hi.play()
	var top := MAX_SPEED * maxf(world.mod("van_speed"), 0.5)
	var fwd := Vector2(sin(yaw), cos(yaw))
	var left := Vector2(fwd.y, -fwd.x)
	var vf := vel.dot(fwd)
	var vl := vel.dot(left)
	var vf_before := vf
	# Längs: Gas, Bremse, Rückwärts, Rollwiderstand, Luft
	_shift_t = maxf(0.0, _shift_t - delta)
	if throttle > 0.0:
		if vf < -0.3:
			vf = move_toward(vf, 0.0, BRAKE * throttle * delta)
		elif _shift_t <= 0.0:
			var x := clampf(vf / top, 0.0, 1.0)
			vf += ACCEL * throttle * (1.0 - x * x) * delta
	elif throttle < 0.0:
		if vf > 0.3:
			vf = move_toward(vf, 0.0, BRAKE * -throttle * delta)
		else:
			vf = move_toward(vf, -REVERSE_SPEED, 3.6 * -throttle * delta)
	vf = move_toward(vf, 0.0, (0.45 + 0.0035 * vf * vf) * delta)
	if handbrake:
		vf = move_toward(vf, 0.0, 4.0 * delta)
	_brake_mat.emission_energy_multiplier = 3.0 if (throttle < 0.0 and vf > 0.5) or handbrake else 0.4
	# Lenkung: bei Tempo weniger Einschlag, Rückstellung etwas schneller
	var steer_max := lerpf(0.58, 0.17, clampf(absf(vf) / top, 0.0, 1.0))
	steer = move_toward(steer, turn * steer_max, delta * (2.4 if turn != 0.0 else 3.2))
	# Drehrate aus dem Fahrradmodell, begrenzt durch die Haftung (Untersteuern)
	var want_rate := vf * tan(steer) / WHEELBASE
	var max_rate := MAX_LAT_ACC / maxf(absf(vf), 1.0)
	if handbrake and absf(vf) > 3.0:
		# Heck bricht aus: mehr Drehung, weniger Haftung
		want_rate *= 1.7
		max_rate *= 2.1
	want_rate = clampf(want_rate, -max_rate, max_rate)
	yaw_rate = lerpf(yaw_rate, want_rate, 1.0 - exp(-7.0 * delta))
	yaw += yaw_rate * delta
	# Geschwindigkeit bleibt in der alten Richtung, die Reifen bauen das
	# seitliche Rutschen ab: daraus entsteht Drift und Gewicht.
	var v_world := fwd * vf + left * vl
	fwd = Vector2(sin(yaw), cos(yaw))
	left = Vector2(fwd.y, -fwd.x)
	vf = v_world.dot(fwd)
	vl = v_world.dot(left) * exp(-(GRIP_HANDBRAKE if handbrake else GRIP) * delta)
	vel = fwd * vf + left * vl
	var before := pos
	pos += vel * delta
	_collide(delta)
	speed = vel.dot(fwd)
	_long_acc = lerpf(_long_acc, (speed - vf_before) / maxf(delta, 0.001), 1.0 - exp(-10.0 * delta))
	var moved := pos.distance_to(before)
	_dist_acc += moved
	if _dist_acc > 5.0:
		world.state.add_stat("van_m", _dist_acc)
		_dist_acc = 0.0
	# Spielfigur fährt mit
	world.player.pos = pos * Space.PX_PER_M
	world.player.target_pos = world.player.pos
	_engine_sound(delta, throttle, top)
	# Reifen quietschen: Rutschen quer, Vollbremsung, Handbremse
	var slip := absf(vl)
	if (throttle < 0.0 and speed > 6.0) or (handbrake and absf(speed) > 3.0):
		slip = maxf(slip, absf(speed) * 0.25)
	var skid_amt := clampf((slip - 1.1) / 3.5, 0.0, 1.0)
	if skid_amt > 0.02 and _skid.stream != null:
		if not _skid.playing:
			_skid.play()
		_skid.volume_db = linear_to_db(skid_amt) - 4.0
		_skid.pitch_scale = 0.9 + skid_amt * 0.2
	elif _skid.playing:
		_skid.volume_db -= delta * 60.0
		if _skid.volume_db < -40.0:
			_skid.stop()
	_save_t += delta
	if _save_t > 3.0:
		_save_t = 0.0
		_save()


## Motorklang: automatische Gänge, Drehzahl je Gang, tiefe und hohe
## Aufnahme nach Drehzahl überblendet, Last (Gas) macht ihn lauter.
func _engine_sound(delta: float, throttle: float, top: float) -> void:
	var v := absf(speed)
	var sc := top / MAX_SPEED
	if speed > 0.0:
		if _gear < 4 and v > GEAR_TOP[_gear] * sc:
			_gear += 1
			_shift_t = 0.22
		elif _gear > 1 and v < GEAR_TOP[_gear - 1] * sc * 0.72:
			_gear -= 1
	else:
		_gear = 1
	var target := 0.14
	if speed < -0.2:
		target = 0.2 + v / REVERSE_SPEED * 0.55
	elif v > 0.2 or throttle > 0.0:
		var lo := GEAR_TOP[_gear - 1] * sc * 0.62
		var hi := minf(GEAR_TOP[_gear] * sc, top) * 1.04
		target = 0.18 + 0.8 * clampf((v - lo) / maxf(hi - lo, 0.1), 0.0, 1.0)
		if throttle > 0.0 and v < 1.0:
			target = maxf(target, 0.3 * throttle)
	if _shift_t > 0.0:
		target *= 0.72
	_rpm = lerpf(_rpm, target, 1.0 - exp(-(9.0 if target > _rpm else 5.0) * delta))
	if not _engine_on:
		return
	var load_db := 2.5 * maxf(throttle, 0.0) - (2.0 if _shift_t > 0.0 else 0.0)
	if _engine_hi.stream == null:
		_engine.pitch_scale = 0.75 + _rpm * 1.1
		_engine.volume_db = -10.0 + load_db
		return
	var hi_w := smoothstep(0.3, 0.75, _rpm)
	_engine.pitch_scale = 0.78 + _rpm * 0.7
	_engine_hi.pitch_scale = 0.72 + _rpm * 0.55
	_engine.volume_db = linear_to_db(maxf(sqrt(1.0 - hi_w), 0.001)) - 6.0 + load_db
	_engine_hi.volume_db = linear_to_db(maxf(sqrt(hi_w), 0.001)) - 7.0 + load_db


func _save() -> void:
	world.state.van_pos = pos * Space.PX_PER_M
	world.state.van_yaw = yaw


func _collide(_delta: float) -> void:
	var fwd := Vector2(sin(yaw), cos(yaw))
	var env := world3d.env
	var impact := 0.0
	for off: float in [-2.1, -0.7, 0.7, 2.1]:
		var c := pos + fwd * off
		for o: Array in env.obstacles_near(c):
			var oc: Vector2 = o[0]
			var r: float = float(o[1]) + WID * 0.5
			var d := c - oc
			var l := d.length()
			if l < r:
				var n := d / maxf(l, 0.001)
				pos += n * (r - l)
				impact = maxf(impact, _bounce(n, fwd * off))
		for dx in world.dixis:
			var dc := dx.pos / Space.PX_PER_M + Vector2(0, -0.58)
			var d2 := c - dc
			var rr := 0.8 + WID * 0.5
			if d2.length() < rr:
				var n2 := d2 / maxf(d2.length(), 0.001)
				pos += n2 * (rr - d2.length())
				impact = maxf(impact, _bounce(n2, fwd * off))
		# kein Baden im See: das Ufer wirkt wie eine weiche Wand
		if world3d.env.ow.height_at(c.x, c.y) < WorldLayout.WATER_Y + 0.25:
			var nw := -fwd * signf(off if absf(off) > 0.1 else speed)
			pos += nw * 0.05
			impact = maxf(impact, _bounce(nw, fwd * off) * 0.5)
	# Weltrand: in Pixeln vergleichen (pos * 100 / 100 ist nicht immer exakt pos)
	var px := pos * Space.PX_PER_M
	var clamped := world.bounds_clamp(px)
	if clamped.distance_to(px) > 0.5:
		var nb := (clamped - px).normalized()
		pos = clamped / Space.PX_PER_M
		impact = maxf(impact, _bounce(nb, Vector2.ZERO))
	if impact > 1.5 and _hit_cd <= 0.0:
		_hit_cd = 0.25
		Audio.play("thud", 0.1, linear_to_db(clampf(impact / 10.0, 0.2, 1.0)))
		if impact > 5.0 and Audio.has_sound("hit_metal"):
			Audio.play("hit_metal", 0.1, linear_to_db(clampf(impact / 14.0, 0.15, 0.8)))
		# Karosserie nickt beim Aufprall
		_pitch_v += clampf(impact * 0.05, 0.0, 0.6) * signf(vel.dot(fwd) + 0.01) * -1.0


## Stoß gegen eine Wand mit Normale n am Kontaktpunkt arm (relativ zur Mitte):
## der Anteil in die Wand prallt leicht zurück, die Reibung bremst entlang
## der Wand, und ein seitlicher Treffer dreht den Wagen. Gibt die Aufprall-
## Geschwindigkeit zurück.
func _bounce(n: Vector2, arm: Vector2) -> float:
	var vn := vel.dot(n)
	if vn >= 0.0:
		return 0.0
	var vt := vel - n * vn
	var j := -vn * 1.25  ## Rückprall 0,25
	vel = vt * 0.85 + n * (vn + j)
	# Drehimpuls: Kreuzprodukt Hebel x Stoß (Gierwinkel wächst nach links)
	var cross := arm.x * n.y - arm.y * n.x
	yaw_rate -= cross * j * 0.07
	return -vn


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
	_suspension(delta, y)
	_prompt.position = Vector3(pos.x, y + 3.3, pos.y)
	# Räder drehen und lenken
	_wheel_spin += speed * delta / 0.37
	for w in _wheels:
		(w.get_node("spin") as Node3D).rotation.x = _wheel_spin
	for w in _front_wheels:
		w.rotation.y = steer
	if driving:
		_update_camera(delta, y)


## Federung als gedämpfte Feder: in Kurven wankt die Karosserie nach außen,
## beim Bremsen taucht die Nase ein, beim Gasgeben hebt sie sich, Bodenwellen
## federn nach. Die Räder bleiben dabei am Boden.
func _suspension(delta: float, y: float) -> void:
	if delta <= 0.0:
		_ground_y = y
		_heave = y
		return
	var lat_acc := speed * yaw_rate
	var roll_t := clampf(lat_acc * 0.011, -0.085, 0.085)
	var pitch_t := clampf(-_long_acc * 0.0075, -0.05, 0.06)
	var w := 8.5  ## Eigenfrequenz ~1,35 Hz
	var z := 0.42  ## Dämpfung: leicht nachschwingend
	_roll_v += (w * w * (roll_t - _roll) - 2.0 * z * w * _roll_v) * delta
	_roll += _roll_v * delta
	_pitch_v += (w * w * (pitch_t - _pitch) - 2.0 * z * w * _pitch_v) * delta
	_pitch += _pitch_v * delta
	_pitch = clampf(_pitch, -0.12, 0.12)
	# Bodenwellen: Karosserie folgt der Fahrbahnhöhe mit Verzögerung
	var wh := 12.0
	_heave_v += (wh * wh * (y - _heave) - 2.0 * 0.45 * wh * _heave_v) * delta
	_heave += _heave_v * delta
	_ground_y = y
	var off := clampf(_heave - y, -0.09, 0.09)
	# Drehpunkt etwa in Achshöhe
	var pivot := Vector3(0, 0.55, 0.0)
	var b := Basis(Vector3.FORWARD, -_roll) * Basis(Vector3.RIGHT, _pitch)
	_shell.transform = Transform3D(b, pivot - b * pivot + Vector3(0, off, 0))


func _update_camera(delta: float, y: float) -> void:
	if cockpit:
		_cockpit_camera(delta)
		return
	# Kamera hinter dem Wagen: bei Tempo etwas weiter weg und weiter (FOV),
	# beim Driften schaut sie mehr in Fahrtrichtung als auf die Nase.
	var v := vel.length()
	var heading := yaw
	if v > 4.0:
		var vdir := atan2(vel.x, vel.y)
		heading = lerp_angle(yaw, vdir, clampf((v - 4.0) / 8.0, 0.0, 1.0) * 0.45)
	var a := heading + PI + _cam_yaw
	var dist := 8.2 + clampf(v * 0.09, 0.0, 1.6)
	var off := Vector3(sin(a) * cos(_cam_pitch), sin(_cam_pitch), cos(a) * cos(_cam_pitch)) * dist
	var look_at_p := Vector3(pos.x, y + 1.6, pos.y) + Vector3(sin(heading), 0, cos(heading)) * clampf(v * 0.12, 0.0, 2.0)
	var want := look_at_p + off
	var gy := world3d.env.ow.height_at(want.x, want.z) + 0.7
	want.y = maxf(want.y, gy)
	if delta <= 0.0 or camera.global_position.distance_to(want) > 30.0:
		camera.global_position = want
	else:
		camera.global_position = camera.global_position.lerp(want, 1.0 - exp(-6.0 * delta))
	camera.look_at(look_at_p, Vector3.UP)
	var fov_t := 70.0 + clampf((v - 6.0) * 0.6, 0.0, 9.0)
	camera.fov = fov_t if delta <= 0.0 else lerpf(camera.fov, fov_t, 1.0 - exp(-3.0 * delta))
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_cam_yaw = move_toward(_cam_yaw, 0.0, delta * 0.6 * absf(speed) / 6.0)


## Motorhauben-Sicht: knapp hinter der Haube, so hoch, dass unten nur ihre
## Vorderkante zu sehen ist; wankt und nickt mit der Karosserie (der Wagen hat
## keinen Innenraum, deshalb nicht hinterm Lenkrad).
func _cockpit_camera(delta: float) -> void:
	var head := _shell.global_transform * Vector3(0.0, 1.7, 2.25)
	camera.global_position = head
	var look_yaw := yaw + _cam_yaw
	var dir := Vector3(sin(look_yaw), -0.08 - (_cam_pitch - 0.28) * 0.6, cos(look_yaw))
	camera.look_at(head + dir, _shell.global_basis.y)
	camera.fov = lerpf(camera.fov, 72.0, 1.0 - exp(-3.0 * maxf(delta, 0.0)))
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_cam_yaw = move_toward(_cam_yaw, 0.0, delta * 0.8 * absf(speed) / 6.0)
