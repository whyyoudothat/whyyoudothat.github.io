class_name Dixi3D
extends Node3D
## Ein Dixi in 3D: Kunststoff-Kabine mit Tür, Innenleben, Schmutz, Fliegen und Gestank.
## Ursprung = Mitte der Vorderkante am Boden, Tür zeigt nach +z (zum Spieler).

const W := 1.12
const D := 1.16
const H := 2.2
const DOOR_W := 0.9
const DOOR_H := 1.96
const STAGE_COLORS: Array[Color] = [Color("8fd694"), Color("e8d36a"), Color("f0a24a"), Color("b6ff6b")]

var world: World
var dixi: Dixi
var _door: Node3D
## Tür-Physik: echte Toilettenkabinen haben eine vorgespannte Feder, die die Tür
## zuzieht, und ein Fangseil, das sie bei ~110° stoppt. Hier gerechnet als
## Winkel + Winkelgeschwindigkeit (eigenes Scharnier, kein Physik-Gelenk).
const DOOR_MAX := 1.92
const SPRING_PRE := 2.6  ## Vorspannung (rad/s²)
const SPRING_K := 3.2  ## je rad Öffnung zusätzlich
const DOOR_DAMP := 1.25
var door_ang: float = 0.0
var door_vel: float = 0.0
## Zielwinkel, solange jemand die Tür hält (-1 = niemand)
var _door_hold: float = -1.0
var _hold_t: float = 0.0
var _guest_soft: bool = false
var _creak: AudioStreamPlayer3D
var _wobble: float = 0.0
var _wobble_v: float = 0.0
var _player_holding: bool = false
var _indicator: StandardMaterial3D
var _plastic: Array[GeometryInstance3D] = []
var _tag: Label3D
var _bar_bg: MeshInstance3D
var _bar_fill: MeshInstance3D
var _flies: Array[MeshInstance3D] = []
var _haze: CPUParticles3D
var _t: float = 0.0
var _shown_dirt: float = 0.0
var _door_stickers: Array[Node3D] = []
## Ekel-Details je Dreckstufe (Index 1..3): Klopapier, Pfützen, Kacke, Schmiere
var _gross: Array[Node3D] = []
var _gross_stage: Array[int] = []
## Geräusche: wer drin ist, ist zu hören (Tür, Riegel, Stöhnen, Plumps, Spülpumpe)
var _was_occupied: bool = false
var _was_guest: bool = false
var _noise_t: float = 0.0
var _buzz: AudioStreamPlayer3D


func setup(p_world: World, p_dixi: Dixi) -> void:
	world = p_world
	dixi = p_dixi
	position = Space.to3(dixi.pos)
	_shown_dirt = dixi.dirt
	_build()
	_buzz = AudioStreamPlayer3D.new()
	_buzz.stream = Audio.loop_stream("flies")
	_buzz.bus = &"SFX"
	_buzz.unit_size = 1.2
	_buzz.max_distance = 14.0
	_buzz.volume_db = -14.0
	_buzz.position = Vector3(0, 1.4, 0.1)
	add_child(_buzz)


## Welt-Quader zum Anvisieren.
func hit_box() -> AABB:
	return AABB(position + Vector3(-W / 2.0, 0.0, -D), Vector3(W, H + 0.2, D + 0.05))


## Gast geht rein/raus: Tür wird aufgezogen; danach knallt die Feder sie zu,
## oder (manche Gäste) sie wird sanft zugehalten.
func open_briefly() -> void:
	if door_ang < 1.0:
		door_vel = maxf(door_vel, randf_range(3.2, 4.6))
	_guest_soft = randf() < 0.35
	_hold_t = randf_range(0.5, 0.9) if _guest_soft else 0.0


## Spieler an der Tür (Taste F): halten = langsam öffnen, kurz tippen = aufreißen
## bzw. eine offene Tür zuknallen. Besetzt: Tür rüttelt nur.
func player_door(phase: String) -> void:
	if dixi.occupant != null:
		if phase == "press":
			door_vel = 0.6
			_wobble_v += 0.05
			Audio.play_at("door_rattle", global_position + Vector3(0, 1.1, 0.1), self, -2.0, 0.08)
		return
	match phase:
		"press":
			_player_holding = true
		"hold":
			_player_holding = true
		"release_tap":
			_player_holding = false
			_door_hold = -1.0
			if door_ang < 0.6:
				door_vel = 6.2
				Audio.play_at("latch", global_position + Vector3(0, 1.1, 0.1), self, -6.0)
			else:
				door_vel = -7.5
		"release":
			_player_holding = false
			_door_hold = -1.0


