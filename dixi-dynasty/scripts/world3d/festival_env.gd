class_name FestivalEnv
extends Node3D
## Die 3D-Umgebung des Dorffests: echter 360°-Himmel, Sonne, Wiese mit Matsch,
## Grasbüschel, Bauzaun, Bierzelt, Wimpelketten, Deko und herumstehende Besucher.
## Alle Fotos/Modelle sind frei (Poly Haven, CC0) oder selbst erzeugt.

const HDRI := "res://assets/3d/hdri/kloofendal_48d_partly_cloudy_puresky/kloofendal_48d_partly_cloudy_puresky_4k.hdr"
const TEX := "res://assets/3d/textures/"
const MODELS := "res://assets/3d/models/"
## Richtung zur Sonne im Himmelsfoto (berechnet aus dem hellsten Punkt).
const SUN_DIR := Vector3(-0.377, 0.743, 0.553)
## Bereich der Matsch-Maske (x, z, Breite, Tiefe in Metern).
const MASK_RECT := Rect2(-20, -20, 60, 60)
const MASK_SIZE := 384

var world: World
var sun: DirectionalLight3D
var environment: Environment
## Hindernisse im begehbaren Bereich: [Vector2 Mitte (m), Radius (m)]
var obstacles: Array = []
var _mask: Image
var _rng := RandomNumberGenerator.new()
var _tables: Array[Node3D] = []
## Echte 3D-Menschen der Kulisse (sitzen, stehen, reden, trinken)
var crowd: Array[Node3D] = []
## Die große Landschaft drumherum
var ow: OpenWorld
## Die Orte (Dorf, Baustelle, Festival, Stadion, Rastplatz, Hafen)
var sites3d: Sites3D
## Raster für schnelle Hindernis-Abfragen (Zelle -> Liste)
var _ogrid: Dictionary = {}
var _ogrid_n: int = -1
const OGRID_CELL := 8.0


func setup(p_world: World) -> void:
	world = p_world
	_rng.seed = 4711
	_environment()
	ow = OpenWorld.new()
	add_child(ow)
	ow.prepare(world)
	_paint_mask()
	Sites3D.paint(ow.terrain)
	var detail := ImageTexture.create_from_image(_mask)
	ow.finish(detail, MASK_RECT)
	sites3d = Sites3D.new()
	add_child(sites3d)
	sites3d.build(self, world)
	var ambient := AmbientPeople.new()
	add_child(ambient)
	ambient.setup(self)
	var fun := FunEvents.new()
	add_child(fun)
	fun.setup(self)
	var amb := Ambience.new()
	add_child(amb)
	amb.setup(self)
	var eggs := EasterEggs.new()
	eggs.world = world
	add_child(eggs)
	_fence()
	_tent()
	_bunting(Vector3(-3.0, 4.2, 2.6), Vector3(17.5, 4.2, 2.6), 0.9)
	_bunting(Vector3(-1.5, 3.2, -4.6), Vector3(15.5, 3.2, -4.6), 0.5)
	_props()
	FestDressing.build(self)
	_grass()
	_crowd()
	_grass_blockers()


# --------------------------------------------------------------------------
# Himmel, Licht
# --------------------------------------------------------------------------

func _environment() -> void:
	environment = Environment.new()
	var sky := Sky.new()
	var sky_mat := PanoramaSkyMaterial.new()
	sky_mat.panorama = load(HDRI)
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_256
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.9
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	environment.tonemap_exposure = 1.05
	environment.ssao_enabled = true
	environment.ssao_radius = 1.0
	environment.ssao_intensity = 1.8
	environment.ssil_enabled = false
	environment.glow_enabled = true
	environment.glow_intensity = 0.25
	environment.glow_bloom = 0.03
	environment.fog_enabled = true
	environment.fog_density = 0.0006
	environment.fog_aerial_perspective = 0.85
	environment.fog_sky_affect = 0.0
	environment.fog_light_color = Color(0.72, 0.8, 0.9)
	environment.fog_height = 0.0
	environment.fog_height_density = 0.0
	environment.adjustment_enabled = true
	environment.adjustment_saturation = 1.08
	environment.adjustment_contrast = 1.08
	var we := WorldEnvironment.new()
	we.environment = environment
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.light_energy = 1.25
	sun.light_color = Color(1.0, 0.96, 0.9)
	sun.shadow_enabled = true
	sun.shadow_blur = 1.5
	sun.directional_shadow_max_distance = 140.0
	sun.directional_shadow_split_1 = 0.06
	sun.directional_shadow_split_2 = 0.18
	sun.directional_shadow_split_3 = 0.45
	sun.directional_shadow_blend_splits = true
	add_child(sun)
	sun.look_at_from_position(Vector3.ZERO, -SUN_DIR, Vector3.UP)


