class_name Finale
extends Node3D
## Das Finale am Yachthafen: Braumeister Hubert Hopfinger steht auf seiner Yacht
## „MS Durchmarsch". Mit der Bierkanone (Upgrade) bekommt er sein eigenes Pils
## zu trinken – in Zeitlupe bläht er sich auf und platzt zu Bierschaum.

const K = preload("res://scripts/world3d/open/build_kit.gd")
const START_DIST := 9.0

signal finished

var world: World
var world3d: FestWorld
var active: bool = false
var camera: Camera3D
var _brewer: Node3D
var _brewer_body: Node3D
var _label: Label3D
var _cannon: Node3D
var _muzzle: Vector3
var _target: Vector3
var _stream: MeshInstance3D
var _stream_mat: ShaderMaterial
var _splash: CPUParticles3D
var _t: float = 0.0
var _stage: int = 0
var _bars: CanvasLayer
var _subtitle: Label
var _cam_from: Transform3D
var _burst_done: bool = false
var _talk_t: float = 0.0


func setup(p_world: World, p_world3d: FestWorld) -> void:
	world = p_world
	world3d = p_world3d
	var sites := world3d.env.sites3d
	_target = sites.brewer_spot
	_build_brewer()
	_build_cannon()
	camera = Camera3D.new()
	camera.fov = 55.0
	camera.far = 4000.0
	add_child(camera)
	camera.top_level = true
	_refresh()
	world.purchased.connect(func(_id: String) -> void: _refresh())


func _build_brewer() -> void:
	_brewer = Node3D.new()
	_brewer.position = _target
	# schaut zum Kai, wo die Kanone steht
	var to_cannon := Vector3(_target.x + 7.0, 0.0, -295.6) - _target
	_brewer.rotation.y = atan2(to_cannon.x, to_cannon.z)
	add_child(_brewer)
	_brewer_body = Node3D.new()
	_brewer.add_child(_brewer_body)
	if Human3D.has_people():
		var h := Human3D.new()
		_brewer_body.add_child(h)
		h.setup("Male_Adult_05" if Human3D.available().has("Male_Adult_05") else Human3D.available()[0])
		h.play("idle_angry_01")
		h.set_meta("human", true)
	else:
		K.cyl(_brewer_body, Vector3(0, 0.9, 0), 0.3, 1.8, K.col(Color(0.3, 0.25, 0.2), 0.7))
	# Brauer-Hut
	var felt := K.col(Color(0.2, 0.16, 0.1), 0.85)
	K.cyl(_brewer_body, Vector3(0, 1.83, 0.02), 0.2, 0.03, felt, 16)
	K.cyl(_brewer_body, Vector3(0, 1.9, 0.02), 0.12, 0.14, felt, 16, 0.1)
	_label = Label3D.new()
	_label.font_size = 52
	_label.pixel_size = 0.004
	_label.outline_size = 12
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.position = _target + Vector3(0, 2.6, 0)
	_label.no_depth_test = true
	add_child(_label)


