extends Node
## Spielt Soundeffekte (Pool von Playern) und die Hintergrundmusik.

const POOL_SIZE := 16
const MIN_REPEAT_MS := 45

var _sfx: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next: int = 0
var _last_played: Dictionary = {}
var _music: AudioStreamPlayer
var _thread: Thread
var _music_stream: AudioStreamWAV


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_sfx = SfxLibrary.build_all()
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
	var stream := MusicSynth.generate()
	call_deferred("_on_music_ready", stream)


func _on_music_ready(stream: AudioStreamWAV) -> void:
	_music_stream = stream
	if _thread != null:
		_thread.wait_to_finish()
		_thread = null
	_music.stream = stream
	_music.play()


func play(id: String, pitch_var: float = 0.06, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	var stream: AudioStreamWAV = _sfx.get(id)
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


func _exit_tree() -> void:
	if _thread != null and _thread.is_started():
		_thread.wait_to_finish()