# --------------------------------------------------------------------------
# Boden
# --------------------------------------------------------------------------

## Wo die Leute laufen, ist die Wiese zertrampelt.
func _paint_mask() -> void:
	var data := PackedFloat32Array()
	data.resize(MASK_SIZE * MASK_SIZE)
	for site: Dictionary in world.sites:
		var spawn := Vector2(site["guest_spawn"][0], site["guest_spawn"][1]) / Space.PX_PER_M
		if not MASK_RECT.grow(4.0).has_point(spawn):
			continue
		for d in world.dixis:
			if world.sites[d.site] != site:
				continue
			var door := d.door_pos() / Space.PX_PER_M
			_blob(data, door + Vector2(0, 0.3), 1.25, 1.0)
			_blob(data, door + Vector2(0, 1.3), 1.0, 0.8)
			var steps := 14
			for i in steps + 1:
				var p := spawn.lerp(door + Vector2(0, 0.8), float(i) / steps)
				_blob(data, p, 0.75 + _rng.randf() * 0.3, 0.75)
		for s: Array in site["idle_spots"]:
			_blob(data, Vector2(s[0], s[1]) / Space.PX_PER_M, 0.9, 0.7)
		_blob(data, spawn, 1.6, 0.9)
	_mask = Image.create_from_data(MASK_SIZE, MASK_SIZE, false, Image.FORMAT_RF, data.to_byte_array())


func _blob(data: PackedFloat32Array, c: Vector2, r: float, strength: float) -> void:
	var px := (c - MASK_RECT.position) / MASK_RECT.size * MASK_SIZE
	var pr := r / MASK_RECT.size.x * MASK_SIZE
	for y in range(maxi(0, int(px.y - pr)), mini(MASK_SIZE, int(px.y + pr) + 1)):
		for x in range(maxi(0, int(px.x - pr)), mini(MASK_SIZE, int(px.x + pr) + 1)):
			var d := Vector2(x, y).distance_to(px) / pr
			if d < 1.0:
				var i := y * MASK_SIZE + x
				data[i] = maxf(data[i], strength * (1.0 - d * d))


func mud_at(p: Vector2) -> float:
	var q := ((p - MASK_RECT.position) / MASK_RECT.size * MASK_SIZE).floor()
	if q.x < 0 or q.y < 0 or q.x >= MASK_SIZE or q.y >= MASK_SIZE:
		return 0.0
	return _mask.get_pixel(int(q.x), int(q.y)).r


