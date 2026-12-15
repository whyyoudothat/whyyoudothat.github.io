class_name GrassField
extends Node3D
## Dichtes, im Wind wogendes Gras rund um die Kamera. Kacheln à 12 m werden
## erzeugt, wenn man näher kommt (verteilt über mehrere Frames, die nächste
## zuerst), und weggeräumt, wenn man weggeht.
## Kein Gras auf Straßen, Kies, Matsch, im Wasser und unter Dingen.

const TILE := 12.0
const RADIUS := 30.0
const SPACING := 0.34
## Rechenzeit fürs Gras pro Frame (Mikrosekunden)
const BUDGET_US := 2500

var ow: OpenWorld
var blockers: Array = []  ## [Vector2 Mitte, Radius] – wird von außen gefüllt
var rects: Array = []  ## [Rect2] – grasfreie Flächen (Böden, Plätze)
var _tiles: Dictionary = {}
var _mesh: ArrayMesh
var _reed: ArrayMesh
var _mat: ShaderMaterial
## Kachel, die gerade gebaut wird (über mehrere Frames verteilt)
var _job: Dictionary = {}


func setup(p_ow: OpenWorld) -> void:
	ow = p_ow
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/grass.gdshader")
	_mat.set_shader_parameter("noise", ow.noise_tex)
	_mat.set_shader_parameter("radius", RADIUS)
	_mesh = _clump_mesh(14, 0.3, 7)
	_mesh.surface_set_material(0, _mat)
	# Schilf am Ufer der Weiher und des Sees: hohe, schmale Halme
	_reed = _clump_mesh(10, 1.25, 21)
	_reed.surface_set_material(0, _mat)


func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var c := cam.global_position
	_mat.set_shader_parameter("cam_pos", c)
	var here := Vector2(c.x, c.z)
	var need: Dictionary = {}
	var r := int(ceil(RADIUS / TILE))
	var ct := Vector2i(int(floor(c.x / TILE)), int(floor(c.z / TILE)))
	var missing: Array[Vector2i] = []
	for dz in range(-r, r + 1):
		for dx in range(-r, r + 1):
			var k := ct + Vector2i(dx, dz)
			var center := (Vector2(k) + Vector2(0.5, 0.5)) * TILE
			if center.distance_to(here) > RADIUS + TILE * 0.75:
				continue
			need[k] = true
			if not _tiles.has(k):
				missing.append(k)
	for k: Vector2i in _tiles.keys():
		if not need.has(k):
			var n: Node = _tiles[k]
			if n != null:
				n.queue_free()
			_tiles.erase(k)
	if not _job.is_empty() and not need.has(_job["key"]):
		_job = {}
	# Kacheln über mehrere Frames verteilt bauen, die nächste zuerst: sonst
	# ruckelt es beim schnellen Fahren. Budget: 10 % der Framezeit, mindestens
	# BUDGET_US. Die Kachel unter den Füßen wird immer sofort fertig.
	var budget := maxi(BUDGET_US, int(delta * 100000.0))
	var t0 := Time.get_ticks_usec()
	while Time.get_ticks_usec() - t0 < budget:
		if _job.is_empty():
			if missing.is_empty():
				break
			missing.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
				return (Vector2(a) + Vector2(0.5, 0.5)).distance_squared_to(here / TILE) < (Vector2(b) + Vector2(0.5, 0.5)).distance_squared_to(here / TILE))
			var k: Vector2i = missing.pop_front()
			_job = _start_tile(k)
			if _job.is_empty():
				_tiles[k] = null
				continue
		var urgent := ((Vector2(_job["key"]) + Vector2(0.5, 0.5)) * TILE).distance_to(here) < TILE
		if _step_tile(_job, t0, 1 << 30 if urgent else budget):
			_tiles[_job["key"]] = _finish_tile(_job)
			_job = {}


func _blocked(p: Vector2) -> bool:
	for b: Array in blockers:
		if p.distance_squared_to(b[0]) < float(b[1]) * float(b[1]):
			return true
	for rc: Rect2 in rects:
		if rc.has_point(p):
			return true
	return false


## Neue Kachel anfangen (leer, wenn sie außerhalb der Welt liegt).
func _start_tile(k: Vector2i) -> Dictionary:
	var origin := Vector2(k) * TILE
	if absf(origin.x) > WorldLayout.MASK_EXTENT or absf(origin.y) > WorldLayout.MASK_EXTENT:
		return {}
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(k)
	var local_blockers: Array = []
	var tile_rect := Rect2(origin - Vector2(2, 2), Vector2(TILE + 4, TILE + 4))
	for b: Array in blockers:
		if tile_rect.grow(float(b[1])).has_point(b[0]):
			local_blockers.append(b)
	var local_rects: Array = []
	for rc: Rect2 in rects:
		if rc.intersects(tile_rect):
			local_rects.append(rc)
	var list: Array[Transform3D] = []
	var reeds: Array[Transform3D] = []
	return {"key": k, "origin": origin, "rng": rng, "blockers": local_blockers, "rects": local_rects,
		"list": list, "reeds": reeds, "row": 0, "reed_row": 0}


