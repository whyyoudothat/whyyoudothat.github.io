class_name SettingsPanel
extends PanelContainer
## Einstellungen: Musik, Effekte, Maus, Kopfwippen, Sichtfeld, Vollbild, Sprache.
## Wirkt sofort.

signal closed

var _labels: Dictionary = {}
var _music: HSlider
var _sfx: HSlider
var _fullscreen: Button
var _invert: Button
var _lang: OptionButton
var _close: Button
var _title: Label


func _ready() -> void:
	custom_minimum_size = Vector2(640, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	add_child(v)
	_title = Juice.label("", 44)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_title)
	_music = _slider(v, "SET_MUSIC", Settings.music_volume, 0.0, 1.0, "%d %%", 100.0)
	_music.value_changed.connect(func(val: float) -> void:
		Settings.music_volume = val
		Settings.apply())
	_sfx = _slider(v, "SET_SFX", Settings.sfx_volume, 0.0, 1.0, "%d %%", 100.0)
	_sfx.value_changed.connect(func(val: float) -> void:
		Settings.sfx_volume = val
		Settings.apply()
		Audio.play("coin", 0.05))
	# Steuerung: wie schnell die Maus dreht, Y umkehren, Kopfwippen, Sichtfeld
	var mouse := _slider(v, "SET_MOUSE", Settings.mouse_sensitivity, 0.2, 3.0, "%.2f×")
	mouse.value_changed.connect(func(val: float) -> void:
		Settings.mouse_sensitivity = val)
	_invert = _toggle(_row(v, "SET_INVERT"), Settings.invert_y)
	_invert.toggled.connect(func(on: bool) -> void:
		Audio.play("click")
		Settings.invert_y = on
		_refresh_texts())
	var bob := _slider(v, "SET_BOB", Settings.head_bob, 0.0, 1.5, "%d %%", 100.0)
	bob.value_changed.connect(func(val: float) -> void:
		Settings.head_bob = val)
	var fov := _slider(v, "SET_FOV", Settings.fov_scale, 0.85, 1.25, "%d°", FpsPlayer.BASE_FOV)
	fov.value_changed.connect(func(val: float) -> void:
		Settings.fov_scale = val)
	_fullscreen = _toggle(_row(v, "SET_FULLSCREEN"), Settings.fullscreen)
	_fullscreen.toggled.connect(func(on: bool) -> void:
		Audio.play("click")
		Settings.fullscreen = on
		Settings.apply()
		_refresh_texts())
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


## Regler von lo bis hi. Mit fmt steht der Wert daneben (Wert * show_mul).
func _slider(parent: Control, key: String, value: float, lo: float = 0.0, hi: float = 1.0,
		fmt: String = "", show_mul: float = 1.0) -> HSlider:
	var row := _row(parent, key)
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = 0.01 if hi - lo < 1.0 else 0.05
	s.value = value
	s.custom_minimum_size = Vector2(280, 40)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.focus_mode = Control.FOCUS_NONE
	row.add_child(s)
	if fmt != "":
		var l := Juice.label("", 24)
		l.custom_minimum_size = Vector2(84, 0)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(l)
		var upd := func(val: float) -> void:
			var x := val * show_mul
			if fmt.contains("%d"):
				l.text = fmt % roundi(x)
			else:
				l.text = fmt % x
		upd.call(value)
		s.value_changed.connect(upd)
	return s


## An/Aus-Schalter (grün, wenn an).
func _toggle(row: HBoxContainer, on: bool) -> Button:
	var b := Button.new()
	b.toggle_mode = true
	b.button_pressed = on
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(220, 56)
	b.add_theme_stylebox_override("normal", UiTheme.box(UiTheme.PANEL_2))
	b.add_theme_stylebox_override("hover", UiTheme.box(UiTheme.PANEL_HOVER))
	b.add_theme_stylebox_override("pressed", UiTheme.box(UiTheme.GREEN))
	b.add_theme_stylebox_override("hover_pressed", UiTheme.box(UiTheme.GREEN_HOVER))
	Juice.button(b)
	row.add_child(b)
	return b


func _refresh_texts() -> void:
	_title.text = tr("SET_TITLE")
	for key: String in _labels:
		(_labels[key] as Label).text = tr(key)
	_close.text = tr("SET_CLOSE")
	_fullscreen.text = tr("SET_ON") if _fullscreen.button_pressed else tr("SET_OFF")
	_invert.text = tr("SET_ON") if _invert.button_pressed else tr("SET_OFF")