func _ground() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(240, 240)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/ground.gdshader")
	var g := TEX + "sparse_grass/sparse_grass_"
	var mud := TEX + "brown_mud_leaves_01/brown_mud_leaves_01_"
	m.set_shader_parameter("grass_albedo", load(g + "diff_2k.jpg"))
	m.set_shader_parameter("grass_normal", load(g + "nor_gl_2k.jpg"))
	m.set_shader_parameter("grass_rough", load(g + "rough_2k.jpg"))
	m.set_shader_parameter("mud_albedo", load(mud + "diff_2k.jpg"))
	m.set_shader_parameter("mud_normal", load(mud + "nor_gl_2k.jpg"))
	m.set_shader_parameter("mud_rough", load(mud + "rough_2k.jpg"))
	m.set_shader_parameter("mask", ImageTexture.create_from_image(_mask))
	m.set_shader_parameter("mask_rect", Vector4(MASK_RECT.position.x, MASK_RECT.position.y, MASK_RECT.size.x, MASK_RECT.size.y))
	var noise := NoiseTexture2D.new()
	noise.seamless = true
	noise.width = 256
	noise.height = 256
	noise.noise = FastNoiseLite.new()
	m.set_shader_parameter("noise", noise)
	plane.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = plane
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Echte Grasbüschel und Löwenzahn (3D-Scans), nur wo nicht zertrampelt.
func _grass() -> void:
	var sets: Array = [["grass_medium_01", 420, 0.62], ["dandelion_01", 160, 1.0]]
	for s: Array in sets:
		var variants := _mesh_variants(str(s[0]))
		if variants.is_empty():
			continue
		var per: Array = []
		for v in variants:
			per.append([])
		var placed := 0
		var tries := 0
		while placed < int(s[1]) and tries < int(s[1]) * 6:
			tries += 1
			var p := Vector2(_rng.randf_range(-14.0, 30.0), _rng.randf_range(2.6, 30.0))
			if _rng.randf() < 0.35:
				p = Vector2(_rng.randf_range(-14.0, 30.0), _rng.randf_range(1.0, 3.2))  # am Zaun wächst mehr
			if mud_at(p) > 0.12 or _blocked(p, 0.3):
				continue
			var t := Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * _rng.randf_range(0.7, 1.3) * float(s[2])),
					Vector3(p.x, 0.0, p.y))
			(per[_rng.randi() % per.size()] as Array).append(t)
			placed += 1
		for i in variants.size():
			var list: Array = per[i]
			if list.is_empty():
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = variants[i]
			mm.instance_count = list.size()
			for k in list.size():
				mm.set_instance_transform(k, list[k])
			var mmi := MultiMeshInstance3D.new()
			mmi.multimesh = mm
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mmi.visibility_range_end = 40.0
			add_child(mmi)


## Alle Einzel-Meshes eines Poly-Haven-Sets (jede Variante um ihren Fußpunkt zentriert).
func _mesh_variants(id: String) -> Array[Mesh]:
	var out: Array[Mesh] = []
	var ps := load("%s%s/%s_1k.gltf" % [MODELS, id, id]) as PackedScene
	if ps == null:
		return out
	var root := ps.instantiate()
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		var src := mi.mesh as ArrayMesh
		if src == null:
			continue
		var center := mi.get_aabb().get_center()
		var shifted := ArrayMesh.new()
		for si in src.get_surface_count():
			var arrays := src.surface_get_arrays(si)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			for vi in verts.size():
				verts[vi] = mi.transform.basis * verts[vi] - Vector3(center.x, 0, center.z)
			arrays[Mesh.ARRAY_VERTEX] = verts
			shifted.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			shifted.surface_set_material(si, src.surface_get_material(si))
		out.append(shifted)
	root.free()
	return out


# --------------------------------------------------------------------------
# Bauzaun, Zelt, Wimpel
# --------------------------------------------------------------------------

func _fence() -> void:
	var z := 2.4
	var panel_w := 3.45
	var metal := MeshKit.mat(Color(0.7, 0.71, 0.7), 0.4, 0.85)
	var concrete := MeshKit.mat(Color(0.55, 0.54, 0.5), 0.95)
	var grid := ShaderMaterial.new()
	grid.shader = load("res://shaders/fence_mesh.gdshader")
	var x := -5.0
	while x < 21.0:
		var frame: Array = [
			[Vector3(x + 0.02, 1.05, z), Vector3(0.04, 2.0, 0.04)],
			[Vector3(x + panel_w - 0.02, 1.05, z), Vector3(0.04, 2.0, 0.04)],
			[Vector3(x + panel_w / 2.0, 2.04, z), Vector3(panel_w, 0.04, 0.04)],
			[Vector3(x + panel_w / 2.0, 0.08, z), Vector3(panel_w, 0.04, 0.04)],
		]
		add_child(MeshKit.node(MeshKit.boxes(frame, metal)))
		var q := QuadMesh.new()
		q.size = Vector2(panel_w - 0.04, 1.92)
		q.material = grid
		var mesh_node := MeshKit.node(q, Vector3(x + panel_w / 2.0, 1.06, z))
		mesh_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		add_child(mesh_node)
		add_child(MeshKit.node(MeshKit.boxes([[Vector3(x, 0.08, z), Vector3(0.22, 0.16, 0.7)]], concrete)))
		x += panel_w


