extends SceneTree
## Erzeugt die Physik- und Umgebungsgeräusche (scripts/audio/foley.gd) als WAV-Dateien
## in assets/sounds/. Schleifen heißen loop_<id>.wav.
##   godot --headless -s res://tools/make_foley.gd


func _init() -> void:
	DirAccess.make_dir_recursive_absolute("res://assets/sounds")
	var t0 := Time.get_ticks_msec()
	var one := Foley.build_oneshots()
	for id: String in one:
		_save(one[id], "res://assets/sounds/%s.wav" % id)
	var loops := Foley.build_loops()
	for id: String in loops:
		_save(loops[id], "res://assets/sounds/loop_%s.wav" % id)
	print("Foley: %d Klänge, %d Schleifen in %d ms" % [one.size(), loops.size(), Time.get_ticks_msec() - t0])
	quit()


func _save(buf: PackedFloat32Array, path: String) -> void:
	var s := Synth.to_stream(buf)
	var err := s.save_to_wav(path)
	if err != OK:
		push_error("Konnte %s nicht speichern (%d)" % [path, err])
