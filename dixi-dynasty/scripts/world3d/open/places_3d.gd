class_name Places3D
extends Node3D
## Neue Orte rund um Unterpinkelbach, zum Erkunden und als lebendige Kulisse:
## - Kirmes neben der Festwiese: Kettenflieger (dreht sich, Sitze fliegen nach
##   außen), Riesenrad, Bratwurst-, Popcorn-, Zuckerwatte-, Mandel- und Schießbude
##   mit Verkäufern
## - Badesee am Ostufer: Sandstrand, Steg (begehbar), Schirme, Badegäste, Kiosk
##   und ein Campingplatz mit Zelten und Wohnwagen
## - Weinfest am Weinberg: Rebzeilen am Hang, Weinstand, Fässer, Stehtische
## - Bauernhof mit Hoffest: Hof, Scheune, Traktor, Strohballen, Misthaufen,
##   Biertische; die Tiere hört man aus dem Stall
## Maße wie in echt (Kettenflieger ~ 16 m Durchmesser, 32 Sitze, ~10 U/min;
## Riesenrad 16 m, 10 Gondeln, ~2,5 U/min).

const K = preload("res://scripts/world3d/open/build_kit.gd")
const KIRMES := Vector3(48, 0, 64)
const SWING := Vector3(58, 0, 72)
const WHEEL := Vector3(30, 0, 76)
const FARM := Vector3(-275, 0, 40)
const BEACH := Vector3(-90, 0, -405)
const CAMP := Vector3(-24, 0, -398)
const WINE := Vector3(232, 0, 318)

## Leute an den neuen Orten (für AmbientPeople)
const PEOPLE_AREAS: Array = [
	{"rect": Rect2(24, 36, 48, 14), "count": 14, "mode": "walk"},
	{"rect": Rect2(40, 54, 10, 22), "count": 6, "mode": "crowd", "look": Vector3(58, 2, 72)},
	{"rect": Rect2(-104, -418, 14, 24), "count": 7, "mode": "walk"},
	{"rect": Rect2(-40, -412, 30, 26), "count": 6, "mode": "walk"},
	{"rect": Rect2(220, 300, 24, 12), "count": 10, "mode": "crowd", "look": Vector3(232, 1.5, 312)},
	{"rect": Rect2(-284, 46, 18, 12), "count": 9, "mode": "crowd", "look": Vector3(-275, 1.5, 54)},
]

## Wo die Orte liegen (für flaches Gelände, keine Bäume): [Mitte (m), Radius (m)]
const AREAS: Array = [
	[Vector2(48, 64), 32.0], [Vector2(-275, 40), 34.0], [Vector2(-88, -405), 20.0],
	[Vector2(-24, -398), 24.0], [Vector2(232, 312), 20.0],
]

const SWING_SEATS := 32
const SWING_R := 5.6
const CHAIN_L := 3.6
const WHEEL_R := 8.0
const WHEEL_GONDOLAS := 10

var env: FestivalEnv
var world: World
var _rng := RandomNumberGenerator.new()
var _swing: Node3D
var _seats: Array[Node3D] = []
var _swing_w: float = 0.0
var _swing_t: float = 0.0
var _tilt: float = 0.0
var _tilt_v: float = 0.0
var _swing_hum: AudioStreamPlayer3D
var _wheel: Node3D
var _gondolas: Array[Node3D] = []
var _animal_t: float = 3.0
var _bulb_mat: StandardMaterial3D


## Vor dem Gelände: Böden in die Maske malen (Kies auf der Kirmes, Matsch am Hof …).
static func paint(td: TerrainData) -> void:
	td.paint_rect(Vector2(48, 60), Vector2(28, 22), 0.0, 5.0, 1, 0.7)
	for p: Vector2 in [Vector2(36, 44), Vector2(52, 46), Vector2(64, 50), Vector2(44, 58)]:
		td.paint_disc(p, 4.0, 4.0, 0, 0.75)
	td.paint_rect(Vector2(-275, 36), Vector2(22, 14), 0.0, 4.0, 1, 0.8)
	td.paint_disc(Vector2(-262, 26), 5.0, 4.0, 0, 0.95)
	td.paint_rect(Vector2(-24, -398), Vector2(4, 22), 0.0, 2.0, 1, 0.8)
	td.paint_rect(Vector2(232, 306), Vector2(14, 8), 0.0, 3.0, 1, 0.7)


func build(p_env: FestivalEnv, p_world: World) -> void:
	env = p_env
	world = p_world
	_rng.seed = 4711
	_bulb_mat = StandardMaterial3D.new()
	_bulb_mat.albedo_color = Color(1, 0.93, 0.8)
	_bulb_mat.emission_enabled = true
	_bulb_mat.emission = Color(1.0, 0.74, 0.45)
	_bulb_mat.emission_energy_multiplier = 6.0
	_kirmes()
	_badesee()
	_camping()
	_weinfest()
	_bauernhof()


func _process(delta: float) -> void:
	_run_swing(delta)
	if _wheel != null:
		_wheel.rotation.z += delta * TAU * 2.5 / 60.0
		for g: Node3D in _gondolas:
			g.global_rotation = Vector3(0, g.global_rotation.y, sin(Time.get_ticks_msec() * 0.0011 + g.position.x) * 0.03)
	_animals(delta)


# --------------------------------------------------------------------------
# Hilfen
# --------------------------------------------------------------------------

func _y(x: float, z: float) -> float:
	return env.ow.height_at(x, z)


func _obst(p: Vector2, r: float) -> void:
	env.obstacles.append([p, r])


func _no_grass(c: Vector2, half: Vector2) -> void:
	env.ow.grass.rects.append(Rect2(c - half, half * 2.0))


func _person(parent: Node3D, avatar: String, pos: Vector3, look: Vector3, anim: String) -> Human3D:
	if not Human3D.has_people():
		return null
	var pool := Human3D.available(avatar)
	if pool.is_empty():
		pool = Human3D.available()
	var h := Human3D.new()
	parent.add_child(h)
	h.setup(pool[_rng.randi() % pool.size()])
	h.position = pos
	h.face(look)
	h.play(anim, _rng.randf_range(0.9, 1.1), _rng.randf() * 30.0)
	env.crowd.append(h)
	return h


## Viele kleine leuchtende Birnen (eine MultiMesh).
func _bulbs(parent: Node3D, pts: Array, radius: float = 0.035) -> MultiMeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = 8
	sm.rings = 4
	sm.material = _bulb_mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = sm
	mm.instance_count = pts.size()
	for i in pts.size():
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, pts[i]))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	return mmi


func _lamp(parent: Node3D, at: Vector3, energy: float = 1.2, rng_m: float = 4.0) -> void:
	var l := OmniLight3D.new()
	l.position = at
	l.light_color = Color(1.0, 0.76, 0.5)
	l.light_energy = energy
	l.omni_range = rng_m
	l.shadow_enabled = false
	l.light_volumetric_fog_energy = 0.0
	l.distance_fade_enabled = true
	l.distance_fade_begin = 40.0
	l.distance_fade_length = 12.0
	parent.add_child(l)


## Kegel-/Dachfläche aus farbigen Segmenten (Zirkuszelt-Optik).
func _cone(parent: Node3D, at: Vector3, r: float, h: float, segs: int, cols: Array, skirt: float = 0.0) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in segs:
		var a0 := TAU * float(i) / segs
		var a1 := TAU * float(i + 1) / segs
		var c: Color = cols[i % cols.size()]
		var p0 := Vector3(cos(a0) * r, 0, sin(a0) * r)
		var p1 := Vector3(cos(a1) * r, 0, sin(a1) * r)
		var top := Vector3(0, h, 0)
		var n := (p0 + p1).normalized() * h + Vector3(0, r, 0)
		st.set_color(c)
		st.set_normal(n.normalized())
		st.add_vertex(p0)
		st.add_vertex(top)
		st.add_vertex(p1)
		if skirt > 0.0:
			# Behang mit Zacken am Rand
			var mid := (p0 + p1) * 0.5
			var down := Vector3(0, -skirt, 0)
			var tip := mid + down * 1.5
			var out := mid.normalized()
			st.set_color(cols[(i + 1) % cols.size()])
			for q: Vector3 in [p0, p1, p1 + down, p0, p1 + down, p0 + down, p0 + down, p1 + down, tip]:
				st.set_normal(out)
				st.add_vertex(q)
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 0.55
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	mi.position = at
	parent.add_child(mi)
	return mi


