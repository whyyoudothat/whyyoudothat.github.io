extends Control
## Hauptmenü: animierter Titel, Festwiese im Hintergrund, große Buttons.

const TITLE := "DIXI DYNASTY"

var _letters: Array[Label] = []
var _t: float = 0.0
var _buttons: VBoxContainer
var _overlay: Overlay
var _subtitle: Label
var _mascot: MenuMascot


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := FestivalBackground.new()
	bg.show_sign = false
	bg.position = Vector2(-80, 40)
	add_child(bg)
	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.07, 0.15, 0.25)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	_mascot = MenuMascot.new()
	_mascot.anchor_left = 1.0
	_mascot.anchor_right = 1.0
	_mascot.anchor_top = 0.5
	_mascot.anchor_bottom = 0.5
	_mascot.offset_left = -820
	_mascot.offset_top = -260
	add_child(_mascot)
	_build_title()
	_buttons = VBoxContainer.new()
	_buttons.add_theme_constant_override("separation", 18)
	_buttons.position = Vector2(150, 470)
	_buttons.custom_minimum_size = Vector2(520, 0)
	add_child(_buttons)
	var version := Juice.label("v" + str(ProjectSettings.get_setting("application/config/version", "0.1")), 20, Color(1, 1, 1, 0.8))
	version.anchor_top = 1.0
	version.anchor_bottom = 1.0
	version.position = Vector2(24, -44)
	add_child(version)
	Events.language_changed.connect(_rebuild_buttons)
	_rebuild_buttons()


func _build_title() -> void:
	var row := HBoxContainer.new()
	row.position = Vector2(140, 150)
	row.add_theme_constant_override("separation", 2)
	add_child(row)
	var colors: Array[Color] = [Color("ffd23c"), Color("7fe0ff"), Color("5ccf6b"), Color("ff9f43"), Color("ff8fab")]
	for i in TITLE.length():
		var ch := TITLE[i]
		var l := UiTheme.outlined_label(ch, 128, colors[i % colors.size()], 26)
		if ch == " ":
			l.custom_minimum_size = Vector2(40, 0)
		row.add_child(l)
		_letters.append(l)
	_subtitle = UiTheme.outlined_label("", 40, Color.WHITE, 12)
	_subtitle.position = Vector2(150, 320)
	add_child(_subtitle)


func _rebuild_buttons() -> void:
	_subtitle.text = tr("MENU_SUBTITLE")
	for c in _buttons.get_children():
		c.queue_free()
	if Game.has_save():
		_add_button("MENU_CONTINUE", UiTheme.GREEN, func() -> void: Game.continue_game())
		_add_button("MENU_NEW", UiTheme.GOLD, _confirm_new_game)
	else:
		_add_button("MENU_PLAY", UiTheme.GREEN, func() -> void: Game.new_game())
	_add_button("MENU_SETTINGS", UiTheme.BLUE, _open_settings)
	_add_button("MENU_QUIT", UiTheme.RED, func() -> void: Game.quit_game())


func _add_button(key: String, col: Color, cb: Callable) -> void:
	var b := Button.new()
	b.text = tr(key)
	b.custom_minimum_size = Vector2(520, 88)
	b.add_theme_font_size_override("font_size", 36)
	b.add_theme_stylebox_override("normal", UiTheme.box(col, 20, 5, UiTheme.INK, 8))
	b.add_theme_stylebox_override("hover", UiTheme.box(col.lightened(0.15), 20, 5, UiTheme.INK, 8))
	b.add_theme_stylebox_override("pressed", UiTheme.box(col.darkened(0.1), 20, 5, UiTheme.INK, 3))
	b.focus_mode = Control.FOCUS_NONE
	Juice.button(b, 1.04)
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


func _process(delta: float) -> void:
	_t += delta
	for i in _letters.size():
		var l := _letters[i]
		l.position.y = sin(_t * 2.4 + i * 0.45) * 10.0
		l.rotation = sin(_t * 1.7 + i * 0.8) * 0.05
		l.pivot_offset = l.size / 2.0


class MenuMascot extends Control:
	## Großes Dixi mit winkendem Putzmann und Fliegen fürs Hauptmenü.
	var _t: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(700, 640)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var base := Vector2(330, 600)
		var col := Color("3fa7d6")
		draw_set_transform(base, 0.0, Vector2(2.2, 2.2))
		Paint.shadow(self, Vector2(0, 4), 80, 22)
		Paint.rrect(self, Rect2(-64, -176, 128, 176), 12, col)
		Paint.rrect(self, Rect2(-72, -202, 144, 34), 14, col.lightened(0.35))
		Paint.rrect(self, Rect2(-46, -146, 92, 140), 8, col.darkened(0.18))
		Paint.rrect(self, Rect2(-20, -168, 40, 16), 6, Color("6bd36b"), 3.0)
		Paint.circle(self, Vector2(32, -70), 6, Color("e8e2d8"), 3.0)
		for i in 4:
			var ph := i * 1.9
			var p := Vector2(sin(_t * (1.4 + i * 0.3) + ph) * 90.0, -110 + cos(_t * (2.1 + i * 0.2) + ph) * 70.0)
			Paint.fly(self, p, _t + i)
		draw_set_transform(Vector2.ZERO)
		PersonPainter.draw(self, {
			"xform": Transform2D(0.0, Vector2(2.0, 2.0), 0.0, base + Vector2(250, 0)),
			"facing": -1.0, "walk": _t * 2.0, "walking": false,
			"scrub": _t * 0.35, "shirt": Color("ff7a45"), "hat": PersonPainter.Hat.CAP,
			"hat_color": Color("e74c3c"), "tool": 0, "face": PersonPainter.Face.HAPPY,
			"skin": PersonPainter.SKIN_TONES[1], "squash": 1.0 + sin(_t * 3.0) * 0.03,
		})
		draw_set_transform(Vector2.ZERO)
