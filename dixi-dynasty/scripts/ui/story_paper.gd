class_name StoryPaper
extends PanelContainer
## Die Story als Titelseite der Dorfzeitung „Unterpinkelbacher Anzeiger".

signal closed

var story_id: String = ""
var issue: int = 1

const PAPER := Color(0.93, 0.91, 0.85)
const INK := Color(0.1, 0.09, 0.08)


func _ready() -> void:
	custom_minimum_size = Vector2(760, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = PAPER
	sb.set_corner_radius_all(2)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 18
	sb.shadow_offset = Vector2(4, 8)
	sb.content_margin_left = 44
	sb.content_margin_right = 44
	sb.content_margin_top = 30
	sb.content_margin_bottom = 30
	add_theme_stylebox_override("panel", sb)
	rotation = deg_to_rad(-1.2)
	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Georgia", "Times New Roman", "Liberation Serif", "DejaVu Serif", "serif"])
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	add_child(v)
	var head := _label(tr("STORY_HEADER"), 46, serif)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(head)
	v.add_child(_rule(3))
	var meta := _label(tr("STORY_ISSUE") % issue, 16, serif)
	meta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	meta.modulate = Color(1, 1, 1, 0.75)
	v.add_child(meta)
	v.add_child(_rule(1))
	var key := "STORY_%s" % story_id.to_upper()
	var title := _label(tr(key + "_TITLE"), 40, serif)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(title)
	var body := _label(tr(key + "_TEXT"), 23, serif)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(660, 0)
	v.add_child(body)
	v.add_child(_rule(1))
	var b := Button.new()
	b.text = tr("STORY_OK")
	b.custom_minimum_size = Vector2(0, 64)
	b.add_theme_font_size_override("font_size", 28)
	Juice.button(b)
	b.pressed.connect(func() -> void:
		Audio.play("paper")
		closed.emit())
	v.add_child(b)
	Audio.play("paper")


func _label(text: String, font_size: int, font: Font) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", INK)
	l.add_theme_constant_override("outline_size", 0)
	l.add_theme_constant_override("shadow_offset_y", 0)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	return l


func _rule(px: int) -> ColorRect:
	var r := ColorRect.new()
	r.color = INK
	r.custom_minimum_size = Vector2(0, px)
	return r