## Verkaufsbude: Theke, Rückwand, Dach mit Markise, Schild. Vorne = lokal +z.
func _booth(at: Vector3, rot_y: float, width: float, title: String, sub: String, accent: Color) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.position = at
	root.rotation.y = rot_y
	var ply := K.tex("plywood", 0.6, Color(0.92, 0.88, 0.82))
	var w := width
	K.box(root, Vector3(0, 0.52, 0.9), Vector3(w, 1.04, 0.5), ply)
	K.box(root, Vector3(0, 1.08, 0.95), Vector3(w + 0.1, 0.05, 0.62), K.tex("wood_planks_grey", 0.8, Color(0.55, 0.42, 0.3)))
	K.box(root, Vector3(0, 0.55, 1.16), Vector3(w - 0.1, 0.72, 0.02), K.col(accent, 0.55))
	K.box(root, Vector3(0, 1.3, -1.1), Vector3(w, 2.6, 0.06), ply)
	for sx: float in [-1.0, 1.0]:
		K.box(root, Vector3(sx * w * 0.5, 1.3, -0.08), Vector3(0.06, 2.6, 2.1), ply)
	# Dach + gestreifte Markise
	var roof := K.box(root, Vector3(0, 2.66, 0.0), Vector3(w + 0.3, 0.07, 2.5), K.col(Color(0.48, 0.5, 0.52), 0.5, 0.6))
	roof.rotation.x = deg_to_rad(-5.0)
	var stripes := Image.create_empty(10, 1, false, Image.FORMAT_RGB8)
	for i in 10:
		stripes.set_pixel(i, 0, accent if i % 2 == 0 else Color(0.95, 0.94, 0.9))
	var awn := StandardMaterial3D.new()
	awn.albedo_texture = ImageTexture.create_from_image(stripes)
	awn.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	awn.cull_mode = BaseMaterial3D.CULL_DISABLED
	awn.roughness = 0.8
	var q := QuadMesh.new()
	q.size = Vector2(w + 0.3, 1.0)
	q.material = awn
	var a := MeshInstance3D.new()
	a.mesh = q
	a.position = Vector3(0, 2.42, 1.62)
	a.rotation.x = deg_to_rad(-60.0)
	root.add_child(a)
	# Schild + Birnen am Dachrand
	K.box(root, Vector3(0, 3.05, 1.02), Vector3(w - 0.2, 0.6, 0.06), K.col(accent.darkened(0.2), 0.5))
	# Schriftgröße so, dass der Titel aufs Schild passt (Glyphe ~0,55 em breit)
	var fit := int((w - 0.4) / (float(title.length()) * 0.55 * 0.004))
	var t := K.label(root, title, Vector3(0, 3.1, 1.06), clampi(fit, 48, 110), Color(1, 0.97, 0.88), 0.0, 12)
	t.outline_modulate = accent.darkened(0.6)
	if sub != "":
		K.label(root, sub, Vector3(0, 2.88, 1.06), 44, Color(1, 0.95, 0.85))
	var pts: Array = []
	var n := int(w / 0.35)
	for i in n + 1:
		pts.append(Vector3(-w * 0.5 + w * float(i) / n, 2.7, 1.3))
	_bulbs(root, pts, 0.03)
	_lamp(root, Vector3(0, 2.3, 0.4), 1.0, 3.5)
	var gp := Vector2(at.x, at.z)
	_obst(gp + Vector2(0, 0.5).rotated(-rot_y), 0.8)
	_obst(gp + Vector2(-w * 0.3, 0.3).rotated(-rot_y), 0.9)
	_obst(gp + Vector2(w * 0.3, 0.3).rotated(-rot_y), 0.9)
	return root


# --------------------------------------------------------------------------
# Kirmes
# --------------------------------------------------------------------------

func _kirmes() -> void:
	_no_grass(Vector2(48, 62), Vector2(27, 21))
	# Eingangsbogen
	var arch := Node3D.new()
	add_child(arch)
	arch.position = Vector3(48, 0, 36)
	var steel := K.col(Color(0.8, 0.8, 0.82), 0.35, 0.8)
	for sx: float in [-4.0, 4.0]:
		K.cyl(arch, Vector3(sx, 2.6, 0), 0.12, 5.2, steel)
		_obst(Vector2(48 + sx, 36), 0.25)
	K.box(arch, Vector3(0, 5.0, 0), Vector3(8.6, 1.0, 0.2), K.col(Color(0.62, 0.08, 0.1), 0.5))
	var lbl := K.label(arch, "KIRMES UNTERPINKELBACH", Vector3(0, 5.05, -0.12), 120, Color(1, 0.88, 0.4), PI, 14)
	lbl.outline_modulate = Color(0.3, 0.02, 0.02)
	var arc_pts: Array = []
	for i in 40:
		var t := float(i) / 39.0
		arc_pts.append(Vector3(-4.2 + 8.4 * t, 5.55, -0.12))
		arc_pts.append(Vector3(-4.2 + 8.4 * t, 4.45, -0.12))
	_bulbs(arch, arc_pts, 0.04)
	# Buden in einer Reihe, Vorderseite Richtung Festwiese
	var b1 := _booth(Vector3(28, 0, 46), PI, 3.2, "Bratwurst-Bärbel", "Wurst mit Liebe gedreht · 3,50 €", Color(0.62, 0.12, 0.08))
	_grill(b1)
	_person(b1, "Chef_Female", Vector3(0.2, 0, 0.25), Vector3(0, 0, 1), "work_mid")
	var b2 := _booth(Vector3(36, 0, 46), PI, 2.8, "Popcorn-Paule", "süß oder salzig · 3 €", Color(0.85, 0.55, 0.05))
	_popcorn(b2)
	_person(b2, "Male_Adult", Vector3(-0.4, 0, 0.1), Vector3(0, 0, 1), "idle_look_around_01")
	var b3 := _booth(Vector3(43.5, 0, 46), PI, 2.8, "Zuckerschnute", "Zuckerwatte · Liebesäpfel", Color(0.85, 0.35, 0.55))
	_candy(b3)
	_person(b3, "Female_Party", Vector3(0.3, 0, 0.1), Vector3(0, 0, 1), "gestic_talk_neutral_01")
	var b4 := _booth(Vector3(52, 0, 46), PI, 4.6, "Schießbude Volltreffer", "jeder Schuss ein Treffer (fast)", Color(0.1, 0.32, 0.6))
	_shooting(b4)
	_person(b4, "Security_Male", Vector3(-1.2, 0, 0.0), Vector3(0, 0, 1), "idle_neutral_02")
	var b5 := _booth(Vector3(61, 0, 46), PI, 3.0, "Gebrannte Mandeln", "nach Oma Hildes Rezept", Color(0.45, 0.25, 0.1))
	_almonds(b5)
	_person(b5, "Female_Adult", Vector3(0.0, 0, 0.1), Vector3(0, 0, 1), "idle_waiting_01")
	_chain_swing(SWING)
	_ferris_wheel(WHEEL)
	# Bänke + Mülltonnen
	for p: Vector3 in [Vector3(40, 0, 56), Vector3(46, 0, 56)]:
		K.model(self, "wooden_picnic_table", p, 90.0)
		_obst(Vector2(p.x, p.z), 1.3)
	K.model(self, "metal_trash_can", Vector3(33, 0, 50.5), 0.0)
	_obst(Vector2(33, 50.5), 0.4)
	# Wimpel kreuz und quer
	Bunting.build(self, Vector3(24, 3.4, 50), Vector3(48, 3.6, 52), 0.9, "bunt", true)
	Bunting.build(self, Vector3(48, 3.6, 52), Vector3(72, 3.4, 50), 0.9, "bunt", true)
	var hum := AudioStreamPlayer3D.new()
	hum.stream = Audio.loop_stream("wind")
	hum.bus = &"SFX"
	hum.unit_size = 8.0
	hum.max_distance = 60.0
	hum.position = SWING + Vector3(0, 5, 0)
	hum.volume_db = -60.0
	add_child(hum)
	hum.play()
	_swing_hum = hum


