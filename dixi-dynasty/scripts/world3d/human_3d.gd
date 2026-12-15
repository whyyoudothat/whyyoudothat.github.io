class_name Human3D
extends Node3D
## Echter 3D-Mensch (Microsoft Rocketbox, MIT) mit Skelett-Animationen.
## Die Figur schaut im Original nach +Z; `face(dir)` dreht sie in Laufrichtung.
## Animationen: res://assets/people/anims/<m|f>_<name>.res (siehe tools/rocketbox_anims.gd).

const PEOPLE := "res://assets/people/"
const ANIMS := "res://assets/people/anims/"
const BLEND := 0.35
## Teile, die auf einem Dorffest komisch aussehen (z. B. Schleif-Visier am Bauhelm)
const HIDE := {"Construction_Male_01": ["m111_opacity"]}

static var _anim_cache: Dictionary = {}
static var _lib_cache: Dictionary = {}
static var _scene_cache: Dictionary = {}
static var _mat_cache: Dictionary = {}
## Vorladen im Hintergrund (siehe prefetch): noch offene Pfade, fertige Dinge
static var _fetch_todo: Array[String] = []
static var _fetch_now: String = ""
static var _fetched: Array[Resource] = []
static var _all: Array[String] = []  ## gefundene Figuren (einmal gesucht)
static var _all_done: bool = false
static var _people_ok: bool = false

var avatar: String = ""
var female: bool = false
var _model: Node3D
var _player: AnimationPlayer
var _current: String = ""
var _meshes: Array[MeshInstance3D] = []
var _tint: Color = Color.WHITE
var _alpha: float = 1.0


## Alle Figuren, die im Projekt liegen (Ordnername = Figur). Wird nur einmal
## gesucht: das Durchsuchen kostet ~0,8 ms und lief vorher mehrmals pro Frame.
static func available(prefix: String = "") -> Array[String]:
	if not _all_done:
		_all_done = true
		for d in DirAccess.get_directories_at(PEOPLE):
			if d != "anims" and ResourceLoader.exists(PEOPLE + d + "/" + d + ".fbx"):
				_all.append(d)
		_all.sort()
		_people_ok = DirAccess.dir_exists_absolute(ANIMS) and not _all.is_empty()
	var out: Array[String] = []
	for d in _all:
		if d.begins_with(prefix):
			out.append(d)
	return out


## Beim Spielstart aufrufen: Modelle und Texturen aller Figuren werden nach und
## nach im Hintergrund geladen. Sonst stockt das Spiel kurz (~30 ms), wenn zum
## ersten Mal jemand mit einem neuen Aussehen in die Nähe kommt.
static func prefetch() -> void:
	if not _fetch_todo.is_empty() or not _fetched.is_empty() or _fetch_now != "":
		return
	for n in available():
		var dir := PEOPLE + n + "/"
		var seen := {}
		for f in DirAccess.get_files_at(dir):
			var file := f.trim_suffix(".import").trim_suffix(".remap")
			if seen.has(file):
				continue
			seen[file] = true
			if file.ends_with(".jpg") or file.ends_with(".png") or file.ends_with(".fbx"):
				_fetch_todo.append(dir + file)


## Jeden Frame aufrufen. Lädt immer nur eine Datei gleichzeitig: so bleibt fast
## der ganze Thread-Pool frei (Shader-Übersetzung, siehe docs/plan.md, Stabilität).
static func poll_prefetch() -> void:
	if _fetch_now != "":
		var st := ResourceLoader.load_threaded_get_status(_fetch_now)
		if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return
		if st == ResourceLoader.THREAD_LOAD_LOADED:
			var r := ResourceLoader.load_threaded_get(_fetch_now)
			if r is PackedScene:
				_scene_cache[_fetch_now.get_file().get_basename()] = r
			elif r != null:
				_fetched.append(r)
		_fetch_now = ""
	while not _fetch_todo.is_empty():
		var path: String = _fetch_todo.pop_back()
		# schon geladen (z. B. eine Figur, die gerade gebraucht wurde)
		if ResourceLoader.has_cached(path):
			continue
		if ResourceLoader.load_threaded_request(path) == OK:
			_fetch_now = path
			return


static func has_people() -> bool:
	if not _all_done:
		available()
	return _people_ok


