class_name TreeGen
extends RefCounted
## Erzeugt Bäume (Linde/Eiche, Birke, Fichte) als echte 3D-Meshes:
## Stamm und Äste als Röhren, Laub als Blatt-Büschel-Karten.
## Der Ablauf (Äste wachsen abschnittweise, krümmen sich zufällig, streben
## zum Licht; Kinder-Äste rund um den Elternast) ist angelehnt an
## "ez-tree" von Daniel Greenheck (MIT-Lizenz). Blatt-Bilder malen wir selbst.

## Voreinstellungen (Meter). levels = Ast-Ebenen; Index = Ebene.
const PRESETS := {
	"linde": {
		"type": "deciduous", "levels": 3,
		"length": [5.2, 4.6, 2.6, 1.15], "radius": [0.34, 0.6, 0.62, 0.72],
		"children": [8, 5, 3], "angle": [0.0, 50.0, 42.0, 34.0],
		"sections": [10, 7, 5, 3], "segments": [9, 6, 4, 3],
		"start": [0.0, 0.38, 0.18, 0.1], "taper": [0.62, 0.6, 0.7, 0.75],
		"gnarl": [0.03, 0.13, 0.11, 0.1], "force": 0.012,
		"leaf_count": 7, "leaf_size": 0.95, "leaf_angle": 38.0, "leaf_start": 0.1,
		"leaf_tex": "broad", "tint": Color(0.92, 1.0, 0.86),
	},
	"eiche": {
		"type": "deciduous", "levels": 3,
		"length": [4.4, 5.4, 3.0, 1.2], "radius": [0.42, 0.66, 0.62, 0.7],
		"children": [7, 5, 3], "angle": [0.0, 58.0, 46.0, 36.0],
		"sections": [10, 8, 5, 3], "segments": [9, 6, 4, 3],
		"start": [0.0, 0.42, 0.15, 0.1], "taper": [0.55, 0.6, 0.7, 0.75],
		"gnarl": [0.05, 0.2, 0.16, 0.12], "force": 0.006,
		"leaf_count": 7, "leaf_size": 1.0, "leaf_angle": 40.0, "leaf_start": 0.1,
		"leaf_tex": "broad", "tint": Color(0.84, 0.95, 0.78),
	},
	"birke": {
		"type": "deciduous", "levels": 3,
		"length": [7.5, 3.2, 1.9, 0.9], "radius": [0.17, 0.5, 0.6, 0.7],
		"children": [9, 4, 3], "angle": [0.0, 38.0, 40.0, 38.0],
		"sections": [12, 6, 4, 3], "segments": [7, 5, 3, 3],
		"start": [0.0, 0.35, 0.2, 0.1], "taper": [0.7, 0.6, 0.7, 0.75],
		"gnarl": [0.02, 0.1, 0.14, 0.12], "force": -0.004,
		"leaf_count": 6, "leaf_size": 0.7, "leaf_angle": 50.0, "leaf_start": 0.15,
		"leaf_tex": "small", "tint": Color(1.0, 1.04, 0.86), "bark": "birch",
	},
	"fichte": {
		"type": "evergreen", "levels": 1,
		"length": [17.0, 4.6, 1.4], "radius": [0.32, 0.36, 0.5],
		"children": [70, 0], "angle": [0.0, 112.0, 30.0],
		"sections": [14, 7, 3], "segments": [8, 4, 3],
		"start": [0.0, 0.12, 0.2], "taper": [0.95, 0.9, 0.8],
		"gnarl": [0.012, 0.06, 0.05], "force": 0.008,
		"leaf_count": 12, "leaf_size": 1.05, "leaf_angle": 28.0, "leaf_start": 0.05,
		"leaf_tex": "needle", "tint": Color(0.9, 0.96, 0.92),
	},
}

static var _leaf_textures: Dictionary = {}
static var _materials: Dictionary = {}


## Baum-Mesh: Oberfläche 0 = Rinde, 1 = Laub.
## detail: 1 = voll, kleiner = weniger Ringe/Blätter (für die Ferne).
static func make(kind: String, seed_value: int, detail: float = 1.0, scale: float = 1.0) -> ArrayMesh:
	var opt: Dictionary = PRESETS[kind]
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var skel := {"branches": [], "leaves": []}
	var queue: Array = [[Vector3.ZERO, Basis.IDENTITY, float(opt["length"][0]), float(opt["radius"][0]), 0]]
	while not queue.is_empty():
		var b: Array = queue.pop_front()
		_grow(opt, rng, skel, queue, b[0], b[1], b[2], b[3], b[4])
	var mesh := ArrayMesh.new()
	_mesh_bark(mesh, opt, skel, detail, scale)
	_mesh_leaves(mesh, opt, skel, detail, scale, rng)
	mesh.surface_set_material(0, bark_material(str(opt.get("bark", "brown"))))
	if mesh.get_surface_count() > 1:
		mesh.surface_set_material(1, leaf_material(str(opt["leaf_tex"]), opt["tint"]))
	return mesh


