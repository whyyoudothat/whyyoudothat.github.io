class_name ShopPanel
extends PanelContainer
## Rechte Seitenleiste: Shop mit drei Reitern.

signal menu_pressed

const TABS: Array[String] = [Shop.CAT_WORLD, Shop.CAT_GEAR, Shop.CAT_UPGRADES, Shop.CAT_TEAM]
const TAB_KEYS: Array[String] = ["SHOP_TAB_WORLD", "SHOP_TAB_GEAR", "SHOP_TAB_UPGRADES", "SHOP_TAB_TEAM"]

var world: World
var _tab: String = Shop.CAT_GEAR
var _tab_buttons: Array[Button] = []
var _badges: Array[Label] = []
var _list: VBoxContainer
var _cards: Dictionary = {}
var _title: Label
var _refresh: float = 0.0


func setup(p_world: World) -> void:
	world = p_world
	add_theme_stylebox_override("panel", UiTheme.box(UiTheme.PANEL, 6, 1, UiTheme.TEXT, 0, 16))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	_title = Juice.label("", 40)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_title)
	var menu := Button.new()
	menu.custom_minimum_size = Vector2(64, 56)
	menu.tooltip_text = tr("PAUSE_TITLE")
	var burger := ItemIcon.new("menu", 44)
	burger.position = Vector2(10, 6)
	menu.add_child(burger)
	menu.focus_mode = Control.FOCUS_NONE
	menu.add_theme_stylebox_override("normal", UiTheme.box(UiTheme.PANEL))
	menu.add_theme_stylebox_override("hover", UiTheme.box(UiTheme.PANEL_HOVER))
	menu.add_theme_font_size_override("font_size", 34)
	Juice.button(menu)
	menu.pressed.connect(func() -> void:
		Audio.play("click")
		menu_pressed.emit())
	head.add_child(menu)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	v.add_child(tabs)
	for i in TABS.size():
		var b := Button.new()
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 54)
		b.add_theme_font_size_override("font_size", 18)
		for fc: String in ["font_color", "font_hover_color", "font_focus_color"]:
			b.add_theme_color_override(fc, UiTheme.TEXT)
		for fc: String in ["font_pressed_color", "font_hover_pressed_color"]:
			b.add_theme_color_override(fc, Color("15191c"))
		b.add_theme_stylebox_override("normal", UiTheme.box(UiTheme.PANEL_2, 14, 4, UiTheme.TEXT, 3, 6))
		b.add_theme_stylebox_override("hover", UiTheme.box(UiTheme.PANEL, 14, 4, UiTheme.TEXT, 3, 6))
		b.add_theme_stylebox_override("pressed", UiTheme.box(UiTheme.GOLD, 14, 4, UiTheme.TEXT, 3, 6))
		b.add_theme_stylebox_override("hover_pressed", UiTheme.box(UiTheme.GOLD, 14, 4, UiTheme.TEXT, 3, 6))
		var cat: String = TABS[i]
		b.pressed.connect(func() -> void:
			Audio.play("pop", 0.05, -4.0)
			set_tab(cat))
		Juice.button(b, 1.04)
		tabs.add_child(b)
		_tab_buttons.append(b)
		var badge := UiTheme.outlined_label("", 18, Color.WHITE, 0)
		badge.add_theme_stylebox_override("normal", UiTheme.box(UiTheme.RED, 12, 3, UiTheme.TEXT, 0, 6))
		badge.position = Vector2(-6, -12)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(badge)
		_badges.append(badge)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 10)
	scroll.add_child(_list)
	world.purchased.connect(func(_id: String) -> void: _rebuild())
	Events.language_changed.connect(refresh_texts)
	refresh_texts()


func refresh_texts() -> void:
	_title.text = tr("SHOP_TITLE")
	for i in _tab_buttons.size():
		_tab_buttons[i].text = tr(TAB_KEYS[i])
	_rebuild()


func set_tab(cat: String) -> void:
	_tab = cat
	_rebuild()


func _rebuild() -> void:
	for i in _tab_buttons.size():
		_tab_buttons[i].button_pressed = TABS[i] == _tab
	for c in _list.get_children():
		c.queue_free()
	_cards.clear()
	for it in Shop.items(world):
		if it["category"] != _tab:
			continue
		var card := ShopItem.new()
		card.setup(world, it)
		card.buy_requested.connect(_on_buy.bind(card))
		_list.add_child(card)
		_cards[it["id"]] = card
	_refresh = 0.0


func _on_buy(id: String, card: ShopItem) -> void:
	if Shop.buy(world, id):
		Audio.play("cash", 0.03)
		var at := card.get_global_rect().get_center()
		get_tree().call_group("hud", "purchase_feedback", at, float(card.item["cost"]))
	else:
		Audio.play("deny", 0.05)
		card.deny()


func _process(delta: float) -> void:
	_refresh -= delta
	if _refresh > 0.0:
		return
	_refresh = 0.2
	var counts := {}
	for it in Shop.items(world):
		if Shop.can_buy(world, it):
			counts[it["category"]] = int(counts.get(it["category"], 0)) + 1
		var card: ShopItem = _cards.get(it["id"])
		if card != null:
			card.update_item(it)
	for i in TABS.size():
		var n: int = counts.get(TABS[i], 0)
		_badges[i].text = str(n)
		_badges[i].visible = n > 0 and TABS[i] != _tab