## Reihe für Reihe weiterbauen, bis die Zeit um ist. true = Kachel fertig.
func _step_tile(job: Dictionary, t0: int, budget: int) -> bool:
	var origin: Vector2 = job["origin"]
	var rng: RandomNumberGenerator = job["rng"]
	var local_blockers: Array = job["blockers"]
	var local_rects: Array = job["rects"]
	var list: Array[Transform3D] = job["list"]
	var reeds: Array[Transform3D] = job["reeds"]
	var steps := int(TILE / SPACING)
	while int(job["row"]) < steps:
		var iy: int = job["row"]
		for ix in steps:
			var p := origin + Vector2((ix + rng.randf()) * SPACING, (iy + rng.randf()) * SPACING)
			var m := ow.terrain.mask_at(p.x, p.y)
			var dens := 1.0 - smoothstep(0.15, 0.45, m.g) - smoothstep(0.2, 0.5, m.r) - m.a * 0.55
			if dens < rng.randf():
				continue
			var y := ow.height_at(p.x, p.y)
			if y < WorldLayout.WATER_Y + 0.25:
				continue
			var bad := false
			for b: Array in local_blockers:
				if p.distance_squared_to(b[0]) < float(b[1]) * float(b[1]):
					bad = true
					break
			if not bad:
				for rc: Rect2 in local_rects:
					if rc.has_point(p):
						bad = true
						break
			if bad:
				continue
			var s := rng.randf_range(0.7, 1.2) * (0.7 + 0.3 * dens)
			var b3 := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.75, 1.25), s))
			list.append(Transform3D(b3, Vector3(p.x, y - 0.02, p.y)))
		job["row"] = iy + 1
		if Time.get_ticks_usec() - t0 >= budget:
			return false
	# Schilfgürtel: knapp unter und über dem Wasserspiegel
	var rsteps := int(TILE / 0.55)
	while int(job["reed_row"]) < rsteps:
		var iy: int = job["reed_row"]
		for ix in rsteps:
			var p := origin + Vector2((ix + rng.randf()) * 0.55, (iy + rng.randf()) * 0.55)
			var y := ow.height_at(p.x, p.y)
			var dw := y - WorldLayout.WATER_Y
			if dw < -0.45 or dw > 0.3 or rng.randf() > 0.75:
				continue
			var s := rng.randf_range(0.75, 1.25)
			var b3 := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.8, 1.3), s))
			reeds.append(Transform3D(b3, Vector3(p.x, y - 0.02, p.y)))
		job["reed_row"] = iy + 1
		if Time.get_ticks_usec() - t0 >= budget:
			return false
	return true


## Fertige Kachel als MultiMesh in die Welt setzen (null, wenn leer).
func _finish_tile(job: Dictionary) -> Node3D:
	var list: Array[Transform3D] = job["list"]
	var reeds: Array[Transform3D] = job["reeds"]
	if list.is_empty() and reeds.is_empty():
		return null
	var holder := Node3D.new()
	add_child(holder)
	for pair: Array in [[list, _mesh], [reeds, _reed]]:
		var xs: Array[Transform3D] = pair[0]
		if xs.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = pair[1]
		mm.instance_count = xs.size()
		for i in xs.size():
			mm.set_instance_transform(i, xs[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(mmi)
	return holder


## Ein Büschel Grashalme: gebogene, spitz zulaufende Streifen.
## COLOR.r = Höhe im Halm (für Wind und Farbe), COLOR.g = Zufall je Halm.
static func _clump_mesh(blades: int, height: float, seed_value: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b in blades:
		var a := rng.randf() * TAU
		var off := Vector3(cos(a), 0, sin(a)) * rng.randf_range(0.0, 0.14)
		var dir := Vector3(cos(a + rng.randf_range(-0.6, 0.6)), 0, sin(a + rng.randf_range(-0.6, 0.6)))
		var face := Vector3(-dir.z, 0, dir.x)
		var h := height * rng.randf_range(0.45, 1.2)
		var bend := rng.randf_range(0.1, 0.35)
		var w := rng.randf_range(0.007, 0.012)
		var rnd := rng.randf()
		var segs := 3
		var prev: Array = []
		for s in segs + 1:
			var t := float(s) / segs
			var center := off + dir * bend * h * t * t + Vector3(0, h * t, 0)
			var ww := w * (1.0 - t * 0.92)
			var l := center - face * ww
			var r := center + face * ww
			var n := (dir * -0.4 + Vector3.UP * 0.4 + Vector3(-dir.z, 0, dir.x) * 0.0).normalized()
			n = (n + Vector3.UP).normalized()
			if s > 0:
				var q: Array = [prev[0], prev[1], r, l]
				var ts: Array = [float(s - 1) / segs, float(s - 1) / segs, t, t]
				for ii: int in [0, 1, 2, 0, 2, 3]:
					st.set_color(Color(ts[ii], rnd, 0.0))
					st.set_normal(n)
					st.set_uv(Vector2(0.0 if ii in [0, 3] else 1.0, 1.0 - float(ts[ii])))
					st.add_vertex(q[ii])
			prev = [l, r]
	return st.commit()
