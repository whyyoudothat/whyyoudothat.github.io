class_name Sites3D
extends Node3D
## Die Orte der offenen Welt in 3D: Dorfplatz, Baustelle, Festival, Stadion,
## Rastplatz und Yachthafen. Gesperrte Orte haben ein Schild mit dem Preis.

const K = preload("res://scripts/world3d/open/build_kit.gd")

var world: World
var env: FestivalEnv
var _rng := RandomNumberGenerator.new()
var _locked_signs: Dictionary = {}  ## Gebiet-Index -> Node3D
var _traffic: Array = []  ## [Node3D, Fahrspur-Punkte, Position, Tempo]
var _traffic_path: PackedVector2Array
## Für die Yacht / das Finale
var yacht: Node3D
var brewer_spot := Vector3(-276.0, 3.0, -312.0)
var _bell_t: float = 20.0
var _bell_strikes: int = 0

const STADIUM_C := Vector3(-190, 0, 192)
const STAND_RX := 38.0
const STAND_RZ := 26.0
const STAND_STEPS := 14
const STAND_STEP_R := 0.02  ## pro Stufe 0,8 m nach außen


## Vor dem Gelände: Böden in die Maske malen (Schotter, Matsch …).
static func paint(td: TerrainData) -> void:
	# Dorfplatz (Pflaster liegt als eigenes Mesh drauf)
	td.paint_rect(Vector2(-110, -68), Vector2(28, 21), 0.0, 1.5, 1, 1.0)
	# Baustelle: Schotter + Matsch
	td.paint_rect(Vector2(152, -122), Vector2(33, 27), 0.0, 4.0, 1, 0.95)
	for p: Vector2 in [Vector2(132, -128), Vector2(160, -112), Vector2(172, -138), Vector2(140, -145)]:
		td.paint_disc(p, 6.0, 5.0, 0, 0.9)
	# Festival: zertrampelter Matsch vor der Bühne, Wege
	td.paint_rect(Vector2(191, 160), Vector2(30, 15), 0.0, 8.0, 0, 0.95)
	td.paint_rect(Vector2(191, 137), Vector2(24, 4), 0.0, 3.0, 0, 0.8)
	td.paint_disc(Vector2(168, 146), 6.0, 5.0, 0, 0.9)
	# Stadion: Vorplatz
	td.paint_rect(Vector2(-190, 136), Vector2(44, 17), 0.0, 2.0, 1, 1.0)
	td.paint_rect(Vector2(-190, 195), Vector2(64, 48), 0.0, 2.0, 1, 1.0)
	# Rastplatz
	td.paint_rect(Vector2(312, -255), Vector2(30, 22), 0.0, 2.0, 1, 1.0)
	# Hafen: Kai
	td.paint_rect(Vector2(-280, -279), Vector2(66, 19), 0.0, 2.0, 1, 1.0)


func build(p_env: FestivalEnv, p_world: World) -> void:
	EasterEggs.clear()
	env = p_env
	world = p_world
	_rng.seed = 2024
	_dorf()
	_baustelle()
	_festival()
	_stadion()
	_rastplatz()
	_hafen()
	_signposts()
	_secrets()
	_locked()
	_optimize(self)
	world.site_opened.connect(_on_site_opened)


func _process(delta: float) -> void:
	_ring_bell(delta)
	for car: Array in _traffic:
		var node: Node3D = car[0]
		var lane: float = car[1]
		var t: float = car[2] + delta * float(car[3])
		var n := _traffic_path.size()
		if t >= n - 1:
			t = 0.0
		car[2] = t
		var i := int(t)
		var a := _traffic_path[i]
		var b := _traffic_path[mini(i + 1, n - 1)]
		var p := a.lerp(b, t - i)
		var dir := (b - a).normalized()
		var side := Vector2(-dir.y, dir.x)
		if lane < 0.0:
			dir = -dir
		var q := p + side * lane
		node.position = Vector3(q.x, 0.02, q.y)
		node.rotation.y = atan2(dir.x, dir.y)


func _obst(p: Vector2, r: float) -> void:
	env.obstacles.append([p, r])


## Rechteckiges Hindernis als Kette von Kreisen (für die Spielerkollision).
func _obst_rect(c: Vector2, half: Vector2, rot: float = 0.0) -> void:
	var r := minf(half.x, half.y)
	var axis := Vector2(cos(-rot), sin(-rot)) if half.x >= half.y else Vector2(-sin(-rot), cos(-rot))
	var seg_len := maxf(half.x, half.y) - r
	var n := maxi(1, int(ceil(seg_len / r)) + 1)
	for i in n:
		var t := -seg_len + 2.0 * seg_len * float(i) / maxf(n - 1, 1)
		_obst(c + axis * t, r + 0.05)
	env.ow.grass.rects.append(Rect2(c - half, half * 2.0))


# --------------------------------------------------------------------------
# Dorfplatz Unterpinkelbach
# --------------------------------------------------------------------------

func _dorf() -> void:
	var root := Node3D.new()
	add_child(root)
	# Kopfsteinpflaster
	var cobble := K.tex("cobblestone_floor_01", 0.35, Color(0.85, 0.83, 0.8))
	var pad := K.box(root, Vector3(-110, 0.0, -68), Vector3(56, 0.06, 42), cobble, 0.0, false)
	pad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var plaster := [Color(0.93, 0.9, 0.82), Color(0.95, 0.87, 0.72), Color(0.86, 0.9, 0.88), Color(0.96, 0.93, 0.9), Color(0.9, 0.8, 0.72), Color(0.84, 0.86, 0.9)]
	var roofs := [K.tex("clay_roof_tiles_02", 0.5), K.tex("clay_roof_tiles_02", 0.5, Color(0.75, 0.6, 0.55)), K.tex("grey_roof_tiles", 0.5)]
	var shops := ["Bäckerei Krümel", "Metzgerei Wurst-Willi", "Gasthaus Zum Durchmarsch", "Apotheke", "", "Rathaus", "Frisör Haarscharf", "", "Sparkasse", ""]
	var si := 0
	# Häuserzeilen: [Mitte x, Mitte z, Drehung, Breite, Tiefe]
	var rows: Array = [
		[-133.0, -99.0, 0.0], [-121.0, -99.0, 0.0], [-97.0, -99.0, 0.0], [-85.0, -100.0, 0.0],
		[-149.0, -88.0, PI / 2.0], [-149.0, -55.0, PI / 2.0],
		[-72.0, -92.0, -PI / 2.0], [-72.0, -48.0, -PI / 2.0],
		[-134.0, -37.0, PI], [-118.0, -36.0, PI], [-101.0, -37.0, PI],
	]
	for r: Array in rows:
		var w := _rng.randf_range(9.0, 12.0)
		var dpt := _rng.randf_range(8.5, 10.0)
		var wall := K.tex("plastered_wall_02", 0.45, plaster[_rng.randi() % plaster.size()])
		var fach := _rng.randf() < 0.3
		var shop_name: String = shops[si % shops.size()]
		si += 1
		var h := _rng.randf_range(5.6, 6.4)
		K.house(root, Vector3(r[0], 0, r[1]), r[2], Vector3(w, h, dpt), wall, roofs[_rng.randi() % roofs.size()], _rng, fach, shop_name)
		var half := Vector2(w, dpt) * 0.5 + Vector2(0.2, 0.2)
		if absf(float(r[2])) > 1.0 and absf(float(r[2])) < 2.0:
			half = Vector2(half.y, half.x)
		_obst_rect(Vector2(r[0], r[1]), half)
	# Kirche mit Turm
	_church(root, Vector3(-152, 0, -118))
	# Brunnen mit Gummiente (Geheimnis!)
	_fountain(root, Vector3(-122, 0, -62))
	# Maibaum
	_maypole(root, Vector3(-95, 0, -56))
	# Marktstände
	for p: Vector3 in [Vector3(-104, 0, -51), Vector3(-114, 0, -50)]:
		_market_stall(root, p)
	# Bänke, Laternen, Autos
	for p: Array in [[Vector3(-128, 0, -50), 0.0], [Vector3(-90, 0, -70), -90.0], [Vector3(-131, 0, -76), 90.0]]:
		K.model(root, "painted_wooden_bench", p[0], p[1])
		_obst(Vector2(p[0].x, p[0].z), 0.9)
	for p: Vector3 in [Vector3(-136, 0, -86), Vector3(-84, 0, -86), Vector3(-136, 0, -50), Vector3(-84, 0, -50), Vector3(-110, 0, -48)]:
		K.model(root, "street_lamp_02", p, 0.0)
		_obst(Vector2(p.x, p.z), 0.25)
	for p: Array in [[Vector3(-78, 0, -60), 0.0], [Vector3(-78, 0, -78), 180.0], [Vector3(-145, 0, -72), 90.0]]:
		K.model(root, "covered_car", p[0], p[1])
		_obst_rect(Vector2(p[0].x, p[0].z), Vector2(1.0, 2.3), deg_to_rad(p[1]))
	# Gartenzwerg im Vorgarten (Geheimnis!)
	var gnome := K.model(root, "garden_gnome", Vector3(-80.5, 0.0, -42.0), -120.0, 1.0)
	if gnome != null:
		_egg(gnome, "gnome", Vector3(-80.5, 0.3, -42.0))
	# Bushaltestelle
	K.sign_board(root, Vector3(-86, 0, -66), -PI / 2.0, "H  Unterpinkelbach Marktplatz\nLinie 12: Oberkackenheim", Vector2(2.2, 0.9), Color(0.96, 0.82, 0.1), Color(0.05, 0.25, 0.1), 62)
	# Ortsschild an der Hauptstraße
	_town_sign(root, Vector3(-36, 0, -46), -0.6, "Unterpinkelbach", "Landkreis Oberkackenheim")


## Die Kirchenglocke schlägt alle paar Minuten dreimal (weit zu hören).
func _ring_bell(delta: float) -> void:
	_bell_t -= delta
	if _bell_t > 0.0:
		return
	if _bell_strikes <= 0:
		_bell_strikes = 3
	_bell_strikes -= 1
	_bell_t = 1.7 if _bell_strikes > 0 else randf_range(150.0, 240.0)
	var bell := _ground(Vector2(-152.0, -111.5)) + Vector3(0, 18.0, 0)
	Audio.play_at("bell", bell, self, -2.0, 0.0, 30.0, 320.0)


func _church(root: Node3D, at: Vector3) -> void:
	var c := Node3D.new()
	c.position = at
	root.add_child(c)
	var wall := K.tex("plastered_wall_02", 0.4, Color(0.95, 0.93, 0.88))
	var roof := K.tex("grey_roof_tiles", 0.4, Color(0.6, 0.6, 0.62))
	K.house(c, Vector3(0, 0, -6), 0.0, Vector3(11, 9.5, 20), wall, roof, _rng)
	# Turm
	K.box(c, Vector3(0, 11, 6.5), Vector3(5.5, 22, 5.5), wall)
	K.box(c, Vector3(0, 0.6, 6.5), Vector3(5.8, 1.2, 5.8), K.tex("rough_concrete", 0.5))
	var spire := CylinderMesh.new()
	spire.top_radius = 0.05
	spire.bottom_radius = 3.9
	spire.height = 11.0
	spire.radial_segments = 4
	var sp := MeshInstance3D.new()
	sp.mesh = spire
	sp.material_override = K.col(Color(0.24, 0.32, 0.27), 0.5, 0.6)  # Kupfer mit Patina
	sp.position = Vector3(0, 27.5, 6.5)
	sp.rotation.y = PI / 4.0
	c.add_child(sp)
	K.cyl(c, Vector3(0, 33.6, 6.5), 0.04, 1.6, K.col(Color(0.8, 0.65, 0.25), 0.3, 1.0))
	# Uhr
	for side: float in [1.0]:
		var face := K.cyl(c, Vector3(0, 17.5, 6.5 + 2.78), 1.1, 0.06, K.col(Color(0.92, 0.9, 0.85), 0.5), 24)
		face.rotation.x = PI / 2.0
		K.label(c, "XII\n\nVI", Vector3(0, 17.5, 9.32), 60, Color(0.1, 0.1, 0.1))
	_obst_rect(Vector2(at.x, at.z - 6), Vector2(5.8, 10.3))
	_obst_rect(Vector2(at.x, at.z + 6.5), Vector2(3.0, 3.0))


func _fountain(root: Node3D, at: Vector3) -> void:
	var stone := K.tex("rough_concrete", 0.6, Color(0.78, 0.74, 0.68))
	# Achteckiges Becken als hohler Steinrand (innen Wasser statt Vollstein)
	var rim := SurfaceTool.new()
	rim.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ro := 2.6
	var ri := 2.25
	var hgt := 0.8
	for k in 8:
		var a0 := TAU * k / 8.0 + PI / 8.0
		var a1 := TAU * (k + 1) / 8.0 + PI / 8.0
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		var nout := (d0 + d1).normalized()
		_quad(rim, [d0 * ro, d1 * ro, d1 * ro + Vector3(0, hgt, 0), d0 * ro + Vector3(0, hgt, 0)], [nout, nout, nout, nout], nout)
		_quad(rim, [d0 * ri, d1 * ri, d1 * ri + Vector3(0, hgt, 0), d0 * ri + Vector3(0, hgt, 0)], [-nout, -nout, -nout, -nout], -nout)
		var up := Vector3.UP
		_quad(rim, [d0 * ri + up * hgt, d1 * ri + up * hgt, d1 * ro + up * hgt, d0 * ro + up * hgt], [up, up, up, up], up)
	var rmi := MeshInstance3D.new()
	rmi.mesh = rim.commit()
	rmi.material_override = stone
	rmi.position = at
	root.add_child(rmi)
	K.cyl(root, at + Vector3(0, 0.03, 0), ri, 0.06, K.tex("rough_concrete", 0.6, Color(0.42, 0.44, 0.38)), 8).rotation.y = PI / 8.0
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.1, 0.2, 0.2, 0.72)
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wmat.roughness = 0.03
	wmat.metallic = 0.25
	wmat.metallic_specular = 0.8
	var water := K.cyl(root, at + Vector3(0, 0.6, 0), ri, 0.01, wmat, 8)
	water.rotation.y = PI / 8.0
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	K.cyl(root, at + Vector3(0, 1.3, 0), 0.35, 1.8, stone, 8)
	K.cyl(root, at + Vector3(0, 2.25, 0), 0.9, 0.2, stone, 8, 1.1)
	# Wasserstrahl
	var jet := CPUParticles3D.new()
	jet.position = at + Vector3(0, 2.4, 0)
	jet.amount = 80
	jet.lifetime = 0.9
	jet.direction = Vector3.UP
	jet.spread = 12.0
	jet.initial_velocity_min = 2.2
	jet.initial_velocity_max = 2.8
	jet.gravity = Vector3(0, -9.8, 0)
	var dm := SphereMesh.new()
	dm.radius = 0.025
	dm.height = 0.05
	var wm := StandardMaterial3D.new()
	wm.albedo_color = Color(0.8, 0.9, 0.95, 0.6)
	wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wm.roughness = 0.05
	dm.material = wm
	jet.mesh = dm
	root.add_child(jet)
	K.label(root, "Bitte nicht\nreinpinkeln!", at + Vector3(0, 0.45, 2.42), 48, Color(0.15, 0.15, 0.15), 0.0)
	var duck := K.model(root, "rubber_duck_toy", at + Vector3(1.2, 0.64, 0.6), 40.0, 3.0)
	if duck != null:
		_egg(duck, "duck", at + Vector3(1.2, 0.8, 0.6))
	_obst(Vector2(at.x, at.z), 2.8)


