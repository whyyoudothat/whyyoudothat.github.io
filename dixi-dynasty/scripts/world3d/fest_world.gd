class_name FestWorld
extends Node3D
## Baut die sichtbare 3D-Welt aus dem World-Modell und reagiert auf dessen Ereignisse.
## Die Spiel-Logik selbst bleibt unverändert in World (2D, Pixel).

signal coins_earned(world_pos: Vector2, amount: float)
signal player_effect(kind: String)

var world: World
var env: FestivalEnv
var dixi_nodes: Array[Dixi3D] = []
var _workers: Dictionary = {}
var _guests: Dictionary = {}
var _puddles: Dictionary = {}
var _puddle_shader: Shader
var _noise: NoiseTexture2D
var _t: float = 0.0
## Wo der Strahl des Spielers auftrifft (Hochdruckreiniger/Sauger)
var spray_hit := Vector3.ZERO
## Treffpunkt des letzten erfolgreichen dixi_on_ray
var last_ray_hit := Vector3.ZERO
var _spray_motor: AudioStreamPlayer3D
var _spray_hiss: AudioStreamPlayer3D
var _spray_level: float = 0.0
var _spray_tool: String = ""
var wet: WetSpots  ## nasse Stellen vom Hochdruckreiniger, nasse Fußabdrücke


func setup(p_world: World) -> void:
	world = p_world
	env = FestivalEnv.new()
	add_child(env)
	wet = WetSpots.new()
	add_child(wet)
	env.setup(world)
	Human3D.prefetch()
	for d in world.dixis:
		var n := Dixi3D.new()
		add_child(n)
		n.setup(world, d)
		dixi_nodes.append(n)
	for w in world.workers:
		_add_worker(w)
	_puddle_shader = load("res://shaders/puddle.gdshader")
	_noise = NoiseTexture2D.new()
	_noise.seamless = true
	_noise.noise = FastNoiseLite.new()
	world.dixi_cleaned.connect(_on_cleaned)
	world.actor_puked.connect(_on_puked)
	world.actor_slipped.connect(_on_slipped)
	world.actor_smoked.connect(_on_smoked)
	world.actor_entered_dixi.connect(_on_entered)
	world.actor_left_dixi.connect(_on_left)
	world.guest_finished.connect(_on_guest_finished)
	world.worker_hired.connect(_on_worker_hired)
	world.worker_leveled.connect(_on_worker_leveled)
	world.dixi_added.connect(_on_dixi_added)


## Neu geliefertes Dixi aufstellen (mit kleinem "Plopp").
func _on_dixi_added(d: Dixi) -> void:
	var n := Dixi3D.new()
	add_child(n)
	n.setup(world, d)
	dixi_nodes.append(n)
	burst(Space.to3(d.door_pos(), 1.0), "sparkle")


func to_screen(p: Vector2) -> Vector2:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return Vector2.ZERO
	var v := Space.to3(p, 1.2)
	if cam.is_position_behind(v):
		return get_viewport().get_visible_rect().size / 2.0
	return cam.unproject_position(v)


## Welches Dixi liegt auf dem Strahl (Blick des Spielers)? Mit Abstand.
func dixi_on_ray(from: Vector3, dir: Vector3, max_dist: float) -> Dixi3D:
	var best: Dixi3D = null
	var best_d := max_dist
	for n in dixi_nodes:
		var hit: Variant = n.hit_box().intersects_ray(from, dir)
		if hit is Vector3:
			var d := from.distance_to(hit as Vector3)
			if d < best_d:
				best_d = d
				best = n
				last_ray_hit = hit as Vector3
	return best


