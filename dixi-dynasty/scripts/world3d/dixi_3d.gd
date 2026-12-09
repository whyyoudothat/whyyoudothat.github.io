class_name Dixi3D
extends Node3D
## Ein Dixi in 3D: Kunststoff-Kabine mit Tür, Innenleben, Schmutz, Fliegen und Gestank.
## Ursprung = Mitte der Vorderkante am Boden, Tür zeigt nach +z (zum Spieler).

const W := 1.12
const D := 1.16
const H := 2.2
const DOOR_W := 0.9
const DOOR_H := 1.96
const STAGE_COLORS: Array[Color] = [Color("8fd694"), Color("e8d36a"), Color("f0a24a"), Color("b6ff6b")]

var world: World
var dixi: Dixi
var _door: Node3D
var _door_open: float = 0.0
var _door_pulse: float = 0.0
var _indicator: StandardMaterial3D
var _plastic: Array[GeometryInstance3D] = []
var _tag: Label3D
var _bar_bg: MeshInstance3D
var _bar_fill: MeshInstance3D
var _flies: Array[MeshInstance3D] = []
var _haze: CPUParticles3D
var _t: float = 0.0
var _shown_dirt: float = 0.0


func setup(p_world: World, p_dixi: Dixi) -> void:
	world = p_world
	dixi = p_dixi
	position = Space.to3(dixi.pos)
	_shown_dirt = dixi.dirt
	_build()


## Welt-Quader zum Anvisieren.
func hit_box() -> AABB:
	return AABB(position + Vector3(-W / 2.0, 0.0, -D), Vector3(W, H + 0.2, D + 0.05))


func open_briefly() -> void:
	_door_pulse = 1.4


func _build() -> void:
	var shader := load("res://shaders/dixi_plastic.gdshader") as Shader
	var grime := load("res://assets/3d/textures/grime/grime_0.jpg") as Texture2D
	var walls := _plastic_mat(shader, grime, Color(0.22, 0.42, 0.62), Vector3.ZERO)
	var door_mat := _plastic_mat(shader, grime, Color(0.24, 0.45, 0.66), Vector3(-DOOR_W / 2.0, 0.0, 0.0))
	var t := 0.045  # Wandstärke
	var body: Array = [
		[Vector3(0, H / 2.0 + 0.08, -D + t / 2.0), Vector3(W, H - 0.04, t)],  # Rückwand
		[Vector3(-W / 2.0 + t / 2.0, H / 2.0 + 0.08, -D / 2.0), Vector3(t, H - 0.04, D)],  # links
		[Vector3(W / 2.0 - t / 2.0, H / 2.0 + 0.08, -D / 2.0), Vector3(t, H - 0.04, D)],  # rechts
		[Vector3(-W / 2.0 + 0.055, H / 2.0 + 0.08, -0.04), Vector3(0.11, H - 0.04, 0.08)],  # Türrahmen
		[Vector3(W / 2.0 - 0.055, H / 2.0 + 0.08, -0.04), Vector3(0.11, H - 0.04, 0.08)],
		[Vector3(0, H - 0.04, -0.04), Vector3(W, 0.2, 0.08)],
	]
	# Gegossene Rippen an den Seiten (typisch für Mobiltoiletten)
	for side: float in [-1.0, 1.0]:
		for z: float in [-0.2, -0.45, -0.7, -0.95]:
			body.append([Vector3(side * (W / 2.0 + 0.012), 1.1, z), Vector3(0.025, 1.7, 0.07)])
		body.append([Vector3(side * (W / 2.0 + 0.015), 0.32, -D / 2.0), Vector3(0.03, 0.06, D - 0.1)])
	var body_node := MeshKit.node(MeshKit.boxes(body, walls))
	add_child(body_node)
	_plastic.append(body_node)
	# Sockel (dunkler) und Dach (hell, leicht durchscheinend wirkend)
	add_child(MeshKit.node(MeshKit.boxes([[Vector3(0, 0.05, -D / 2.0), Vector3(W + 0.06, 0.1, D + 0.06)]],
			MeshKit.mat(Color(0.16, 0.22, 0.3), 0.75))))
	var roof_mat := MeshKit.mat(Color(0.9, 0.92, 0.9), 0.35)
	add_child(MeshKit.node(MeshKit.boxes([
		[Vector3(0, H + 0.12, -D / 2.0), Vector3(W + 0.1, 0.1, D + 0.12)],
		[Vector3(0, H + 0.21, -D / 2.0), Vector3(W - 0.15, 0.08, D - 0.12)],
		[Vector3(W / 2.0 - 0.18, H + 0.37, -D + 0.18), Vector3(0.09, 0.26, 0.09)],  # Lüftungsrohr
	], roof_mat)))
	# Lüftungsgitter oben an den Seiten
	var dark := MeshKit.mat(Color(0.05, 0.06, 0.07), 0.9)
	var vents: Array = []
	for side: float in [-1.0, 1.0]:
		for i in 5:
			vents.append([Vector3(side * (W / 2.0 + 0.005), H - 0.18, -0.3 - i * 0.12), Vector3(0.01, 0.12, 0.05)])
	add_child(MeshKit.node(MeshKit.boxes(vents, dark)))
	_build_inside()
	_build_door(door_mat)
	_build_tag()
	_build_flies()
	_build_haze()
	add_child(MeshKit.blob_shadow(1.0, 0.5))


