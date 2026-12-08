class_name WorldView
extends Node2D
## Baut die sichtbare Welt aus dem World-Modell und reagiert auf dessen Ereignisse.

signal coins_earned(world_pos: Vector2, amount: float)

var world: World
var dixi_views: Array[DixiView] = []
var actor_views: Dictionary = {}
var _guest_views: Dictionary = {}
var _puddle_views: Dictionary = {}
var _ysort: Node2D
var _ground: Node2D
var _fx: Node2D
var _scrub_timer: float = 0.0


func setup(p_world: World) -> void:
	world = p_world
	var loc_id := str(world.data.location(world.state.location).get("id", "village_fest"))
	var real_bg := RealBackground.try_make("bg_" + loc_id)
	if real_bg != null:
		add_child(real_bg)
	else:
		add_child(FestivalBackground.new())
	_ground = Node2D.new()
	add_child(_ground)
	_ysort = Node2D.new()
	_ysort.y_sort_enabled = true
	add_child(_ysort)
	_fx = Node2D.new()
	_fx.z_index = 20
	add_child(_fx)
	for d in world.dixis:
		var v := DixiView.new()
		v.setup(world, d)
		_ysort.add_child(v)
		dixi_views.append(v)
	_add_actor_view(world.player)
	for w in world.workers:
		_add_actor_view(w)
	# Deko: echtes Bild, falls vorhanden. Mit echtem Hintergrund ohne Deko-Bild entfällt
	# der Comic-Platzhalter (die Deko ist dann meist schon im Hintergrundbild).
	for pr: Array in [[Prop.Kind.BEER_TABLE, Vector2(700, 985)], [Prop.Kind.BEER_TABLE, Vector2(1080, 985)],
			[Prop.Kind.HAY, Vector2(1360, 520)], [Prop.Kind.BIN, Vector2(1170, 420)]]:
		var prop := Prop.make(int(pr[0]), pr[1])
		if real_bg == null or prop.has_real_art():
			_ysort.add_child(prop)
		else:
			prop.free()
	_connect_world()


func _add_actor_view(a: Actor) -> void:
	var v := ActorView.new()
	v.setup(world, a)
	_ysort.add_child(v)
	actor_views[a] = v


func _connect_world() -> void:
	world.dixi_cleaned.connect(_on_cleaned)
	world.actor_puked.connect(_on_puked)
	world.actor_slipped.connect(_on_slipped)
	world.actor_smoked.connect(_on_smoked)
	world.actor_entered_dixi.connect(_on_entered)
	world.actor_left_dixi.connect(_on_left)
	world.guest_finished.connect(_on_guest_finished)
	world.worker_hired.connect(_on_worker_hired)
	world.worker_leveled.connect(_on_worker_leveled)
	world.puddle_spawned.connect(func(_p: Puddle) -> void: Audio.play("pop", 0.1, -12.0, 0.6))


func _process(delta: float) -> void:
	_sync_guests()
	_sync_puddles()
	# Schrubb-Geräusch, solange geputzt wird
	_scrub_timer -= delta
	if _scrub_timer <= 0.0:
		_scrub_timer = 0.17
		for a: Actor in actor_views:
			if a.state == Actor.State.WORKING:
				Audio.play("scrub", 0.15, -4.0 if a.is_worker else 0.0)
				break


func _sync_guests() -> void:
	for g in world.guests:
		if not _guest_views.has(g):
			var v := GuestView.new()
			v.setup(g)
			var used: Array[int] = []
			for other: GuestView in _guest_views.values():
				used.append(other.art_index)
			v.pick_art(used)
			_ysort.add_child(v)
			_guest_views[g] = v
	for g: Guest in _guest_views.keys():
		if not world.guests.has(g):
			(_guest_views[g] as Node).queue_free()
			_guest_views.erase(g)


func _sync_puddles() -> void:
	for p in world.puddles:
		if not _puddle_views.has(p):
			var v := PuddleView.new()
			v.setup(p)
			_ground.add_child(v)
			_puddle_views[p] = v
	for p: Puddle in _puddle_views.keys():
		if not world.puddles.has(p):
			(_puddle_views[p] as Node).queue_free()
			_puddle_views.erase(p)