## Klang von Hochdruckreiniger (Motor + Zischen am Aufprall) bzw. Saugschlauch.
## Läuft weich an und aus, damit nichts knackt.
func set_spraying(on: bool, tool_id: String) -> void:
	if _spray_motor == null:
		_spray_motor = AudioStreamPlayer3D.new()
		_spray_motor.bus = &"SFX"
		_spray_motor.unit_size = 3.0
		_spray_motor.max_distance = 40.0
		add_child(_spray_motor)
		_spray_hiss = AudioStreamPlayer3D.new()
		_spray_hiss.bus = &"SFX"
		_spray_hiss.unit_size = 3.5
		_spray_hiss.max_distance = 40.0
		add_child(_spray_hiss)
	var dt := get_process_delta_time()
	if on and tool_id != _spray_tool:
		_spray_tool = tool_id
		var vac := tool_id == "vacuum_truck"
		_spray_motor.stream = Audio.loop_stream("vacuum" if vac else "washer_motor")
		_spray_hiss.stream = Audio.loop_stream("vacuum" if vac else "washer_spray")
	_spray_level = move_toward(_spray_level, 1.0 if on else 0.0, dt * (6.0 if on else 4.0))
	if _spray_level <= 0.001:
		if _spray_motor.playing:
			_spray_motor.stop()
			_spray_hiss.stop()
		return
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		# Gerät steht neben dem Spieler auf dem Boden
		_spray_motor.global_position = cam.global_position + Vector3(0, -1.2, 0) + cam.global_transform.basis.x * 0.8
	_spray_hiss.global_position = spray_hit
	# Wasser läuft an der Wand herunter: am Fuß wird der Boden nass
	if on and _spray_tool == "pressure_washer" and cam != null:
		var back := cam.global_position - spray_hit
		back.y = 0.0
		var foot := spray_hit + back.normalized() * 0.3
		wet.spraying(foot, Surface.floor_at(Vector2(foot.x, foot.z)), dt)
	if not _spray_motor.playing:
		_spray_motor.play(randf())
		_spray_hiss.play(randf())
	# Anlaufen/Auslaufen hört man an der Tonhöhe
	var lvl := ease(_spray_level, 0.6)
	_spray_motor.pitch_scale = lerpf(0.7, 1.0, lvl)
	_spray_motor.volume_db = linear_to_db(maxf(lvl, 0.001)) - (2.0 if _spray_tool == "vacuum_truck" else 4.0)
	_spray_hiss.volume_db = linear_to_db(maxf(lvl, 0.001)) + (-6.0 if _spray_tool == "vacuum_truck" else 0.0)
	_spray_hiss.pitch_scale = lerpf(0.85, 1.0, lvl)


func _process(delta: float) -> void:
	_t += delta
	Human3D.poll_prefetch()
	var cam := _cam_pos()
	for w: Actor in _workers:
		var node: Node3D = _workers[w]
		var far := Space.to3(w.pos).distance_to(cam) > PEOPLE_FAR
		node.process_mode = Node.PROCESS_MODE_DISABLED if far else Node.PROCESS_MODE_INHERIT
		if far:
			node.visible = false
			continue
		if node is Human3D:
			_update_worker_3d(w, node as Human3D, delta)
		else:
			_update_worker(w, node as Person3D)
	_sync_guests(delta)
	_sync_puddles()


# --------------------------------------------------------------------------
# Mitarbeiter
# --------------------------------------------------------------------------

const WORKER_AVATARS: Array[String] = ["Construction_Male_08", "Construction_Male_07", "Construction_Female_01", "Construction_Male_01"]


func _add_worker(a: Actor) -> void:
	if Human3D.has_people():
		var h := Human3D.new()
		add_child(h)
		var list := WORKER_AVATARS.filter(func(n: String) -> bool: return ResourceLoader.exists(Human3D.PEOPLE + n + "/" + n + ".fbx"))
		h.setup(list[maxi(a.worker_index, 0) % list.size()] if not list.is_empty() else Human3D.available()[0])
		_workers[a] = h
		_update_worker_3d(a, h, 1.0)
		return
	var p := Person3D.new()
	p.height_m = 1.8
	add_child(p)
	_workers[a] = p
	_update_worker(a, p)


func _update_worker_3d(a: Actor, h: Human3D, delta: float) -> void:
	h.visible = a.state != Actor.State.IN_DIXI
	h.position = Space.to3(a.pos)
	var speed := 1.0
	match a.state:
		Actor.State.WALKING:
			var anim := "walk_drunk" if a.stench > 70.0 else "walk_neutral_01"
			var real := world.mod("worker_move_speed") / Space.PX_PER_M
			speed = clampf(real / maxf(h.walk_speed(anim), 0.1), 0.6, 1.8)
			h.play(anim, speed)
			h.face(Vector3(a.move_dir.x, 0, a.move_dir.y), delta)
		Actor.State.WORKING:
			h.play("work_mid", 1.6)
			h.face(Vector3(0, 0, -1), delta)
		Actor.State.PUKING:
			h.play("idle_cough_01", 1.2)
		Actor.State.SLIPPING:
			h.play("crouch_idle")
		Actor.State.SMOKING:
			h.play("idle_neutral_02")
		_:
			h.play("idle_look_around_01" if a.worker_index % 2 == 0 else "idle_neutral_01")
	var ratio := clampf(a.stench / world.data.num("stench", "max", 100.0), 0.0, 1.0)
	h.set_look(Color.WHITE.lerp(Color(0.85, 1.0, 0.75), ratio * 0.5), 1.0)


