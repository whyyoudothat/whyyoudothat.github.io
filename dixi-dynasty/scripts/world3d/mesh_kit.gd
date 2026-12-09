class_name MeshKit
extends RefCounted
## Kleine Helfer, um einfache Körper aus Quadern zu einem Mesh zusammenzubauen.


## Quader an `center` mit Größe `size` an das SurfaceTool anhängen (UVs in Metern).
static func box(st: SurfaceTool, center: Vector3, size: Vector3) -> void:
	var h := size / 2.0
	# Seiten: Normale, Achse u, Achse v
	var faces: Array = [
		[Vector3.RIGHT, Vector3.BACK, Vector3.UP],
		[Vector3.LEFT, Vector3.FORWARD, Vector3.UP],
		[Vector3.UP, Vector3.RIGHT, Vector3.BACK],
		[Vector3.DOWN, Vector3.RIGHT, Vector3.FORWARD],
		[Vector3.BACK, Vector3.LEFT, Vector3.UP],
		[Vector3.FORWARD, Vector3.RIGHT, Vector3.UP],
	]
	for f: Array in faces:
		var n: Vector3 = f[0]
		var u: Vector3 = f[1]
		var v: Vector3 = f[2]
		var c := center + n * (h * n.abs()).length()
		var su := (h * u.abs()).length()
		var sv := (h * v.abs()).length()
		var corners: Array[Vector3] = [c - u * su - v * sv, c + u * su - v * sv, c + u * su + v * sv, c - u * su + v * sv]
		var uvs: Array[Vector2] = [Vector2(0, sv * 2.0), Vector2(su * 2.0, sv * 2.0), Vector2(su * 2.0, 0), Vector2(0, 0)]
		# Godot: Vorderseite = im Uhrzeigersinn, von außen gesehen
		var order: Array[int] = [0, 2, 1, 0, 3, 2]
		if u.cross(v).dot(n) < 0.0:
			order = [0, 1, 2, 0, 2, 3]
		for i: int in order:
			st.set_normal(n)
			st.set_uv(uvs[i])
			st.add_vertex(corners[i])


## Fertiges Mesh aus mehreren Quadern: boxes = [[center, size], ...]
static func boxes(list: Array, material: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b: Array in list:
		box(st, b[0], b[1])
	st.generate_tangents()
	st.set_material(material)
	return st.commit()


static func mat(color: Color, roughness: float = 0.6, metallic: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	return m


static func node(mesh: Mesh, at: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = at
	return mi


## Weiche, runde Textur (für Schatten, Dunst, Partikel).
static func soft_dot(size: int = 64, inner: Color = Color(0, 0, 0, 1), outer: Color = Color(0, 0, 0, 0)) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, inner)
	g.set_color(1, outer)
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = size
	t.height = size
	return t


## Flacher Schatten-Fleck auf dem Boden.
static func blob_shadow(radius: float, strength: float = 0.45) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = Vector2(radius * 2.0, radius * 2.0)
	q.orientation = PlaneMesh.FACE_Y
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = soft_dot(64, Color(0, 0, 0, strength), Color(0, 0, 0, 0))
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	q.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.position.y = 0.012
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