func _maypole(root: Node3D, at: Vector3) -> void:
	# Weiß-blau gedrehte Spirale (Shader, damit die Streifen schräg laufen)
	var sh := Shader.new()
	sh.code = """shader_type spatial;
void fragment() {
	float s = step(0.5, fract(UV.x * 2.0 + UV.y * 9.0));
	ALBEDO = mix(vec3(0.93, 0.93, 0.9), vec3(0.12, 0.32, 0.62), s);
	ROUGHNESS = 0.45;
}"""
	var m := ShaderMaterial.new()
	m.shader = sh
	var pole := K.cyl(root, at + Vector3(0, 12.5, 0), 0.22, 25.0, m, 12, 0.12)
	pole.rotation.y = 0.0
	# Kranz und Zunftschilder
	var wreath := TorusMesh.new()
	wreath.inner_radius = 1.1
	wreath.outer_radius = 1.45
	var wi := MeshInstance3D.new()
	wi.mesh = wreath
	wi.material_override = K.col(Color(0.12, 0.25, 0.1), 0.9)
	wi.position = at + Vector3(0, 20.0, 0)
	root.add_child(wi)
	var names := ["Bäcker", "Metzger", "Brauer", "Klo-Putzer"]
	for i in 4:
		var y := 8.0 + i * 2.6
		var a := float(i) * PI / 2.0
		var arm := Node3D.new()
		arm.position = at + Vector3(0, y, 0)
		arm.rotation.y = a
		root.add_child(arm)
		K.box(arm, Vector3(0.9, 0, 0), Vector3(1.6, 0.06, 0.06), K.col(Color(0.3, 0.22, 0.14), 0.8))
		K.box(arm, Vector3(1.4, -0.55, 0), Vector3(0.9, 0.9, 0.04), K.col(Color(0.9, 0.85, 0.7), 0.7))
		var l := K.label(arm, names[i], Vector3(1.4, -0.55, 0.03), 40, Color(0.15, 0.1, 0.08))
		l.double_sided = true
	_obst(Vector2(at.x, at.z), 0.5)


func _market_stall(root: Node3D, at: Vector3) -> void:
	var wood := K.tex("plywood", 0.6, Color(0.8, 0.7, 0.55))
	K.box(root, at + Vector3(0, 0.45, 0), Vector3(3.0, 0.9, 1.2), wood)
	for x: float in [-1.45, 1.45]:
		for z: float in [-0.55, 0.55]:
			K.box(root, at + Vector3(x, 1.2, z), Vector3(0.06, 2.4, 0.06), K.col(Color(0.5, 0.5, 0.5), 0.4, 0.8))
	var stripes := [Color(0.85, 0.15, 0.12), Color(0.95, 0.95, 0.92)]
	for i in 6:
		var b := K.box(root, at + Vector3(-1.25 + i * 0.5, 2.45, 0), Vector3(0.5, 0.05, 1.6), K.col(stripes[i % 2], 0.8))
		b.rotation.x = 0.12
	# Ware: Kisten mit Äpfeln/Gemüse (bunte Kugeln)
	for i in 5:
		var crate := K.box(root, at + Vector3(-1.1 + i * 0.55, 0.98, 0.1), Vector3(0.45, 0.16, 0.35), wood)
		crate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var c: Color = [Color(0.7, 0.1, 0.08), Color(0.9, 0.6, 0.1), Color(0.3, 0.5, 0.1), Color(0.55, 0.3, 0.1), Color(0.85, 0.75, 0.2)][i]
		var s := K.box(root, at + Vector3(-1.1 + i * 0.55, 1.08, 0.1), Vector3(0.4, 0.08, 0.3), K.col(c, 0.5))
		s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_obst_rect(Vector2(at.x, at.z), Vector2(1.6, 0.7))


func _town_sign(root: Node3D, at: Vector3, rot: float, town: String, sub: String) -> void:
	var s := Node3D.new()
	s.position = at
	s.rotation.y = rot
	root.add_child(s)
	var post := K.col(Color(0.55, 0.56, 0.58), 0.4, 0.8)
	for x: float in [-0.7, 0.7]:
		K.box(s, Vector3(x, 1.2, -0.03), Vector3(0.07, 2.4, 0.07), post)
	K.box(s, Vector3(0, 2.0, 0), Vector3(1.9, 0.95, 0.03), K.col(Color(0.98, 0.8, 0.05), 0.5))
	K.box(s, Vector3(0, 2.0, 0.005), Vector3(1.78, 0.83, 0.03), K.col(Color(0.05, 0.05, 0.05), 0.5))
	K.box(s, Vector3(0, 2.0, 0.01), Vector3(1.7, 0.75, 0.03), K.col(Color(0.98, 0.8, 0.05), 0.5))
	K.label(s, town, Vector3(0, 2.1, 0.03), 72, Color(0.05, 0.05, 0.05))
	K.label(s, sub, Vector3(0, 1.82, 0.03), 34, Color(0.05, 0.05, 0.05))


# --------------------------------------------------------------------------
# Baustelle Umgehungsstraße
# --------------------------------------------------------------------------

func _baustelle() -> void:
	var root := Node3D.new()
	add_child(root)
	var yellow := K.col(Color(0.92, 0.66, 0.06), 0.45, 0.3)
	# Bauzaun rundherum (Einfahrt im Westen)
	_bauzaun(root, Vector2(120, -96), Vector2(184, -96), [Vector2(127, -96), Vector2(140, -96)])
	_bauzaun(root, Vector2(184, -96), Vector2(184, -150), [])
	_bauzaun(root, Vector2(184, -150), Vector2(120, -150), [])
	_bauzaun(root, Vector2(120, -150), Vector2(120, -96), [Vector2(120, -112), Vector2(120, -98)])
	# Rohbau
	var concrete := K.tex("rough_concrete", 0.4, Color(0.75, 0.74, 0.72))
	var b := Vector3(160, 0, -138)
	K.box(root, b + Vector3(0, 0.15, 0), Vector3(15, 0.3, 11), concrete)
	for wall: Array in [[Vector3(0, 1.6, -5.3), Vector3(15, 2.9, 0.3)], [Vector3(-7.35, 1.6, 0), Vector3(0.3, 2.9, 11)],
			[Vector3(7.35, 1.6, 0), Vector3(0.3, 2.9, 11)], [Vector3(-4.5, 1.6, 5.3), Vector3(6, 2.9, 0.3)], [Vector3(5.0, 1.6, 5.3), Vector3(5, 2.9, 0.3)],
			[Vector3(0, 3.2, 0), Vector3(15, 0.25, 11)], [Vector3(0, 4.6, -5.3), Vector3(15, 2.6, 0.3)], [Vector3(-7.35, 4.6, -1.5), Vector3(0.3, 2.6, 8)]]:
		K.box(root, b + wall[0], wall[1], concrete)
	var rebar := K.col(Color(0.35, 0.2, 0.12), 0.7, 0.6)
	for i in 14:
		K.box(root, b + Vector3(-6.8 + i * 1.0, 6.4, -5.3), Vector3(0.025, 1.0, 0.025), rebar)
	_scaffold(root, b + Vector3(0, 0, 6.2), 14.0, 6.0)
	_obst_rect(Vector2(b.x, b.z), Vector2(7.6, 5.6))
	# Turmdrehkran
	_crane(root, Vector3(176, 0, -122), yellow)
	# Bagger
	_excavator(root, Vector3(132, 0, -130), 0.6, yellow)
	# Container der Bauleitung (zwei übereinander)
	var cont := K.tex("container_side", 0.35, Color(0.75, 0.8, 0.85))
	for i in 2:
		K.box(root, Vector3(176, 1.3 + i * 2.62, -104), Vector3(6.0, 2.6, 2.45), cont)
	K.box(root, Vector3(176, 3.95, -102.6), Vector3(3.2, 0.25, 0.08), K.col(Color(0.95, 0.95, 0.95), 0.6))
	K.label(root, "BAULEITUNG", Vector3(176, 3.95, -102.55), 70, Color(0.1, 0.2, 0.5))
	_obst_rect(Vector2(176, -104), Vector2(3.1, 1.35))
	# Sand- und Kieshaufen
	_heap(root, Vector3(140, 0, -146), 4.0, 2.2, K.tex("coast_sand_01", 0.5, Color(0.9, 0.82, 0.65)))
	_heap(root, Vector3(129, 0, -142), 3.0, 1.6, K.tex("gravel_road", 0.6))
	# Paletten, Rohre, Absperrungen
	for i in 4:
		K.box(root, Vector3(147 + i * 1.4, 0.07, -100.5), Vector3(1.2, 0.14, 0.8), K.tex("plywood", 0.8, Color(0.75, 0.62, 0.45)))
	var pipe := K.col(Color(0.55, 0.35, 0.2), 0.6)
	for i in 5:
		var p := K.cyl(root, Vector3(165 + i * 0.0, 0.32 + (i % 2) * 0.55, -148 + i * 0.32 - (i % 2) * 0.16), 0.3, 5.0, pipe, 14)
		p.rotation.z = PI / 2.0
	_obst_rect(Vector2(165, -147.4), Vector2(2.6, 1.0))
	for p: Vector3 in [Vector3(124, 0, -101), Vector3(124, 0, -109)]:
		K.model(root, "concrete_road_barrier_02", p, 90.0)
	K.sign_board(root, Vector3(126.5, 0, -94.0), PI, "BAUSTELLE\nBetreten verboten!\nEltern haften für ihre Kinder.\nKinder haften für ihre Eltern.", Vector2(2.2, 1.4), Color(0.95, 0.95, 0.92), Color(0.75, 0.05, 0.05), 46)
	K.model(root, "wooden_ladder", Vector3(152.7, 0, -132.4), 0.0)
	K.model(root, "hand_truck", Vector3(170, 0, -110), 30.0)
	K.model(root, "old_tyre", Vector3(126, 0, -120), 0.0)


func _bauzaun(root: Node3D, a: Vector2, b: Vector2, gaps: Array) -> void:
	var grid := ShaderMaterial.new()
	grid.shader = load("res://shaders/fence_mesh.gdshader")
	var metal := K.col(Color(0.7, 0.71, 0.7), 0.4, 0.85)
	var foot := K.col(Color(0.55, 0.54, 0.5), 0.95)
	var seg_len := a.distance_to(b)
	var dir := (b - a) / seg_len
	var n := int(seg_len / 3.45)
	var rot := atan2(dir.x, dir.y) - PI / 2.0
	for i in n:
		var c := a + dir * (i + 0.5) * 3.45
		var skip := false
		if gaps.size() == 2 and c.distance_to(gaps[0]) + c.distance_to(gaps[1]) < (gaps[0] as Vector2).distance_to(gaps[1]) + 1.0:
			skip = true
		if skip:
			continue
		var panel := Node3D.new()
		panel.position = Vector3(c.x, 0, c.y)
		panel.rotation.y = rot
		root.add_child(panel)
		K.box(panel, Vector3(0, 1.05, 0), Vector3(3.4, 2.0, 0.03), metal).visible = false
		var q := QuadMesh.new()
		q.size = Vector2(3.4, 1.92)
		q.material = grid
		var mi := MeshInstance3D.new()
		mi.mesh = q
		mi.position = Vector3(0, 1.06, 0)
		panel.add_child(mi)
		for x: float in [-1.7, 1.7]:
			K.box(panel, Vector3(x, 1.05, 0), Vector3(0.04, 2.0, 0.04), metal)
			K.box(panel, Vector3(x, 0.08, 0), Vector3(0.22, 0.16, 0.7), foot)
		K.box(panel, Vector3(0, 2.04, 0), Vector3(3.4, 0.04, 0.04), metal)
		K.box(panel, Vector3(0, 0.08, 0), Vector3(3.4, 0.04, 0.04), metal)
		_obst(c, 0.25)
		_obst(c + dir * 1.15, 0.25)
		_obst(c - dir * 1.15, 0.25)


func _scaffold(root: Node3D, at: Vector3, w: float, h: float) -> void:
	var tube := K.col(Color(0.62, 0.63, 0.64), 0.35, 0.9)
	var plank := K.tex("plywood", 0.7, Color(0.7, 0.58, 0.4))
	var x := -w / 2.0
	while x <= w / 2.0 + 0.01:
		for z: float in [-0.35, 0.65]:
			K.box(root, at + Vector3(x, h / 2.0, z), Vector3(0.05, h, 0.05), tube)
		x += 2.5
	for y: float in [2.0, 4.0, 6.0]:
		if y > h:
			continue
		K.box(root, at + Vector3(0, y, 0.15), Vector3(w, 0.05, 0.9), plank)
		K.box(root, at + Vector3(0, y + 1.0, 0.65), Vector3(w, 0.05, 0.05), tube)


