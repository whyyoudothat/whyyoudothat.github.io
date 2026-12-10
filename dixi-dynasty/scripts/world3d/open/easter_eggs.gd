class_name EasterEggs
extends Node
## Versteckte Geheimnisse in der Welt. Wer nah genug rangeht, hat es gefunden.

const FIND_DIST := 2.8
const ALL := ["duck", "gnome", "brush", "old_dixi", "bottle", "megaphone", "cat", "backstage"]

static var spots: Dictionary = {}  ## id -> Vector3 (Weltposition)

var world: World
var _t: float = 0.0


static func register(id: String, at: Vector3) -> void:
	spots[id] = at


static func clear() -> void:
	spots.clear()


func _process(delta: float) -> void:
	_t += delta
	if _t < 0.25 or world == null:
		return
	_t = 0.0
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var p := cam.global_position
	for id: String in spots:
		if world.state.eggs_found.has(id):
			continue
		var s: Vector3 = spots[id]
		if Vector2(p.x - s.x, p.z - s.z).length() < FIND_DIST and absf(p.y - s.y) < 4.0:
			if world.find_egg(id):
				Audio.play("achievement", 0.0)
				Events.toast.emit(tr("TOAST_EGG") % [tr("EGG_" + id.to_upper()), world.state.eggs_found.size(), ALL.size()], "egg")