func _build_cannon() -> void:
	_cannon = Node3D.new()
	_cannon.position = Vector3(_target.x + 7.0, 0.0, -295.6)
	add_child(_cannon)
	var steel := K.col(Color(0.22, 0.23, 0.25), 0.45, 0.8)
	var rubber := K.col(Color(0.06, 0.06, 0.07), 0.85)
	var inox := K.col(Color(0.78, 0.8, 0.82), 0.18, 1.0)
	var brass := K.col(Color(0.8, 0.62, 0.3), 0.22, 1.0)
	# Fahrgestell zum Kai-Rand hin ausgerichtet
	var base := Node3D.new()
	_cannon.add_child(base)
	var flat := _target - _cannon.position
	base.rotation.y = atan2(flat.x, flat.z)
	K.box(base, Vector3(0, 0.42, 0), Vector3(0.7, 0.12, 1.4), steel)
	for s: float in [-1.0, 1.0]:
		K.box(base, Vector3(s * 0.33, 0.62, 0.05), Vector3(0.05, 0.35, 1.1), steel)
		var tyre := K.cyl(base, Vector3(s * 0.52, 0.36, 0.1), 0.36, 0.16, rubber, 20)
		tyre.rotation.z = PI / 2.0
		var hub := K.cyl(base, Vector3(s * 0.61, 0.36, 0.1), 0.17, 0.03, inox, 12)
		hub.rotation.z = PI / 2.0
	var axle := K.cyl(base, Vector3(0, 0.36, 0.1), 0.04, 1.1, steel, 8)
	axle.rotation.z = PI / 2.0
	# Deichsel mit Stützfuß hinten
	K.box(base, Vector3(0, 0.33, -1.05), Vector3(0.08, 0.08, 0.9), steel)
	K.cyl(base, Vector3(0, 0.15, -1.45), 0.05, 0.3, steel, 8)
	# CO2-Flasche mit Druckminderer und Schlauch
	K.cyl(base, Vector3(0.28, 0.95, -0.45), 0.1, 0.75, K.col(Color(0.15, 0.32, 0.18), 0.4, 0.3), 14)
	K.cyl(base, Vector3(0.28, 1.36, -0.45), 0.035, 0.09, inox, 8)
	var gauge := K.cyl(base, Vector3(0.28, 1.42, -0.39), 0.045, 0.02, K.col(Color(0.95, 0.95, 0.92), 0.3), 14)
	gauge.rotation.x = PI / 2.0
	# Lauf: Edelstahl-Fass mit Spannringen und langem Messingrohr
	var aim := Node3D.new()
	aim.position = Vector3(0, 0.98, 0)
	_cannon.add_child(aim)
	var to := _target + Vector3(0, 1.55, 0) - (_cannon.position + aim.position)
	aim.rotation.y = atan2(to.x, to.z)
	aim.rotation.x = -atan2(to.y, Vector2(to.x, to.z).length())
	var keg := K.cyl(aim, Vector3(0, 0, 0), 0.3, 0.86, inox, 24)
	keg.rotation.x = PI / 2.0
	for z: float in [-0.3, 0.3]:
		var ring := K.cyl(aim, Vector3(0, 0, z), 0.315, 0.05, inox, 24)
		ring.rotation.x = PI / 2.0
	var cap := K.cyl(aim, Vector3(0, 0, 0.47), 0.12, 0.08, brass, 16)
	cap.rotation.x = PI / 2.0
	var barrel := K.cyl(aim, Vector3(0, 0, 1.08), 0.055, 1.2, brass, 14, 0.065)
	barrel.rotation.x = PI / 2.0
	var muzzle := K.cyl(aim, Vector3(0, 0, 1.72), 0.1, 0.1, brass, 14, 0.07)
	muzzle.rotation.x = PI / 2.0
	_rod_between(aim, Vector3(0.28, -0.2, -0.45), Vector3(0.0, 0.25, -0.2), 0.018, rubber)
	_muzzle = _cannon.position + aim.position + aim.basis * Vector3(0, 0, 1.78)
	var sign_plate := K.box(base, Vector3(0, 0.62, 0.62), Vector3(0.62, 0.22, 0.02), K.col(Color(0.92, 0.86, 0.62), 0.5), 0.0, false)
	sign_plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l := K.label(base, "BIERKANONE\n„Geht durch wie nix“", Vector3(0, 0.62, 0.635), 30, Color(0.25, 0.15, 0.05))
	l.outline_size = 0
	_cannon.visible = false
	world3d.env.obstacles.append([Vector2(_cannon.position.x, _cannon.position.z), 1.1])


## Schlauch oder Stab zwischen zwei Punkten.
func _rod_between(parent: Node3D, a: Vector3, b: Vector3, r: float, mat: Material) -> void:
	var d := b - a
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = d.length()
	c.radial_segments = 6
	mi.mesh = c
	mi.material_override = mat
	parent.add_child(mi)
	mi.position = (a + b) * 0.5
	var axis := Vector3.UP.cross(d.normalized())
	if axis.length() > 0.0001:
		mi.basis = Basis(axis.normalized(), Vector3.UP.angle_to(d))


func _refresh() -> void:
	var done := world.state.finale_done
	_brewer.visible = not done
	_cannon.visible = world.state.upgrade_level("beer_cannon") > 0 and not done
	if done:
		_label.text = ""


func can_start(player_m: Vector2) -> bool:
	return not active and world.finale_ready() and _cannon.visible \
		and player_m.distance_to(Vector2(_cannon.position.x, _cannon.position.z)) < START_DIST


