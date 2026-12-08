extends Control
## Hauptmenü: Hintergrundbild, schlichter Titel, große Knöpfe.

const TITLE := "DIXI DYNASTY"

var _title: Label
var _buttons: VBoxContainer
var _overlay: Overlay
var _subtitle: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tex := Art.first(["menu_bg", "bg_village_fest"] as Array[String])
	if tex != null:
		var bg := TextureRect.new()
		bg.texture = tex
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bg)
	else:
		var fb := FestivalBackground.new()
		fb.show_sign = false
		fb.position = Vector2(-80, 40)
		add_child(fb)
	# Dunkler Verlauf von links, damit Titel und Knöpfe gut lesbar sind.
	var shade := TextureRect.new()
	var grad := Gradient.new()
	grad.set_color(0, Color(0.03, 0.035, 0.04, 0.92))
	grad.set_color(1, Color(0.03, 0.035, 0.04, 0.25 if tex != null else 0.6))
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0.25, 0)
	gt.fill_to = Vector2(0.85, 0)
	shade.texture = gt
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	_build_title()
	_buttons = VBoxContainer.new()
	_buttons.add_theme_constant_override("separation", 14)
	_buttons.position = Vector2(150, 470)
	_buttons.custom_minimum_size = Vector2(480, 0)
	add_child(_buttons)
	var version := Juice.label("v" + str(ProjectSettings.get_setting("application/config/version", "0.1")), 20, Color(1, 1, 1, 0.5))
	version.anchor_top = 1.0
	version.anchor_bottom = 1.0
	version.position = Vector2(24, -44)
	add_child(version)
	Events.language_changed.connect(_rebuild_buttons)
	_rebuild_buttons()


func _build_title() -> void:
	_title = UiTheme.outlined_label(TITLE, 120, Color.WHITE, 0)
	_title.position = Vector2(140, 160)
	_title.add_theme_constant_override("shadow_offset_y", 6)
	add_child(_title)
	var bar := ColorRect.new()
	bar.color = UiTheme.GOLD
	bar.position = Vector2(150, 318)
	bar.size = Vector2(160, 8)
	add_child(bar)
	_subtitle = Juice.label("", 36, UiTheme.TEXT_MUTED)
	_subtitle.position = Vector2(150, 346)
	add_child(_subtitle)


func _rebuild_buttons() -> void:
	_subtitle.text = tr("MENU_SUBTITLE")
	for c in _buttons.get_children():
		c.queue_free()
	if Game.has_save():
		_add_button("MENU_CONTINUE", true, func() -> void: Game.continue_game())
		_add_button("MENU_NEW", false, _confirm_new_game)
	else:
		_add_button("MENU_PLAY", true, func() -> void: Game.new_game())
	_add_button("MENU_SETTINGS", false, _open_settings)
	_add_button("MENU_QUIT", false, func() -> void: Game.quit_game())


func _add_button(key: String, primary: bool, cb: Callable) -> void:
	var b := Button.new()
	b.text = tr(key)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(480, 76)
	b.add_theme_font_size_override("font_size", 32)
	var col := UiTheme.GOLD if primary else Color(0.1, 0.11, 0.12, 0.85)
	b.add_theme_stylebox_override("normal", UiTheme.box(col, 4, 1, UiTheme.TEXT, 0, 28))
	b.add_theme_stylebox_override("hover", UiTheme.box(col.lightened(0.12), 4, 3, UiTheme.GOLD, 0, 28))
	b.add_theme_stylebox_override("pressed", UiTheme.box(col.darkened(0.15), 4, 1, UiTheme.TEXT, 0, 28))
	if primary:
		for fc: String in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(fc, Color("15191c"))
	b.focus_mode = Control.FOCUS_NONE
	Juice.button(b, 1.02)
	b.pressed.connect(func() -> void:
		Audio.play("click")
		cb.call())
	_buttons.add_child(b)


func _confirm_new_game() -> void:
	_overlay = Overlay.confirm("MENU_NEW_CONFIRM", "MENU_NEW_YES", "MENU_NEW_NO", func() -> void: Game.new_game())
	add_child(_overlay)


func _open_settings() -> void:
	var s := SettingsPanel.new()
	_overlay = Overlay.create(s)
	s.closed.connect(func() -> void: _overlay.close())
	add_child(_overlay)
