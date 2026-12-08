class_name GuestView
extends Node2D
## Ein Festbesucher. Beim Warten macht er den Pipi-Tanz.

const SHIRTS: Array[Color] = [Color("e74c3c"), Color("3498db"), Color("f1c40f"), Color("9b59b6"),
	Color("1abc9c"), Color("e67e22"), Color("ecf0f1"), Color("2ecc71"), Color("fd79a8")]
const HAIR: Array[Color] = [Color("2b2233"), Color("6b4226"), Color("f5d76e"), Color("c0392b"), Color("95a5a6")]

var guest: Guest
var _walk: float = 0.0
var _last_pos: Vector2
var _t: float = 0.0
var _alpha: float = 0.0
var _look: Dictionary = {}
## Welches echte Foto (guest_N) diese Person zeigt; -1 = keins.
var art_index: int = -1


func setup(p_guest: Guest) -> void:
	guest = p_guest
	position = guest.pos
	_last_pos = position
	var rng := RandomNumberGenerator.new()
	rng.seed = guest.look
	_look = {
		"shirt": SHIRTS[rng.randi() % SHIRTS.size()],
		"pants": [Color("3b4a6b"), Color("2d3436"), Color("6c5ce7"), Color("b2bec3")][rng.randi() % 4],
		"skin": PersonPainter.SKIN_TONES[rng.randi() % PersonPainter.SKIN_TONES.size()],
		"hat": [PersonPainter.Hat.HAIR, PersonPainter.Hat.BUN, PersonPainter.Hat.HAIR, PersonPainter.Hat.CAP, PersonPainter.Hat.NONE][rng.randi() % 5],
		"hat_color": HAIR[rng.randi() % HAIR.size()],
		"size": rng.randf_range(0.82, 0.95),
	}


## Wählt ein Foto, das gerade niemand sonst auf dem Platz trägt (sonst sieht man Klone).
func pick_art(used: Array[int]) -> void:
	var n := Art.count("guest")
	if n == 0:
		return
	art_index = 1 + guest.look % n
	for i in n:
		var candidate := 1 + (guest.look + i) % n
		if not used.has(candidate):
			art_index = candidate
			return


func _process(delta: float) -> void:
	_t += delta
	position = guest.pos
	var moved := position.distance_to(_last_pos)
	if moved > 0.2:
		_walk += delta * 12.0
	_last_pos = position
	var target := 0.0 if guest.state == Guest.State.INSIDE or guest.done else 1.0
	_alpha = move_toward(_alpha, target, delta * 5.0)
	modulate.a = _alpha
	queue_redraw()


func _sprite_height() -> float:
	return Art.num("guest_height", 184.0) * Art.depth_scale(position.y) * float(_look["size"]) / 0.9


func _sprite(waiting: bool) -> Texture2D:
	if art_index < 1:
		return null
	var id := "guest_%d" % art_index
	var ids: Array[String] = [id]
	if waiting:
		ids.push_front(id + "_wait")
	return Art.first(ids, _sprite_height() * 1.2)


func _draw_real(tex: Texture2D, waiting: bool) -> void:
	var h := _sprite_height()
	var facing := 1.0 if guest.target.x >= guest.pos.x else -1.0
	var off := Vector2.ZERO
	var rot := 0.0
	if waiting:
		# Von einem Bein aufs andere treten – muss dringend!
		off.x = sin(_t * 9.0) * 3.0
		rot = sin(_t * 9.0) * 0.03
	elif guest.pos.distance_to(guest.target) > 1.0:
		off.y = -absf(sin(_walk)) * 3.0
	var tint := Color(0.85, 1.0, 0.78) if guest.disgusted and guest.state == Guest.State.LEAVING else Color.WHITE
	Art.soft_shadow(self, Vector2(0, 2), h * 0.16, h * 0.04)
	Art.draw_feet(self, tex, h, Transform2D(rot, Vector2(facing, 1.0), 0.0, off), tint)


func _draw() -> void:
	var waiting := guest.state == Guest.State.WAITING
	var tex := _sprite(waiting)
	if tex != null:
		_draw_real(tex, waiting)
		return
	var o := _look.duplicate()
	var facing := 1.0 if guest.target.x >= guest.pos.x else -1.0
	o["facing"] = facing
	o["walk"] = _t * 22.0 if waiting else _walk
	o["walking"] = waiting or guest.pos.distance_to(guest.target) > 1.0
	o["squash"] = 1.0 + (sin(_t * 20.0) * 0.06 if waiting else 0.0)
	if guest.disgusted and guest.state == Guest.State.LEAVING:
		o["face"] = PersonPainter.Face.DISGUST
		o["green"] = 0.6
	elif waiting:
		o["face"] = PersonPainter.Face.STRAIN
	PersonPainter.draw(self, o)
	if waiting and guest.waited > 1.5:
		# "Muss mal!" – Tropfen-Sprechblase
		var b := Vector2(18, -140)
		Paint.circle(self, b, 16, Color.WHITE, 3.0)
		Paint.shape(self, PackedVector2Array([b + Vector2(0, -9), b + Vector2(6, 3), b + Vector2(0, 8), b + Vector2(-6, 3)]), Color("ffd23c"), 2.5)