func is_locked() -> bool:
	return dixi.occupant != null


func _build() -> void:
	var shader := load("res://shaders/dixi_plastic.gdshader") as Shader
	var grime := load("res://assets/3d/textures/grime/grime_0.jpg") as Texture2D
	var walls := _plastic_mat(shader, grime, Color(0.1, 0.29, 0.6), Vector3.ZERO)
	var door_mat := _plastic_mat(shader, grime, Color(0.11, 0.31, 0.63), Vector3(-DOOR_W / 2.0, 0.0, 0.0))
	# Gegossene Kabine: abgerundeter Umriss mit senkrechten Rippen an den Seiten,
	# vorne offen für die Tür (Türrahmen = die zwei Enden des Umrisses).
	var outline := _body_outline()
	var center := Vector2(0, -D / 2.0)
	var nrm := Loft.normals(outline, false, center)
	var inner := Loft.offset(outline, nrm, -0.04)
	var st := Loft.begin()
	Loft.wall(st, outline, nrm, 0.1, H, false)
	Loft.wall(st, inner, Loft.normals(inner, false, center), 0.1, H, false, true)
	# Stirnseiten des Türrahmens
	for k: int in [0, outline.size() - 1]:
		var a := Vector3(outline[k].x, 0.0, outline[k].y)
		var b := Vector3(inner[k].x, 0.0, inner[k].y)
		var face := Vector3(-signf(a.x), 0, 0)
		Loft.tri(st, a + Vector3(0, 0.1, 0), b + Vector3(0, 0.1, 0), b + Vector3(0, H, 0), face, face, face, face)
		Loft.tri(st, a + Vector3(0, 0.1, 0), b + Vector3(0, H, 0), a + Vector3(0, H, 0), face, face, face, face)
	var body_node := MeshKit.node(Loft.commit(st, walls))
	add_child(body_node)
	_plastic.append(body_node)
	# Sturz über der Tür (gehört zur Kabine)
	var header := MeshKit.node(MeshKit.boxes([
		[Vector3(0, (DOOR_H + 0.12 + H) / 2.0, -0.03), Vector3(W - 0.08, H - DOOR_H - 0.12, 0.06)],
	], walls))
	add_child(header)
	_plastic.append(header)
	# Sockel: dunkle Bodenwanne mit Kufen
	var base_mat := MeshKit.mat(Color(0.13, 0.17, 0.22), 0.7)
	var base_lo := Loft.rounded_rect(W + 0.07, D + 0.07, 0.09, 0, -D / 2.0)
	var base_hi := Loft.rounded_rect(W + 0.05, D + 0.05, 0.08, 0, -D / 2.0)
	var sb := Loft.begin()
	Loft.band(sb, base_lo, 0.0, base_hi, 0.12, center)
	Loft.cap(sb, base_hi, 0.12, true)
	add_child(MeshKit.node(Loft.commit(sb, base_mat)))
	# Dach: helle, leicht durchscheinende Kuppel mit Krempe und Lüftungsrohr
	var roof_mat := StandardMaterial3D.new()
	roof_mat.albedo_color = Color(0.9, 0.91, 0.88)
	roof_mat.roughness = 0.4
	roof_mat.backlight_enabled = true
	roof_mat.backlight = Color(0.35, 0.33, 0.28)
	# Krempe: abgerundete, leicht überstehende Platte
	var brim := Loft.rounded_rect(W + 0.1, D + 0.1, 0.1, 0, -D / 2.0)
	var sr := Loft.begin()
	Loft.cap(sr, brim, H - 0.02, false)
	Loft.band(sr, brim, H - 0.02, brim, H + 0.06, center)
	Loft.cap(sr, brim, H + 0.06, true)
	add_child(MeshKit.node(Loft.commit(sr, roof_mat)))
	# Kuppel: flache Halbkugel, auf die Kabinengröße gestreckt
	var dome := SphereMesh.new()
	dome.radius = 0.5
	dome.height = 0.5
	dome.is_hemisphere = true
	dome.radial_segments = 32
	dome.rings = 8
	dome.material = roof_mat
	var dome_node := MeshKit.node(dome, Vector3(0, H + 0.055, -D / 2.0))
	dome_node.scale = Vector3(W - 0.02, 0.42, D - 0.02)
	add_child(dome_node)
	var pipe := CylinderMesh.new()
	pipe.top_radius = 0.05
	pipe.bottom_radius = 0.05
	pipe.height = 0.32
	pipe.material = MeshKit.mat(Color(0.2, 0.22, 0.24), 0.6)
	add_child(MeshKit.node(pipe, Vector3(W / 2.0 - 0.22, H + 0.3, -D + 0.24)))
	var pipe_cap := CylinderMesh.new()
	pipe_cap.top_radius = 0.02
	pipe_cap.bottom_radius = 0.09
	pipe_cap.height = 0.06
	pipe_cap.material = pipe.material
	add_child(MeshKit.node(pipe_cap, Vector3(W / 2.0 - 0.22, H + 0.48, -D + 0.24)))
	# Lüftungsschlitze oben an den Seiten
	var dark := MeshKit.mat(Color(0.05, 0.06, 0.07), 0.9)
	var vents: Array = []
	for side: float in [-1.0, 1.0]:
		for i in 6:
			vents.append([Vector3(side * (W / 2.0 + 0.003), H - 0.2, -0.28 - i * 0.1), Vector3(0.012, 0.16, 0.04)])
	add_child(MeshKit.node(MeshKit.boxes(vents, dark)))
	_build_stickers()
	_build_inside()
	_build_door(door_mat)
	_build_tag()
	_build_flies()
	_build_haze()
	_build_gross()
	add_child(MeshKit.blob_shadow(1.0, 0.5))


