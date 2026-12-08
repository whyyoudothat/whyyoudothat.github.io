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
	_foam.emitting = actor.state == Actor.State.WORKING
	_puke.emitting = actor.state == Actor.State.PUKING and actor.stun < 2.6 and actor.stun > 0.6
	_puke.position = Vector2(actor.facing * 30, -78)
	_puke.direction = Vector2(actor.facing, 0.25)
	_smoke.emitting = actor.cig_active > 0.0 and actor.state != Actor.State.IN_DIXI
	_smoke.position = Vector2(actor.facing * 32, -80)
	if _name_tag != null:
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


func _draw() -> void:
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
	# Gestank-Mini-Leiste über dem Kopf
	if actor.stench > 1.0 and actor.state != Actor.State.IN_DIXI:
		var ratio := actor.stench / max_stench
		var col := Color("9ccc3c").lerp(Color("ff6b6b"), clampf((ratio - 0.6) / 0.4, 0.0, 1.0))
		Paint.bar(self, Vector2(0, -138), 70, 14, ratio, col)
