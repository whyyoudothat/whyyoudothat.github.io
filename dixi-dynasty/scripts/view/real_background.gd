class_name RealBackground
extends Node2D
## Echtes Hintergrundbild (assets/sprites/bg_<ort>.png), füllt den sichtbaren Bereich.

var texture: Texture2D
var rect: Rect2


static func try_make(id: String) -> RealBackground:
	var t := Art.tex(id)
	if t == null:
		return null
	var b := RealBackground.new()
	b.texture = t
	var r: Array = Art.cfg().get("background_rect", [-240, -180, 2280, 1282])
	b.rect = Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3]))
	return b


func _draw() -> void:
	# "Cover": Seitenverhältnis behalten, Rand abschneiden statt verzerren.
	var ts := Vector2(texture.get_size())
	var s := maxf(rect.size.x / ts.x, rect.size.y / ts.y)
	var size := ts * s
	draw_texture_rect(texture, Rect2(rect.get_center() - size / 2.0, size), false)