func _grill(b: Node3D) -> void:
	var black := K.col(Color(0.05, 0.05, 0.05), 0.6, 0.6)
	K.box(b, Vector3(0, 1.14, 0.88), Vector3(1.6, 0.08, 0.42), black)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.2, 0.05, 0.02)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.3, 0.06)
	glow.emission_energy_multiplier = 2.5
	K.box(b, Vector3(0, 1.12, 0.88), Vector3(1.5, 0.02, 0.36), glow)
	var wurst := CapsuleMesh.new()
	wurst.radius = 0.016
	wurst.height = 0.16
	wurst.radial_segments = 8
	wurst.rings = 2
	var wm := StandardMaterial3D.new()
	wm.albedo_color = Color(0.45, 0.22, 0.1)
	wm.roughness = 0.35
	wurst.material = wm
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = wurst
	mm.instance_count = 16
	for i in 16:
		var x := -0.65 + float(i % 8) * 0.18 + _rng.randf_range(-0.02, 0.02)
		var z := 0.8 + float(i / 8.0) * 0.16
		var bs := Basis(Vector3.RIGHT, PI * 0.5).rotated(Vector3.UP, _rng.randf_range(-0.15, 0.15))
		mm.set_instance_transform(i, Transform3D(bs, Vector3(x, 1.205, z)))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	b.add_child(mmi)
	var smoke := _smoke(Vector3(0, 1.3, 0.88))
	b.add_child(smoke)


func _smoke(at: Vector3) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.position = at
	p.amount = 24
	p.lifetime = 3.5
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 12.0
	pm.initial_velocity_min = 0.3
	pm.initial_velocity_max = 0.6
	pm.gravity = Vector3(0.15, 0.1, 0)
	pm.scale_min = 0.5
	pm.scale_max = 1.2
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(0.6, 0.02, 0.15)
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.3))
	curve.add_point(Vector2(1, 1.6))
	var ct := CurveTexture.new()
	ct.curve = curve
	pm.scale_curve = ct
	var grad := Gradient.new()
	grad.set_color(0, Color(0.85, 0.85, 0.85, 0.28))
	grad.set_color(1, Color(0.9, 0.9, 0.9, 0.0))
	var gt := GradientTexture1D.new()
	gt.gradient = grad
	pm.color_ramp = gt
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.5, 0.5)
	var sm := StandardMaterial3D.new()
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.vertex_color_use_as_albedo = true
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	var tex := GradientTexture2D.new()
	var g2 := Gradient.new()
	g2.set_color(0, Color(1, 1, 1, 1))
	g2.set_color(1, Color(1, 1, 1, 0))
	tex.gradient = g2
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	sm.albedo_texture = tex
	q.material = sm
	p.draw_pass_1 = q
	return p


func _popcorn(b: Node3D) -> void:
	K.box(b, Vector3(0.6, 1.4, 0.85), Vector3(0.7, 0.6, 0.5), K.col(Color(0.7, 0.08, 0.06), 0.4))
	var glass := K.glass()
	K.box(b, Vector3(0.6, 1.4, 0.85), Vector3(0.72, 0.62, 0.52), glass)
	var pop := StandardMaterial3D.new()
	pop.albedo_color = Color(0.98, 0.9, 0.62)
	pop.roughness = 0.9
	K.box(b, Vector3(0.6, 1.2, 0.85), Vector3(0.66, 0.2, 0.46), pop)
	_lamp(b, Vector3(0.6, 1.6, 0.85), 0.6, 1.2)
	for i in 5:
		K.cyl(b, Vector3(-0.7 + i * 0.14, 1.2, 1.0), 0.05, 0.16, K.col(Color(0.95, 0.95, 0.92), 0.6), 8, 0.06)


func _candy(b: Node3D) -> void:
	var pink := StandardMaterial3D.new()
	pink.albedo_color = Color(0.98, 0.7, 0.85)
	pink.roughness = 1.0
	pink.subsurf_scatter_enabled = true
	pink.subsurf_scatter_strength = 0.6
	var apple := K.col(Color(0.7, 0.03, 0.05), 0.15)
	for i in 6:
		var x := -0.9 + i * 0.3
		K.cyl(b, Vector3(x, 1.3, 0.95), 0.008, 0.4, K.col(Color(0.9, 0.85, 0.7)), 6)
		var s := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.15
		sm.height = 0.34
		s.mesh = sm
		s.material_override = pink
		s.position = Vector3(x, 1.6, 0.95)
		b.add_child(s)
	for i in 5:
		var s2 := MeshInstance3D.new()
		var am := SphereMesh.new()
		am.radius = 0.045
		am.height = 0.09
		s2.mesh = am
		s2.material_override = apple
		s2.position = Vector3(0.6 + (i % 3) * 0.11, 1.16, 0.8 + (i / 3.0) * 0.11)
		b.add_child(s2)


func _shooting(b: Node3D) -> void:
	# Zielscheiben an der Rückwand
	var white := K.col(Color(0.95, 0.95, 0.92), 0.6)
	var red := K.col(Color(0.75, 0.05, 0.05), 0.5)
	for row in 2:
		for i in 8:
			var p := Vector3(-1.75 + i * 0.5, 1.5 + row * 0.5, -1.05)
			var d := K.cyl(b, p, 0.13, 0.02, white, 16)
			d.rotation.x = PI * 0.5
			var c := K.cyl(b, p + Vector3(0, 0, 0.012), 0.05, 0.02, red, 12)
			c.rotation.x = PI * 0.5
	# Preise: Teddybären oben (Kopf, Bauch, Ohren)
	var bear_cols: Array = [Color(0.55, 0.35, 0.2), Color(0.85, 0.75, 0.6), Color(0.9, 0.5, 0.6), Color(0.4, 0.55, 0.85)]
	for i in 7:
		var x := -1.8 + i * 0.6
		var m := StandardMaterial3D.new()
		m.albedo_color = bear_cols[i % bear_cols.size()]
		m.roughness = 1.0
		for part: Array in [[Vector3(0, 2.42, -0.9), 0.16], [Vector3(0, 2.68, -0.88), 0.11], [Vector3(-0.08, 2.78, -0.88), 0.04], [Vector3(0.08, 2.78, -0.88), 0.04]]:
			var s := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = part[1]
			sm.height = float(part[1]) * 2.0
			s.mesh = sm
			s.material_override = m
			s.position = (part[0] as Vector3) + Vector3(x, 0, 0)
			b.add_child(s)
	# Luftgewehre auf der Theke
	var gun := K.col(Color(0.25, 0.15, 0.08), 0.5)
	for i in 3:
		var g := K.box(b, Vector3(-1.2 + i * 1.1, 1.13, 0.9), Vector3(0.06, 0.05, 0.85), gun)
		g.rotation.y = _rng.randf_range(-0.2, 0.2)


func _almonds(b: Node3D) -> void:
	var copper := K.col(Color(0.72, 0.42, 0.24), 0.3, 0.9)
	var kettle := K.cyl(b, Vector3(0.6, 1.22, 0.85), 0.28, 0.22, copper, 20, 0.32)
	kettle.rotation.x = 0.2
	var nuts := K.col(Color(0.45, 0.22, 0.1), 0.4)
	for i in 6:
		K.box(b, Vector3(-0.9 + i * 0.22, 1.14, 0.95), Vector3(0.16, 0.06, 0.12), nuts)
	b.add_child(_smoke(Vector3(0.6, 1.45, 0.85)))


