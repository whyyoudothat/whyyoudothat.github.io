class_name WetSpots
extends Node3D
## Nasse Stellen: Wo der Hochdruckreiniger hinspritzt, läuft das Wasser an
## der Wand herunter und macht den Boden darunter dunkel und glänzend. Die
## Stelle wächst, solange man spritzt, und trocknet dann langsam vom Rand her.
## Wer hindurchläuft, hinterlässt ein paar nasse Fußabdrücke.
##
## Umsetzung mit Decals (Projektion von oben): dunklere Farbe und niedrige
## Rauheit (glänzend) aus kleinen erzeugten Texturen, keine Zusatz-Meshes.

const MAX_SPOTS := 24
const MAX_PRINTS := 40
const DRY_TIME := 50.0  ## Sekunden, bis eine nasse Stelle getrocknet ist
const PRINT_TIME := 14.0

var _spots: Array[Dictionary] = []  ## {decal, r, life, grow}
var _prints: Array[Dictionary] = []  ## {decal, life}
var _tex_wet: Texture2D
var _tex_wet_orm: Texture2D
var _tex_print: Texture2D
var _tex_print_orm: Texture2D
var _add_t: float = 0.0
var _wet_steps: int = 0
var _left_foot: bool = false


func _ready() -> void:
	_tex_wet = _radial(64, Color(0.0, 0.0, 0.0), 1.0, 0.0)
	_tex_wet_orm = _radial(64, Color(1.0, 0.12, 0.0), 1.0, 0.0)
	_tex_print = _sole(Color(0, 0, 0))
	_tex_print_orm = _sole(Color(1.0, 0.18, 0.0))


## Jeden Frame während des Spritzens: Wasser trifft die Wand bei hit, läuft
## herunter und sammelt sich am Fuß (ground_at = Boden unter dem Treffpunkt).
func spraying(hit: Vector3, ground_y: float, delta: float) -> void:
	_add_t -= delta
	var foot := Vector3(hit.x, ground_y, hit.z)
	# vorhandene Stelle in der Nähe wächst, sonst neue
	for s: Dictionary in _spots:
		var d: Decal = s["decal"]
		if Vector2(d.global_position.x - foot.x, d.global_position.z - foot.z).length() < float(s["r"]) * 0.6:
			s["r"] = minf(float(s["r"]) + delta * 0.25, 1.25)
			s["life"] = DRY_TIME
			_shape(s)
			return
	if _add_t > 0.0:
		return
	_add_t = 0.15
	if _spots.size() >= MAX_SPOTS:
		var old: Dictionary = _spots.pop_front()
		(old["decal"] as Decal).queue_free()
	var dc := Decal.new()
	dc.texture_albedo = _tex_wet
	dc.texture_orm = _tex_wet_orm
	dc.albedo_mix = 0.42  ## nasser Boden ist dunkler, aber nicht schwarz
	dc.upper_fade = 0.3
	dc.lower_fade = 0.3
	dc.cull_mask = 1
	dc.distance_fade_enabled = true
	dc.distance_fade_begin = 40.0
	dc.distance_fade_length = 15.0
	add_child(dc)
	dc.global_position = foot + Vector3(0, 0.2, 0)
	dc.rotation.y = randf() * TAU
	var s2 := {"decal": dc, "r": 0.35, "life": DRY_TIME, "stretch": randf_range(0.8, 1.3)}
	_spots.append(s2)
	_shape(s2)


func _shape(s: Dictionary) -> void:
	var d: Decal = s["decal"]
	var r: float = s["r"]
	d.size = Vector3(r * 2.0 * float(s["stretch"]), 0.8, r * 2.0)


## Steht man auf einer nassen Stelle? Dann gibt es nasse Abdrücke.
func is_wet(p: Vector2) -> bool:
	for s: Dictionary in _spots:
		var d: Decal = s["decal"]
		if float(s["life"]) > DRY_TIME * 0.25 and Vector2(d.global_position.x, d.global_position.z).distance_to(p) < float(s["r"]) * 0.8:
			return true
	return false


