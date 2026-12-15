class_name FpsPlayer
extends Node3D
## Spielfigur: Ich-Perspektive (Standard) oder Ansicht von hinten (Taste V).
## Die Spiel-Logik (World) kennt nur die Position auf der Karte. Das Gefühl der
## Bewegung entsteht hier: weiches Anlaufen und Abbremsen, Sprinten, Ducken,
## Springen mit Schwerkraft, Landung mit Gewicht, Kopfwippen im Schritt-Takt,
## Schritt-Geräusche je Boden und Gras-Rascheln.

const REACH_M := 2.4
const LOOK_LIMIT := 1.45

# --- Bewegungsgefühl (Werte aus der Recherche, siehe docs/plan.md "Bewegung")
## Beschleunigung/Abbremsen als "Halbwertszeit"-Raten (1/s): höher = direkter.
const ACCEL := 10.0
const DECEL := 14.0
const AIR_ACCEL := 2.0
const SPRINT_MUL := 1.65
## So tief kann man ins Wasser waten (m); tiefer geht es nicht weiter.
const WADE_DEPTH := 0.6
const CROUCH_MUL := 0.5
## Schwerkraft etwas stärker als echt (9,81), damit Sprünge knackig statt schwebend wirken.
const GRAVITY := 17.0
const FALL_MUL := 1.4
const JUMP_HEIGHT := 0.6
const COYOTE := 0.12
const JUMP_BUFFER := 0.15
## So hoch darf eine Kante sein, die man einfach hochläuft (Bordstein, Stufe).
const STEP_UP := 0.42
## Fällt der Boden plötzlich mehr als das ab, fliegt man (Kante, Bühne).
const STEP_DOWN := 0.32
## Schrittlänge (m) beim Gehen und Sprinten: daraus der Takt von Kopfwippen und Schritten.
const STRIDE_WALK := 0.78
const STRIDE_SPRINT := 1.18
const BASE_FOV := 72.0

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
## Ansicht von hinten (wie in GTA) statt Ich-Perspektive
var third_person: bool = false

var _shake: float = 0.0
var _fall: float = 0.0
var _sick: float = 0.0
var _smoke_timer: float = 0.0
var _clean_input: bool = false
var _was_inside: bool = false
var _last_dry := Vector2.INF

# Bewegung
var _vel := Vector2.ZERO  ## m/s auf dem Boden
var _foot_y: float = 0.0  ## Höhe der Füße (m)
var _foot_vis: float = 0.0  ## geglättet für die Kamera (Stufen weich)
var _vy: float = 0.0
var _air: bool = false
var _coyote: float = 0.0
var _jump_buf: float = 0.0
var _air_time: float = 0.0
var _dip: float = 0.0  ## Landung: Kamera federt ein
var _dip_v: float = 0.0
var _step_phase: float = 0.0  ## Schritte × PI
var _bob_amt: float = 0.0
var _sprint: float = 0.0
var _crouch: float = 0.0
var _tilt: float = 0.0
var _prev_pos := Vector2.ZERO
var _started: bool = false
var _surface: String = Surface.GRASS
var _surface_timer: float = 0.0

# Ansicht von hinten
var _body: Human3D = null
var _cam_dist: float = 3.0
var _tp_blend: float = 0.0

# Tür, an der der Spieler gerade drückt (Taste F)
var _door_node: Dixi3D = null
var _door_press_t: float = 0.0
const DOOR_TAP := 0.22

# Klänge
var _swish: AudioStreamPlayer
var _breath_timer: float = 0.0

## Wasserstrahl des Hochdruckreinigers (dünne Fäden) und Sprühnebel am Aufprall
var _jet: CPUParticles3D
var _mist_timer: float = 0.0


