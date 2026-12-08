extends Node
## Hält Daten, Spielstand und Welt. Kümmert sich um Laden/Speichern,
## Autosave, Offline-Einnahmen und Szenenwechsel.

const MENU_SCENE := "res://scenes/main_menu.tscn"
const GAME_SCENE := "res://scenes/game.tscn"

var data: GameData
var state: GameState
var world: World
## Offline-Ergebnis für das Willkommen-zurück-Fenster: {"seconds", "amount"} oder {}.
var pending_offline: Dictionary = {}
var _autosave: Timer
var _fade: ColorRect
var _fade_layer: CanvasLayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	data = GameData.load_from("res://data")
	InputSetup.ensure_actions()
	# Theme global setzen: gilt so auch unter CanvasLayern (HUD, Popups).
	var theme := UiTheme.build()
	ThemeDB.get_default_theme().merge_with(theme)
	ThemeDB.fallback_font = theme.default_font
	ThemeDB.fallback_font_size = theme.default_font_size
	get_tree().root.theme = theme
	get_tree().set_auto_accept_quit(false)
	_autosave = Timer.new()
	_autosave.wait_time = float(data.balance.get("autosave_seconds", 30.0))
	_autosave.timeout.connect(save_game)
	add_child(_autosave)
	_build_fade()


func _exit_tree() -> void:
	if world != null:
		world.dispose()
		world = null


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit_game()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		save_game()


# --------------------------------------------------------------------------
# Spielstand
# --------------------------------------------------------------------------

func has_save() -> bool:
	return SaveSystem.has_save() and not SaveSystem.load_latest().is_empty()


func new_game() -> void:
	SaveSystem.archive_for_new_game()
	state = GameState.new()
	state.money = float(data.balance.get("start_money", 0.0))
	state.last_saved_unix = Time.get_unix_time_from_system()
	pending_offline = {}
	_start_world()
	save_game()
	change_scene(GAME_SCENE)


func continue_game() -> void:
	var loaded := SaveSystem.load_latest()
	if loaded.is_empty():
		new_game()
		return
	state = GameState.from_dict(loaded["data"])
	_apply_offline()
	_start_world()
	change_scene(GAME_SCENE)


## Für den Direktstart der Spielszene im Editor (F6): Spielstand laden oder neu anfangen.
func ensure_world() -> void:
	if world != null:
		return
	var loaded := SaveSystem.load_latest()
	state = GameState.from_dict(loaded["data"]) if not loaded.is_empty() else GameState.new()
	_start_world()


func _apply_offline() -> void:
	pending_offline = {}
	var now := Time.get_unix_time_from_system()
	var elapsed: float = now - state.last_saved_unix
	if elapsed < data.num("offline", "min_seconds", 60.0) or state.last_saved_unix <= 0.0:
		return
	# Während man weg war, haben die Festbesucher fleißig "nachgeladen".
	for i in state.dixi_dirt.size():
		state.dixi_dirt[i] = maxf(state.dixi_dirt[i], data.num("dirt", "max", 3.0) * randf_range(0.6, 1.0))
	if state.passive_rate <= 0.0:
		return
	var capped: float = minf(elapsed, data.num("offline", "max_hours", 8.0) * 3600.0)
	var amount: float = capped * state.passive_rate * data.num("offline", "efficiency", 1.0)
	state.money += amount
	state.add_stat("earned", amount)
	pending_offline = {"seconds": elapsed, "capped": capped, "amount": amount}


func _start_world() -> void:
	if world != null:
		world.dispose()
	world = World.new(data, state)
	world.achievement_unlocked.connect(func(id: String) -> void: Events.achievement_unlocked.emit(id))
	world.goal_completed.connect(func(i: int, r: float) -> void: Events.goal_completed.emit(i, r))
	world.purchased.connect(func(id: String) -> void: Events.purchase_made.emit(id))
	_autosave.start()


func save_game() -> void:
	if world == null or state == null:
		return
	world.sync_to_state()
	state.last_saved_unix = Time.get_unix_time_from_system()
	if SaveSystem.save(state.to_dict(), GameState.VERSION):
		Events.game_saved.emit()


func go_to_menu() -> void:
	save_game()
	_autosave.stop()
	change_scene(MENU_SCENE)
	await get_tree().create_timer(0.5).timeout
	if world != null:
		world.dispose()
		world = null


func quit_game() -> void:
	save_game()
	Settings.save_settings()
	if world != null:
		world.dispose()
	get_tree().quit()


# --------------------------------------------------------------------------
# Weiche Szenenwechsel
# --------------------------------------------------------------------------

func _build_fade() -> void:
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 100
	add_child(_fade_layer)
	_fade = ColorRect.new()
	_fade.color = Color(0.1, 0.08, 0.12, 0.0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade_layer.add_child(_fade)


func change_scene(path: String) -> void:
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.25)
	tw.tween_callback(func() -> void:
		get_tree().paused = false
		get_tree().change_scene_to_file(path))
	tw.tween_interval(0.05)
	tw.tween_property(_fade, "color:a", 0.0, 0.35)
	tw.tween_callback(func() -> void: _fade.mouse_filter = Control.MOUSE_FILTER_IGNORE)
