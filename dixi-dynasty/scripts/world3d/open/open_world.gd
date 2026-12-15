class_name OpenWorld
extends Node3D
## Die große Landschaft: Gelände (Hügel, Berge, See), Straßen und Autobahn,
## Wald und Alleen, Gras um den Spieler herum.

const TEX := "res://assets/3d/textures/"

var terrain: TerrainData
var noise_tex: NoiseTexture2D
var trees: TreeScatter
var grass: GrassField


## Schritt 1: Höhen, Masken, Bäume berechnen (danach dürfen andere noch in die Maske malen).
func prepare(world: World) -> void:
	terrain = TerrainData.new()
	terrain.build(world.sites)
	Space.terrain = terrain
	noise_tex = NoiseTexture2D.new()
	noise_tex.seamless = true
	noise_tex.width = 256
	noise_tex.height = 256
	noise_tex.generate_mipmaps = true
	noise_tex.noise = FastNoiseLite.new()
	_roads()
	trees = TreeScatter.new()
	add_child(trees)
	trees.setup(self, world)
	grass = GrassField.new()
	add_child(grass)
	grass.setup(self)


## Schritt 2: Gelände und Wasser bauen (Maske ist jetzt fertig).
func finish(detail_mask: Texture2D = null, detail_rect: Rect2 = Rect2()) -> void:
	_terrain(detail_mask, detail_rect)
	_water()


func height_at(x: float, z: float) -> float:
	return terrain.height_at(x, z)


# --------------------------------------------------------------------------
# Gelände
# --------------------------------------------------------------------------

func _terrain(detail_mask: Texture2D, detail_rect: Rect2) -> void:
	var hm := ImageTexture.create_from_image(terrain.height_image())
	var mk := terrain.mask_image()
	mk.generate_mipmaps()
	var mask_tex := ImageTexture.create_from_image(mk)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/terrain.gdshader")
	mat.set_shader_parameter("height_map", hm)
	mat.set_shader_parameter("extent", WorldLayout.EXTENT)
	mat.set_shader_parameter("height_res", WorldLayout.HEIGHT_RES)
	mat.set_shader_parameter("mask", mask_tex)
	mat.set_shader_parameter("mask_extent", WorldLayout.MASK_EXTENT)
	mat.set_shader_parameter("noise", noise_tex)
	if detail_mask != null:
		mat.set_shader_parameter("detail_mask", detail_mask)
		mat.set_shader_parameter("detail_rect", Vector4(detail_rect.position.x, detail_rect.position.y, detail_rect.size.x, detail_rect.size.y))
	var sets := {
		"grass_a": "leafy_grass/leafy_grass_%s_2k.jpg",
		"grass_b": "sparse_grass/sparse_grass_%s_2k.jpg",
		"forest": "forest_leaves_04/forest_leaves_04_%s_1k.jpg",
		"soil": "farm_soil/farm_soil_%s_1k.jpg",
		"gravel": "gravel_road/gravel_road_%s_1k.jpg",
		"mud": "brown_mud_leaves_01/brown_mud_leaves_01_%s_2k.jpg",
	}
	for key: String in sets:
		var f: String = TEX + str(sets[key])
		mat.set_shader_parameter(key, load(f % "diff"))
		mat.set_shader_parameter(key + "_n", load(f % "nor_gl"))
	# Nah: 8 x 8 Felder à 128 m, alle 2 m ein Punkt
	var inner := 128.0
	var n_in := int(WorldLayout.MASK_EXTENT * 2.0 / inner)
	var plane := PlaneMesh.new()
	plane.size = Vector2(inner, inner)
	plane.subdivide_width = 63
	plane.subdivide_depth = 63
	for iz in n_in:
		for ix in n_in:
			var mi := MeshInstance3D.new()
			mi.mesh = plane
			mi.material_override = mat
			mi.position = Vector3(-WorldLayout.MASK_EXTENT + inner * (ix + 0.5), 0, -WorldLayout.MASK_EXTENT + inner * (iz + 0.5))
			mi.custom_aabb = AABB(Vector3(-inner / 2, -8, -inner / 2), Vector3(inner, 140, inner))
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			add_child(mi)
	# Fern: grober Ring bis an den Rand (alle 8 m), innen ausgespart
	var far_mat := mat.duplicate() as ShaderMaterial
	far_mat.set_shader_parameter("coarse", true)
	far_mat.set_shader_parameter("hole", WorldLayout.MASK_EXTENT - 4.0)
	var outer := 256.0
	var n_out := int(WorldLayout.EXTENT * 2.0 / outer)
	var coarse := PlaneMesh.new()
	coarse.size = Vector2(outer, outer)
	coarse.subdivide_width = 31
	coarse.subdivide_depth = 31
	for iz in n_out:
		for ix in n_out:
			var c := Vector3(-WorldLayout.EXTENT + outer * (ix + 0.5), 0, -WorldLayout.EXTENT + outer * (iz + 0.5))
			if maxf(absf(c.x), absf(c.z)) + outer * 0.5 <= WorldLayout.MASK_EXTENT - 4.0:
				continue
			var mi := MeshInstance3D.new()
			mi.mesh = coarse
			mi.material_override = far_mat
			mi.position = c
			mi.custom_aabb = AABB(Vector3(-outer / 2, -10, -outer / 2), Vector3(outer, 200, outer))
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mi)