func _process(delta: float) -> void:
	if active:
		_run(delta)
		return
	if world.state.finale_done:
		return
	var pm := world.player.pos / Space.PX_PER_M
	var d := pm.distance_to(Vector2(_target.x, _target.z))
	_label.visible = d < 45.0
	if not _label.visible:
		return
	var is_ready := world.finale_ready()
	if is_ready and can_start(pm):
		_label.text = tr("FINALE_PROMPT")
		_label.modulate = Color(1.0, 0.85, 0.3)
	else:
		_talk_t -= delta
		if _talk_t <= 0.0:
			_talk_t = 5.0
			var lines := ["FINALE_TAUNT_1", "FINALE_TAUNT_2", "FINALE_TAUNT_3", "FINALE_TAUNT_4"]
			_label.text = tr("FINALE_NAME") + "\n„" + tr(lines[randi() % lines.size()]) + "“"
			if is_ready:
				_label.text += "\n" + tr("FINALE_GO_CANNON")
		_label.modulate = Color(1, 1, 1)


## Startet die Zeitlupen-Szene.
func start(from_cam: Camera3D) -> void:
	active = true
	_t = 0.0
	_stage = 0
	_burst_done = false
	_label.visible = false
	_cam_from = from_cam.global_transform
	# Weit weg gestartet (z. B. Kamera noch nicht nachgezogen): nicht quer über
	# die Karte fliegen, sondern von schräg oben über dem Hafen einschweben
	if _cam_from.origin.distance_to(_target) > 80.0:
		_cam_from = Transform3D(Basis(), _target + Vector3(18, 9, 14)).looking_at(_target, Vector3.UP)
	camera.global_transform = _cam_from
	camera.current = true
	_bars = CanvasLayer.new()
	_bars.layer = 20
	add_child(_bars)
	for top: bool in [true, false]:
		var r := ColorRect.new()
		r.color = Color.BLACK
		r.anchor_right = 1.0
		r.anchor_top = 0.0 if top else 1.0
		r.anchor_bottom = 0.0 if top else 1.0
		r.offset_top = 0.0 if top else -110.0
		r.offset_bottom = 110.0 if top else 0.0
		_bars.add_child(r)
	_subtitle = Label.new()
	_subtitle.anchor_left = 0.0
	_subtitle.anchor_right = 1.0
	_subtitle.anchor_top = 1.0
	_subtitle.anchor_bottom = 1.0
	_subtitle.offset_top = -95.0
	_subtitle.offset_bottom = -20.0
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_subtitle.add_theme_font_size_override("font_size", 34)
	_subtitle.add_theme_color_override("font_color", Color(1, 0.95, 0.85))
	_bars.add_child(_subtitle)
	Audio.play("whoosh")


func _say(key: String) -> void:
	_subtitle.text = tr(key)


func _run(delta: float) -> void:
	_t += delta
	var brewer_head := _target + Vector3(0, 1.6, 0)
	# Kamera: erst über die Schulter der Kanone auf den Braumeister, dann (ab dem
	# Aufblähen) seitlich vom Bug und vom Kai aus – nie hinter der Kajüte
	var dir := (brewer_head - _muzzle)
	var flat := Vector3(dir.x, 0, dir.z).normalized()
	var side := flat.cross(Vector3.UP)
	var want: Vector3
	var look: Vector3
	if _t < 2.4:
		want = _muzzle - flat * (4.2 - _t * 0.5) + Vector3(0, 1.4, 0) - side * 1.6
		look = brewer_head + Vector3(0, -0.3, 0)
	else:
		var ang := 0.35 + minf(_t - 2.4, 9.0) * 0.07
		var radius := 6.5 if _t < 6.6 else 7.5 + (_t - 6.6) * 0.35
		want = brewer_head + Vector3(cos(ang) * radius, 0.9 + maxf(_t - 6.6, 0.0) * 0.25, sin(ang) * radius)
		look = brewer_head + Vector3(0, -0.2 + maxf(_t - 6.6, 0.0) * 0.12, 0)
	var k := clampf(_t / 1.5, 0.0, 1.0)
	var target_tf := Transform3D(Basis(), want).looking_at(look, Vector3.UP)
	if _t < 1.5:
		camera.global_transform = _cam_from.interpolate_with(target_tf, ease(k, -2.0))
	else:
		camera.global_transform = camera.global_transform.interpolate_with(target_tf, minf(1.0, delta * 2.5))
	if _stream_mat != null:
		_stream_mat.set_shader_parameter("reach", clampf((_t - 2.0) / 0.35, 0.0, 1.0))
	match _stage:
		0:
			if _t > 0.6:
				_stage = 1
				_say("FINALE_LINE_1")
		1:
			if _t > 2.0:
				_stage = 2
				_say("FINALE_LINE_2")
				Audio.play("thud", 0.0, 2.0)
				Audio.play("splash", 0.0)
				_start_stream(brewer_head)
		2:
			# Aufblähen in Zeitlupe
			var f := clampf((_t - 2.3) / 4.2, 0.0, 1.0)
			var wob := sin(_t * 9.0) * 0.05 * f
			_brewer_body.scale = Vector3(1.0 + f * 1.7 + wob, 1.0 + f * 0.35, 1.0 + f * 1.5 - wob)
			if _t > 3.0 and not has_meta("stretch"):
				set_meta("stretch", true)
				Audio.play("stretch", 0.0, 0.0, 0.8)
			if _t > 4.6 and _subtitle.text == tr("FINALE_LINE_2"):
				_say("FINALE_LINE_3")
			if _t > 6.6:
				_stage = 3
				_burst(brewer_head)
		3:
			if _t > 7.4 and _subtitle.text != tr("FINALE_LINE_4"):
				_say("FINALE_LINE_4")
			if _t > 11.5:
				_end()