func _plastic_mat(shader: Shader, grime: Texture2D, color: Color, offset: Vector3) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("base_color", color)
	m.set_shader_parameter("grime", grime)
	m.set_shader_parameter("height", H)
	m.set_shader_parameter("offset", offset)
	return m


func _build_inside() -> void:
	var floor_mat := MeshKit.mat(Color(0.12, 0.14, 0.16), 0.8)
	add_child(MeshKit.node(MeshKit.boxes([[Vector3(0, 0.11, -D / 2.0), Vector3(W - 0.1, 0.02, D - 0.1)]], floor_mat)))
	var tank := MeshKit.mat(Color(0.18, 0.3, 0.45), 0.5)
	add_child(MeshKit.node(MeshKit.boxes([[Vector3(0, 0.35, -D + 0.32), Vector3(W - 0.1, 0.48, 0.56)]], tank)))
	var seat := MeshKit.mat(Color(0.08, 0.08, 0.09), 0.4)
	add_child(MeshKit.node(MeshKit.boxes([
		[Vector3(0, 0.6, -D + 0.34), Vector3(0.42, 0.03, 0.4)],
		[Vector3(0, 0.82, -D + 0.1), Vector3(0.42, 0.42, 0.03)],
	], seat)))
	# Papierrolle
	var paper := CylinderMesh.new()
	paper.top_radius = 0.06
	paper.bottom_radius = 0.06
	paper.height = 0.11
	paper.material = MeshKit.mat(Color(0.95, 0.95, 0.93), 0.9)
	var roll := MeshKit.node(paper, Vector3(W / 2.0 - 0.12, 0.95, -0.7))
	roll.rotation.z = PI / 2.0
	add_child(roll)


func _build_door(door_mat: ShaderMaterial) -> void:
	_door = Node3D.new()
	_door.position = Vector3(-DOOR_W / 2.0, 0.0, -0.01)
	add_child(_door)
	var parts: Array = [[Vector3(DOOR_W / 2.0, 0.12 + DOOR_H / 2.0, 0), Vector3(DOOR_W, DOOR_H, 0.045)]]
	for y: float in [0.45, 0.95, 1.45, 1.85]:
		parts.append([Vector3(DOOR_W / 2.0, y, 0.026), Vector3(DOOR_W - 0.16, 0.035, 0.012)])
	var door_node := MeshKit.node(MeshKit.boxes(parts, door_mat))
	_door.add_child(door_node)
	_plastic.append(door_node)
	var metal := MeshKit.mat(Color(0.55, 0.56, 0.58), 0.35, 0.9)
	_door.add_child(MeshKit.node(MeshKit.boxes([
		[Vector3(DOOR_W - 0.09, 1.02, 0.045), Vector3(0.04, 0.16, 0.045)],
		[Vector3(0.02, 0.5, 0.02), Vector3(0.03, 0.12, 0.05)],
		[Vector3(0.02, 1.6, 0.02), Vector3(0.03, 0.12, 0.05)],
	], metal)))
	# Frei/Besetzt-Anzeige am Schloss
	_indicator = MeshKit.mat(Color(0.2, 0.8, 0.3), 0.4)
	_indicator.emission_enabled = true
	_indicator.emission = Color(0.2, 0.8, 0.3)
	_indicator.emission_energy_multiplier = 0.6
	_door.add_child(MeshKit.node(MeshKit.boxes([[Vector3(DOOR_W - 0.09, 1.16, 0.05), Vector3(0.05, 0.03, 0.02)]], _indicator)))


func _build_tag() -> void:
	_tag = Label3D.new()
	_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_tag.position = Vector3(0, H + 0.75, -D / 2.0)
	_tag.font_size = 44
	_tag.outline_size = 10
	_tag.pixel_size = 0.004
	_tag.no_depth_test = false
	_tag.modulate = Color.WHITE
	_tag.outline_modulate = Color(0, 0, 0, 0.75)
	add_child(_tag)
	var mk := func(color: Color, offset: float) -> MeshInstance3D:
		var q := QuadMesh.new()
		q.size = Vector2(0.9, 0.07)
		q.center_offset = Vector3(offset, 0, 0)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = color
		m.no_depth_test = true
		m.render_priority = 2
		q.material = m
		var mi := MeshInstance3D.new()
		mi.mesh = q
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = Vector3(0, H + 0.5, -D / 2.0)
		return mi
	_bar_bg = mk.call(Color(0, 0, 0, 0.55), 0.0)
	add_child(_bar_bg)
	_bar_fill = mk.call(Color(0.35, 0.8, 1.0, 0.95), 0.45)
	_bar_fill.position.x = -0.45
	(_bar_fill.mesh as QuadMesh).material.render_priority = 3
	add_child(_bar_fill)