## Kettenflieger: Mast, drehendes Dach, 32 Sitze an Ketten.
func _chain_swing(at: Vector3) -> void:
	var root := Node3D.new()
	add_child(root)
	root.position = at
	var white := K.col(Color(0.93, 0.91, 0.86), 0.35)
	var gold := K.col(Color(0.82, 0.64, 0.28), 0.3, 0.85)
	var steel := K.col(Color(0.6, 0.61, 0.63), 0.35, 0.9)
	K.cyl(root, Vector3(0, 0.12, 0), 8.6, 0.24, K.tex("wood_planks_grey", 0.5, Color(0.75, 0.66, 0.56)), 48)
	K.cyl(root, Vector3(0, 3.9, 0), 0.55, 7.6, white, 24, 0.4)
	for y: float in [0.6, 2.2, 3.8, 5.4, 7.0]:
		K.cyl(root, Vector3(0, y, 0), 0.6 - y * 0.02, 0.14, gold, 24)
	# Zaun mit Eingang
	var rail := K.col(Color(0.75, 0.1, 0.1), 0.45, 0.4)
	for i in 36:
		var a := TAU * float(i) / 36.0
		if absf(wrapf(a - PI * 1.25, -PI, PI)) < 0.18:
			continue
		var p := Vector3(cos(a), 0, sin(a)) * 9.6
		K.cyl(root, p + Vector3(0, 0.5, 0), 0.03, 1.0, rail, 6)
		var a2 := TAU * float(i + 1) / 36.0
		var p2 := Vector3(cos(a2), 0, sin(a2)) * 9.6
		var mid := (p + p2) * 0.5 + Vector3(0, 0.95, 0)
		var bar := K.box(root, mid, Vector3(0.05, 0.05, p.distance_to(p2)), rail)
		bar.rotation.y = atan2(p2.x - p.x, p2.z - p.z)
	_obst(Vector2(at.x, at.z), 9.4)
	# Kassenhäuschen am Eingang, Front nach außen
	var kd := Vector2(-7.2, -7.6)
	var kp := Vector3(at.x + kd.x * 1.12, 0.0, at.z + kd.y * 1.12)
	kp.y = _y(kp.x, kp.z)
	var kasse := _booth(kp, atan2(kd.x, kd.y), 2.0, "Kasse", "Kettenflieger · 3 €", Color(0.7, 0.08, 0.08))
	_person(kasse, "Female_Adult", Vector3(0, 0, 0.2), Vector3(0, 0, 1), "idle_neutral_02")
	# drehendes Oberteil
	_swing = Node3D.new()
	_swing.position = Vector3(0, 7.7, 0)
	root.add_child(_swing)
	var cols: Array = [Color(0.72, 0.1, 0.1), Color(0.95, 0.93, 0.88), Color(0.1, 0.28, 0.6), Color(0.95, 0.93, 0.88)]
	_cone(_swing, Vector3(0, 0.2, 0), 6.8, 1.7, 32, cols, 0.45)
	var rim_pts: Array = []
	for i in 64:
		var a := TAU * float(i) / 64.0
		rim_pts.append(Vector3(cos(a) * 6.85, 0.18, sin(a) * 6.85))
		rim_pts.append(Vector3(cos(a) * 3.4, 1.05, sin(a) * 3.4))
	_bulbs(_swing, rim_pts, 0.045)
	for i in 16:
		var a := TAU * float(i) / 16.0
		var arm := K.box(_swing, Vector3(cos(a) * 3.0, -0.05, sin(a) * 3.0), Vector3(6.0, 0.12, 0.12), steel)
		arm.rotation.y = -a
	var seat_cols: Array = [Color(0.85, 0.7, 0.1), Color(0.1, 0.3, 0.65), Color(0.7, 0.1, 0.1), Color(0.15, 0.5, 0.25)]
	var chain := K.col(Color(0.35, 0.36, 0.38), 0.4, 0.9)
	var seat_mesh := _swing_seat_mesh(CHAIN_L)
	var riders := 0
	for i in SWING_SEATS:
		var a := TAU * float(i) / SWING_SEATS
		var pivot := Node3D.new()
		pivot.position = Vector3(cos(a) * SWING_R, -0.05, sin(a) * SWING_R)
		pivot.rotation.y = -a
		_swing.add_child(pivot)
		var tilt := Node3D.new()
		pivot.add_child(tilt)
		_seats.append(tilt)
		# ein Mesh pro Sitz: glänzende Kunststoffschale + Stahl und Ketten
		var seat := MeshInstance3D.new()
		seat.mesh = seat_mesh
		seat.set_surface_override_material(0, K.col(seat_cols[i % seat_cols.size()], 0.22))
		seat.set_surface_override_material(1, chain)
		tilt.add_child(seat)
		if i % 5 == 1 and riders < 6:
			riders += 1
			# schaut in Fahrtrichtung (-z), sitzt hinten in der Schale
			_person(tilt, "Female_Adult" if i % 2 == 0 else "Male_Adult", Vector3(0, -CHAIN_L - 0.42, 0.07), Vector3(0, 0, -1), "sit_table_idle_relaxed_01")


## Ein Sitz des Kettenfliegers: Schalensitz mit Lehne und Seitenwangen
## (Fläche 0), Ketten links und rechts, Bügel und Fußstütze (Fläche 1).
## Wie beim echten Wellenflug schaut man in Fahrtrichtung (-z).
func _swing_seat_mesh(chain_l: float) -> ArrayMesh:
	var y0 := -chain_l
	var shell := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	_st_add(shell, _boxm(Vector3(0.46, 0.05, 0.42)), Transform3D(Basis.IDENTITY, Vector3(0, y0, 0.01)))
	_st_add(shell, _boxm(Vector3(0.46, 0.58, 0.05)), Transform3D(Basis(Vector3.RIGHT, 0.16), Vector3(0, y0 + 0.3, 0.25)))
	for sx: float in [-0.245, 0.245]:
		_st_add(shell, _boxm(Vector3(0.035, 0.3, 0.44)), Transform3D(Basis.IDENTITY, Vector3(sx, y0 + 0.13, 0.03)))
	# runde Vorderkante
	_st_add(shell, _cylm(0.03, 0.46, 10), Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0, y0 - 0.004, -0.2)))
	var steel := SurfaceTool.new()
	steel.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Querstück oben am Arm, zwei Ketten bis zu den Seitenwangen
	_st_add(steel, _boxm(Vector3(0.58, 0.035, 0.035)), Transform3D(Basis.IDENTITY, Vector3(0, -0.02, 0)))
	var ch_top := -0.03
	var ch_bot := y0 + 0.27
	for sx: float in [-0.26, 0.26]:
		_st_add(steel, _cylm(0.011, ch_top - ch_bot, 4), Transform3D(Basis.IDENTITY, Vector3(sx, (ch_top + ch_bot) * 0.5, 0.03)))
	# Sicherheitsbügel vorn, Fußstütze schräg nach vorn
	_st_add(steel, _cylm(0.016, 0.5, 8), Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0, y0 + 0.24, -0.18)))
	for sx: float in [-0.14, 0.14]:
		_st_add(steel, _cylm(0.012, 0.36, 6), Transform3D(Basis(Vector3.RIGHT, 0.34), Vector3(sx, y0 - 0.17, -0.26)))
	_st_add(steel, _cylm(0.018, 0.36, 8), Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0, y0 - 0.34, -0.32)))
	var m := shell.commit()
	steel.commit(m)
	return m


func _st_add(st: SurfaceTool, m: Mesh, xf: Transform3D) -> void:
	st.append_from(m, 0, xf)


