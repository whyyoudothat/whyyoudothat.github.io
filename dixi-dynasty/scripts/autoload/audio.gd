extends Node
## Spielt Soundeffekte (Pool von Playern) und die Hintergrundmusik.

const POOL_SIZE := 24
const MIN_REPEAT_MS := 45
## Fertige Klang-Dateien (Foley aus tools/make_foley.gd oder echte Aufnahmen).
## loop_<id>.wav wird zur Schleife <id>, <id>_0 … <id>_5 sind Varianten von <id>.
const SOUND_DIR := "res://assets/sounds/"

var _sfx: Dictionary = {}
var _loops: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next: int = 0
var _last_played: Dictionary = {}
var _music: AudioStreamPlayer
var _thread: Thread
var _music_stream: AudioStreamWAV
var _variants: Dictionary = {}  ## id -> Anzahl Varianten
var _last_variant: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_sfx = SfxLibrary.build_all()
	_loops = SfxLibrary.build_loops()
	_load_files()
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = &"SFX"
		add_child(p)
		_players.append(p)
	_music = AudioStreamPlayer.new()
	_music.bus = &"Music"
	_music.volume_db = -4.0
	add_child(_music)
	if DisplayServer.get_name() != "headless":
		_thread = Thread.new()
		_thread.start(_generate_music)


func _generate_music() -> void:
	var music := MusicSynth.generate()
	call_deferred("_on_music_ready", music)


func _on_music_ready(music: AudioStreamWAV) -> void:
	_music_stream = music
	if _thread != null:
		_thread.wait_to_finish()
		_thread = null
	_music.stream = music
	_music.play()


func _load_files() -> void:
	if not DirAccess.dir_exists_absolute(SOUND_DIR):
		return
	var seen := {}
	for f in DirAccess.get_files_at(SOUND_DIR):
		var file := f.trim_suffix(".import").trim_suffix(".remap")
		if not (file.ends_with(".wav") or file.ends_with(".ogg")) or seen.has(file):
			continue
		seen[file] = true
		var res := load(SOUND_DIR + file) as AudioStream
		if res == null:
			continue
		var id := file.get_basename()
		if id.begins_with("loop_"):
			id = id.substr(5)
			if res is AudioStreamWAV:
				var w := res as AudioStreamWAV
				w.loop_mode = AudioStreamWAV.LOOP_FORWARD
				w.loop_begin = 0
				w.loop_end = int(w.get_length() * w.mix_rate)
			elif res is AudioStreamOggVorbis:
				(res as AudioStreamOggVorbis).loop = true
			_loops[id] = res
		else:
			_sfx[id] = res
	# Varianten zählen: step_grass_0 … step_grass_5 -> "step_grass": 6
	for id: String in _sfx:
		var cut := id.rfind("_")
		if cut > 0 and id.substr(cut + 1).is_valid_int():
			var base := id.substr(0, cut)
			_variants[base] = maxi(int(_variants.get(base, 0)), int(id.substr(cut + 1)) + 1)


## Name einer Variante: "door_bang" -> "door_bang_2" (nie zweimal hintereinander dieselbe).
func pick(id: String) -> String:
	var n: int = _variants.get(id, 0)
	if n <= 0:
		return id
	var last: int = _last_variant.get(id, -1)
	var k := randi() % n
	if n > 1 and k == last:
		k = (k + 1 + randi() % (n - 1)) % n
	_last_variant[id] = k
	return "%s_%d" % [id, k]


func has_sound(id: String) -> bool:
	return _sfx.has(id) or _variants.has(id)


## Echte Schritt-Aufnahmen (fs_<material>_walk/run/land_N) für diese Böden.
## Alles andere (Kies, Matsch, Sand, Plastik, Gummi, Wasser) bleibt selbst erzeugt.
const REAL_STEP := {
	"grass": "grass", "soil": "dirt", "forest": "dirt", "asphalt": "concrete",
	"stone": "concrete", "wood": "wood", "metal": "metal",
}
## Leiser Zusatz-Klang auf echten Aufnahmen (Laub knistert im Wald, Erde schmatzt).
const STEP_LAYER := {"forest": ["step_forest", -9.0], "soil": ["step_soil", -12.0]}


## Schritt auf einem Boden (siehe Surface). Leise Tonhöhen-Streuung, nie zweimal gleich.
## run: Sprint-Schritte (härter, kürzer), wenn es dafür echte Aufnahmen gibt.
func step(kind: String, volume_db: float = 0.0, delay: float = 0.0, run: bool = false) -> void:
	var ids: Array = [[_step_id(kind, "run" if run else "walk"), volume_db]]
	if REAL_STEP.has(kind) and STEP_LAYER.has(kind):
		var layer: Array = STEP_LAYER[kind]
		ids.append([layer[0], volume_db + float(layer[1])])
	for entry: Array in ids:
		var id: String = entry[0]
		var vol: float = entry[1]
		if delay > 0.0:
			get_tree().create_timer(delay).timeout.connect(func() -> void: play(pick(id), 0.07, vol))
		else:
			play(pick(id), 0.07, vol)


## Landen nach einem Sprung: echte Lande-Aufnahme, sonst zwei schnelle Schritte.
func land(kind: String, volume_db: float = 0.0) -> void:
	var id := _step_id(kind, "land")
	if id.begins_with("fs_"):
		play(pick(id), 0.05, volume_db)
	else:
		step(kind, volume_db)
		step(kind, volume_db - 6.0, 0.06)


func _step_id(kind: String, how: String) -> String:
	if REAL_STEP.has(kind):
		var id := "fs_%s_%s" % [REAL_STEP[kind], how]
		if _variants.has(id):
			return id
	var synth := "step_" + kind
	return synth if _variants.has(synth) else "step_grass"


func play(id: String, pitch_var: float = 0.06, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if not _sfx.has(id) and _variants.has(id):
		id = pick(id)
	var stream: AudioStream = _sfx.get(id)
	if stream == null:
		push_warning("Audio: unknown sfx '%s'" % id)
		return
	var now := Time.get_ticks_msec()
	if now - int(_last_played.get(id, -1000)) < MIN_REPEAT_MS:
		return
	_last_played[id] = now
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = stream
	p.pitch_scale = maxf(0.1, pitch * (1.0 + randf_range(-pitch_var, pitch_var)))
	p.volume_db = volume_db
	p.play()


## Rohes Klang-Objekt (für 3D-Player an Dixis, Transporter …).
func sfx_stream(id: String) -> AudioStream:
	return _sfx.get(id)


func loop_stream(id: String) -> AudioStream:
	return _loops.get(id)


## Einmaliger Klang an einer Stelle in der 3D-Welt.
func play_at(id: String, at: Vector3, parent: Node, volume_db: float = 0.0, pitch_var: float = 0.08, unit_size: float = 4.0, max_dist: float = 60.0) -> void:
	if not _sfx.has(id) and _variants.has(id):
		id = pick(id)
	var s: AudioStream = _sfx.get(id)
	if s == null or parent == null or not parent.is_inside_tree():
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = s
	p.bus = &"SFX"
	p.unit_size = unit_size
	p.max_distance = max_dist
	p.volume_db = volume_db
	p.pitch_scale = 1.0 + randf_range(-pitch_var, pitch_var)
	parent.add_child(p)
	p.global_position = at
	p.finished.connect(p.queue_free)
	p.play()


func _exit_tree() -> void:
	if _thread != null and _thread.is_started():
		_thread.wait_to_finish()
