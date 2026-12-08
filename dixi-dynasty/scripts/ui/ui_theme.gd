class_name UiTheme
extends RefCounted
## Baut das komplette UI-Theme im Code: runde, kräftige Cartoon-Optik.

const INK := Color("2b2233")
const CREAM := Color("fff4e0")
const CREAM_DARK := Color("f3e2c3")
const GREEN := Color("5ccf6b")
const GREEN_HOVER := Color("74e083")
const GREEN_PRESSED := Color("43b153")
const GOLD := Color("ffc93c")
const RED := Color("ff6b6b")
const BLUE := Color("4aa8ff")
const GREY := Color("b9b2a6")
const STINK := Color("9ccc3c")
const PURPLE := Color("8e6bd6")


static var _main_font: Font


## Gemeinsame Schrift (einmal erzeugt). Für Node2D-Zeichnungen ohne Theme.
static func main_font() -> Font:
	if _main_font == null:
		_main_font = font(700)
	return _main_font


static func font(weight: int = 700) -> Font:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Fredoka", "Nunito", "Baloo 2", "Varela Round", "Arial Rounded MT Bold",
		"Segoe UI", "Helvetica Neue", "Noto Sans", "DejaVu Sans", "Arial", "sans-serif"])
	f.font_weight = weight
	f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	return f


static func box(bg: Color, radius: int = 16, border: int = 4, border_color: Color = INK,
		shadow: int = 6, pad: int = 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.set_border_width_all(border)
	s.border_color = border_color
	s.shadow_color = Color(0, 0, 0, 0.25)
	s.shadow_size = 0
	s.shadow_offset = Vector2(0, shadow)
	if shadow > 0:
		s.shadow_size = 1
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
	t.set_color("font_color", "Label", INK)
	t.set_color("font_outline_color", "Label", Color(1, 1, 1, 0))
	# Buttons
	t.set_stylebox("normal", "Button", box(GREEN))
	t.set_stylebox("hover", "Button", box(GREEN_HOVER))
	t.set_stylebox("pressed", "Button", box(GREEN_PRESSED, 16, 4, INK, 2))
	t.set_stylebox("disabled", "Button", box(GREY, 16, 4, Color(INK, 0.5), 3))
	t.set_stylebox("focus", "Button", box(Color(0, 0, 0, 0), 16, 4, GOLD, 0))
	for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(c, "Button", INK)
	t.set_color("font_disabled_color", "Button", Color(INK, 0.55))
	t.set_font_size("font_size", "Button", 28)
	# Panels
	t.set_stylebox("panel", "Panel", box(CREAM, 22, 5, INK, 8, 18))
	t.set_stylebox("panel", "PanelContainer", box(CREAM, 22, 5, INK, 8, 18))
	# Fortschrittsbalken
	var bg := box(Color("3d3346"), 10, 3, INK, 0, 0)
	var fill := box(GOLD, 10, 3, INK, 0, 0)
	t.set_stylebox("background", "ProgressBar", bg)
	t.set_stylebox("fill", "ProgressBar", fill)
	t.set_color("font_color", "ProgressBar", Color.WHITE)
	t.set_font_size("font_size", "ProgressBar", 18)
	# Tooltips
	t.set_stylebox("panel", "TooltipPanel", box(Color("2b2233"), 12, 3, GOLD, 4, 14))
	t.set_color("font_color", "TooltipLabel", CREAM)
	t.set_font_size("font_size", "TooltipLabel", 22)
	# Slider
	var track := box(Color("d8c7a8"), 8, 3, INK, 0, 0)
	track.content_margin_top = 6
	track.content_margin_bottom = 6
	t.set_stylebox("slider", "HSlider", track)
	var area := box(GOLD, 8, 3, INK, 0, 0)
	area.content_margin_top = 6
	area.content_margin_bottom = 6
	t.set_stylebox("grabber_area", "HSlider", area)
	t.set_stylebox("grabber_area_highlight", "HSlider", area)
	t.set_icon("grabber", "HSlider", _circle_icon(18, CREAM))
	t.set_icon("grabber_highlight", "HSlider", _circle_icon(20, Color.WHITE))
	# CheckButton / OptionButton
	t.set_color("font_color", "CheckButton", INK)
	t.set_color("font_hover_color", "CheckButton", INK)
	t.set_color("font_pressed_color", "CheckButton", INK)
	t.set_color("font_hover_pressed_color", "CheckButton", INK)
	t.set_color("font_focus_color", "CheckButton", INK)
	var flat := StyleBoxEmpty.new()
	for st: String in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		t.set_stylebox(st, "CheckButton", flat)
	t.set_stylebox("normal", "OptionButton", box(CREAM_DARK))
	t.set_stylebox("hover", "OptionButton", box(Color.WHITE))
	t.set_stylebox("pressed", "OptionButton", box(CREAM_DARK))
	t.set_stylebox("focus", "OptionButton", box(Color(0, 0, 0, 0), 16, 4, GOLD, 0))
	for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(c, "OptionButton", INK)
	t.set_stylebox("panel", "PopupMenu", box(CREAM, 12, 4, INK, 4, 10))
	t.set_color("font_color", "PopupMenu", INK)
	t.set_color("font_hover_color", "PopupMenu", INK)
	t.set_stylebox("hover", "PopupMenu", box(GOLD, 8, 0, INK, 0, 6))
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
				img.set_pixel(x, y, INK)
	return ImageTexture.create_from_image(img)


## Label mit dicker Kontur (für Texte über der Spielwelt).
static func outlined_label(text: String, size: int, color: Color = Color.WHITE, outline: int = 10) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", INK)
	l.add_theme_constant_override("outline_size", outline)
	return l