func _boxm(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b


func _cylm(r: float, h: float, sides: int) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = h
	c.radial_segments = sides
	c.rings = 1
	return c


func _run_swing(delta: float) -> void:
	if _swing == null:
		return
	# Fahrt: 10 s Pause, 5 s anlaufen, 22 s Fahrt, 6 s auslaufen
	_swing_t = fmod(_swing_t + delta, 43.0)
	var target := 0.0
	if _swing_t > 10.0 and _swing_t < 37.0:
		target = 1.05  # rad/s, etwa 10 Umdrehungen pro Minute
	var accel := 0.21 if target > _swing_w else 0.18
	_swing_w = move_toward(_swing_w, target, accel * delta)
	_swing.rotation.y += _swing_w * delta
	# Ausschlag der Sitze: tan(φ) = ω²·R / g, R wächst mit dem Ausschlag
	var phi := _tilt
	for k in 2:
		var r := SWING_R + CHAIN_L * sin(phi)
		phi = atan(_swing_w * _swing_w * r / 9.81)
	# gedämpftes Pendel (Periode ~ 3,8 s) hinter dem Ziel her
	var acc := (phi - _tilt) * 2.7 - _tilt_v * 1.1
	_tilt_v += acc * delta
	_tilt += _tilt_v * delta
	var t := Time.get_ticks_msec() * 0.001
	for i in _seats.size():
		var s: Node3D = _seats[i]
		s.rotation.z = _tilt + sin(t * 1.7 + i) * 0.015 * _swing_w
		s.rotation.x = sin(t * 1.3 + i * 0.7) * 0.02 * _swing_w
	if _swing_hum != null:
		_swing_hum.volume_db = lerpf(-60.0, -9.0, clampf(_swing_w / 1.05, 0.0, 1.0))
		_swing_hum.pitch_scale = lerpf(0.7, 1.1, clampf(_swing_w / 1.05, 0.0, 1.0))


## Riesenrad: zwei A-Böcke, Rad mit Speichen und Lichtern, Gondeln hängen gerade.
func _ferris_wheel(at: Vector3) -> void:
	var root := Node3D.new()
	add_child(root)
	root.position = at
	var white := K.col(Color(0.94, 0.94, 0.92), 0.35, 0.5)
	var hub_y := WHEEL_R + 1.6
	for sz: float in [-1.7, 1.7]:
		for sx: float in [-3.6, 3.6]:
			var foot := Vector3(sx, 0, sz * 1.6)
			var top := Vector3(0, hub_y, sz)
			var leg := K.box(root, (foot + top) * 0.5, Vector3(0.28, foot.distance_to(top), 0.28), white)
			leg.look_at_from_position((foot + top) * 0.5 + at, top + at, Vector3.FORWARD)
			leg.rotate_object_local(Vector3.RIGHT, PI * 0.5)
			_obst(Vector2(at.x + sx, at.z + sz * 1.6), 0.4)
	var axle := K.cyl(root, Vector3(0, hub_y, 0), 0.25, 4.0, white, 12)
	axle.rotation.x = PI * 0.5
	_wheel = Node3D.new()
	_wheel.position = Vector3(0, hub_y, 0)
	root.add_child(_wheel)
	var rim_pts: Array = []
	for side: float in [-1.2, 1.2]:
		var tor := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = WHEEL_R - 0.12
		tm.outer_radius = WHEEL_R + 0.12
		tm.rings = 64
		tm.ring_segments = 8
		tor.mesh = tm
		tor.material_override = white
		tor.rotation.x = PI * 0.5
		tor.position = Vector3(0, 0, side)
		_wheel.add_child(tor)
		for i in WHEEL_GONDOLAS * 2:
			var a := TAU * float(i) / (WHEEL_GONDOLAS * 2)
			var sp := K.box(_wheel, Vector3(cos(a), sin(a), 0) * WHEEL_R * 0.5 + Vector3(0, 0, side), Vector3(WHEEL_R, 0.1, 0.1), white)
			sp.rotation.z = a
			for k in 8:
				rim_pts.append(Vector3(cos(a), sin(a), 0) * (WHEEL_R * float(k + 1) / 8.6) + Vector3(0, 0, side + 0.08 * signf(side)))
	_bulbs(_wheel, rim_pts, 0.05)
	var cab_cols: Array = [Color(0.75, 0.1, 0.1), Color(0.95, 0.75, 0.1), Color(0.1, 0.35, 0.7), Color(0.15, 0.55, 0.3), Color(0.85, 0.4, 0.6)]
	for i in WHEEL_GONDOLAS:
		var a := TAU * float(i) / WHEEL_GONDOLAS
		var pivot := Node3D.new()
		pivot.position = Vector3(cos(a), sin(a), 0) * WHEEL_R
		_wheel.add_child(pivot)
		var g := Node3D.new()
		pivot.add_child(g)
		_gondolas.append(g)
		var cm := K.col(cab_cols[i % cab_cols.size()], 0.4, 0.3)
		K.box(g, Vector3(0, -1.55, 0), Vector3(1.5, 0.1, 1.6), cm)
		K.box(g, Vector3(0, -1.3, 0.78), Vector3(1.5, 0.55, 0.05), cm)
		K.box(g, Vector3(0, -1.3, -0.78), Vector3(1.5, 0.55, 0.05), cm)
		K.box(g, Vector3(0, -0.15, 0), Vector3(1.6, 0.08, 1.7), K.col(Color(0.95, 0.95, 0.93), 0.4))
		for cx: float in [-0.7, 0.7]:
			for cz: float in [-0.75, 0.75]:
				K.cyl(g, Vector3(cx, -0.85, cz), 0.025, 1.4, white, 6)
		K.cyl(g, Vector3(0, -0.05, 0), 0.04, 0.25, white, 6)
	_obst(Vector2(at.x, at.z), 1.0)


# --------------------------------------------------------------------------
# Badesee + Campingplatz
# --------------------------------------------------------------------------

func _badesee() -> void:
	var root := Node3D.new()
	add_child(root)
	# Sandstrand: Gitter, das dem Gelände folgt, Ränder laufen weich aus
	var sand := K.tex("coast_sand_01", 0.35, Color(1.0, 0.97, 0.9), 1.0).duplicate() as StandardMaterial3D
	sand.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	sand.vertex_color_use_as_albedo = true
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sx := 30
	var sz := 40
	var x0 := BEACH.x - 18.0
	var z0 := BEACH.z - 20.0
	var pts: Array = []
	for j in sz + 1:
		var row: Array = []
		for i in sx + 1:
			var x := x0 + float(i)
			var z := z0 + float(j)
			var y := _y(x, z) + 0.03
			var ex := minf(float(i), float(sx - i)) / 4.0
			var ez := minf(float(j), float(sz - j)) / 4.0
			var edge := clampf(minf(ex, ez), 0.0, 1.0)
			var wob := 0.75 + 0.25 * sin(x * 0.9 + z * 0.4)
			var alpha := clampf(edge * wob * 1.3, 0.0, 1.0)
			if y < WorldLayout.WATER_Y - 1.4:
				alpha = 0.0
			row.append([Vector3(x, y, z), alpha])
		pts.append(row)
	for j in sz:
		for i in sx:
			var quad: Array = [pts[j][i], pts[j][i + 1], pts[j + 1][i + 1], pts[j][i], pts[j + 1][i + 1], pts[j + 1][i]]
			for v: Array in quad:
				st.set_color(Color(1, 1, 1, v[1]))
				st.set_normal(env.ow.terrain.normal_at((v[0] as Vector3).x, (v[0] as Vector3).z))
				st.add_vertex(v[0])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = sand
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	_no_grass(Vector2(BEACH.x, BEACH.z), Vector2(15, 18))
	# Steg in den See (begehbar, Holz-Schritte)
	var deck_y := WorldLayout.WATER_Y + 0.55
	var wood := K.tex("wood_planks_grey", 0.6, Color(0.8, 0.72, 0.62))
	var pier_c := Vector3(BEACH.x - 17.0, deck_y - 0.06, BEACH.z + 4.0)
	K.box(root, pier_c, Vector3(16.0, 0.12, 2.2), wood)
	for k in 6:
		for side: float in [-1.0, 1.0]:
			K.cyl(root, Vector3(pier_c.x - 7.5 + k * 3.0, deck_y - 1.2, pier_c.z + side * 1.0), 0.1, 2.4, K.col(Color(0.3, 0.24, 0.18), 0.9), 8)
	Surface.add_rect(Vector2(pier_c.x, pier_c.z), Vector2(8.0, 1.1), 0.0, Surface.WOOD, deck_y, 0.6)
	# Leiter am Ende
	var steel := K.col(Color(0.75, 0.76, 0.78), 0.3, 0.9)
	for side: float in [-0.25, 0.25]:
		var r := K.cyl(root, Vector3(pier_c.x - 8.1, deck_y - 0.3, pier_c.z + side), 0.025, 1.6, steel, 8)
		r.rotation.z = 0.15
	# Sonnenschirme, Handtücher, Leute
	var cols: Array = [Color(0.85, 0.15, 0.1), Color(0.1, 0.45, 0.8), Color(0.95, 0.8, 0.1), Color(0.2, 0.6, 0.35), Color(0.95, 0.5, 0.15)]
	for i in 5:
		var p := Vector2(BEACH.x - 6.0 + float(i % 3) * 5.0 + _rng.randf_range(-1, 1), BEACH.z - 10.0 + float(i) * 4.5)
		var y := _y(p.x, p.y)
		if y < WorldLayout.WATER_Y + 0.2:
			continue
		K.cyl(root, Vector3(p.x, y + 1.1, p.y), 0.025, 2.2, K.col(Color(0.9, 0.9, 0.88), 0.4), 6)
		var c: Color = cols[i % cols.size()]
		_cone(root, Vector3(p.x, y + 1.85, p.y), 1.25, 0.42, 12, [c, Color(0.96, 0.95, 0.92)])
		var towel := K.box(root, Vector3(p.x + 0.9, y + 0.02, p.y + 0.4), Vector3(0.8, 0.02, 1.7), K.col(cols[(i + 2) % cols.size()], 0.95))
		towel.rotation.y = _rng.randf_range(-0.5, 0.5)
		if i % 2 == 0:
			_person(root, "Sports_Female" if i == 0 else "Female_Adult", Vector3(p.x + 1.6, y, p.y - 0.6), Vector3(-1, 0, 0), "idle_neutral_01")
	# Badegäste im Wasser (bis zur Brust)
	var n := 0
	var sw := BEACH.x - 8.0
	while sw > BEACH.x - 40.0 and n < 4:
		var swz := BEACH.z - 6.0 + n * 5.0
		if _y(sw, swz) < WorldLayout.WATER_Y - 1.05:
			_person(root, "Male_Adult" if n % 2 == 0 else "Female_Adult", Vector3(sw, _y(sw, swz), swz), Vector3(1, 0, 0.3), "gestic_talk_neutral_01" if n % 2 == 0 else "idle_look_around_01")
			n += 1
			sw -= 2.0
		sw -= 1.0
	# Kiosk
	var kiosk := _booth(Vector3(BEACH.x + 12.0, _y(BEACH.x + 12.0, BEACH.z - 12.0), BEACH.z - 12.0), -PI * 0.5, 3.0, "Strandkiosk", "Pommes · Eis · kühles Bier", Color(0.1, 0.5, 0.7))
	_person(kiosk, "Male_Adult", Vector3(0.2, 0, 0.1), Vector3(0, 0, 1), "idle_waiting_01")
	# Badeaufsicht-Hochsitz
	var tower := Vector3(BEACH.x - 2.0, _y(BEACH.x - 2.0, BEACH.z + 14.0), BEACH.z + 14.0)
	var tw := K.col(Color(0.9, 0.9, 0.88), 0.6)
	for dx: float in [-0.6, 0.6]:
		for dz: float in [-0.6, 0.6]:
			K.box(root, tower + Vector3(dx, 1.2, dz), Vector3(0.1, 2.4, 0.1), tw)
	K.box(root, tower + Vector3(0, 2.4, 0), Vector3(1.4, 0.08, 1.4), tw)
	K.box(root, tower + Vector3(0, 2.75, 0.7), Vector3(1.4, 0.5, 0.05), K.col(Color(0.85, 0.1, 0.08), 0.5))
	K.label(root, "BADEAUFSICHT", tower + Vector3(0, 2.75, 0.73), 50, Color(1, 1, 1))
	_obst(Vector2(tower.x, tower.z), 0.9)


func _camping() -> void:
	var root := Node3D.new()
	add_child(root)
	_no_grass(Vector2(CAMP.x, CAMP.z), Vector2(3.0, 20.0))
	var tent_cols: Array = [Color(0.2, 0.45, 0.25), Color(0.85, 0.45, 0.1), Color(0.15, 0.3, 0.6), Color(0.75, 0.15, 0.12), Color(0.55, 0.55, 0.5)]
	for i in 6:
		var p := Vector2(CAMP.x - 12.0 + float(i % 3) * 7.0, CAMP.z - 12.0 + floorf(i / 3.0) * 9.0)
		var y := _y(p.x, p.y)
		var tent := Node3D.new()
		root.add_child(tent)
		tent.position = Vector3(p.x, y, p.y)
		tent.rotation.y = _rng.randf_range(-0.4, 0.4)
		var m := K.col(tent_cols[i % tent_cols.size()], 0.85)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		for side: float in [-1.0, 1.0]:
			var wall := MeshInstance3D.new()
			var q := QuadMesh.new()
			q.size = Vector2(2.4, 1.5)
			wall.mesh = q
			wall.material_override = m
			wall.position = Vector3(side * 0.55, 0.6, 0)
			wall.rotation = Vector3(-side * 0.82, PI * 0.5, 0)
			tent.add_child(wall)
		_obst(p, 1.3)
	# Wohnwagen mit Vorzelt
	for i in 3:
		var p := Vector2(CAMP.x + 12.0, CAMP.z - 14.0 + i * 10.0)
		var y := _y(p.x, p.y)
		var cv := Node3D.new()
		root.add_child(cv)
		cv.position = Vector3(p.x, y, p.y)
		var body := K.col(Color(0.95, 0.95, 0.93), 0.35)
		K.box(cv, Vector3(0, 1.45, 0), Vector3(2.2, 2.0, 5.6), body)
		K.box(cv, Vector3(0, 0.75, 0), Vector3(2.22, 0.2, 5.62), K.col([Color(0.2, 0.4, 0.7), Color(0.6, 0.15, 0.1), Color(0.3, 0.5, 0.3)][i], 0.4))
		for wz: float in [-1.6, 1.4]:
			K.box(cv, Vector3(-1.11, 1.7, wz), Vector3(0.02, 0.6, 1.0), K.glass())
		for wx: float in [-1.0, 1.0]:
			var wheel := K.cyl(cv, Vector3(wx, 0.35, 0.0), 0.33, 0.22, K.col(Color(0.06, 0.06, 0.06), 0.8), 12)
			wheel.rotation.z = PI * 0.5
		var awn := K.box(cv, Vector3(-2.3, 2.3, 0.4), Vector3(2.4, 0.05, 3.6), K.col(Color(0.85, 0.75, 0.55), 0.8))
		awn.rotation.z = 0.12
		K.model(cv, "plastic_monobloc_chair_01", Vector3(-2.4, 0, 0.0), 80.0)
		_obst(p, 1.6)
		_obst(p + Vector2(0, 2.0), 1.3)
		_obst(p + Vector2(0, -2.0), 1.3)
	# Wäscheleine
	var a := Vector3(CAMP.x - 4.0, _y(CAMP.x - 4.0, CAMP.z + 10.0), CAMP.z + 10.0)
	for dx: float in [0.0, 6.0]:
		K.cyl(root, a + Vector3(dx, 0.9, 0), 0.03, 1.8, K.col(Color(0.5, 0.5, 0.5), 0.4, 0.8), 6)
	var line := K.cyl(root, a + Vector3(3.0, 1.75, 0), 0.006, 6.0, K.col(Color(0.9, 0.9, 0.9)), 4)
	line.rotation.z = PI * 0.5
	var shirt_cols: Array = [Color(0.9, 0.9, 0.9), Color(0.2, 0.3, 0.7), Color(0.85, 0.2, 0.2), Color(0.95, 0.85, 0.3)]
	for i in 6:
		var m := K.col(shirt_cols[i % 4], 0.9)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		var cloth := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.5, 0.6)
		cloth.mesh = q
		cloth.material_override = m
		cloth.position = a + Vector3(0.6 + i * 0.85, 1.45, 0)
		root.add_child(cloth)
	# Lagerfeuer
	var fire := Vector3(CAMP.x - 5.0, _y(CAMP.x - 5.0, CAMP.z - 3.0), CAMP.z - 3.0)
	for k in 8:
		var ang := TAU * float(k) / 8.0
		K.box(root, fire + Vector3(cos(ang) * 0.55, 0.08, sin(ang) * 0.55), Vector3(0.22, 0.16, 0.18), K.tex("rocky_terrain", 1.0))
	var embers := StandardMaterial3D.new()
	embers.albedo_color = Color(0.1, 0.03, 0.01)
	embers.emission_enabled = true
	embers.emission = Color(1.0, 0.35, 0.08)
	embers.emission_energy_multiplier = 2.0
	K.cyl(root, fire + Vector3(0, 0.05, 0), 0.4, 0.08, embers, 10)
	root.add_child(_smoke(fire + Vector3(0, 0.3, 0)))
	_lamp(root, fire + Vector3(0, 0.5, 0), 1.4, 5.0)
	_obst(Vector2(fire.x, fire.z), 0.7)
	for k in 3:
		var ang := TAU * float(k) / 3.0 + 0.4
		_person(root, "Male_Adult" if k != 1 else "Female_Adult", fire + Vector3(cos(ang) * 1.6, 0, sin(ang) * 1.6), -Vector3(cos(ang), 0, sin(ang)), ["drink_drinking", "gestic_talk_neutral_01", "gestic_laugh_low"][k])
	var sign_at := Vector3(CAMP.x - 22.0, _y(CAMP.x - 22.0, CAMP.z + 16.0), CAMP.z + 16.0)
	K.sign_board(root, sign_at, PI * 0.5, "Campingplatz Seeblick", Vector2(2.6, 0.7), Color(0.15, 0.35, 0.2), Color(1, 1, 0.92), 80)


