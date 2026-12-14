class_name Surface
extends RefCounted
## Was liegt unter den Füßen? Für Schritt-Geräusche und begehbare Flächen.
## Das Gelände kommt aus der Boden-Maske (Matsch, Kies, Wald) und den Straßen.
## Gebäude-Teile (Stege, Bohlenwege, Bühne, Gummimatten) melden sich hier als
## Rechteck an, mit Material und optional eigener Oberkante (begehbar).

const GRASS := "grass"
const GRAVEL := "gravel"
const ASPHALT := "asphalt"
const STONE := "stone"
const WOOD := "wood"
const MUD := "mud"
const SOIL := "soil"
const FOREST := "forest"
const WATER := "water"
const PLASTIC := "plastic"
const RUBBER := "rubber"
const METAL := "metal"
const SAND := "sand"

## [Mitte (m), halbe Größe (m), Drehung, Material, Oberkante (m) oder NAN, Rand-Schräge (m)]
static var _zones: Array = []
## Zonen grob nach 32-m-Feldern sortiert, damit die Suche schnell bleibt.
static var _grid: Dictionary = {}
const CELL := 32.0


static func clear() -> void:
	_zones.clear()
	_grid.clear()


## Rechteck anmelden. `top` = Höhe der begehbaren Oberfläche (NAN = Gelände).
## `ramp` = so viele Meter Rand, über die man sanft hochläuft (Rampe statt Stufe).
static func add_rect(c: Vector2, half: Vector2, angle: float, kind: String, top: float = NAN, ramp: float = 0.0) -> void:
	var z := [c, half, angle, kind, top, ramp]
	_zones.append(z)
	var r := half.length() + ramp
	for gx in range(int(floor((c.x - r) / CELL)), int(floor((c.x + r) / CELL)) + 1):
		for gz in range(int(floor((c.y - r) / CELL)), int(floor((c.y + r) / CELL)) + 1):
			var key := Vector2i(gx, gz)
			if not _grid.has(key):
				_grid[key] = []
			(_grid[key] as Array).append(z)


static func zone_count() -> int:
	return _zones.size()


## Die oberste Zone an der Stelle (m) oder [] .
## Liefert [zone, Höhe] – die Höhe ist am Rand (Rampe) schon abgesenkt.
static func _zone_at(p: Vector2, ground: float) -> Array:
	var cell: Array = _grid.get(Vector2i(int(floor(p.x / CELL)), int(floor(p.y / CELL))), [])
	var best: Array = []
	var best_h := -INF
	for z: Array in cell:
		var c: Vector2 = z[0]
		var half: Vector2 = z[1]
		var ang: float = z[2]
		var ramp: float = z[5]
		var q := (p - c).rotated(-ang)
		var dx := absf(q.x) - half.x
		var dz := absf(q.y) - half.y
		var out := maxf(dx, dz)
		if out > ramp:
			continue
		var top: float = z[4]
		var h := ground if is_nan(top) else top
		if out > 0.0 and not is_nan(top):
			h = lerpf(top, ground, out / maxf(ramp, 0.001))
		elif out > 0.0:
			continue
		if h >= best_h:
			best_h = h
			best = [z, h]
	return best


## Bodenhöhe für den Spieler (m): Gelände oder begehbare Fläche darüber.
static func floor_at(p: Vector2) -> float:
	var g := Space.terrain.height_at(p.x, p.y) if Space.terrain != null else 0.0
	var z := _zone_at(p, g)
	if z.is_empty():
		return g
	return maxf(g, float(z[1]))


## Material unter den Füßen an der Stelle p (m).
static func kind_at(p: Vector2) -> String:
	var t := Space.terrain
	var g := t.height_at(p.x, p.y) if t != null else 0.0
	var z := _zone_at(p, g)
	if not z.is_empty():
		var zone: Array = z[0]
		return str(zone[3])
	if t == null:
		return GRASS
	if g < WorldLayout.WATER_Y + 0.12:
		return WATER
	var road := _road_kind(t, p)
	if road != "":
		return road
	var m := t.mask_at(p.x, p.y)
	if m.r > 0.5:
		return MUD
	if m.g > 0.45:
		return GRAVEL
	if g < WorldLayout.WATER_Y + 0.5:
		return MUD
	if m.a > 0.4:
		return FOREST
	if _is_field(p, m.b, g):
		return SOIL
	return GRASS


static func _road_kind(t: TerrainData, p: Vector2) -> String:
	for rp: Dictionary in t.road_paths:
		var kind: String = rp["kind"]
		var w: float = rp["w"]
		var path: PackedVector2Array = rp["path"]
		var half := w * 0.5
		for i in range(0, path.size() - 1):
			var a := path[i]
			var b := path[i + 1]
			# grobe Vorprüfung
			if p.x < minf(a.x, b.x) - half - 1.0 or p.x > maxf(a.x, b.x) + half + 1.0:
				continue
			if p.y < minf(a.y, b.y) - half - 1.0 or p.y > maxf(a.y, b.y) + half + 1.0:
				continue
			if TerrainData._seg_dist(p, a, b) < half:
				return GRAVEL if kind == "track" else ASPHALT
	return ""


## Gleiche Rechnung wie die Äcker im Gelände-Shader (shaders/terrain.gdshader).
static func _is_field(p: Vector2, flatness: float, h: float) -> bool:
	if flatness > 0.2 or h < WorldLayout.WATER_Y + 1.2:
		return false
	var d0 := p.length()
	if d0 < 90.0 or maxf(absf(p.x), absf(p.y)) > 470.0:
		return false
	var c := cos(0.32)
	var s := sin(0.32)
	var fp := Vector2(c * p.x - s * p.y, s * p.x + c * p.y)
	var cell := Vector2(floor(fp.x / 95.0), floor(fp.y / 62.0))
	var fc := Vector2(fp.x / 95.0 - cell.x, fp.y / 62.0 - cell.y)
	if fc.x < 0.03 or fc.x > 0.97 or fc.y < 0.04 or fc.y > 0.96:
		return false
	return _hash12(cell + Vector2(17.0, 17.0)) < 0.55


static func _hash12(p: Vector2) -> float:
	var p3 := Vector3(fposmod(p.x * 0.1031, 1.0), fposmod(p.y * 0.1031, 1.0), fposmod(p.x * 0.1031, 1.0))
	var d := p3.dot(Vector3(p3.y, p3.z, p3.x) + Vector3(33.33, 33.33, 33.33))
	p3 += Vector3(d, d, d)
	return fposmod((p3.x + p3.y) * p3.z, 1.0)