## Umriss der Kabine von oben: vorne links am Türrahmen anfangen, außen herum
## bis vorne rechts. Seitenwände mit gegossenen senkrechten Rippen.
func _body_outline() -> PackedVector2Array:
	var r := 0.09
	var frame := 0.1
	var pts := PackedVector2Array()
	var hw := W / 2.0
	pts.append(Vector2(-hw + frame, 0.0))
	_arc(pts, Vector2(-hw + r, -r), r, PI / 2.0, PI)
	_ribs(pts, -hw, -r, -D + r, -1.0)
	_arc(pts, Vector2(-hw + r, -D + r), r, PI, PI * 1.5)
	_arc(pts, Vector2(hw - r, -D + r), r, PI * 1.5, TAU)
	_ribs(pts, hw, -D + r, -r, 1.0)
	_arc(pts, Vector2(hw - r, -r), r, 0.0, PI / 2.0)
	pts.append(Vector2(hw - frame, 0.0))
	return pts


func _arc(pts: PackedVector2Array, c: Vector2, r: float, a0: float, a1: float) -> void:
	for s in 5:
		var a := lerpf(a0, a1, float(s) / 4.0)
		pts.append(c + Vector2(cos(a), sin(a)) * r)


## Senkrechte Rippen auf einer Seitenwand (x fest, z von z0 nach z1).
func _ribs(pts: PackedVector2Array, x: float, z0: float, z1: float, out: float) -> void:
	var n := 4
	for i in n:
		var zc := lerpf(z0, z1, (float(i) + 0.5) / float(n))
		var dir := signf(z1 - z0)
		for k: Array in [[-0.05, 0.0], [-0.03, 0.018], [0.03, 0.018], [0.05, 0.0]]:
			pts.append(Vector2(x + out * float(k[1]), zc + dir * float(k[0])))


## Aufkleber: WC-Schild und Hinweis an der Tür (kein echtes Firmenlogo).
func _build_stickers() -> void:
	var plate := MeshKit.mat(Color(0.95, 0.95, 0.93), 0.5)
	var sign_node := MeshKit.node(MeshKit.boxes([[Vector3(0, 0, 0), Vector3(0.24, 0.24, 0.004)]], plate))
	sign_node.position = Vector3(DOOR_W / 2.0, 1.62, 0.026)
	_door_stickers.append(sign_node)
	var wc := Label3D.new()
	wc.text = "WC"
	wc.font_size = 64
	wc.pixel_size = 0.0022
	wc.modulate = Color(0.1, 0.25, 0.5)
	wc.outline_size = 0
	wc.position = Vector3(DOOR_W / 2.0, 1.62, 0.03)
	wc.shaded = true
	_door_stickers.append(wc)
	var info := Label3D.new()
	info.text = "MOBIL-WC\nService 24h"
	info.font_size = 32
	info.pixel_size = 0.0018
	info.modulate = Color(0.92, 0.95, 1.0, 0.9)
	info.outline_size = 0
	info.position = Vector3(DOOR_W / 2.0, 0.62, 0.03)
	info.shaded = true
	_door_stickers.append(info)


