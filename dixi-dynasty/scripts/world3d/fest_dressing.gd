class_name FestDressing
extends RefCounted
## Ausstattung des Festplatzes, damit die Klos nicht "verloren" auf der Wiese stehen:
## Gummimatten und Bohlenweg vor den Kabinen, Schildbrücke mit Strahlern, Handwaschbecken,
## Kabel zum Generator, Lichterketten, ein Bierausschank und eine Bratwurstbude mit
## Personal und Leuten in der Schlange. Alles prozedural oder aus freien Poly-Haven-Modellen.

const TEX := "res://assets/3d/textures/"

var env: FestivalEnv
var _rng := RandomNumberGenerator.new()
var _pool: Array[String] = []
var _pick: int = 3


static func build(p_env: FestivalEnv) -> void:
	var d := FestDressing.new()
	d.env = p_env
	d._rng.seed = 1337
	if Human3D.has_people():
		for a in Human3D.available():
			if not a.begins_with("Construction"):
				d._pool.append(a)
	d._toilet_area()
	d._wash_station(Vector3(11.15, 0, 3.95))
	d._string_lights()
	d._stall(Vector3(-4.1, 0, 10.2), 90.0, "BIERAUSSCHANK", Color(0.62, 0.1, 0.08), false,
		"Helles 0,5 l .... 4,50\nRadler 0,5 l .... 4,50\nSpezi 0,5 l ..... 3,50\nWasser ........... 2,50")
	d._stall(Vector3(21.9, 0, 11.8), -90.0, "BRATWURST", Color(0.85, 0.55, 0.08), true,
		"Bratwurst ......... 3,50\nCurrywurst ........ 4,50\nPommes ............ 3,00\nSteak im Brot .... 6,00")
	d._extra_props()


# --------------------------------------------------------------------------
# Werkzeuge
# --------------------------------------------------------------------------

