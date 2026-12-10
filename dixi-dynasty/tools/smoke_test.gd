extends SceneTree
## Automatische Tests (headless):
##   godot --headless -s res://tools/smoke_test.gd
## Prüft Übersetzungen, Speichern/Laden (auch kaputte Dateien), Offline-Einnahmen,
## Shop und eine längere Simulation. Exit-Code 1 bei Fehlern.

var _fails: int = 0
var _checks: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var data := GameData.load_from("res://data")
	_test_translations(data)
	_test_save_system()
	_test_offline(data)
	_test_shop(data)
	_test_simulation(data)
	_test_audio()
	print("\n%d Prüfungen, %d Fehler" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)


func _check(ok: bool, what: String) -> void:
	_checks += 1
	if not ok:
		_fails += 1
		print("  FEHLER: ", what)


# --------------------------------------------------------------------------

func _test_translations(data: GameData) -> void:
	print("Übersetzungen …")
	var table := {}
	var f := FileAccess.open("res://i18n/texts.csv", FileAccess.READ)
	f.get_csv_line()
	while not f.eof_reached():
		var row := f.get_csv_line()
		if row.size() >= 3 and row[0] != "":
			table[row[0]] = [row[1], row[2]]
	var needed := {}
	for st: Dictionary in data.balance["dirt"]["stages"]:
		needed[st["name"]] = true
	for list: Array in [data.tools, data.masks, data.upgrades]:
		for e: Dictionary in list:
			needed[e["name"]] = true
			needed[e["desc"]] = true
	for loc: Dictionary in data.locations:
		needed[loc["name"]] = true
	for g: Dictionary in data.goals:
		needed[g["text"]] = true
		needed[g["hint"]] = true
	for a: Dictionary in data.achievements:
		needed[a["id"]] = true
		needed[str(a["id"]) + "_DESC"] = true
	var re := RegEx.new()
	re.compile("\"([A-Z][A-Z0-9]*_[A-Z0-9_]+)\"")
	for path in _all_scripts("res://scripts"):
		var src := FileAccess.get_file_as_string(path)
		for m in re.search_all(src):
			needed[m.get_string(1)] = true
	for ignore: String in ["DIXI_DYNASTY"]:
		needed.erase(ignore)
	for key: String in needed:
		if key.begins_with("SHOP_WORKER_") or not key.contains("_"):
			pass
		_check(table.has(key), "Übersetzung fehlt: %s" % key)
	for key: String in ["SHOP_WORKER_TOOL", "SHOP_WORKER_MASK"]:
		_check(table.has(key), "Übersetzung fehlt: %s" % key)
	var ph := RegEx.new()
	ph.compile("%[sd]")
	for key: String in table:
		var en: String = table[key][0]
		var de: String = table[key][1]
		_check(en != "" and de != "", "Leere Übersetzung: %s" % key)
		_check(ph.search_all(en).size() == ph.search_all(de).size(), "Platzhalter EN/DE ungleich: %s" % key)


func _all_scripts(dir: String) -> PackedStringArray:
	var out := PackedStringArray()
	for sub in DirAccess.get_directories_at(dir):
		out.append_array(_all_scripts(dir + "/" + sub))
	for file in DirAccess.get_files_at(dir):
		if file.ends_with(".gd"):
			out.append(dir + "/" + file)
	return out


# --------------------------------------------------------------------------

func _test_save_system() -> void:
	print("Speichern/Laden …")
	_clean_saves()
	var s := GameState.new()
	s.money = 1234.5
	s.upgrades["soap"] = 3
	s.workers.append({"name": "Uwe", "level": 4, "xp": 2.0})
	_check(SaveSystem.save(s.to_dict(), GameState.VERSION), "Speichern fehlgeschlagen")
	var loaded := SaveSystem.load_latest()
	_check(not loaded.is_empty(), "Laden fehlgeschlagen")
	var s2 := GameState.from_dict(loaded["data"])
	_check(is_equal_approx(s2.money, 1234.5), "Geld falsch geladen")
	_check(s2.upgrade_level("soap") == 3, "Upgrade falsch geladen")
	_check(s2.workers.size() == 1 and int(s2.workers[0]["level"]) == 4, "Mitarbeiter falsch geladen")
	# Zweiter Stand -> erster wird Backup
	s.money = 999.0
	SaveSystem.save(s.to_dict(), GameState.VERSION)
	_check(FileAccess.file_exists(SaveSystem.BACKUP_PATH), "Kein Backup angelegt")
	# Hauptdatei zerstören (Absturz mitten im Schreiben) -> Backup wird geladen
	var f := FileAccess.open(SaveSystem.SAVE_PATH, FileAccess.WRITE)
	f.store_string("{\"magic\": \"DIXI_DYNASTY\", \"data\": \"{kaputt")
	f.close()
	loaded = SaveSystem.load_latest()
	_check(not loaded.is_empty(), "Backup wurde nicht geladen")
	_check(not loaded.is_empty() and is_equal_approx(float(loaded["data"]["money"]), 1234.5), "Backup hat falschen Inhalt")
	# Prüfsumme falsch -> verworfen
	f = FileAccess.open(SaveSystem.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify({"magic": "DIXI_DYNASTY", "version": 1, "saved_unix": 1.0, "checksum": "x", "data": "{}"}))
	f.close()
	loaded = SaveSystem.load_latest()
	_check(not loaded.is_empty() and float(loaded["data"]["money"]) > 0.0, "Datei mit falscher Prüfsumme wurde akzeptiert")
	# Alte/fehlende Felder -> Standardwerte
	var old := GameState.from_dict({"money": 5})
	_check(old.workers.is_empty() and old.goal_index == 0, "Alte Spielstände ohne Felder nicht ladbar")
	var weird := GameState.from_dict({"money": -50, "workers": ["quatsch", {"name": "X"}], "upgrades": {"soap": "2"}})
	_check(weird.money == 0.0 and weird.workers.size() == 1 and weird.upgrade_level("soap") == 2, "Robustheit gegen kaputte Felder")
	_clean_saves()