func _plastic_mat(shader: Shader, grime: Texture2D, color: Color, offset: Vector3) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("base_color", color)
	m.set_shader_parameter("grime", grime)
	m.set_shader_parameter("height", H)
	m.set_shader_parameter("offset", offset)
	return m


func _build_inside() -> void:
	var floor_mat := MeshKit.mat(Color(0.12, 0.14, 0.16), 0.8)
	add_child(MeshKit.node(MeshKit.boxes([[Vector3(0, 0.11, -D / 2.0), Vector3(W - 0.1, 0.02, D - 0.1)]], floor_mat)))
	# Tank-Sockel aus Kunststoff mit eingelassenem Sitzring und hochgeklapptem Deckel
	var tank := MeshKit.mat(Color(0.1, 0.27, 0.55), 0.45)
	add_child(MeshKit.node(MeshKit.boxes([[Vector3(0, 0.35, -D + 0.32), Vector3(W - 0.1, 0.48, 0.56)]], tank)))
	var seat_mat := MeshKit.mat(Color(0.86, 0.87, 0.85), 0.35)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.12
	ring.outer_radius = 0.19
	ring.rings = 24
	ring.ring_segments = 8
	ring.material = seat_mat
	var ring_node := MeshKit.node(ring, Vector3(0, 0.6, -D + 0.36))
	ring_node.scale = Vector3(1.0, 0.25, 1.15)
	add_child(ring_node)
	var hole := CylinderMesh.new()
	hole.top_radius = 0.12
	hole.bottom_radius = 0.1
	hole.height = 0.02
	hole.material = MeshKit.mat(Color(0.02, 0.02, 0.02), 1.0)
	add_child(MeshKit.node(hole, Vector3(0, 0.595, -D + 0.36)))
	var lid := MeshKit.node(MeshKit.boxes([[Vector3(0, 0.2, 0), Vector3(0.38, 0.42, 0.025)]], seat_mat), Vector3(0, 0.6, -D + 0.12))
	lid.rotation.x = deg_to_rad(-8.0)
	add_child(lid)
	# Urinal-Rinne an der Seitenwand
	add_child(MeshKit.node(MeshKit.boxes([[Vector3(-W / 2.0 + 0.1, 0.85, -0.55), Vector3(0.12, 0.3, 0.3)]], tank)))
	# Papierrolle
	var paper := CylinderMesh.new()
	paper.top_radius = 0.06
	paper.bottom_radius = 0.06
	paper.height = 0.11
	paper.material = MeshKit.mat(Color(0.95, 0.95, 0.93), 0.9)
	var roll := MeshKit.node(paper, Vector3(W / 2.0 - 0.12, 0.95, -0.7))
	roll.rotation.z = PI / 2.0
	add_child(roll)


func _build_door(door_mat: ShaderMaterial) -> void:
	_door = Node3D.new()
	_door.position = Vector3(-DOOR_W / 2.0, 0.0, -0.01)
	add_child(_door)
	var parts: Array = [[Vector3(DOOR_W / 2.0, 0.12 + DOOR_H / 2.0, 0), Vector3(DOOR_W, DOOR_H, 0.045)]]
	for y: float in [0.45, 0.95, 1.45, 1.85]:
		parts.append([Vector3(DOOR_W / 2.0, y, 0.026), Vector3(DOOR_W - 0.16, 0.035, 0.012)])
	var door_node := MeshKit.node(MeshKit.boxes(parts, door_mat))
	_door.add_child(door_node)
	for n in _door_stickers:
		_door.add_child(n)
	_plastic.append(door_node)
	var metal := MeshKit.mat(Color(0.55, 0.56, 0.58), 0.35, 0.9)
	_door.add_child(MeshKit.node(MeshKit.boxes([
		[Vector3(DOOR_W - 0.09, 1.02, 0.045), Vector3(0.04, 0.16, 0.045)],
		[Vector3(0.02, 0.5, 0.02), Vector3(0.03, 0.12, 0.05)],
		[Vector3(0.02, 1.6, 0.02), Vector3(0.03, 0.12, 0.05)],
	], metal)))
	# Frei/Besetzt-Anzeige am Schloss
	_indicator = MeshKit.mat(Color(0.2, 0.8, 0.3), 0.4)
	_indicator.emission_enabled = true
	_indicator.emission = Color(0.2, 0.8, 0.3)
	_indicator.emission_energy_multiplier = 0.6
	_door.add_child(MeshKit.node(MeshKit.boxes([[Vector3(DOOR_W - 0.09, 1.16, 0.05), Vector3(0.05, 0.03, 0.02)]], _indicator)))