func _tex_mat(id: String, uv_scale: float, tint: Color = Color.WHITE, roughness: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var base := "%s%s/%s_" % [TEX, id, id]
	var res := "1k" if ResourceLoader.exists(base + "diff_1k.jpg") else "2k"
	m.albedo_texture = load(base + "diff_%s.jpg" % res)
	m.albedo_color = tint
	if ResourceLoader.exists(base + "nor_gl_%s.jpg" % res):
		m.normal_enabled = true
		m.normal_texture = load(base + "nor_gl_%s.jpg" % res)
	if ResourceLoader.exists(base + "rough_%s.jpg" % res):
		m.roughness_texture = load(base + "rough_%s.jpg" % res)
	m.roughness = roughness
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * uv_scale
	return m


func _add(n: Node3D, parent: Node3D = null) -> Node3D:
	(parent if parent != null else env).add_child(n)
	return n


func _box(parent: Node3D, list: Array, m: Material) -> MeshInstance3D:
	var mi := MeshKit.node(MeshKit.boxes(list, m))
	parent.add_child(mi)
	return mi


func _label(parent: Node3D, text: String, at: Vector3, size: int, color: Color, rot_y: float = 0.0) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.pixel_size = 0.0025
	l.modulate = color
	l.outline_size = 0
	l.shaded = true
	l.double_sided = false
	l.position = at
	l.rotation.y = rot_y
	parent.add_child(l)
	return l


## Kabel als dünner Schlauch über Stützpunkte.
func _cable(points: Array[Vector3], radius: float, m: Material) -> void:
	for i in points.size() - 1:
		var a := points[i]
		var b := points[i + 1]
		var c := CylinderMesh.new()
		c.top_radius = radius
		c.bottom_radius = radius
		c.height = a.distance_to(b)
		c.radial_segments = 6
		c.rings = 1
		c.material = m
		var mi := MeshKit.node(c)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		env.add_child(mi)
		var dir := (b - a).normalized()
		var side := dir.cross(Vector3.FORWARD if absf(dir.z) < 0.9 else Vector3.RIGHT).normalized()
		mi.transform = Transform3D(Basis(side, dir, side.cross(dir)), (a + b) / 2.0)


func _person(parent: Node3D, pos: Vector3, look: Vector3, anim: String) -> void:
	if _pool.is_empty():
		return
	var h := Human3D.new()
	parent.add_child(h)
	h.setup(_pool[_pick % _pool.size()])
	_pick += 11
	h.position = pos
	h.face(look)
	h.play(anim, _rng.randf_range(0.9, 1.1), _rng.randf() * 30.0)
	env.crowd.append(h)


# --------------------------------------------------------------------------
# Klo-Bereich
# --------------------------------------------------------------------------

func _toilet_area() -> void:
	var root := _add(Node3D.new())
	# Gummimatten direkt vor den Türen (so flach, dass Pfützen darauf noch sichtbar sind)
	var rubber := _tex_mat("rubber_tiles", 0.9, Color(0.55, 0.55, 0.55), 0.9)
	var mats: Array = []
	var x := 3.85
	while x < 10.6:
		mats.append([Vector3(x + 0.48, 0.005, 5.0), Vector3(0.94, 0.01, 1.3)])
		x += 1.0
	_box(root, mats, rubber).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Bohlenweg vom Eingang zu den Matten
	var planks := _tex_mat("wood_planks_grey", 0.5, Color(0.85, 0.8, 0.72))
	var walk: Array = []
	var from := Vector2(2.4, 8.6)
	var to := Vector2(4.6, 5.9)
	var n := int(from.distance_to(to) / 0.26)
	var dir := (to - from).normalized()
	var walk_root := Node3D.new()
	root.add_child(walk_root)
	walk_root.position = Vector3(from.x, 0, from.y)
	walk_root.rotation.y = atan2(dir.x, dir.y)
	for i in n:
		var wobble := _rng.randf_range(-0.04, 0.04)
		walk.append([Vector3(wobble, 0.012, float(i) * 0.26), Vector3(1.1 + _rng.randf_range(-0.05, 0.05), 0.024, 0.22)])
	_box(walk_root, walk, planks)
	# Schildbrücke über der Kabinenreihe mit zwei Strahlern
	var metal := MeshKit.mat(Color(0.62, 0.63, 0.63), 0.45, 0.85)
	var z := 4.5
	_box(root, [
		[Vector3(3.75, 2.0, z), Vector3(0.08, 4.0, 0.08)],
		[Vector3(10.65, 2.0, z), Vector3(0.08, 4.0, 0.08)],
		[Vector3(7.2, 3.92, z), Vector3(7.0, 0.06, 0.06)],
		[Vector3(3.75, 0.03, z), Vector3(0.4, 0.06, 0.4)],
		[Vector3(10.65, 0.03, z), Vector3(0.4, 0.06, 0.4)],
	], metal)
	env.obstacles.append([Vector2(3.75, z), 0.2])
	env.obstacles.append([Vector2(10.65, z), 0.2])
	var banner := MeshKit.mat(Color(0.95, 0.95, 0.93), 0.7)
	_box(root, [[Vector3(7.2, 3.55, z), Vector3(3.6, 0.62, 0.02)]], banner)
	_box(root, [[Vector3(7.2, 3.55, z + 0.011), Vector3(3.5, 0.52, 0.005)]], MeshKit.mat(Color(0.08, 0.27, 0.58), 0.6))
	_label(root, "TOILETTEN   WC", Vector3(7.2, 3.58, z + 0.02), 120, Color(1, 1, 1))
	_label(root, "Bitte sauber halten  -  Danke!", Vector3(7.2, 3.38, z + 0.02), 44, Color(0.85, 0.9, 1.0))
	var lamp := MeshKit.mat(Color(0.15, 0.16, 0.17), 0.5, 0.6)
	var glow := MeshKit.mat(Color(1, 0.96, 0.85), 0.3)
	glow.emission_enabled = true
	glow.emission = Color(1, 0.93, 0.78)
	glow.emission_energy_multiplier = 3.0
	for lx: float in [4.9, 9.5]:
		var head := Node3D.new()
		root.add_child(head)
		head.position = Vector3(lx, 3.85, z + 0.1)
		head.rotation.x = deg_to_rad(-55.0)
		_box(head, [[Vector3(0, 0, 0.08), Vector3(0.36, 0.26, 0.12)], [Vector3(0, 0.15, 0.0), Vector3(0.04, 0.12, 0.04)]], lamp)
		_box(head, [[Vector3(0, 0, 0.145), Vector3(0.3, 0.2, 0.01)]], glow)
		var spot := SpotLight3D.new()
		spot.position = Vector3(0, 0, 0.16)
		spot.light_color = Color(1, 0.93, 0.8)
		spot.light_energy = 1.2
		spot.spot_range = 8.0
		spot.spot_angle = 42.0
		spot.shadow_enabled = false
		head.add_child(spot)
	# Kabel vom Generator am Boden entlang und den Mast hoch
	var cable := MeshKit.mat(Color(0.05, 0.05, 0.05), 0.55)
	var pts: Array[Vector3] = [Vector3(14.75, 0.32, 3.15), Vector3(14.0, 0.02, 3.25), Vector3(12.2, 0.02, 3.2),
		Vector3(11.0, 0.02, 3.45), Vector3(10.75, 0.02, 4.42), Vector3(10.7, 3.8, 4.46), Vector3(9.5, 3.9, 4.52)]
	_cable(pts, 0.012, cable)
	var pts2: Array[Vector3] = [Vector3(10.7, 3.88, 4.52), Vector3(7.2, 3.8, 4.54), Vector3(4.9, 3.9, 4.52)]
	_cable(pts2, 0.01, cable)


## Mobiles Handwaschbecken: Kunststoffkorpus, Becken, Fußpumpe, Seife, Papierhandtücher.
func _wash_station(at: Vector3) -> void:
	var root := Node3D.new()
	env.add_child(root)
	root.position = at
	root.rotation.y = deg_to_rad(-8.0)
	var body := MeshKit.mat(Color(0.72, 0.76, 0.8), 0.4)
	var dark := MeshKit.mat(Color(0.2, 0.22, 0.24), 0.5)
	var steel := MeshKit.mat(Color(0.75, 0.76, 0.78), 0.25, 0.9)
	_box(root, [
		[Vector3(0, 0.42, 0), Vector3(0.62, 0.84, 0.5)],
		[Vector3(0, 0.9, -0.2), Vector3(0.62, 1.8, 0.1)],
		[Vector3(0, 0.86, 0.02), Vector3(0.66, 0.05, 0.54)],
	], body)
	_box(root, [[Vector3(0, 0.874, 0.04), Vector3(0.42, 0.012, 0.32)]], steel)
	_box(root, [
		[Vector3(0, 1.02, -0.12), Vector3(0.04, 0.24, 0.04)],
		[Vector3(0, 1.12, -0.06), Vector3(0.04, 0.04, 0.14)],
		[Vector3(0.12, 0.04, 0.3), Vector3(0.16, 0.05, 0.1)],
	], steel)
	# Seifenspender und Papierhandtuchspender an der Rückwand
	_box(root, [[Vector3(-0.2, 1.25, -0.12), Vector3(0.12, 0.2, 0.08)], [Vector3(0.12, 1.4, -0.08), Vector3(0.34, 0.36, 0.16)]], dark)
	_box(root, [[Vector3(0.12, 1.2, -0.04), Vector3(0.2, 0.05, 0.03)]], MeshKit.mat(Color(0.95, 0.95, 0.92), 0.9))
	_label(root, "Hände waschen!", Vector3(0, 1.66, -0.145), 22, Color(0.1, 0.25, 0.55))
	_label(root, "kein Trinkwasser", Vector3(0, 0.7, 0.255), 17, Color(0.7, 0.1, 0.08))
	env.obstacles.append([Vector2(at.x, at.z), 0.45])
	# Nasse Stelle davor
	var wet := MeshKit.node(_wet_quad(0.6), Vector3(0, 0.006, 0.55))
	root.add_child(wet)


func _wet_quad(r: float) -> QuadMesh:
	var q := QuadMesh.new()
	q.size = Vector2(r * 2.0, r * 2.0)
	q.orientation = PlaneMesh.FACE_Y
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = MeshKit.soft_dot(64, Color(0.05, 0.04, 0.03, 0.55), Color(0.05, 0.04, 0.03, 0.0))
	m.roughness = 0.05
	m.metallic_specular = 0.9
	q.material = m
	return q


# --------------------------------------------------------------------------
# Lichterketten
# --------------------------------------------------------------------------

func _string_lights() -> void:
	var wood := MeshKit.mat(Color(0.42, 0.3, 0.2), 0.8)
	_chain(Vector3(-2.0, 2.62, -4.15), Vector3(16.0, 2.62, -4.15), 0.35)
	# Biergarten: zwei Ketten an Holzmasten
	for zz: float in [7.7, 15.0]:
		_chain(Vector3(12.6, 3.3, zz), Vector3(20.2, 3.3, zz), 0.55)
		for xx: float in [12.6, 20.2]:
			_box(env, [[Vector3(xx, 1.68, zz), Vector3(0.1, 3.36, 0.1)]], wood)
			env.obstacles.append([Vector2(xx, zz), 0.15])
	_chain(Vector3(12.6, 3.3, 7.7), Vector3(12.6, 3.3, 15.0), 0.5)
	_chain(Vector3(20.2, 3.3, 7.7), Vector3(20.2, 3.3, 15.0), 0.5)


func _chain(a: Vector3, b: Vector3, sag: float) -> void:
	var length := a.distance_to(b)
	var n := int(length / 0.55)
	var pts: Array[Vector3] = []
	for i in n + 1:
		var t := float(i) / n
		pts.append(a.lerp(b, t) + Vector3(0, -sag * 4.0 * t * (1.0 - t), 0))
	_cable(pts, 0.006, MeshKit.mat(Color(0.05, 0.05, 0.05), 0.6))
	# Glühbirnen (G45, 4,5 cm) hängen an kurzen schwarzen Fassungen unter dem Kabel
	var bulb := SphereMesh.new()
	bulb.radius = 0.024
	bulb.height = 0.05
	bulb.radial_segments = 10
	bulb.rings = 6
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1, 0.93, 0.8)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.72, 0.42)
	m.emission_energy_multiplier = 7.0
	m.roughness = 0.2
	bulb.material = m
	var sock := CylinderMesh.new()
	sock.top_radius = 0.011
	sock.bottom_radius = 0.013
	sock.height = 0.04
	sock.radial_segments = 6
	sock.material = MeshKit.mat(Color(0.03, 0.03, 0.03), 0.5)
	var meshes: Array[Mesh] = [bulb, sock]
	for k in 2:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[k]
		mm.instance_count = n
		for i in n:
			var p := (pts[i] + pts[i + 1]) / 2.0 + (Vector3(0, -0.07, 0) if k == 0 else Vector3(0, -0.025, 0))
			mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, p))
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		env.add_child(mmi)
	# Echtes Licht: jede dritte Birne leuchtet die Umgebung warm an (ohne Schatten,
	# blendet in der Ferne aus, damit es nicht zu viele Lichter werden)
	for i in range(1, n, 3):
		var l := OmniLight3D.new()
		l.position = (pts[i] + pts[i + 1]) / 2.0 + Vector3(0, -0.1, 0)
		l.light_color = Color(1.0, 0.74, 0.46)
		l.light_energy = 1.1
		l.omni_range = 2.8
		l.omni_attenuation = 1.6
		l.shadow_enabled = false
		l.light_volumetric_fog_energy = 0.0
		l.light_specular = 0.3
		l.distance_fade_enabled = true
		l.distance_fade_begin = 32.0
		l.distance_fade_length = 10.0
		env.add_child(l)


