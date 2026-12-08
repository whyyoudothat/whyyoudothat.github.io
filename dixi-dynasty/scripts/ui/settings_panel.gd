class_name SettingsPanel
extends PanelContainer
## Einstellungen: Musik, Effekte, Vollbild, Sprache. Wirkt sofort.

signal closed

var _labels: Dictionary = {}
var _music: HSlider
var _sfx: HSlider
var _fullscreen: Button
var _lang: OptionButton
var _close: Button
var _title: Label


func _ready() -> void:
	custom_minimum_size = Vector2(640, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	add_child(v)
	_title = Juice.label("", 44)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_title)
	_music = _slider(v, "SET_MUSIC", Settings.music_volume)
	_music.value_changed.connect(func(val: float) -> void:
		Settings.music_volume = val
		Settings.apply())
	_sfx = _slider(v, "SET_SFX", Settings.sfx_volume)
	_sfx.value_changed.connect(func(val: float) -> void:
		Settings.sfx_volume = val
		Settings.apply()
		Audio.play("coin", 0.05))
	var row := _row(v, "SET_FULLSCREEN")
	_fullscreen = Button.new()
	_fullscreen.toggle_mode = true
	_fullscreen.button_pressed = Settings.fullscreen
	_fullscreen.focus_mode = Control.FOCUS_NONE
	_fullscreen.custom_minimum_size = Vector2(220, 56)
	_fullscreen.add_theme_stylebox_override("normal", UiTheme.box(UiTheme.PANEL_2))
	_fullscreen.add_theme_stylebox_override("hover", UiTheme.box(UiTheme.PANEL_HOVER))
	_fullscreen.add_theme_stylebox_override("pressed", UiTheme.box(UiTheme.GREEN))
	_fullscreen.add_theme_stylebox_override("hover_pressed", UiTheme.box(UiTheme.GREEN_HOVER))
	Juice.button(_fullscreen)
	_fullscreen.toggled.connect(func(on: bool) -> void:
		Audio.play("click")
		Settings.fullscreen = on
		Settings.apply()
		_refresh_texts())
	row.add_child(_fullscreen)
	var lrow := _row(v, "SET_LANGUAGE")
	_lang = OptionButton.new()
	_lang.focus_mode = Control.FOCUS_NONE
	_lang.custom_minimum_size = Vector2(220, 56)
	_lang.add_item("English")
	_lang.add_item("Deutsch")
	_lang.selected = Settings.LANGUAGES.find(Settings.language)
	_lang.item_selected.connect(func(i: int) -> void:
		Audio.play("click")
		Settings.language = Settings.LANGUAGES[i]
		Settings.apply())
	lrow.add_child(_lang)
	_close = Button.new()
	_close.custom_minimum_size = Vector2(0, 70)
	_close.focus_mode = Control.FOCUS_NONE
	Juice.button(_close)
	_close.pressed.connect(func() -> void:
		Audio.play("click")
		Settings.save_settings()
		closed.emit())
	v.add_child(_close)
	Events.language_changed.connect(_refresh_texts)
	_refresh_texts()


func _row(parent: Control, key: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	parent.add_child(row)
	var l := Juice.label("", 28)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	_labels[key] = l
	return row


func _slider(parent: Control, key: String, value: float) -> HSlider:
	var row := _row(parent, key)
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = value
	s.custom_minimum_size = Vector2(280, 40)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.focus_mode = Control.FOCUS_NONE
	row.add_child(s)
	return s


func _refresh_texts() -> void:
	_title.text = tr("SET_TITLE")
	for key: String in _labels:
		(_labels[key] as Label).text = tr(key)
	_close.text = tr("SET_CLOSE")
	_fullscreen.text = tr("SET_ON") if _fullscreen.button_pressed else tr("SET_OFF")