func setup(p_world: World, p_world3d: FestWorld, ui_parent: Node) -> void:
	world = p_world
	world3d = p_world3d
	world.player_reach = REACH_M * Space.PX_PER_M
	camera = Camera3D.new()
	camera.fov = BASE_FOV
	camera.near = 0.05
	camera.far = 400.0
	add_child(camera)
	camera.make_current()
	view_model = ViewModel.new()
	ui_parent.add_child(view_model)
	view_model.setup(world)
	world3d.player_effect.connect(_on_effect)
	_make_jet()
	_swish = AudioStreamPlayer.new()
	_swish.bus = &"SFX"
	_swish.stream = Audio.loop_stream("swish")
	_swish.volume_db = -60.0
	add_child(_swish)
	# Blick zu den Dixis
	var to := Space.to3(world.dixis[1].door_pos()) - Space.to3(world.player.pos) if world.dixis.size() > 1 else Vector3.FORWARD
	yaw = atan2(-to.x, -to.z)
	_foot_y = Surface.floor_at(world.player.pos / Space.PX_PER_M)
	_foot_vis = _foot_y
	_prev_pos = world.player.pos
	_update_camera(0.0)


func _unhandled_input(event: InputEvent) -> void:
	if not look_enabled:
		return
	if event is InputEventMouseMotion:
		var m := event as InputEventMouseMotion
		# screen_relative: gleich schnell, egal wie groß das Fenster ist
		var rel := m.screen_relative
		var sens := sensitivity * Settings.mouse_sensitivity
		yaw -= rel.x * sens
		pitch = clampf(pitch - rel.y * sens * (-1.0 if Settings.invert_y else 1.0), -LOOK_LIMIT, LOOK_LIMIT)
		view_model.sway(rel)
	elif event.is_action_pressed("jump"):
		_jump_buf = JUMP_BUFFER
	elif event.is_action_pressed("view"):
		set_third_person(not third_person)


func set_third_person(on: bool) -> void:
	third_person = on
	if on and _body == null and Human3D.has_people():
		_body = Human3D.new()
		world3d.add_child(_body)
		_body.setup(_player_avatar())
		_body.remove_from_group(&"human")
	if _body != null:
		_body.visible = on


func _player_avatar() -> String:
	var want := Settings.player_avatar
	var all := Human3D.available()
	if want in all:
		return want
	for a: String in ["Male_Adult_08", "Male_Adult_01", "Construction_Male_07"]:
		if a in all:
			return a
	return all[0]


## Bewegungs- und Putz-Eingaben an die Spiel-Logik geben (vor world.tick).
func feed_input(clean_held: bool, delta: float = 1.0 / 60.0) -> void:
	_clean_input = clean_held
	var p := world.player
	_prev_pos = p.pos
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down") if look_enabled else Vector2.ZERO
	var fwd := Vector2(-sin(yaw), -cos(yaw))
	var right := Vector2(cos(yaw), -sin(yaw))
	var dir := right * v.x + fwd * -v.y
	target = _find_target()
	var cleaning := clean_held and target != null and v.length_squared() < 0.01 and not _air
	var blocked := p.is_stunned() or p.state == Actor.State.IN_DIXI or p.driving
	var want_sprint := look_enabled and Input.is_action_pressed("sprint") and v.y < 0.35 and v.length_squared() > 0.04
	var want_crouch := look_enabled and Input.is_action_pressed("crouch")
	_sprint = move_toward(_sprint, 1.0 if want_sprint and not want_crouch else 0.0, delta * (3.5 if want_sprint else 5.0))
	_crouch = move_toward(_crouch, 1.0 if want_crouch else 0.0, delta * 6.0)
	var base := world.mod("move_speed") / Space.PX_PER_M
	var speed := base * lerpf(1.0, SPRINT_MUL, _sprint) * lerpf(1.0, CROUCH_MUL, _crouch)
	# im Wasser waten: je tiefer, desto zäher (Sprinten bringt kaum noch was)
	var depth := _water_depth()
	if depth > 0.0:
		speed = base * lerpf(lerpf(1.0, SPRINT_MUL, _sprint), 0.42, clampf(depth / WADE_DEPTH, 0.0, 1.0))
	var wish := dir.limit_length(1.0) * speed
	if blocked or cleaning:
		wish = Vector2.ZERO
	if p.is_stunned():
		_vel = Vector2.ZERO
	var rate := AIR_ACCEL
	if not _air:
		# Abbremsen und Richtungswechsel sind schneller als Anlaufen (fühlt sich direkt an)
		rate = ACCEL if wish.length() > _vel.length() * 0.98 and wish.dot(_vel) >= 0.0 else DECEL
	_vel = _vel.lerp(wish, 1.0 - exp(-rate * delta))
	if wish == Vector2.ZERO and _vel.length() < 0.12:
		_vel = Vector2.ZERO
	if cleaning:
		_vel = Vector2.ZERO
	world.input_move = _vel / base
	world.player_speed_mul = maxf(1.0, _vel.length() / base)
	if cleaning:
		if p.task != Actor.Task.CLEAN or p.task_dixi != target.dixi:
			world.player_clean_at(target.dixi)
		world.input_hold = true
	else:
		world.input_hold = false
		if p.task == Actor.Task.CLEAN and (target == null or p.task_dixi != target.dixi or not clean_held):
			world.player_stop_task()