func _start_stream(to: Vector3) -> void:
	# Ein zusammenhängender Bierstrahl als gebogener Schlauch (Wurfparabel),
	# mit durchscheinendem Bernstein, Schaumschlieren und Glanz
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 40
	var radial := 10
	var arc := 1.2
	var pts: Array[Vector3] = []
	for i in segs + 1:
		var t := float(i) / segs
		pts.append(_muzzle.lerp(to, t) + Vector3(0, sin(t * PI) * arc, 0))
	for i in segs:
		var a := pts[i]
		var b := pts[i + 1]
		var fwd := (b - a).normalized()
		var right := fwd.cross(Vector3.UP).normalized()
		var up := right.cross(fwd)
		var r0 := lerpf(0.05, 0.09, float(i) / segs)
		var r1 := lerpf(0.05, 0.09, float(i + 1) / segs)
		for j in radial:
			var a0 := TAU * float(j) / radial
			var a1 := TAU * float(j + 1) / radial
			var n0 := right * cos(a0) + up * sin(a0)
			var n1 := right * cos(a1) + up * sin(a1)
			var u0 := float(i) / segs
			var u1 := float(i + 1) / segs
			var quad: Array = [[a + n0 * r0, n0, Vector2(u0, float(j) / radial)], [b + n0 * r1, n0, Vector2(u1, float(j) / radial)],
					[b + n1 * r1, n1, Vector2(u1, float(j + 1) / radial)], [a + n1 * r0, n1, Vector2(u0, float(j + 1) / radial)]]
			for idx: int in [0, 2, 1, 0, 3, 2]:
				st.set_normal(quad[idx][1])
				st.set_uv(quad[idx][2])
				st.add_vertex(quad[idx][0])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode cull_disabled, depth_draw_always;
