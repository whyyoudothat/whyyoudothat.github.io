class_name GameData
extends RefCounted
## Lädt alle Balancing-Daten aus data/*.json. Keine Werte im Code!

var balance: Dictionary = {}
var tools: Array = []
var masks: Array = []
var upgrades: Array = []
var upgrades_by_id: Dictionary = {}
var workers: Dictionary = {}
var locations: Array = []
var goals: Array = []
var achievements: Array = []
var story: Array = []


static func load_from(dir: String = "res://data") -> GameData:
	var d := GameData.new()
	d.balance = _load(dir + "/balance.json")
	d.tools = _load(dir + "/tools.json").get("tiers", [])
	d.masks = _load(dir + "/masks.json").get("tiers", [])
	d.upgrades = _load(dir + "/upgrades.json").get("upgrades", [])
	d.workers = _load(dir + "/workers.json")
	d.locations = _load(dir + "/locations.json").get("locations", [])
	d.goals = _load(dir + "/goals.json").get("goals", [])
	d.achievements = _load(dir + "/achievements.json").get("achievements", [])
	d.story = _load(dir + "/story.json").get("events", [])
	for up: Dictionary in d.upgrades:
		d.upgrades_by_id[up["id"]] = up
	return d


static func _load(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("GameData: cannot open %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		return parsed
	push_error("GameData: invalid JSON in %s" % path)
	return {}


## Kurzer Zugriff auf verschachtelte Balance-Werte: num("stench", "max")
func num(section: String, key: String, fallback: float = 0.0) -> float:
	var sec: Dictionary = balance.get(section, {})
	return float(sec.get(key, fallback))


func stage(index: int) -> Dictionary:
	var stages: Array = balance["dirt"]["stages"]
	return stages[clampi(index, 0, stages.size() - 1)]


func location(index: int) -> Dictionary:
	return locations[clampi(index, 0, locations.size() - 1)]
