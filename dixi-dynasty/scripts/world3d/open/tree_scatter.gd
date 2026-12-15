class_name TreeScatter
extends Node3D
## Verteilt Bäume: Waldstücke, Alleen an den Landstraßen, einzelne Bäume auf
## Wiesen und dichter Wald auf den Bergen am Rand.
## Nah: volle 3D-Bäume, mittel: vereinfachte Bäume, fern: Bild-Bäume (Impostor),
## die einmal beim Start aus den echten Bäumen fotografiert werden.

const NEAR_END := 75.0
const MID_END := 260.0
const CHUNK := 160.0

## Sorten: [Art, Startwert, Größe]
const VARIANTS: Array = [
	["linde", 11, 1.0], ["linde", 27, 1.15], ["eiche", 5, 1.05], ["birke", 8, 1.0],
	["fichte", 3, 1.0], ["fichte", 19, 1.2],
]

var ow: OpenWorld
var world: World
## Baumstandorte je Sorte: Array of Array[Transform3D]
var placed: Array = []
var trunks: Array = []  ## [Vector2 Position, Radius] für Kollision
var _impostor_mats: Array[Material] = []
var _viewports: Array[SubViewport] = []
var _rng := RandomNumberGenerator.new()


func setup(p_ow: OpenWorld, p_world: World) -> void:
	ow = p_ow
	world = p_world
	_rng.seed = 1234
	for v in VARIANTS:
		placed.append([])
	_place()
	_paint_forest_floor()
	_build()


func _site_near(p: Vector2, extra: float) -> bool:
	for a: Array in Places3D.AREAS:
		if p.distance_to(a[0]) < float(a[1]) + extra:
			return true
	for s: Dictionary in world.sites:
		var c: Array = s["center"]
		var r := float(s.get("radius", 4000.0)) / 100.0
		if p.distance_to(Vector2(float(c[0]), float(c[1])) / 100.0) < r + extra:
			return true
	return false


func _pick(forest_kind: float) -> int:
	var r := _rng.randf()
	if forest_kind > 0.6:  # Nadelwald
		return 4 + (_rng.randi() % 2) if r < 0.8 else (_rng.randi() % 2)
	if r < 0.36:
		return 4 + (_rng.randi() % 2)
	if r < 0.7:
		return _rng.randi() % 2
	if r < 0.85:
		return 2
	return 3


func _add(i: int, p: Vector2, size_mul: float) -> void:
	var y := ow.height_at(p.x, p.y)
	var b := Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * size_mul * float(VARIANTS[i][2]))
	# leicht schief, wie echte Bäume
	b = Basis(Vector3(1, 0, 0), _rng.randf_range(-0.04, 0.04)) * b
	(placed[i] as Array).append(Transform3D(b, Vector3(p.x, y - 0.15, p.y)))
	if absf(p.x) < 480.0 and absf(p.y) < 480.0:
		trunks.append([p, 0.35 * size_mul])


