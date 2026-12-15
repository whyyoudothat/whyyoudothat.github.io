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
## Kamera-Vorgabe in der Ich-Perspektive: clean (am Dixi putzen), wide (Überblick), down (auf die Beine schauen)
var _view := "clean"
var _tool := -1
## Dreck aller Dixis erzwingen (0..3), -1 = wie im Spiel
var _dirt := -1.0
## Freie Kamera: --cam=x,y,z,zielx,ziely,zielz (Meter)
var _cam := PackedFloat32Array()
var _free_cam: Camera3D
var _custom_shots: Array = []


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
		elif arg.begins_with("--view="):
			_view = arg.get_slice("=", 1)
		elif arg.begins_with("--tool="):
			_tool = int(arg.get_slice("=", 1))
		elif arg.begins_with("--cam="):
			for v in arg.get_slice("=", 1).split(","):
				_cam.append(float(v))
		elif arg.begins_with("--dirt="):
			_dirt = float(arg.get_slice("=", 1))
		elif arg.begins_with("--popup="):
			_popup = arg.get_slice("=", 1)
		elif arg.begins_with("--shots="):
			for v in arg.get_slice("=", 1).split(","):
				_custom_shots.append(float(v))
	DirAccess.make_dir_recursive_absolute(_out)

	_shots = [1.5, _seconds * 0.5, _seconds]
	if not _custom_shots.is_empty():
		_shots.assign(_custom_shots)
		_seconds = _custom_shots[-1]
	change_scene_to_file.call_deferred("res://scenes/%s.tscn" % ("main_menu" if _scene == "menu" else "game"))


func _process(delta: float) -> bool:
	_t += delta
	_frame += 1
	if _lang != "" and _frame == 2:
		var st: Node = root.get_node("/root/Settings")
		st.set("language", _lang)
		st.call("apply")
	var g: Node = root.get_node_or_null("/root/Game")
	if g != null and _popup != "story" and not g.has_meta("no_story"):
		g.set_meta("no_story", true)
	if _popup != "" and not _popup_done and _t > _seconds * 0.4 and current_scene != null and current_scene.has_method("open_pause"):
		_popup_done = true
		match _popup:
			"pause":
				current_scene.call("open_pause")
			"settings":
				current_scene.call("_open_settings")
			"map":
				current_scene.call("_toggle_map")
			"finale":
				var w: World = g.get("world")
				w.state.upgrades["beer_cannon"] = 1
				var fin: Node = current_scene.get("finale")
				fin.call("_refresh")
				var fp: Node3D = current_scene.get("fps")
				w.player.pos = Vector2(-266.0, -289.0) * 100.0
				fp.set("yaw", 2.6)
				fin.call("start", fp.get("camera"))
			"van":
				var vn: Node = current_scene.get("van")
				var w: World = g.get("world")
				w.player.pos = (vn.get("pos") as Vector2) * 100.0 + Vector2(150, 0)
				vn.call("enter")
				if _view == "hood":
					vn.call("toggle_view")  # Motorhauben-Sicht
				# Gas und leicht links: zeigt Fahrt, Wanken und Kamera
				g.set_meta("test_look", true)
				Input.action_press("move_up")
				Input.action_press("move_left")
			"story":
				var w: World = g.get("world")
				w.story_event.emit("finale" if _view == "finale" else "intro")
			"welcome":
				g.set("pending_offline", {"seconds": 40000.0, "capped": 28800.0, "amount": 1234.0})
				current_scene.call("_show_welcome_back")
	if _scene == "game" and not _fresh and g != null and g.get("world") != null:
		_drive(g.get("world"))
	if _scene == "game" and current_scene != null and current_scene.get("fps") != null:
		_aim(current_scene.get("fps") as Node3D)
	if _cam.size() == 6 and current_scene != null and current_scene.get("fps") != null:
		if _free_cam == null:
			_free_cam = Camera3D.new()
			_free_cam.fov = 60.0
			current_scene.add_child(_free_cam)
			_free_cam.look_at_from_position(Vector3(_cam[0], _cam[1], _cam[2]), Vector3(_cam[3], _cam[4], _cam[5]))
		_free_cam.make_current()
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
	if _view == "clean":
		Input.action_press("clean")


## Ich-Perspektive: Spieler hinstellen und Blick ausrichten.
func _aim(fps: Node3D) -> void:
	var w: World = fps.get("world")
	var p := w.player
	if _dirt >= 0.0:
		for d in w.dixis:
			d.dirt = _dirt
	if _tool >= 0:
		w.state.tool_tier = mini(_tool, w.data.tools.size() - 1)
	if _view == "smoke" and w.can_smoke():
		w.player_smoke()
	if p.state != Actor.State.IDLE and p.state != Actor.State.WALKING and p.state != Actor.State.WORKING:
		return
	match _view:
		"clean":
			# das dreckigste Dixi, an dem gerade kein Mitarbeiter putzt
			var best: Dixi = w.dixis[1]
			var best_score := -1.0
			for d in w.dixis:
				var score := float(d.stage())
				for wk in w.workers:
					if wk.task_dixi == d:
						score -= 10.0
				if score > best_score:
					best_score = score
					best = d
			p.pos = best.door_pos() + Vector2(-30, 190)
			fps.set("yaw", atan2(-0.3, 1.9))
			fps.set("pitch", -0.12)
		"wide", "smoke":
			p.pos = Vector2(1250, 1150)
			fps.set("yaw", deg_to_rad(28.0))
			fps.set("pitch", -0.08)
		"dirty":
			p.pos = w.dixis[0].door_pos() + Vector2(90, 330)
			fps.set("yaw", atan2(0.3, 3.3))
			fps.set("pitch", -0.34)
		"people":
			p.pos = Vector2(300, 700)
			fps.set("yaw", deg_to_rad(150.0))
			fps.set("pitch", -0.05)
		"beer":
			p.pos = Vector2(120, 980)
			fps.set("yaw", deg_to_rad(75.0))
			fps.set("pitch", -0.02)
		"wurst":
			p.pos = Vector2(1480, 1150)
			fps.set("yaw", deg_to_rad(-95.0))
			fps.set("pitch", -0.02)
		"down":
			p.pos = Vector2(760, 760)
			fps.set("yaw", 0.2)
			fps.set("pitch", -1.15)