# --------------------------------------------------------------------------
# Verkaufsstände
# --------------------------------------------------------------------------

func _stall(at: Vector3, rot_deg: float, title: String, accent: Color, grill: bool, prices: String) -> void:
	var root := Node3D.new()
	env.add_child(root)
	root.position = at
	root.rotation.y = deg_to_rad(rot_deg)
	var ply := _tex_mat("plywood", 0.6)
	var top := _tex_mat("wood_planks_grey", 0.8, Color(0.55, 0.42, 0.3))
	# Korpus: Theke vorne, Rück- und Seitenwände
	_box(root, [
		[Vector3(0, 0.5, 0.8), Vector3(3.2, 1.0, 0.45)],
		[Vector3(0, 1.25, -1.0), Vector3(3.2, 2.5, 0.05)],
		[Vector3(-1.6, 1.25, -0.1), Vector3(0.05, 2.5, 1.85)],
		[Vector3(1.6, 1.25, -0.1), Vector3(0.05, 2.5, 1.85)],
	], ply)
	_box(root, [[Vector3(0, 1.03, 0.85), Vector3(3.35, 0.05, 0.62)]], top)
	# Farbige Blende unten an der Theke
	_box(root, [[Vector3(0, 0.55, 1.03), Vector3(3.1, 0.7, 0.01)]], MeshKit.mat(accent, 0.6))
	_label(root, "VOM HOLZKOHLEGRILL" if grill else "FRISCH GEZAPFT", Vector3(0, 0.6, 1.04), 80, Color(1, 0.97, 0.9))
	# Dach + gestreifte Markise
	var roof := Node3D.new()
	root.add_child(roof)
	roof.position = Vector3(0, 2.55, -0.05)
	roof.rotation.x = deg_to_rad(-6.0)
	_box(roof, [[Vector3(0, 0, 0), Vector3(3.5, 0.06, 2.3)]], MeshKit.mat(Color(0.5, 0.52, 0.53), 0.5, 0.7))
	var stripes := Image.create_empty(8, 1, false, Image.FORMAT_RGB8)
	for i in 8:
		stripes.set_pixel(i, 0, accent if i % 2 == 0 else Color(0.95, 0.94, 0.9))
	var awn_mat := MeshKit.mat(Color.WHITE, 0.8)
	awn_mat.albedo_texture = ImageTexture.create_from_image(stripes)
	awn_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	awn_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var awning := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(3.5, 1.0)
	q.material = awn_mat
	awning.mesh = q
	awning.position = Vector3(0, 2.3, 1.45)
	awning.rotation.x = deg_to_rad(-62.0)
	root.add_child(awning)
	# Schild auf dem Dach
	_box(root, [[Vector3(0, 2.95, 0.95), Vector3(3.0, 0.55, 0.06)]], MeshKit.mat(accent, 0.55))
	var sign_text := _label(root, title, Vector3(0, 2.95, 0.985), 116 if title.length() > 10 else 150, Color(1, 1, 1))
	sign_text.outline_size = 14
	sign_text.outline_modulate = accent.darkened(0.55)
	# Preistafel an der Rückwand, warmes Licht
	_box(root, [[Vector3(0.6, 1.75, -0.97), Vector3(1.3, 0.8, 0.02)]], MeshKit.mat(Color(0.08, 0.1, 0.09), 0.9))
	var pl := _label(root, prices, Vector3(0.6, 1.75, -0.955), 42, Color(0.92, 0.92, 0.88))
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	pl.width = 480.0
	pl.autowrap_mode = TextServer.AUTOWRAP_OFF
	var light := OmniLight3D.new()
	light.position = Vector3(0, 2.3, 0.2)
	light.light_color = Color(1, 0.82, 0.6)
	light.light_energy = 1.4
	light.omni_range = 4.0
	root.add_child(light)
	# Ware und Ausstattung
	if grill:
		_grill(root)
	else:
		_taps(root)
	# Personal hinter der Theke und Leute in der Schlange
	_person(root, Vector3(-0.5, 0, 0.0), Vector3(0, 0, 1), "gestic_talk_neutral_01")
	_person(root, Vector3(0.9, 0, -0.35), Vector3(0.3, 0, 1), "idle_neutral_02" if grill else "drink_drinking")
	var queue: Array[String] = ["gestic_listen_neutral_01", "idle_waiting_01", "idle_look_around_01", "idle_neutral_01"]
	for k in 4:
		var p := Vector3(_rng.randf_range(-0.4, 0.4) - 0.3, 0, 1.55 + float(k) * 0.85)
		_person(root, p, Vector3(0.1, 0, -1), queue[k])
	# Hindernisse in Weltkoordinaten
	var xf := root.transform
	for lz: float in [0.0, 1.6, 2.5, 3.4, 4.1]:
		var w := xf * Vector3(0, 0, lz)
		env.obstacles.append([Vector2(w.x, w.z), 1.0 if lz < 1.0 else 0.45])
	# Tafel und Kisten daneben
	var board := env._model("standing_chalkboard_01", Vector3.ZERO)
	if board != null:
		env.remove_child(board)
		root.add_child(board)
		board.position = Vector3(2.15, 0, 1.4)
		board.rotation.y = deg_to_rad(-20.0)
		var chalk := _label(board, "HEUTE\n" + ("Bratwurst\n+ Bier 7,-" if grill else "Maß 9,50\nRadler 4,50"),
			Vector3(0, 0.95, 0.19), 40, Color(0.95, 0.95, 0.9))
		chalk.rotation.x = deg_to_rad(-14.0)
	var crate := env._model("wooden_crate_01", Vector3.ZERO)
	if crate != null:
		env.remove_child(crate)
		root.add_child(crate)
		crate.position = Vector3(-2.1, 0, -0.6)
		crate.rotation.y = deg_to_rad(80.0)
	var boxes := env._model("cardboard_box_01", Vector3.ZERO)
	if boxes != null:
		env.remove_child(boxes)
		root.add_child(boxes)
		boxes.position = Vector3(-2.05, 0.35, -0.55)
		boxes.rotation.y = deg_to_rad(15.0)