## Taste F auf ein Dixi gerichtet: Tür anfassen. true = erledigt.
func try_door_press() -> bool:
	if target == null or world.player.state == Actor.State.IN_DIXI:
		return false
	_door_node = target
	_door_press_t = 0.0
	target.player_door("press")
	return true


func _door_input(delta: float) -> void:
	if _door_node == null:
		return
	if not is_instance_valid(_door_node):
		_door_node = null
		return
	if Input.is_action_pressed("use") and look_enabled:
		_door_press_t += delta
		if _door_press_t > DOOR_TAP:
			_door_node.player_door("hold")
		# zu weit weggelaufen: loslassen
		if world.player.pos.distance_to(_door_node.dixi.door_pos()) > world.player_reach * 1.3:
			_door_node.player_door("release")
			_door_node = null
	else:
		_door_node.player_door("release_tap" if _door_press_t < DOOR_TAP else "release")
		_door_node = null


func _find_target() -> Dixi3D:
	if camera == null:
		return null
	var from := camera.global_position
	var dir := -camera.global_transform.basis.z
	var extra := _cam_dist * _tp_blend
	var hit := world3d.dixi_on_ray(from, dir, REACH_M + 0.6 + extra)
	if hit == null:
		return null
	if world.player.pos.distance_to(hit.dixi.door_pos()) > world.player_reach:
		return null
	return hit


## Nach world.tick: Wände/Kanten, Höhe, Kamera, Hände, Klänge.
func after_tick(delta: float) -> void:
	_door_input(delta)
	_collide()
	_vertical(delta)
	_steps(delta)
	_update_camera(delta)
	_update_body(delta)
	var p := world.player
	var walking := _vel.length() > 0.3 and not _air
	var tool_id := str(world.data.tools[world.state.tool_tier]["id"])
	view_model.update_view(delta, {
		"pitch": pitch,
		"walking": walking,
		"bob": _step_phase,
		"cleaning": p.state == Actor.State.WORKING,
		"tool": tool_id,
		"smoking": p.cig_active > 0.0 or p.state == Actor.State.SMOKING,
		"inside": p.state == Actor.State.IN_DIXI,
		"fallen": _fall,
		"stench": clampf(p.stench / world.data.num("stench", "max", 100.0), 0.0, 1.0),
		"mask": 0 if third_person else world.state.mask_tier,
		"sick": _sick,
		"boots": world.state.upgrade_level("rubber_boots") > 0,
		"target_text": _target_text(),
		"target_progress": _target_progress(),
		"third": third_person,
		"dip": _dip,
	})
	var spraying := p.state == Actor.State.WORKING and target != null and tool_id in ["pressure_washer", "vacuum_truck"]
	if spraying:
		_spray(delta)
	elif _jet.emitting:
		_jet.emitting = false
	world3d.set_spraying(spraying, tool_id)
	_smoke_timer -= delta
	if p.cig_active > 0.0 and _smoke_timer <= 0.0:
		_smoke_timer = 0.9
		var vp := get_viewport().get_visible_rect().size
		var at := camera.project_position(vp * Vector2(0.37, 0.66), 0.45)
		if third_person and _body != null:
			at = _body.global_position + Vector3(0, 1.62, 0) + _body.global_transform.basis.z * 0.25
		world3d.burst(at, "cig")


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
		line += "\n" + tr("FPS_HOLD_TO_CLEAN") + "  ·  " + tr("FPS_DOOR_HINT")
	return line