## Bei jedem Schritt aufrufen (Fußpunkt, Blickrichtung).
func footstep(foot: Vector3, yaw: float) -> bool:
	var p := Vector2(foot.x, foot.z)
	var wet_here := is_wet(p)
	if wet_here:
		_wet_steps = 7
	if _wet_steps <= 0:
		return wet_here
	_wet_steps -= 1
	_left_foot = not _left_foot
	var side := Vector3(cos(yaw), 0, -sin(yaw)) * (0.11 if _left_foot else -0.11)
	if _prints.size() >= MAX_PRINTS:
		var old: Dictionary = _prints.pop_front()
		(old["decal"] as Decal).queue_free()
	var dc := Decal.new()
	dc.texture_albedo = _tex_print
	dc.texture_orm = _tex_print_orm
	dc.albedo_mix = 0.3 * clampf(float(_wet_steps + 1) / 7.0, 0.25, 1.0)
	dc.size = Vector3(0.12, 0.5, 0.29)
	dc.distance_fade_enabled = true
	dc.distance_fade_begin = 20.0
	dc.distance_fade_length = 8.0
	add_child(dc)
	dc.global_position = foot + side + Vector3(0, 0.15, 0)
	dc.rotation.y = yaw + PI
	_prints.append({"decal": dc, "life": PRINT_TIME, "mix": dc.albedo_mix})
	return wet_here


func _process(delta: float) -> void:
	for i in range(_spots.size() - 1, -1, -1):
		var s := _spots[i]
		s["life"] = float(s["life"]) - delta
		var d: Decal = s["decal"]
		var life: float = s["life"]
		if life <= 0.0:
			d.queue_free()
			_spots.remove_at(i)
			continue
		# trocknet vom Rand her: wird kleiner und blasser
		var k := clampf(life / (DRY_TIME * 0.6), 0.0, 1.0)
		d.modulate = Color(1, 1, 1, k)
		if life < DRY_TIME * 0.6:
			s["r"] = maxf(float(s["r"]) - delta * 0.006, 0.2)
			_shape(s)
	for i in range(_prints.size() - 1, -1, -1):
		var pr := _prints[i]
		pr["life"] = float(pr["life"]) - delta
		var dp: Decal = pr["decal"]
		if float(pr["life"]) <= 0.0:
			dp.queue_free()
			_prints.remove_at(i)
			continue
		dp.modulate = Color(1, 1, 1, clampf(float(pr["life"]) / (PRINT_TIME * 0.5), 0.0, 1.0))


## Weicher, unregelmäßiger Fleck: Farbe col, Deckkraft am Rand ausgeblendet.
static func _radial(n: int, col: Color, a_mid: float, a_edge: float) -> ImageTexture:
	var img := Image.create_empty(n, n, true, Image.FORMAT_RGBA8)
	var noise := FastNoiseLite.new()
	noise.frequency = 0.09
	noise.seed = 77
	for y in n:
		for x in n:
			var u := (Vector2(x, y) + Vector2(0.5, 0.5)) / float(n) * 2.0 - Vector2.ONE
			var ang := atan2(u.y, u.x)
			var wob := 1.0 + 0.18 * noise.get_noise_2d(cos(ang) * 20.0, sin(ang) * 20.0) + 0.1 * noise.get_noise_2d(x * 1.0, y * 1.0)
			var d := u.length() / (0.92 * wob)
			var a := lerpf(a_mid, a_edge, smoothstep(0.55, 1.0, d))
			img.set_pixel(x, y, Color(col.r, col.g, col.b, clampf(a, 0.0, 1.0)))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## Schuhsohle: Ballen und Absatz.
static func _sole(col: Color) -> ImageTexture:
	var w := 16
	var h := 40
	var img := Image.create_empty(w, h, true, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var u := (float(x) + 0.5) / float(w) * 2.0 - 1.0
			var v := (float(y) + 0.5) / float(h)
			var a := 0.0
			# Ballen (vorne, breit) und Absatz (hinten, schmaler)
			var ball := Vector2(u / 0.95, (v - 0.3) / 0.28).length()
			var heel := Vector2(u / 0.75, (v - 0.82) / 0.16).length()
			a = maxf(1.0 - smoothstep(0.75, 1.0, ball), 1.0 - smoothstep(0.75, 1.0, heel))
			# Profilrillen
			a *= 0.75 + 0.25 * signf(sin(v * 60.0))
			img.set_pixel(x, y, Color(col.r, col.g, col.b, a))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)