func _tent() -> void:
	var x0 := -2.0
	var x1 := 16.0
	var z_front := -4.2
	var z_back := -14.0
	var eave := 2.7
	var ridge := 4.9
	var white := MeshKit.mat(Color(0.93, 0.93, 0.9), 0.55)
	white.cull_mode = BaseMaterial3D.CULL_DISABLED
	var pole := MeshKit.mat(Color(0.75, 0.76, 0.78), 0.35, 0.9)
	# Wände hinten und an den Seiten, vorne offen mit Blende oben
	add_child(MeshKit.node(MeshKit.boxes([
		[Vector3((x0 + x1) / 2.0, eave / 2.0, z_back), Vector3(x1 - x0, eave, 0.03)],
		[Vector3(x0, eave / 2.0, (z_front + z_back) / 2.0), Vector3(0.03, eave, z_front - z_back)],
		[Vector3(x1, eave / 2.0, (z_front + z_back) / 2.0), Vector3(0.03, eave, z_front - z_back)],
		[Vector3((x0 + x1) / 2.0, eave - 0.2, z_front), Vector3(x1 - x0, 0.4, 0.03)],
	], white)))
	var poles: Array = []
	var px := x0
	while px <= x1 + 0.01:
		poles.append([Vector3(px, eave / 2.0, z_front), Vector3(0.08, eave, 0.08)])
		px += 3.0
	# Alu-Stützen außen an den Wänden und Sprossenfenster in den Seitenplanen
	var frames: Array = []
	var panes: Array = []
	for wx: float in [x0, x1]:
		var out := signf(wx - (x0 + x1) / 2.0)
		var zz := z_front
		while zz >= z_back - 0.01:
			frames.append([Vector3(wx + out * 0.05, eave / 2.0, zz), Vector3(0.07, eave, 0.09)])
			zz -= 2.45
		for k in 3:
			var wz := lerpf(z_front, z_back, (float(k) + 0.5) / 3.0)
			panes.append([Vector3(wx + out * 0.02, 1.55, wz), Vector3(0.02, 0.8, 1.5)])
			frames.append([Vector3(wx + out * 0.035, 1.55, wz), Vector3(0.02, 0.84, 0.04)])
			frames.append([Vector3(wx + out * 0.035, 1.55, wz), Vector3(0.02, 0.04, 1.54)])
			frames.append([Vector3(wx + out * 0.035, 1.97, wz), Vector3(0.02, 0.04, 1.54)])
			frames.append([Vector3(wx + out * 0.035, 1.13, wz), Vector3(0.02, 0.04, 1.54)])
	var bx := x0
	while bx <= x1 + 0.01:
		frames.append([Vector3(bx, eave / 2.0, z_back - 0.05), Vector3(0.09, eave, 0.07)])
		bx += 3.0
	add_child(MeshKit.node(MeshKit.boxes(poles + frames, pole)))
	var pane_mat := MeshKit.mat(Color(0.55, 0.6, 0.62), 0.12)
	pane_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pane_mat.albedo_color.a = 0.55
	add_child(MeshKit.node(MeshKit.boxes(panes, pane_mat)))
	# Spannseile an den Giebeln, Heringe im Boden
	var rope := MeshKit.mat(Color(0.85, 0.83, 0.78), 0.8)
	var ropes: Array = []
	for gx: float in [x0, x1]:
		var out2 := signf(gx - (x0 + x1) / 2.0)
		for gz: float in [z_front + 0.6, (z_front + z_back) / 2.0, z_back - 0.6]:
			var top := Vector3(gx, eave, gz)
			var peg := Vector3(gx + out2 * 1.6, 0.05, gz)
			var mid := (top + peg) / 2.0
			var rope_len := top.distance_to(peg)
			var r := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.008
			cyl.bottom_radius = 0.008
			cyl.height = rope_len
			cyl.radial_segments = 4
			cyl.material = rope
			r.mesh = cyl
			r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(r)
			r.position = mid
			r.basis = Basis(Vector3.UP.cross(top - peg).normalized(), Vector3.UP.angle_to(top - peg))
			ropes.append([peg + Vector3(0, 0.08, 0), Vector3(0.04, 0.2, 0.04)])
	add_child(MeshKit.node(MeshKit.boxes(ropes, pole)))
	# Dach mit weiß-blauen Bahnen
	var stripes := Image.create_empty(8, 2, false, Image.FORMAT_RGB8)
	for i in 8:
		var c := Color(0.95, 0.95, 0.93) if i % 2 == 0 else Color(0.18, 0.42, 0.72)
		stripes.set_pixel(i, 0, c)
		stripes.set_pixel(i, 1, c)
	var roof_mat := MeshKit.mat(Color.WHITE, 0.6)
	roof_mat.albedo_texture = ImageTexture.create_from_image(stripes)
	roof_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	roof_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var zm := (z_front + z_back) / 2.0
	var u1 := (x1 - x0) / 4.0
	var slopes: Array = [[z_front - 0.4, zm], [z_back - 0.4, zm]]
	for s: Array in slopes:
		var ze: float = s[0]
		var a := Vector3(x0 - 0.3, eave - 0.1, ze)
		var b := Vector3(x1 + 0.3, eave - 0.1, ze)
		var c := Vector3(x1 + 0.3, ridge, zm)
		var d := Vector3(x0 - 0.3, ridge, zm)
		var n := (b - a).cross(d - a).normalized()
		if n.y < 0.0:
			n = -n
		for v: Array in [[a, Vector2(0, 0)], [b, Vector2(u1, 0)], [c, Vector2(u1, 1)], [a, Vector2(0, 0)], [c, Vector2(u1, 1)], [d, Vector2(0, 1)]]:
			st.set_normal(n)
			st.set_uv(v[1])
			st.add_vertex(v[0])
	for gx: float in [x0, x1]:
		for v: Vector3 in [Vector3(gx, eave, z_front), Vector3(gx, eave, z_back), Vector3(gx, ridge, zm)]:
			st.set_normal(Vector3(signf(gx - 7.0), 0, 0))
			st.set_uv(Vector2(0.01, 0.5))
			st.add_vertex(v)
	st.set_material(roof_mat)
	add_child(MeshKit.node(st.commit()))
	# Bierbänke im Zelt
	for tx: float in [1.0, 4.5, 8.0, 11.5]:
		for tz: float in [-7.0, -11.0]:
			_model("wooden_picnic_table", Vector3(tx, 0, tz), 90.0)


