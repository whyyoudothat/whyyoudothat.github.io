class_name Hud
extends Control
## Bildschirm-Oberfläche im Spiel: Geld, Nächstes Ziel, Shop, Aktionen,
## Hinweise, Toasts und fliegende Münzen.

signal menu_requested

const SHOP_WIDTH := 470.0

var world: World
## Rechnet eine Weltposition (Pixel) in Bildschirmkoordinaten um.
var _to_screen: Callable
## Shop ist ein Menü, das man mit Tab öffnet (Maus wird dann frei).
var shop_open: bool = false
## Beim Fahren im Transporter: Werkzeugleiste und Lauf-Tipps ausblenden.
var driving: bool = false
var shop: ShopPanel
var _money_panel: PanelContainer
var _money_label: Label
var _rate_label: Label
var _location_label: Label
var _coin_icon: ItemIcon
var _goal: GoalCard
var _actions: ActionBar
var _hint: Label
var _toasts: VBoxContainer
var _fx_layer: Control
var _shown_money: float = 0.0
var _hint_text: String = ""


## coins: Signal(world_pos: Vector2, amount: float). to_screen: Callable(Vector2) -> Vector2.
func setup(p_world: World, coins: Signal, to_screen: Callable) -> void:
	world = p_world
	_to_screen = to_screen
	add_to_group("hud")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shown_money = world.state.money
	_build_money()
	_goal = GoalCard.new()
	_goal.setup(world)
	add_child(_goal)
	shop = ShopPanel.new()
	shop.setup(world)
	shop.anchor_left = 1.0
	shop.anchor_right = 1.0
	shop.anchor_bottom = 1.0
	shop.offset_left = -SHOP_WIDTH
	shop.offset_right = -14
	shop.offset_top = 14
	shop.offset_bottom = -14
	shop.menu_pressed.connect(func() -> void: menu_requested.emit())
	add_child(shop)
	shop.visible = false
	_actions = ActionBar.new()
	_actions.setup(world)
	_actions.anchor_top = 1.0
	_actions.anchor_bottom = 1.0
	_actions.offset_left = 16
	_actions.offset_top = -150
	_actions.offset_bottom = -16
	_actions.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(_actions)
	_hint = UiTheme.outlined_label("", 26, Color.WHITE, 0)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_stylebox_override("normal", UiTheme.box(Color(0.17, 0.13, 0.2, 0.82), 20, 0, UiTheme.TEXT, 0, 18))
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.visible = false
	add_child(_hint)
	_toasts = VBoxContainer.new()
	_toasts.add_theme_constant_override("separation", 10)
	_toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_toasts)
	_fx_layer = Control.new()
	_fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_fx_layer)
	coins.connect(_on_coins)
	Events.achievement_unlocked.connect(_on_achievement)
	Events.toast.connect(show_toast)
	resized.connect(_layout)
	_layout.call_deferred()


func _build_money() -> void:
	_money_panel = PanelContainer.new()
	_money_panel.position = Vector2(16, 14)
	_money_panel.custom_minimum_size = Vector2(400, 0)
	_money_panel.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.PANEL, 22, 5, UiTheme.TEXT, 7, 16))
	_money_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_money_panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	_money_panel.add_child(row)
	_coin_icon = ItemIcon.new("coin", 78)
	row.add_child(_coin_icon)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", -4)
	row.add_child(col)
	_money_label = Juice.label("", 52)
	col.add_child(_money_label)
	_rate_label = Juice.label("", 20, Color("7bd88f"))
	col.add_child(_rate_label)
	_location_label = Juice.label("", 18, UiTheme.TEXT_MUTED)
	col.add_child(_location_label)


## Shop ein-/ausblenden.
func set_shop_open(open: bool) -> void:
	shop_open = open
	shop.visible = open
	_layout()
	_hint_text = "?"


func _world_width() -> float:
	return size.x - (SHOP_WIDTH if shop_open else 0.0)


func _layout() -> void:
	var world_w := _world_width()
	_goal.position = Vector2(maxf(440.0, world_w / 2.0 - _goal.size.x / 2.0 + 120.0), 14)
	if _goal.position.x + _goal.size.x > world_w - 10.0:
		_goal.position.x = maxf(430.0, world_w - _goal.size.x - 10.0)
	_toasts.position = Vector2(world_w - 470.0, 200)
	_toasts.size = Vector2(450, 0)
	_hint.position = Vector2(820.0, size.y - 205.0)
	_hint.position.x = maxf(20.0, world_w / 2.0 - _hint.size.x / 2.0)


