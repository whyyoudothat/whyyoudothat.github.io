class_name Kickables
extends Node3D
## Sachen zum Umstoßen: Dosen, Flaschen, Becher, Leitkegel, Stühle, Tonnen.
##
## Kleine eigene Physik statt Physik-Engine (die Welt hat keine Kollisions-
## Formen): jedes Ding hat Fußpunkt, Geschwindigkeit und einen Kippwinkel um
## die Standkante. Beim Anstoßen rutscht es, springt leicht hoch und kippt,
## wenn der Stoß den Kipp-Punkt überschreitet (Schwerpunkt über der Kante),
## sonst wackelt es zurück. Liegende runde Dinge rollen. Aufprall macht das
## passende Geräusch. Schlafende Dinge kosten keine Rechenzeit.

const GRAVITY := 9.81
const SMALL: Array[String] = ["can", "bottle", "cup"]
const LITTER: Array[String] = ["can", "cup", "can", "bottle"]
const FOOT_R := 0.26  ## Radius des Fußes / Schienbeins der Spielfigur
const ACTIVE_DIST := 70.0

## Art -> [Radius, Höhe, Masse, Schwerpunkt-Höhe (Anteil), Liegewinkel, rund, Geräusch, Reibung]
const KINDS := {
	"can": [0.034, 0.115, 0.03, 0.5, PI * 0.5, true, "can", 2.2],
	"bottle": [0.034, 0.25, 0.35, 0.38, PI * 0.5, true, "drop_bottle", 2.4],
	"cup": [0.045, 0.11, 0.01, 0.45, PI * 0.5, true, "drop_cup", 3.0],
	"cone": [0.19, 0.5, 0.9, 0.3, 1.25, false, "drop_plastic", 4.5],
	"chair": [0.27, 0.8, 2.5, 0.45, 1.2, false, "drop_plastic", 5.5],
	"sign": [0.2, 0.62, 0.8, 0.45, 1.3, false, "drop_plastic", 5.0],
	"bin": [0.3, 1.0, 7.0, 0.5, PI * 0.5, false, "hit_bin", 6.0],
	"crate": [0.22, 0.3, 1.5, 0.5, PI * 0.5, false, "drop_plastic_metal", 6.0],
}


class Item extends RefCounted:
	var node: Node3D
	var kind: String
	var pos := Vector3.ZERO  ## Fußpunkt (Mitte der Standfläche)
	var vel := Vector3.ZERO
	var yaw: float = 0.0
	var tilt: float = 0.0  ## 0 = steht, Liegewinkel = liegt
	var tilt_v: float = 0.0
	var tilt_dir: float = 0.0  ## Richtung, in die es kippt
	var roll: float = 0.0
	var r: float = 0.1
	var h: float = 0.3
	var mass: float = 1.0
	var cg: float = 0.5
	var lie: float = PI * 0.5
	var is_round: bool = false
	var sound: String = ""
	var fric: float = 3.0
	var awake: bool = false
	var grounded: bool = true
	var sleep_t: float = 0.0
	var hit_cd: float = 0.0


var env: FestivalEnv
var world: World
var van: Van3D  ## setzt die Spielszene, wenn der Wagen gebaut ist
var items: Array[Item] = []
var kicks: int = 0  ## Zähler (Statistik / Tests)
var _last_player := Vector2.INF
var _player_v := Vector2.ZERO
var _mats: Dictionary = {}
var _meshes: Dictionary = {}
var _rng := RandomNumberGenerator.new()


func setup(p_env: FestivalEnv) -> void:
	env = p_env
	world = p_env.world
	_rng.seed = 9137
	_scatter()


## Ein vorhandenes Modell (z. B. Plastikstuhl) umstoßbar machen.
func add(node: Node3D, kind: String) -> Item:
	var it := Item.new()
	var k: Array = KINDS[kind]
	it.node = node
	it.kind = kind
	it.r = float(k[0])
	it.h = float(k[1])
	it.mass = float(k[2])
	it.cg = float(k[3])
	it.lie = float(k[4])
	it.is_round = bool(k[5])
	it.sound = String(k[6])
	it.fric = float(k[7])
	var gp := node.global_position
	it.yaw = node.global_rotation.y
	it.pos = Vector3(gp.x, Surface.floor_at(Vector2(gp.x, gp.z)), gp.z)
	node.top_level = true
	items.append(it)
	_apply(it)
	return it