func _taps(root: Node3D) -> void:
	var steel := MeshKit.mat(Color(0.78, 0.79, 0.8), 0.2, 0.95)
	var parts: Array = [[Vector3(-0.2, 1.25, 0.82), Vector3(0.7, 0.4, 0.14)]]
	for i in 3:
		parts.append([Vector3(-0.45 + i * 0.25, 1.35, 0.95), Vector3(0.03, 0.03, 0.14)])
		parts.append([Vector3(-0.45 + i * 0.25, 1.48, 0.96), Vector3(0.025, 0.2, 0.025)])
	_box(root, parts, steel)
	# Gläser auf der Theke (Bier: bernsteinfarben mit Schaumkrone)
	var beer := MeshKit.mat(Color(0.85, 0.5, 0.08, 0.85), 0.1)
	beer.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var foam := MeshKit.mat(Color(0.97, 0.95, 0.88), 0.8)
	for i in 5:
		var gx := 0.4 + i * 0.16
		_box(root, [[Vector3(gx, 1.13, 0.98), Vector3(0.08, 0.15, 0.08)]], beer)
		_box(root, [[Vector3(gx, 1.22, 0.98), Vector3(0.08, 0.03, 0.08)]], foam)
	# Edelstahl-Bierfässer hinten
	for bx: float in [-1.15, -0.7, -0.93]:
		_keg(root, Vector3(bx, 0.0 if bx != -0.93 else 0.6, -0.68 if bx != -0.93 else -0.7))


