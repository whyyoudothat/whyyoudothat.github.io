extends SceneTree
## Macht aus den Rocketbox-Animationen (FBX in res://assets/_rb_anims/) kleine
## Godot-Animationen (res://assets/people/anims/<name>.res).
## Laufen ("walk") wird auf der Stelle abgespielt: die Vorwärtsbewegung wird aus der
## Hüfte (Bip01) herausgerechnet und als Meta "speed" (m/s) gespeichert, damit das
## Spiel die Figur genau so schnell schiebt, wie die Füße laufen (kein Rutschen).
##
## Aufruf: godot --headless --path . --import ; godot --headless --path . -s res://tools/rocketbox_anims.gd

const SRC := "res://assets/_rb_anims/"
const DST := "res://assets/people/anims/"


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(DST)
	var n := 0
	for f in DirAccess.get_files_at(SRC):
		if not f.ends_with(".fbx"):
			continue
		var ps := load(SRC + f) as PackedScene
		if ps == null:
			push_error("kann nicht laden: " + f)
			continue
		var root := ps.instantiate()
		var ap := root.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if ap == null or ap.get_animation_list().is_empty():
			push_error("keine Animation: " + f)
			root.free()
			continue
		var anim := (ap.get_animation(ap.get_animation_list()[0]) as Animation).duplicate(true) as Animation
		var name := f.get_basename()
		anim.resource_name = name
		anim.loop_mode = Animation.LOOP_NONE if name.contains("knock") else Animation.LOOP_LINEAR
		var speed := 0.0
		if name.contains("walk"):
			speed = _strip_root_motion(anim)
		anim.set_meta("speed", speed)
		_drop_unused_tracks(anim)
		var err := ResourceSaver.save(anim, DST + name + ".res", ResourceSaver.FLAG_COMPRESS)
		print("%s  %.2fs  Spuren=%d  Tempo=%.2f m/s  %s" % [name, anim.length, anim.get_track_count(), speed, "ok" if err == OK else str(err)])
		n += 1
		root.free()
	print("fertig: %d Animationen" % n)
	quit()


## Waagerechte Wanderung der Hüfte entfernen (Seitwärts-Wippen bleibt).
## Die Figur läuft im Original nach +Z.
func _strip_root_motion(anim: Animation) -> float:
	var t := _find_track(anim, "Bip01", Animation.TYPE_POSITION_3D)
	if t < 0:
		return 0.0
	var count := anim.track_get_key_count(t)
	if count < 2:
		return 0.0
	var p0: Vector3 = anim.track_get_key_value(t, 0)
	var p1: Vector3 = anim.track_get_key_value(t, count - 1)
	var len0 := anim.track_get_key_time(t, 0)
	var len1 := anim.track_get_key_time(t, count - 1)
	var drift := p1 - p0
	# Godot hat die FBX schon nach Y-oben gedreht: Y (Höhe) bleibt unangetastet
	var flat := drift
	flat.y = 0.0
	for k in count:
		var time := anim.track_get_key_time(t, k)
		var f := (time - len0) / maxf(len1 - len0, 0.0001)
		var v: Vector3 = anim.track_get_key_value(t, k)
		v -= flat * f
		anim.track_set_key_value(t, k, v)
	return flat.length() / maxf(len1 - len0, 0.0001)


## Spuren für Knochen, die es im Spiel nicht gibt (Hilfsknoten), weglassen.
func _drop_unused_tracks(anim: Animation) -> void:
	for i in range(anim.get_track_count() - 1, -1, -1):
		var path := str(anim.track_get_path(i))
		if not path.begins_with("Skeleton3D:") or path.contains("Footsteps"):
			anim.remove_track(i)


func _find_track(anim: Animation, bone: String, type: int) -> int:
	for i in anim.get_track_count():
		if str(anim.track_get_path(i)) == "Skeleton3D:" + bone and anim.track_get_type(i) == type:
			return i
	return -1