func _place() -> void:
	var t := ow.terrain
	var forest := FastNoiseLite.new()
	forest.seed = 99
	forest.frequency = 1.0 / 150.0
	forest.fractal_octaves = 3
	var kind := FastNoiseLite.new()
	kind.seed = 7
	kind.frequency = 1.0 / 300.0
	var spacing := 8.5
	var ext := WorldLayout.EXTENT - 20.0
	var y := -ext
	while y < ext:
		var x := -ext
		while x < ext:
			var p := Vector2(x + _rng.randf_range(-3.5, 3.5), y + _rng.randf_range(-3.5, 3.5))
			x += spacing
			var edge := pow(pow(absf(p.x), 4.0) + pow(absf(p.y), 4.0), 0.25)
			var f := t.flat_at(p.x, p.y)
			if f > 0.08 or WorldLayout.lake_amount(p.x, p.y) > 0.0 or ow.height_at(p.x, p.y) < WorldLayout.WATER_Y + 0.6 \
					or ow.height_at(p.x, p.y) < 0.3 and WorldLayout.lake_amount(p.x, p.y + 20.0) > 0.0:
				continue
			var fn := forest.get_noise_2d(p.x, p.y)
			var kn := kind.get_noise_2d(p.x, p.y) * 0.5 + 0.5
			if edge > 470.0:
				# Berge am Rand: fast überall Wald
				if fn > -0.35 + 0.25 * (1.0 - smoothstep(470.0, 700.0, edge)):
					_add(_pick(kn + 0.25), p, _rng.randf_range(0.85, 1.25))
			elif fn > 0.22 and not _site_near(p, 25.0):
				_add(_pick(kn), p, _rng.randf_range(0.8, 1.2))
			elif fn > 0.12 and _rng.randf() < 0.25 and not _site_near(p, 25.0):
				_add(_pick(kn), p, _rng.randf_range(0.7, 1.0))  # Waldrand, lichter
			elif _rng.randf() < 0.006 and not _site_near(p, 30.0):
				_add(_rng.randi() % 3, p, _rng.randf_range(1.0, 1.35))  # einzelne Bäume auf der Wiese
		y += spacing
	# Alleen an Landstraßen
	for rp: Dictionary in t.road_paths:
		if rp["id"] not in ["hauptstrasse", "festival", "stadion", "dorf_hafen"]:
			continue
		var path: PackedVector2Array = rp["path"]
		var w: float = rp["w"]
		var acc := 0.0
		for i in range(1, path.size()):
			acc += path[i].distance_to(path[i - 1])
			if acc < 14.0:
				continue
			acc = 0.0
			var dir := (path[i] - path[i - 1]).normalized()
			var side := Vector2(-dir.y, dir.x)
			for s: float in [-1.0, 1.0]:
				var p := path[i] + side * s * (w * 0.5 + 4.5)
				if _site_near(p, 12.0) or WorldLayout.lake_amount(p.x, p.y) > 0.0 or ow.height_at(p.x, p.y) < WorldLayout.WATER_Y + 0.6:
					continue
				_add(_rng.randi() % 2, p, _rng.randf_range(0.9, 1.1))


func _paint_forest_floor() -> void:
	for i in placed.size():
		for xf: Transform3D in placed[i]:
			var p := Vector2(xf.origin.x, xf.origin.z)
			if absf(p.x) < WorldLayout.MASK_EXTENT and absf(p.y) < WorldLayout.MASK_EXTENT:
				ow.terrain.paint_disc(p, 3.5, 3.0, 3, 0.9)


func _build() -> void:
	var t0 := Time.get_ticks_msec()
	for i in VARIANTS.size():
		var v: Array = VARIANTS[i]
		var list: Array = placed[i]
		if list.is_empty():
			continue
		var near := TreeGen.make(str(v[0]), int(v[1]), 1.0)
		var mid := TreeGen.make(str(v[0]), int(v[1]), 0.5)
		var imp := _impostor_mesh(i, near)
		# Nah + mittel: in Kacheln, damit nur Sichtbares gezeichnet wird
		var chunks: Dictionary = {}
		var far_list: Array = []
		for xf: Transform3D in list:
			var o := xf.origin
			if absf(o.x) < 520.0 and absf(o.z) < 520.0:
				var key := Vector2i(int(floor(o.x / CHUNK)), int(floor(o.z / CHUNK)))
				if not chunks.has(key):
					chunks[key] = []
				(chunks[key] as Array).append(xf)
			far_list.append(xf)
		for key: Vector2i in chunks:
			var arr: Array = chunks[key]
			_mm(near, arr, 0.0, NEAR_END, true)
			_mm(mid, arr, NEAR_END - 8.0, MID_END, true)
		_mm(imp, far_list, MID_END - 15.0, 0.0, false)
	if not _viewports.is_empty():
		_finish_impostors.call_deferred()
	print("Bäume: %d in %d ms" % [count(), Time.get_ticks_msec() - t0])


func count() -> int:
	var n := 0
	for l: Array in placed:
		n += l.size()
	return n


func _mm(mesh: Mesh, list: Array, begin: float, end: float, shadows: bool) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = list.size()
	for k in list.size():
		mm.set_instance_transform(k, list[k])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.visibility_range_begin = begin
	mmi.visibility_range_end = end
	mmi.visibility_range_begin_margin = 8.0
	mmi.visibility_range_end_margin = 8.0
	mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)


# --------------------------------------------------------------------------
# Impostor: Baum einmal "fotografieren", dann als drei gekreuzte Bilder zeigen
# --------------------------------------------------------------------------