func _target_progress() -> float:
	if target == null or target.dixi.stage() == 0:
		return 0.0
	var need := float(world.data.stage(target.dixi.stage())["clean_time"])
	return clampf(target.dixi.progress / maxf(need, 0.01), 0.0, 1.0)


# --------------------------------------------------------------------------
# Zusammenstöße: Hindernisse, Kanten, Wasser
# --------------------------------------------------------------------------

func _collide() -> void:
	var p := world.player
	if p.state == Actor.State.IN_DIXI:
		return
	var m := p.pos / Space.PX_PER_M
	var before := m
	for o: Array in world3d.env.obstacles_near(m):
		var c: Vector2 = o[0]
		var r: float = float(o[1]) + 0.3
		var d := m - c
		if d.length() < r:
			var n := d.normalized() if d.length() > 0.001 else Vector2.DOWN
			m = c + n * r
			# an der Wand entlang gleiten statt hängen bleiben
			var into := _vel.dot(-n)
			if into > 0.0:
				_vel += n * into
	# Zu hohe Kante (Mauer, Bühne, Kai): nicht hoch, außer im Sprung darüber
	var prev := _prev_pos / Space.PX_PER_M
	if m.distance_squared_to(prev) > 0.000001:
		var top := _foot_y + (STEP_UP if not _air else 0.05)
		if Surface.floor_at(m) > top:
			# einzeln je Achse versuchen: an der Kante entlang rutschen
			var mx := Vector2(m.x, prev.y)
			var mz := Vector2(prev.x, m.y)
			if Surface.floor_at(mx) <= top:
				m = mx
				_vel.y = 0.0
			elif Surface.floor_at(mz) <= top:
				m = mz
				_vel.x = 0.0
			else:
				m = prev
				_vel = Vector2.ZERO
	# Nicht zu tief in den See: knietief waten geht, tiefer nicht
	if Space.terrain != null and Surface.floor_at(m) < WorldLayout.WATER_Y - WADE_DEPTH:
		if _last_dry.is_finite():
			m = _last_dry / Space.PX_PER_M
			_vel *= 0.3
	if m != before:
		p.pos = world.bounds_clamp(m * Space.PX_PER_M)
	if Space.terrain == null or Surface.floor_at(p.pos / Space.PX_PER_M) >= WorldLayout.WATER_Y - WADE_DEPTH:
		_last_dry = p.pos
	if p.state == Actor.State.WALKING and p.target_pos.distance_to(p.pos) > 60.0:
		p.target_pos = p.pos


## Wassertiefe unter den Füßen (m), 0 an Land.
func _water_depth() -> float:
	if Space.terrain == null:
		return 0.0
	return maxf(0.0, WorldLayout.WATER_Y - Surface.floor_at(world.player.pos / Space.PX_PER_M))


# --------------------------------------------------------------------------
# Höhe: Springen, Fallen, Landen
# --------------------------------------------------------------------------