static func _grow(opt: Dictionary, rng: RandomNumberGenerator, skel: Dictionary, queue: Array,
		origin: Vector3, basis: Basis, length: float, radius: float, level: int) -> void:
	var levels: int = opt["levels"]
	var evergreen: bool = opt["type"] == "evergreen"
	var n_sec: int = opt["sections"][level]
	var sec_len := length / n_sec
	var sections: Array = []
	var o := origin
	var bs := basis
	for i in n_sec + 1:
		var t := float(i) / n_sec
		var r := radius * (1.0 - float(opt["taper"][level]) * t)
		if i == n_sec and level == levels:
			r = 0.002
		if evergreen and level == 0:
			r = radius * (1.0 - t) + 0.01
		sections.append([o, bs, r])
		o += bs.y * sec_len
		var g := float(opt["gnarl"][level]) * maxf(1.0, 1.0 / sqrt(maxf(r * 8.0, 0.01)))
		bs = bs.rotated(bs.x, rng.randf_range(-g, g)).rotated(bs.z, rng.randf_range(-g, g))
		# zum Licht (oder bei Birken leicht hängend)
		var up := bs.y
		var axis := up.cross(Vector3.UP)
		var s := axis.length()
		var f := float(opt["force"])
		if s > 0.0001:
			var full := atan2(s, up.dot(Vector3.UP))
			var step := clampf(f / maxf(r * 6.0, 0.02), -full, full)
			bs = bs.rotated(axis / s, step).orthonormalized()
	skel["branches"].append({"sections": sections, "level": level})
	if not evergreen and level < levels:
		var last: Array = sections[sections.size() - 1]
		queue.append([last[0], last[1], float(opt["length"][level + 1]), last[2], level + 1])
	if level == levels or (evergreen and level == levels):
		_leaves(opt, rng, skel, sections)
	if level < levels:
		_children(opt, rng, queue, sections, level + 1)
	if evergreen and level == 0:
		# Spitze der Fichte: kleine Nadel-Büschel ganz oben
		_leaves(opt, rng, skel, sections.slice(maxi(0, sections.size() - 4)))


static func _children(opt: Dictionary, rng: RandomNumberGenerator, queue: Array, sections: Array, level: int) -> void:
	var count: int = opt["children"][level - 1]
	if count <= 0:
		return
	var start: float = opt["start"][level]
	var step := (1.0 - start) / count
	var offset := rng.randf()
	var golden := 2.399963
	for i in count:
		var t := clampf(start + (i + rng.randf()) * step, 0.0, 0.999)
		var fi := t * (sections.size() - 1)
		var si := int(fi)
		var a: Array = sections[si]
		var b: Array = sections[mini(si + 1, sections.size() - 1)]
		var al := fi - si
		var pos: Vector3 = (a[0] as Vector3).lerp(b[0], al)
		var pb: Basis = (a[1] as Basis).slerp(b[1], al)
		var pr: float = lerpf(a[2], b[2], al)
		var radial := TAU * offset + golden * i + rng.randf_range(-0.3, 0.3)
		var ang := deg_to_rad(float(opt["angle"][level])) * rng.randf_range(0.85, 1.12)
		var cb := pb * Basis(Vector3.UP, radial) * Basis(Vector3.RIGHT, ang)
		var length: float = opt["length"][level]
		if opt["type"] == "evergreen":
			length *= pow(1.0 - t, 0.9) * rng.randf_range(0.85, 1.1) + 0.15
		queue.append([pos, cb.orthonormalized(), length, float(opt["radius"][level]) * pr, level])


