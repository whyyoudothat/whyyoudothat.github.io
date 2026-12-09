class_name Loft
extends RefCounted
## Formen aus Querschnitten bauen (für gegossene Kunststoffteile wie die Dixi-Kabine):
## ein Umriss (x, z) wird senkrecht hochgezogen oder Ringe werden verbunden.
## Godot: Vorderseite = im Uhrzeigersinn von außen. tri() sortiert die Ecken selbst richtig.


## Abgerundetes Rechteck um (cx, cz), gegen den Uhrzeigersinn von oben gesehen.
static func rounded_rect(w: float, d: float, r: float, cx: float = 0.0, cz: float = 0.0, seg: int = 4) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var hw := w / 2.0 - r
	var hd := d / 2.0 - r
	var centers: Array[Vector2] = [Vector2(hw, hd), Vector2(hw, -hd), Vector2(-hw, -hd), Vector2(-hw, hd)]
	var start := [0.0, -PI / 2.0, PI, PI / 2.0]
	for i in 4:
		for s in seg + 1:
			var a: float = start[i] - float(s) / float(seg) * PI / 2.0
			pts.append(Vector2(cx, cz) + centers[i] + Vector2(cos(a), sin(a)) * r)
	return pts


## Nach außen zeigende Normale je Punkt eines (offenen oder geschlossenen) Umrisses.
static func normals(pts: PackedVector2Array, closed: bool, center: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := pts.size()
	for i in n:
		var prev := pts[(i - 1 + n) % n] if (closed or i > 0) else pts[i]
		var next := pts[(i + 1) % n] if (closed or i < n - 1) else pts[i]
		var t := (next - prev).normalized()
		var nn := Vector2(t.y, -t.x)
		if nn.dot(pts[i] - center) < 0.0:
			nn = -nn
		out.append(nn)
	return out


## Umriss um `dist` nach außen (negativ = nach innen) versetzen.
static func offset(pts: PackedVector2Array, nrm: PackedVector2Array, dist: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in pts.size():
		out.append(pts[i] + nrm[i] * dist)
	return out


## Dreieck mit gewünschter Normalenrichtung `face` anhängen.
static func tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3, face: Vector3) -> void:
	if (b - a).cross(c - a).dot(face) > 0.0:
		var tv := b
		b = c
		c = tv
		var tn := nb
		nb = nc
		nc = tn
	st.set_normal(na)
	st.set_uv(Vector2(a.x + a.z, a.y))
	st.add_vertex(a)
	st.set_normal(nb)
	st.set_uv(Vector2(b.x + b.z, b.y))
	st.add_vertex(b)
	st.set_normal(nc)
	st.set_uv(Vector2(c.x + c.z, c.y))
	st.add_vertex(c)


## Umriss senkrecht von y0 bis y1 hochziehen. flip = Innenseite (Normalen nach innen).
static func wall(st: SurfaceTool, pts: PackedVector2Array, nrm: PackedVector2Array, y0: float, y1: float, closed: bool, flip: bool = false) -> void:
	var n := pts.size()
	var count := n if closed else n - 1
	var sgn := -1.0 if flip else 1.0
	for i in count:
		var j := (i + 1) % n
		var a0 := Vector3(pts[i].x, y0, pts[i].y)
		var a1 := Vector3(pts[i].x, y1, pts[i].y)
		var b0 := Vector3(pts[j].x, y0, pts[j].y)
		var b1 := Vector3(pts[j].x, y1, pts[j].y)
		var na := Vector3(nrm[i].x, 0, nrm[i].y) * sgn
		var nb := Vector3(nrm[j].x, 0, nrm[j].y) * sgn
		var face := (na + nb).normalized()
		tri(st, a0, b0, b1, na, nb, nb, face)
		tri(st, a0, b1, a1, na, nb, na, face)


## Zwei geschlossene Ringe (gleiche Punktzahl) auf verschiedenen Höhen verbinden.
static func band(st: SurfaceTool, lo: PackedVector2Array, ylo: float, hi: PackedVector2Array, yhi: float, center: Vector2) -> void:
	var n := lo.size()
	for i in n:
		var j := (i + 1) % n
		var a0 := Vector3(lo[i].x, ylo, lo[i].y)
		var b0 := Vector3(lo[j].x, ylo, lo[j].y)
		var a1 := Vector3(hi[i].x, yhi, hi[i].y)
		var b1 := Vector3(hi[j].x, yhi, hi[j].y)
		var out := Vector3(lo[i].x - center.x, 0, lo[i].y - center.y).normalized()
		var face := (b0 - a0).cross(a1 - a0).normalized()
		if face.dot(out) < 0.0:
			face = -face
		var na := (out + face).normalized()
		tri(st, a0, b0, b1, na, na, na, face)
		tri(st, a0, b1, a1, na, na, na, face)


## Ebener Deckel (Fächer, Umriss muss konvex sein).
static func cap(st: SurfaceTool, pts: PackedVector2Array, y: float, up: bool) -> void:
	var c := Vector2.ZERO
	for p in pts:
		c += p
	c /= float(pts.size())
	var nrm := Vector3.UP if up else Vector3.DOWN
	var cc := Vector3(c.x, y, c.y)
	for i in pts.size():
		var j := (i + 1) % pts.size()
		tri(st, cc, Vector3(pts[i].x, y, pts[i].y), Vector3(pts[j].x, y, pts[j].y), nrm, nrm, nrm, nrm)


static func commit(st: SurfaceTool, material: Material) -> ArrayMesh:
	st.generate_tangents()
	st.set_material(material)
	return st.commit()


static func begin() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st