func setup(p_avatar: String) -> void:
	avatar = p_avatar
	add_to_group(&"human")
	female = avatar.begins_with("Female") or avatar.contains("_Female")
	var ps: PackedScene = _scene_cache.get(avatar)
	if ps == null:
		ps = load(PEOPLE + avatar + "/" + avatar + ".fbx") as PackedScene
		_scene_cache[avatar] = ps
	_model = ps.instantiate() as Node3D
	add_child(_model)
	# Die mitimportierte Take-001-Leeranimation wegwerfen
	for c in _model.find_children("*", "AnimationPlayer", true, false):
		c.queue_free()
	for mi in _model.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		_meshes.append(m)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		for i in m.mesh.get_surface_count():
			var src := m.mesh.surface_get_material(i)
			var mat_name := src.resource_name if src != null else ""
			m.set_surface_override_material(i, _material(mat_name))
	_player = AnimationPlayer.new()
	_model.add_child(_player)
	_player.root_node = NodePath("..")
	_player.add_animation_library("", _library())
	# Sofort eine Ruhe-Animation, sonst steht die Figur bis zum ersten play() in T-Pose
	play("idle_neutral_01", 1.0, randf() * 10.0)
	_player.advance(0.0)


## Animation abspielen, z. B. "idle_neutral_01" (das m_/f_ davor kommt automatisch).
## Gibt es sie für das Geschlecht nicht, wird die andere genommen.
func play(anim: String, speed: float = 1.0, offset: float = -1.0) -> void:
	var full := ("f_" if female else "m_") + anim
	if not _player.has_animation(full):
		full = ("m_" if female else "f_") + anim
		if not _player.has_animation(full):
			return
	_player.speed_scale = speed
	if full == _current:
		return
	_current = full
	_player.play(full, BLEND)
	if offset >= 0.0:
		_player.seek(fmod(offset, _player.current_animation_length), true)


func current() -> String:
	return _current.substr(2)


## Wie schnell (m/s) die Füße in dieser Laufanimation laufen.
func walk_speed(anim: String) -> float:
	var full := ("f_" if female else "m_") + anim
	var a: Animation = _player.get_animation(full) if _player.has_animation(full) else null
	return float(a.get_meta("speed", 1.0)) if a != null else 1.0


## In Richtung `dir` (Welt, waagerecht) schauen, weich nachdrehen.
func face(dir: Vector3, delta: float = 1.0, rate: float = 8.0) -> void:
	if dir.length_squared() < 0.0001:
		return
	var target := atan2(dir.x, dir.z)
	rotation.y = lerp_angle(rotation.y, target, minf(1.0, delta * rate))


## Ekel/Gestank: Farbe leicht verschieben. Alpha zum Ein-/Ausblenden.
func set_look(tint: Color, alpha: float) -> void:
	if tint == _tint and is_equal_approx(alpha, _alpha):
		return
	_tint = tint
	_alpha = alpha
	for m in _meshes:
		m.transparency = 1.0 - alpha
		m.set_instance_shader_parameter("tint", tint)
	visible = alpha > 0.02


func _library() -> AnimationLibrary:
	var key := "all"
	if _lib_cache.has(key):
		return _lib_cache[key]
	var lib := AnimationLibrary.new()
	for f in DirAccess.get_files_at(ANIMS):
		var file := f.trim_suffix(".remap")
		if not file.ends_with(".res"):
			continue
		var a: Animation = _anim_cache.get(file)
		if a == null:
			a = load(ANIMS + file) as Animation
			_anim_cache[file] = a
		if a != null:
			lib.add_animation(file.get_basename(), a)
	_lib_cache[key] = lib
	return lib


## Material aus den umgewandelten Texturen (<mat>_color/_normal/_rough, Haare: <mat>.png).
func _material(mat_name: String) -> Material:
	var key := avatar + "/" + mat_name
	if _mat_cache.has(key):
		return _mat_cache[key]
	if mat_name in HIDE.get(avatar, []):
		var none := StandardMaterial3D.new()
		none.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		none.albedo_color = Color(0, 0, 0, 0)
		_mat_cache[key] = none
		return none
	var dir := PEOPLE + avatar + "/"
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/human.gdshader")
	var hair := ResourceLoader.exists(dir + mat_name + ".png")
	if hair:
		m.shader = preload("res://shaders/human_hair.gdshader")
		m.set_shader_parameter("albedo_tex", load(dir + mat_name + ".png"))
	else:
		if ResourceLoader.exists(dir + mat_name + "_color.jpg"):
			m.set_shader_parameter("albedo_tex", load(dir + mat_name + "_color.jpg"))
		if ResourceLoader.exists(dir + mat_name + "_normal.jpg"):
			m.set_shader_parameter("normal_tex", load(dir + mat_name + "_normal.jpg"))
		if ResourceLoader.exists(dir + mat_name + "_rough.jpg"):
			m.set_shader_parameter("rough_tex", load(dir + mat_name + "_rough.jpg"))
		m.set_shader_parameter("skin", 1.0 if mat_name.ends_with("head") else 0.35)
	_mat_cache[key] = m
	return m