uniform float reach = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	if (UV.x > reach) { discard; }
	float flow = n(vec2(UV.x * 60.0 - TIME * 38.0, UV.y * 6.0));
	float foam = smoothstep(0.62, 0.85, flow);
	ALBEDO = mix(vec3(0.85, 0.5, 0.05), vec3(1.0, 0.96, 0.86), foam);
	ALPHA = mix(0.72, 0.95, foam);
	ROUGHNESS = mix(0.05, 0.6, foam);
	SPECULAR = 0.8;
	EMISSION = vec3(0.22, 0.11, 0.0) * (1.0 - foam);
}
"""
	_stream_mat = ShaderMaterial.new()
	_stream_mat.shader = sh
	mi.material_override = _stream_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	_stream = mi
	# Spritzer, wo der Strahl ankommt
	_splash = CPUParticles3D.new()
	_splash.position = to
	_splash.amount = 90
	_splash.lifetime = 0.8
	_splash.direction = Vector3.UP
	_splash.spread = 75.0
	_splash.initial_velocity_min = 1.0
	_splash.initial_velocity_max = 3.0
	_splash.gravity = Vector3(0, -7.0, 0)
	_splash.scale_amount_min = 0.4
	_splash.scale_amount_max = 1.2
	_splash.mesh = _soft_quad(0.12, Color(0.98, 0.85, 0.5, 0.85))
	add_child(_splash)
	_splash.emitting = true


## Weiches, kamerazugewandtes Partikel-Viereck (Schaum, Tropfen).
func _soft_quad(size: float, tint: Color) -> QuadMesh:
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	var m := StandardMaterial3D.new()
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.albedo_color = tint
	m.albedo_texture = MeshKit.soft_dot(64, Color(1, 1, 1, 1), Color(1, 1, 1, 0))
	m.roughness = 0.5
	m.backlight_enabled = true
	m.backlight = Color(0.35, 0.33, 0.3)
	q.material = m
	return q


func _burst(at: Vector3) -> void:
	_burst_done = true
	_brewer.visible = false
	if _stream != null:
		_stream.queue_free()
		_stream = null
		_stream_mat = null
	if _splash != null:
		_splash.emitting = false
	Audio.play("foam", 0.0, 3.0)
	# Bierschaum-Wolke in Zeitlupe: viele weiche Flocken, die sich ausbreiten,
	# langsam absinken und verblassen
	var foam := CPUParticles3D.new()
	foam.position = at + Vector3(0, -0.4, 0)
	foam.one_shot = true
	foam.explosiveness = 0.9
	foam.amount = 700
	foam.lifetime = 6.0
	foam.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	foam.emission_sphere_radius = 0.7
	foam.direction = Vector3.UP
	foam.spread = 180.0
	foam.initial_velocity_min = 1.0
	foam.initial_velocity_max = 4.5
	foam.gravity = Vector3(0, -0.9, 0)
	foam.damping_min = 0.9
	foam.damping_max = 1.8
	foam.scale_amount_min = 0.35
	foam.scale_amount_max = 1.6
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.5))
	curve.add_point(Vector2(0.25, 1.0))
	curve.add_point(Vector2(1, 1.25))
	foam.scale_amount_curve = curve
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.98, 0.92, 0.95))
	ramp.add_point(0.6, Color(0.98, 0.94, 0.84, 0.8))
	ramp.set_color(ramp.get_point_count() - 1, Color(0.95, 0.9, 0.78, 0.0))
	foam.color_ramp = ramp
	foam.mesh = _soft_quad(0.55, Color(1, 1, 1, 1))
	add_child(foam)
	foam.emitting = true
	# Bierregen: kleine Tropfen, die herabprasseln
	var rain := CPUParticles3D.new()
	rain.position = at + Vector3(0, 0.5, 0)
	rain.one_shot = true
	rain.explosiveness = 0.85
	rain.amount = 260
	rain.lifetime = 2.5
	rain.direction = Vector3.UP
	rain.spread = 75.0
	rain.initial_velocity_min = 3.0
	rain.initial_velocity_max = 8.0
	rain.gravity = Vector3(0, -9.8, 0)
	rain.scale_amount_min = 0.3
	rain.scale_amount_max = 0.8
	rain.mesh = _soft_quad(0.08, Color(0.95, 0.65, 0.12, 0.9))
	add_child(rain)
	rain.emitting = true
	# Der Hut fliegt davon und landet im Wasser
	var hat := Node3D.new()
	hat.position = at + Vector3(0, 0.3, 0)
	add_child(hat)
	var felt := K.col(Color(0.2, 0.16, 0.1), 0.85)
	K.cyl(hat, Vector3.ZERO, 0.2, 0.03, felt, 16)
	K.cyl(hat, Vector3(0, 0.07, 0), 0.12, 0.14, felt, 16, 0.1)
	var tw := hat.create_tween()
	tw.set_parallel(true)
	tw.tween_property(hat, "position", at + Vector3(2.5, 6.0, 3.0), 2.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(hat, "rotation", Vector3(4.0, 7.0, 2.0), 4.4)
	tw.chain().tween_property(hat, "position", Vector3(at.x + 4.0, WorldLayout.WATER_Y + 0.02, at.z + 6.0), 2.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	# Schaum bleibt auf dem Deck liegen: flache, blasige Hügel
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.98, 0.96, 0.9)
	fm.roughness = 0.7
	fm.backlight_enabled = true
	fm.backlight = Color(0.3, 0.3, 0.28)
	for i in 14:
		var blob := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = randf_range(0.18, 0.45)
		sm.height = sm.radius * 2.0
		sm.radial_segments = 12
		sm.rings = 6
		blob.mesh = sm
		blob.material_override = fm
		blob.position = _target + Vector3(randf_range(-1.4, 1.4), 0.0, randf_range(-1.1, 1.1))
		blob.scale = Vector3(1.0, randf_range(0.25, 0.45), randf_range(0.7, 1.3))
		add_child(blob)


func _end() -> void:
	active = false
	camera.current = false
	if _bars != null:
		_bars.queue_free()
	world.finish_finale()
	_refresh()
	finished.emit()