func hover_dixi(world_pos: Vector2) -> Dixi:
	var found := world.dixi_at(world_pos)
	for v in dixi_views:
		v.hovered = v.dixi == found
	return found


func float_text(at: Vector2, text: String, color: Color, size: int = 34) -> void:
	Fx.float_text(_fx, at, text, color, size)


# --------------------------------------------------------------------------
# Ereignisse -> Juice
# --------------------------------------------------------------------------

func _on_cleaned(d: Dixi, reward: float, a: Actor, stage: int) -> void:
	dixi_views[d.index].pop()
	Fx.burst(_fx, d.pos + Vector2(0, -90), "sparkle")
	var size: int = [30, 30, 38, 48][stage]
	var col := Color("ffe066") if stage < 3 else Color("b6ff6b")
	float_text(d.pos + Vector2(0, -150), "+" + Fmt.money(reward), col, size)
	Audio.play("coin", 0.05, 0.0 if not a.is_worker else -6.0)
	Audio.play("sparkle", 0.05, -4.0)
	if not a.is_worker:
		coins_earned.emit(d.pos + Vector2(0, -120), reward)
	else:
		coins_earned.emit(d.pos + Vector2(0, -120), -reward)


func _on_puked(a: Actor) -> void:
	Audio.play("puke", 0.08, 0.0 if not a.is_worker else -5.0)
	float_text(a.pos + Vector2(0, -170), tr("FX_PUKE"), Color("b6ff6b"), 40)
	get_tree().create_timer(0.6).timeout.connect(func() -> void:
		Fx.burst(_fx, a.pos + Vector2(a.facing * 60, -10), "puke_splat"))
	if not a.is_worker:
		_shake(14.0)


func _on_slipped(a: Actor) -> void:
	Audio.play("slip", 0.05)
	Fx.burst(_fx, a.pos, "splash")
	float_text(a.pos + Vector2(0, -170), tr("FX_SLIP"), Color("ffe25a"), 36)
	if not a.is_worker:
		_shake(7.0)


func _on_smoked(a: Actor) -> void:
	Audio.play("lighter", 0.05, 0.0 if not a.is_worker else -6.0)
	if a.is_worker:
		float_text(a.pos + Vector2(0, -170), tr("FX_SMOKE_BREAK"), Color("dfe6e9"), 26)


func _on_entered(a: Actor, d: Dixi, kind: int) -> void:
	Audio.play("door", 0.05)
	if kind == Actor.Task.PEE:
		Audio.play("pee", 0.03, -2.0)
	else:
		get_tree().create_timer(1.2).timeout.connect(func() -> void:
			Audio.play("fart", 0.12)
			Fx.burst(_fx, d.pos + Vector2(0, -120), "stink"))
	actor_views[a].bounce()


func _on_left(a: Actor, d: Dixi, kind: int) -> void:
	Audio.play("door", 0.05)
	var key := "FX_PEE_DONE" if kind == Actor.Task.PEE else "FX_POOP_DONE"
	float_text(d.pos + Vector2(0, -230), tr(key), Color("fff4e0"), 32)
	actor_views[a].bounce()


func _on_guest_finished(d: Dixi, g: Guest, tip: float) -> void:
	if tip > 0.0:
		float_text(d.pos + Vector2(0, -60), "+" + Fmt.money(tip), Color("ffe066"), 22)
	if g.disgusted:
		Fx.burst(_fx, d.door_pos() + Vector2(0, -60), "stink")
		if randf() < 0.3:
			Audio.play("gag", 0.15, -8.0)


func _on_worker_hired(a: Actor) -> void:
	_add_actor_view(a)
	Fx.burst(_fx, a.pos + Vector2(0, -60), "sparkle")
	float_text(a.pos + Vector2(0, -170), tr("FX_HIRED") % a.display_name, Color("7fe0ff"), 34)


func _on_worker_leveled(a: Actor) -> void:
	Audio.play("level_up", 0.02, -3.0)
	Fx.burst(_fx, a.pos + Vector2(0, -80), "sparkle")
	float_text(a.pos + Vector2(0, -190), tr("FX_LEVEL_UP") % a.level, Color("7fe0ff"), 32)


func _shake(amount: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam is ShakeCamera:
		(cam as ShakeCamera).shake(amount)
