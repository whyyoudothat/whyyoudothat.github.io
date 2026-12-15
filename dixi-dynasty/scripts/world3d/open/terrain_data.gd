class_name TerrainData
extends RefCounted
## Höhenbild und Boden-Maske der ganzen Gegend.
## Die Gebiete und Straßen sind flach (y = 0), dazwischen sanfte Hügel,
## am Rand steigt das Land zu bewaldeten Bergen an, im Südwesten liegt der See.
## Alles wird aus WorldLayout + Zufallszahlen mit festem Startwert berechnet.



var size: int = 0  ## Pixel pro Seite des Höhenbilds
var heights := PackedFloat32Array()
var flat := PackedFloat32Array()  ## 1 = Gebiet/Straße (flach)
var mask_size: int = 0
## RGBA je Pixel: R = Matsch/Trampelpfad, G = Kies/Schotter, B = flach (keine Äcker), A = Waldboden
var mask := PackedByteArray()
var road_paths: Array = []  ## [{"id", "w", "kind", "path": PackedVector2Array}]
var _sites: Array = []


func build(sites: Array) -> void:
	_sites = WorldLayout.flat_sites(sites)
	# neue Orte (Kirmes, Badesee, Camping, Weinfest, Bauernhof) auch flach machen
	for a: Array in Places3D.AREAS:
		_sites.append([a[0], float(a[1]) * 0.85])
	for r: Dictionary in WorldLayout.ROADS:
		road_paths.append({"id": r["id"], "w": float(r["w"]), "kind": r["kind"], "path": WorldLayout.smooth_path(r["pts"], 4.0)})
	size = int(WorldLayout.EXTENT * 2.0 / WorldLayout.HEIGHT_RES)
	_build_flat()
	_build_heights()
	_build_mask()


# --------------------------------------------------------------------------
# Höhen
# --------------------------------------------------------------------------

func _build_flat() -> void:
	flat.resize(size * size)
	flat.fill(0.0)
	for s: Array in _sites:
		var c: Vector2 = s[0]
		var r: float = s[1]
		_flat_disc(c, r, 38.0)
	for rp: Dictionary in road_paths:
		var w: float = rp["w"]
		var kind: String = rp["kind"]
		var inner := w * 0.5 + (4.0 if kind != "track" else 1.0)
		var fall := 28.0 if kind == "highway" else (22.0 if kind == "road" else 9.0)
		var path: PackedVector2Array = rp["path"]
		for i in range(0, path.size() - 1):
			_flat_segment(path[i], path[i + 1], inner, fall, 1.0 if kind != "track" else 0.55)


func _px(x: float) -> float:
	return (x + WorldLayout.EXTENT) / WorldLayout.HEIGHT_RES


func _flat_disc(c: Vector2, r: float, fall: float) -> void:
	var r2 := r + fall
	for py in range(maxi(0, int(_px(c.y - r2))), mini(size, int(_px(c.y + r2)) + 2)):
		for px in range(maxi(0, int(_px(c.x - r2))), mini(size, int(_px(c.x + r2)) + 2)):
			var w := Vector2(px * WorldLayout.HEIGHT_RES - WorldLayout.EXTENT, py * WorldLayout.HEIGHT_RES - WorldLayout.EXTENT)
			var f := 1.0 - smoothstep(r, r2, w.distance_to(c))
			var i := py * size + px
			if f > flat[i]:
				flat[i] = f


func _flat_segment(a: Vector2, b: Vector2, inner: float, fall: float, strength: float) -> void:
	var r2 := inner + fall
	var x0 := maxi(0, int(_px(minf(a.x, b.x) - r2)))
	var x1 := mini(size, int(_px(maxf(a.x, b.x) + r2)) + 2)
	var y0 := maxi(0, int(_px(minf(a.y, b.y) - r2)))
	var y1 := mini(size, int(_px(maxf(a.y, b.y) + r2)) + 2)
	for py in range(y0, y1):
		for px in range(x0, x1):
			var w := Vector2(px * WorldLayout.HEIGHT_RES - WorldLayout.EXTENT, py * WorldLayout.HEIGHT_RES - WorldLayout.EXTENT)
			var d := _seg_dist(w, a, b)
			if d > r2:
				continue
			var f := (1.0 - smoothstep(inner, r2, d)) * strength
			var i := py * size + px
			if f > flat[i]:
				flat[i] = f


