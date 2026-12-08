extends Node2D
## Spielszene: verbindet Welt-Modell, Ansicht, Kamera, HUD und Eingaben.

var world: World
var view: WorldView
var camera: ShakeCamera
var hud: Hud
var _ui: CanvasLayer
var _overlay: Overlay
var _mouse_held: bool = false


func _ready() -> void:
	Game.ensure_world()
	world = Game.world
	view = WorldView.new()
	add_child(view)
	view.setup(world)
	camera = ShakeCamera.new()
	camera.position = Vector2(900, 495)
	add_child(camera)
	camera.make_current()
	_ui = CanvasLayer.new()
	_ui.layer = 10
	add_child(_ui)
	hud = Hud.new()
	_ui.add_child(hud)
	hud.setup(world, view)
	hud.menu_requested.connect(open_pause)
	if not Game.pending_offline.is_empty():
		_show_welcome_back.call_deferred()


func _process(delta: float) -> void:
	world.input_move = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	world.input_hold = _mouse_held or Input.is_action_pressed("clean")
	world.tick(delta)
	var hovered := view.hover_dixi(get_global_mouse_position())
	var shape := Input.CURSOR_POINTING_HAND if hovered != null else Input.CURSOR_ARROW
	if Input.get_current_cursor_shape() != shape:
		Input.set_default_cursor_shape(shape)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_mouse_held = false


func _unhandled_input(event: InputEvent) -> void:
	if _overlay != null and is_instance_valid(_overlay):
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var pos := get_global_mouse_position()
		var d := world.dixi_at(pos)
		if d != null:
			world.player_go_clean(d)
			_mouse_held = true
			Audio.play("click", 0.1, -4.0)
		else:
			world.player_go_to(pos)
			view.float_text(pos, "•", Color.WHITE, 26)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("clean"):
		_clean_nearest()
	elif event.is_action_pressed("smoke"):
		_action("smoke")
	elif event.is_action_pressed("pee"):
		_action("pee")
	elif event.is_action_pressed("poop"):
		_action("poop")
	elif event.is_action_pressed("pause"):
		open_pause()


func _action(kind: String) -> void:
	var bar: ActionBar = null
	for c in hud.get_children():
		if c is ActionBar:
			bar = c
	if bar == null:
		return
	match kind:
		"smoke":
			bar._try_smoke()
		"pee":
			bar._try_toilet(Actor.Task.PEE)
		"poop":
			bar._try_toilet(Actor.Task.POOP)


## Leertaste ohne Ziel: zum dreckigsten Dixi in der Nähe laufen.
func _clean_nearest() -> void:
	var p := world.player
	if p.task == Actor.Task.CLEAN and p.task_dixi != null and p.task_dixi.stage() > 0:
		return
	var best: Dixi = null
	var best_score := -INF
	for d in world.dixis:
		if d.stage() == 0:
			continue
		var score := d.stage() * 1000.0 - p.pos.distance_to(d.door_pos())
		if score > best_score:
			best_score = score
			best = d
	if best != null:
		world.player_go_clean(best)


# --------------------------------------------------------------------------
# Overlays
# --------------------------------------------------------------------------

func _show(panel: Control) -> Overlay:
	if _overlay != null and is_instance_valid(_overlay):
		_overlay.queue_free()
	_overlay = Overlay.create(panel)
	_ui.add_child(_overlay)
	get_tree().paused = true
	_mouse_held = false
	return _overlay


func _close_overlay() -> void:
	if _overlay != null and is_instance_valid(_overlay):
		_overlay.close()
	_overlay = null
	get_tree().paused = false


func open_pause() -> void:
	Audio.play("pop")
	var menu := PauseMenu.new()
	menu.resume_requested.connect(_close_overlay)
	menu.settings_requested.connect(_open_settings)
	_show(menu)


func _open_settings() -> void:
	var s := SettingsPanel.new()
	s.closed.connect(open_pause)
	_show(s)


func _show_welcome_back() -> void:
	var wb := WelcomeBack.new()
	wb.info = Game.pending_offline
	Game.pending_offline = {}
	wb.collected.connect(func() -> void:
		_close_overlay()
		var at := Vector2(720, 540)
		view.float_text(at, tr("WB_THANKS"), Color("ffe066"), 40))
	_show(wb)


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE:
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
