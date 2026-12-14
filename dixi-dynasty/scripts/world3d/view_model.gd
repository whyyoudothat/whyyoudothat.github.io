class_name ViewModel
extends Control
## Was man aus den eigenen Augen sieht: Hände mit Werkzeug, die eigenen Beine beim
## Runterschauen, Kippe, Maskenrand, Gestank-Schleier und das Fadenkreuz.
## Die Fotos (pov_*) liegen in assets/sprites/; fehlt eins, bleibt die Stelle leer.

var world: World
var _legs: TextureRect
var _tool: TextureRect
var _cig: TextureRect
var _overlay: ColorRect
var _cross: Control
var _info: Label
var _sway: Vector2 = Vector2.ZERO
var _scrub: float = 0.0
var _t: float = 0.0
var _tool_id: String = ""
var _legs_id: String = ""
var _state: Dictionary = {}


func setup(p_world: World) -> void:
	world = p_world
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_legs = _rect()
	_tool = _rect()
	_cig = _rect()
	_overlay = ColorRect.new()
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/view_overlay.gdshader")
	_overlay.material = m
	add_child(_overlay)
	_cross = Control.new()
	_cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cross.draw.connect(_draw_cross)
	add_child(_cross)
	_info = UiTheme.outlined_label("", 24, Color.WHITE, 0)
	_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_info)


func _rect() -> TextureRect:
	var r := TextureRect.new()
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.visible = false
	add_child(r)
	return r


## Mausbewegung lässt die Hände leicht nachschwingen.
func sway(rel: Vector2) -> void:
	_sway = (_sway - rel * 0.35).limit_length(60.0)


func update_view(delta: float, s: Dictionary) -> void:
	_state = s
	_t += delta
	_sway = _sway.lerp(Vector2.ZERO, minf(1.0, delta * 6.0))
	var vp := size
	var pitch: float = s["pitch"]
	var bob: float = s["bob"]
	var inside: bool = s["inside"]
	var fallen: float = s["fallen"]
	# Ansicht von hinten: keine Hände/Beine im Bild, nur Fadenkreuz und Info
	var third: bool = s.get("third", false)
	var dip: float = s.get("dip", 0.0)
	# Beine: erscheinen, wenn man nach unten schaut
	var legs_id := "pov_legs_boots" if bool(s["boots"]) and Art.has("pov_legs_boots") else "pov_legs"
	if legs_id != _legs_id:
		_legs_id = legs_id
		_legs.texture = Art.tex(legs_id)
	var k := clampf(inverse_lerp(-0.45, -1.3, pitch), 0.0, 1.0) * (1.0 - fallen)
	_legs.visible = _legs.texture != null and k > 0.01 and not inside and not third
	if _legs.visible:
		var lw := minf(vp.x * 0.5, vp.y * 0.95)
		var lh := lw * float(_legs.texture.get_height()) / float(_legs.texture.get_width())
		_legs.size = Vector2(lw, lh)
		_legs.position = Vector2((vp.x - lw) / 2.0 + _sway.x * 0.2, vp.y - lh * ease(k, 0.6))
		_legs.modulate.a = clampf(k * 2.5, 0.0, 1.0)
	# Werkzeug in der Hand
	var tool_id := "pov_" + str(s["tool"])
	if tool_id != _tool_id:
		_tool_id = tool_id
		_tool.texture = Art.tex(tool_id)
		if _tool.texture == null:
			# kein eigenes Bild (z. B. Saugwagen): das nächstbeste Werkzeug zeigen
			var fallback: Array[String] = ["pov_pressure_washer", "pov_scrubber", "pov_brush"]
			_tool.texture = Art.first(fallback)
	var cleaning: bool = s["cleaning"]
	_scrub = move_toward(_scrub, 1.0 if cleaning else 0.0, delta * 5.0)
	_tool.visible = _tool.texture != null and not inside and fallen < 0.5 and not third
	if _tool.visible:
		var aspect := float(_tool.texture.get_width()) / float(_tool.texture.get_height())
		var th := minf(vp.y * 0.62, vp.x * 0.42 / aspect)
		var tw := th * aspect
		_tool.size = Vector2(tw, th)
		var off := _sway + Vector2(cos(bob) * 10.0, absf(sin(bob)) * 12.0)
		off += Vector2(cos(_t * 14.0), sin(_t * 28.0) * 0.6) * 22.0 * _scrub + Vector2(-30, -40) * _scrub
		off.y += clampf(-pitch, -0.5, 1.0) * 40.0
		# Landung: Hände federn mit nach unten
		off.y -= dip * 260.0
		# breite Bilder (Arm kommt von rechts) ragen rechts raus, schmale stehen unten
		var out_x := tw * 0.08 if tw > th else -vp.x * 0.03
		_tool.position = Vector2(vp.x - tw + out_x, vp.y - th * 0.86) + off
	# Kippe in der linken Hand
	if _cig.texture == null:
		_cig.texture = Art.tex("pov_cig")
	_cig.visible = _cig.texture != null and bool(s["smoking"]) and not inside and not third
	if _cig.visible:
		# Arm kommt im Foto von links unten
		var ch := vp.y * 0.36
		var cw := ch * float(_cig.texture.get_width()) / float(_cig.texture.get_height())
		_cig.size = Vector2(cw, ch)
		_cig.position = Vector2(-cw * 0.1, vp.y - ch * 0.92) + _sway * 0.8 + Vector2(0, absf(sin(bob)) * 10.0)
	# Maske, Gestank, Übelkeit, Dunkelheit im Dixi
	var m := _overlay.material as ShaderMaterial
	m.set_shader_parameter("mask_tier", int(s["mask"]))
	m.set_shader_parameter("stench", float(s["stench"]) * 0.85)
	m.set_shader_parameter("sick", float(s["sick"]))
	m.set_shader_parameter("dark", 1.0 if inside else 0.0)
	m.set_shader_parameter("aspect", vp.x / maxf(vp.y, 1.0))
	m.set_shader_parameter("time", _t)
	# Fadenkreuz und Info zum anvisierten Dixi
	_cross.position = vp / 2.0
	_cross.queue_redraw()
	var text: String = s.get("target_text", "")
	_info.visible = text != "" and not inside
	if _info.visible:
		_info.text = text
		_info.reset_size()
		_info.position = Vector2(vp.x / 2.0 - _info.size.x / 2.0, vp.y / 2.0 + 34.0)


func _draw_cross() -> void:
	if _state.is_empty() or bool(_state.get("inside", false)):
		return
	var has_target: bool = _state.get("target_text", "") != ""
	var frac: float = _state.get("target_progress", 0.0)
	if has_target:
		_cross.draw_arc(Vector2.ZERO, 16.0, 0, TAU, 40, Color(1, 1, 1, 0.35), 3.0, true)
		if frac > 0.0:
			_cross.draw_arc(Vector2.ZERO, 16.0, -PI / 2.0, -PI / 2.0 + TAU * frac, 40, UiTheme.GOLD, 4.0, true)
	_cross.draw_circle(Vector2.ZERO, 3.0, Color(0, 0, 0, 0.5))
	_cross.draw_circle(Vector2.ZERO, 2.0, Color(1, 1, 1, 0.9))