func _clean_saves() -> void:
	for p: String in [SaveSystem.SAVE_PATH, SaveSystem.TMP_PATH, SaveSystem.BACKUP_PATH, SaveSystem.NEW_GAME_BACKUP]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


# --------------------------------------------------------------------------

func _test_offline(data: GameData) -> void:
	print("Offline-Einnahmen …")
	var game: Node = root.get_node_or_null("/root/Game")
	_check(game != null, "Autoload Game fehlt")
	if game == null:
		return
	var s := GameState.new()
	s.passive_rate = 2.0
	s.last_saved_unix = Time.get_unix_time_from_system() - 10.0 * 3600.0
	s.dixi_dirt.assign([0.0, 0.0, 0.0])
	game.set("state", s)
	game.call("_apply_offline")
	var info: Dictionary = game.get("pending_offline")
	var expected: float = data.num("offline", "max_hours", 8.0) * 3600.0 * 2.0
	_check(not info.is_empty(), "Kein Willkommen-zurück-Ergebnis")
	_check(is_equal_approx(s.money, expected), "Offline-Deckel falsch: %s statt %s" % [s.money, expected])
	_check(s.dixi_dirt[0] > 0.0, "Dixis nach Abwesenheit nicht dreckig")
	game.set("state", null)
	game.set("pending_offline", {})


func _test_audio() -> void:
	print("Audio-Synthese …")
	var sfx := SfxLibrary.build_all()
	_check(sfx.size() >= 20, "Zu wenige Soundeffekte")
	for id: String in sfx:
		var st: AudioStreamWAV = sfx[id]
		_check(st.data.size() > 100, "Leerer Sound: %s" % id)
	var music := MusicSynth.generate()
	_check(music != null and music.get_length() > 10.0, "Musik nicht erzeugt")


func _test_shop(data: GameData) -> void:
	print("Shop …")
	var s := GameState.new()
	var w := World.new(data, s, 99)
	s.money = 1e13
	var guard := 0
	while guard < 200:
		guard += 1
		var bought := false
		for it in Shop.items(w):
			if Shop.can_buy(w, it):
				bought = Shop.buy(w, str(it["id"])) or bought
		if not bought:
			break
	_check(w.progression.is_phase_complete(), "Phase 1 nicht komplett kaufbar")
	_check(w.mod("clean_speed") > 1.5, "Werkzeug wirkt nicht")
	_check(w.mod("stench_mult") < 1.0, "Maske wirkt nicht")
	_check(w.workers.size() >= int(w.sites[0]["max_workers"]), "Mitarbeiter nicht eingestellt")
	_check(w.sites.size() > 1 and w.site_unlocked[1], "Gebiet nicht freischaltbar")
	_check(w.dixis.size() > 3, "Dixi-Bestellung wirkt nicht")
	var before := s.money
	_check(not Shop.buy(w, "tool") or s.money < before, "Gesperrtes Werkzeug kaufbar")
	w.dispose()


func _test_simulation(data: GameData) -> void:
	print("Simulation (30 Spielminuten) …")
	var s := GameState.new()
	var w := World.new(data, s, 7)
	var t := 0.0
	while t < 1800.0:
		var p := w.player
		if p.task != Actor.Task.CLEAN or p.task_dixi == null or p.task_dixi.stage() == 0:
			for d in w.dixis:
				if d.stage() > 0:
					w.player_go_clean(d)
					break
		w.input_hold = true
		if p.stench > 60.0:
			w.player_smoke()
		for it in Shop.items(w):
			if Shop.can_buy(w, it):
				Shop.buy(w, str(it["id"]))
		if int(t) % 97 == 0:
			w.player_toilet(Actor.Task.POOP)
		w.tick(0.1)
		t += 0.1
	_check(s.stat("cleans") > 50, "Zu wenige Reinigungen: %d" % s.stat("cleans"))
	_check(s.money >= 0.0, "Negatives Geld")
	_check(s.workers.size() >= 1, "Kein Mitarbeiter nach 30 min (verdient: %d)" % s.stat("earned"))
	_check(s.passive_rate > 0.0, "Kein passives Einkommen gemessen")
	for d in w.dixis:
		_check(d.dirt >= 0.0 and d.dirt <= 3.0, "Dreck außerhalb 0..3")
	w.sync_to_state()
	var copy := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	_check(is_equal_approx(copy.money, s.money), "JSON-Rundreise verändert Geld")
	w.dispose()