func _vertical(delta: float) -> void:
	var p := world.player
	var gy := Surface.floor_at(p.pos / Space.PX_PER_M)
	_jump_buf = maxf(0.0, _jump_buf - delta)
	var can_jump := not p.is_stunned() and p.state != Actor.State.IN_DIXI and not p.driving \
			and p.state != Actor.State.WORKING and look_enabled
	if not _started or (absf(gy - _foot_y) > 6.0 and not _air):
		_started = true
		_foot_y = gy
		_foot_vis = gy
	if _air:
		_air_time += delta
		_coyote = maxf(0.0, _coyote - delta)
		_vy -= GRAVITY * (FALL_MUL if _vy < 0.0 else 1.0) * delta
		_vy = maxf(_vy, -30.0)
		_foot_y += _vy * delta
		if _jump_buf > 0.0 and _coyote > 0.0 and can_jump:
			_jump()
		elif _foot_y <= gy:
			_land(-_vy)
			_foot_y = gy
	else:
		if gy < _foot_y - STEP_DOWN:
			# Kante: abheben (mit kurzer "Coyote"-Zeit zum Springen)
			_air = true
			_air_time = 0.0
			_vy = 0.0
			_coyote = COYOTE
		else:
			_foot_y = gy
		if _jump_buf > 0.0 and can_jump:
			_jump()
	# Kamera folgt Stufen weich, Sprünge direkt
	if _air:
		_foot_vis = _foot_y
	else:
		var k := 1.0 - exp(-(16.0 if _foot_y > _foot_vis else 24.0) * delta)
		_foot_vis = lerpf(_foot_vis, _foot_y, k)
		if absf(_foot_vis - _foot_y) > 1.5:
			_foot_vis = _foot_y
	# Landung federt nach (gedämpfte Feder)
	var spring := 150.0
	var damp := 2.0 * sqrt(spring) * 0.72
	_dip_v += (-spring * _dip - damp * _dip_v) * delta
	_dip += _dip_v * delta
	_dip = clampf(_dip, -0.28, 0.08)


func _jump() -> void:
	_jump_buf = 0.0
	_coyote = 0.0
	_air = true
	_air_time = 0.0
	_vy = sqrt(2.0 * GRAVITY * JUMP_HEIGHT) * lerpf(1.0, 0.8, _crouch)
	_dip_v -= 0.35
	Audio.step(_surface, -4.0, 0.0, _sprint > 0.5)
	Audio.play("cloth", 0.08, -10.0)


func _land(impact: float) -> void:
	_air = false
	_vy = 0.0
	var hard := clampf((impact - 2.0) / 7.0, 0.0, 1.0)
	_dip_v -= clampf(impact * 0.32, 0.25, 2.6)
	if _air_time > 0.12 or impact > 2.5:
		_surface = Surface.kind_at(world.player.pos / Space.PX_PER_M)
		Audio.land(_surface, lerpf(-4.0, 3.0, hard))
		if hard > 0.15:
			Audio.play("land_thump", 0.06, lerpf(-14.0, -2.0, hard))
		if hard > 0.7:
			_shake = 0.5
			Audio.play("grunt", 0.1, -6.0)
	# Schwung beim Aufkommen etwas bremsen
	_vel *= lerpf(0.92, 0.55, hard)
	_air_time = 0.0


# --------------------------------------------------------------------------
# Schritte: Takt aus der zurückgelegten Strecke, Klang je Boden
# --------------------------------------------------------------------------