static func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _build_heights() -> void:
	var hills := FastNoiseLite.new()
	hills.seed = 811
	hills.frequency = 1.0 / 240.0
	hills.fractal_octaves = 4
	var broad := FastNoiseLite.new()
	broad.seed = 4242
	broad.frequency = 1.0 / 700.0
	broad.fractal_octaves = 2
	var ridge := FastNoiseLite.new()
	ridge.seed = 77
	ridge.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	ridge.frequency = 1.0 / 380.0
	ridge.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	ridge.fractal_octaves = 3
	heights.resize(size * size)
	for py in size:
		var z := py * WorldLayout.HEIGHT_RES - WorldLayout.EXTENT
		for px in size:
			var x := px * WorldLayout.HEIGHT_RES - WorldLayout.EXTENT
			var n := hills.get_noise_2d(x, z) * 7.5 + broad.get_noise_2d(x, z) * 6.0 + 2.0
			# Rand: Berge rundherum (überelliptischer Abstand -> eher quadratisch wie die Spielgrenze)
			var d := pow(pow(absf(x), 4.0) + pow(absf(z), 4.0), 0.25)
			var rise := smoothstep(420.0, 980.0, d)
			n += rise * (48.0 + 38.0 * ridge.get_noise_2d(x, z) + 22.0 * broad.get_noise_2d(z, x))
			var i := py * size + px
			var h := n * (1.0 - flat[i])
			var lake := WorldLayout.lake_amount(x, z)
			if lake > 0.0:
				h = lerpf(h, -5.5, lake)
			heights[i] = h


## Höhe an einer Stelle (m), bilinear wie auf der Grafikkarte.
func height_at(x: float, z: float) -> float:
	var fx := clampf(_px(x), 0.0, size - 1.001)
	var fz := clampf(_px(z), 0.0, size - 1.001)
	var ix := int(fx)
	var iz := int(fz)
	var tx := fx - ix
	var tz := fz - iz
	var i := iz * size + ix
	var a := lerpf(heights[i], heights[i + 1], tx)
	var b := lerpf(heights[i + size], heights[i + size + 1], tx)
	return lerpf(a, b, tz)


func normal_at(x: float, z: float) -> Vector3:
	var e := 1.5
	var hx := height_at(x + e, z) - height_at(x - e, z)
	var hz := height_at(x, z + e) - height_at(x, z - e)
	return Vector3(-hx, 2.0 * e, -hz).normalized()


func flat_at(x: float, z: float) -> float:
	var ix := clampi(int(round(_px(x))), 0, size - 1)
	var iz := clampi(int(round(_px(z))), 0, size - 1)
	return flat[iz * size + ix]


func height_image() -> Image:
	return Image.create_from_data(size, size, false, Image.FORMAT_RF, heights.to_byte_array())


# --------------------------------------------------------------------------
# Boden-Maske
# --------------------------------------------------------------------------

func _build_mask() -> void:
	mask_size = int(WorldLayout.MASK_EXTENT * 2.0 / WorldLayout.MASK_RES)
	mask.resize(mask_size * mask_size * 4)
	mask.fill(0)
	# B: flach (aus dem Höhenbild übernommen)
	for my in mask_size:
		var z := my * WorldLayout.MASK_RES - WorldLayout.MASK_EXTENT
		for mx in mask_size:
			var x := mx * WorldLayout.MASK_RES - WorldLayout.MASK_EXTENT
			mask[(my * mask_size + mx) * 4 + 2] = int(clampf(flat_at(x, z), 0.0, 1.0) * 255.0)
	for rp: Dictionary in road_paths:
		var path: PackedVector2Array = rp["path"]
		var w: float = rp["w"]
		var kind: String = rp["kind"]
		for i in range(0, path.size() - 1):
			if kind == "track":
				# Feldweg: Schotter in der Mitte, Erde an den Fahrspuren
				paint_segment(path[i], path[i + 1], w * 0.5, 1.2, 1, 0.75)
				paint_segment(path[i], path[i + 1], w * 0.5 + 0.6, 1.5, 0, 0.45)
			else:
				# Bankett: Kies neben dem Asphalt, dann ausgefahrener Rand
				paint_segment(path[i], path[i + 1], w * 0.5 + 1.1, 0.8, 1, 0.9)
				paint_segment(path[i], path[i + 1], w * 0.5 + 2.2, 1.6, 0, 0.3)