func _update_worker(a: Actor, p: Person3D) -> void:
	p.visible = a.state != Actor.State.IN_DIXI
	p.position = Space.to3(a.pos)
	if a.move_dir.length_squared() > 0.01:
		p.facing_dir = Vector3(a.move_dir.x, 0, a.move_dir.y)
	elif a.task_dixi != null:
		p.facing_dir = Vector3(0, 0, -1)
	var pose := "idle"
	match a.state:
		Actor.State.PUKING:
			pose = "puke"
		Actor.State.SLIPPING:
			pose = "slip"
		Actor.State.SMOKING:
			pose = "smoke"
		Actor.State.WORKING:
			pose = "clean"
		Actor.State.WALKING:
			pose = "walk%d" % (1 + int(_t * 3.2 + a.worker_index) % 2)
	var mask: int = world.state.worker_mask_tier
	var ids: Array[String] = []
	for m in range(mask, 0, -1):
		ids.append("worker_m%d_%s" % [m, pose])
	ids.append("worker_" + pose)
	ids.append("worker_idle")
	p.show_photo(ids, Person3D.pose_scale(pose))
	var ratio := clampf(a.stench / world.data.num("stench", "max", 100.0), 0.0, 1.0)
	p.set_tint(Color.WHITE.lerp(Color(0.82, 1.0, 0.72), ratio * 0.6))


# --------------------------------------------------------------------------
# Besucher
# --------------------------------------------------------------------------

func _guest_avatars() -> Array[String]:
	var out: Array[String] = []
	for n in Human3D.available():
		if not n.begins_with("Construction"):
			out.append(n)
	return out


const PEOPLE_NEAR := 95.0
const PEOPLE_FAR := 120.0
## So nah (m) kommen Festbesucher dem Spieler höchstens.
const PERSONAL_SPACE := 0.85


func _cam_pos() -> Vector3:
	var cam := get_viewport().get_camera_3d()
	return cam.global_position if cam != null else Space.to3(world.player.pos)


func _sync_guests(delta: float) -> void:
	var use_3d := Human3D.has_people()
	var pool: Array[String] = []
	if use_3d:
		pool = _guest_avatars()
	var n := Art.count("guest")
	var cam := _cam_pos()
	var made := 0
	for g in world.guests:
		if _guests.has(g):
			continue
		# Nur Leute in der Nähe der Kamera bekommen einen 3D-Körper.
		if Space.to3(g.pos).distance_to(cam) > PEOPLE_NEAR or made >= 3:
			continue
		made += 1
		var used: Array = []
		for other: Node3D in _guests.values():
			used.append(other.get_meta("art", ""))
		if use_3d and not pool.is_empty():
			var avatar := pool[g.look % pool.size()]
			for i in pool.size():
				var c := pool[(g.look + i * 7) % pool.size()]
				if not used.has(c):
					avatar = c
					break
			var h := Human3D.new()
			add_child(h)
			h.setup(avatar)
			h.set_meta("art", avatar)
			h.set_meta("alpha", 0.0)
			h.set_look(Color.WHITE, 0.0)
			# Gang passend zur Person: manche schlendern, manche sind angetrunken
			var gaits: Array[String] = ["walk_neutral_01", "walk_neutral_01", "walk_slow_01", "walk_fast_01", "walk_drunk"]
			h.set_meta("gait", gaits[g.look % gaits.size()])
			_guests[g] = h
		else:
			var p := Person3D.new()
			p.height_m = 1.62 + float(g.look % 23) / 100.0
			add_child(p)
			p.set_alpha(0.0)
			var art := 1 + g.look % maxi(n, 1)
			for i in n:
				var c := 1 + (g.look + i) % n
				if not used.has(c):
					art = c
					break
			p.set_meta("art", art)
			_guests[g] = p
	for g: Guest in _guests.keys():
		var node: Node3D = _guests[g]
		if not world.guests.has(g) or Space.to3(g.pos).distance_to(cam) > PEOPLE_FAR:
			node.queue_free()
			_guests.erase(g)
			continue
		if node is Human3D:
			_update_guest_3d(g, node as Human3D, delta)
		else:
			_update_guest_photo(g, node as Person3D, delta)


