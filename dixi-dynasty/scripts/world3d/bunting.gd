class_name Bunting
extends RefCounted
## Wimpelkette aus Stoff: ein Band hängt durch (Kettenlinie), daran dreieckige
## Wimpel (24 x 32 cm, alle 30 cm), die im Wind flattern (shaders/bunting.gdshader).
## Dazu runde Holzmasten an den Enden, wenn gewünscht.

const SHADER := preload("res://shaders/bunting.gdshader")
const W := 0.24
const H := 0.32
const GAP := 0.3
const ROWS := 5

## Farbsätze: bunt (Dorffest), weiß-blau (Bierzelt), Rot-Gold (Weinfest)
const PALETTES := {
	"bunt": [Color(0.72, 0.1, 0.08), Color(0.93, 0.74, 0.12), Color(0.1, 0.3, 0.62), Color(0.14, 0.5, 0.22), Color(0.92, 0.91, 0.86), Color(0.9, 0.42, 0.1)],
	"bayern": [Color(0.93, 0.93, 0.9), Color(0.12, 0.42, 0.75)],
	"wein": [Color(0.5, 0.06, 0.1), Color(0.88, 0.75, 0.32), Color(0.92, 0.9, 0.84)],
}

static var _mat: ShaderMaterial
static var _wood: StandardMaterial3D


static func material() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = SHADER
		var nt := NoiseTexture2D.new()
		nt.seamless = true
		nt.width = 128
		nt.height = 128
		var fn := FastNoiseLite.new()
		fn.frequency = 0.05
		nt.noise = fn
		_mat.set_shader_parameter("noise", nt)
	return _mat


## Baut eine Kette von a nach b (Welt- oder Eltern-Koordinaten) mit Durchhang sag (m).
static func build(parent: Node3D, a: Vector3, b: Vector3, sag: float, palette: String = "bunt", poles: bool = false, seed_value: int = 1) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + int(a.x * 13.0 + b.z * 7.0)
	var cols: Array = PALETTES.get(palette, PALETTES["bunt"])
	var root := Node3D.new()
	parent.add_child(root)
	var span := b - a
	var flat := Vector3(span.x, 0.0, span.z)
	var side := flat.normalized().cross(Vector3.UP).normalized()
	if side.length() < 0.5:
		side = Vector3.FORWARD
	var length := span.length()
	var curve := func(t: float) -> Vector3:
		return a.lerp(b, t) + Vector3(0, -sag * 4.0 * t * (1.0 - t), 0)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Band (2 cm hoch, flattert nicht: UV.y = 0)
	var seg := maxi(8, int(length / 0.2))
	var tape := Color(0.9, 0.88, 0.82).srgb_to_linear()
	for i in seg:
		var t0 := float(i) / seg
		var t1 := float(i + 1) / seg
		var p0: Vector3 = curve.call(t0)
		var p1: Vector3 = curve.call(t1)
		var up := Vector3(0, 0.022, 0)
		_quad(st, p0 + up, p1 + up, p1, p0, side, tape, Vector2(0, 0), Vector2(0.0, t0 * length))
	# Wimpel
	var n := int((length - 0.1) / GAP)
	var start := (length - float(n) * GAP) * 0.5 + (GAP - W) * 0.5
	for i in n:
		var c: Color = cols[i % cols.size()]
		c = c.lerp(c.darkened(0.25), rng.randf() * 0.3).srgb_to_linear()
		var s := rng.randf()
		var along0 := start + float(i) * GAP
		var rows: Array = []
		for r in ROWS + 1:
			var v := float(r) / ROWS
			var row: Array = []
			for u: float in [0.0, 1.0]:
				# Breite schrumpft zur Spitze hin
				var uu := 0.5 * v + u * (1.0 - v)
				var along := along0 + uu * W
				var top: Vector3 = curve.call(clampf(along / length, 0.0, 1.0))
				row.append([top + Vector3(0, -v * H, 0), Vector2(uu, v)])
			rows.append(row)
		for r in ROWS:
			var r0: Array = rows[r]
			var r1: Array = rows[r + 1]
			var ext := Vector2(s, along0)
			_vert(st, r0[0], side, c, ext)
			_vert(st, r0[1], side, c, ext)
			_vert(st, r1[1], side, c, ext)
			_vert(st, r0[0], side, c, ext)
			_vert(st, r1[1], side, c, ext)
			_vert(st, r1[0], side, c, ext)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = material()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	root.add_child(mi)
	if poles:
		for p: Vector3 in [a, b]:
			_pole(root, p)
	return root


static func _vert(st: SurfaceTool, v: Array, side: Vector3, c: Color, ext: Vector2) -> void:
	st.set_color(c)
	st.set_normal(side)
	st.set_uv(v[1])
	st.set_uv2(ext)
	st.add_vertex(v[0])


static func _quad(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, side: Vector3, c: Color, uv: Vector2, ext: Vector2) -> void:
	for q: Vector3 in [p0, p1, p2, p0, p2, p3]:
		st.set_color(c)
		st.set_normal(side)
		st.set_uv(uv)
		st.set_uv2(ext)
		st.add_vertex(q)


## Runder, leicht verwitterter Holzmast bis zur Aufhängung (Fuß auf y = 0).
static func _pole(root: Node3D, top: Vector3) -> void:
	if _wood == null:
		_wood = StandardMaterial3D.new()
		_wood.albedo_color = Color(0.4, 0.3, 0.21)
		_wood.roughness = 0.85
	var cm := CylinderMesh.new()
	cm.top_radius = 0.045
	cm.bottom_radius = 0.055
	cm.height = top.y + 0.12
	cm.radial_segments = 12
	cm.material = _wood
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.position = Vector3(top.x, cm.height * 0.5, top.z)
	root.add_child(mi)