## Wimpelkette zwischen zwei Punkten, leicht durchhängend.
func _bunting(a: Vector3, b: Vector3, sag: float) -> void:
	var colors: Array[Color] = [Color(0.8, 0.15, 0.12), Color(0.95, 0.8, 0.2), Color(0.15, 0.4, 0.75),
		Color(0.2, 0.6, 0.3), Color(0.95, 0.95, 0.93)]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var length := a.distance_to(b)
	var n := int(length / 0.38)
	var curve := func(t: float) -> Vector3:
		return a.lerp(b, t) + Vector3(0, -sag * 4.0 * t * (1.0 - t), 0)
	for i in n:
		var t0 := float(i) / n
		var t1 := (float(i) + 0.75) / n
		var p0: Vector3 = curve.call(t0)
		var p1: Vector3 = curve.call(t1)
		var tip := (p0 + p1) / 2.0 + Vector3(0, -0.3, 0.02)
		st.set_color(colors[i % colors.size()])
		st.set_normal(Vector3.BACK)
		st.add_vertex(p0)
		st.add_vertex(p1)
		st.add_vertex(tip)
	var m := MeshKit.mat(Color.WHITE, 0.8)
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	st.set_material(m)
	add_child(MeshKit.node(st.commit()))
	# Masten an den Enden
	var wood := MeshKit.mat(Color(0.42, 0.3, 0.2), 0.8)
	for p: Vector3 in [a, b]:
		add_child(MeshKit.node(MeshKit.boxes([[Vector3(p.x, p.y / 2.0, p.z), Vector3(0.1, p.y, 0.1)]], wood)))


# --------------------------------------------------------------------------
# Deko (Poly-Haven-Modelle) und Besucher
# --------------------------------------------------------------------------

func _model(id: String, at: Vector3, rot_deg: float = 0.0, radius: float = 0.0) -> Node3D:
	var ps := load("%s%s/%s_1k.gltf" % [MODELS, id, id]) as PackedScene
	if ps == null:
		return null
	var n := ps.instantiate() as Node3D
	n.position = at
	n.rotation.y = deg_to_rad(rot_deg)
	add_child(n)
	if id == "wooden_picnic_table":
		_tables.append(n)
	if radius > 0.0:
		obstacles.append([Vector2(at.x, at.z), radius])
	return n


