class_name Gross
extends RefCounted
## Eklig, aber witzig: prozedurale Kackwürste, Haufen, Klopapier-Fetzen und
## Schmier-Flecken. Alles aus Code (keine fremden Dateien), deshalb frei nutzbar.

static var _poop_mat: StandardMaterial3D
static var _paper_mat: StandardMaterial3D
static var _smear_tex: ImageTexture
static var _pee_tex: ImageTexture
static var _hand_tex: ImageTexture
static var _shoe_tex: ImageTexture


## Nasses, dunkelbraunes Material mit leichtem Glanz.
static func poop_material() -> StandardMaterial3D:
	if _poop_mat == null:
		_poop_mat = StandardMaterial3D.new()
		_poop_mat.albedo_color = Color(0.25, 0.14, 0.06)
		_poop_mat.roughness = 0.32
		_poop_mat.metallic_specular = 0.6
		_poop_mat.vertex_color_use_as_albedo = true
		_poop_mat.rim_enabled = true
		_poop_mat.rim = 0.25
		_poop_mat.rim_tint = 0.3
	return _poop_mat


static func paper_material() -> StandardMaterial3D:
	if _paper_mat == null:
		_paper_mat = StandardMaterial3D.new()
		_paper_mat.albedo_color = Color(0.93, 0.92, 0.88)
		_paper_mat.roughness = 0.95
		_paper_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_paper_mat.backlight_enabled = true
		_paper_mat.backlight = Color(0.3, 0.3, 0.28)
	return _paper_mat