func _steps(delta: float) -> void:
	var p := world.player
	var moved := (p.pos - _prev_pos).length() / Space.PX_PER_M
	var spd := moved / maxf(delta, 0.0001)
	if p.state == Actor.State.IN_DIXI or p.driving:
		spd = 0.0
	_surface_timer -= delta
	if _surface_timer <= 0.0:
		_surface_timer = 0.12
		_surface = Surface.kind_at(p.pos / Space.PX_PER_M)
	var base := world.mod("move_speed") / Space.PX_PER_M
	var grounded := not _air
	_bob_amt = move_toward(_bob_amt, clampf(spd / base, 0.0, 1.7) if grounded and spd > 0.25 else 0.0, delta * 5.0)
	if grounded and spd > 0.25:
		var stride := lerpf(STRIDE_WALK, STRIDE_SPRINT, _sprint) * lerpf(1.0, 0.72, _crouch)
		var before := int(floor(_step_phase / PI))
		_step_phase += moved / stride * PI
		if int(floor(_step_phase / PI)) != before:
			_footstep(spd / base)
	elif grounded:
		# Füße zusammen: Phase sanft auf den nächsten Schritt
		var rest := roundf(_step_phase / PI) * PI
		_step_phase = lerpf(_step_phase, rest, 1.0 - exp(-8.0 * delta))
	# Gras-Rascheln: Wiese, Acker, Waldboden – lauter mit Tempo
	var swishy := _surface in [Surface.GRASS, Surface.FOREST, Surface.SOIL]
	var want := -60.0
	if swishy and grounded and spd > 0.3:
		want = lerpf(-30.0, -15.0, clampf(spd / (base * SPRINT_MUL), 0.0, 1.0)) - _crouch * 6.0
	_swish.volume_db = lerpf(_swish.volume_db, want, 1.0 - exp(-6.0 * delta))
	if want > -59.0 and not _swish.playing:
		_swish.play(randf() * 2.0)
	elif _swish.volume_db < -55.0 and _swish.playing:
		_swish.stop()
	# Außer Atem nach langem Sprinten
	if _sprint > 0.9 and spd > base * 1.3:
		_breath_timer += delta
	else:
		_breath_timer = maxf(0.0, _breath_timer - delta * 0.5)
	if _breath_timer > 6.0:
		_breath_timer = 3.5
		Audio.play("breath", 0.1, -12.0)


func _footstep(intensity: float) -> void:
	var vol := lerpf(-9.0, 0.0, clampf((intensity - 0.4) / 1.2, 0.0, 1.0)) - _crouch * 7.0
	Audio.step(_surface, vol, 0.0, _sprint > 0.5 and intensity > 1.25)
	# im Wasser: Spritzer an der Oberfläche
	var depth := _water_depth()
	if depth > 0.02:
		var at := Space.to3(world.player.pos, WorldLayout.WATER_Y + 0.03)
		world3d.burst(at + Vector3(-sin(yaw), 0, -cos(yaw)) * 0.25, "splash", Vector3.UP)
		Audio.step(Surface.WATER, vol - 4.0 + depth * 6.0, 0.08)
	# nasse Stelle: patscht leise mit, danach ein paar nasse Abdrücke
	if world3d.wet != null and world3d.wet.footstep(Space.to3(world.player.pos, _foot_y), yaw):
		Audio.step(Surface.WATER, vol - 7.0)


# --------------------------------------------------------------------------
# Kamera
# --------------------------------------------------------------------------