func _mpx(x: float) -> float:
	return (x + WorldLayout.MASK_EXTENT) / WorldLayout.MASK_RES


## Farbkanal `ch` in einem Streifen um die Strecke a-b anheben.
func paint_segment(a: Vector2, b: Vector2, r: float, fall: float, ch: int, value: float) -> void:
	var r2 := r + fall
	var x0 := maxi(0, int(_mpx(minf(a.x, b.x) - r2)))
	var x1 := mini(mask_size, int(_mpx(maxf(a.x, b.x) + r2)) + 2)
	var y0 := maxi(0, int(_mpx(minf(a.y, b.y) - r2)))
	var y1 := mini(mask_size, int(_mpx(maxf(a.y, b.y) + r2)) + 2)
	for my in range(y0, y1):
		for mx in range(x0, x1):
			var w := Vector2(mx * WorldLayout.MASK_RES - WorldLayout.MASK_EXTENT, my * WorldLayout.MASK_RES - WorldLayout.MASK_EXTENT)
			var d := _seg_dist(w, a, b)
			if d >= r2:
				continue
			var v := int((1.0 - smoothstep(r, r2, d)) * value * 255.0)
			var i := (my * mask_size + mx) * 4 + ch
			if v > mask[i]:
				mask[i] = v


func paint_disc(c: Vector2, r: float, fall: float, ch: int, value: float) -> void:
	paint_segment(c, c + Vector2(0.001, 0), r, fall, ch, value)


## Rechteck (Mitte, halbe Größe, Drehung) in Kanal `ch` füllen.
func paint_rect(c: Vector2, half: Vector2, angle: float, fall: float, ch: int, value: float) -> void:
	var ext := half.length() + fall
	var cs := cos(-angle)
	var sn := sin(-angle)
	for my in range(maxi(0, int(_mpx(c.y - ext))), mini(mask_size, int(_mpx(c.y + ext)) + 2)):
		for mx in range(maxi(0, int(_mpx(c.x - ext))), mini(mask_size, int(_mpx(c.x + ext)) + 2)):
			var w := Vector2(mx * WorldLayout.MASK_RES - WorldLayout.MASK_EXTENT, my * WorldLayout.MASK_RES - WorldLayout.MASK_EXTENT) - c
			var q := Vector2(w.x * cs - w.y * sn, w.x * sn + w.y * cs)
			var dx := maxf(absf(q.x) - half.x, 0.0)
			var dy := maxf(absf(q.y) - half.y, 0.0)
			var d := Vector2(dx, dy).length()
			if d >= fall + 0.001 and (dx > 0.0 or dy > 0.0):
				continue
			var v := int((1.0 - smoothstep(0.0, fall, d)) * value * 255.0)
			var i := (my * mask_size + mx) * 4 + ch
			if v > mask[i]:
				mask[i] = v


func mask_at(x: float, z: float) -> Color:
	var ix := int(_mpx(x))
	var iz := int(_mpx(z))
	if ix < 0 or iz < 0 or ix >= mask_size or iz >= mask_size:
		return Color(0, 0, 0, 0)
	var i := (iz * mask_size + ix) * 4
	return Color(mask[i] / 255.0, mask[i + 1] / 255.0, mask[i + 2] / 255.0, mask[i + 3] / 255.0)


func mask_image() -> Image:
	return Image.create_from_data(mask_size, mask_size, false, Image.FORMAT_RGBA8, mask)