func _crane(root: Node3D, at: Vector3, yellow: Material) -> void:
	var h := 32.0
	var s := 1.6
	for cx: float in [-1.0, 1.0]:
		for cz: float in [-1.0, 1.0]:
			K.box(root, at + Vector3(cx * s / 2.0, h / 2.0, cz * s / 2.0), Vector3(0.14, h, 0.14), yellow)
	var y := 0.0
	while y < h:
		for side in 4:
			var a := Node3D.new()
			a.position = at + Vector3(0, y + 1.0, 0)
			a.rotation.y = side * PI / 2.0
			root.add_child(a)
			var brace := K.box(a, Vector3(0, 0, s / 2.0), Vector3(s * 1.35, 0.06, 0.06), yellow, 0.0, false)
			brace.rotation.z = 0.9 if side % 2 == 0 else -0.9
		y += 2.0
	K.box(root, at + Vector3(0, 0.6, 0), Vector3(4, 1.2, 4), K.tex("rough_concrete", 0.5))
	# Ausleger und Gegenausleger
	var jib := Node3D.new()
	jib.position = at + Vector3(0, h, 0)
	jib.rotation.y = -0.7
	root.add_child(jib)
	K.box(jib, Vector3(14, 0.6, 0), Vector3(30, 1.2, 1.2), yellow).material_override = yellow
	K.box(jib, Vector3(-6, 0.6, 0), Vector3(12, 1.0, 1.4), yellow)
	K.box(jib, Vector3(-10, -0.6, 0), Vector3(3, 2.2, 2.2), K.tex("rough_concrete", 0.5))
	K.box(jib, Vector3(0, 3.5, 0), Vector3(0.5, 6, 0.5), yellow)
	K.box(jib, Vector3(1.2, -0.8, 1.1), Vector3(2.0, 2.0, 1.6), K.col(Color(0.92, 0.66, 0.06), 0.4))
	# Seil mit Haken und einem Dixi dran (natürlich)
	K.box(jib, Vector3(20, -9.0, 0), Vector3(0.04, 18, 0.04), K.col(Color(0.1, 0.1, 0.1), 0.5))
	K.box(jib, Vector3(20, -18.3, 0), Vector3(0.3, 0.6, 0.3), K.col(Color(0.8, 0.2, 0.1), 0.5))
	var flying := K.box(jib, Vector3(20, -19.8, 0), Vector3(1.12, 2.2, 1.16), K.col(Color(0.1, 0.29, 0.6), 0.5))
	flying.rotation.y = 0.4
	_obst(Vector2(at.x, at.z), 2.4)


func _excavator(root: Node3D, at: Vector3, rot: float, yellow: Material) -> void:
	var e := Node3D.new()
	e.position = at
	e.rotation.y = rot
	root.add_child(e)
	var dark := K.col(Color(0.12, 0.12, 0.12), 0.8)
	for s: float in [-1.2, 1.2]:
		K.box(e, Vector3(s, 0.45, 0), Vector3(0.7, 0.9, 4.2), dark)
	K.box(e, Vector3(0, 1.15, 0), Vector3(1.4, 0.5, 1.4), dark)
	K.box(e, Vector3(0, 1.85, 0.4), Vector3(2.6, 1.0, 3.0), yellow)
	K.box(e, Vector3(-0.6, 2.9, -0.4), Vector3(1.1, 1.3, 1.3), yellow)
	K.box(e, Vector3(-0.6, 2.95, -0.4), Vector3(1.0, 1.05, 1.32), K.glass())
	var arm := Node3D.new()
	arm.position = Vector3(0.4, 2.2, -1.0)
	arm.rotation.x = 0.55
	e.add_child(arm)
	K.box(arm, Vector3(0, 0, -2.4), Vector3(0.45, 0.6, 5.0), yellow)
	var arm2 := Node3D.new()
	arm2.position = Vector3(0, 0, -4.8)
	arm2.rotation.x = -1.6
	arm.add_child(arm2)
	K.box(arm2, Vector3(0, 0, -1.6), Vector3(0.35, 0.45, 3.4), yellow)
	K.box(arm2, Vector3(0, -0.3, -3.4), Vector3(1.0, 0.8, 0.6), dark)
	_obst(Vector2(at.x, at.z), 2.4)


func _heap(root: Node3D, at: Vector3, r: float, h: float, mat: Material) -> void:
	var c := K.cyl(root, at + Vector3(0, h / 2.0, 0), r, h, mat, 20, 0.3)
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_obst(Vector2(at.x, at.z), r * 0.85)


# --------------------------------------------------------------------------
# Matschrock Open Air
# --------------------------------------------------------------------------

func _festival() -> void:
	var root := Node3D.new()
	add_child(root)
	var truss := K.col(Color(0.75, 0.76, 0.78), 0.3, 0.9)
	var black := K.col(Color(0.05, 0.05, 0.06), 0.7)
	var st := Vector3(191, 0, 186)
	# Bühne: Podest, Traversen, Dach, Boxen, Leinwand
	K.box(root, st + Vector3(0, 0.8, 0), Vector3(20, 1.6, 12), black)
	# Dreigurt-Traversen (Gitter) statt Vollbalken: Stützen und Rahmen unterm Dach
	var tsurf := SurfaceTool.new()
	tsurf.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x: float in [-10.0, 10.0]:
		for z: float in [-6.0, 6.0]:
			_truss(tsurf, st + Vector3(x, 0.0, z), st + Vector3(x, 13.3, z))
	for z: float in [-6.0, 6.0]:
		_truss(tsurf, st + Vector3(-10.4, 13.1, z), st + Vector3(10.4, 13.1, z))
	for x: float in [-10.0, 10.0]:
		_truss(tsurf, st + Vector3(x, 13.1, -6.4), st + Vector3(x, 13.1, 6.4))
	var tmi := MeshInstance3D.new()
	tmi.mesh = tsurf.commit()
	tmi.material_override = truss
	root.add_child(tmi)
	# Bühnenboden aus dunklen Platten, Vorderkante mit Molton
	K.box(root, st + Vector3(0, 1.61, 0), Vector3(19.8, 0.02, 11.8), K.tex("wood_planks_grey", 0.2, Color(0.25, 0.24, 0.23)))
	_band(root, st)
	var roof := K.box(root, st + Vector3(0, 13.6, 0), Vector3(22, 0.3, 13.5), black)
	roof.rotation.x = -0.04
	K.box(root, st + Vector3(0, 7.0, 5.9), Vector3(19.5, 10.8, 0.2), black)
	var screen_mat := ShaderMaterial.new()
	screen_mat.shader = load("res://shaders/stage_screen.gdshader")
	var scr := K.box(root, st + Vector3(0, 7.5, 5.7), Vector3(12, 6, 0.1), screen_mat, 0.0, false)
	scr.rotation.y = 0.0
	var band := K.label(root, "DIE FLITZKACKE", st + Vector3(0, 9.0, 5.6), 300, Color(1.0, 1.0, 1.0), PI, 40)
	band.shaded = false
	band.outline_modulate = Color(0.05, 0.02, 0.1, 0.95)
	var tour := K.label(root, "„Abgeschlossen“-Tour · heute live", st + Vector3(0, 7.5, 5.6), 170, Color(1.0, 1.0, 1.0), PI, 28)
	tour.shaded = false
	tour.outline_modulate = Color(0.05, 0.02, 0.1, 0.95)
	var cone := K.col(Color(0.09, 0.09, 0.1), 0.95)
	var grille := K.col(Color(0.16, 0.16, 0.17), 0.5, 0.6)
	for x: float in [-12.5, 12.5]:
		for i in 3:
			var cy := 1.2 + i * 1.25
			K.box(root, st + Vector3(x, cy, -4.0), Vector3(1.6, 1.2, 1.4), black)
			# Lautsprecher-Membranen und Gitter vorne
			for sx: float in [-0.38, 0.38]:
				var m := K.cyl(root, st + Vector3(x + sx, cy - 0.08, -4.71), 0.3, 0.02, cone, 20, 0.12)
				m.rotation.x = PI / 2.0
				var d := K.cyl(root, st + Vector3(x + sx, cy - 0.08, -4.735), 0.05, 0.03, grille, 12)
				d.rotation.x = PI / 2.0
			var horn := K.box(root, st + Vector3(x, cy + 0.42, -4.71), Vector3(0.9, 0.18, 0.02), grille)
			horn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var banner := K.box(root, st + Vector3(0, 12.2, -6.3), Vector3(18, 1.4, 0.1), K.col(Color(0.55, 0.12, 0.08), 0.7))
	banner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l := K.label(root, "MATSCHROCK OPEN AIR", st + Vector3(0, 12.2, -6.37), 220, Color(0.98, 0.92, 0.75), PI)
	l.outline_size = 0
	# Bühnenlicht
	for x: float in [-8.0, -3.0, 3.0, 8.0]:
		var spot := SpotLight3D.new()
		spot.position = st + Vector3(x, 12.8, -5.5)
		spot.rotation = Vector3(-0.9, PI, 0)
		spot.light_color = [Color(1, 0.3, 0.2), Color(0.3, 0.5, 1), Color(1, 0.8, 0.3), Color(0.6, 0.3, 1)][int(x + 8) % 4]
		spot.light_energy = 6.0
		spot.spot_range = 30.0
		spot.spot_angle = 22.0
		root.add_child(spot)
	_obst_rect(Vector2(st.x, st.z), Vector2(13.5, 7.0))
	# Absperrgitter vor der Bühne
	for i in 12:
		K.box(root, Vector3(181 + i * 1.8, 0.6, 177.5), Vector3(1.7, 1.2, 0.08), truss)
	_obst_rect(Vector2(191, 177.5), Vector2(11, 0.3))
	# FOH-Zelt mit Mischpult (offen, mit Absperrgitter drumherum)
	var foh := Vector3(191, 0, 165)
	for x: float in [-2.0, 2.0]:
		for z: float in [-1.5, 1.5]:
			_rod(root, foh + Vector3(x, 0, z), foh + Vector3(x, 2.6, z), 0.035, truss)
	var canopy := K.box(root, foh + Vector3(0, 2.68, 0), Vector3(4.4, 0.12, 3.4), black)
	canopy.rotation.x = 0.04
	K.box(root, foh + Vector3(0, 0.15, 0), Vector3(4.0, 0.3, 3.0), black)
	var desk := K.box(root, foh + Vector3(0, 0.95, 0.4), Vector3(2.4, 0.08, 0.9), K.col(Color(0.12, 0.12, 0.13), 0.4, 0.5))
	desk.rotation.x = 0.18
	K.box(root, foh + Vector3(0, 0.6, 0.45), Vector3(2.3, 0.6, 0.7), black)
	var faders := K.box(root, foh + Vector3(0, 1.0, 0.4), Vector3(2.2, 0.02, 0.75), K.col(Color(0.35, 0.36, 0.4), 0.3, 0.8))
	faders.rotation.x = 0.18
	var fx := K.box(root, foh + Vector3(-1.5, 1.05, 0.1), Vector3(0.5, 0.55, 0.4), black)
	fx.rotation.y = 0.3
	for i in 9:
		K.box(root, foh + Vector3(-2.2 + i * 0.55, 0.55, -1.9), Vector3(0.5, 1.1, 0.06), truss)
	_obst_rect(Vector2(foh.x, foh.z), Vector2(2.3, 2.0))
	# Bierwagen links und rechts
	for p: Vector3 in [Vector3(162, 0, 162), Vector3(220, 0, 162)]:
		_beer_truck(root, p, PI / 2.0 if p.x < 190.0 else -PI / 2.0)
	# Fahnen
	var flag_cols := [Color(0.8, 0.1, 0.1), Color(0.1, 0.3, 0.8), Color(0.95, 0.75, 0.1), Color(0.1, 0.6, 0.25), Color(0.95, 0.95, 0.95)]
	for i in 10:
		var p := Vector3(168 + i * 4.8, 0, 172 + sin(i) * 1.5)
		K.box(root, p + Vector3(0, 3.0, 0), Vector3(0.05, 6.0, 0.05), truss)
		var f := K.box(root, p + Vector3(0.5, 5.4, 0), Vector3(1.0, 0.65, 0.01), K.col(flag_cols[i % flag_cols.size()], 0.8), 0.0, false)
		f.rotation.y = 0.3 * sin(i * 1.7)
	# Zeltplatz
	var tent_cols := [Color(0.2, 0.45, 0.25), Color(0.8, 0.35, 0.1), Color(0.15, 0.3, 0.6), Color(0.7, 0.7, 0.2), Color(0.6, 0.15, 0.15)]
	for i in 34:
		var p := Vector3(160 + (i % 9) * 7.0 + _rng.randf_range(-1.5, 1.5), 0, 104 + floorf(i / 9.0) * 6.0 + _rng.randf_range(-1.0, 1.0))
		var dome := SphereMesh.new()
		dome.radius = 1.2
		dome.height = 1.2
		dome.is_hemisphere = true
		dome.radial_segments = 10
		dome.rings = 4
		var mi := MeshInstance3D.new()
		mi.mesh = dome
		mi.material_override = K.col(tent_cols[i % tent_cols.size()], 0.75)
		mi.position = p
		mi.scale = Vector3(1.0, 0.9, 1.3)
		root.add_child(mi)
		_obst(Vector2(p.x, p.z), 1.3)
	# Eingang
	_arch(root, Vector3(170, 0, 146), PI / 2.0, "MATSCHROCK", truss)


## Dreigurt-Traverse von a nach b in einen SurfaceTool (Gurte + Zickzack-Diagonalen).
func _truss(st: SurfaceTool, a: Vector3, b: Vector3) -> void:
	var d := b - a
	var len_ab := d.length()
	var dir := d / len_ab
	var u := dir.cross(Vector3.UP if absf(dir.y) < 0.9 else Vector3.RIGHT).normalized()
	var v := dir.cross(u).normalized()
	var r := 0.17
	var corner: Array[Vector3] = []
	for k in 3:
		var ang := TAU * k / 3.0
		corner.append(u * cos(ang) * r + v * sin(ang) * r)
	for k in 3:
		_tube(st, a + corner[k], b + corner[k], 0.024)
	var steps := maxi(1, int(len_ab / 0.5))
	for j in steps:
		var p0 := a + d * (float(j) / steps)
		var p1 := a + d * (float(j + 1) / steps)
		for k in 3:
			var c0: Vector3 = corner[k]
			var c1: Vector3 = corner[(k + 1) % 3]
			if j % 2 == 0:
				_tube(st, p0 + c0, p1 + c1, 0.012)
			else:
				_tube(st, p0 + c1, p1 + c0, 0.012)