func _build_tag() -> void:
	_tag = Label3D.new()
	_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_tag.position = Vector3(0, H + 0.75, -D / 2.0)
	_tag.font_size = 44
	_tag.outline_size = 10
	_tag.pixel_size = 0.004
	_tag.no_depth_test = false
	_tag.modulate = Color.WHITE
	_tag.outline_modulate = Color(0, 0, 0, 0.75)
	add_child(_tag)
	var mk := func(color: Color, offset: float) -> MeshInstance3D:
		var q := QuadMesh.new()
		q.size = Vector2(0.9, 0.07)
		q.center_offset = Vector3(offset, 0, 0)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = color
		m.no_depth_test = true
		m.render_priority = 2
		q.material = m
		var mi := MeshInstance3D.new()
		mi.mesh = q
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = Vector3(0, H + 0.5, -D / 2.0)
		return mi
	_bar_bg = mk.call(Color(0, 0, 0, 0.55), 0.0)
	add_child(_bar_bg)
	_bar_fill = mk.call(Color(0.35, 0.8, 1.0, 0.95), 0.45)
	_bar_fill.position.x = -0.45
	(_bar_fill.mesh as QuadMesh).material.render_priority = 3
	add_child(_bar_fill)


func _build_flies() -> void:
	var q := QuadMesh.new()
	q.size = Vector2(0.022, 0.022)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = MeshKit.soft_dot(16, Color(0.02, 0.02, 0.02, 1), Color(0, 0, 0, 0))
	q.material = m
	for i in 18:
		var f := MeshInstance3D.new()
		f.mesh = q
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		f.visible = false
		add_child(f)
		_flies.append(f)


