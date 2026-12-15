extends Node3D
## Spielszene in der Ich-Perspektive: verbindet Welt-Modell, 3D-Welt, Spielerkamera, HUD und Eingaben.
## Maus gefangen = umschauen. Tab öffnet den Shop (Maus frei), Esc das Menü.

var world: World
var world3d: FestWorld
var fps: FpsPlayer
var van: Van3D
var finale: Finale
var _map: WorldMap
var hud: Hud
var _ui: CanvasLayer
var _view_layer: CanvasLayer
var _overlay: Overlay
var _keys: Label
var _click_hint: Label


func _ready() -> void:
	Game.ensure_world()
	world = Game.world
	world3d = FestWorld.new()
	add_child(world3d)
	world3d.setup(world)
	_view_layer = CanvasLayer.new()
	_view_layer.layer = 5
	add_child(_view_layer)
	fps = FpsPlayer.new()
	add_child(fps)
	fps.setup(world, world3d, _view_layer)
	van = Van3D.new()
	world3d.add_child(van)
	van.setup(world, world3d)
	world3d.env.kick.van = van
	finale = Finale.new()
	world3d.add_child(finale)
	finale.setup(world, world3d)
	finale.finished.connect(_on_finale_done)
	WorldMap.prerender()
	_ui = CanvasLayer.new()
	_ui.layer = 10
	add_child(_ui)
	hud = Hud.new()
	_ui.add_child(hud)
	hud.setup(world, world3d.coins_earned, world3d.to_screen)
	hud.menu_requested.connect(open_pause)
	_keys = UiTheme.outlined_label("HUD_KEYS", 18, Color(1, 1, 1, 0.75), 0)
	_keys.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_keys)
	_click_hint = UiTheme.outlined_label("HUD_CLICK_TO_PLAY", 34, Color.WHITE, 0)
	_click_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_click_hint)
	_capture(true)
	world.story_event.connect(_on_story)
	if not Game.pending_offline.is_empty():
		_show_welcome_back.call_deferred()


func _process(delta: float) -> void:
	var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or Game.has_meta("test_look")
	fps.look_enabled = captured and not van.driving and not finale.active
	hud.visible = not finale.active
	hud.driving = van.driving
	if finale.active:
		world.input_move = Vector2.ZERO
		world.input_hold = false
	elif van.driving:
		world.input_move = Vector2.ZERO
		world.input_hold = false
		world.tick(delta)
	else:
		var held := (captured and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)) or Input.is_action_pressed("clean")
		fps.feed_input(held, delta)
		world.tick(delta)
		fps.after_tick(delta)
	_view_layer.visible = not van.driving and not finale.active
	_keys.text = "HUD_KEYS_VAN" if van.driving else "HUD_KEYS"
	var vp := get_viewport().get_visible_rect().size
	_keys.reset_size()
	_keys.position = Vector2(vp.x - _keys.size.x - 18.0, vp.y - 32.0)
	_keys.visible = not hud.shop_open
	_click_hint.visible = not captured and not hud.shop_open and not _overlay_open()
	_click_hint.reset_size()
	_click_hint.position = vp / 2.0 - _click_hint.size / 2.0 + Vector2(0, -80)


func _overlay_open() -> bool:
	return _overlay != null and is_instance_valid(_overlay)


func _capture(on: bool) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if on else Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if _overlay_open():
		return
	if event.is_action_pressed("shop"):
		_toggle_shop()
	elif event.is_action_pressed("pause"):
		if hud.shop_open:
			_toggle_shop()
		else:
			open_pause()
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED \
			and not hud.shop_open:
		_capture(true)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("use"):
		_use()
	elif event.is_action_pressed("map"):
		_toggle_map()
	elif van.driving:
		if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			van.look((event as InputEventMouseMotion).relative)
		elif event.is_action_pressed("clean"):
			van.horn()
		elif event.is_action_pressed("view"):
			van.toggle_view()
	elif event.is_action_pressed("smoke"):
		_action("smoke")
	elif event.is_action_pressed("pee"):
		_action("pee")
	elif event.is_action_pressed("poop"):
		_action("poop")


## F: in den Transporter ein- oder aussteigen.
func _use() -> void:
	if finale.active:
		return
	if finale.can_start(world.player.pos / Space.PX_PER_M):
		world.player_stop_task()
		finale.start(fps.camera)
		return
	if van.driving:
		fps.yaw = van.exit()
		fps.pitch = -0.1
		fps.camera.current = true
	elif fps.try_door_press():
		pass
	elif van.can_enter(world.player.pos / Space.PX_PER_M) and world.player.state != Actor.State.IN_DIXI:
		world.player_stop_task()
		van.enter()


func _toggle_map() -> void:
	if _map != null and is_instance_valid(_map):
		_map.queue_free()
		_map = null
		Audio.play("paper", 0.05, -6.0)
		return
	_map = WorldMap.new()
	_map.world = world
	_map.van = van
	_map.player_yaw = func() -> float: return van.yaw + PI if van.driving else fps.yaw
	_ui.add_child(_map)
	Audio.play("paper", 0.05, -6.0)


func _on_finale_done() -> void:
	fps.camera.current = true


func _toggle_shop() -> void:
	hud.set_shop_open(not hud.shop_open)
	_capture(not hud.shop_open)
	Audio.play("pop", 0.05, -6.0)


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


# --------------------------------------------------------------------------
# Overlays
# --------------------------------------------------------------------------

func _show(panel: Control) -> Overlay:
	if _overlay_open():
		_overlay.queue_free()
	_overlay = Overlay.create(panel)
	_ui.add_child(_overlay)
	get_tree().paused = true
	_capture(false)
	return _overlay


func _close_overlay() -> void:
	if _overlay_open():
		_overlay.close()
	_overlay = null
	get_tree().paused = false
	_capture(not hud.shop_open)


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


## Neue Story-Meldung: Titelseite der Dorfzeitung zeigen (wartet, bis nichts anderes offen ist).
func _on_story(id: String) -> void:
	if Game.has_meta("no_story"):
		return
	if _overlay_open() or hud.shop_open:
		get_tree().create_timer(2.0, false).timeout.connect(_on_story.bind(id))
		return
	var paper := StoryPaper.new()
	paper.story_id = id
	paper.issue = world.state.story_seen.size()
	paper.closed.connect(_close_overlay)
	_show(paper)


func _show_welcome_back() -> void:
	var wb := WelcomeBack.new()
	wb.info = Game.pending_offline
	Game.pending_offline = {}
	wb.collected.connect(func() -> void:
		_close_overlay()
		var cam := fps.camera
		world3d.float_text(cam.global_position - cam.global_transform.basis.z * 3.0, tr("WB_THANKS"), Color("ffe066"), 80))
	_show(wb)


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE:
		WorldMap.finish_task()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