func _update_guest_3d(g: Guest, h: Human3D, delta: float) -> void:
	# Sprünge der Logik (z. B. aus der Schlange direkt an die Tür) als kurzes
	# Gehen zeigen statt als Teleport
	var want := Space.to3(g.pos)
	# Abstand halten: Leute gehen um einen herum statt durch einen (und die
	# Kamera) hindurch; nur die Darstellung weicht aus, die Logik bleibt gleich
	var away := want - Space.to3(world.player.pos)
	away.y = 0.0
	var dodge := Vector3.ZERO
	if away.length() < PERSONAL_SPACE:
		var side := away.normalized() if away.length() > 0.02 else Vector3(1, 0, 0)
		dodge = side * (PERSONAL_SPACE - away.length())
	var cur: Vector3 = h.get_meta("dodge", Vector3.ZERO)
	cur = cur.move_toward(dodge, delta * 2.0)
	h.set_meta("dodge", cur)
	want += cur
	var stepping := false
	if not h.has_meta("placed"):
		h.set_meta("placed", true)
		h.position = want
	elif h.position.distance_to(want) > 0.2:
		var dir := want - h.position
		h.position = h.position.move_toward(want, delta * 1.5)
		h.play("walk_neutral_01", 1.0)
		h.face(Vector3(dir.x, 0, dir.z), delta, 8.0)
		stepping = true
	else:
		h.position = want
	var to := g.target - g.pos
	var waiting := g.state == Guest.State.WAITING
	if stepping:
		pass
	elif waiting:
		# Ungeduldig werden: erst warten, dann nervös, ganz lange: an der Tür klopfen
		var anim := "idle_waiting_01"
		if g.waited > 25.0:
			anim = "idle_nervous_01"
		if g.waited > 12.0 and g.dixi != null and g.dixi.occupant != null and fmod(g.waited, 20.0) < 3.5 \
				and g.pos.distance_to(g.dixi.door_pos()) < 80.0:
			anim = "knock_door"
		h.play(anim, 1.0, float(g.look % 17))
		if g.dixi != null:
			var d := g.dixi.door_pos() - g.pos
			h.face(Vector3(d.x, 0, d.y), delta, 4.0)
	elif to.length() > 1.0:
		var gait: String = h.get_meta("gait", "walk_neutral_01")
		if g.disgusted and g.state == Guest.State.LEAVING:
			gait = "walk_fast_01"
		var real := g.speed / Space.PX_PER_M
		h.play(gait, clampf(real / maxf(h.walk_speed(gait), 0.1), 0.6, 1.8))
		h.face(Vector3(to.x, 0, to.y), delta)
	else:
		h.play("idle_look_around_01")
	var inside := g.state == Guest.State.INSIDE and not stepping
	var target_alpha := 0.0 if inside or g.done else 1.0
	var a := move_toward(float(h.get_meta("alpha", 0.0)), target_alpha, delta * 4.0)
	h.set_meta("alpha", a)
	var tint := Color(0.86, 1.0, 0.8) if g.disgusted and g.state == Guest.State.LEAVING else Color.WHITE
	h.set_look(tint, a)


func _update_guest_photo(g: Guest, p: Person3D, delta: float) -> void:
	p.position = Space.to3(g.pos)
	var to := g.target - g.pos
	if to.length() > 1.0:
		p.facing_dir = Vector3(to.x, 0, to.y)
	var waiting := g.state == Guest.State.WAITING
	var id := "guest_%d" % int(p.get_meta("art", 1))
	var ids: Array[String] = [id]
	if waiting:
		ids.push_front(id + "_wait")
	p.show_photo(ids)
	var target_alpha := 0.0 if g.state == Guest.State.INSIDE or g.done else 1.0
	var a := move_toward(p.sprite.modulate.a, target_alpha, delta * 4.0)
	var tint := Color(0.85, 1.0, 0.78) if g.disgusted and g.state == Guest.State.LEAVING else Color.WHITE
	p.set_tint(tint)
	p.set_alpha(a)
	if waiting:
		p.sprite.position.x = sin(_t * 9.0 + g.look) * 0.03


# --------------------------------------------------------------------------
# Pfützen
# --------------------------------------------------------------------------

