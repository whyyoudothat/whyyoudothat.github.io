class_name BuildKit
extends RefCounted
## Bausteine für die Orte: Material mit Foto-Texturen (Poly Haven, CC0, in Welt-
## koordinaten aufgelegt), Kästen, Häuser mit Satteldach, Fenster, Schilder.

const TEX := "res://assets/3d/textures/"
const MODELS := "res://assets/3d/models/"

static var _mats: Dictionary = {}
static var _models: Dictionary = {}


static func tex(id: String, uv_scale: float, tint: Color = Color.WHITE, roughness: float = 1.0) -> StandardMaterial3D:
	var key := "%s_%.3f_%s_%.2f" % [id, uv_scale, tint.to_html(), roughness]
	if _mats.has(key):
		return _mats[key]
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
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mats[key] = m
	return m


static func col(c: Color, rough: float = 0.6, metal: float = 0.0) -> StandardMaterial3D:
	var key := "c_%s_%.2f_%.2f" % [c.to_html(), rough, metal]
	if not _mats.has(key):
		_mats[key] = MeshKit.mat(c, rough, metal)
	return _mats[key]


static func glass() -> StandardMaterial3D:
	if not _mats.has("glass"):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.06, 0.08, 0.1)
		m.metallic = 0.6
		m.roughness = 0.06
		m.metallic_specular = 0.9
		_mats["glass"] = m
	return _mats["glass"]


## Klares Trinkglas: fast durchsichtig, glänzt (Fensterglas ist dunkel getönt).
static func drink_glass() -> StandardMaterial3D:
	if not _mats.has("drink_glass"):
		var m := StandardMaterial3D.new()
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(0.92, 0.96, 0.98, 0.22)
		m.roughness = 0.04
		m.metallic_specular = 0.9
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_mats["drink_glass"] = m
	return _mats["drink_glass"]


## Kasten (Mitte, Größe) mit Drehung um y, als eigener Knoten.
static func box(parent: Node3D, center: Vector3, size: Vector3, mat: Material, rot_y: float = 0.0, shadows: bool = true) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = b
	mi.material_override = mat
	mi.position = center
	mi.rotation.y = rot_y
	if not shadows:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func cyl(parent: Node3D, center: Vector3, radius: float, height: float, mat: Material, sides: int = 12, top_r: float = -1.0) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = radius if top_r < 0.0 else top_r
	c.bottom_radius = radius
	c.height = height
	c.radial_segments = sides
	c.rings = 1
	var mi := MeshInstance3D.new()
	mi.mesh = c
	mi.material_override = mat
	mi.position = center
	parent.add_child(mi)
	return mi


## Poly-Haven-Modell laden und hinstellen.
static func model(parent: Node3D, id: String, at: Vector3, rot_deg: float = 0.0, scale: float = 1.0) -> Node3D:
	var path := "%s%s/%s_1k.gltf" % [MODELS, id, id]
	if not ResourceLoader.exists(path):
		return null
	if not _models.has(id):
		_models[id] = load(path)
	var ps: PackedScene = _models[id]
	if ps == null:
		return null
	var n := ps.instantiate() as Node3D
	n.position = at
	n.rotation_degrees.y = rot_deg
	n.scale = Vector3.ONE * scale
	parent.add_child(n)
	return n


static func label(parent: Node3D, text: String, at: Vector3, size: int, color: Color, rot_y: float = 0.0, outline: int = 0) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.pixel_size = 0.004
	l.modulate = color
	l.outline_size = outline
	l.outline_modulate = Color(0, 0, 0, 0.8)
	l.position = at
	l.rotation.y = rot_y
	l.shaded = true
	l.double_sided = false
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	parent.add_child(l)
	return l