func _update_camera(delta: float) -> void:
	var p := world.player
	_shake = maxf(0.0, _shake - delta * 2.5)
	var falling := p.state == Actor.State.SLIPPING
	_fall = move_toward(_fall, 1.0 if falling else 0.0, delta * (5.0 if falling else 1.6))
	var puking := p.state == Actor.State.PUKING
	_sick = move_toward(_sick, 1.0 if puking else 0.0, delta * (3.0 if puking else 0.8))
	var inside := p.state == Actor.State.IN_DIXI and p.inside_dixi != null
	_tp_blend = move_toward(_tp_blend, 1.0 if third_person and not inside else 0.0, delta * 4.0)
	var feet := Space.to3(p.pos, _foot_vis)
	var eye_h := Space.EYE_HEIGHT - 0.55 * _crouch
	var eye := feet + Vector3(0, eye_h, 0)
	var look_pitch := pitch
	var roll := 0.0
	if inside:
		# Drinnen sitzen, mit Blick auf die geschlossene Tür
		var d := p.inside_dixi
		eye = Space.to3(d.pos, 1.15) + Vector3(0, 0, -Dixi3D.D + 0.45)
		if not _was_inside:
			yaw = PI
			pitch = -0.15
	_was_inside = inside
	# Kopfwippen im Schritt-Takt: unten beim Auftreten, oben dazwischen; leicht seitlich
	var s := fposmod(_step_phase / PI, 1.0)
	var bob_scale := Settings.head_bob * (1.0 - _tp_blend)
	var amp := 0.02 * _bob_amt * bob_scale
	eye.y += -cos(TAU * s) * amp + _dip
	var side := sin(_step_phase) * 0.011 * _bob_amt * bob_scale
	eye += Vector3(cos(yaw), 0, -sin(yaw)) * side
	roll += sin(_step_phase) * 0.0035 * _bob_amt * bob_scale
	# Seitlich laufen: Kamera kippt minimal mit
	var right := Vector2(cos(yaw), -sin(yaw))
	var lateral := _vel.dot(right)
	_tilt = lerpf(_tilt, clampf(-lateral * 0.008, -0.03, 0.03) * bob_scale, 1.0 - exp(-8.0 * delta))
	roll += _tilt
	# Ausgerutscht: hinfallen, Blick in den Himmel
	var f := ease(_fall, -1.8)
	eye.y = lerpf(eye.y, 0.45 + _foot_vis, f)
	look_pitch = lerpf(look_pitch, 0.95, f)
	roll += 0.35 * f
	# Kotzen: Kopf nach unten, zittern
	look_pitch = lerpf(look_pitch, -0.95, ease(_sick, -1.6) * 0.9)
	var shake := _shake + _sick * 0.25
	if shake > 0.0:
		var t := Time.get_ticks_msec() / 1000.0
		look_pitch += sin(t * 37.0) * 0.012 * shake
		roll += sin(t * 29.0) * 0.012 * shake
	var view := Basis.from_euler(Vector3(look_pitch, yaw, roll))
	if _tp_blend > 0.001:
		# Über die Schulter: Drehpunkt hinter dem Kopf, Kamera auf Abstand, nicht durch Wände/Hügel
		var pivot := feet + Vector3(0, 1.55 - 0.4 * _crouch, 0) + Vector3(0, _dip * 0.5, 0)
		var want := 3.2 + 0.6 * _sprint
		var off := view * Vector3(0.55, 0.2, want)
		var free := _free_distance(pivot, off.normalized(), off.length())
		var k := 1.0 - exp(-(18.0 if free < _cam_dist else 4.0) * delta) if delta > 0.0 else 1.0
		_cam_dist = lerpf(_cam_dist, free, k)
		var tp := pivot + off.normalized() * _cam_dist
		eye = eye.lerp(tp, ease(_tp_blend, -1.6))
	camera.position = eye
	camera.basis = view
	var fov_target := BASE_FOV * Settings.fov_scale + 7.0 * _sprint * clampf(_vel.length() / 3.0, 0.0, 1.0)
	camera.fov = lerpf(camera.fov, fov_target, 1.0 - exp(-6.0 * delta)) if delta > 0.0 else fov_target


## Wie weit die Kamera von `from` in Richtung `dir` darf, bevor sie in Gelände oder Hindernis steckt.
func _free_distance(from: Vector3, dir: Vector3, max_d: float) -> float:
	var d := 0.25
	while d <= max_d:
		var q := from + dir * d
		var q2 := Vector2(q.x, q.z)
		if Surface.floor_at(q2) > q.y - 0.25:
			return maxf(0.6, d - 0.3)
		for o: Array in world3d.env.obstacles_near(q2):
			var c: Vector2 = o[0]
			var r: float = float(o[1])
			if r > 0.35 and q2.distance_to(c) < r * 0.85 and q.y < 3.2:
				return maxf(0.6, d - 0.35)
		d += 0.2
	return max_d


# --------------------------------------------------------------------------
# Eigener Körper in der Ansicht von hinten
# --------------------------------------------------------------------------