## Eine Wurst: gebogener Schlauch mit Knubbeln und dünneren Enden.
static func log_mesh(length: float, radius: float, seed_value: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 14
	var radial := 10
	var bend := rng.randf_range(-0.6, 0.6)
	var bend2 := rng.randf_range(-0.3, 0.3)
	var rings: Array = []
	for i in segs + 1:
		var t := float(i) / segs
		var x := (t - 0.5) * length
		var center := Vector3(x, sin(t * PI) * length * 0.08, sin(t * PI) * bend * length * 0.25 + sin(t * TAU) * bend2 * length * 0.1)
		var taper := pow(sin(t * PI), 0.45)
		var lump := 1.0 + 0.16 * sin(t * 23.0 + float(seed_value)) + rng.randf_range(-0.05, 0.05)
		var r := radius * maxf(taper, 0.12) * lump
		var ring: Array = []
		for j in radial:
			var a := TAU * float(j) / radial
			var n := Vector3(0, cos(a), sin(a))
			var crease := 1.0 - 0.07 * absf(sin(a * 3.0 + t * 9.0))
			ring.append([center + n * r * crease, n, Vector2(t * 3.0, float(j) / radial)])
		rings.append(ring)
	var dark := Color(0.2, 0.11, 0.05)
	var light := Color(0.36, 0.22, 0.09)
	for i in segs:
		for j in radial:
			var j2 := (j + 1) % radial
			var quad: Array = [rings[i][j], rings[i + 1][j], rings[i + 1][j2], rings[i][j2]]
			for idx: int in [0, 1, 2, 0, 2, 3]:
				var v: Array = quad[idx]
				var p: Vector3 = v[0]
				st.set_color(dark.lerp(light, clampf(0.5 + p.y * 8.0 + sin(p.x * 60.0) * 0.15, 0.0, 1.0)))
				st.set_normal(v[1])
				st.set_uv(v[2])
				st.add_vertex(p)
	st.generate_tangents()
	var mesh := st.commit()
	# Wicklung sicherstellen: von außen sichtbar
	var m := poop_material()
	mesh.surface_set_material(0, m)
	return mesh


## Haufen aus mehreren Würsten, die übereinander liegen.
static func pile(parent: Node3D, at: Vector3, size: float, seed_value: int) -> Node3D:
	var root := Node3D.new()
	root.position = at
	parent.add_child(root)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var count := 2 + int(size * 4.0)
	for i in count:
		var mi := MeshInstance3D.new()
		mi.mesh = log_mesh(rng.randf_range(0.09, 0.17) * (0.6 + size), rng.randf_range(0.016, 0.026) * (0.7 + size * 0.6), seed_value * 13 + i)
		mi.position = Vector3(rng.randf_range(-0.04, 0.04) * size, float(i) * 0.016 * (0.6 + size), rng.randf_range(-0.04, 0.04) * size)
		mi.rotation = Vector3(rng.randf_range(-0.2, 0.2), rng.randf() * TAU, rng.randf_range(-0.2, 0.2))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	return root


## Klopapier-Fetzen (leicht gewellter Streifen).
static func paper_strip(parent: Node3D, at: Vector3, length: float, seed_value: int) -> MeshInstance3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 8
	var w := 0.1
	for i in segs:
		var t0 := float(i) / segs
		var t1 := float(i + 1) / segs
		var y0 := absf(sin(t0 * 7.0 + float(seed_value))) * 0.012
		var y1 := absf(sin(t1 * 7.0 + float(seed_value))) * 0.012
		var a := Vector3(t0 * length, y0, -w / 2.0)
		var b := Vector3(t1 * length, y1, -w / 2.0)
		var c := Vector3(t1 * length, y1, w / 2.0)
		var d := Vector3(t0 * length, y0, w / 2.0)
		for v: Vector3 in [a, b, c, a, c, d]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.mesh.surface_set_material(0, paper_material())
	mi.position = at
	mi.rotation.y = rng.randf() * TAU
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## Brauner Schmier-Fleck als Textur (zufällige Kleckse und Wischer).
static func smear_texture() -> ImageTexture:
	if _smear_tex != null:
		return _smear_tex
	var size := 128
	var img := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for k in 22:
		var c := Vector2(rng.randf_range(20, 108), rng.randf_range(20, 108))
		var r := rng.randf_range(4, 16)
		var dir := Vector2(rng.randf_range(-1, 1), rng.randf_range(0.3, 1.5)).normalized()
		for s in 10:
			var p := c + dir * float(s) * r * 0.35
			var rr := r * (1.0 - float(s) / 12.0)
			for y in range(int(p.y - rr), int(p.y + rr) + 1):
				for x in range(int(p.x - rr), int(p.x + rr) + 1):
					if x < 0 or y < 0 or x >= size or y >= size:
						continue
					var dd := Vector2(x, y).distance_to(p) / rr
					if dd > 1.0:
						continue
					var a := (1.0 - dd * dd) * 0.85
					var old := img.get_pixel(x, y)
					var col := Color(0.24, 0.14, 0.05).lerp(Color(0.38, 0.25, 0.1), rng.randf() * 0.3)
					img.set_pixel(x, y, Color(col.r, col.g, col.b, maxf(old.a, a)))
	_smear_tex = ImageTexture.create_from_image(img)
	return _smear_tex


## Brauner Handabdruck (Handfläche plus fünf Finger), leicht verwischt.
static func hand_texture() -> ImageTexture:
	if _hand_tex != null:
		return _hand_tex
	var size := 96
	var img := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	# Handfläche
	_blob(img, Vector2(48, 62), Vector2(19, 17), rng)
	# Finger: Startpunkt an der Handfläche, Richtung, Länge, Dicke
	var fingers: Array = [[Vector2(30, 58), Vector2(-0.9, -0.45), 16.0, 5.5],
			[Vector2(38, 48), Vector2(-0.25, -1.0), 26.0, 5.0],
			[Vector2(47, 46), Vector2(0.0, -1.0), 29.0, 5.2],
			[Vector2(56, 47), Vector2(0.2, -1.0), 27.0, 5.0],
			[Vector2(64, 52), Vector2(0.45, -0.9), 20.0, 4.4]]
	for f: Array in fingers:
		var start: Vector2 = f[0]
		var dir: Vector2 = (f[1] as Vector2).normalized()
		var length: float = f[2]
		for s in 9:
			_blob(img, start + dir * length * float(s) / 8.0, Vector2.ONE * float(f[3]), rng)
	# Verwischer nach unten (Hand ist abgerutscht)
	for s in 12:
		_blob(img, Vector2(44 + s * 0.6, 70 + s * 2.0), Vector2(10, 4) * (1.0 - float(s) / 14.0), rng)
	_hand_tex = ImageTexture.create_from_image(img)
	return _hand_tex


## Brauner Schuhabdruck: Sohle mit Absatz und Profilrillen.
static func shoe_texture() -> ImageTexture:
	if _shoe_tex != null:
		return _shoe_tex
	var w := 48
	var h := 112
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for y in h:
		for x in w:
			var p := Vector2(x, y)
			var front := (p - Vector2(24, 34)) / Vector2(20, 32)
			var heel := (p - Vector2(24, 90)) / Vector2(15, 18)
			var inside := front.length() < 1.0 or heel.length() < 1.0
			if not inside:
				continue
			var groove := 0.55 + 0.45 * absf(sin(float(y) * 0.9))
			var a := groove * rng.randf_range(0.55, 0.95)
			var col := Color(0.24, 0.15, 0.06).lerp(Color(0.34, 0.22, 0.09), rng.randf() * 0.4)
			img.set_pixel(x, y, Color(col.r, col.g, col.b, a * 0.8))
	_shoe_tex = ImageTexture.create_from_image(img)
	return _shoe_tex


static func _blob(img: Image, c: Vector2, r: Vector2, rng: RandomNumberGenerator) -> void:
	var size := img.get_size()
	for y in range(int(c.y - r.y) - 1, int(c.y + r.y) + 2):
		for x in range(int(c.x - r.x) - 1, int(c.x + r.x) + 2):
			if x < 0 or y < 0 or x >= size.x or y >= size.y:
				continue
			var d := ((Vector2(x, y) - c) / r).length()
			if d > 1.0:
				continue
			var a := (1.0 - d * d * d) * rng.randf_range(0.6, 0.9)
			var old := img.get_pixel(x, y)
			var col := Color(0.22, 0.13, 0.05).lerp(Color(0.36, 0.23, 0.09), rng.randf() * 0.35)
			img.set_pixel(x, y, Color(col.r, col.g, col.b, maxf(old.a, a)))


## Gelbliche Pfütze (Urin) als weiche Textur.
static func pee_texture() -> ImageTexture:
	if _pee_tex == null:
		var g := Gradient.new()
		g.set_color(0, Color(0.75, 0.62, 0.12, 0.75))
		g.set_color(1, Color(0.75, 0.62, 0.12, 0.0))
		var gt := GradientTexture2D.new()
		gt.gradient = g
		gt.fill = GradientTexture2D.FILL_RADIAL
		gt.fill_from = Vector2(0.5, 0.5)
		gt.fill_to = Vector2(0.5, 0.0)
		gt.width = 64
		gt.height = 64
		var img := gt.get_image()
		_pee_tex = ImageTexture.create_from_image(img)
	return _pee_tex


## Flacher Fleck (Schmiere oder Pfütze) als Quad.
static func decal_quad(parent: Node3D, at: Vector3, size: Vector2, tex: Texture2D, normal: Vector3, wet: bool) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = size
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.08 if wet else 0.6
	m.metallic_specular = 0.8 if wet else 0.4
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	q.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.position = at
	if normal.is_equal_approx(Vector3.UP):
		mi.rotation.x = -PI / 2.0
	elif normal.is_equal_approx(Vector3.BACK):
		pass
	else:
		mi.basis = Basis.looking_at(-normal, Vector3.UP if absf(normal.y) < 0.9 else Vector3.FORWARD)
	return mi
