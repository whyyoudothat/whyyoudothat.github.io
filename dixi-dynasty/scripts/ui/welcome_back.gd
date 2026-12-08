class_name WelcomeBack
extends PanelContainer
## "Willkommen zurück!" mit den Offline-Einnahmen.

signal collected

var info: Dictionary = {}


func _ready() -> void:
	custom_minimum_size = Vector2(640, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	add_child(v)
	var title := Juice.label(tr("WB_TITLE"), 50)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	var away := Juice.label(tr("WB_AWAY") % Fmt.duration(float(info.get("seconds", 0.0))), 26, UiTheme.TEXT_MUTED)
	away.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(away)
	var center := CenterContainer.new()
	v.add_child(center)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	center.add_child(row)
	row.add_child(ItemIcon.new("coin", 84))
	var amount := Juice.label("+" + Fmt.money(float(info.get("amount", 0.0))), 64, UiTheme.GOLD_TEXT)
	row.add_child(amount)
	var earned := Juice.label(tr("WB_EARNED"), 24)
	earned.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	earned.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(earned)
	if float(info.get("seconds", 0.0)) > float(info.get("capped", 0.0)) + 1.0:
		var cap := Juice.label(tr("WB_CAPPED") % Fmt.duration(float(info.get("capped", 0.0))), 20, UiTheme.TEXT_MUTED)
		cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(cap)
	var b := Button.new()
	b.text = tr("WB_COLLECT")
	b.custom_minimum_size = Vector2(0, 80)
	b.add_theme_font_size_override("font_size", 32)
	Juice.button(b)
	b.pressed.connect(func() -> void:
		Audio.play("cash")
		collected.emit())
	v.add_child(b)
	Audio.play("welcome")
