class_name SaveSystem
extends RefCounted
## Sicheres Speichern:
##  1. in savegame.tmp schreiben und zurücklesen/prüfen (Prüfsumme)
##  2. alte savegame.json -> savegame.bak
##  3. savegame.tmp -> savegame.json
## Beim Laden wird der neueste gültige Stand genommen (json/tmp), sonst das Backup.
## Ein Absturz in jedem Schritt lässt immer mindestens eine gültige Datei übrig.

const SAVE_PATH := "user://savegame.json"
const TMP_PATH := "user://savegame.tmp"
const BACKUP_PATH := "user://savegame.bak"
const NEW_GAME_BACKUP := "user://savegame_before_new_game.bak"
const MAGIC := "DIXI_DYNASTY"


static func save(data: Dictionary, version: int) -> bool:
	var payload := JSON.stringify(data)
	var envelope := {
		"magic": MAGIC,
		"version": version,
		"saved_unix": Time.get_unix_time_from_system(),
		"checksum": payload.md5_text(),
		"data": payload,
	}
	var file := FileAccess.open(TMP_PATH, FileAccess.WRITE)
	if file == null:
		push_error("SaveSystem: cannot write %s (%s)" % [TMP_PATH, error_string(FileAccess.get_open_error())])
		return false
	file.store_string(JSON.stringify(envelope))
	file.flush()
	file.close()
	if _read(TMP_PATH).is_empty():
		push_error("SaveSystem: verification of temp save failed")
		return false
	if FileAccess.file_exists(SAVE_PATH):
		if FileAccess.file_exists(BACKUP_PATH):
			DirAccess.remove_absolute(BACKUP_PATH)
		DirAccess.rename_absolute(SAVE_PATH, BACKUP_PATH)
	var err := DirAccess.rename_absolute(TMP_PATH, SAVE_PATH)
	if err != OK:
		push_error("SaveSystem: rename failed (%s)" % error_string(err))
		return false
	return true


## Gibt {"data": Dictionary, "version": int, "saved_unix": float} zurück oder {}.
static func load_latest() -> Dictionary:
	var main := _read(SAVE_PATH)
	var tmp := _read(TMP_PATH)
	if not tmp.is_empty() and (main.is_empty() or float(tmp["saved_unix"]) > float(main["saved_unix"])):
		main = tmp
	if main.is_empty():
		main = _read(BACKUP_PATH)
		if not main.is_empty():
			push_warning("SaveSystem: main save broken, loaded backup")
	if main.is_empty():
		return {}
	main["data"] = migrate(main["data"], int(main["version"]))
	return main


static func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(TMP_PATH) or FileAccess.file_exists(BACKUP_PATH)


## Neues Spiel: alten Stand nicht löschen, sondern beiseitelegen.
static func archive_for_new_game() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		if FileAccess.file_exists(NEW_GAME_BACKUP):
			DirAccess.remove_absolute(NEW_GAME_BACKUP)
		DirAccess.rename_absolute(SAVE_PATH, NEW_GAME_BACKUP)
	for p: String in [TMP_PATH, BACKUP_PATH]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


static func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK or not (json.data is Dictionary):
		push_warning("SaveSystem: %s is not readable" % path)
		return {}
	var env: Variant = json.data
	var e: Dictionary = env
	if e.get("magic", "") != MAGIC or not e.has("data") or not e.has("checksum"):
		return {}
	var payload: String = str(e["data"])
	if payload.md5_text() != str(e["checksum"]):
		push_warning("SaveSystem: checksum mismatch in %s" % path)
		return {}
	var inner := JSON.new()
	if inner.parse(payload) != OK or not (inner.data is Dictionary):
		return {}
	var data: Variant = inner.data
	return {"data": data, "version": int(e.get("version", 1)), "saved_unix": float(e.get("saved_unix", 0.0))}


## Spielstände älterer Versionen auf den aktuellen Stand bringen.
## Für jede neue Version einen Schritt ergänzen (z. B. "if version < 2: ...").
static func migrate(data: Dictionary, version: int) -> Dictionary:
	if version > GameState.VERSION:
		push_warning("SaveSystem: save is from a newer game version (%d)" % version)
	return data