## Sechseckiges Rohr von a nach b in einen SurfaceTool.
func _tube(st: SurfaceTool, a: Vector3, b: Vector3, r: float) -> void:
	var d := (b - a).normalized()
	var u := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	var v := d.cross(u).normalized()
	for k in 6:
		var a0 := TAU * k / 6.0
		var a1 := TAU * (k + 1) / 6.0
		var n0 := u * cos(a0) + v * sin(a0)
		var n1 := u * cos(a1) + v * sin(a1)
		_quad(st, [a + n0 * r, a + n1 * r, b + n1 * r, b + n0 * r], [n0, n1, n1, n0], (n0 + n1).normalized())


## Die Band auf der Matschrock-Bühne: Schlagzeug auf Podest, Verstärker, Gitarren
## auf Ständern, Mikrofon. Sänger heizt ein, Schlagzeuger sitzt, die anderen trinken.
func _band(root: Node3D, st: Vector3) -> void:
	var y0 := st.y + 1.62
	var black := K.col(Color(0.04, 0.04, 0.045), 0.6)
	var chrome := K.col(Color(0.8, 0.8, 0.82), 0.2, 1.0)
	var brass := K.col(Color(0.78, 0.62, 0.3), 0.3, 1.0)
	var shell := K.col(Color(0.45, 0.05, 0.06), 0.25, 0.3)
	var head := K.col(Color(0.92, 0.9, 0.84), 0.6)
	# Schlagzeug-Podest
	var riser := st + Vector3(0, 0, 2.8)
	K.box(root, Vector3(riser.x, y0 + 0.2, riser.z), Vector3(3.4, 0.4, 2.6), black)
	var dy := y0 + 0.4
	# Bassdrum (liegt, Fell zum Publikum)
	var kick := K.cyl(root, Vector3(riser.x, dy + 0.28, riser.z - 0.5), 0.28, 0.42, shell, 24)
	kick.rotation.x = PI / 2.0
	var kf := K.cyl(root, Vector3(riser.x, dy + 0.28, riser.z - 0.715), 0.27, 0.01, head, 24)
	kf.rotation.x = PI / 2.0
	var logo := K.label(root, "KB", Vector3(riser.x, dy + 0.28, riser.z - 0.725), 60, Color(0.4, 0.05, 0.05), PI)
	logo.outline_size = 0
	# Toms, Snare, Standtom
	for t: Array in [[Vector3(-0.2, 0.68, -0.45), 0.14, 0.18, 0.25], [Vector3(0.2, 0.68, -0.45), 0.15, 0.2, -0.25],
			[Vector3(-0.45, 0.55, -0.2), 0.18, 0.14, 0.0], [Vector3(0.55, 0.3, -0.15), 0.2, 0.4, 0.0]]:
		var off: Vector3 = t[0]
		var dr := K.cyl(root, Vector3(riser.x, dy, riser.z) + off, float(t[1]), float(t[2]), shell, 20)
		dr.rotation.z = float(t[3])
		dr.rotation.x = -0.25 if off.y > 0.6 else 0.0
		K.cyl(root, Vector3(riser.x, dy, riser.z) + off + Vector3(0, float(t[2]) * 0.5 + 0.004, 0), float(t[1]) * 0.98, 0.006, head, 20).rotation = dr.rotation
	# Becken auf Ständern
	for c: Array in [[Vector3(-0.8, 1.05, -0.45), 0.22], [Vector3(0.75, 1.15, -0.5), 0.25], [Vector3(-0.75, 0.9, 0.05), 0.17]]:
		var cp: Vector3 = Vector3(riser.x, dy, riser.z) + (c[0] as Vector3)
		_rod(root, Vector3(cp.x, dy, cp.z), cp, 0.012, chrome)
		var cym := K.cyl(root, cp, float(c[1]), 0.008, brass, 24, float(c[1]) * 0.12)
		cym.rotation.x = 0.12
	# Hocker
	K.cyl(root, Vector3(riser.x, dy + 0.25, riser.z + 0.25), 0.03, 0.5, chrome, 8)
	K.cyl(root, Vector3(riser.x, dy + 0.52, riser.z + 0.25), 0.18, 0.08, black, 16)
	# Verstärker (Kopf + Box) links und rechts, mit Stoffbespannung
	var cloth := K.col(Color(0.12, 0.11, 0.1), 0.95)
	for sx: float in [-1.0, 1.0]:
		var ap := st + Vector3(sx * 4.2, 0, 1.6)
		K.box(root, Vector3(ap.x, y0 + 0.4, ap.z), Vector3(0.78, 0.8, 0.38), black)
		K.box(root, Vector3(ap.x, y0 + 0.4, ap.z - 0.195), Vector3(0.68, 0.7, 0.01), cloth)
		K.box(root, Vector3(ap.x, y0 + 0.92, ap.z), Vector3(0.78, 0.24, 0.3), black)
		var knobs := K.box(root, Vector3(ap.x, y0 + 0.95, ap.z - 0.155), Vector3(0.66, 0.06, 0.01), brass)
		knobs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Gitarre auf Ständer daneben
		_guitar(root, Vector3(ap.x - sx * 0.9, y0, ap.z - 0.3), Color(0.55, 0.12, 0.05) if sx < 0.0 else Color(0.08, 0.08, 0.08), chrome)
	# Mikrofonständer vorne
	var mic := st + Vector3(0, 0, -3.6)
	_rod(root, Vector3(mic.x, y0, mic.z), Vector3(mic.x, y0 + 1.5, mic.z), 0.012, black)
	_rod(root, Vector3(mic.x, y0 + 1.5, mic.z), Vector3(mic.x, y0 + 1.6, mic.z - 0.18), 0.01, black)
	K.cyl(root, Vector3(mic.x, y0 + 1.62, mic.z - 0.2), 0.025, 0.06, chrome, 10)
	K.cyl(root, Vector3(mic.x, y0 + 0.01, mic.z), 0.16, 0.02, black, 16)
	# Monitorboxen (Keile) an der Bühnenkante
	for x: float in [-1.4, 1.4]:
		var wedge := K.box(root, st + Vector3(x, 0, -4.9) + Vector3(0, y0 + 0.2, 0), Vector3(0.7, 0.36, 0.45), black)
		wedge.rotation.x = 0.45
	# Kabel quer über die Bühne
	_rod(root, Vector3(mic.x, y0 + 0.01, mic.z), Vector3(st.x - 4.0, y0 + 0.01, st.z + 1.4), 0.008, black)
	if not Human3D.has_people():
		return
	var pool: Array[String] = []
	for n in Human3D.available():
		if not n.begins_with("Construction"):
			pool.append(n)
	if pool.is_empty():
		return
	var cast: Array = [["cheer_01", Vector3(0, 0, -3.15), PI, 3], ["sit_table_idle_relaxed_01", Vector3(0, 0.42, 3.05), PI, 7],
		["drink_drinking", Vector3(-3.3, 0, 0.4), PI - 0.5, 11], ["idle_look_around_01", Vector3(3.4, 0, 0.6), PI + 0.4, 17]]
	for c: Array in cast:
		var h := Human3D.new()
		root.add_child(h)
		h.setup(pool[int(c[3]) % pool.size()])
		h.position = Vector3(st.x, y0, st.z) + (c[1] as Vector3)
		h.rotation.y = float(c[2])
		h.play(str(c[0]), _rng.randf_range(0.95, 1.1), _rng.randf() * 5.0)


## E-Gitarre auf einem A-Ständer.
func _guitar(root: Node3D, at: Vector3, body_col: Color, metal: Material) -> void:
	var g := Node3D.new()
	g.position = at
	g.rotation.x = -0.25
	root.add_child(g)
	var body := K.col(body_col, 0.15, 0.2)
	for b: Array in [[0.0, 0.2, 0.17], [0.22, 0.14, 0.13]]:
		var s := SphereMesh.new()
		s.radius = float(b[2])
		s.height = float(b[2]) * 2.0
		s.radial_segments = 20
		s.rings = 8
		var mi := MeshInstance3D.new()
		mi.mesh = s
		mi.material_override = body
		mi.position = Vector3(0, 0.25 + float(b[0]), 0)
		mi.scale = Vector3(1.0, float(b[1]) / float(b[2]) * 1.1, 0.13)
		g.add_child(mi)
	K.box(g, Vector3(0, 0.75, 0.0), Vector3(0.05, 0.6, 0.025), K.col(Color(0.45, 0.3, 0.15), 0.5))
	K.box(g, Vector3(0, 1.1, -0.01), Vector3(0.08, 0.16, 0.02), K.col(Color(0.1, 0.1, 0.1), 0.4))
	K.box(g, Vector3(0, 0.36, -0.03), Vector3(0.1, 0.04, 0.01), metal)
	# Ständer
	_rod(root, at + Vector3(-0.18, 0, -0.15), at + Vector3(0, 0.55, 0.1), 0.01, metal)
	_rod(root, at + Vector3(0.18, 0, -0.15), at + Vector3(0, 0.55, 0.1), 0.01, metal)
	_rod(root, at + Vector3(0, 0, 0.25), at + Vector3(0, 0.55, 0.1), 0.01, metal)


func _beer_truck(root: Node3D, at: Vector3, rot: float) -> void:
	var t := Node3D.new()
	t.position = at
	t.rotation.y = rot
	root.add_child(t)
	K.box(t, Vector3(0, 1.6, 0), Vector3(8, 2.6, 2.5), K.col(Color(0.92, 0.92, 0.9), 0.5))
	K.box(t, Vector3(0, 1.1, 1.35), Vector3(7.6, 0.08, 0.5), K.tex("plywood", 0.7, Color(0.6, 0.45, 0.3)))
	var flap := K.box(t, Vector3(0, 3.0, 1.6), Vector3(7.8, 0.06, 1.4), K.col(Color(0.15, 0.35, 0.15), 0.6))
	flap.rotation.x = 0.35
	K.box(t, Vector3(0, 2.4, 1.27), Vector3(7.2, 0.5, 0.02), K.col(Color(0.15, 0.35, 0.15), 0.6))
	K.label(t, "DURCHMARSCH-PILS  ·  0,4 l  5,50 €", Vector3(0, 2.4, 1.29), 90, Color(0.98, 0.9, 0.6))
	for x: float in [-2.8, 2.8]:
		for z: float in [-1.0, 1.0]:
			var w := K.cyl(t, Vector3(x, 0.4, z * 1.15), 0.4, 0.25, K.col(Color(0.08, 0.08, 0.08), 0.8), 14)
			w.rotation.x = PI / 2.0
	_obst_rect(Vector2(at.x, at.z), Vector2(1.4, 4.1))


func _arch(root: Node3D, at: Vector3, rot: float, text: String, truss: Material) -> void:
	var a := Node3D.new()
	a.position = at
	a.rotation.y = rot
	root.add_child(a)
	for x: float in [-4.0, 4.0]:
		K.box(a, Vector3(x, 2.5, 0), Vector3(0.35, 5.0, 0.35), truss)
	K.box(a, Vector3(0, 5.0, 0), Vector3(8.4, 0.35, 0.35), truss)
	K.box(a, Vector3(0, 4.3, 0), Vector3(7.6, 1.0, 0.06), K.col(Color(0.1, 0.08, 0.07), 0.7))
	for s: float in [1.0, -1.0]:
		var l := K.label(a, text, Vector3(0, 4.3, s * 0.05), 150, Color(0.95, 0.75, 0.25), 0.0 if s > 0.0 else PI)
		l.outline_size = 0
	_obst(Vector2(at.x, at.z) + Vector2(4, 0).rotated(-rot), 0.3)
	_obst(Vector2(at.x, at.z) - Vector2(4, 0).rotated(-rot), 0.3)


# --------------------------------------------------------------------------
# Stadion an der Kläranlage
# --------------------------------------------------------------------------