# --------------------------------------------------------------------------
# Weinfest am Weinberg
# --------------------------------------------------------------------------

func _weinfest() -> void:
	var root := Node3D.new()
	add_child(root)
	# Rebzeilen am Hang (südlich vom Fest): Laub als Blatt-Karten, Trauben, Pfähle
	var leaf := TreeGen.leaf_material("small", Color(0.62, 0.78, 0.45))
	var q := QuadMesh.new()
	q.size = Vector2(0.75, 0.7)
	var grapes := SphereMesh.new()
	grapes.radius = 0.06
	grapes.height = 0.16
	grapes.radial_segments = 6
	grapes.rings = 4
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.18, 0.06, 0.16)
	gm.roughness = 0.35
	grapes.material = gm
	var leaves: Array[Transform3D] = []
	var bunches: Array[Transform3D] = []
	var post_m := K.col(Color(0.36, 0.28, 0.2), 0.9)
	for r in 22:
		var z := WINE.z + 16.0 + float(r) * 2.2
		var x := WINE.x - 24.0
		var k := 0
		while x < WINE.x + 24.0:
			var y := _y(x, z)
			if k % 9 == 0:
				K.cyl(root, Vector3(x, y + 0.7, z), 0.04, 1.4, post_m, 5)
			for c in 2:
				var h := y + _rng.randf_range(0.65, 1.25)
				var bs := Basis(Vector3.UP, _rng.randf_range(-0.6, 0.6) + float(c) * PI * 0.5)
				leaves.append(Transform3D(bs, Vector3(x + _rng.randf_range(-0.15, 0.15), h, z + _rng.randf_range(-0.12, 0.12))))
			if _rng.randf() < 0.45:
				bunches.append(Transform3D(Basis.IDENTITY, Vector3(x, y + _rng.randf_range(0.5, 0.75), z + _rng.randf_range(-0.2, 0.2))))
			x += 0.38
			k += 1
		_obst_row(Vector2(WINE.x, z), 24.0)
	_multi(root, q, leaf, leaves)
	_multi(root, grapes, null, bunches)
	_no_grass(Vector2(WINE.x, WINE.z + 39.0), Vector2(25.0, 25.0))
	# Weinstand + Fässer + Stehtische
	var stand := _booth(Vector3(WINE.x, _y(WINE.x, WINE.z - 2.0), WINE.z - 2.0), PI, 4.2, "Weinstand Rebenglück", "Schoppen 3,50 € · Federweißer", Color(0.45, 0.06, 0.12))
	_person(stand, "Female_Adult", Vector3(-0.8, 0, 0.2), Vector3(0, 0, 1), "idle_waiting_01")
	_person(stand, "Male_Adult", Vector3(0.9, 0, 0.2), Vector3(0, 0, 1), "gestic_talk_neutral_01")
	for i in 3:
		K.model(root, "wooden_barrels_01", Vector3(WINE.x + 4.0 + i * 1.6, _y(WINE.x + 4.0, WINE.z - 2.5), WINE.z - 2.5), float(i) * 40.0)
	_obst(Vector2(WINE.x + 5.5, WINE.z - 2.5), 2.2)
	# Stehtische mit Stretch-Husse: weißer Stoff, in der Taille mit einer
	# weinroten Schleife gebunden, darauf Weingläser
	var cloth := K.col(Color(0.93, 0.92, 0.88), 0.85)
	var husse := lathe(PackedVector2Array([
		Vector2(0.0, 1.105), Vector2(0.38, 1.105), Vector2(0.405, 1.095), Vector2(0.41, 1.07),
		Vector2(0.39, 1.02), Vector2(0.31, 0.9), Vector2(0.19, 0.74), Vector2(0.115, 0.62),
		Vector2(0.1, 0.57), Vector2(0.115, 0.52), Vector2(0.17, 0.4), Vector2(0.25, 0.22),
		Vector2(0.3, 0.06), Vector2(0.31, 0.0)]), 24)
	var bow := TorusMesh.new()
	bow.inner_radius = 0.095
	bow.outer_radius = 0.125
	bow.rings = 16
	bow.ring_segments = 6
	var glass_m := CylinderMesh.new()
	glass_m.top_radius = 0.035
	glass_m.bottom_radius = 0.028
	glass_m.height = 0.1
	glass_m.radial_segments = 10
	var stem_m := CylinderMesh.new()
	stem_m.top_radius = 0.004
	stem_m.bottom_radius = 0.03
	stem_m.height = 0.09
	stem_m.radial_segments = 8
	var wine_m := CylinderMesh.new()
	wine_m.top_radius = 0.03
	wine_m.bottom_radius = 0.026
	wine_m.height = 0.045
	wine_m.radial_segments = 10
	var tables: Array[Transform3D] = []
	var bows: Array[Transform3D] = []
	var glasses: Array[Transform3D] = []
	var stems: Array[Transform3D] = []
	var wines: Array[Transform3D] = []
	var whites: Array[Transform3D] = []
	for i in 6:
		var p := Vector2(WINE.x - 9.0 + float(i % 3) * 6.0, WINE.z - 9.0 - floorf(i / 3.0) * 4.5)
		var y := _y(p.x, p.y)
		tables.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU), Vector3(p.x, y, p.y)))
		bows.append(Transform3D(Basis(), Vector3(p.x, y + 0.57, p.y)))
		for g in 1 + _rng.randi() % 3:
			var ga := _rng.randf() * TAU
			var gp := Vector3(p.x + cos(ga) * 0.22, y + 1.105, p.y + sin(ga) * 0.22)
			stems.append(Transform3D(Basis(), gp + Vector3(0, 0.045, 0)))
			glasses.append(Transform3D(Basis(), gp + Vector3(0, 0.14, 0)))
			# Pfalz: halb Rotwein, halb Riesling
			var wt := Transform3D(Basis(), gp + Vector3(0, 0.115, 0))
			if _rng.randf() < 0.5:
				wines.append(wt)
			else:
				whites.append(wt)
		_obst(p, 0.45)
	_multi(root, husse, cloth, tables)
	_multi(root, bow, K.col(Color(0.42, 0.04, 0.1), 0.6), bows)
	_multi(root, stem_m, K.drink_glass(), stems)
	_multi(root, glass_m, K.drink_glass(), glasses)
	_multi(root, wine_m, K.col(Color(0.55, 0.06, 0.12), 0.08), wines)
	_multi(root, wine_m, K.col(Color(0.88, 0.8, 0.45), 0.08), whites)
	Bunting.build(root, Vector3(WINE.x - 12.0, _y(WINE.x - 12.0, WINE.z - 7.0) + 3.2, WINE.z - 7.0), Vector3(WINE.x + 12.0, _y(WINE.x + 12.0, WINE.z - 7.0) + 3.2, WINE.z - 7.0), 0.8, "wein", true)
	var sign_at := Vector3(WINE.x - 14.0, _y(WINE.x - 14.0, WINE.z - 16.0), WINE.z - 16.0)
	K.sign_board(root, sign_at, PI, "Weinfest am Pinkelberg", Vector2(2.8, 0.7), Color(0.4, 0.05, 0.1), Color(1, 0.92, 0.75), 80)


