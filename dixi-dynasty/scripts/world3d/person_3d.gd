class_name Person3D
extends Node3D
## Ein Mensch als echtes Foto, das sich immer zur Kamera dreht (Billboard).
## Fotos schauen nach rechts; läuft die Person aus Sicht der Kamera nach links, wird gespiegelt.

var height_m: float = 1.78
var facing_dir: Vector3 = Vector3.RIGHT
var sprite: Sprite3D
var _id: String = ""
var _alpha: float = 1.0
var _tint: Color = Color.WHITE


func _init() -> void:
	sprite = Sprite3D.new()
	sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	sprite.shaded = false
	sprite.double_sided = true
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(sprite)
	add_child(MeshKit.blob_shadow(0.38, 0.35))


## Erstes vorhandenes Foto aus der Liste zeigen. scale < 1 für gebückte Posen.
func show_photo(ids: Array[String], scale_factor: float = 1.0) -> void:
	var key := ",".join(ids) + str(scale_factor)
	if key == _id:
		return
	_id = key
	var tex := Art.first(ids)
	sprite.visible = tex != null
	if tex == null:
		return
	sprite.texture = tex
	var h := height_m * scale_factor
	sprite.pixel_size = h / float(tex.get_height())
	sprite.position.y = h / 2.0


## Höhe für gebückte Posen (aus data/art.json, z. B. kotzen = 0.68).
static func pose_scale(pose: String) -> float:
	var scales: Variant = Art.cfg().get("pose_scale", {})
	if scales is Dictionary and (scales as Dictionary).has(pose):
		return float((scales as Dictionary)[pose])
	return 1.0


func set_alpha(a: float) -> void:
	_alpha = a
	_apply()


func set_tint(c: Color) -> void:
	_tint = c
	_apply()


func _apply() -> void:
	sprite.modulate = Color(_tint.r, _tint.g, _tint.b, _alpha)
	visible = _alpha > 0.01


## Spiegeln, je nachdem in welche Richtung die Person aus Sicht der Kamera schaut.
func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var right := cam.global_transform.basis.x
	sprite.flip_h = facing_dir.dot(right) < 0.0