func _process(delta: float) -> void:
	_shown_money = lerpf(_shown_money, world.state.money, minf(1.0, delta * 9.0))
	if absf(_shown_money - world.state.money) < 0.05:
		_shown_money = world.state.money
	_money_label.text = Fmt.money(_shown_money)
	var rate := world.state.passive_rate
	_rate_label.text = tr("HUD_PASSIVE") % Fmt.money(rate) if rate > 0.01 else tr("HUD_NO_PASSIVE")
	var site := world.current_site()
	_location_label.text = tr(str(world.sites[site]["name"])) if site >= 0 else tr(str(world.location["name"]))
	_update_hint()


func _update_hint() -> void:
	_actions.visible = not driving
	var t := "" if driving else HintLogic.hint_for(world)
	if t != _hint_text:
		_hint_text = t
		_hint.text = tr(t) if t != "" else ""
		_hint.visible = t != ""
		_hint.reset_size()
		_hint.position.x = maxf(20.0, _world_width() / 2.0 - _hint.size.x / 2.0)
		if t != "":
			_hint.modulate.a = 0.0
			create_tween().tween_property(_hint, "modulate:a", 1.0, 0.25)


# --------------------------------------------------------------------------
# Juice: Münzen, Kauf-Feedback, Toasts
# --------------------------------------------------------------------------

func _on_coins(world_pos: Vector2, amount: float) -> void:
	var from: Vector2 = _to_screen.call(world_pos)
	var target := _coin_icon.get_global_rect().get_center()
	var from_worker := amount < 0.0
	var n: int = 1 if from_worker else clampi(2 + int(log(absf(amount) + 1.0) * 1.5), 2, 9)
	for i in n:
		var c := ItemIcon.new("coin", 30 if from_worker else 38)
		c.position = from + Vector2(randf_range(-30, 30), randf_range(-20, 20)) - c.custom_minimum_size / 2.0
		_fx_layer.add_child(c)
		var half := c.custom_minimum_size / 2.0
		var p0 := c.position
		var p2 := target - half
		var p1 := p0.lerp(p2, 0.4) + Vector2(randf_range(-140, 140), randf_range(-180, -60))
		var tw := c.create_tween()
		var dur := 0.55 + i * 0.06
		var curve := func(t: float) -> void:
			var u := 1.0 - t
			c.position = p0 * u * u + p1 * 2.0 * u * t + p2 * t * t
		tw.tween_method(curve, 0.0, 1.0, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tw.tween_callback(func() -> void:
			Audio.play("tick", 0.2, -8.0)
			Juice.pop(_coin_icon, 1.12)
			c.queue_free())


func purchase_feedback(at: Vector2, cost: float) -> void:
	var l := UiTheme.outlined_label("-" + Fmt.money(cost), 30, Color("ff8a8a"), 9)
	l.position = at - Vector2(60, 30)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx_layer.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y - 60.0, 0.8).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.4).set_delay(0.4)
	tw.tween_callback(l.queue_free)
	var p := CPUParticles2D.new()
	p.position = at
	p.amount = 16
	p.one_shot = true
	p.explosiveness = 1.0
	p.lifetime = 0.7
	p.spread = 180.0
	p.initial_velocity_min = 120.0
	p.initial_velocity_max = 260.0
	p.gravity = Vector2(0, 400)
	p.texture = Fx.blob_texture()
	p.scale_amount_min = 0.3
	p.scale_amount_max = 0.6
	p.color = UiTheme.GOLD
	_fx_layer.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)
	Juice.pop(_money_panel, 1.05)


func _on_achievement(id: String) -> void:
	Audio.play("achievement", 0.0)
	show_toast(tr(id) + "\n" + tr(id + "_DESC"), "achievement")


func show_toast(text: String, kind: String = "info") -> void:
	var panel := PanelContainer.new()
	var bg := UiTheme.PANEL if kind == "info" else Color("2b2616")
	panel.add_theme_stylebox_override("panel", UiTheme.box(bg, 18, 4, UiTheme.TEXT, 6, 14))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	panel.add_child(row)
	row.add_child(ItemIcon.new("coin" if kind == "info" else "trophy", 56))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	row.add_child(col)
	if kind == "achievement":
		col.add_child(Juice.label(tr("TOAST_ACHIEVEMENT"), 16, UiTheme.GOLD_TEXT))
	elif kind == "egg":
		col.add_child(Juice.label(tr("TOAST_EGG_HEAD"), 16, UiTheme.GOLD_TEXT))
	var l := Juice.label(text, 22)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(340, 0)
	col.add_child(l)
	_toasts.add_child(panel)
	panel.modulate.a = 0.0
	var tw := panel.create_tween()
	tw.tween_property(panel, "modulate:a", 1.0, 0.25)
	tw.tween_interval(4.0)
	tw.tween_property(panel, "modulate:a", 0.0, 0.4)
	tw.tween_callback(panel.queue_free)