## Kacke, Klopapier und Pfützen: je dreckiger, desto mehr (eklig, aber witzig).
func _build_gross() -> void:
	var seed_base := dixi.index * 31 + 7
	var g1 := _gross_node(1, self)
	var g2 := _gross_node(2, self)
	var g3 := _gross_node(3, self)
	var d2 := _gross_node(2, _door)
	var d3 := _gross_node(3, _door)
	var floor_y := 0.123
	var hw := W / 2.0
	# Stufe 1 (benutzt): Klopapier auf dem Boden, kleine Pfütze
	Gross.paper_strip(g1, Vector3(0.18, floor_y, -0.35), 0.32, seed_base)
	Gross.decal_quad(g1, Vector3(-0.12, floor_y, -0.42), Vector2(0.45, 0.4), Gross.pee_texture(), Vector3.UP, true)
	# Stufe 2 (voll): Haufen schaut aus dem Loch, mehr Papier, Schmiere am Sitz,
	# außen ein brauner Handabdruck an der Tür
	Gross.pile(g2, Vector3(0, 0.585, -D + 0.36), 0.3, seed_base + 1)
	Gross.paper_strip(g2, Vector3(-0.3, floor_y, -0.6), 0.4, seed_base + 2)
	Gross.paper_strip(g2, Vector3(0.05, 0.6, -D + 0.62), 0.22, seed_base + 3)
	Gross.decal_quad(g2, Vector3(-hw + 0.047, 0.95, -0.62), Vector2(0.35, 0.45), Gross.smear_texture(), Vector3.RIGHT, false)
	var hand := Gross.decal_quad(d2, Vector3(DOOR_W - 0.24, 1.18, 0.05), Vector2(0.2, 0.2), Gross.hand_texture(), Vector3.BACK, false)
	hand.rotation.z = 0.35
	# Stufe 3 (Biohazard): Haufen auf dem Sitz, Wurst am Boden, Schmiere innen und außen,
	# Handabdrücke, ein Haufen vor der Tür (jemand hat es nicht mehr geschafft),
	# Schuhabdrücke, die davon weglaufen, und eine Klopapier-Schleppe unter der Tür durch
	Gross.pile(g3, Vector3(0.02, 0.6, -D + 0.33), 1.0, seed_base + 4)
	var stray := Gross.pile(g3, Vector3(0.2, floor_y, -0.28), 0.15, seed_base + 5)
	stray.rotation.y = 1.2
	Gross.decal_quad(g3, Vector3(0.1, 1.25, -D + 0.047), Vector2(0.5, 0.6), Gross.smear_texture(), Vector3.BACK, false)
	Gross.decal_quad(g3, Vector3(hw - 0.047, 1.1, -0.5), Vector2(0.4, 0.55), Gross.smear_texture(), Vector3.LEFT, false)
	# außen an den Seitenwänden
	Gross.decal_quad(g3, Vector3(hw + 0.03, 0.95, -0.35), Vector2(0.5, 0.7), Gross.smear_texture(), Vector3.RIGHT, false)
	var side_hand := Gross.decal_quad(g3, Vector3(hw + 0.031, 1.3, -0.15), Vector2(0.2, 0.2), Gross.hand_texture(), Vector3.RIGHT, false)
	side_hand.rotate_object_local(Vector3.FORWARD, -0.5)
	Gross.decal_quad(g3, Vector3(-hw - 0.03, 0.55, -0.7), Vector2(0.45, 0.5), Gross.smear_texture(), Vector3.LEFT, false)
	# vor der Tür: Pfützen, Haufen, Papier, Schuhspuren
	Gross.decal_quad(g3, Vector3(0, 0.012, 0.5), Vector2(0.9, 0.7), Gross.pee_texture(), Vector3.UP, true)
	Gross.decal_quad(g3, Vector3(0.05, 0.014, 0.22), Vector2(0.8, 0.42), Gross.smear_texture(), Vector3.UP, true)
	Gross.pile(g3, Vector3(0.5, 0.0, 0.62), 0.75, seed_base + 8)
	var trail := Gross.paper_strip(g3, Vector3(-0.15, 0.016, 0.02), 1.1, seed_base + 6)
	trail.rotation.y = -PI / 2.0 + 0.25
	var foot := Vector3(0.62, 0.016, 0.9)
	for k in 5:
		var side := -1.0 if k % 2 == 0 else 1.0
		var step := Gross.decal_quad(g3, foot + Vector3(side * 0.09, 0.001 * k, 0.0), Vector2(0.11, 0.26), Gross.shoe_texture(), Vector3.UP, false)
		step.rotation.y = 0.18
		var m := (step.mesh as QuadMesh).material as StandardMaterial3D
		m.albedo_color = Color(1, 1, 1, 1.0 - float(k) * 0.17)
		foot += Vector3(0.12, 0.0, 0.5)
	# an der Tür außen: große Schmiere, zwei Handabdrücke, Papier am Schuh-Niveau
	Gross.decal_quad(d3, Vector3(DOOR_W - 0.2, 0.98, 0.05), Vector2(0.42, 0.55), Gross.smear_texture(), Vector3.BACK, false)
	Gross.decal_quad(d3, Vector3(DOOR_W * 0.45, 0.42, 0.05), Vector2(0.55, 0.4), Gross.smear_texture(), Vector3.BACK, false)
	var h2 := Gross.decal_quad(d3, Vector3(DOOR_W - 0.36, 1.42, 0.051), Vector2(0.2, 0.2), Gross.hand_texture(), Vector3.BACK, false)
	h2.rotation.z = -0.25
	var h3 := Gross.decal_quad(d3, Vector3(0.3, 1.05, 0.051), Vector2(0.19, 0.19), Gross.hand_texture(), Vector3.BACK, false)
	h3.rotation.z = 0.6
	Gross.paper_strip(d3, Vector3(0.3, 0.13, 0.02), 0.35, seed_base + 7)


## Ein Ekel-Knoten, der ab einer Dreckstufe sichtbar wird.
func _gross_node(stage: int, parent: Node3D) -> Node3D:
	var g := Node3D.new()
	g.visible = false
	parent.add_child(g)
	_gross.append(g)
	_gross_stage.append(stage)
	return g


func _build_haze() -> void:
	_haze = CPUParticles3D.new()
	_haze.amount = 14
	_haze.lifetime = 3.5
	_haze.position = Vector3(0, 0.9, 0.25)
	_haze.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_haze.emission_box_extents = Vector3(0.5, 0.5, 0.2)
	_haze.direction = Vector3(0, 1, 0.3)
	_haze.spread = 25.0
	_haze.initial_velocity_min = 0.1
	_haze.initial_velocity_max = 0.3
	_haze.gravity = Vector3(0, 0.05, 0)
	_haze.scale_amount_min = 1.0
	_haze.scale_amount_max = 2.2
	var q := QuadMesh.new()
	q.size = Vector2(0.6, 0.6)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = MeshKit.soft_dot(64, Color(1, 1, 1, 1), Color(1, 1, 1, 0))
	q.material = m
	_haze.mesh = q
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.6, 0.65, 0.3, 0.0))
	ramp.add_point(0.3, Color(0.6, 0.65, 0.3, 0.12))
	ramp.set_color(ramp.get_point_count() - 1, Color(0.6, 0.65, 0.3, 0.0))
	_haze.color_ramp = ramp
	_haze.emitting = false
	add_child(_haze)