func _props() -> void:
	# Biergarten vor dem Platz
	for p: Vector3 in [Vector3(14.6, 0, 9.2), Vector3(17.8, 0, 9.2), Vector3(14.6, 0, 13.4), Vector3(17.8, 0, 13.4)]:
		_model("wooden_picnic_table", p, 0.0, 1.35)
	_model("plastic_monobloc_chair_01", Vector3(12.9, 0, 10.6), 70.0, 0.35)
	_model("plastic_monobloc_chair_01", Vector3(16.2, 0, 11.4), 200.0, 0.35)
	_model("wooden_barrels_01", Vector3(20.5, 0, 5.6), 20.0, 2.2)
	_model("metal_trash_can", Vector3(12.9, 0, 3.7), 0.0, 1.0)
	_model("trashbag", Vector3(13.95, 0, 4.45), 30.0, 0.3)
	_model("portable_generator", Vector3(15.2, 0, 3.15), -20.0)
	_model("WetFloorSign_01", Vector3(3.3, 0, 5.2), 25.0, 0.25)
	# Putzecke neben dem ersten Dixi
	_model("plastic_crate_01", Vector3(3.2, 0, 3.6), 10.0)
	_model("multi_cleaner_5_litre", Vector3(3.2, 0.26, 3.6), 40.0)
	_model("plastic_crate_01", Vector3(3.55, 0, 3.35), -15.0)
	var broom := _model("wooden_broom", Vector3(2.85, 0, 3.15), 0.0)
	if broom != null:
		broom.rotation = Vector3(deg_to_rad(-14.0), deg_to_rad(10.0), 0)


func _blocked(p: Vector2, extra: float) -> bool:
	for o: Array in obstacles:
		if p.distance_to(o[0]) < float(o[1]) + extra:
			return true
	return p.y > -14.5 and p.y < -3.8 and p.x > -2.5 and p.x < 16.5


## Festbesucher der Kulisse (nicht Teil der Simulation, nur Stimmung):
## sitzen an den Bierbänken, stehen in Grüppchen, reden, trinken, lachen.
func _crowd() -> void:
	if Human3D.has_people():
		_crowd_3d()
		return
	var n := Art.count("guest")
	if n == 0:
		return
	var spots: Array[Vector2] = [Vector2(13.2, 8.6), Vector2(16.1, 8.1), Vector2(19.3, 10.2), Vector2(13.4, 12.6),
		Vector2(19.2, 14.0), Vector2(16.0, 15.1), Vector2(2.0, -6.0), Vector2(5.5, -6.6), Vector2(9.2, -5.8),
		Vector2(12.8, -6.4), Vector2(3.2, -9.4), Vector2(7.1, -10.1), Vector2(10.5, -9.0), Vector2(14.2, -10.5),
		Vector2(0.5, -12.0), Vector2(6.0, -12.6), Vector2(-4.5, 7.5), Vector2(23.0, 9.0)]
	for i in spots.size():
		var p := Person3D.new()
		p.height_m = _rng.randf_range(1.62, 1.86)
		p.position = Vector3(spots[i].x, 0, spots[i].y)
		p.facing_dir = Vector3.RIGHT if _rng.randf() < 0.5 else Vector3.LEFT
		add_child(p)
		p.show_photo([("guest_%d" % (1 + (i * 7 + 3) % n))] as Array[String])