func _stadion() -> void:
	var root := Node3D.new()
	add_child(root)
	var c := STADIUM_C
	var concrete := K.tex("rough_concrete", 0.35, Color(0.78, 0.77, 0.75))
	# Vorplatz
	K.box(root, Vector3(-190, 0.0, 136), Vector3(88, 0.06, 26), concrete, 0.0, false)
	# Spielfeld (68 x 44 m)
	var pitch := ShaderMaterial.new()
	pitch.shader = load("res://shaders/pitch.gdshader")
	var pm := PlaneMesh.new()
	pm.size = Vector2(72, 48)
	pm.material = pitch
	var pmi := MeshInstance3D.new()
	pmi.mesh = pm
	pmi.position = c + Vector3(0, 0.05, 0)
	pmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(pmi)
	# Tribünen: Stufen rundherum (abgerundetes Rechteck), Eingangstunnel im Norden
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 96
	for k in STAND_STEPS:
		var r0 := 1.0 + k * STAND_STEP_R
		var r1 := r0 + STAND_STEP_R
		var y := 0.6 + k * 0.62
		for i in segs:
			var a0 := TAU * i / segs
			var a1 := TAU * (i + 1) / segs
			var mid := _stand_pt(TAU * (i + 0.5) / segs, 1.0)
			if mid.z < 0.0 and absf(mid.x) < 4.0:
				continue  # Eingang
			var p00 := _stand_pt(a0, r0) + Vector3(0, y, 0)
			var p01 := _stand_pt(a1, r0) + Vector3(0, y, 0)
			var p10 := _stand_pt(a0, r1) + Vector3(0, y, 0)
			var p11 := _stand_pt(a1, r1) + Vector3(0, y, 0)
			var down := Vector3(0, -0.62, 0)
			var inward := -(p00 - Vector3(0, y, 0)).normalized()
			for q: Array in [[p00, p10, p11, p01, Vector3.UP], [p00 + down, p00, p01, p01 + down, inward]]:
				for ii: int in [0, 1, 2, 0, 2, 3, 0, 2, 1, 0, 3, 2]:
					st.set_normal(q[4])
					st.set_uv(Vector2((q[ii] as Vector3).x + (q[ii] as Vector3).y, (q[ii] as Vector3).z) * 0.2)
					st.add_vertex(q[ii])
	st.generate_tangents()
	var stands := MeshInstance3D.new()
	stands.mesh = st.commit()
	stands.material_override = concrete
	stands.position = c
	root.add_child(stands)
	# Sitzreihen: rote und weiße Bänder auf jeder zweiten Stufe
	var seats := SurfaceTool.new()
	seats.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in range(1, STAND_STEPS, 1):
		var r := 1.0 + (k + 0.3) * STAND_STEP_R
		var y := 0.6 + k * 0.62 + 0.22
		for i in segs:
			var mid := _stand_pt(TAU * (i + 0.5) / segs, 1.0)
			if mid.z < 0.0 and absf(mid.x) < 4.0:
				continue
			var a0 := _stand_pt(TAU * i / segs, r) + Vector3(0, y, 0)
			var a1 := _stand_pt(TAU * (i + 1) / segs, r) + Vector3(0, y, 0)
			var b0 := _stand_pt(TAU * i / segs, r + STAND_STEP_R * 0.35) + Vector3(0, y, 0)
			var b1 := _stand_pt(TAU * (i + 1) / segs, r + STAND_STEP_R * 0.35) + Vector3(0, y, 0)
			var col := Color(0.62, 0.08, 0.08) if (floori(i / 6.0) + floori(k / 3.0)) % 3 != 0 else Color(0.92, 0.92, 0.9)
			for v: Vector3 in [a0, b0, b1, a0, b1, a1, a0, b1, b0, a0, a1, b1]:
				seats.set_color(col)
				seats.set_normal(Vector3.UP)
				seats.add_vertex(v)
	var seat_mat := StandardMaterial3D.new()
	seat_mat.vertex_color_use_as_albedo = true
	seat_mat.roughness = 0.45
	var smi := MeshInstance3D.new()
	smi.mesh = seats.commit()
	smi.material_override = seat_mat
	smi.position = c
	root.add_child(smi)
	# Außenwand
	var wall := SurfaceTool.new()
	wall.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r_out := 1.0 + STAND_STEPS * STAND_STEP_R
	var top := 0.6 + STAND_STEPS * 0.62 + 1.2
	for i in segs:
		var a0 := TAU * i / segs
		var a1 := TAU * (i + 1) / segs
		var mid := _stand_pt(TAU * (i + 0.5) / segs, 1.0)
		var lo := 0.0
		if mid.z < 0.0 and absf(mid.x) < 4.0:
			lo = 3.2  # Tunnel-Öffnung
		var q: Array = [_stand_pt(a0, r_out) + Vector3(0, lo, 0), _stand_pt(a1, r_out) + Vector3(0, lo, 0),
			_stand_pt(a1, r_out) + Vector3(0, top, 0), _stand_pt(a0, r_out) + Vector3(0, top, 0)]
		var n := ((q[0] as Vector3) * Vector3(1, 0, 1)).normalized()
		for ii: int in [0, 2, 1, 0, 3, 2, 0, 1, 2, 0, 2, 3]:
			wall.set_normal(n)
			wall.set_uv(Vector2(float(i) * 2.0, (q[ii] as Vector3).y * 0.3))
			wall.add_vertex(q[ii])
	wall.generate_tangents()
	var wmi := MeshInstance3D.new()
	wmi.mesh = wall.commit()
	wmi.material_override = K.tex("rough_concrete", 0.3, Color(0.62, 0.15, 0.13))
	wmi.position = c
	root.add_child(wmi)
	# Tunneldecke
	var tunnel_z := _stand_pt(-PI / 2.0, 1.0).z
	var band := STAND_STEPS * STAND_STEP_R * 40.0
	K.box(root, c + Vector3(0, 3.3, tunnel_z - band / 2.0), Vector3(8.4, 0.4, band + 0.4), concrete)
	for sx: float in [-1.0, 1.0]:
		K.box(root, c + Vector3(sx * 4.1, 1.6, tunnel_z - band / 2.0), Vector3(0.3, 3.2, band + 0.4), concrete)
	# Dach über der Haupttribüne (Süden)
	var south := _stand_pt(PI / 2.0, r_out).z
	var roof := K.box(root, c + Vector3(0, top + 2.5, south - 6.0), Vector3(60, 0.3, 14), K.col(Color(0.85, 0.85, 0.85), 0.4, 0.5))
	roof.rotation.x = 0.1
	for x: float in [-26.0, 0.0, 26.0]:
		K.box(root, c + Vector3(x, (top + 2.5) / 2.0, south + 0.4), Vector3(0.6, top + 2.5, 0.6), K.col(Color(0.8, 0.8, 0.8), 0.4, 0.6))
	# Flutlichtmasten
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var p := c + _stand_pt(atan2(sz * 0.8, sx), r_out + 0.06)
			K.box(root, p + Vector3(0, 17, 0), Vector3(0.6, 34, 0.6), K.col(Color(0.7, 0.7, 0.72), 0.4, 0.8))
			var lamp := K.box(root, p + Vector3(0, 34.5, 0), Vector3(5, 2.5, 0.5), K.col(Color(0.95, 0.95, 0.9), 0.3))
			lamp.rotation.y = atan2(c.x - p.x, c.z - p.z)
			_obst(Vector2(p.x, p.z), 0.6)
	# Tore
	var white := K.col(Color(0.95, 0.95, 0.95), 0.4)
	for s: float in [-1.0, 1.0]:
		var g := Vector3(c.x + s * 32.0, 0, c.z)
		for z: float in [-3.66, 3.66]:
			K.box(root, g + Vector3(0, 1.22, z), Vector3(0.12, 2.44, 0.12), white)
		K.box(root, g + Vector3(0, 2.44, 0), Vector3(0.12, 0.12, 7.44), white)
		K.box(root, g + Vector3(s * 1.0, 1.22, 0), Vector3(0.05, 2.4, 7.4), K.col(Color(0.95, 0.95, 0.95, 1.0), 0.8)).transparency = 0.7
	# Anzeigetafel
	K.box(root, c + Vector3(0, top + 4.0, _stand_pt(-PI / 2.0, r_out).z - 1.0), Vector3(12, 4, 0.5), K.col(Color(0.05, 0.05, 0.06), 0.5))
	var score := K.label(root, "SV UNTERPINKELBACH\n3 : 0\nFC OBERKACKENHEIM", c + Vector3(0, top + 4.0, _stand_pt(-PI / 2.0, r_out).z - 0.73), 165, Color(1.0, 0.75, 0.2), 0.0)
	score.shaded = false
	# Rückseite der Anzeigetafel: Werbung (sieht man vom Parkplatz aus)
	var back_z := _stand_pt(-PI / 2.0, r_out).z - 1.27
	var ad := K.label(root, "DURCHMARSCH-PILS\nOffizieller Bierpartner – geht durch wie nix", c + Vector3(0, top + 4.0, back_z), 64, Color(0.98, 0.85, 0.3), PI)
	ad.shaded = false
	for sx: float in [-4.5, 4.5]:
		K.box(root, c + Vector3(sx, (top + 2.2) * 0.5, back_z - 0.2), Vector3(0.25, top + 2.2, 0.25), K.col(Color(0.3, 0.3, 0.32), 0.5, 0.7))
	# Eingang
	_arch(root, c + Vector3(0, 0, tunnel_z - 15.5), 0.0, "STADION AN DER KLÄRANLAGE", K.col(Color(0.8, 0.8, 0.82), 0.3, 0.8))
	# Kollision: Ring um das Stadion (Tunnel offen) + Tunnelwände
	for i in 160:
		var a := TAU * i / 160.0
		var o := _stand_pt(a, 1.0 + STAND_STEPS * STAND_STEP_R * 0.5)
		if o.z < 0.0 and absf(o.x) < 10.5:
			continue
		_obst(Vector2(c.x + o.x, c.z + o.z), band * 0.5 + 0.3)
	for sx: float in [-1.0, 1.0]:
		_obst_rect(Vector2(c.x + sx * 7.3, c.z + tunnel_z - band / 2.0), Vector2(3.0, band / 2.0 + 0.3))
	env.ow.grass.rects.append(Rect2(c.x - 60.0, c.z - 44.0, 120.0, 88.0))
	# Ticketbude
	K.house(root, Vector3(-214, 0, 140), 0.0, Vector3(4, 2.8, 3), K.tex("rough_concrete", 0.4, Color(0.85, 0.82, 0.75)), K.col(Color(0.3, 0.3, 0.3), 0.6), _rng, false, "Kasse")
	_obst_rect(Vector2(-214, 140), Vector2(2.2, 1.7))
	# Megafon vom Stadionsprecher auf dem Anstoßpunkt (Geheimnis!)
	var mega := K.model(root, "Megaphone_01", c + Vector3(0, 0.06, 0), 30.0, 1.4)
	if mega != null:
		_egg(mega, "megaphone", c + Vector3(0, 0.5, 0))


## Punkt auf dem Tribünenring (abgerundetes Rechteck, Superellipse n = 4),
## relativ zur Stadionmitte. r = 1 ist die Innenkante.
func _stand_pt(a: float, r: float) -> Vector3:
	var ca := cos(a)
	var sa := sin(a)
	var x := signf(ca) * sqrt(absf(ca)) * STAND_RX
	var z := signf(sa) * sqrt(absf(sa)) * STAND_RZ
	var base := Vector3(x, 0, z)
	var grow := (r - 1.0) * 40.0
	return base + base.normalized() * grow


# --------------------------------------------------------------------------
# Rastplatz Pinkelpause (an der Autobahn)
# --------------------------------------------------------------------------

func _rastplatz() -> void:
	var root := Node3D.new()
	add_child(root)
	var asphalt := K.tex("asphalt_02", 0.22, Color(0.8, 0.8, 0.8))
	K.box(root, Vector3(312, 0.0, -252), Vector3(56, 0.06, 36), asphalt, 0.0, false)
	# Parklinien
	var white := K.col(Color(0.9, 0.9, 0.88), 0.7)
	for i in 9:
		K.box(root, Vector3(292 + i * 4.0, 0.04, -240), Vector3(0.12, 0.02, 6.0), white, 0.0, false)
	for i in 5:
		K.box(root, Vector3(294 + i * 7.0, 0.04, -258), Vector3(0.15, 0.02, 18.0), white, 0.0, false)
	# Rasthaus mit WC und Kiosk
	var wall := K.tex("red_brick", 0.5)
	K.house(root, Vector3(296, 0, -275), 0.0, Vector3(16, 3.4, 8), wall, K.tex("grey_roof_tiles", 0.5), _rng, false, "Rasthof Pinkelpause · WC 1 €")
	_obst_rect(Vector2(296, -275), Vector2(8.3, 4.3))
	# Lkw
	var fleet: Array = [[Color(0.8, 0.1, 0.1), "SPEDITION KLOTZ & SÖHNE"], [Color(0.95, 0.95, 0.95), ""],
			[Color(0.15, 0.3, 0.6), "KÜHLTRANSPORTE EISIG"], [Color(0.75, 0.55, 0.12), "DURCHMARSCH-PILS · Geht durch wie nix"]]
	for i in 4:
		_truck(root, Vector3(297 + i * 7.0, 0, -258), PI, fleet[i][0], fleet[i][1])
	# geparkte Autos
	var car_cols: Array = [Color(0.55, 0.57, 0.6), Color(0.1, 0.12, 0.2), Color(0.85, 0.85, 0.83), Color(0.45, 0.08, 0.08)]
	for i in 4:
		var pc := _car(root, car_cols[i], i == 2)
		pc.position = Vector3(294 + i * 8.0, 0.0, -240)
		pc.rotation.y = PI if i % 2 == 0 else 0.0
		_obst_rect(Vector2(294 + i * 8.0, -240), Vector2(1.0, 2.4))
	# Picknick
	for p: Vector3 in [Vector3(285, 0, -270), Vector3(289, 0, -282), Vector3(283, 0, -258)]:
		K.model(root, "wooden_picnic_table", p, _rng.randf_range(0, 90))
		_obst(Vector2(p.x, p.z), 1.2)
	K.model(root, "metal_trash_can", Vector3(287, 0, -275), 0.0)
	# Autobahnschild
	K.sign_board(root, Vector3(338, 0, -214), -PI / 2.0, "P  WC  Rastplatz Pinkelpause\n500 m", Vector2(3.4, 1.4), Color(0.1, 0.28, 0.62), Color(0.97, 0.97, 0.97), 70)
	# Verkehr auf der Autobahn
	for rp: Dictionary in env.ow.terrain.road_paths:
		if rp["kind"] == "highway":
			_traffic_path = rp["path"]
	if _traffic_path.size() > 2:
		var cols := [Color(0.75, 0.1, 0.1), Color(0.9, 0.9, 0.92), Color(0.1, 0.1, 0.12), Color(0.2, 0.35, 0.7), Color(0.5, 0.5, 0.52), Color(0.85, 0.75, 0.15)]
		for i in 18:
			var lane: float = [4.0, 8.0, -4.0, -8.0][i % 4]
			var car := _car(root, cols[i % cols.size()], i % 7 == 0)
			_traffic.append([car, lane, _rng.randf() * (_traffic_path.size() - 2), (7.0 if absf(lane) > 5.0 else 9.5) * _rng.randf_range(0.85, 1.15)])


