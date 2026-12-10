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
var _stream: CPUParticles3D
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
	_brewer.rotation.y = PI * 0.15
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
	# Brauer-Hut und Schürze
	var felt := K.col(Color(0.2, 0.16, 0.1), 0.85)
	K.cyl(_brewer_body, Vector3(0, 1.83, 0.02), 0.2, 0.03, felt, 16)
	K.cyl(_brewer_body, Vector3(0, 1.9, 0.02), 0.12, 0.14, felt, 16, 0.1)
	var apron := K.box(_brewer_body, Vector3(0, 0.95, 0.17), Vector3(0.42, 0.72, 0.02), K.col(Color(0.12, 0.22, 0.4), 0.7), 0.0, false)
	apron.rotation.x = -0.05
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
	var brass := K.col(Color(0.78, 0.6, 0.28), 0.25, 1.0)
	var wood := K.tex("plywood", 0.8, Color(0.55, 0.4, 0.28))
	K.box(_cannon, Vector3(0, 0.35, 0), Vector3(1.3, 0.5, 1.8), wood)
	for s: float in [-1.0, 1.0]:
		var w := K.cyl(_cannon, Vector3(s * 0.72, 0.42, 0.2), 0.42, 0.1, wood, 14)
		w.rotation.z = PI / 2.0
	# Lauf: ein Bierfass mit Messingrohr, Hochdruckschlauch
	var aim := Node3D.new()
	aim.position = Vector3(0, 0.95, 0)
	_cannon.add_child(aim)
	var to := _target + Vector3(0, 1.4, 0) - (_cannon.position + aim.position)
	aim.rotation.y = atan2(to.x, to.z)
	aim.rotation.x = -atan2(to.y, Vector2(to.x, to.z).length())
	var keg := K.cyl(aim, Vector3(0, 0, 0), 0.32, 0.9, K.col(Color(0.72, 0.74, 0.76), 0.25, 0.9), 18)
	keg.rotation.x = PI / 2.0
	var barrel := K.cyl(aim, Vector3(0, 0, 0.95), 0.1, 1.1, brass, 14, 0.13)
	barrel.rotation.x = PI / 2.0
	_muzzle = _cannon.position + aim.position + aim.basis * Vector3(0, 0, 1.55)
	var l := K.label(_cannon, "BIERKANONE\n„Geht durch wie nix“", Vector3(0, 0.36, 0.91), 40, Color(0.95, 0.88, 0.6))
	l.outline_size = 8
	_cannon.visible = false
	world3d.env.obstacles.append([Vector2(_cannon.position.x, _cannon.position.z), 1.1])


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
	# Kamera: seitlich auf Kanone und Braumeister, langsam kreisend
	var mid := (_muzzle + brewer_head) * 0.5
	var ang := 2.2 + _t * 0.06
	var want := mid + Vector3(cos(ang) * 12.0, 3.5, sin(ang) * 12.0)
	if _t > 6.8:
		want = brewer_head + Vector3(cos(ang) * 7.0, 1.5 + (_t - 6.8) * 0.4, sin(ang) * 7.0)
	var k := clampf(_t / 1.5, 0.0, 1.0)
	var target_tf := Transform3D(Basis(), want).looking_at(mid if _t < 6.8 else brewer_head, Vector3.UP)
	camera.global_transform = _cam_from.interpolate_with(target_tf, ease(k, -2.0)) if _t < 1.5 else \
		camera.global_transform.interpolate_with(target_tf, minf(1.0, delta * 3.0))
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
	_stream = CPUParticles3D.new()
	_stream.position = _muzzle
	add_child(_stream)
	var dir := (to - _muzzle)
	_stream.direction = dir.normalized()
	_stream.spread = 2.0
	_stream.initial_velocity_min = dir.length() * 1.6
	_stream.initial_velocity_max = dir.length() * 1.8
	_stream.gravity = Vector3(0, -2.0, 0)
	_stream.amount = 260
	_stream.lifetime = 0.6
	_stream.scale_amount_min = 0.6
	_stream.scale_amount_max = 1.4
	var m := SphereMesh.new()
	m.radius = 0.06
	m.height = 0.12
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.68, 0.12, 0.8)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 0.1
	mat.emission_enabled = true
	mat.emission = Color(0.5, 0.3, 0.02)
	m.material = mat
	_stream.mesh = m
	_stream.emitting = true


