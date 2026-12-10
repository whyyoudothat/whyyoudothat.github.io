class_name Space
extends RefCounted
## Umrechnung Spiel-Logik (2D, Pixel) <-> 3D-Welt (Meter).
## Die Logik rechnet in Pixeln: 100 px = 1 m. x bleibt x, die 2D-Tiefe (y) wird z.

const PX_PER_M := 100.0
const EYE_HEIGHT := 1.68


static func to3(p: Vector2, height: float = 0.0) -> Vector3:
	return Vector3(p.x / PX_PER_M, height, p.y / PX_PER_M)


static func to2(v: Vector3) -> Vector2:
	return Vector2(v.x * PX_PER_M, v.z * PX_PER_M)


## Gelände der offenen Welt (wird von OpenWorld gesetzt).
static var terrain: TerrainData = null


## Bodenhöhe (m) an einer Logik-Position (Pixel).
static func ground(p: Vector2) -> float:
	if terrain == null:
		return 0.0
	return terrain.height_at(p.x / PX_PER_M, p.y / PX_PER_M)