## Neues Ding aus eigenem Mesh erzeugen.
func spawn(kind: String, at: Vector2, yaw: float = NAN, lying: bool = false) -> Item:
	var n := MeshInstance3D.new()
	n.mesh = _mesh(kind)
	if kind == "can":
		var cols: Array[Color] = [Color(0.75, 0.76, 0.78), Color(0.1, 0.42, 0.18), Color(0.62, 0.08, 0.06), Color(0.08, 0.2, 0.5), Color(0.85, 0.65, 0.12)]
		n.material_override = _mat("can_%d" % (_rng.randi() % cols.size()), cols[_rng.randi() % cols.size()], 0.32, 0.9)
	elif kind == "cup":
		n.material_override = _mat("cup_red", Color(0.7, 0.05, 0.05), 0.45, 0.0) if _rng.randf() < 0.5 else _mat("cup_white", Color(0.9, 0.9, 0.88), 0.45, 0.0)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if kind in ["cone", "bin"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end = 45.0 if kind in ["can", "bottle", "cup"] else 120.0
	add_child(n)
	n.position = Vector3(at.x, 0, at.y)
	n.rotation.y = _rng.randf() * TAU if is_nan(yaw) else yaw
	var it := add(n, kind)
	if lying:
		it.tilt = it.lie
		it.tilt_dir = _rng.randf() * TAU
		_apply(it)
	return it


# --------------------------------------------------------------------------
# Verteilen
# --------------------------------------------------------------------------

func _scatter() -> void:
	# Biergarten: Dosen, Flaschen und Becher unter und neben den Tischen
	for c: Vector2 in [Vector2(14.6, 9.2), Vector2(17.8, 9.2), Vector2(14.6, 13.4), Vector2(17.8, 13.4)]:
		for i in 3:
			var kind := SMALL[_rng.randi() % SMALL.size()]
			var p := c + Vector2(_rng.randf_range(-1.4, 1.4), _rng.randf_range(0.9, 1.4) * (1.0 if _rng.randf() < 0.5 else -1.0))
			if not _free(p, 0.1):
				continue
			spawn(kind, p, NAN, _rng.randf() < 0.5)
	# Vor den Dixis: Becher und Dosen, die jemand stehen gelassen hat
	for i in 10:
		var p := Vector2(_rng.randf_range(2.0, 11.5), _rng.randf_range(6.2, 9.5))
		if _free(p, 0.1):
			spawn(LITTER[i % LITTER.size()], p, NAN, _rng.randf() < 0.6)
	# Leitkegel an der Zufahrt und um eine Pfütze
	for p: Vector2 in [Vector2(-1.2, 10.5), Vector2(-1.2, 12.5), Vector2(-1.2, 14.5), Vector2(0.6, 16.0), Vector2(21.5, 3.6), Vector2(22.4, 4.4)]:
		if _free(p, 0.25):
			spawn("cone", p)
	# Kirmes, Badesee, Weinfest, Hoffest: ein paar Dosen und Becher
	for c: Vector3 in [Places3D.KIRMES, Places3D.BEACH, Places3D.WINE, Places3D.FARM]:
		for i in 8:
			var p := Vector2(c.x, c.z) + Vector2(_rng.randf_range(-12, 12), _rng.randf_range(-10, 10))
			if _free(p, 0.1) and Surface.floor_at(p) > WorldLayout.WATER_Y + 0.2:
				spawn(SMALL[i % SMALL.size()], p, NAN, _rng.randf() < 0.55)
		var cp := Vector2(c.x + 9.0, c.z + 11.0)
		if _free(cp, 0.3):
			spawn("cone", cp)


func _free(p: Vector2, r: float) -> bool:
	for o: Array in env.obstacles_near(p):
		if p.distance_to(o[0]) < float(o[1]) + r:
			return false
	for dx in world.dixis:
		if p.distance_to(dx.pos / Space.PX_PER_M + Vector2(0, -0.58)) < 1.0 + r:
			return false
	return true


# --------------------------------------------------------------------------
# Physik
# --------------------------------------------------------------------------

func _process(delta: float) -> void:
	if items.is_empty() or delta <= 0.0:
		return
	delta = minf(delta, 1.0 / 30.0)
	var pm := world.player.pos / Space.PX_PER_M
	if _last_player.is_finite():
		var pv := (pm - _last_player) / delta
		# Teleport (Transporter, Laden) ist kein Tritt
		_player_v = pv if pv.length() < 15.0 else Vector2.ZERO
	_last_player = pm
	var driving := van != null and van.driving and absf(van.speed) > 0.8
	var player_free := world.player.state != Actor.State.IN_DIXI and not (van != null and van.driving)
	for it in items:
		var flat := Vector2(it.pos.x, it.pos.z)
		var d_player := flat.distance_to(pm)
		if d_player > ACTIVE_DIST and not it.awake:
			continue
		it.hit_cd = maxf(0.0, it.hit_cd - delta)
		if player_free and d_player < it.r + FOOT_R + 0.05:
			_player_contact(it, flat, pm)
		if driving and flat.distance_to(van.pos) < 4.2:
			_van_contact(it, flat)
		if it.awake:
			_step(it, delta)


## Fuß der Spielfigur trifft das Ding: wegschieben, bei Tempo wegkicken.
func _player_contact(it: Item, flat: Vector2, pm: Vector2) -> void:
	var n := (flat - pm)
	var l := n.length()
	n = n / l if l > 0.001 else Vector2(sin(_rng.randf() * TAU), 1.0).normalized()
	# nur die Annäherung zählt: fliegt das Ding schon weg, kein zweiter Tritt
	var push := (_player_v - Vector2(it.vel.x, it.vel.z)).dot(n)
	# Überlappung auflösen (leichte Dinge werden geschoben)
	var overlap := it.r + FOOT_R + 0.05 - l
	if overlap > 0.0 and it.mass < 5.0:
		it.pos.x += n.x * overlap
		it.pos.z += n.y * overlap
		it.awake = true
	if push < 0.6:
		return
	# Fuß schiebt etwa mit Lauftempo, beim Rennen etwas mehr; schwere Dinge
	# nehmen weniger Tempo an. Gehen: Dose rollt gut einen halben Meter,
	# Rennen: ein paar Meter.
	var foot := 1.0 + _player_v.length() * 0.05
	var j := (n * push * 0.75 + _player_v * 0.1) * foot / sqrt(maxf(it.mass, 0.01) * 4.0 + 1.0)
	_kick(it, j.limit_length(5.0), push * (0.22 if it.mass < 0.5 else 0.06))


func _van_contact(it: Item, flat: Vector2) -> void:
	var fwd := Vector2(sin(van.yaw), cos(van.yaw))
	var left := Vector2(fwd.y, -fwd.x)
	var rel := flat - van.pos
	var lx := rel.dot(left)
	var lz := rel.dot(fwd)
	if absf(lx) > Van3D.WID * 0.5 + it.r or absf(lz) > Van3D.LEN * 0.5 + it.r:
		return
	if it.hit_cd > 0.0:
		return
	var out := left * signf(lx) * 0.6 + fwd * signf(lz)
	var v := van.vel
	var j := v * 1.35 + out.normalized() * (1.5 + v.length() * 0.3)
	j /= sqrt(maxf(it.mass, 0.01) * 0.3 + 1.0)
	# raus aus dem Wagen schieben
	var dz := Van3D.LEN * 0.5 + it.r - absf(lz)
	var dx := Van3D.WID * 0.5 + it.r - absf(lx)
	var o := fwd * signf(lz) * dz if dz < dx else left * signf(lx) * dx
	it.pos.x += o.x
	it.pos.z += o.y
	_kick(it, j, v.length() * 0.3)
	it.hit_cd = 0.3


## Stoß: Tempo dazu, ein bisschen hoch, und Kippen in Stoßrichtung.
func _kick(it: Item, j: Vector2, up: float) -> void:
	if j.length() < 0.05:
		return
	it.vel.x += j.x
	it.vel.z += j.y
	it.vel.y += minf(up, 3.5)
	if it.tilt < it.lie * 0.5:
		it.tilt_dir = atan2(j.x, j.y)
		it.tilt_v = minf(it.tilt_v + j.length() * 0.9 / maxf(it.h, 0.1), 9.0)
	it.yaw += _rng.randf_range(-0.6, 0.6) * minf(j.length(), 2.0)
	it.awake = true
	it.sleep_t = 0.0
	kicks += 1
	_sound(it, j.length() * 0.7)


func _step(it: Item, dt: float) -> void:
	var ground := Surface.floor_at(Vector2(it.pos.x, it.pos.z))
	if ground < WorldLayout.WATER_Y - 0.05:
		ground = WorldLayout.WATER_Y - 0.25  ## geht im Wasser unter und bleibt liegen
	it.vel.y -= GRAVITY * dt
	it.pos += it.vel * dt
	var on_ground := false
	# Bodenhaftung: wer eben noch lag und nur leicht abhebt, folgt dem Hang
	# (sonst hüpft eine Dose endlos bergab, ohne je zu bremsen)
	if it.grounded and it.vel.y < 1.0 and it.pos.y - ground < 0.12:
		it.pos.y = ground
	# kleiner Spielraum: pos ist ein Vector3 (32 Bit), ground ein 64-Bit-Float;
	# nach dem Runden läge die Dose sonst manchmal einen Hauch „in der Luft“
	# und käme nie zur Ruhe
	if it.pos.y <= ground + 0.0005:
		on_ground = true
		if it.vel.y < -1.4 and it.hit_cd <= 0.0:
			_sound(it, -it.vel.y * 0.5)
			it.hit_cd = 0.12
		if it.vel.y < -1.0:
			# Aufprall: springt etwas zurück und verliert Tempo
			it.vel.y = -it.vel.y * 0.28
			it.vel.x *= 0.82
			it.vel.z *= 0.82
		else:
			it.vel.y = 0.0
		it.pos.y = ground
	if on_ground:
		var hv := Vector2(it.vel.x, it.vel.z)
		var lying := it.tilt > it.lie * 0.8
		var mu := it.fric * (0.8 if lying and it.is_round else 1.0)
		# Gras und Matsch bremsen stärker als Asphalt und Holz
		var under := Surface.kind_at(Vector2(it.pos.x, it.pos.z))
		if under == Surface.GRASS or under == Surface.MUD or under == Surface.SAND or under == Surface.FOREST:
			mu *= 1.7
		hv = hv.move_toward(Vector2.ZERO, mu * dt)
		it.vel.x = hv.x
		it.vel.z = hv.y
		if lying and it.is_round:
			# liegende Dosen und Flaschen rollen den Hang hinunter
			var ex := Surface.floor_at(Vector2(it.pos.x + 0.3, it.pos.z)) - Surface.floor_at(Vector2(it.pos.x - 0.3, it.pos.z))
			var ez := Surface.floor_at(Vector2(it.pos.x, it.pos.z + 0.3)) - Surface.floor_at(Vector2(it.pos.x, it.pos.z - 0.3))
			var slope := Vector2(ex, ez) / 0.6
			# Haftreibung: aus dem Stand braucht es mehr Gefälle als zum
			# Weiterrollen, sonst kriecht eine Dose ewig über flache Hänge
			var need := mu * (1.6 if hv.length() < 0.25 else 1.0)
			if slope.length() * GRAVITY * 0.6 > need:
				hv -= slope * GRAVITY * 0.6 * dt
				it.vel.x = hv.x
				it.vel.z = hv.y
			it.roll += hv.length() / maxf(it.r, 0.01) * dt
	# Kippen um die Standkante: Schwerpunkt hinter der Kante -> fällt
	var crit := atan2(it.r, it.h * it.cg)
	var arm := sqrt(it.r * it.r + pow(it.h * it.cg, 2.0))
	if it.tilt > 0.0 or it.tilt_v > 0.0:
		var acc := GRAVITY / arm * sin(it.tilt - crit) * 0.8
		it.tilt_v += acc * dt
		it.tilt_v *= exp(-1.2 * dt)
		it.tilt += it.tilt_v * dt
		if it.tilt <= 0.0:
			it.tilt = 0.0
			if absf(it.tilt_v) > 0.8 and it.hit_cd <= 0.0:
				_sound(it, absf(it.tilt_v) * 0.2)
				it.hit_cd = 0.15
			it.tilt_v = -it.tilt_v * 0.3 if absf(it.tilt_v) > 0.3 else 0.0
		elif it.tilt >= it.lie:
			it.tilt = it.lie
			if it.tilt_v > 1.2 and it.hit_cd <= 0.0:
				_sound(it, it.tilt_v * arm * 0.9)
				it.hit_cd = 0.15
			# schneller Aufschlag federt kurz zurück, sonst liegt es still
			it.tilt_v = -it.tilt_v * 0.18 if it.tilt_v > 2.5 else 0.0
	it.grounded = on_ground
	_collide(it)
	_apply(it)
	# schlafen legen, wenn alles ruht
	var still := Vector2(it.vel.x, it.vel.z).length() < 0.05 and absf(it.tilt_v) < 0.05 and (on_ground or it.grounded)
	it.sleep_t = it.sleep_t + dt if still else 0.0
	if it.sleep_t > 0.6:
		it.awake = false
		it.vel = Vector3.ZERO
		it.tilt_v = 0.0


func _collide(it: Item) -> void:
	var flat := Vector2(it.pos.x, it.pos.z)
	for o: Array in env.obstacles_near(flat):
		var oc: Vector2 = o[0]
		var rr: float = float(o[1]) + it.r
		var d := flat - oc
		var l := d.length()
		if l < rr and l > 0.001:
			var n := d / l
			flat += n * (rr - l)
			var hv := Vector2(it.vel.x, it.vel.z)
			var vn := hv.dot(n)
			if vn < 0.0:
				hv -= n * vn * 1.4
				if -vn > 1.0 and it.hit_cd <= 0.0:
					_sound(it, -vn * 0.6)
					it.hit_cd = 0.12
			it.vel.x = hv.x
			it.vel.z = hv.y
	for dx in world.dixis:
		var dc := dx.pos / Space.PX_PER_M + Vector2(0, -0.58)
		var d2 := flat - dc
		var rr2 := 0.68 + it.r
		if d2.length() < rr2 and d2.length() > 0.001:
			var n2 := d2.normalized()
			flat += n2 * (rr2 - d2.length())
			var hv2 := Vector2(it.vel.x, it.vel.z)
			var vn2 := hv2.dot(n2)
			if vn2 < 0.0:
				hv2 -= n2 * vn2 * 1.4
				if -vn2 > 1.0 and it.hit_cd <= 0.0:
					Audio.play_at("hit_plastic", it.pos, self, linear_to_db(clampf(-vn2 * 0.25, 0.1, 0.8)), 0.1, 3.0, 35.0)
					it.hit_cd = 0.12
			it.vel.x = hv2.x
			it.vel.z = hv2.y
	it.pos.x = flat.x
	it.pos.z = flat.y


## Lage aus Fußpunkt, Drehung, Kippen um die Standkante und Rollen.
func _apply(it: Item) -> void:
	var d := Vector3(sin(it.tilt_dir), 0, cos(it.tilt_dir))
	var axis := Vector3.UP.cross(d)
	var tilt_b := Basis(axis.normalized(), it.tilt) if it.tilt > 0.0001 else Basis()
	var b := tilt_b * Basis(Vector3.UP, it.yaw)
	if it.is_round and it.roll != 0.0:
		b = b * Basis(Vector3.UP, it.roll)
	var edge := d * it.r
	it.node.global_transform = Transform3D(b, it.pos + edge - tilt_b * edge)


func _sound(it: Item, strength: float) -> void:
	if strength < 0.15:
		return
	var vol := linear_to_db(clampf(strength * 0.35, 0.06, 1.0)) - 4.0
	var id := it.sound
	if id == "can":
		# Blechdose: hell und kurz
		id = "hit_metal" if Audio.has_sound("hit_metal") else "drop_plastic_metal"
		vol -= 8.0
	if not Audio.has_sound(id):
		id = "hit_plastic"
	Audio.play_at(id, it.pos + Vector3(0, 0.1, 0), self, vol, 0.12, 3.0, 40.0)


# --------------------------------------------------------------------------
# Meshes und Materialien
# --------------------------------------------------------------------------

func _mat(key: String, c: Color, rough: float, metal: float) -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	_mats[key] = m
	return m


func _mesh(kind: String) -> Mesh:
	if _meshes.has(kind):
		return _meshes[kind]
	var m: Mesh
	match kind:
		"can":
			m = Places3D.lathe(PackedVector2Array([Vector2(0, 0.115), Vector2(0.027, 0.115), Vector2(0.029, 0.112),
				Vector2(0.033, 0.103), Vector2(0.033, 0.012), Vector2(0.029, 0.003), Vector2(0.026, 0.0)]), 14)
		"bottle":
			var bm := Places3D.lathe(PackedVector2Array([Vector2(0, 0.25), Vector2(0.013, 0.25), Vector2(0.013, 0.215),
				Vector2(0.015, 0.2), Vector2(0.03, 0.15), Vector2(0.033, 0.13), Vector2(0.033, 0.01), Vector2(0.03, 0.0)]), 12)
			bm.surface_set_material(0, _glass_brown())
			m = bm
		"cup":
			m = Places3D.lathe(PackedVector2Array([Vector2(0.04, 0.11), Vector2(0.046, 0.11), Vector2(0.045, 0.1),
				Vector2(0.032, 0.0), Vector2(0, 0.0)]), 14)
		"cone":
			m = _cone_mesh()
	_meshes[kind] = m
	return m


func _glass_brown() -> StandardMaterial3D:
	var g := StandardMaterial3D.new()
	g.albedo_color = Color(0.22, 0.09, 0.02)
	g.roughness = 0.08
	g.metallic_specular = 0.7
	g.rim_enabled = true
	g.rim = 0.25
	return g


## Leitkegel: orange mit zwei weißen Reflexstreifen auf schwarzem Fuß.
func _cone_mesh() -> ArrayMesh:
	var orange := _mat("cone_o", Color(0.95, 0.28, 0.02), 0.55, 0.0)
	var white := _mat("cone_w", Color(0.95, 0.95, 0.92), 0.3, 0.0)
	var black := _mat("cone_b", Color(0.04, 0.04, 0.04), 0.85, 0.0)
	var am := ArrayMesh.new()
	# Abschnitte (Höhe unten, oben) mit Farbe
	var parts: Array = [[0.03, 0.17, orange], [0.17, 0.25, white], [0.25, 0.31, orange], [0.31, 0.37, white], [0.37, 0.5, orange]]
	for p: Array in parts:
		var y0: float = p[0]
		var y1: float = p[1]
		var prof := PackedVector2Array([Vector2(lerpf(0.15, 0.025, (y1 - 0.03) / 0.47), y1), Vector2(lerpf(0.15, 0.025, (y0 - 0.03) / 0.47), y0)])
		if y1 >= 0.5:
			prof.insert(0, Vector2(0.0, 0.5))
		var part := Places3D.lathe(prof, 16)
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, part.surface_get_arrays(0))
		am.surface_set_material(am.get_surface_count() - 1, p[2])
	var base := BoxMesh.new()
	base.size = Vector3(0.38, 0.03, 0.38)
	var arr := base.get_mesh_arrays()
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	for i in verts.size():
		verts[i].y += 0.015
	arr[Mesh.ARRAY_VERTEX] = verts
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	am.surface_set_material(am.get_surface_count() - 1, black)
	return am
