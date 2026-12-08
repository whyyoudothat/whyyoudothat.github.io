class_name ActorView
extends Node2D
## Spieler oder Mitarbeiter: liest den Zustand aus dem Actor und animiert ihn.

const WORKER_SHIRTS: Array[Color] = [Color("4aa8ff"), Color("a77bdb"), Color("2ec4b6"), Color("ff6b9a")]

var actor: Actor
var world: World
var _walk: float = 0.0
var _walking: bool = false
var _last_pos: Vector2
var _t: float = 0.0
var _squash: float = 1.0
var _foam: CPUParticles2D
var _puke: CPUParticles2D
var _smoke: CPUParticles2D
var _name_tag: Label
var _visible_alpha: float = 1.0
## Kopfhöhe über den Füßen (Platzhalter ~120, echtes Bild = Bildhöhe).
var _height: float = 120.0


func setup(p_world: World, p_actor: Actor) -> void:
	world = p_world
	actor = p_actor
	position = actor.pos
	_last_pos = actor.pos
	_foam = Fx.foam()
	_foam.position = Vector2(0, -70)
	add_child(_foam)
	_puke = Fx.puke()
	add_child(_puke)
	_smoke = Fx.smoke()
	add_child(_smoke)
	if actor.is_worker:
		_name_tag = UiTheme.outlined_label("", 20, Color.WHITE, 7)
		_name_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_name_tag.size = Vector2(200, 26)
		_name_tag.position = Vector2(-100, -168)
		add_child(_name_tag)


func bounce() -> void:
	_squash = 0.75


func _process(delta: float) -> void:
	_t += delta
	position = actor.pos
	var moved := position.distance_to(_last_pos)
	_walking = moved > 0.3 and actor.state != Actor.State.SLIPPING
	if _walking:
		_walk += delta * 13.0
	_last_pos = position
	_squash = lerpf(_squash, 1.0, minf(1.0, delta * 10.0))
	var target_alpha := 0.0 if actor.state == Actor.State.IN_DIXI else 1.0
	_visible_alpha = move_toward(_visible_alpha, target_alpha, delta * 6.0)
	modulate.a = _visible_alpha
	var tex := _sprite()
	_height = _sprite_height() if tex != null else 120.0
	var k := _height / 120.0
	_foam.position = Vector2(actor.facing * 20.0 * k, -60.0 * k)
	_foam.emitting = actor.state == Actor.State.WORKING
	_puke.emitting = actor.state == Actor.State.PUKING and actor.stun < 2.6 and actor.stun > 0.6
	_puke.position = Vector2(actor.facing * 22.0 * k, -86.0 * k)
	_puke.direction = Vector2(actor.facing, 0.25)
	_smoke.emitting = actor.cig_active > 0.0 and actor.state != Actor.State.IN_DIXI
	_smoke.position = Vector2(actor.facing * 14.0 * k, -100.0 * k)
	if _name_tag != null:
		_name_tag.position.y = -_height - 52.0
		_name_tag.text = "%s  %s %d" % [actor.display_name, tr("HUD_LEVEL_SHORT"), actor.level]
	queue_redraw()


func _face() -> int:
	match actor.state:
		Actor.State.PUKING:
			return PersonPainter.Face.PUKE
		Actor.State.SLIPPING:
			return PersonPainter.Face.DIZZY
		Actor.State.SMOKING:
			return PersonPainter.Face.HAPPY
	if actor.stench > 70.0:
		return PersonPainter.Face.DISGUST
	return PersonPainter.Face.NORMAL


func _prefix() -> String:
	return "worker" if actor.is_worker else "player"


func _pose() -> String:
	match actor.state:
		Actor.State.PUKING:
			return "puke"
		Actor.State.SLIPPING:
			return "slip"
		Actor.State.SMOKING:
			return "smoke"
		Actor.State.WORKING:
			return "clean"
	if _walking:
		return "walk%d" % (1 + int(_walk * Art.num("walk_fps", 7.0) / 13.0) % 2)
	return "idle"


func _sprite_height() -> float:
	return Art.num("person_height", 196.0) * Art.depth_scale(position.y)


## Passendes echtes Bild: erst mit aktueller Maske, dann ohne, dann Grundpose.
func _sprite() -> Texture2D:
	var pre := _prefix()
	var pose := _pose()
	var mask: int = world.state.worker_mask_tier if actor.is_worker else world.state.mask_tier
	var poses: Array[String] = [pose]
	if pose == "walk2":
		poses.append("walk1")
	poses.append("idle")
	var ids: Array[String] = []
	for p in poses:
		# Höhere Masken ohne eigenes Bild fallen auf die nächstniedrigere zurück.
		for m in range(mask, 0, -1):
			ids.append("%s_m%d_%s" % [pre, m, p])
		ids.append("%s_%s" % [pre, p])
	return Art.first(ids, _sprite_height() * 1.2)


