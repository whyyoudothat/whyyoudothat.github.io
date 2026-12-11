class_name WorldLayout
extends RefCounted
## Die Landkarte rund um Unterpinkelbach (in Metern, x = Osten, z = Süden).
## Straßen, See, Autobahn – daraus entstehen Höhen, Boden und Wald.

## Halbe Kantenlänge des Höhenbilds (m) und Meter pro Pixel.
const EXTENT := 1280.0
const HEIGHT_RES := 4.0
## Feine Boden-Maske (Matsch, Kies, Wald) für den bespielbaren Teil.
const MASK_EXTENT := 512.0
const MASK_RES := 1.0
## Wasserspiegel des Sees
const WATER_Y := -0.9

## Straßen: Punkte (x, z) in Metern, Breite, Art ("road", "highway", "track")
const ROADS: Array = [
	{"id": "hauptstrasse", "w": 7.0, "kind": "road", "pts": [
		[-17, 420], [-17, 240], [-16, 120], [-16, 40], [-16, -10], [-24, -40], [-52, -62], [-84, -70]]},
	{"id": "dorf_hafen", "w": 6.5, "kind": "road", "pts": [
		[-136, -74], [-166, -110], [-196, -160], [-228, -214], [-252, -252], [-262, -270]]},
	{"id": "baustelle", "w": 7.0, "kind": "road", "pts": [
		[-16, -10], [-9, -22], [20, -29], [62, -48], [104, -82], [136, -104]]},
	{"id": "rastplatz", "w": 7.0, "kind": "road", "pts": [
		[166, -118], [210, -150], [256, -196], [292, -236], [312, -250]]},
	{"id": "festival", "w": 7.0, "kind": "road", "pts": [
		[-16, 120], [30, 128], [90, 134], [140, 140], [170, 146]]},
	{"id": "stadion", "w": 7.0, "kind": "road", "pts": [
		[-16, 120], [-60, 132], [-110, 138], [-140, 138], [-158, 136]]},
	{"id": "dorf_nord", "w": 6.0, "kind": "road", "pts": [
		[-110, -96], [-104, -150], [-92, -230], [-70, -330], [-50, -460]]},
	{"id": "autobahn", "w": 24.0, "kind": "highway", "pts": [
		[354, -1400], [353, -700], [352, -300], [352, -200], [355, 200], [362, 700], [374, 1400]]},
	{"id": "rast_auffahrt", "w": 6.0, "kind": "road", "pts": [
		[343, -150], [338, -190], [328, -228], [318, -248]]},
	{"id": "feldweg_aussicht", "w": 3.2, "kind": "track", "pts": [
		[-16, 40], [-60, 48], [-100, 40], [-150, 22], [-200, 10], [-240, 18]]},
	{"id": "feldweg_wald", "w": 3.0, "kind": "track", "pts": [
		[62, -48], [80, 0], [96, 48], [128, 80], [176, 60], [230, 20]]},
	{"id": "feldweg_see", "w": 3.0, "kind": "track", "pts": [
		[-196, -160], [-260, -170], [-320, -200], [-372, -250]]},
]

## Hafenbecken (Rechteck x0, z0, x1, z1) und See (Ellipse Mitte, Radien)
const HARBOR_RECT := Rect2(-345, -350, 130, 52)  # Kaimauer bei z = -298
const QUAY_Z := -298.0
const LAKE_CENTER := Vector2(-330, -420)
const LAKE_RADII := Vector2(230, 125)

## Mittelpunkte (m) und Radien der flachen Gebiete; kommt aus den Spieldaten.
static func flat_sites(sites: Array) -> Array:
	var out: Array = []
	for s: Dictionary in sites:
		var c: Array = s["center"]
		var r := float(s.get("radius", 4000.0)) / 100.0
		out.append([Vector2(float(c[0]), float(c[1])) / 100.0, r * 0.85])
	return out


## Glatte Linie durch die Punkte (Catmull-Rom), etwa alle `step` Meter ein Punkt.
static func smooth_path(pts: Array, step: float = 4.0) -> PackedVector2Array:
	var p: Array[Vector2] = []
	for q: Array in pts:
		p.append(Vector2(float(q[0]), float(q[1])))
	var out := PackedVector2Array()
	if p.size() < 2:
		return out
	for i in p.size() - 1:
		var p0: Vector2 = p[maxi(i - 1, 0)]
		var p1: Vector2 = p[i]
		var p2: Vector2 = p[i + 1]
		var p3: Vector2 = p[mini(i + 2, p.size() - 1)]
		var n := maxi(2, int(p1.distance_to(p2) / step))
		for k in n:
			var t := float(k) / n
			var t2 := t * t
			var t3 := t2 * t
			out.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	out.append(p[p.size() - 1])
	return out


## 0 = Land, 1 = tiefes Wasser (weicher Rand).
static func lake_amount(x: float, z: float) -> float:
	var d := ((Vector2(x, z) - LAKE_CENTER) / LAKE_RADII).length()
	var lake := 1.0 - smoothstep(0.85, 1.05, d)
	var hr := HARBOR_RECT
	var inside := 0.0
	if x > hr.position.x and x < hr.end.x and z > hr.position.y and z < QUAY_Z:
		var ex := minf(x - hr.position.x, hr.end.x - x)
		inside = clampf(ex / 6.0, 0.0, 1.0) * clampf((QUAY_Z - z) / 1.5, 0.0, 1.0)
	return maxf(lake, inside)
