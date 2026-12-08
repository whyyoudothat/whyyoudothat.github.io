extends SceneTree
## Entwickler-Werkzeug: startet eine Szene, simuliert etwas Spielzeit und speichert Screenshots.
##   godot -s res://tools/capture.gd -- --scene=game --out=/pfad --seconds=20

var _out := "user://shots"
var _scene := "game"
var _seconds := 12.0
var _frame := 0
var _shots: Array[float] = []
var _t := 0.0
var _lang := ""
var _popup := ""
var _popup_done := false
var _fresh := false


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.get_slice("=", 1)
		elif arg.begins_with("--scene="):
			_scene = arg.get_slice("=", 1)
		elif arg.begins_with("--seconds="):
			_seconds = float(arg.get_slice("=", 1))
		elif arg.begins_with("--lang="):
			_lang = arg.get_slice("=", 1)
		elif arg == "--fresh":
			_fresh = true
		elif arg.begins_with("--popup="):
			_popup = arg.get_slice("=", 1)
	DirAccess.make_dir_recursive_absolute(_out)
	_shots = [1.5, _seconds * 0.5, _seconds]
	change_scene_to_file.call_deferred("res://scenes/%s.tscn" % ("main_menu" if _scene == "menu" else "game"))


func _process(delta: float) -> bool:
	_t += delta
	_frame += 1
	if _lang != "" and _frame == 2:
		var st: Node = root.get_node("/root/Settings")
		st.set("language", _lang)
		st.call("apply")
	var g: Node = root.get_node_or_null("/root/Game")
	if _popup != "" and not _popup_done and _t > _seconds * 0.4 and current_scene != null and current_scene.has_method("open_pause"):
		_popup_done = true
		match _popup:
			"pause":
				current_scene.call("open_pause")
			"settings":
				current_scene.call("_open_settings")
			"welcome":
				g.set("pending_offline", {"seconds": 40000.0, "capped": 28800.0, "amount": 1234.0})
				current_scene.call("_show_welcome_back")
	if _scene == "game" and not _fresh and g != null and g.get("world") != null:
		_drive(g.get("world"))
	if not _shots.is_empty() and _t >= _shots[0]:
		_shots.pop_front()
		var img := root.get_texture().get_image()
		var path := "%s/%s_%02d.png" % [_out, _scene, int(_t)]
		img.save_png(path)
		print("saved ", path)
	return _shots.is_empty()


## Einfacher Autopilot, damit es im Screenshot etwas zu sehen gibt.
func _drive(w: World) -> void:
	if w.state.money < 5000.0 and _t < 1.0:
		w.state.money = 5000.0
		Shop.buy(w, "worker_hire")
		Shop.buy(w, "mask")
	var p := w.player
	if p.task != Actor.Task.CLEAN or p.task_dixi == null or p.task_dixi.stage() == 0:
		for d in w.dixis:
			if d.stage() > 0:
				w.player_go_clean(d)
				break
	Input.action_press("clean")