## Europäischer Sattelzug: Frontlenker-Fahrerhaus, Planenauflieger mit Aufschrift.
func _truck(root: Node3D, at: Vector3, rot: float, c: Color, text: String = "") -> void:
	var t := Node3D.new()
	t.position = at
	t.rotation.y = rot
	root.add_child(t)
	var cab := K.col(c, 0.3, 0.35)
	var dark := K.col(Color(0.08, 0.08, 0.09), 0.7)
	var chrome := K.col(Color(0.82, 0.83, 0.85), 0.2, 1.0)
	var tyre := K.col(Color(0.06, 0.06, 0.06), 0.85)
	var rim := K.col(Color(0.7, 0.7, 0.72), 0.35, 0.8)
	# Fahrerhaus
	K.box(t, Vector3(0, 2.05, 5.75), Vector3(2.45, 2.5, 2.2), cab)
	K.box(t, Vector3(0, 0.95, 6.45), Vector3(2.45, 0.6, 0.85), cab)
	var spoiler := K.box(t, Vector3(0, 3.55, 5.5), Vector3(2.4, 0.5, 1.6), cab)
	spoiler.rotation.x = -0.25
	K.box(t, Vector3(0, 2.55, 6.86), Vector3(2.2, 1.0, 0.03), K.glass(), 0.0, false)
	for s2: float in [-1.0, 1.0]:
		K.box(t, Vector3(s2 * 1.236, 2.6, 6.2), Vector3(0.02, 0.8, 0.9), K.glass(), 0.0, false)
		K.box(t, Vector3(s2 * 1.45, 2.55, 6.6), Vector3(0.06, 0.45, 0.2), dark, 0.0, false)
		K.box(t, Vector3(s2 * 1.32, 2.55, 6.62), Vector3(0.25, 0.04, 0.04), dark, 0.0, false)
		var hl := K.box(t, Vector3(s2 * 0.9, 0.85, 6.89), Vector3(0.4, 0.18, 0.04), K.col(Color(0.95, 0.95, 0.9), 0.1, 0.5), 0.0, false)
		hl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Kühlergrill mit Querstreben, Stoßfänger, Sonnenblende
	K.box(t, Vector3(0, 1.55, 6.865), Vector3(1.5, 0.75, 0.03), dark, 0.0, false)
	for i in 5:
		K.box(t, Vector3(0, 1.25 + i * 0.15, 6.885), Vector3(1.45, 0.03, 0.02), chrome, 0.0, false)
	K.box(t, Vector3(0, 0.55, 6.8), Vector3(2.5, 0.35, 0.25), K.col(Color(0.2, 0.2, 0.22), 0.6))
	K.box(t, Vector3(0, 3.12, 6.95), Vector3(2.3, 0.08, 0.3), cab, 0.0, false)
	# Rahmen, Tank, Kotflügel
	K.box(t, Vector3(0, 0.75, 1.0), Vector3(1.0, 0.3, 11.0), dark)
	var tank := K.cyl(t, Vector3(-1.0, 0.85, 3.6), 0.32, 1.2, chrome, 16)
	tank.rotation.x = PI / 2.0
	# Auflieger mit Plane, Seitenschutz und Hecktüren
	var curtain := K.col(Color(0.92, 0.92, 0.9) if text == "" else c, 0.7)
	var ink := Color(0.97, 0.97, 0.95) if c.get_luminance() < 0.45 else Color(0.08, 0.08, 0.1)
	K.box(t, Vector3(0, 2.55, -1.6), Vector3(2.55, 2.8, 13.0), curtain)
	K.box(t, Vector3(0, 1.08, -1.6), Vector3(2.5, 0.2, 13.0), dark)
	for s2: float in [-1.0, 1.0]:
		K.box(t, Vector3(s2 * 1.2, 0.72, -0.6), Vector3(0.04, 0.45, 7.0), K.col(Color(0.75, 0.75, 0.77), 0.5, 0.4), 0.0, false)
		for zi in range(-7, 5, 2):
			K.box(t, Vector3(s2 * 1.285, 2.55, float(zi) - 0.1), Vector3(0.02, 2.75, 0.06), K.col(Color(0.55, 0.55, 0.57), 0.5, 0.5), 0.0, false)
		if text != "":
			var l := K.label(t, text, Vector3(s2 * 1.29, 2.7, -1.6), 140, ink, s2 * PI / 2.0)
			l.outline_size = 0
	K.box(t, Vector3(0, 2.55, -8.11), Vector3(0.03, 2.7, 0.02), dark, 0.0, false)
	for s2: float in [-1.0, 1.0]:
		K.box(t, Vector3(s2 * 1.0, 1.25, -8.12), Vector3(0.35, 0.14, 0.03), K.col(Color(0.7, 0.05, 0.03), 0.3), 0.0, false)
		K.box(t, Vector3(s2 * 1.0, 0.55, -7.9), Vector3(0.5, 0.5, 0.02), dark, 0.0, false)
	# Räder: Zugmaschine (2 Achsen), Auflieger (3 Achsen, Zwillingsreifen außen)
	for z: float in [5.6, 1.9, -4.9, -6.2, -7.5]:
		for s2: float in [-1.0, 1.0]:
			var w := K.cyl(t, Vector3(s2 * 1.02, 0.52, z), 0.52, 0.42, tyre, 18)
			w.rotation.z = PI / 2.0
			var hub := K.cyl(t, Vector3(s2 * 1.235, 0.52, z), 0.3, 0.02, rim, 14)
			hub.rotation.z = PI / 2.0
	_obst_rect(Vector2(at.x, at.z - 0.5), Vector2(1.3, 7.6))


## Ein Auto: Karosserie mit Motorhaube, schräger Glas-Kabine, Dach, Rädern, Licht.
func _car(root: Node3D, c: Color, van: bool) -> Node3D:
	var n := Node3D.new()
	root.add_child(n)
	var car_paint := K.col(c, 0.28, 0.45)
	var dark := K.col(Color(0.08, 0.08, 0.09), 0.6)
	var seg_len := 5.0 if van else 4.4
	K.box(n, Vector3(0, 0.6, 0), Vector3(1.8, 0.62, seg_len), car_paint)
	K.box(n, Vector3(0, 0.36, 0), Vector3(1.82, 0.2, seg_len + 0.06), dark)
	var cab_len := seg_len * (0.82 if van else 0.48)
	var cab_z := 0.25 if van else -0.15
	var cab_h := 0.95 if van else 0.58
	var top_len := cab_len * (0.9 if van else 0.62)
	_prism(n, Vector3(0, 0.91, cab_z), Vector2(1.66, cab_len), top_len, cab_h, K.glass())
	_prism(n, Vector3(0, 0.91 + cab_h - 0.06, cab_z - (0.0 if van else 0.05)), Vector2(1.6, top_len), top_len * 0.96, 0.07, car_paint)
	K.box(n, Vector3(0, 0.9 + cab_h * 0.5, cab_z), Vector3(1.62, cab_h * 0.9, 0.06), car_paint, 0.0, false)
	for s2: float in [-1.0, 1.0]:
		K.box(n, Vector3(s2 * 0.95, 1.0, cab_z + cab_len * 0.42), Vector3(0.12, 0.08, 0.16), car_paint, 0.0, false)
	for z: float in [seg_len * 0.32, -seg_len * 0.32]:
		for x: float in [-0.82, 0.82]:
			var w := K.cyl(n, Vector3(x, 0.33, z), 0.33, 0.22, K.col(Color(0.06, 0.06, 0.06), 0.8), 14)
			w.rotation.z = PI / 2.0
			var hub := K.cyl(n, Vector3(x * 1.14, 0.33, z), 0.2, 0.02, K.col(Color(0.7, 0.7, 0.72), 0.3, 0.9), 12)
			hub.rotation.z = PI / 2.0
	for x: float in [-0.6, 0.6]:
		var hl := K.box(n, Vector3(x, 0.74, seg_len / 2.0), Vector3(0.38, 0.13, 0.04), K.col(Color(1, 1, 0.9), 0.2), 0.0, false)
		var em := StandardMaterial3D.new()
		em.albedo_color = Color(1, 1, 0.92)
		em.emission_enabled = true
		em.emission = Color(1, 0.95, 0.8)
		em.emission_energy_multiplier = 2.0
		hl.material_override = em
		var tl := K.box(n, Vector3(x, 0.77, -seg_len / 2.0), Vector3(0.36, 0.12, 0.04), K.col(Color(0.6, 0.02, 0.02), 0.3), 0.0, false)
		tl.material_override = K.col(Color(0.7, 0.05, 0.03), 0.3)
	K.box(n, Vector3(0, 0.62, seg_len / 2.0 + 0.01), Vector3(0.7, 0.16, 0.02), dark, 0.0, false)
	return n


## Prisma (Kabinenform): unten size.x × size.y, oben gleich breit, aber nur top_len lang.
func _prism(parent: Node3D, base: Vector3, size: Vector2, top_len: float, h: float, mat: Material) -> void:
	var hw := size.x / 2.0
	var bl := size.y / 2.0
	var tl := top_len / 2.0
	var tw := hw * 0.94
	var v: Array[Vector3] = [Vector3(-hw, 0, -bl), Vector3(hw, 0, -bl), Vector3(hw, 0, bl), Vector3(-hw, 0, bl),
			Vector3(-tw, h, -tl), Vector3(tw, h, -tl), Vector3(tw, h, tl), Vector3(-tw, h, tl)]
	var faces: Array = [[0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7], [4, 5, 6, 7]]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var center := Vector3(0, h * 0.4, 0)
	for f: Array in faces:
		var pts: Array = [v[f[0]], v[f[1]], v[f[2]], v[f[3]]]
		var mid: Vector3 = ((pts[0] as Vector3) + (pts[2] as Vector3)) * 0.5
		var out := (mid - center).normalized()
		var fn := ((pts[1] as Vector3) - (pts[0] as Vector3)).cross((pts[3] as Vector3) - (pts[0] as Vector3)).normalized()
		if fn.dot(out) < 0.0:
			fn = -fn
		_quad(st, pts, [fn, fn, fn, fn], fn)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.position = base
	parent.add_child(mi)


# --------------------------------------------------------------------------
# Yachthafen mit der "MS Durchmarsch"
# --------------------------------------------------------------------------

func _hafen() -> void:
	var root := Node3D.new()
	add_child(root)
	var concrete := K.tex("rough_concrete", 0.55, Color(0.62, 0.61, 0.59))
	# Kai: Fläche und Mauer zum Wasser
	K.box(root, Vector3(-280, 0.0, -279), Vector3(132, 0.08, 38), concrete, 0.0, false)
	# Dehnfugen in den Betonplatten, Ölflecken, Kram am Kai
	var joint := K.col(Color(0.2, 0.2, 0.2), 0.9)
	var jx := -344.0
	while jx <= -216.0:
		K.box(root, Vector3(jx, 0.045, -279), Vector3(0.06, 0.01, 38), joint, 0.0, false)
		jx += 8.0
	for jz: float in [-292.0, -284.0, -276.0, -268.0]:
		K.box(root, Vector3(-280, 0.045, jz), Vector3(132, 0.01, 0.06), joint, 0.0, false)
	var stain_tex := MeshKit.soft_dot(64, Color(0.08, 0.07, 0.06, 0.55), Color(0.08, 0.07, 0.06, 0.0))
	for i in 14:
		var q := QuadMesh.new()
		q.size = Vector2.ONE * _rng.randf_range(0.8, 2.6)
		q.orientation = PlaneMesh.FACE_Y
		var sm := StandardMaterial3D.new()
		sm.albedo_texture = stain_tex
		sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sm.roughness = 0.25
		q.material = sm
		var st_mi := MeshInstance3D.new()
		st_mi.mesh = q
		st_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		st_mi.position = Vector3(_rng.randf_range(-340, -222), 0.047, _rng.randf_range(-296, -264))
		st_mi.scale = Vector3(1.0, 1.0, _rng.randf_range(0.5, 1.0))
		root.add_child(st_mi)
	# Hafenpromenade: Laternen, Bänke mit Blick aufs Wasser, Fischbrötchen-Bude
	var lx := -336.0
	while lx < -220.0:
		# rund um die Bierkanone (x ≈ -269) bleibt der Kai frei
		if absf(lx - -269.0) > 6.0:
			K.model(root, "street_lamp_02", Vector3(lx, 0.04, -294.5), 0.0)
			_obst(Vector2(lx, -294.5), 0.3)
		if absf(lx + 6.0 - -269.0) > 6.0:
			K.model(root, "painted_wooden_bench", Vector3(lx + 6.0, 0.04, -294.2), 180.0)
		lx += 16.0
	var kiosk := Vector3(-262, 0.04, -270)
	K.box(root, kiosk + Vector3(0, 1.3, 0), Vector3(4.2, 2.6, 2.6), K.tex("wood_planks_grey", 0.5, Color(0.55, 0.7, 0.8)))
	var roof := K.box(root, kiosk + Vector3(0, 2.75, -0.2), Vector3(4.8, 0.12, 3.4), K.col(Color(0.75, 0.15, 0.12), 0.6))
	roof.rotation.x = -0.12
	K.box(root, kiosk + Vector3(0, 1.5, -1.31), Vector3(3.0, 1.0, 0.04), K.col(Color(0.1, 0.1, 0.1), 0.3), 0.0, false)
	K.box(root, kiosk + Vector3(0, 1.0, -1.45), Vector3(3.4, 0.08, 0.35), K.col(Color(0.85, 0.85, 0.85), 0.3, 0.8))
	K.label(root, "FISCHBRÖTCHEN\nBismarck · Matjes · Krabbe", kiosk + Vector3(0, 2.3, -1.33), 64, Color(0.95, 0.95, 0.9), PI)
	_obst_rect(Vector2(kiosk.x, kiosk.z), Vector2(2.3, 1.5))
	K.model(root, "outdoor_table_chair_set_01", kiosk + Vector3(-4.5, 0, -3.5), 20.0)
	K.model(root, "outdoor_table_chair_set_01", kiosk + Vector3(4.0, 0, -4.0), -15.0)
	K.model(root, "standing_chalkboard_01", kiosk + Vector3(2.6, 0, -2.2), 200.0)
	for c: Array in [["wooden_crate_01", Vector3(-300, 0.04, -264), 15.0], ["wooden_crate_01", Vector3(-299, 0.04, -265.4), 40.0],
			["wooden_crate_01", Vector3(-299.4, 0.66, -264.6), 70.0], ["plastic_crate_01", Vector3(-240, 0.04, -264), 10.0],
			["plastic_crate_01", Vector3(-241, 0.04, -264.5), 80.0], ["wooden_barrels_01", Vector3(-226, 0.04, -268), 0.0],
			["hand_truck", Vector3(-238, 0.04, -266), 120.0], ["old_tyre", Vector3(-262, 0.04, -296.6), 0.0],
			["metal_trash_can", Vector3(-312, 0.04, -264), 0.0]]:
		K.model(root, c[0], c[1], c[2])
	K.box(root, Vector3(-280, -2.4, -298.6), Vector3(132, 5.0, 1.2), concrete)
	K.box(root, Vector3(-280, 0.1, -297.9), Vector3(132, 0.22, 0.25), K.col(Color(0.85, 0.75, 0.15), 0.5))
	# Poller und Rettungsringe
	var dark := K.col(Color(0.12, 0.12, 0.13), 0.5, 0.6)
	var x := -340.0
	while x < -220.0:
		K.cyl(root, Vector3(x, 0.35, -297.2), 0.18, 0.7, dark, 10)
		K.cyl(root, Vector3(x, 0.74, -297.2), 0.26, 0.08, dark, 10)
		x += 9.0
	_obst_rect(Vector2(-280, -298.2), Vector2(66, 0.6))
	for p: Vector3 in [Vector3(-320, 0, -296), Vector3(-250, 0, -296)]:
		K.box(root, p + Vector3(0, 0.9, 0), Vector3(0.08, 1.8, 0.08), K.col(Color(0.8, 0.8, 0.8), 0.4, 0.7))
		K.model(root, "lifebuoy", p + Vector3(0, 1.3, 0.08), 0.0)
	# Lagerhallen
	for p: Array in [[Vector3(-330, 0, -258), Color(0.6, 0.65, 0.7)], [Vector3(-232, 0, -258), Color(0.7, 0.55, 0.45)]]:
		K.house(root, p[0], 0.0, Vector3(20, 6.5, 12), K.tex("corrugated_iron", 0.35, p[1]), K.tex("corrugated_iron", 0.3, Color(0.5, 0.5, 0.52)), _rng)
		_obst_rect(Vector2(p[0].x, p[0].z), Vector2(10.3, 6.3))
	K.label(root, "BOOTSHALLE", Vector3(-330, 5.2, -251.9), 110, Color(0.95, 0.95, 0.95))
	K.label(root, "FISCH & BIER", Vector3(-232, 5.2, -251.9), 110, Color(0.95, 0.95, 0.95))
	# Steg
	var planks := K.tex("wood_planks_grey", 0.4, Color(0.75, 0.7, 0.62))
	K.box(root, Vector3(-226, 0.0, -318), Vector3(3.0, 0.2, 40), planks)
	for z in range(-334, -298, 4):
		for sx: float in [-1.4, 1.4]:
			K.cyl(root, Vector3(-226 + sx, -1.5, float(z)), 0.15, 3.2, K.col(Color(0.3, 0.25, 0.2), 0.9), 8)
	# Bojen im See
	for p: Vector3 in [Vector3(-250, -0.9, -345), Vector3(-300, -0.9, -360), Vector3(-350, -0.9, -340)]:
		K.model(root, "ocean_buoy", p, _rng.randf() * 360.0)
	# kleine Boote
	for p: Array in [[Vector3(-232, -0.6, -312), 0.0], [Vector3(-232, -0.6, -322), 0.1], [Vector3(-318, -0.6, -305), 1.55]]:
		_boat(root, p[0], p[1])
	# Die Yacht
	yacht = _yacht(root, Vector3(-280, -0.9, -312))
	# Leuchtturm an der Hafeneinfahrt
	var lt := Vector3(-208, 0, -348)
	K.cyl(root, lt + Vector3(0, 7, 0), 1.6, 14, K.col(Color(0.95, 0.95, 0.95), 0.5), 16, 1.1)
	for i in 3:
		K.cyl(root, lt + Vector3(0, 2.5 + i * 4.0, 0), 1.62 - i * 0.16, 1.6, K.col(Color(0.8, 0.1, 0.08), 0.5), 16)
	K.cyl(root, lt + Vector3(0, 15, 0), 1.0, 2.0, K.glass(), 12)
	var beacon := OmniLight3D.new()
	beacon.position = lt + Vector3(0, 15, 0)
	beacon.light_color = Color(1, 0.9, 0.6)
	beacon.light_energy = 3.0
	beacon.omni_range = 12.0
	root.add_child(beacon)