func _crowd_3d() -> void:
	var pool: Array[String] = []
	for a in Human3D.available():
		if not a.begins_with("Construction"):
			pool.append(a)
	if pool.is_empty():
		return
	var pick := 0
	var sit_anims: Array[String] = ["sit_table_idle_neutral_01", "sit_table_idle_relaxed_01"]
	# An jedem Tisch sitzen Leute auf beiden Bänken
	for t in _tables:
		var box := _world_aabb(t)
		var long_x := box.size.x >= box.size.z
		var c := box.get_center()
		var half_short := (box.size.z if long_x else box.size.x) / 2.0
		var half_long := (box.size.x if long_x else box.size.z) / 2.0
		var seats := _rng.randi_range(2, 4)
		for s in seats:
			var side := 1.0 if s % 2 == 0 else -1.0
			var along := _rng.randf_range(-half_long + 0.45, half_long - 0.45)
			var out := half_short - 0.12
			var pos := Vector3(c.x + (along if long_x else side * out), 0.0, c.z + (side * out if long_x else along))
			var look := Vector3(c.x, 0, c.z) - pos
			look = Vector3(0, 0, look.z) if long_x else Vector3(look.x, 0, 0)
			_add_crowd(pool[pick % pool.size()], pos, look, sit_anims[_rng.randi() % sit_anims.size()])
			pick += 7
	# Grüppchen, die zusammen stehen
	var groups: Array[Vector2] = [Vector2(19.8, 7.6), Vector2(11.6, 7.2), Vector2(6.0, -5.4), Vector2(-3.8, 6.8)]
	var stand_anims: Array[String] = ["gestic_talk_neutral_01", "gestic_listen_neutral_01", "drink_drinking",
		"gestic_laugh_low", "idle_neutral_01", "cheer_01"]
	for g in groups:
		var count := _rng.randi_range(2, 4)
		for k in count:
			var a := TAU * float(k) / float(count) + _rng.randf() * 0.4
			var pos := Vector3(g.x + cos(a) * 0.75, 0, g.y + sin(a) * 0.75)
			_add_crowd(pool[pick % pool.size()], pos, Vector3(g.x, 0, g.y) - pos, stand_anims[_rng.randi() % stand_anims.size()])
			pick += 5
		obstacles.append([g, 1.2])


func _add_crowd(avatar: String, pos: Vector3, look: Vector3, anim: String) -> void:
	var h := Human3D.new()
	add_child(h)
	h.setup(avatar)
	h.position = pos
	h.face(look)
	h.play(anim, _rng.randf_range(0.9, 1.1), _rng.randf() * 30.0)
	crowd.append(h)


func _world_aabb(n: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for m in n.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		# Transform bis zu dieser Umgebung (funktioniert auch vor dem Einhängen in den Baum)
		var xf := Transform3D.IDENTITY
		var node: Node = mi
		while node != null and node != self:
			xf = (node as Node3D).transform * xf
			node = node.get_parent()
		var b := xf * mi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box


## Kein Gras unter Zelt, Matten, Dixis und Kram.
func _grass_blockers() -> void:
	var g := ow.grass
	for o: Array in obstacles:
		g.blockers.append([o[0], float(o[1]) + 0.1])
	for d in world.dixis:
		g.blockers.append([d.pos / Space.PX_PER_M + Vector2(0, -0.58), 0.95])
	g.rects.append(Rect2(-2.1, -14.1, 18.2, 10.0))  # Bierzelt
	g.rects.append(Rect2(3.7, 3.0, 7.4, 3.0))  # Dixis + Matten
	g.blockers.append([Vector2(-4.1, 10.2), 2.6])  # Bierstand
	g.blockers.append([Vector2(21.9, 11.8), 2.6])  # Bratwurststand
	for t in ow.trees.trunks:
		obstacles.append(t)


## Hindernisse in der Nähe eines Punkts (m), über ein Raster statt alle durchzugehen.
func obstacles_near(m: Vector2) -> Array:
	if _ogrid_n != obstacles.size():
		_build_ogrid()
	var k := Vector2i(floori(m.x / OGRID_CELL), floori(m.y / OGRID_CELL))
	return _ogrid.get(k, [])


func _build_ogrid() -> void:
	_ogrid.clear()
	_ogrid_n = obstacles.size()
	for o: Array in obstacles:
		var c: Vector2 = o[0]
		var r := float(o[1]) + 0.6
		var a := Vector2i(floori((c.x - r) / OGRID_CELL), floori((c.y - r) / OGRID_CELL))
		var b := Vector2i(floori((c.x + r) / OGRID_CELL), floori((c.y + r) / OGRID_CELL))
		for y in range(a.y, b.y + 1):
			for x in range(a.x, b.x + 1):
				var k := Vector2i(x, y)
				if not _ogrid.has(k):
					_ogrid[k] = []
				(_ogrid[k] as Array).append(o)
