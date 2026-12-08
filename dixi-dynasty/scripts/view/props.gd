class_name Prop
extends Node2D
## Tiefensortierte Deko: Biertische, Heuballen, Mülltonne.

enum Kind { BEER_TABLE, HAY, BIN }

var kind: int = Kind.BEER_TABLE


static func make(p_kind: int, at: Vector2) -> Prop:
	var p := Prop.new()
	p.kind = p_kind
	p.position = at
	return p


const ART_IDS: Array[String] = ["beer_table", "hay", "bin"]


func has_real_art() -> bool:
	return Art.has("prop_" + ART_IDS[kind])


func _draw() -> void:
	var id: String = ART_IDS[kind]
	var h: float = float(Art.cfg().get("prop_heights", {}).get(id, 100.0)) * Art.depth_scale(position.y)
	var tex := Art.tex("prop_" + id, h * 1.2)
	if tex != null:
		var w := h * float(tex.get_width()) / float(tex.get_height())
		Art.soft_shadow(self, Vector2(0, 2), w * 0.5, 14)
		Art.draw_feet(self, tex, h, Transform2D.IDENTITY)
		return
	match kind:
		Kind.BEER_TABLE:
			Paint.shadow(self, Vector2(0, 4), 150, 22)
			Paint.rrect(self, Rect2(-150, -26, 300, 16), 5, Color("c68642"))
			Paint.rrect(self, Rect2(-140, -72, 280, 30), 6, Color("d9a066"))
			for x: float in [-120.0, 112.0]:
				draw_rect(Rect2(x, -44, 8, 30), Paint.INK)
			for i in 4:
				var p := Vector2(-100 + i * 66, -78)
				Paint.rrect(self, Rect2(p.x - 9, p.y - 22, 18, 24), 4, Color("ffc93c"), 3.0)
				draw_rect(Rect2(p.x - 7, p.y - 22, 14, 7), Color.WHITE)
		Kind.HAY:
			Paint.shadow(self, Vector2(0, 4), 60, 14)
			Paint.rrect(self, Rect2(-56, -56, 112, 58), 14, Color("f2c94c"))
			for i in 4:
				draw_line(Vector2(-44 + i * 28, -50), Vector2(-40 + i * 28, -8), Color("d4a52a"), 3.0, true)
			draw_line(Vector2(-56, -30), Vector2(56, -30), Color("b5651d"), 4.0, true)
		Kind.BIN:
			Paint.shadow(self, Vector2(0, 4), 30, 10)
			Paint.rrect(self, Rect2(-26, -64, 52, 66), 8, Color("4caf50"))
			Paint.rrect(self, Rect2(-30, -74, 60, 14), 6, Color("388e3c"))