func _burst(at: Vector3) -> void:
	_burst_done = true
	_brewer.visible = false
	if _stream != null:
		_stream.emitting = false
	Audio.play("foam", 0.0, 3.0)
	# Bierschaum-Wolke (Zeitlupe: langsame Partikel)
	var foam := CPUParticles3D.new()
	foam.position = at
	foam.one_shot = true
	foam.explosiveness = 0.95
	foam.amount = 420
	foam.lifetime = 5.0
	foam.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	foam.emission_sphere_radius = 0.6
	foam.direction = Vector3.UP
	foam.spread = 180.0
	foam.initial_velocity_min = 1.5
	foam.initial_velocity_max = 5.5
	foam.gravity = Vector3(0, -1.6, 0)
	foam.damping_min = 0.6
	foam.damping_max = 1.4
	foam.scale_amount_min = 0.5
	foam.scale_amount_max = 2.6
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.6))
	curve.add_point(Vector2(0.2, 1.0))
	curve.add_point(Vector2(1, 0.7))
	foam.scale_amount_curve = curve
	var m := SphereMesh.new()
	m.radius = 0.16
	m.height = 0.3
	m.radial_segments = 10
	m.rings = 6
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.98, 0.95, 0.86)
	mat.roughness = 0.35
	m.material = mat
	foam.mesh = m
	add_child(foam)
	foam.emitting = true
	# Bierregen
	var rain := CPUParticles3D.new()
	rain.position = at + Vector3(0, 3, 0)
	rain.one_shot = true
	rain.explosiveness = 0.8
	rain.amount = 200
	rain.lifetime = 2.5
	rain.direction = Vector3.UP
	rain.spread = 70.0
	rain.initial_velocity_min = 4.0
	rain.initial_velocity_max = 8.0
	rain.gravity = Vector3(0, -9.8, 0)
	var rm := SphereMesh.new()
	rm.radius = 0.03
	rm.height = 0.07
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.9, 0.62, 0.1, 0.85)
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.roughness = 0.05
	rm.material = rmat
	rain.mesh = rm
	add_child(rain)
	rain.emitting = true
	# Der Hut fliegt davon
	var hat := Node3D.new()
	hat.position = at + Vector3(0, 0.3, 0)
	add_child(hat)
	var felt := K.col(Color(0.2, 0.16, 0.1), 0.85)
	K.cyl(hat, Vector3.ZERO, 0.2, 0.03, felt, 16)
	K.cyl(hat, Vector3(0, 0.07, 0), 0.12, 0.14, felt, 16, 0.1)
	var tw := hat.create_tween()
	tw.set_parallel(true)
	tw.tween_property(hat, "position", at + Vector3(2.5, 6.0, 1.5), 2.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(hat, "rotation", Vector3(4.0, 7.0, 2.0), 4.4)
	tw.chain().tween_property(hat, "position", Vector3(at.x + 4.0, WorldLayout.WATER_Y, at.z + 3.0), 2.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	# Schaumflecken bleiben auf dem Deck
	for i in 7:
		var blob := K.cyl(self, _target + Vector3(randf_range(-1.6, 1.6), 0.03, randf_range(-1.2, 1.2)), randf_range(0.25, 0.6), 0.06, mat, 12)
		blob.scale = Vector3(1, 1, randf_range(0.6, 1.3))


func _end() -> void:
	active = false
	camera.current = false
	if _bars != null:
		_bars.queue_free()
	world.finish_finale()
	_refresh()
	finished.emit()
