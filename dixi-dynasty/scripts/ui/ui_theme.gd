class_name UiTheme
extends RefCounted
## Baut das komplette UI-Theme im Code: ernste, realistische Optik
## (dunkle, leicht durchsichtige Panels, dünne Linien, Warnwesten-Gelb als Akzent).

const TEXT := Color("eceff1")
const TEXT_MUTED := Color("a3adb5")
const PANEL := Color(0.085, 0.095, 0.105, 0.9)
const PANEL_2 := Color("262c31")
const PANEL_HOVER := Color("343c43")
const LINE := Color(1, 1, 1, 0.12)
const GREEN := Color("2e7d46")
const GREEN_HOVER := Color("379455")
const GREEN_PRESSED := Color("256638")
const GOLD := Color("f2b705")
const GOLD_TEXT := Color("ffcf3f")
const RED := Color("c0392b")
const BLUE := Color("1f5f99")
const GREY := Color("394046")
const STINK := Color("8fae2e")
const PURPLE := Color("6a4fa3")


static var _main_font: Font


## Gemeinsame Schrift (einmal erzeugt). Basis ist die in Godot eingebaute Schrift,
## leicht fett gemacht – sieht auf allen Systemen (auch Steam Deck) gleich aus.
## Eine eigene Schrift kann später hier eingesetzt werden (siehe docs/fehlende_assets.md).
static func main_font() -> Font:
	if _main_font == null:
		var v := FontVariation.new()
		v.base_font = ThemeDB.fallback_font
		v.variation_embolden = 0.25
		_main_font = v
	return _main_font


## Schlichte Box. Die alten "dicken" Parameter werden abgeschwächt:
## Ecken max. 6 px, Rand max. 1 px (Standardrand = feine helle Linie), weicher Schatten.
static func box(bg: Color, radius: int = 6, border: int = 1, border_color: Color = TEXT,
		shadow: int = 0, pad: int = 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(mini(radius, 6))
	var accent := border_color != TEXT
	s.set_border_width_all(0 if border <= 0 else (2 if accent and border >= 3 else 1))
	s.border_color = border_color if accent else LINE
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 10 if shadow > 0 else 0
	s.shadow_offset = Vector2(0, 3)
	s.content_margin_left = pad
	s.content_margin_right = pad
	s.content_margin_top = pad * 0.6
	s.content_margin_bottom = pad * 0.6
	s.anti_aliasing = true
	return s


static func build() -> Theme:
	var t := Theme.new()
	t.default_font = main_font()
	t.default_font_size = 26
	# Labels
	t.set_color("font_color", "Label", TEXT)
	t.set_color("font_outline_color", "Label", Color(1, 1, 1, 0))
	# Buttons
	t.set_stylebox("normal", "Button", box(GREEN))
	t.set_stylebox("hover", "Button", box(GREEN_HOVER))
	t.set_stylebox("pressed", "Button", box(GREEN_PRESSED))
	t.set_stylebox("disabled", "Button", box(GREY))
	t.set_stylebox("focus", "Button", box(Color(0, 0, 0, 0), 6, 3, GOLD, 0))
	for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(c, "Button", TEXT)
	t.set_color("font_disabled_color", "Button", Color(TEXT, 0.45))
	t.set_font_size("font_size", "Button", 28)
	# Panels
	t.set_stylebox("panel", "Panel", box(PANEL, 6, 1, TEXT, 8, 18))
	t.set_stylebox("panel", "PanelContainer", box(PANEL, 6, 1, TEXT, 8, 18))
	# Fortschrittsbalken
	var bg := box(Color(0, 0, 0, 0.5), 3, 0, TEXT, 0, 0)
	var fill := box(GOLD, 3, 0, TEXT, 0, 0)
	t.set_stylebox("background", "ProgressBar", bg)
	t.set_stylebox("fill", "ProgressBar", fill)
	t.set_color("font_color", "ProgressBar", Color.WHITE)
	t.set_font_size("font_size", "ProgressBar", 18)
	# Tooltips
	t.set_stylebox("panel", "TooltipPanel", box(Color("15191c"), 4, 1, TEXT, 4, 14))
	t.set_color("font_color", "TooltipLabel", TEXT)
	t.set_font_size("font_size", "TooltipLabel", 22)
	# Slider
	var track := box(PANEL_2, 3, 0, TEXT, 0, 0)
	track.content_margin_top = 6
	track.content_margin_bottom = 6
	t.set_stylebox("slider", "HSlider", track)
	var area := box(GOLD, 3, 0, TEXT, 0, 0)
	area.content_margin_top = 6
	area.content_margin_bottom = 6
	t.set_stylebox("grabber_area", "HSlider", area)
	t.set_stylebox("grabber_area_highlight", "HSlider", area)
	t.set_icon("grabber", "HSlider", _circle_icon(18, TEXT))
	t.set_icon("grabber_highlight", "HSlider", _circle_icon(20, Color.WHITE))
	# CheckButton / OptionButton
	for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		t.set_color(c, "CheckButton", TEXT)
	var flat := StyleBoxEmpty.new()
	for st: String in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		t.set_stylebox(st, "CheckButton", flat)
	t.set_stylebox("normal", "OptionButton", box(PANEL_2))
	t.set_stylebox("hover", "OptionButton", box(PANEL_HOVER))
	t.set_stylebox("pressed", "OptionButton", box(PANEL_2))
	t.set_stylebox("focus", "OptionButton", box(Color(0, 0, 0, 0), 6, 3, GOLD, 0))
	for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(c, "OptionButton", TEXT)
	t.set_stylebox("panel", "PopupMenu", box(Color("15191c"), 4, 1, TEXT, 4, 10))
	t.set_color("font_color", "PopupMenu", TEXT)
	t.set_color("font_hover_color", "PopupMenu", Color("15191c"))
	t.set_stylebox("hover", "PopupMenu", box(GOLD, 3, 0, TEXT, 0, 6))
	t.set_font_size("font_size", "PopupMenu", 26)
	return t


static func _circle_icon(radius: int, color: Color) -> ImageTexture:
	var size := radius * 2 + 4
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var c := Vector2(size, size) / 2.0
	for y in size:
		for x in size:
			var d := Vector2(x + 0.5, y + 0.5).distance_to(c)
			if d <= radius - 2.5:
				img.set_pixel(x, y, color)
			elif d <= radius:
				img.set_pixel(x, y, Color(0, 0, 0, 0.6))
	return ImageTexture.create_from_image(img)


## Label über der Spielwelt: feine dunkle Kontur und Schatten, damit es auf Fotos lesbar bleibt.
static func outlined_label(text: String, size: int, color: Color = Color.WHITE, outline: int = 10) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	l.add_theme_constant_override("outline_size", mini(outline, 4))
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l