func _keg(parent: Node3D, at: Vector3) -> void:
	var steel := MeshKit.mat(Color(0.8, 0.81, 0.82), 0.28, 0.95)
	var body := CylinderMesh.new()
	body.top_radius = 0.2
	body.bottom_radius = 0.2
	body.height = 0.52
	body.radial_segments = 20
	body.material = steel
	parent.add_child(MeshKit.node(body, at + Vector3(0, 0.3, 0)))
	for y: float in [0.03, 0.57]:
		var rim := TorusMesh.new()
		rim.inner_radius = 0.17
		rim.outer_radius = 0.205
		rim.rings = 20
		rim.ring_segments = 6
		rim.material = steel
		parent.add_child(MeshKit.node(rim, at + Vector3(0, y, 0)))
	var fitting := CylinderMesh.new()
	fitting.top_radius = 0.035
	fitting.bottom_radius = 0.035
	fitting.height = 0.04
	fitting.material = MeshKit.mat(Color(0.15, 0.15, 0.16), 0.4, 0.8)
	parent.add_child(MeshKit.node(fitting, at + Vector3(0, 0.58, 0)))


func _grill(root: Node3D) -> void:
	var black := MeshKit.mat(Color(0.06, 0.06, 0.06), 0.5, 0.6)
	_box(root, [[Vector3(0.6, 1.12, 0.35), Vector3(1.2, 0.14, 0.55)], [Vector3(0.6, 0.6, 0.35), Vector3(1.1, 1.0, 0.5)]], black)
	var coal := MeshKit.mat(Color(0.3, 0.08, 0.02), 0.9)
	coal.emission_enabled = true
	coal.emission = Color(1.0, 0.32, 0.05)
	coal.emission_energy_multiplier = 1.6
	_box(root, [[Vector3(0.6, 1.17, 0.35), Vector3(1.1, 0.02, 0.48)]], coal)
	# Würste auf dem Rost
	var wurst := CapsuleMesh.new()
	wurst.radius = 0.022
	wurst.height = 0.2
	wurst.radial_segments = 8
	wurst.rings = 2
	wurst.material = MeshKit.mat(Color(0.5, 0.25, 0.12), 0.45)
	for i in 8:
		var w := MeshKit.node(wurst, Vector3(0.2 + i * 0.11, 1.2, 0.35 + _rng.randf_range(-0.05, 0.05)))
		w.rotation.x = PI / 2.0
		root.add_child(w)
	# Rauch, der vom Grill aufsteigt
	var smoke := CPUParticles3D.new()
	smoke.position = Vector3(0.6, 1.3, 0.35)
	smoke.amount = 26
	smoke.lifetime = 4.5
	smoke.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	smoke.emission_box_extents = Vector3(0.45, 0.02, 0.2)
	smoke.direction = Vector3(0.15, 1, 0.1)
	smoke.spread = 12.0
	smoke.initial_velocity_min = 0.35
	smoke.initial_velocity_max = 0.6
	smoke.gravity = Vector3(0.12, 0.05, 0)
	smoke.scale_amount_min = 0.6
	smoke.scale_amount_max = 1.0
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.4))
	grow.add_point(Vector2(1, 2.6))
	smoke.scale_amount_curve = grow
	var fade := Gradient.new()
	fade.set_color(0, Color(0.85, 0.84, 0.82, 0.0))
	fade.add_point(0.15, Color(0.82, 0.81, 0.8, 0.22))
	fade.set_color(fade.get_point_count() - 1, Color(0.8, 0.8, 0.8, 0.0))
	smoke.color_ramp = fade
	var q := QuadMesh.new()
	q.size = Vector2(0.5, 0.5)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = MeshKit.soft_dot(64, Color(1, 1, 1, 1), Color(1, 1, 1, 0))
	q.material = m
	smoke.mesh = q
	root.add_child(smoke)
	# Senf und Ketchup
	for i in 2:
		var bottle := CylinderMesh.new()
		bottle.top_radius = 0.025
		bottle.bottom_radius = 0.035
		bottle.height = 0.2
		bottle.radial_segments = 10
		bottle.material = MeshKit.mat(Color(0.75, 0.06, 0.04) if i == 0 else Color(0.85, 0.65, 0.05), 0.3)
		root.add_child(MeshKit.node(bottle, Vector3(-0.9 + i * 0.12, 1.15, 0.95)))
	# Pappteller-Stapel
	var plate := CylinderMesh.new()
	plate.top_radius = 0.1
	plate.bottom_radius = 0.09
	plate.height = 0.06
	plate.material = MeshKit.mat(Color(0.93, 0.92, 0.88), 0.9)
	root.add_child(MeshKit.node(plate, Vector3(-0.55, 1.09, 0.92)))


# --------------------------------------------------------------------------
# Weitere Kleinigkeiten
# --------------------------------------------------------------------------

func _extra_props() -> void:
	env._model("bleach_bottle", Vector3(3.35, 0.27, 3.5), 70.0)
	env._model("plastic_jerrycan", Vector3(2.7, 0, 3.85), 35.0)
	env._model("street_lamp_01", Vector3(0.4, 0, 3.0), 90.0, 0.2)
	env._model("street_lamp_01", Vector3(-1.6, 0, 15.5), 120.0)
	env._model("wooden_crate_01", Vector3(12.1, 0, 16.3), 20.0)
	env._model("cardboard_box_01", Vector3(14.3, 0, 4.4), 25.0)