func _being_cleaned() -> bool:
	for a: Actor in [world.player] + world.workers:
		if a.task_dixi == dixi and a.state == Actor.State.WORKING:
			return true
	return false


func _process(delta: float) -> void:
	_t += delta
	var st := dixi.stage()
	_shown_dirt = move_toward(_shown_dirt, dixi.dirt, delta * 3.0)
	for g in _plastic:
		g.set_instance_shader_parameter("dirt", clampf(_shown_dirt / 2.6, 0.0, 1.0))
	_door_physics(delta)
	var busy := dixi.occupant != null
	var c := Color(0.9, 0.15, 0.1) if busy else Color(0.2, 0.8, 0.3)
	_indicator.albedo_color = c
	_indicator.emission = c
	# Schild und Fortschritt
	if st > 0:
		var stage_info: Dictionary = world.data.stage(st)
		var reward: float = world.dixi_reward(dixi, st)
		_tag.text = "%s  %s" % [tr(str(stage_info["name"])), Fmt.money(reward)]
		_tag.modulate = STAGE_COLORS[st]
	else:
		_tag.text = tr("STAGE_CLEAN")
		_tag.modulate = STAGE_COLORS[0]
	# Schild: aus der Nähe ausblenden (das Fadenkreuz zeigt es dann), aus der Ferne größer
	var cam := get_viewport().get_camera_3d()
	var dist := 8.0
	if cam != null:
		dist = cam.global_position.distance_to(_tag.global_position)
	_tag.modulate.a = 0.85 * clampf((dist - 3.2) / 1.5, 0.0, 1.0)
	_tag.visible = _tag.modulate.a > 0.01
	_tag.scale = Vector3.ONE * clampf(dist / 7.0, 0.7, 2.2)
	var need: float = float(world.data.stage(st)["clean_time"]) if st > 0 else 1.0
	var frac := clampf(dixi.progress / maxf(need, 0.01), 0.0, 1.0)
	_bar_bg.visible = frac > 0.0
	_bar_fill.visible = frac > 0.0
	_bar_fill.scale.x = maxf(frac, 0.001)
	# Fliegen: mehr bei mehr Dreck
	var n_flies := [0, 3, 8, 18][st] as int
	for i in _flies.size():
		var f := _flies[i]
		f.visible = i < n_flies
		if f.visible:
			var k := _t * (1.3 + (i % 5) * 0.23) + i * 1.7
			if st >= 3 and i >= 10:
				# ein Teil kreist um den Haufen vor der Tür
				f.position = Vector3(0.5 + sin(k * 1.4) * 0.22, 0.12 + absf(sin(k * 2.1 + i)) * 0.25,
						0.62 + cos(k * 1.1) * 0.2)
			else:
				f.position = Vector3(sin(k) * 0.55 + sin(k * 2.3) * 0.12, 1.2 + sin(k * 1.7 + i) * 0.5 + (i % 3) * 0.2,
						0.25 + cos(k * 0.9) * 0.35)
	_haze.emitting = st >= 3
	_sounds(delta, st, dist)


