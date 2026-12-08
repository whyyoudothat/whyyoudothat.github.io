class_name Overlay
extends Control
## Abgedunkelter Vollbild-Hintergrund mit einem zentrierten Panel (Pause, Dialoge).

var content: Control


static func create(panel: Control) -> Overlay:
	var o := Overlay.new()
	o.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	o.mouse_filter = Control.MOUSE_FILTER_STOP
	o.process_mode = Node.PROCESS_MODE_ALWAYS
	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.07, 0.13, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	o.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	o.add_child(center)
	center.add_child(panel)
	o.content = panel
	panel.ready.connect(func() -> void: Juice.appear.call_deferred(panel), CONNECT_ONE_SHOT)
	return o


func close() -> void:
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.15)
	tw.tween_callback(queue_free)


## Einfacher Ja/Nein-Dialog.
static func confirm(text_key: String, yes_key: String, no_key: String, on_yes: Callable) -> Overlay:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(620, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 22)
	panel.add_child(v)
	var l := Juice.label(TranslationServer.translate(text_key), 30)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(l)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	v.add_child(row)
	var o := create(panel)
	var no := Button.new()
	no.text = TranslationServer.translate(no_key)
	no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	no.custom_minimum_size = Vector2(0, 70)
	no.add_theme_stylebox_override("normal", UiTheme.box(UiTheme.PANEL_2))
	no.add_theme_stylebox_override("hover", UiTheme.box(UiTheme.PANEL_HOVER))
	Juice.button(no)
	no.pressed.connect(func() -> void:
		Audio.play("click")
		o.close())
	row.add_child(no)
	var yes := Button.new()
	yes.text = TranslationServer.translate(yes_key)
	yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yes.custom_minimum_size = Vector2(0, 70)
	Juice.button(yes)
	yes.pressed.connect(func() -> void:
		Audio.play("click")
		o.close()
		on_yes.call())
	row.add_child(yes)
	return o
