extends SceneTree
## Ablauf-Test (headless): Menü -> Neues Spiel -> spielen -> Hauptmenü -> Weiterspielen.
##   godot --headless -s res://tools/flow_test.gd

var _step: int = 0
var _wait: float = 0.6
var _money_before: float = 0.0
var _fails: int = 0


func _initialize() -> void:
	for p: String in [SaveSystem.SAVE_PATH, SaveSystem.TMP_PATH, SaveSystem.BACKUP_PATH]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	change_scene_to_file.call_deferred("res://scenes/main_menu.tscn")


func _check(ok: bool, what: String) -> void:
	print(("  ok    " if ok else "  FEHLER ") + what)
	if not ok:
		_fails += 1


func _process(delta: float) -> bool:
	_wait -= delta
	if _wait > 0.0:
		return false
	var game: Node = root.get_node("/root/Game")
	match _step:
		0:
			_check(current_scene != null and current_scene.name == "MainMenu", "Hauptmenü geladen")
			_check(not bool(game.call("has_save")), "Kein Spielstand am Anfang")
			# Zeitungs-Meldungen würden das Spiel anhalten – hier abschalten
			game.set_meta("no_story", true)
			game.call("new_game")
			_wait = 1.0
		1:
			_check(current_scene != null and current_scene.name == "GameScene", "Spielszene geladen")
			_check(FileAccess.file_exists(SaveSystem.SAVE_PATH), "Spielstand sofort angelegt")
			var w: World = game.get("world")
			w.state.money = 777.0
			w.player_go_clean(w.dixis[1])
			Input.action_press("clean")
			_wait = 8.0
		2:
			Input.action_release("clean")
			var w: World = game.get("world")
			_check(w.state.stat("cleans") >= 1, "Spieler hat geputzt")
			_money_before = w.state.money
			_check(w.state.money > 777.0, "Geld verdient")
			current_scene.call("open_pause")
			_wait = 0.3
		3:
			_check(paused, "Pause aktiv")
			game.call("go_to_menu")
			_wait = 1.2
		4:
			_check(current_scene != null and current_scene.name == "MainMenu", "Zurück im Hauptmenü")
			_check(not paused, "Pause wieder aus")
			_check(bool(game.call("has_save")), "Spielstand vorhanden")
			game.call("continue_game")
			_wait = 1.0
		5:
			var w: World = game.get("world")
			_check(current_scene != null and current_scene.name == "GameScene", "Weiterspielen geladen")
			_check(w != null and absf(w.state.money - _money_before) < 5.0, "Geld nach dem Laden gleich")
			print("\nAblauf-Test: %d Fehler" % _fails)
			quit(1 if _fails > 0 else 0)
	_step += 1
	return false