func _boat(root: Node3D, at: Vector3, rot: float) -> void:
	var b := Node3D.new()
	b.position = at
	b.rotation.y = rot
	root.add_child(b)
	# Rumpf längs der z-Achse (Bug nach +z)
	var h := Node3D.new()
	h.rotation.y = -PI / 2.0
	b.add_child(h)
	var boat_col := Color(0.92, 0.92, 0.9) if _rng.randf() < 0.6 else Color(0.62, 0.12, 0.1)
	_hull(h, 5.4, 1.05, 0.62, -0.32, 0.22, -0.3, boat_col, Color(0.12, 0.22, 0.45), 0.18)
	# Steuerkonsole, Sitzbank, Außenborder
	K.box(h, Vector3(0.2, 0.95, 0.35), Vector3(0.55, 0.6, 0.5), K.col(Color(0.93, 0.93, 0.92), 0.35))
	K.box(h, Vector3(0.36, 1.32, 0.35), Vector3(0.05, 0.3, 0.48), K.glass(), 0.0, false)
	K.box(h, Vector3(-1.2, 0.86, 0.0), Vector3(0.5, 0.35, 1.5), K.col(Color(0.85, 0.82, 0.75), 0.8))
	K.box(h, Vector3(-2.82, 0.75, 0.0), Vector3(0.35, 0.65, 0.3), K.col(Color(0.1, 0.1, 0.11), 0.4))
	K.box(h, Vector3(-2.85, 0.25, 0.0), Vector3(0.12, 0.6, 0.1), K.col(Color(0.15, 0.15, 0.16), 0.5))


## Rumpf aus Querschnitten, Bug nach +x: weich schattiert, mit Wasserlinie,
## Zierstreifen, Spiegelheck, Bordwand, Holzdeck und Reling.
## Gibt die Deckhöhe in Abhängigkeit von x zurück (für Aufbauten).
func _hull(parent: Node3D, length: float, beam: float, deck: float, keel: float, sheer: float,
		waterline: float, hull_col: Color, stripe: Color, bulwark: float) -> Callable:
	var n := 22
	var m := 12
	var deck_at := func(xx: float) -> float:
		var tt := clampf((xx + length / 2.0) / length, 0.0, 1.0)
		return deck + pow(tt, 3.0) * sheer
	var pts: Array = []
	for i in n + 1:
		var t := float(i) / n  # 0 = Heck, 1 = Bug
		var xx := -length / 2.0 + t * length
		var b := maxf(beam * (1.0 - pow(maxf(t - 0.45, 0.0) / 0.55, 1.8)), 0.02)
		var top: float = deck_at.call(xx)
		var bottom := keel + pow(maxf(t - 0.6, 0.0) / 0.4, 2.0) * (top - keel) * 0.7
		var ring: Array = []
		for k in m + 1:
			var a := PI * float(k) / m
			var sa := sin(a)
			var z := -cos(a) * b * (1.0 - 0.18 * pow(sa, 6.0))
			ring.append(Vector3(xx, lerpf(top, bottom, pow(sa, 1.4)), z))
		pts.append(ring)
	# Glatte Normalen: Flächennormalen (nach außen) je Eckpunkt aufsummieren
	var norms: Array = []
	for i in n + 1:
		var row: Array = []
		for k in m + 1:
			row.append(Vector3.ZERO)
		norms.append(row)
	for i in n:
		for k in m:
			var a: Vector3 = pts[i][k]
			var fn := ((pts[i + 1][k] as Vector3) - a).cross((pts[i][k + 1] as Vector3) - a)
			var mid := (a + (pts[i + 1][k + 1] as Vector3)) * 0.5
			if fn.dot(Vector3(0, mid.y - (keel + deck) * 0.5, mid.z)) < 0.0:
				fn = -fn
			for ij: Array in [[i, k], [i + 1, k], [i + 1, k + 1], [i, k + 1]]:
				norms[ij[0]][ij[1]] += fn
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in n:
		for k in m:
			var q: Array = [[i, k], [i + 1, k], [i + 1, k + 1], [i, k + 1]]
			var c: Vector3 = (norms[i][k] as Vector3) + (norms[i + 1][k + 1] as Vector3)
			_quad(st, q.map(func(ij: Array) -> Vector3: return pts[ij[0]][ij[1]]),
					q.map(func(ij: Array) -> Vector3: return (norms[ij[0]][ij[1]] as Vector3).normalized()), c)
	# Spiegelheck
	var tc := Vector3(-length / 2.0, (deck + keel) * 0.5, 0)
	for k in m:
		_tri(st, [tc, pts[0][k], pts[0][k + 1]], Vector3.LEFT)
	var hull_mi := MeshInstance3D.new()
	hull_mi.mesh = st.commit()
	hull_mi.material_override = _hull_material(waterline, hull_col, stripe, deck)
	parent.add_child(hull_mi)
	# Deck (Holz) zwischen den Bordkanten
	var ds := SurfaceTool.new()
	ds.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in n:
		var a: Vector3 = pts[i][0]
		var b2: Vector3 = pts[i + 1][0]
		var c2: Vector3 = pts[i + 1][m]
		var d2: Vector3 = pts[i][m]
		_quad(ds, [a, b2, c2, d2], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], Vector3.UP)
	var deck_mi := MeshInstance3D.new()
	deck_mi.mesh = ds.commit()
	deck_mi.material_override = K.tex("wood_planks_grey", 0.5, Color(0.82, 0.64, 0.44))
	parent.add_child(deck_mi)
	# Bordwand (innen und außen weiß) und Reling
	if bulwark > 0.0:
		var bs := SurfaceTool.new()
		bs.begin(Mesh.PRIMITIVE_TRIANGLES)
		for side: int in [0, m]:
			for i in n:
				var p0: Vector3 = pts[i][side]
				var p1: Vector3 = pts[i + 1][side]
				var out := Vector3(0, 0, signf(p0.z + p1.z + 0.001))
				var up := Vector3(0, bulwark, 0)
				_quad(bs, [p0, p1, p1 + up, p0 + up], [out, out, out, out], out)
				_quad(bs, [p0, p0 + up, p1 + up, p1], [-out, -out, -out, -out], -out)
		var bw := MeshInstance3D.new()
		bw.mesh = bs.commit()
		bw.material_override = K.col(hull_col, 0.3, 0.1)
		parent.add_child(bw)
		if length > 10.0:
			var chrome := K.col(Color(0.85, 0.86, 0.88), 0.18, 1.0)
			for side: int in [0, m]:
				var prev := Vector3.INF
				for i in range(1, n + 1, 2):
					var p: Vector3 = pts[i][side] + Vector3(0, bulwark, 0)
					var top := p + Vector3(0, 0.6, 0)
					_rod(parent, p, top, 0.025, chrome)
					if prev != Vector3.INF:
						_rod(parent, prev, top, 0.025, chrome)
					prev = top
	return deck_at


## Lackierung des Rumpfs nach Höhe: Unterwasserschiff, Wasserpass, Rumpffarbe,
## Zierstreifen unter der Deckskante.
func _hull_material(waterline: float, hull_col: Color, stripe: Color, deck: float) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
uniform float waterline;
uniform float deck;
uniform vec3 paint : source_color;
uniform vec3 stripe : source_color;
varying float ly;
void vertex() { ly = VERTEX.y; }
void fragment() {
	vec3 c = paint;
	float rough = 0.22;
	if (ly < waterline - 0.06) { c = vec3(0.13, 0.12, 0.14); rough = 0.6; }
	else if (ly < waterline + 0.14) { c = stripe; }
	else if (ly > deck - 0.42 && ly < deck - 0.27) { c = stripe; }
	ALBEDO = c;
	ROUGHNESS = rough;
	SPECULAR = 0.6;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("waterline", waterline)
	mat.set_shader_parameter("deck", deck)
	mat.set_shader_parameter("paint", hull_col)
	mat.set_shader_parameter("stripe", stripe)
	return mat


## Viereck als zwei Dreiecke; die Reihenfolge wird so gewählt, dass die
## Vorderseite nach out zeigt (Godot: im Uhrzeigersinn = vorne).
func _quad(st: SurfaceTool, p: Array, nrm: Array, out: Vector3) -> void:
	for tri: Array in [[0, 1, 2], [0, 2, 3]]:
		var a: Vector3 = p[tri[0]]
		var b: Vector3 = p[tri[1]]
		var c: Vector3 = p[tri[2]]
		var order: Array = tri
		if (c - a).cross(b - a).dot(out) < 0.0:
			order = [tri[0], tri[2], tri[1]]
		for idx: int in order:
			st.set_normal(nrm[idx])
			st.add_vertex(p[idx])


func _tri(st: SurfaceTool, p: Array, out: Vector3) -> void:
	_quad_tri(st, p[0], p[1], p[2], out)


func _quad_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, out: Vector3) -> void:
	var verts: Array = [a, b, c] if (c - a).cross(b - a).dot(out) >= 0.0 else [a, c, b]
	for v: Vector3 in verts:
		st.set_normal(out)
		st.add_vertex(v)


## Dünner Stab von a nach b.
func _rod(parent: Node3D, a: Vector3, b: Vector3, r: float, mat: Material) -> void:
	var d := b - a
	if d.length() < 0.001:
		return
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = d.length()
	c.radial_segments = 6
	c.rings = 1
	mi.mesh = c
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.position = (a + b) * 0.5
	var axis := Vector3.UP.cross(d.normalized())
	if axis.length() > 0.0001:
		mi.basis = Basis(axis.normalized(), Vector3.UP.angle_to(d))


