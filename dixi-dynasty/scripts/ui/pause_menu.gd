class_name PauseMenu
extends PanelContainer
## Pausemenü: Weiter, Einstellungen, Hauptmenü, Beenden.

signal resume_requested
signal settings_requested

var _buttons: Dictionary = {}
var _title: Label


func _ready() -> void:
	custom_minimum_size = Vector2(520, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	add_child(v)
	_title = Juice.label(tr("PAUSE_TITLE"), 48)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_title)
	_add(v, "PAUSE_RESUME", func() -> void: resume_requested.emit(), UiTheme.GREEN)
	_add(v, "PAUSE_SETTINGS", func() -> void: settings_requested.emit(), UiTheme.PANEL_2)
	_add(v, "PAUSE_MENU", func() -> void: Game.go_to_menu(), UiTheme.PANEL_2)
	_add(v, "PAUSE_QUIT", func() -> void: Game.quit_game(), Color("7a2a22"))


func _add(parent: Control, key: String, cb: Callable, col: Color) -> void:
	var b := Button.new()
	b.text = tr(key)
	b.custom_minimum_size = Vector2(0, 76)
	b.add_theme_stylebox_override("normal", UiTheme.box(col))
	b.add_theme_stylebox_override("hover", UiTheme.box(col.lightened(0.15)))
	b.add_theme_stylebox_override("pressed", UiTheme.box(col.darkened(0.1), 16, 4, UiTheme.TEXT, 2))
	b.focus_mode = Control.FOCUS_NONE
	Juice.button(b)
	b.pressed.connect(func() -> void:
		Audio.play("click")
		cb.call())
	parent.add_child(b)
	_buttons[key] = b