func _water() -> void:
	# Eine Wasserfläche für den See und alle Senken (Weiher): wo das Gelände unter
	# dem Wasserspiegel liegt, steht Wasser – sonst verdeckt das Gelände sie.
	var plane := PlaneMesh.new()
	plane.size = Vector2(1800, 1800)
	plane.subdivide_width = 180
	plane.subdivide_depth = 180
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/water.gdshader")
	for key: String in ["noise_a", "noise_b"]:
		var nt := NoiseTexture2D.new()
		nt.seamless = true
		nt.as_normal_map = true
		nt.bump_strength = 6.0 if key == "noise_a" else 3.0
		nt.width = 512
		nt.height = 512
		var fn := FastNoiseLite.new()
		fn.seed = 9 if key == "noise_a" else 31
		fn.frequency = 0.02 if key == "noise_a" else 0.045
		nt.noise = fn
		m.set_shader_parameter(key, nt)
	plane.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = plane
	mi.position = Vector3(0, WorldLayout.WATER_Y, 0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	# Spiegelung von Ufer, Wald und Bergen im Badesee. Durchsichtiges Wasser
	# bekommt keine Bildschirm-Spiegelung (SSR), eine Reflexions-Sonde schon.
	# Sie wird einmal aufgenommen und kostet danach nichts mehr.
	var probe := ReflectionProbe.new()
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	var lake := WorldLayout.LAKE_CENTER
	var radii := WorldLayout.LAKE_RADII
	probe.size = Vector3(radii.x * 2.3, 10.0, radii.y * 2.3)
	probe.position = Vector3(lake.x, WorldLayout.WATER_Y + 1.0, lake.y)
	probe.origin_offset = Vector3(0, 2.5, 0)
	probe.max_distance = 1200.0
	probe.mesh_lod_threshold = 8.0
	probe.enable_shadows = false
	add_child(probe)


# --------------------------------------------------------------------------
# Straßen
# --------------------------------------------------------------------------

func _roads() -> void:
	var asphalt := TEX + "asphalt_02/asphalt_02_%s_1k.jpg"
	for rp: Dictionary in terrain.road_paths:
		var kind: String = rp["kind"]
		if kind == "track":
			continue
		var w: float = rp["w"]
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/road.gdshader")
		m.set_shader_parameter("asphalt", load(asphalt % "diff"))
		m.set_shader_parameter("asphalt_n", load(asphalt % "nor_gl"))
		m.set_shader_parameter("asphalt_r", load(asphalt % "rough"))
		m.set_shader_parameter("noise", noise_tex)
		m.set_shader_parameter("width", w)
		m.set_shader_parameter("lanes", 4 if kind == "highway" else 2)
		var path: PackedVector2Array = rp["path"]
		var mi := MeshInstance3D.new()
		mi.mesh = ribbon(path, w, 0.035, m)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		if kind == "highway":
			_guard_rails(path, w)


## Band entlang einer Linie, liegt auf dem Gelände. UV.x quer, UV.y Meter.
func ribbon(path: PackedVector2Array, w: float, lift: float, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dist := 0.0
	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	var prev_d := 0.0
	for i in path.size():
		var p := path[i]
		var a := path[maxi(i - 1, 0)]
		var b := path[mini(i + 1, path.size() - 1)]
		var dir := (b - a).normalized()
		var side := Vector2(-dir.y, dir.x)
		if i > 0:
			dist += p.distance_to(path[i - 1])
		var l2 := p + side * w * 0.5
		var r2 := p - side * w * 0.5
		var l := Vector3(l2.x, height_at(l2.x, l2.y) + lift, l2.y)
		var r := Vector3(r2.x, height_at(r2.x, r2.y) + lift, r2.y)
		if i > 0:
			var quad: Array = [[prev_l, Vector2(1, prev_d)], [prev_r, Vector2(0, prev_d)], [r, Vector2(0, dist)], [l, Vector2(1, dist)]]
			for ii: int in [0, 2, 1, 0, 3, 2]:
				st.set_normal(Vector3.UP)
				st.set_uv(quad[ii][1])
				st.add_vertex(quad[ii][0])
		prev_l = l
		prev_r = r
		prev_d = dist
	st.generate_tangents()
	var mesh := st.commit()
	mesh.surface_set_material(0, mat)
	return mesh


## Leitplanken an der Autobahn (außen und in der Mitte).
func _guard_rails(path: PackedVector2Array, w: float) -> void:
	var steel := MeshKit.mat(Color(0.62, 0.63, 0.62), 0.35, 0.85)
	var post := BoxMesh.new()
	post.size = Vector3(0.1, 0.75, 0.1)
	var rail := BoxMesh.new()
	rail.size = Vector3(0.05, 0.32, 1.0)
	var posts: Array[Transform3D] = []
	var rails: Array[Transform3D] = []
	for off: float in [w * 0.5 + 0.6, -w * 0.5 - 0.6, 0.3, -0.3]:
		var acc := 0.0
		for i in path.size() - 1:
			var a := path[i]
			var b := path[i + 1]
			var dir := (b - a).normalized()
			var side := Vector2(-dir.y, dir.x)
			var seg := a.distance_to(b)
			var ya := atan2(dir.x, dir.y)
			var ca := a + side * off
			var cb := b + side * off
			var mid := (ca + cb) * 0.5
			var h := height_at(mid.x, mid.y)
			var t := Transform3D(Basis(Vector3.UP, ya).scaled(Vector3(1, 1, seg)), Vector3(mid.x, h + 0.62, mid.y))
			rails.append(t)
			acc += seg
			if acc >= 4.0:
				acc = 0.0
				posts.append(Transform3D(Basis(Vector3.UP, ya), Vector3(ca.x, height_at(ca.x, ca.y) + 0.37, ca.y)))
	for pair: Array in [[post, posts], [rail, rails]]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = pair[0]
		var list: Array = pair[1]
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, list[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = steel
		add_child(mmi)