## Gebückte oder fallende Posen sind niedriger als die stehende Figur.
static func _pose_scale(tex: Texture2D) -> float:
	var scales: Variant = Art.cfg().get("pose_scale", {})
	if scales is Dictionary:
		for key: String in scales:
			if tex.resource_name.ends_with("_" + key):
				return float(scales[key])
	return 1.0


func _draw_real(tex: Texture2D) -> void:
	var h := _sprite_height() * _pose_scale(tex)
	var off := Vector2.ZERO
	var rot := 0.0
	var sy := _squash
	match actor.state:
		Actor.State.WORKING:
			off.x = sin(_t * 22.0) * 2.0
		Actor.State.PUKING:
			off.x = sin(_t * 40.0) * 1.5
		Actor.State.SLIPPING:
			if not tex.resource_name.contains("slip"):
				var k := clampf(actor.stun / world.data.num("slip", "duration", 1.0), 0.0, 1.0)
				rot = -actor.facing * (PI * 0.45) * sin(k * PI)
	if _walking:
		off.y = -absf(sin(_walk)) * 3.0
	var ratio := actor.stench / world.data.num("stench", "max", 100.0)
	var tint := Color.WHITE.lerp(Color(0.82, 1.0, 0.72), clampf(ratio, 0.0, 1.0) * 0.6)
	Art.soft_shadow(self, Vector2(0, 2), h * 0.17, h * 0.045)
	Art.draw_feet(self, tex, h, Transform2D(rot, Vector2(actor.facing / sy, sy), 0.0, off), tint)


func _draw() -> void:
	var tex := _sprite()
	if tex != null:
		_draw_real(tex)
		_draw_stench_bar()
		return
	var lean := 0.0
	var squash := _squash
	match actor.state:
		Actor.State.PUKING:
			lean = actor.facing * 0.35 + sin(_t * 30.0) * 0.04
		Actor.State.SLIPPING:
			var k := clampf(actor.stun / world.data.num("slip", "duration", 1.0), 0.0, 1.0)
			lean = -actor.facing * (PI * 0.5) * sin(k * PI)
			squash = 1.0 - 0.15 * sin(k * PI)
		Actor.State.WORKING:
			squash = 1.0 + sin(_t * 22.0) * 0.04
	var max_stench: float = world.data.num("stench", "max", 100.0)
	var is_player := not actor.is_worker
	var mask: int = world.state.mask_tier if is_player else world.state.worker_mask_tier
	var tool: int = world.state.tool_tier if is_player else world.state.worker_tool_tier
	PersonPainter.draw(self, {
		"facing": actor.facing,
		"walk": _walk,
		"walking": _walking,
		"scrub": _t if actor.state == Actor.State.WORKING else -1.0,
		"lean": lean,
		"squash": squash,
		"shirt": Color("ff7a45") if is_player else WORKER_SHIRTS[actor.worker_index % WORKER_SHIRTS.size()],
		"pants": Color("3b4a6b") if is_player else Color("5a5f73"),
		"skin": PersonPainter.SKIN_TONES[1 if is_player else (actor.worker_index + 2) % 5],
		"green": actor.stench / max_stench,
		"hat": PersonPainter.Hat.CAP if is_player else PersonPainter.Hat.HARDHAT,
		"hat_color": Color("e74c3c") if is_player else Color("ffd23c"),
		"mask": mask,
		"tool": tool,
		"cig": actor.cig_active > 0.0,
		"boots": is_player and world.state.upgrade_level("rubber_boots") > 0,
		"face": _face(),
	})
	if actor.state == Actor.State.SLIPPING:
		for i in 3:
			var a := _t * 8.0 + i * TAU / 3.0
			var p := Vector2(cos(a) * 28.0, -110 + sin(a) * 9.0)
			draw_colored_polygon(Paint.star_points(p, 9, 4, 5, _t * 5.0), Color("ffd23c"))
	_draw_stench_bar()


func _draw_stench_bar() -> void:
	# Gestank-Mini-Leiste über dem Kopf
	if actor.stench > 1.0 and actor.state != Actor.State.IN_DIXI:
		var ratio := actor.stench / world.data.num("stench", "max", 100.0)
		var col := Color("9ccc3c").lerp(Color("ff6b6b"), clampf((ratio - 0.6) / 0.4, 0.0, 1.0))
		Paint.bar(self, Vector2(0, -_height - 18.0), 70, 10, ratio, col)