func _yacht(root: Node3D, at: Vector3) -> Node3D:
	var y := Node3D.new()
	y.position = at
	root.add_child(y)
	# Rumpf: 30 m, Bug nach +x, Wasserlinie bei y = 0 (Yacht liegt auf dem Wasser)
	var deck_at: Callable = _hull(y, 30.0, 3.6, 2.4, -1.4, 0.8, WorldLayout.WATER_Y - at.y,
			Color(0.97, 0.97, 0.96), Color(0.07, 0.18, 0.42), 0.4)
	for s: float in [1.0, -1.0]:
		var l := K.label(y, "MS DURCHMARSCH", Vector3(-6, 1.78, s * 3.48), 190, Color(0.1, 0.18, 0.4), 0.0 if s > 0.0 else PI)
		l.outline_size = 0
	# Aufbauten: Salon mit Fensterband, Flybridge mit Sonnendach
	var white := K.col(Color(0.97, 0.97, 0.96), 0.25)
	K.box(y, Vector3(-3, 3.55, 0), Vector3(13, 2.2, 5.2), white)
	K.box(y, Vector3(-3, 3.7, 0), Vector3(13.05, 0.9, 5.25), K.glass())
	var front := K.box(y, Vector3(3.75, 3.45, 0), Vector3(1.2, 1.9, 5.0), white)
	front.rotation.z = 0.5
	K.box(y, Vector3(-5, 4.95, 0), Vector3(8, 0.6, 4.6), white)
	K.box(y, Vector3(-5, 5.5, 0), Vector3(8.2, 0.08, 4.8), K.col(Color(0.85, 0.85, 0.82), 0.3))
	for p: Vector3 in [Vector3(-8.8, 5.2, 2.2), Vector3(-8.8, 5.2, -2.2), Vector3(-1.2, 5.2, 2.2), Vector3(-1.2, 5.2, -2.2)]:
		K.cyl(y, p + Vector3(0, 0.3, 0), 0.04, 0.6, K.col(Color(0.85, 0.86, 0.88), 0.18, 1.0), 6)
	K.box(y, Vector3(-5, 5.85, 0), Vector3(8.0, 0.05, 4.6), K.col(Color(0.12, 0.2, 0.38), 0.7))
	# Party: Lichterkette und Bierfässer am Heck
	for i in 12:
		var bulb := OmniLight3D.new()
		bulb.position = Vector3(-14 + i * 2.2, 6.2, 0)
		bulb.light_color = [Color(1, 0.4, 0.3), Color(0.4, 0.6, 1), Color(1, 0.85, 0.4)][i % 3]
		bulb.light_energy = 0.6
		bulb.omni_range = 3.0
		y.add_child(bulb)
	var steel := K.col(Color(0.72, 0.74, 0.76), 0.25, 0.9)
	for i in 4:
		var kx := -13.2 + (i % 2) * 0.75
		var kz := -1.2 + floorf(i / 2.0) * 2.4
		K.cyl(y, Vector3(kx, float(deck_at.call(kx)) + 0.45, kz), 0.3, 0.9, steel, 14)
	K.label(y, "Wer putzt, verliert!", Vector3(-5, 4.65, 2.33), 70, Color(0.6, 0.1, 0.1))
	# Der Braumeister steht vorn auf dem Vordeck, gut sichtbar vom Kai
	brewer_spot = at + Vector3(7.5, float(deck_at.call(7.5)), 0.9)
	# liegt vor Anker (keine Gangway: Hopfinger will niemanden an Bord lassen);
	# Ankerkette am Bug und Beiboot am Heck
	_rod(y, Vector3(13.5, float(deck_at.call(13.5)) - 0.6, 0.0), Vector3(17.0, WorldLayout.WATER_Y - at.y - 0.2, 0.0), 0.04,
			K.col(Color(0.25, 0.22, 0.2), 0.6, 0.8))
	var tender := Node3D.new()
	tender.position = Vector3(-18.5, 0.25, 0.8)
	y.add_child(tender)
	_hull(tender, 3.2, 0.75, 0.35, -0.45, 0.12, -0.25, Color(0.9, 0.9, 0.88), Color(0.07, 0.18, 0.42), 0.0)
	_obst_rect(Vector2(at.x, at.z), Vector2(15.5, 3.8))
	return y


# --------------------------------------------------------------------------
# Wegweiser, gesperrte Orte, Geheimnisse
# --------------------------------------------------------------------------

func _signposts() -> void:
	var root := Node3D.new()
	add_child(root)
	# [Ort, Text]
	var posts: Array = [
		[Vector3(-22, 0, -4), -0.3, "← Marktplatz 0,2 km\n→ Baustelle 0,2 km"],
		[Vector3(-22, 0, 114), 0.0, "← Stadion 0,2 km\n→ Matschrock 0,2 km\n↓ Autobahn"],
		[Vector3(-190, 0, -150), 0.6, "↓ Yachthafen 0,2 km"],
		[Vector3(198, 0, -146), -0.8, "→ Rastplatz Pinkelpause"],
		[Vector3(-102, 0, -150), 0.0, "↑ Oberkackenheim 3 km\n(Heimat von Klo-König Kalle)"],
	]
	for p: Array in posts:
		K.sign_board(root, p[0], p[1], p[2], Vector2(2.6, 1.0), Color(0.96, 0.96, 0.94), Color(0.05, 0.05, 0.05), 54)


func _locked() -> void:
	for i in world.sites.size():
		if world.site_unlocked[i]:
			continue
		var s: Dictionary = world.sites[i]
		var sp: Array = s["guest_spawn"]
		var p := Vector3(float(sp[0]) / 100.0 + 3.0, 0, float(sp[1]) / 100.0 + 2.0)
		var cost := float(s.get("unlock_cost", 0.0))
		var txt := "%s\n\n%s\n%s" % [tr(str(s["name"])), tr("SIGN_LOCKED"), Fmt.money(cost)]
		var board := K.sign_board(self, p, 0.0, txt, Vector2(3.2, 1.8), Color(0.08, 0.2, 0.42), Color(0.97, 0.97, 0.97), 64)
		_locked_signs[i] = board


func _on_site_opened(i: int) -> void:
	if _locked_signs.has(i):
		var n: Node3D = _locked_signs[i]
		n.queue_free()
		_locked_signs.erase(i)


## Geheimnisse draußen in der Welt (Rest sitzt direkt bei den Orten).
func _secrets() -> void:
	var root := Node3D.new()
	add_child(root)
	var gold := K.col(Color(1.0, 0.78, 0.3), 0.18, 1.0)
	# Excalibürste: die goldene Klobürste steckt im Stein, oben am Aussichtspunkt
	var at := _ground(_dry(Vector2(-243, 21)))
	var rock := K.model(root, "rock_moss_set_01", at + Vector3(0, -0.2, 0), 30.0, 2.2)
	if rock == null:
		K.cyl(root, at + Vector3(0, 0.4, 0), 0.9, 0.8, K.tex("rocky_terrain", 0.6), 7, 0.5)
	var brush := Node3D.new()
	brush.position = at + Vector3(0, 0.55, 0)
	brush.rotation = Vector3(0.18, 0.0, -0.12)
	root.add_child(brush)
	K.cyl(brush, Vector3(0, 0.45, 0), 0.025, 0.9, gold, 10)
	K.cyl(brush, Vector3(0, 0.93, 0), 0.05, 0.08, gold, 10)
	var head := K.cyl(brush, Vector3(0, 0.02, 0), 0.075, 0.16, gold, 12)
	head.scale = Vector3(1, 1, 1)
	var shine := OmniLight3D.new()
	shine.position = at + Vector3(0, 1.6, 0)
	shine.light_color = Color(1.0, 0.85, 0.5)
	shine.light_energy = 1.2
	shine.omni_range = 4.0
	root.add_child(shine)
	var sparkle := CPUParticles3D.new()
	sparkle.position = at + Vector3(0, 1.0, 0)
	sparkle.amount = 14
	sparkle.lifetime = 1.6
	sparkle.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	sparkle.emission_sphere_radius = 0.5
	sparkle.gravity = Vector3(0, 0.25, 0)
	sparkle.initial_velocity_max = 0.1
	var sm := QuadMesh.new()
	sm.size = Vector2(0.04, 0.04)
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	smat.albedo_color = Color(1.0, 0.9, 0.5)
	sm.material = smat
	sparkle.mesh = sm
	root.add_child(sparkle)
	K.sign_board(root, at + Vector3(2.2, 0, 1.0), -0.5, "Wer diese Bürste aus dem Stein zieht,\nsoll König aller Klos sein.", Vector2(2.0, 0.8), Color(0.35, 0.25, 0.15), Color(0.95, 0.88, 0.7), 46)
	_egg(brush, "brush", at + Vector3(0, 1.0, 0))
	_obst(Vector2(at.x, at.z), 1.1)
	# Das allererste Dixi der Welt, vergessen im Wald (1972, immer noch besetzt)
	at = _ground(_dry(Vector2(233, 24)))
	var old := Node3D.new()
	old.position = at
	old.rotation.y = -2.2
	root.add_child(old)
	var olive := K.tex("plastered_wall_02", 0.8, Color(0.42, 0.45, 0.3))
	K.box(old, Vector3(0, 1.05, 0), Vector3(1.1, 2.1, 1.1), olive)
	K.box(old, Vector3(0, 2.17, 0), Vector3(1.25, 0.14, 1.25), K.col(Color(0.3, 0.32, 0.22), 0.9))
	K.box(old, Vector3(0, 1.0, 0.56), Vector3(0.8, 1.85, 0.04), K.col(Color(0.36, 0.38, 0.25), 0.9))
	K.box(old, Vector3(0.28, 1.4, 0.59), Vector3(0.14, 0.06, 0.03), K.col(Color(0.7, 0.1, 0.05), 0.5))
	K.label(old, "BESETZT\nseit 1972", Vector3(0, 1.62, 0.585), 36, Color(0.12, 0.1, 0.06))
	var moss := K.tex("forest_leaves_04", 0.8, Color(0.4, 0.55, 0.25))
	K.box(old, Vector3(0.1, 2.26, 0.05), Vector3(1.0, 0.05, 0.9), moss)
	var flies := CPUParticles3D.new()
	flies.position = Vector3(0, 1.6, 0.4)
	flies.amount = 10
	flies.lifetime = 3.0
	flies.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	flies.emission_sphere_radius = 0.6
	flies.gravity = Vector3.ZERO
	flies.initial_velocity_min = 0.5
	flies.initial_velocity_max = 1.2
	flies.orbit_velocity_min = 0.4
	flies.orbit_velocity_max = 0.9
	var fm := SphereMesh.new()
	fm.radius = 0.008
	fm.height = 0.016
	fm.material = K.col(Color(0.03, 0.03, 0.03), 0.6)
	flies.mesh = fm
	old.add_child(flies)
	_egg(old, "old_dixi", at + Vector3(0, 1.0, 0))
	_obst(Vector2(at.x, at.z), 0.9)
	# Flaschenpost am See (Anglerplatz)
	at = _ground(_dry(Vector2(-374, -258)))
	K.model(root, "painted_wooden_bench", at + Vector3(2.2, 0, 0), 180.0)
	K.sign_board(root, at + Vector3(-1.8, 0, 0.5), 0.4, "Angeln verboten!\n(Hier wird reingepinkelt)", Vector2(1.8, 0.7), Color(0.95, 0.95, 0.92), Color(0.6, 0.05, 0.05), 46)
	var bottle := Node3D.new()
	bottle.position = at + Vector3(0, 0.07, 0)
	bottle.rotation = Vector3(0, 0.7, PI / 2.0)
	root.add_child(bottle)
	var bglass := StandardMaterial3D.new()
	bglass.albedo_color = Color(0.15, 0.4, 0.2, 0.55)
	bglass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bglass.roughness = 0.05
	bglass.metallic_specular = 0.9
	K.cyl(bottle, Vector3(0, 0, 0), 0.07, 0.24, bglass, 12)
	K.cyl(bottle, Vector3(0, 0.17, 0), 0.025, 0.1, bglass, 10, 0.02)
	K.cyl(bottle, Vector3(0, 0.0, 0), 0.04, 0.16, K.col(Color(0.9, 0.85, 0.7), 0.9), 8)
	_egg(bottle, "bottle", at + Vector3(0, 0.3, 0))
	# Hafenkatze am Ende vom Steg
	var cat := K.model(root, "concrete_cat_statue", Vector3(-226, 0.1, -337), 160.0, 1.0)
	if cat != null:
		_egg(cat, "cat", Vector3(-226, 0.5, -337))
	# Backstage-Pass hinter der Bühne
	at = Vector3(183, 0, 195)
	K.model(root, "outdoor_table_chair_set_01", at, 20.0)
	var pass_card := K.box(root, at + Vector3(0.1, 0.78, 0.1), Vector3(0.1, 0.005, 0.14), K.col(Color(0.9, 0.1, 0.5), 0.5), 0.3, false)
	K.label(root, "ALL ACCESS", at + Vector3(0.1, 0.785, 0.1), 14, Color(1, 1, 1)).rotation = Vector3(-PI / 2.0, 0.3, 0)
	K.sign_board(root, at + Vector3(-2.0, 0, -1.4), 0.3, "BACKSTAGE\nNur für Die Flitzkacke", Vector2(1.8, 0.8), Color(0.08, 0.08, 0.08), Color(0.95, 0.2, 0.5), 48)
	_egg(pass_card, "backstage", at + Vector3(0, 0.8, 0))
	_obst(Vector2(at.x, at.z), 1.1)


func _ground(p: Vector2) -> Vector3:
	return Vector3(p.x, env.ow.height_at(p.x, p.y), p.y)


## Nächster trockener Punkt (nicht im Teich): sucht in Ringen um p.
func _dry(p: Vector2) -> Vector2:
	var min_y := WorldLayout.WATER_Y + 0.9
	if env.ow.height_at(p.x, p.y) > min_y:
		return p
	for ring in range(1, 16):
		var rad := float(ring) * 4.0
		for k in 12:
			var q := p + Vector2.from_angle(TAU * k / 12.0) * rad
			if env.ow.height_at(q.x, q.y) > min_y:
				return q
	return p


## Sichtweite nach Größe: Kleinkram verschwindet früh, Gebäude bleiben lange sichtbar.
## Kleine Teile werfen keine Schatten (spart viel Zeichenarbeit).
func _optimize(n: Node) -> void:
	for c in n.get_children():
		if c is Light3D:
			var l := c as Light3D
			l.distance_fade_enabled = true
			l.distance_fade_begin = 90.0
			l.distance_fade_length = 20.0
		elif c is Label3D:
			(c as Label3D).visibility_range_end = 90.0
		elif c is MeshInstance3D:
			var mi := c as MeshInstance3D
			if mi.mesh != null:
				var sz := mi.mesh.get_aabb().size * mi.scale
				var big := maxf(sz.x, maxf(sz.y, sz.z))
				mi.visibility_range_end = 140.0 if big < 0.6 else (380.0 if big < 4.0 else 0.0)
				mi.visibility_range_end_margin = 10.0
				if big < 0.35:
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_optimize(c)


## Ein Geheimnis: Wer nah rangeht, findet es (siehe EasterEggs).
func _egg(node: Node3D, id: String, at: Vector3) -> void:
	node.set_meta("egg", id)
	EasterEggs.register(id, at)
