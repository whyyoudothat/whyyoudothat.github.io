class_name Juice
extends RefCounted
## Macht Buttons lebendig: Hover-Vergrößerung, Klick-Stauchung, Sounds.


static func button(b: BaseButton, hover_scale: float = 1.05) -> void:
	b.resized.connect(func() -> void: b.pivot_offset = b.size / 2.0)
	b.pivot_offset = b.size / 2.0
	b.mouse_entered.connect(func() -> void:
		if b.disabled:
			return
		Audio.play("hover", 0.1, -6.0)
		_tween(b, Vector2.ONE * hover_scale, 0.12))
	b.mouse_exited.connect(func() -> void: _tween(b, Vector2.ONE, 0.15))
	b.button_down.connect(func() -> void: _tween(b, Vector2.ONE * 0.93, 0.06))
	b.button_up.connect(func() -> void: _tween(b, Vector2.ONE * (hover_scale if b.is_hovered() else 1.0), 0.18))


static func _tween(c: Control, to: Vector2, time: float) -> void:
	if not c.is_inside_tree():
		return
	var tw := c.create_tween()
	tw.tween_property(c, "scale", to, time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


static func pop(c: Control, amount: float = 1.15) -> void:
	if not c.is_inside_tree():
		return
	c.pivot_offset = c.size / 2.0
	var tw := c.create_tween()
	tw.tween_property(c, "scale", Vector2.ONE * amount, 0.08)
	tw.tween_property(c, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


static func shake(c: Control) -> void:
	if not c.is_inside_tree():
		return
	var start := c.position
	var tw := c.create_tween()
	for i in 4:
		tw.tween_property(c, "position", start + Vector2(10 if i % 2 == 0 else -10, 0), 0.04)
	tw.tween_property(c, "position", start, 0.04)


## Panel weich einblenden (von unten hochfedern).
static func appear(c: Control) -> void:
	c.pivot_offset = c.size / 2.0
	c.modulate.a = 0.0
	c.scale = Vector2.ONE * 0.85
	var tw := c.create_tween().set_parallel()
	tw.tween_property(c, "modulate:a", 1.0, 0.2)
	tw.tween_property(c, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


static func label(text: String, size: int, color: Color = UiTheme.TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l