func _update_body(delta: float) -> void:
	if _body == null:
		return
	var p := world.player
	var inside := p.state == Actor.State.IN_DIXI
	_body.visible = third_person and _tp_blend > 0.05 and not inside and not p.driving
	if not _body.visible:
		return
	_body.global_position = Space.to3(p.pos, _foot_vis)
	var spd := _vel.length()
	var face := Vector3(_vel.x, 0, _vel.y)
	if p.state == Actor.State.WORKING or spd < 0.3:
		face = Vector3(-sin(yaw), 0, -cos(yaw))
	_body.face(face, delta, 10.0 if spd > 0.3 else 5.0)
	var anim := "idle_neutral_01"
	var rate := 1.0
	match p.state:
		Actor.State.WORKING:
			anim = "work_mid"
		Actor.State.PUKING:
			anim = "idle_cough_01"
		Actor.State.SLIPPING:
			anim = "crouch_idle"
		Actor.State.SMOKING:
			anim = "idle_waiting_01"
		_:
			if _air:
				anim = _body.current()
				rate = 0.25
			elif spd > 0.3:
				var fast := spd > 3.4
				anim = "walk_fast_01" if fast else "walk_neutral_01"
				rate = clampf(spd / maxf(_body.walk_speed(anim), 0.3), 0.5, 2.2)
			elif _crouch > 0.5:
				anim = "crouch_idle"
	_body.play(anim, rate)


# --------------------------------------------------------------------------
# Hochdruckreiniger
# --------------------------------------------------------------------------

func _make_jet() -> void:
	_jet = CPUParticles3D.new()
	_jet.amount = 220
	_jet.lifetime = 0.22
	_jet.emitting = false
	_jet.spread = 1.1
	_jet.initial_velocity_min = 15.0
	_jet.initial_velocity_max = 18.0
	_jet.gravity = Vector3(0, -6.0, 0)
	_jet.particle_flag_align_y = true
	_jet.scale_amount_min = 0.6
	_jet.scale_amount_max = 1.4
	var streak := CapsuleMesh.new()
	streak.radius = 0.0045
	streak.height = 0.26
	streak.radial_segments = 4
	streak.rings = 1
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.88, 0.94, 1.0, 0.45)
	streak.material = m
	_jet.mesh = streak
	world3d.add_child(_jet)


## Strahl von der Düse zum Fadenkreuz, Nebel und Spritzer am Aufprall.
func _spray(delta: float) -> void:
	var vp := get_viewport().get_visible_rect().size
	var from := camera.project_position(vp * Vector2(0.6, 0.64), 0.55)
	if third_person and _body != null:
		from = _body.global_position + Vector3(0, 1.0, 0) + _body.global_transform.basis.z * 0.55 \
				+ _body.global_transform.basis.x * -0.18
	var fwd := -camera.global_transform.basis.z
	# Treffpunkt auf der Dixi-Wand (aus dem Zielstrahl), sonst Reichweite
	var hit := world3d.last_ray_hit if target != null else camera.global_position + fwd * REACH_M
	_jet.global_position = from
	_jet.direction = (hit - from).normalized()
	_jet.initial_velocity_min = clampf(from.distance_to(hit) / 0.16, 10.0, 22.0)
	_jet.initial_velocity_max = _jet.initial_velocity_min * 1.15
	_jet.emitting = true
	world3d.spray_hit = hit
	_mist_timer -= delta
	if _mist_timer <= 0.0:
		_mist_timer = 0.06
		world3d.burst(hit - fwd * 0.05, "mist", -fwd)
		if randf() < 0.5:
			world3d.burst(hit - fwd * 0.04, "spatter", -fwd)


func _on_effect(kind: String) -> void:
	match kind:
		"puke":
			_shake = 1.0
			var at := camera.global_position + Vector3(-sin(yaw), -0.3, -cos(yaw)) * 0.35
			get_tree().create_timer(0.5).timeout.connect(func() -> void:
				world3d.burst(at, "puke", Vector3(-sin(yaw), -0.6, -cos(yaw))))
		"slip":
			_shake = 0.6
			_vel = Vector2.ZERO
		"smoke":
			_smoke_timer = 0.3