func _impostor_mesh(_i: int, tree: ArrayMesh) -> ArrayMesh:
	var aabb := tree.get_aabb()
	var w := maxf(aabb.size.x, aabb.size.z) * 1.05
	var h := aabb.end.y * 1.03
	var mat: Material
	if RenderingServer.get_rendering_device() == null:
		# einfacher Renderer: kein Foto, nur dunkelgrüne Fläche
		var sm := StandardMaterial3D.new()
		sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		sm.alpha_scissor_threshold = 0.4
		sm.cull_mode = BaseMaterial3D.CULL_DISABLED
		sm.roughness = 0.85
		sm.albedo_color = Color(0.2, 0.3, 0.13)
		mat = sm
	else:
		var shm := ShaderMaterial.new()
		shm.shader = preload("res://shaders/impostor.gdshader")
		mat = shm
	_impostor_mats.append(mat)
	if DisplayServer.get_name() != "headless" and mat is ShaderMaterial:
		var vp := SubViewport.new()
		vp.size = Vector2i(256, int(256.0 * h / w))
		vp.transparent_bg = true
		vp.own_world_3d = true
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		add_child(vp)
		var mi := MeshInstance3D.new()
		mi.mesh = tree
		vp.add_child(mi)
		var env := Environment.new()
		env.background_mode = Environment.BG_CLEAR_COLOR
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(1, 1, 1)
		# wenig Umgebungslicht + Sonne von oben vorn: die Krone bekommt Tiefe
		# (oben hell, innen und unten dunkler) statt flacher Scherenschnitt
		env.ambient_light_energy = 0.62
		env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
		var we := WorldEnvironment.new()
		we.environment = env
		vp.add_child(we)
		var sun := DirectionalLight3D.new()
		sun.rotation = Vector3(deg_to_rad(-48.0), deg_to_rad(18.0), 0.0)
		sun.light_energy = 0.62
		sun.shadow_enabled = true
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		sun.directional_shadow_max_distance = 140.0
		vp.add_child(sun)
		var cam := Camera3D.new()
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = h
		cam.keep_aspect = Camera3D.KEEP_HEIGHT
		cam.position = Vector3(aabb.get_center().x, h * 0.5, 60.0)
		vp.add_child(cam)
		cam.current = true
		_viewports.append(vp)
		(mat as ShaderMaterial).set_shader_parameter("albedo_tex", vp.get_texture())
	# drei gekreuzte Flächen
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 3:
		var a := PI * float(k) / 3.0
		var d := Vector3(cos(a), 0, sin(a)) * w * 0.5
		var n := Vector3(-d.z, 0, d.x).normalized()
		var c: Array = [[-d, Vector2(0, 1)], [d, Vector2(1, 1)], [d + Vector3(0, h, 0), Vector2(1, 0)], [-d + Vector3(0, h, 0), Vector2(0, 0)]]
		for ii: int in [0, 1, 2, 0, 2, 3]:
			var p: Vector3 = c[ii][0]
			st.set_normal((n * 0.3 + Vector3.UP * 0.7 + p.normalized() * 0.2).normalized())
			st.set_uv(c[ii][1])
			st.add_vertex(p)
	var mesh := st.commit()
	mesh.surface_set_material(0, mat)
	return mesh


## Nach dem ersten Bild: Foto mit Mip-Maps übernehmen (flimmert nicht), Viewports weg.
func _finish_impostors() -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	for k in _viewports.size():
		var img := _viewports[k].get_texture().get_image()
		if img == null or img.is_empty():
			continue
		img.convert(Image.FORMAT_RGBA8)
		_fix_alpha_edges(img)
		img.generate_mipmaps()
		(_impostor_mats[k] as ShaderMaterial).set_shader_parameter("albedo_tex", ImageTexture.create_from_image(img))
	for vp in _viewports:
		vp.queue_free()
	_viewports.clear()


## Durchsichtige Pixel bekommen die Farbe der Nachbarn (sonst dunkle Ränder in der Ferne).
func _fix_alpha_edges(img: Image) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var avg := Color(0, 0, 0)
	var n := 0
	for y in range(0, h, 4):
		for x in range(0, w, 4):
			var c := img.get_pixel(x, y)
			if c.a > 0.5:
				avg += c
				n += 1
	if n == 0:
		return
	avg /= n
	for y in h:
		for x in w:
			var c := img.get_pixel(x, y)
			if c.a < 0.3:
				img.set_pixel(x, y, Color(avg.r, avg.g, avg.b, c.a))