## Wohnhaus mit Satteldach. Ursprung = Mitte am Boden, Vorderseite (Tür) zeigt nach +z.
## size = (Breite, Wandhöhe, Tiefe)
static func house(parent: Node3D, at: Vector3, rot_y: float, size: Vector3, wall: Material, roof: Material,
		rng: RandomNumberGenerator, fachwerk: bool = false, shop_sign: String = "") -> Node3D:
	var root := Node3D.new()
	root.position = at
	root.rotation.y = rot_y
	parent.add_child(root)
	var w := size.x
	var h := size.y
	var d := size.z
	box(root, Vector3(0, h / 2.0, 0), Vector3(w, h, d), wall)
	# Sockel
	box(root, Vector3(0, 0.3, 0), Vector3(w + 0.06, 0.6, d + 0.06), tex("rough_concrete", 0.5, Color(0.62, 0.6, 0.56)))
	# Dach: zwei schräge Platten + Giebeldreiecke
	var pitch := deg_to_rad(rng.randf_range(38.0, 48.0))
	var over := 0.45
	var half := d / 2.0 + over
	var rise := (d / 2.0) * tan(pitch)
	var slab_len := half / cos(pitch)
	for s: float in [-1.0, 1.0]:
		var mi := box(root, Vector3(0, h + rise / 2.0 + 0.08 - over * tan(pitch) / 2.0, s * half / 2.0), Vector3(w + over * 2.0, 0.18, slab_len), roof)
		mi.rotation.x = s * pitch
	var gable := _gable(w, d, rise)
	var gi := MeshInstance3D.new()
	gi.mesh = gable
	gi.material_override = wall
	gi.position = Vector3(0, h, 0)
	root.add_child(gi)
	# Schornstein
	if rng.randf() < 0.7:
		box(root, Vector3(w * rng.randf_range(-0.3, 0.3), h + rise * 0.8, d * 0.15), Vector3(0.6, rise * 0.8 + 0.6, 0.6), tex("red_brick", 0.6))
	# Fenster vorne/hinten
	var floors := maxi(1, int(h / 2.9))
	var n_win := maxi(1, int((w - 1.0) / 2.3))
	var shutter: Color = [Color(0.22, 0.33, 0.2), Color(0.35, 0.22, 0.14), Color(0.3, 0.36, 0.45)][rng.randi() % 3]
	var has_shutters := rng.randf() < 0.45
	for side: float in [1.0, -1.0]:
		for f in floors:
			var y := 1.55 + f * 2.85
			for k in n_win:
				var x := -w / 2.0 + (k + 0.5) * w / n_win
				if side > 0.0 and f == 0 and k == int(n_win / 2.0):
					_door(root, Vector3(x, 0, d / 2.0), rng)
					continue
				_window(root, Vector3(x, y, side * (d / 2.0 + 0.01)), side < 0.0, has_shutters, shutter)
	# Seitenfenster im Giebel
	for side: float in [1.0, -1.0]:
		_window(root, Vector3(side * (w / 2.0 + 0.01), h + rise * 0.35, 0), false, false, shutter, PI / 2.0 * side)
	if fachwerk:
		_fachwerk(root, w, h, d)
	if shop_sign != "":
		var board := box(root, Vector3(0, 3.05, d / 2.0 + 0.08), Vector3(minf(w - 1.0, 5.5), 0.55, 0.06), col(Color(0.15, 0.13, 0.12), 0.5))
		board.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		label(root, shop_sign, Vector3(0, 3.05, d / 2.0 + 0.115), 88, Color(0.95, 0.88, 0.7))
	return root