func _sync_puddles() -> void:
	for pd in world.puddles:
		if not _puddles.has(pd):
			var q := QuadMesh.new()
			var r := pd.radius / Space.PX_PER_M * 2.2
			q.size = Vector2(r * 2.0, r * 2.0)
			q.orientation = PlaneMesh.FACE_Y
			var m := ShaderMaterial.new()
			m.shader = _puddle_shader
			m.set_shader_parameter("seed", float(pd.seed_value % 97) / 13.0)
			m.set_shader_parameter("noise", _noise)
			q.material = m
			var mi := MeshKit.node(q, Space.to3(pd.pos, 0.015))
			mi.rotation.y = float(pd.seed_value % 360)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mi)
			_puddles[pd] = mi
	for pd: Puddle in _puddles.keys():
		var mi: MeshInstance3D = _puddles[pd]
		if not world.puddles.has(pd):
			mi.queue_free()
			_puddles.erase(pd)
			continue
		var m := (mi.mesh as QuadMesh).material as ShaderMaterial
		m.set_shader_parameter("fade", clampf(pd.life / 3.0, 0.0, 1.0))


# --------------------------------------------------------------------------
# Effekte
# --------------------------------------------------------------------------

func float_text(at: Vector3, text: String, color: Color, size: int = 64) -> void:
	var l := Label3D.new()
	l.text = text
	l.modulate = color
	l.outline_modulate = Color(0, 0, 0, 0.8)
	l.font_size = size
	l.outline_size = 12
	l.pixel_size = 0.0035
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.position = at
	add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", at.y + 0.7, 1.3).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.5).set_delay(0.8)
	tw.tween_callback(l.queue_free)


## Kurzer Partikel-Ausstoß (Glanz, Spritzer, Kotze, Gestank).
func burst(at: Vector3, kind: String, dir: Vector3 = Vector3.UP) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.85
	p.position = at
	var q := QuadMesh.new()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = MeshKit.soft_dot(32, Color(1, 1, 1, 1), Color(1, 1, 1, 0))
	q.material = m
	p.mesh = q
	p.direction = dir
	match kind:
		"sparkle":
			q.size = Vector2(0.05, 0.05)
			p.amount = 24
			p.lifetime = 0.8
			p.spread = 180.0
			p.initial_velocity_min = 0.6
			p.initial_velocity_max = 1.6
			p.gravity = Vector3(0, -0.5, 0)
			p.color = Color(1, 1, 1, 0.9)
		"splash":
			q.size = Vector2(0.05, 0.05)
			p.amount = 20
			p.lifetime = 0.6
			p.spread = 60.0
			p.initial_velocity_min = 1.0
			p.initial_velocity_max = 2.2
			p.gravity = Vector3(0, -9.0, 0)
			p.color = Color(0.85, 0.78, 0.4, 0.7)
		"mist":
			# Sprühnebel und Spritzer, wo der Hochdruckstrahl auftrifft
			q.size = Vector2(0.14, 0.14)
			p.amount = 7
			p.lifetime = 0.7
			p.spread = 75.0
			p.initial_velocity_min = 0.4
			p.initial_velocity_max = 1.3
			p.damping_min = 1.5
			p.damping_max = 2.5
			p.gravity = Vector3(0, -1.2, 0)
			p.scale_amount_min = 0.5
			p.scale_amount_max = 1.6
			p.color = Color(0.92, 0.96, 1.0, 0.2)
		"spatter":
			# Wassertropfen, die vom Plastik zurückspritzen und herunterfallen
			q.size = Vector2(0.025, 0.025)
			p.amount = 14
			p.lifetime = 0.55
			p.spread = 55.0
			p.initial_velocity_min = 1.2
			p.initial_velocity_max = 3.2
			p.gravity = Vector3(0, -9.8, 0)
			p.color = Color(0.85, 0.92, 1.0, 0.55)
		"puke":
			q.size = Vector2(0.07, 0.07)
			p.amount = 60
			p.lifetime = 0.9
			p.explosiveness = 0.3
			p.spread = 14.0
			p.initial_velocity_min = 1.5
			p.initial_velocity_max = 2.6
			p.gravity = Vector3(0, -9.0, 0)
			p.color = Color(0.66, 0.6, 0.36, 0.95)
		"stink":
			q.size = Vector2(0.35, 0.35)
			p.amount = 10
			p.lifetime = 2.0
			p.spread = 40.0
			p.initial_velocity_min = 0.2
			p.initial_velocity_max = 0.5
			p.gravity = Vector3(0, 0.1, 0)
			p.color = Color(0.6, 0.65, 0.3, 0.25)
		"smoke":
			q.size = Vector2(0.18, 0.18)
			p.amount = 8
			p.lifetime = 2.0
			p.spread = 20.0
			p.initial_velocity_min = 0.1
			p.initial_velocity_max = 0.3
			p.gravity = Vector3(0, 0.15, 0)
			p.color = Color(0.9, 0.9, 0.9, 0.25)
		"cig":
			# eigene Kippe: dünner Rauchfaden direkt vor dem Auge
			q.size = Vector2(0.035, 0.035)
			p.amount = 6
			p.lifetime = 1.6
			p.spread = 12.0
			p.direction = Vector3.UP
			p.initial_velocity_min = 0.04
			p.initial_velocity_max = 0.1
			p.gravity = Vector3(0, 0.06, 0)
			p.color = Color(0.92, 0.92, 0.92, 0.16)
			p.explosiveness = 0.1
	add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


