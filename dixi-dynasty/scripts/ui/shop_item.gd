class_name ShopItem
extends Button
## Eine Karte im Shop. Bleibt klickbar, auch wenn zu teuer (dann "Nö"-Feedback).

signal buy_requested(item_id: String)

var item: Dictionary = {}
var world: World
var _icon: ItemIcon
var _name: Label
var _level: Label
var _desc: Label
var _cost_panel: PanelContainer
var _cost: Label
var _was_affordable: bool = false


func setup(p_world: World, p_item: Dictionary) -> void:
	world = p_world
	custom_minimum_size = Vector2(0, 136)
	focus_mode = Control.FOCUS_NONE
	add_theme_stylebox_override("normal", UiTheme.box(UiTheme.PANEL_2, 18, 4, UiTheme.TEXT, 5, 10))
	add_theme_stylebox_override("hover", UiTheme.box(UiTheme.PANEL_HOVER, 18, 4, UiTheme.TEXT, 5, 10))
	add_theme_stylebox_override("pressed", UiTheme.box(UiTheme.PANEL, 18, 4, UiTheme.TEXT, 2, 10))
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 12
	row.offset_right = -12
	row.offset_top = 8
	row.offset_bottom = -8
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	_icon = ItemIcon.new("", 76)
	_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_icon)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(col)
	_name = Juice.label("", 22)
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	col.add_child(_name)
	_level = Juice.label("", 17, UiTheme.TEXT_MUTED)
	col.add_child(_level)
	_desc = Juice.label("", 16, Color("c9d1d6"))
	_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc.max_lines_visible = 3
	_desc.add_theme_constant_override("line_spacing", -3)
	col.add_child(_desc)
	_cost_panel = PanelContainer.new()
	_cost_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_cost_panel.custom_minimum_size = Vector2(104, 50)
	_cost_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_cost_panel)
	_cost = Juice.label("", 22)
	_cost.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cost.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_cost_panel.add_child(_cost)
	for c in [_name, _level, _desc, _cost]:
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	Juice.button(self, 1.02)
	pressed.connect(func() -> void: buy_requested.emit(str(item["id"])))
	update_item(p_item)


func update_item(p_item: Dictionary) -> void:
	item = p_item
	_icon.set_icon(str(item["icon"]))
	_name.text = tr(str(item["name"]))
	_desc.text = tr(str(item["desc"]))
	_level.text = _level_text()
	var affordable := Shop.can_buy(world, item)
	var pill_col := UiTheme.GREEN
	var text_col := UiTheme.TEXT
	if bool(item["maxed"]):
		_cost.text = tr("SHOP_MAX")
		pill_col = UiTheme.GOLD
		text_col = Color("15191c")
	elif bool(item["locked_phase"]):
		_cost.text = tr("SHOP_LOCKED")
		pill_col = UiTheme.GREY
	elif bool(item["needs_worker"]):
		_cost.text = Fmt.money(float(item["cost"]))
		pill_col = UiTheme.GREY
	else:
		_cost.text = Fmt.money(float(item["cost"]))
		if not affordable:
			pill_col = UiTheme.GREY
			text_col = Color("ff8a80")
	_cost.add_theme_color_override("font_color", text_col)
	_cost_panel.add_theme_stylebox_override("panel", UiTheme.box(pill_col, 14, 3, UiTheme.TEXT, 3, 8))
	_icon.dim = bool(item["locked_phase"])
	modulate = Color(1, 1, 1, 0.7) if bool(item["locked_phase"]) or bool(item["maxed"]) else Color.WHITE
	tooltip_text = _tooltip()
	if affordable and not _was_affordable:
		Juice.pop(_cost_panel, 1.2)
	_was_affordable = affordable


func _level_text() -> String:
	var id: String = item["id"]
	if id == "worker_hire":
		return tr("SHOP_WORKERS_COUNT") % [int(item["level"]), int(item["max_level"])] + "  ·  " + tr(str(item.get("site_name", "")))
	if id == "dixi_order":
		return tr("SHOP_DIXI_COUNT") % [int(item["level"]), int(item["max_level"])] + "  ·  " + tr(str(item.get("site_name", "")))
	if id == "site_unlock":
		return tr("SHOP_SITE_NEXT") % [int(item["level"]) + 1, int(item["max_level"])]
	if id in ["tool", "mask", "worker_tool", "worker_mask"]:
		var tiers: Array = world.data.tools if id.ends_with("tool") else world.data.masks
		var cur: Dictionary = tiers[int(item["level"])]
		return tr("SHOP_CURRENT") % tr(str(cur["name"]))
	return tr("SHOP_LEVEL") % [int(item["level"]), int(item["max_level"])]


func _tooltip() -> String:
	var lines: PackedStringArray = [tr(str(item["name"])), tr(str(item["desc"]))]
	var id: String = item["id"]
	if id in ["worker_tool", "worker_mask"]:
		lines.append(tr("SHOP_NEXT_TIER") % tr(str(item["tier_name"])))
	if bool(item["locked_phase"]):
		lines.append(tr("SHOP_LOCKED_HINT"))
	elif bool(item["needs_worker"]):
		lines.append(tr("SHOP_NEEDS_WORKER"))
	return "\n".join(lines)


func deny() -> void:
	Juice.shake(self)