func _door_physics(delta: float) -> void:
	var held := _being_cleaned() and dixi.occupant == null
	if held:
		_door_hold = 1.72
	elif _player_holding and dixi.occupant == null:
		# langsam aufdrücken, solange F gehalten wird
		_door_hold = minf(maxf(_door_hold, door_ang) + delta * 0.85, DOOR_MAX - 0.05)
	elif _hold_t > 0.0:
		# höflicher Gast: hält die Tür kurz und lässt sie sanft zugleiten
		_hold_t -= delta
		_door_hold = 0.0 if door_ang > 0.05 else -1.0
	else:
		_door_hold = -1.0
	var steps := clampi(int(ceil(delta / 0.008)), 1, 8)
	var dt := delta / steps
	for i in steps:
		var acc := 0.0
		if door_ang > 0.0005 or door_vel > 0.0:
			acc -= SPRING_PRE + SPRING_K * door_ang
		acc -= DOOR_DAMP * door_vel
		if _door_hold >= 0.0:
			# Hand am Türgriff: hält gegen die Feder (PD-Regler)
			acc += SPRING_PRE + SPRING_K * door_ang
			acc += (_door_hold - door_ang) * 28.0 - door_vel * 7.5
		door_vel += acc * dt
		door_ang += door_vel * dt
		if door_ang <= 0.0 and door_vel < 0.0:
			_door_hit_frame(-door_vel)
			door_ang = 0.0
		elif door_ang >= DOOR_MAX and door_vel > 0.0:
			# Fangseil stoppt die Tür
			if door_vel > 0.8:
				Audio.play_at("door_stop", global_position + Vector3(-DOOR_W, 1.1, 0.6), self, linear_to_db(clampf(door_vel / 6.0, 0.15, 1.0)) - 4.0, 0.1)
			door_ang = DOOR_MAX
			door_vel = -door_vel * 0.28
	_door.rotation.y = -door_ang
	# Kabine wackelt nach einem Knall
	_wobble_v += (-260.0 * _wobble - 9.0 * _wobble_v) * delta
	_wobble += _wobble_v * delta
	rotation.x = _wobble
	# Quietschendes Scharnier: lauter und höher, je schneller die Tür schwingt
	var sp := absf(door_vel)
	var want_creak := sp > 0.12 and door_ang > 0.02
	if want_creak:
		if _creak == null:
			_creak = AudioStreamPlayer3D.new()
			_creak.stream = Audio.loop_stream("creak")
			_creak.bus = &"SFX"
			_creak.unit_size = 2.5
			_creak.max_distance = 30.0
			_creak.position = Vector3(-DOOR_W / 2.0, 1.2, 0.0)
			add_child(_creak)
		if not _creak.playing:
			_creak.play(randf() * 1.2)
		_creak.volume_db = lerpf(-30.0, -9.0, clampf(sp / 3.0, 0.0, 1.0))
		_creak.pitch_scale = lerpf(0.75, 1.15, clampf(sp / 4.0, 0.0, 1.0))
	elif _creak != null and _creak.playing:
		_creak.volume_db -= delta * 120.0
		if _creak.volume_db < -40.0:
			_creak.stop()


## Tür schlägt in den Rahmen: Knall je nach Tempo, leises Klicken beim sanften Schließen.
func _door_hit_frame(speed: float) -> void:
	var at := global_position + Vector3(0, 1.1, 0.1)
	if speed > 1.2:
		var vol := linear_to_db(clampf(speed / 5.0, 0.2, 1.0)) + 1.0
		Audio.play_at("door_bang", at, self, vol, 0.07, 6.0, 90.0)
		_wobble_v += speed * 0.012
		door_vel = speed * 0.16 if speed > 2.5 else 0.0
		if door_vel == 0.0:
			Audio.play_at("latch", at, self, -8.0)
	elif speed > 0.15:
		Audio.play_at("latch", at, self, lerpf(-14.0, -6.0, speed / 1.2))
		door_vel = 0.0
	else:
		door_vel = 0.0


func _sounds(delta: float, st: int, dist: float) -> void:
	# Fliegensummen bei dreckigen Dixis, nur in der Nähe
	var buzz_on := st >= 1 and dist < 14.0
	if buzz_on and not _buzz.playing:
		_buzz.play(randf() * 2.5)
	elif not buzz_on and _buzz.playing:
		_buzz.stop()
	_buzz.volume_db = [-40.0, -20.0, -13.0, -8.0][st]
	var occ := dixi.occupant
	var guest := occ != null and occ is Guest
	var occupied := occ != null
	var door := global_position + Vector3(0, 1.1, 0.1)
	if occupied != _was_occupied:
		_was_occupied = occupied
		if occupied:
			_was_guest = guest
			if guest and dist < 40.0:
				# Riegel wird von innen zugeschoben
				get_tree().create_timer(1.3).timeout.connect(func() -> void:
					if is_inside_tree():
						Audio.play_at("latch", door, self, -6.0))
				_noise_t = randf_range(1.8, 3.0)
		elif _was_guest and dist < 40.0:
			Audio.play_at("flush", door, self, -6.0, 0.05)
	if guest and dist < 30.0:
		_noise_t -= delta
		if _noise_t <= 0.0:
			_noise_t = randf_range(2.0, 5.5)
			var pick: String = ["grunt", "fart", "plop", "plop", "pee", "paper", "grunt", "burp"][randi() % 8]
			Audio.play_at(pick, door, self, -4.0 if pick != "pee" else -9.0, 0.12)
	for i in _gross.size():
		_gross[i].visible = st >= _gross_stage[i]