func _dixi_top(d: Dixi) -> Vector3:
	return Space.to3(d.pos, Dixi3D.H + 0.4) + Vector3(0, 0, -Dixi3D.D / 2.0)


func _on_cleaned(d: Dixi, reward: float, a: Actor, stage: int) -> void:
	burst(Space.to3(d.door_pos(), 1.2), "sparkle")
	var col := Color("ffe066") if stage < 3 else Color("b6ff6b")
	float_text(_dixi_top(d) + Vector3(0, 0.6, 0), "+" + Fmt.money(reward), col, [60, 60, 72, 90][stage])
	Audio.play("coin", 0.05, 0.0 if not a.is_worker else -6.0)
	Audio.play("sparkle", 0.05, -4.0)
	coins_earned.emit(d.pos + Vector2(0, -120), reward if not a.is_worker else -reward)


func _on_puked(a: Actor) -> void:
	Audio.play("puke", 0.08, 0.0 if not a.is_worker else -5.0)
	if a.is_worker:
		var p := Space.to3(a.pos, 1.3)
		get_tree().create_timer(0.4).timeout.connect(func() -> void:
			burst(p, "puke", Vector3(a.facing, -0.3, 0.2)))
	else:
		player_effect.emit("puke")


func _on_slipped(a: Actor) -> void:
	Audio.play("slip", 0.05)
	burst(Space.to3(a.pos, 0.05), "splash")
	if not a.is_worker:
		player_effect.emit("slip")


func _on_smoked(a: Actor) -> void:
	Audio.play("lighter", 0.05, 0.0 if not a.is_worker else -6.0)
	if a.is_worker:
		float_text(Space.to3(a.pos, 2.1), tr("FX_SMOKE_BREAK"), Color("dfe6e9"), 44)
	else:
		player_effect.emit("smoke")


func _on_entered(a: Actor, d: Dixi, kind: int) -> void:
	dixi_nodes[d.index].open_briefly()
	if kind == Actor.Task.PEE:
		Audio.play("pee", 0.03, -2.0)
	else:
		get_tree().create_timer(1.2).timeout.connect(func() -> void:
			Audio.play("fart", 0.12)
			burst(_dixi_top(d), "stink"))
	if not a.is_worker:
		player_effect.emit("enter")


func _on_left(a: Actor, d: Dixi, kind: int) -> void:
	dixi_nodes[d.index].open_briefly()
	var key := "FX_PEE_DONE" if kind == Actor.Task.PEE else "FX_POOP_DONE"
	float_text(_dixi_top(d) + Vector3(0, 0.3, 0), tr(key), Color("fff4e0"), 52)
	if not a.is_worker:
		player_effect.emit("leave")


func _on_guest_finished(d: Dixi, g: Guest, tip: float) -> void:
	dixi_nodes[d.index].open_briefly()
	if tip > 0.0:
		float_text(Space.to3(d.door_pos(), 1.6), "+" + Fmt.money(tip), Color("ffe066"), 44)
	if g.disgusted:
		burst(Space.to3(d.door_pos(), 1.5), "stink")
		if randf() < 0.3:
			Audio.play("gag", 0.15, -8.0)


func _on_worker_hired(a: Actor) -> void:
	_add_worker(a)
	burst(Space.to3(a.pos, 1.0), "sparkle")
	float_text(Space.to3(a.pos, 2.2), tr("FX_HIRED") % a.display_name, Color("7fe0ff"), 56)


func _on_worker_leveled(a: Actor) -> void:
	Audio.play("level_up", 0.02, -3.0)
	burst(Space.to3(a.pos, 1.2), "sparkle")
	float_text(Space.to3(a.pos, 2.3), tr("FX_LEVEL_UP") % a.level, Color("7fe0ff"), 52)
