class_name ActionBar
extends PanelContainer
## Unten links: Gestank-Leiste und die Aktionen Kippe, Pissen, Kacken.

var world: World
var _stench: StenchMeter
var _smoke: ActionButton
var _pee: ActionButton
var _poop: ActionButton
var _gag_cooldown: float = 0.0


func setup(p_world: World) -> void:
	world = p_world
	add_theme_stylebox_override("panel", UiTheme.box(UiTheme.PANEL, 22, 5, UiTheme.TEXT, 7, 14))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	add_child(row)
	_stench = StenchMeter.new()
	_stench.world = world
	row.add_child(_stench)
	_smoke = _make("cig", "Q", func() -> void: _try_smoke())
	row.add_child(_smoke)
	_pee = _make("pee", "2", func() -> void: _try_toilet(Actor.Task.PEE))
	row.add_child(_pee)
	_poop = _make("poop", "3", func() -> void: _try_toilet(Actor.Task.POOP))
	row.add_child(_poop)


func _make(icon: String, key: String, cb: Callable) -> ActionButton:
	var b := ActionButton.new()
	b.setup(icon, key)
	b.pressed.connect(cb)
	return b


func _try_smoke() -> void:
	if world.player_smoke():
		Juice.pop(_smoke)
	else:
		Audio.play("deny")
		_smoke.deny()


func _try_toilet(kind: int) -> void:
	if world.player_toilet(kind):
		Audio.play("pop", 0.1)
		Juice.pop(_pee if kind == Actor.Task.PEE else _poop)
	else:
		Audio.play("deny")
		(_pee if kind == Actor.Task.PEE else _poop).deny()


func _process(delta: float) -> void:
	var p := world.player
	var price := world.data.num("cigarette", "price", 2.0)
	_smoke.label_text = Fmt.money(price) if p.cig_cooldown <= 0.0 else "%ds" % ceili(p.cig_cooldown)
	_smoke.cooldown = p.cig_cooldown / maxf(1.0, world.mod("cig_cooldown"))
	_smoke.active = p.cig_active / maxf(1.0, world.mod("cig_duration"))
	_smoke.available = world.can_smoke()
	_smoke.tooltip_text = tr("ACT_SMOKE_TIP") % [Fmt.money(price), int(world.mod("cig_duration"))]
	_smoke.highlight = p.stench > 60.0 and world.can_smoke()
	_pee.cooldown = world.pee_cooldown / maxf(1.0, world.data.num("pee", "cooldown", 20.0))
	_pee.label_text = tr("ACT_PEE") if world.pee_cooldown <= 0.0 else "%ds" % ceili(world.pee_cooldown)
	_pee.available = world.pee_cooldown <= 0.0
	_pee.tooltip_text = tr("ACT_PEE_TIP")
	_poop.cooldown = world.poop_cooldown / maxf(1.0, world.data.num("poop", "cooldown", 90.0))
	_poop.label_text = tr("ACT_POOP") if world.poop_cooldown <= 0.0 else "%ds" % ceili(world.poop_cooldown)
	_poop.available = world.poop_cooldown <= 0.0
	_poop.tooltip_text = tr("ACT_POOP_TIP")
	_gag_cooldown -= delta
	if p.stench > 85.0 and _gag_cooldown <= 0.0 and p.state == Actor.State.WORKING:
		_gag_cooldown = 2.5
		Audio.play("gag", 0.1, -6.0)
		Juice.shake(_stench)