func _build_flies() -> void:
	var q := QuadMesh.new()
	q.size = Vector2(0.018, 0.018)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = MeshKit.soft_dot(16, Color(0.02, 0.02, 0.02, 1), Color(0, 0, 0, 0))
	q.material = m
	for i in 18:
		var f := MeshInstance3D.new()
		f.mesh = q
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		f.visible = false
		add_child(f)
		_flies.append(f)


func _build_haze() -> void:
	_haze = CPUParticles3D.new()
	_haze.amount = 14
	_haze.lifetime = 3.5
	_haze.position = Vector3(0, 0.9, 0.25)
	_haze.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_haze.emission_box_extents = Vector3(0.5, 0.5, 0.2)
	_haze.direction = Vector3(0, 1, 0.3)
	_haze.spread = 25.0
	_haze.initial_velocity_min = 0.1
	_haze.initial_velocity_max = 0.3
	_haze.gravity = Vector3(0, 0.05, 0)
	_haze.scale_amount_min = 1.0
	_haze.scale_amount_max = 2.2
	var q := QuadMesh.new()
	q.size = Vector2(0.6, 0.6)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = MeshKit.soft_dot(64, Color(1, 1, 1, 1), Color(1, 1, 1, 0))
	q.material = m
	_haze.mesh = q
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.6, 0.65, 0.3, 0.0))
	ramp.add_point(0.3, Color(0.6, 0.65, 0.3, 0.12))
	ramp.set_color(ramp.get_point_count() - 1, Color(0.6, 0.65, 0.3, 0.0))
	_haze.color_ramp = ramp
	_haze.emitting = false
	add_child(_haze)


func _being_cleaned() -> bool:
	for a: Actor in [world.player] + world.workers:
		if a.task_dixi == dixi and a.state == Actor.State.WORKING:
			return true
	return false


func _process(delta: float) -> void:
	_t += delta
	var st := dixi.stage()
	_shown_dirt = move_toward(_shown_dirt, dixi.dirt, delta * 3.0)
	for g in _plastic:
		g.set_instance_shader_parameter("dirt", clampf(_shown_dirt / 3.0, 0.0, 1.0))
	# Tür: beim Putzen offen, beim Rein/Raus kurz auf
	_door_pulse = maxf(0.0, _door_pulse - delta)
	var want := 1.0 if (_being_cleaned() and dixi.occupant == null) or _door_pulse > 0.0 else 0.0
	_door_open = move_toward(_door_open, want, delta * 2.2)
	_door.rotation.y = -deg_to_rad(105.0) * ease(_door_open, -2.0)
	var busy := dixi.occupant != null
	var c := Color(0.9, 0.15, 0.1) if busy else Color(0.2, 0.8, 0.3)
	_indicator.albedo_color = c
	_indicator.emission = c
	# Schild und Fortschritt
	if st > 0:
		var stage_info: Dictionary = world.data.stage(st)
		var reward: float = float(stage_info["reward"]) * world.mod("reward_mult")
		_tag.text = "%s  %s" % [tr(str(stage_info["name"])), Fmt.money(reward)]
		_tag.modulate = STAGE_COLORS[st]
	else:
		_tag.text = tr("STAGE_CLEAN")
		_tag.modulate = STAGE_COLORS[0]
	# Schild: aus der Nähe ausblenden (das Fadenkreuz zeigt es dann), aus der Ferne größer
	var cam := get_viewport().get_camera_3d()
	var dist := 8.0
	if cam != null:
		dist = cam.global_position.distance_to(_tag.global_position)
	_tag.modulate.a = 0.85 * clampf((dist - 3.2) / 1.5, 0.0, 1.0)
	_tag.visible = _tag.modulate.a > 0.01
	_tag.scale = Vector3.ONE * clampf(dist / 7.0, 0.7, 2.2)
	var need: float = float(world.data.stage(st)["clean_time"]) if st > 0 else 1.0
	var frac := clampf(dixi.progress / maxf(need, 0.01), 0.0, 1.0)
	_bar_bg.visible = frac > 0.0
	_bar_fill.visible = frac > 0.0
	_bar_fill.scale.x = maxf(frac, 0.001)
	# Fliegen: mehr bei mehr Dreck
	var n_flies := [0, 3, 8, 18][st] as int
	for i in _flies.size():
		var f := _flies[i]
		f.visible = i < n_flies
		if f.visible:
			var k := _t * (1.3 + (i % 5) * 0.23) + i * 1.7
			f.position = Vector3(sin(k) * 0.55 + sin(k * 2.3) * 0.12, 1.2 + sin(k * 1.7 + i) * 0.5 + (i % 3) * 0.2,
					0.25 + cos(k * 0.9) * 0.35)
	_haze.emitting = st >= 3