static func _leaves(opt: Dictionary, rng: RandomNumberGenerator, skel: Dictionary, sections: Array) -> void:
	var count: int = opt["leaf_count"]
	var start: float = opt["leaf_start"]
	var step := (1.0 - start) / count
	var offset := rng.randf()
	for i in count:
		var t := clampf(start + (i + rng.randf()) * step, 0.0, 0.999)
		var fi := t * (sections.size() - 1)
		var si := int(fi)
		var a: Array = sections[si]
		var b: Array = sections[mini(si + 1, sections.size() - 1)]
		var al := fi - si
		var pos: Vector3 = (a[0] as Vector3).lerp(b[0], al)
		var pb: Basis = (a[1] as Basis).slerp(b[1], al)
		var radial := TAU * (offset + float(i) / count) + rng.randf_range(-0.4, 0.4)
		var lb := pb * Basis(Vector3.UP, radial) * Basis(Vector3.RIGHT, deg_to_rad(float(opt["leaf_angle"])))
		var size := float(opt["leaf_size"]) * rng.randf_range(0.75, 1.25)
		skel["leaves"].append([pos, lb.orthonormalized(), size, rng.randf()])


static func _mesh_bark(mesh: ArrayMesh, opt: Dictionary, skel: Dictionary, detail: float, scale: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var height := float(opt["length"][0]) * scale
	for br: Dictionary in skel["branches"]:
		var level: int = br["level"]
		if detail < 0.5 and level >= 3:
			continue
		if detail < 0.3 and level >= 2:
			continue
		var segs := maxi(3, int(round(float(opt["segments"][level]) * clampf(detail, 0.4, 1.0))))
		var sections: Array = br["sections"]
		var stride := 1 if detail >= 0.8 else 2
		var idx: Array[int] = []
		for i in range(0, sections.size(), stride):
			idx.append(i)
		if idx[idx.size() - 1] != sections.size() - 1:
			idx.append(sections.size() - 1)
		var dist := 0.0
		var prev_o := Vector3.ZERO
		var rings: Array = []
		for k in idx.size():
			var sec: Array = sections[idx[k]]
			var o: Vector3 = sec[0] * scale
			var bs: Basis = sec[1]
			var r: float = sec[2] * scale
			if k > 0:
				dist += o.distance_to(prev_o)
			prev_o = o
			var ring: Array = []
			for j in segs + 1:
				var a := TAU * float(j) / segs
				var n: Vector3 = (bs.x * cos(a) + bs.z * sin(a)).normalized()
				# Wurzelanlauf unten am Stamm
				var flare := 1.0
				if level == 0 and o.y < 0.8 * scale:
					flare = 1.0 + 0.45 * pow(1.0 - o.y / (0.8 * scale), 2.0) * (0.8 + 0.2 * sin(a * 5.0))
				var wind := clampf(o.y / maxf(height, 0.1), 0.0, 1.0) * (0.15 + 0.25 * level)
				ring.append([o + n * r * flare, n, Vector2(float(j) / segs * maxf(1.0, round(r * 12.0)), dist * 0.6), wind])
			rings.append(ring)
		for k in rings.size() - 1:
			for j in segs:
				var q: Array = [rings[k][j], rings[k + 1][j], rings[k + 1][j + 1], rings[k][j + 1]]
				for ii: int in [0, 1, 2, 0, 2, 3]:
					var v: Array = q[ii]
					st.set_normal(v[1])
					st.set_uv(v[2])
					st.set_color(Color(v[3], 0.0, 0.0))
					st.add_vertex(v[0])
	st.generate_tangents()
	st.commit(mesh)


static func _mesh_leaves(mesh: ArrayMesh, opt: Dictionary, skel: Dictionary, detail: float, scale: float, _rng: RandomNumberGenerator) -> void:
	var leaves: Array = skel["leaves"]
	if leaves.is_empty():
		return
	# Kronen-Mitte für weiche, runde Licht-Normalen
	var center := Vector3.ZERO
	for lf: Array in leaves:
		center += lf[0]
	center = center / leaves.size() * scale
	var height := float(opt["length"][0]) * scale
	var stride := 1
	var grow := 1.0
	if detail < 0.8:
		stride = 2
		grow = 1.4
	if detail < 0.45:
		stride = 4
		grow = 2.0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var crown_h: float = maxf(height * 0.6, 1.0)
	for li in range(0, leaves.size(), stride):
		var lf: Array = leaves[li]
		var o: Vector3 = lf[0] * scale
		var bs: Basis = lf[1]
		var s: float = float(lf[2]) * scale * grow
		var rnd: float = lf[3]
		var dir := bs.y
		var outward := (o - center)
		outward.y *= 0.6
		outward = (outward.normalized() * 0.8 + Vector3.UP * 0.35).normalized()
		var wind := clampf(o.y / maxf(height, 0.1), 0.0, 1.0) * 0.6 + 0.4
		for side in 2:
			var w := bs.x if side == 0 else bs.z
			var corners: Array = [o - w * s * 0.5, o + w * s * 0.5, o + w * s * 0.5 + dir * s, o - w * s * 0.5 + dir * s]
			var uvs: Array = [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
			for ii: int in [0, 1, 2, 0, 2, 3]:
				var p: Vector3 = corners[ii]
				var n := (outward + (p - center).normalized() * 0.3).normalized()
				st.set_normal(n)
				st.set_uv(uvs[ii])
				st.set_color(Color(wind * (0.4 if ii in [0, 1] else 1.0), rnd, clampf((o.y - (height - crown_h)) / crown_h, 0.0, 1.0)))
				st.add_vertex(p)
	st.commit(mesh)


# --------------------------------------------------------------------------
# Material
# --------------------------------------------------------------------------

static func bark_material(kind: String) -> Material:
	if _materials.has("bark_" + kind):
		return _materials["bark_" + kind]
	var m := StandardMaterial3D.new()
	if kind == "birch":
		m.albedo_texture = _birch_bark()
		m.roughness = 0.75
	else:
		var base := "res://assets/3d/textures/bark_brown_01/bark_brown_01_"
		m.albedo_texture = load(base + "diff_1k.jpg")
		m.normal_enabled = true
		m.normal_texture = load(base + "nor_gl_1k.jpg")
		m.roughness_texture = load(base + "rough_1k.jpg")
		m.albedo_color = Color(0.85, 0.82, 0.78)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_materials["bark_" + kind] = m
	return m


static func leaf_material(tex: String, tint: Color) -> Material:
	var key := "leaf_%s_%s" % [tex, tint.to_html()]
	if _materials.has(key):
		return _materials[key]
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/foliage.gdshader")
	m.set_shader_parameter("leaf_tex", leaf_texture(tex))
	m.set_shader_parameter("tint", tint)
	_materials[key] = m
	return m


## Blatt-Büschel als Bild mit Durchsichtigkeit (selbst gemalt).
static func leaf_texture(kind: String) -> Texture2D:
	if _leaf_textures.has(kind):
		return _leaf_textures[kind]
	var img: Image
	match kind:
		"needle":
			img = _paint_needles()
		"small":
			img = _paint_leaves(14, 0.55, 64)
		_:
			img = _paint_leaves(11, 0.75, 71)
	img.generate_mipmaps()
	var t := ImageTexture.create_from_image(img)
	_leaf_textures[kind] = t
	return t


static func _paint_leaves(count: int, leaf_scale: float, seed_value: int) -> Image:
	var size := 256
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.2, 0.3, 0.1, 0.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	# Zweig von unten Mitte nach oben
	var twig_a := Vector2(size * 0.5, size * 0.98)
	var twig_b := Vector2(size * 0.52, size * 0.12)
	_line(img, twig_a, twig_b, 2.2, Color(0.28, 0.21, 0.13, 1.0))
	for i in count:
		var t := 0.12 + 0.85 * float(i) / count
		var base := twig_a.lerp(twig_b, t)
		var side := -1.0 if i % 2 == 0 else 1.0
		var ang := deg_to_rad(-90.0 + side * rng.randf_range(35.0, 70.0))
		var length := size * 0.3 * leaf_scale * rng.randf_range(0.8, 1.15) * (1.0 - 0.35 * t)
		var width := length * rng.randf_range(0.42, 0.55)
		var col := Color(0.2, 0.33, 0.09).lerp(Color(0.33, 0.44, 0.12), rng.randf())
		col = col.darkened(rng.randf_range(0.0, 0.25))
		_leaf(img, base, ang, length, width, col)
	# Endblatt oben
	_leaf(img, twig_b, deg_to_rad(-90.0), size * 0.26 * leaf_scale, size * 0.12 * leaf_scale, Color(0.27, 0.4, 0.11))
	return img


static func _leaf(img: Image, base: Vector2, ang: float, length: float, width: float, col: Color) -> void:
	var dir := Vector2(cos(ang), sin(ang))
	var nrm := Vector2(-dir.y, dir.x)
	var ext := length + 2.0
	var x0 := maxi(0, int(base.x - ext))
	var x1 := mini(img.get_width(), int(base.x + ext))
	var y0 := maxi(0, int(base.y - ext))
	var y1 := mini(img.get_height(), int(base.y + ext))
	for y in range(y0, y1):
		for x in range(x0, x1):
			var d := Vector2(x + 0.5, y + 0.5) - base
			var u := d.dot(dir) / length  # 0 = Stiel, 1 = Spitze
			if u < 0.0 or u > 1.0:
				continue
			var v := d.dot(nrm)
			var half := width * 0.5 * pow(sin(PI * pow(u, 0.8)), 0.85)
			var edge := half - absf(v)
			if edge <= -0.8:
				continue
			var a := clampf(edge + 0.8, 0.0, 1.0)
			# Mittelrippe, Adern, heller Rand zur Spitze
			var c := col
			var vein := 1.0 - clampf(absf(v) / 1.2, 0.0, 1.0)
			c = c.lerp(col.lightened(0.25), vein * 0.6)
			var side_vein := absf(sin((u * 9.0 - absf(v) / maxf(width, 1.0) * 3.0) * PI))
			c = c.darkened((1.0 - side_vein) * 0.08)
			c = c.darkened(clampf(1.0 - edge / maxf(half, 0.5), 0.0, 1.0) * 0.18)
			c = c.lightened(u * 0.06)
			var prev := img.get_pixel(x, y)
			var out := prev.lerp(c, a) if prev.a > 0.0 else c
			out.a = maxf(prev.a, a)
			img.set_pixel(x, y, out)


static func _line(img: Image, a: Vector2, b: Vector2, w: float, col: Color) -> void:
	var steps := int(a.distance_to(b))
	for i in steps:
		var p := a.lerp(b, float(i) / steps)
		var ww := w * (1.0 - 0.6 * float(i) / steps)
		for y in range(int(p.y - ww - 1), int(p.y + ww + 2)):
			for x in range(int(p.x - ww - 1), int(p.x + ww + 2)):
				if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
					continue
				var d := Vector2(x + 0.5, y + 0.5).distance_to(p)
				var al := clampf(ww - d + 0.5, 0.0, 1.0)
				if al > img.get_pixel(x, y).a:
					var c := col
					c.a = al
					img.set_pixel(x, y, c)


static func _paint_needles() -> Image:
	var size := 256
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.1, 0.18, 0.1, 0.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var a := Vector2(size * 0.5, size * 0.99)
	var b := Vector2(size * 0.5, size * 0.04)
	# Seitenzweige mit dichten Nadeln
	for k in 7:
		var t := 0.12 + 0.8 * float(k) / 7.0
		var base := a.lerp(b, t)
		for side: float in [-1.0, 1.0]:
			var ang := deg_to_rad(-90.0 + side * rng.randf_range(45.0, 65.0))
			var length := size * 0.3 * (1.0 - 0.5 * t) * rng.randf_range(0.85, 1.1)
			var dir := Vector2(cos(ang), sin(ang))
			_line(img, base, base + dir * length, 1.0, Color(0.25, 0.19, 0.12))
			_needles(img, base, dir, length, rng)
	_line(img, a, b, 1.8, Color(0.27, 0.2, 0.12))
	_needles(img, a.lerp(b, 0.05), Vector2(0, -1), size * 0.9, rng)
	return img


static func _needles(img: Image, base: Vector2, dir: Vector2, length: float, rng: RandomNumberGenerator) -> void:
	var nrm := Vector2(-dir.y, dir.x)
	var n := int(length / 2.2)
	for i in n:
		var p := base + dir * (float(i) / n * length)
		for side: float in [-1.0, 1.0]:
			var nl := rng.randf_range(7.0, 11.0) * (1.0 - 0.4 * float(i) / n)
			var nd := (nrm * side + dir * 0.55).normalized()
			var col := Color(0.11, 0.2, 0.1).lerp(Color(0.2, 0.3, 0.14), rng.randf())
			_line(img, p, p + nd * nl, 0.9, col)


static func _birch_bark() -> Texture2D:
	var w := 128
	var h := 512
	var img := Image.create(w, h, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	img.fill(Color(0.86, 0.85, 0.8))
	var noise := FastNoiseLite.new()
	noise.frequency = 0.05
	for y in h:
		for x in w:
			var n := noise.get_noise_2d(x * 3.0, y * 0.4)
			img.set_pixel(x, y, Color(0.84, 0.83, 0.78).darkened(0.08 + n * 0.08))
	# schwarze Querstreifen (Lentizellen) – typisch Birke
	for i in 70:
		var y := rng.randi_range(0, h - 1)
		var x0 := rng.randi_range(0, w - 1)
		var seg_len := rng.randi_range(6, 40)
		var th := rng.randi_range(1, 4)
		for x in range(x0, x0 + seg_len):
			for yy in range(y, mini(h, y + th)):
				img.set_pixel(x % w, yy, Color(0.12, 0.11, 0.1).lerp(Color(0.3, 0.28, 0.25), rng.randf()))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)
