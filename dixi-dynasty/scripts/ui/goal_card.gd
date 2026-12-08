class_name GoalCard
extends PanelContainer
## "Nächstes Ziel" – immer sichtbar, damit klar ist, was als Nächstes zu tun ist.

var world: World
var _header: Label
var _text: Label
var _bar: ProgressBar
var _count: Label
var _hint: Label
var _refresh: float = 0.0


func setup(p_world: World) -> void:
	world = p_world
	custom_minimum_size = Vector2(700, 0)
	add_theme_stylebox_override("panel", UiTheme.box(UiTheme.PANEL, 22, 5, UiTheme.TEXT, 7, 16))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	add_child(v)
	_header = Juice.label("", 18, UiTheme.GOLD_TEXT)
	_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_header)
	_text = Juice.label("", 30)
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_text)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.custom_minimum_size = Vector2(0, 24)
	_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_bar)
	_count = Juice.label("", 20, UiTheme.TEXT_MUTED)
	row.add_child(_count)
	_hint = Juice.label("", 18, UiTheme.TEXT_MUTED)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_hint)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Events.goal_completed.connect(_on_goal_completed)


func _process(delta: float) -> void:
	_refresh -= delta
	if _refresh > 0.0:
		return
	_refresh = 0.15
	_header.text = tr("GOAL_HEADER")
	var g: Dictionary = world.progression.current_goal()
	if g.is_empty():
		_text.text = tr("GOAL_ALL_DONE")
		_hint.text = tr("HINT_ALL_DONE")
		_bar.value = 1.0
		_bar.max_value = 1.0
		_count.text = ""
		return
	var p: Vector2 = world.progression.progress(g)
	var is_money: bool = str(g.get("key", "")) == "earned"
	var target_text := Fmt.money(p.y) if is_money else Fmt.number(p.y)
	var txt := tr(str(g["text"]))
	_text.text = txt % target_text if txt.contains("%s") else txt
	_hint.text = tr(str(g["hint"]))
	_bar.max_value = p.y
	_bar.value = minf(p.x, p.y)
	if is_money:
		_count.text = "%s / %s" % [Fmt.money(minf(p.x, p.y)), target_text]
	else:
		_count.text = "%s / %s" % [Fmt.number(minf(p.x, p.y)), target_text]


func _on_goal_completed(_index: int, reward: float) -> void:
	Audio.play("goal", 0.0)
	Juice.pop(self, 1.08)
	var flash := create_tween()
	modulate = Color(1.4, 1.3, 0.8)
	flash.tween_property(self, "modulate", Color.WHITE, 0.6)
	if reward > 0.0:
		get_tree().call_group("hud", "show_toast", tr("TOAST_GOAL_REWARD") % Fmt.money(reward), "goal")
	_refresh = 0.0