class StenchMeter extends Control:
	## Große Gestank-Leiste mit Gesicht, das immer grüner wird.
	var world: World
	var _t: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(380, 104)
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _process(delta: float) -> void:
		_t += delta
		tooltip_text = tr("HUD_STENCH_TIP")
		queue_redraw()

	func _draw() -> void:
		var p: Actor = world.player
		var max_s: float = world.data.num("stench", "max", 100.0)
		var ratio := clampf(p.stench / max_s, 0.0, 1.0)
		var font := get_theme_default_font()
		draw_string(font, Vector2(84, 30), tr("HUD_STENCH"), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, UiTheme.TEXT)
		var bar := Rect2(84, 44, size.x - 92, 38)
		var wobble := Vector2(sin(_t * 40.0) * 2.0, 0) if ratio > 0.85 else Vector2.ZERO
		bar.position += wobble
		var col := UiTheme.STINK.lerp(UiTheme.RED, clampf((ratio - 0.6) / 0.4, 0.0, 1.0))
		Paint.bar(self, bar.get_center(), bar.size.x, bar.size.y, ratio, col)
		if p.cig_active > 0.0:
			var txt := tr("HUD_CIG_ACTIVE") % ceili(p.cig_active)
			draw_string_outline(font, bar.position + Vector2(14, 27), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 4, Color(0, 0, 0, 0.8))
			draw_string(font, bar.position + Vector2(14, 27), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("dff6ff"))
		# Prozentanzeige (bzw. echtes Icon, falls vorhanden)
		var c := Vector2(38, 56) + wobble
		var icon_tex := Art.tex("icon_stench", 128.0)
		if icon_tex != null:
			draw_texture_rect(icon_tex, Rect2(c - Vector2(30, 30), Vector2(60, 60)), false, Color.WHITE.lerp(Color(0.8, 1.0, 0.6), ratio))
		else:
			var pct := "%d%%" % roundi(ratio * 100.0)
			var pw := font.get_string_size(pct, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x
			draw_string(font, c + Vector2(-pw / 2.0, 10), pct, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, col)
		if p.state == Actor.State.PUKING:
			draw_string(font, Vector2(84, 100), tr("HUD_PUKING"), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, UiTheme.RED)


class ActionButton extends Button:
	## Runder Aktionsknopf mit Icon, Tastenkürzel und Cooldown-Anzeige.
	var cooldown: float = 0.0
	var active: float = 0.0
	var available: bool = true
	var highlight: bool = false
	var label_text: String = ""
	var _icon: ItemIcon
	var _key: String = ""
	var _t: float = 0.0

	func setup(icon_id: String, key: String) -> void:
		_key = key
		custom_minimum_size = Vector2(108, 104)
		focus_mode = Control.FOCUS_NONE
		add_theme_stylebox_override("normal", UiTheme.box(UiTheme.PANEL_2, 20, 4, UiTheme.TEXT, 5, 4))
		add_theme_stylebox_override("hover", UiTheme.box(UiTheme.PANEL_HOVER, 20, 4, UiTheme.TEXT, 5, 4))
		add_theme_stylebox_override("pressed", UiTheme.box(UiTheme.PANEL, 20, 4, UiTheme.TEXT, 2, 4))
		_icon = ItemIcon.new(icon_id, 60)
		_icon.position = Vector2(24, 8)
		add_child(_icon)
		Juice.button(self, 1.06)

	func deny() -> void:
		Juice.shake(self)

	func _process(delta: float) -> void:
		_t += delta
		_icon.modulate = Color.WHITE if available else Color(1, 1, 1, 0.5)
		if cooldown > 0.0:
			_icon.pie = cooldown
			_icon.pie_color = Color(0, 0, 0, 0.55)
		elif active > 0.0:
			_icon.pie = active
			_icon.pie_color = Color(0.4, 0.8, 1.0, 0.45)
		else:
			_icon.pie = 0.0
		_icon.queue_redraw()
		queue_redraw()

	func _draw() -> void:
		var font := get_theme_default_font()
		if highlight:
			var a := 0.4 + 0.4 * sin(_t * 8.0)
			Paint.rrect(self, Rect2(Vector2(-4, -4), size + Vector2(8, 8)), 8, Color(0.95, 0.72, 0.02, a * 0.6), 0.0)
		# Tastenkürzel
		Paint.rrect(self, Rect2(6, 6, 26, 26), 4, Color(0, 0, 0, 0.45), 1.0, UiTheme.LINE)
		draw_string(font, Vector2(12, 27), _key, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, UiTheme.TEXT_MUTED)
		var w := font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
		var col := UiTheme.TEXT if available else Color("ff8a80")
		draw_string(font, Vector2((size.x - w) / 2.0, size.y - 10), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, col)