static func _gable(w: float, d: float, rise: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s: float in [-1.0, 1.0]:
		var x := s * w / 2.0
		var pts: Array = [Vector3(x, 0, -d / 2.0), Vector3(x, 0, d / 2.0), Vector3(x, rise, 0)]
		for i: int in [0, 1, 2, 0, 2, 1]:
			st.set_normal(Vector3(s, 0, 0))
			st.set_uv(Vector2(pts[i].z, pts[i].y))
			st.add_vertex(pts[i])
	st.generate_tangents()
	return st.commit()


static func _window(root: Node3D, at: Vector3, back: bool, shutters: bool, shutter_col: Color, rot: float = 0.0) -> void:
	var w := Node3D.new()
	w.position = at
	w.rotation.y = rot + (PI if back else 0.0)
	root.add_child(w)
	var frame := col(Color(0.92, 0.92, 0.9), 0.5)
	box(w, Vector3(0, 0, 0.0), Vector3(1.0, 1.25, 0.04), glass(), 0.0, false)
	for b: Array in [[Vector3(0, 0.64, 0.03), Vector3(1.12, 0.08, 0.08)], [Vector3(0, -0.64, 0.05), Vector3(1.2, 0.07, 0.16)],
			[Vector3(-0.54, 0, 0.03), Vector3(0.07, 1.3, 0.08)], [Vector3(0.54, 0, 0.03), Vector3(0.07, 1.3, 0.08)],
			[Vector3(0, 0.12, 0.03), Vector3(1.0, 0.05, 0.05)], [Vector3(0, 0, 0.03), Vector3(0.05, 1.25, 0.05)]]:
		box(w, b[0], b[1], frame, 0.0, false)
	if shutters:
		for s: float in [-1.0, 1.0]:
			box(w, Vector3(s * 0.83, 0, 0.04), Vector3(0.5, 1.3, 0.04), col(shutter_col, 0.7), 0.0, false)


static func _door(root: Node3D, at: Vector3, rng: RandomNumberGenerator) -> void:
	var c: Color = [Color(0.35, 0.2, 0.12), Color(0.2, 0.25, 0.3), Color(0.45, 0.12, 0.1)][rng.randi() % 3]
	box(root, at + Vector3(0, 1.12, 0.03), Vector3(1.1, 2.2, 0.06), col(c, 0.55))
	box(root, at + Vector3(0, 2.3, 0.05), Vector3(1.3, 0.14, 0.1), col(Color(0.9, 0.9, 0.88), 0.5))
	box(root, at + Vector3(0, 0.09, 0.45), Vector3(1.6, 0.18, 0.8), tex("rough_concrete", 0.6, Color(0.7, 0.68, 0.64)))
	box(root, at + Vector3(0.38, 1.05, 0.07), Vector3(0.05, 0.05, 0.08), col(Color(0.75, 0.65, 0.3), 0.3, 0.9))


static func _fachwerk(root: Node3D, w: float, h: float, d: float) -> void:
	var wood := col(Color(0.2, 0.12, 0.07), 0.8)
	for side: float in [1.0, -1.0]:
		var z := side * (d / 2.0 + 0.03)
		var x := -w / 2.0
		while x <= w / 2.0 + 0.01:
			box(root, Vector3(x, h / 2.0 + 0.3, z), Vector3(0.16, h - 0.6, 0.05), wood, 0.0, false)
			x += 1.25
		for y: float in [0.65, h * 0.5, h - 0.05]:
			box(root, Vector3(0, y, z), Vector3(w, 0.16, 0.05), wood, 0.0, false)


## Schild auf zwei Pfosten (Text vorne), Ursprung am Boden.
static func sign_board(parent: Node3D, at: Vector3, rot_y: float, text: String, size: Vector2, bg: Color, fg: Color, font: int = 96) -> Node3D:
	var root := Node3D.new()
	root.position = at
	root.rotation.y = rot_y
	parent.add_child(root)
	var post := col(Color(0.5, 0.5, 0.52), 0.4, 0.8)
	for s: float in [-1.0, 1.0]:
		box(root, Vector3(s * size.x * 0.4, (1.0 + size.y) / 2.0, -0.04), Vector3(0.08, 1.0 + size.y, 0.08), post)
	box(root, Vector3(0, 1.0 + size.y / 2.0, 0), Vector3(size.x, size.y, 0.05), col(bg, 0.55))
	var l := label(root, text, Vector3(0, 1.0 + size.y / 2.0, 0.03), font, fg)
	l.width = size.x / l.pixel_size * 0.92
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return root
