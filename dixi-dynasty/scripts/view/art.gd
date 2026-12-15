class_name Art
extends RefCounted
## Echte Bilder aus res://assets/sprites/<id>.png.
## Gibt es ein Bild nicht, liefert tex() null und die Ansicht zeichnet ihren Platzhalter.
## Bilder werden beim Laden auf den sichtbaren Bereich zugeschnitten (Füße = unten mittig)
## und auf die Zielgröße verkleinert, damit sie im Spiel sauber aussehen.

const DIR := "res://assets/sprites/"
const CONFIG := "res://data/art.json"

static var _cache: Dictionary = {}
static var _cfg: Dictionary = {}
static var _counts: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var f := FileAccess.open(CONFIG, FileAccess.READ)
		if f != null:
			var j := JSON.new()
			if j.parse(f.get_as_text()) == OK and j.data is Dictionary:
				_cfg = j.data
	return _cfg


static func num(key: String, fallback: float) -> float:
	return float(cfg().get(key, fallback))


## Bild mit der Höhe max_height (0 = Originalgröße). null, wenn es das Bild nicht gibt.
static func tex(id: String, max_height: float = 0.0) -> Texture2D:
	# In 32er-Schritten runden, damit nicht für jede Tiefe neu skaliert wird.
	max_height = ceilf(max_height / 32.0) * 32.0
	var key := "%s@%d" % [id, int(max_height)]
	if _cache.has(key):
		return _cache[key]
	var t := _load(id, max_height)
	_cache[key] = t
	return t


## Das erste vorhandene Bild aus der Liste.
static func first(ids: Array[String], max_height: float = 0.0) -> Texture2D:
	for id in ids:
		var t := tex(id, max_height)
		if t != null:
			return t
	return null


static func has(id: String) -> bool:
	return _path(id) != ""


## PNG (mit Transparenz) oder JPG (Fotos ohne Transparenz, z. B. Hintergründe).
static func _path(id: String) -> String:
	for ext: String in [".png", ".jpg"]:
		if ResourceLoader.exists(DIR + id + ext):
			return DIR + id + ext
	return ""


## Wie viele nummerierte Varianten (prefix_1, prefix_2 …) es gibt.
static func count(prefix: String) -> int:
	# einmal zählen und merken: wird pro Frame gefragt
	if _counts.has(prefix):
		return _counts[prefix]
	var n := 0
	while has("%s_%d" % [prefix, n + 1]):
		n += 1
	_counts[prefix] = n
	return n


## Perspektive: weiter hinten (kleineres y) = etwas kleiner.
static func depth_scale(y: float) -> float:
	var d: Dictionary = cfg().get("depth", {})
	var k := inverse_lerp(float(d.get("y_far", 430.0)), float(d.get("y_near", 960.0)), y)
	return lerpf(float(d.get("scale_far", 1.0)), float(d.get("scale_near", 1.0)), clampf(k, 0.0, 1.0))


## Zeichnet ein Bild mit den Füßen auf (0,0) in der gewünschten Höhe.
static func draw_feet(ci: CanvasItem, t: Texture2D, height: float, xform: Transform2D, tint: Color = Color.WHITE) -> void:
	var s := height / float(t.get_height())
	var w := float(t.get_width()) * s
	ci.draw_set_transform_matrix(xform)
	ci.draw_texture_rect(t, Rect2(-w / 2.0, -height, w, height), false, tint)
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)


## Weicher Bodenschatten unter Figuren und Objekten (realistischer als harte Ellipsen).
static func soft_shadow(ci: CanvasItem, center: Vector2, rx: float, ry: float, alpha: float = 0.32) -> void:
	for i in 4:
		var k := 1.0 - i * 0.22
		ci.draw_colored_polygon(Paint.ellipse_points(center, rx * k, ry * k, 24), Color(0, 0, 0, alpha * 0.3))


static func _load(id: String, max_height: float) -> Texture2D:
	var path := _path(id)
	if path == "":
		return null
	var res := load(path) as Texture2D
	if res == null:
		return null
	var img := res.get_image()
	if img == null or img.is_empty():
		return null
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var used := img.get_used_rect()
	if used.size.x > 0 and used.size != img.get_size():
		img = img.get_region(used)
	if max_height > 0.0 and img.get_height() > max_height:
		var h := int(max_height)
		var w := maxi(1, int(round(float(img.get_width()) * max_height / float(img.get_height()))))
		img.resize(w, h, Image.INTERPOLATE_LANCZOS)
	var t := ImageTexture.create_from_image(img)
	t.resource_name = id
	return t