## Drehkörper aus einem Profil (x = Radius, y = Höhe, von oben nach unten),
## mit weichen Normalen: Hussen, Vasen, Fässer.
static func lathe(profile: PackedVector2Array, segs: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := profile.size()
	for j in n - 1:
		var a := profile[j]
		var b := profile[j + 1]
		for i in segs:
			var t0 := TAU * float(i) / float(segs)
			var t1 := TAU * float(i + 1) / float(segs)
			var c0 := Vector3(cos(t0), 0, sin(t0))
			var c1 := Vector3(cos(t1), 0, sin(t1))
			var v00 := c0 * a.x + Vector3(0, a.y, 0)
			var v01 := c1 * a.x + Vector3(0, a.y, 0)
			var v10 := c0 * b.x + Vector3(0, b.y, 0)
			var v11 := c1 * b.x + Vector3(0, b.y, 0)
			var u0 := float(i) / float(segs)
			var u1 := float(i + 1) / float(segs)
			# Godot: Vorderseite im Uhrzeigersinn (von außen gesehen)
			for v: Array in [[v00, u0, a.y], [v11, u1, b.y], [v01, u1, a.y], [v00, u0, a.y], [v10, u0, b.y], [v11, u1, b.y]]:
				st.set_uv(Vector2(float(v[1]), 1.0 - float(v[2])))
				st.add_vertex(v[0])
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _obst_row(c: Vector2, half_len: float) -> void:
	var x := c.x - half_len
	while x <= c.x + half_len:
		_obst(Vector2(x, c.y), 0.35)
		x += 0.6


func _multi(parent: Node3D, mesh: Mesh, mat: Material, xf: Array[Transform3D]) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	if mat != null:
		mmi.material_override = mat
	mmi.visibility_range_end = 220.0
	parent.add_child(mmi)


# --------------------------------------------------------------------------
# Bauernhof mit Hoffest
# --------------------------------------------------------------------------

func _bauernhof() -> void:
	var root := Node3D.new()
	add_child(root)
	var plaster := K.tex("plastered_wall_02", 0.4, Color(0.95, 0.92, 0.85))
	var roof := K.tex("clay_roof_tiles_02", 0.5)
	K.house(root, FARM + Vector3(-12, 0, -10), 0.0, Vector3(11, 5.5, 9), plaster, roof, _rng, true, "")
	_obst_box(Vector2(FARM.x - 12, FARM.z - 10), Vector2(5.8, 4.8))
	var barn_wall := K.tex("wood_planks_grey", 0.35, Color(0.55, 0.3, 0.2))
	K.house(root, FARM + Vector3(12, 0, -8), -PI * 0.5, Vector3(14, 6.5, 11), barn_wall, K.tex("corrugated_iron", 0.4, Color(0.6, 0.6, 0.6)), _rng, false, "")
	_obst_box(Vector2(FARM.x + 12, FARM.z - 8), Vector2(5.8, 7.3))
	K.label(root, "HOF SCHMITTKE · seit 1897", FARM + Vector3(6.4, 5.0, -8), 90, Color(0.95, 0.92, 0.8), -PI * 0.5, 10)
	# Traktor
	var trac := Node3D.new()
	root.add_child(trac)
	trac.position = FARM + Vector3(2, 0, 4)
	trac.rotation.y = 0.5
	var green := K.col(Color(0.12, 0.38, 0.14), 0.4, 0.3)
	var tyre := K.col(Color(0.05, 0.05, 0.05), 0.9)
	K.box(trac, Vector3(0, 1.1, 0.6), Vector3(1.0, 0.8, 2.2), green)
	K.box(trac, Vector3(0, 1.9, -0.6), Vector3(1.5, 1.4, 1.3), K.glass())
	K.box(trac, Vector3(0, 2.62, -0.6), Vector3(1.6, 0.06, 1.4), green)
	for sx: float in [-0.95, 0.95]:
		var rear := K.cyl(trac, Vector3(sx, 0.8, -0.7), 0.8, 0.5, tyre, 20)
		rear.rotation.z = PI * 0.5
		var front := K.cyl(trac, Vector3(sx * 0.8, 0.45, 1.3), 0.45, 0.32, tyre, 16)
		front.rotation.z = PI * 0.5
	K.cyl(trac, Vector3(0.35, 2.0, 1.4), 0.05, 1.4, K.col(Color(0.15, 0.15, 0.15), 0.5, 0.8), 8)
	_obst(Vector2(trac.position.x, trac.position.z), 1.8)
	# Strohballen (rund) + Silo-Ballen (weiß in Folie)
	var straw := K.tex("farm_soil", 0.8, Color(1.6, 1.4, 0.75))
	var silage := K.col(Color(0.92, 0.93, 0.9), 0.25)
	for i in 7:
		var p := FARM + Vector3(18.0 + float(i % 4) * 1.7, 0.75, 8.0 + floorf(i / 4.0) * 1.9)
		var b := K.cyl(root, p, 0.75, 1.25, straw if i < 4 else silage, 18)
		b.rotation.x = PI * 0.5
		_obst(Vector2(p.x, p.z), 0.8)
	var top_bale := K.cyl(root, FARM + Vector3(19.7, 2.05, 8.9), 0.75, 1.25, straw, 18)
	top_bale.rotation.x = PI * 0.5
	# Misthaufen (mit Fliegen-Summen)
	var dung := MeshInstance3D.new()
	var dm := SphereMesh.new()
	dm.radius = 2.4
	dm.height = 1.8
	dung.mesh = dm
	dung.material_override = K.tex("brown_mud_leaves_01", 0.6, Color(0.55, 0.42, 0.3))
	dung.position = FARM + Vector3(14, -0.2, 14)
	dung.scale = Vector3(1.4, 1.0, 1.0)
	root.add_child(dung)
	_obst(Vector2(dung.position.x, dung.position.z), 2.8)
	# Zaun um die Weide
	var post := K.col(Color(0.4, 0.3, 0.2), 0.9)
	for i in 14:
		var p := FARM + Vector3(-24.0 + float(i) * 3.0, 0, 22.0)
		K.cyl(root, p + Vector3(0, 0.6, 0), 0.06, 1.2, post, 6)
		if i < 13:
			for h: float in [0.5, 1.0]:
				K.box(root, p + Vector3(1.5, h, 0), Vector3(3.0, 0.08, 0.05), post)
		_obst(Vector2(p.x, p.z), 0.12)
	# Hoffest: Biertische, Wimpel, Grill, Leute
	for i in 4:
		var p := FARM + Vector3(-5.0 + float(i % 2) * 5.0, 0, 12.0 + floorf(i / 2.0) * 4.0)
		K.model(root, "wooden_picnic_table", p, 90.0)
		_obst(Vector2(p.x, p.z), 1.3)
		for k in 2:
			_person(root, "Male_Adult" if (i + k) % 2 == 0 else "Female_Adult", p + Vector3(-0.9 + k * 1.8, 0, 0.6), Vector3(0, 0, -1), ["drink_drinking", "gestic_laugh_low", "gestic_talk_neutral_01", "gestic_listen_neutral_01"][(i * 2 + k) % 4])
	Bunting.build(root, FARM + Vector3(-6.5, 3.6, -5.5), FARM + Vector3(5.5, 3.6, -3.0), 0.8, "bunt", true)
	Bunting.build(root, FARM + Vector3(-6.5, 3.4, 20.0), FARM + Vector3(5.5, 3.4, 20.0), 0.7, "bunt", true)
	var grill := FARM + Vector3(-9.0, 0, 15.0)
	K.box(root, grill + Vector3(0, 0.85, 0), Vector3(1.2, 0.1, 0.5), K.col(Color(0.06, 0.06, 0.06), 0.6, 0.6))
	for sx: float in [-0.5, 0.5]:
		K.cyl(root, grill + Vector3(sx, 0.4, 0), 0.03, 0.8, K.col(Color(0.1, 0.1, 0.1)), 6)
	root.add_child(_smoke(grill + Vector3(0, 1.0, 0)))
	_obst(Vector2(grill.x, grill.z), 0.7)
	_person(root, "Gardener_Male", grill + Vector3(0, 0, -0.8), Vector3(0, 0, 1), "work_mid")
	_person(root, "Wood_Male", FARM + Vector3(3.5, 0, 8.0), Vector3(-1, 0, 0.5), "gestic_talk_neutral_01")
	K.sign_board(root, FARM + Vector3(26.0, 0, 6.0), -PI * 0.5, "Hoffest! Frische Milch · Eier · Bier", Vector2(2.8, 0.7), Color(0.2, 0.35, 0.15), Color(1, 0.97, 0.85), 70)
	var farm_snd := AudioStreamPlayer3D.new()
	farm_snd.stream = Audio.loop_stream("farm")
	farm_snd.bus = &"SFX"
	farm_snd.unit_size = 12.0
	farm_snd.max_distance = 110.0
	farm_snd.volume_db = -8.0
	farm_snd.position = FARM + Vector3(12, 2, -8)
	add_child(farm_snd)
	if farm_snd.stream != null:
		farm_snd.play()


func _obst_box(c: Vector2, half: Vector2) -> void:
	var r := minf(half.x, half.y)
	var long_x := half.x >= half.y
	var seg := maxf(half.x, half.y) - r
	var n := maxi(1, int(ceil(seg / r)) + 1)
	for i in n:
		var t := -seg + 2.0 * seg * float(i) / maxf(n - 1, 1)
		_obst(c + (Vector2(t, 0) if long_x else Vector2(0, t)), r + 0.1)
	env.ow.grass.rects.append(Rect2(c - half, half * 2.0))


## Tiere im Stall: ab und zu muht/grunzt/gackert es (Aufnahmen, CC BY 4.0).
func _animals(delta: float) -> void:
	_animal_t -= delta
	if _animal_t > 0.0:
		return
	_animal_t = _rng.randf_range(4.0, 11.0)
	var cam := get_viewport().get_camera_3d()
	if cam == null or cam.global_position.distance_to(FARM) > 90.0:
		return
	var id: String = ["pig", "sheep", "chicken_0", "duck_0", "horse_0", "chicken_0"][_rng.randi() % 6]
	if not Audio.has_sound(id):
		return
	var at := FARM + Vector3(12 + _rng.randf_range(-5, 5), 1.5, -8 + _rng.randf_range(-4, 4))
	Audio.play_at(id, at, self, _rng.randf_range(-12.0, -5.0), 0.08, 9.0, 90.0)
