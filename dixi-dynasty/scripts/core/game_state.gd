class_name GameState
extends RefCounted
## Alles, was gespeichert wird. to_dict()/from_dict() mit Standardwerten,
## damit ältere Spielstände immer ladbar bleiben.

const VERSION := 1

var money: float = 0.0
var location: int = 0
var upgrades: Dictionary = {}
var tool_tier: int = 0
var mask_tier: int = 0
var worker_tool_tier: int = 0
var worker_mask_tier: int = 0
var workers: Array[Dictionary] = []
var dixi_dirt: Array[float] = []
var dixi_progress: Array[float] = []
var stats: Dictionary = {}
var achievements: Array[String] = []
var goal_index: int = 0
var passive_rate: float = 0.0
var play_time: float = 0.0
var player_stench: float = 0.0
var last_saved_unix: float = 0.0
## Offene Welt: freigeschaltete Gebiete (IDs) und Anzahl Dixis je Gebiet
var sites: Array[String] = ["festwiese"]
var site_dixis: Dictionary = {}
## Gesehene Story-Ereignisse
var story_seen: Array[String] = []
var finale_done: bool = false
## Transporter: Position (Weltpixel) und Richtung
var van_pos: Vector2 = Vector2.INF
var van_yaw: float = 0.0
## Gefundene Easter Eggs
var eggs_found: Array[String] = []


func stat(key: String) -> float:
	return float(stats.get(key, 0.0))


func add_stat(key: String, amount: float = 1.0) -> void:
	stats[key] = stat(key) + amount


func upgrade_level(id: String) -> int:
	return int(upgrades.get(id, 0))


func to_dict() -> Dictionary:
	return {
		"money": money,
		"location": location,
		"upgrades": upgrades.duplicate(),
		"tool_tier": tool_tier,
		"mask_tier": mask_tier,
		"worker_tool_tier": worker_tool_tier,
		"worker_mask_tier": worker_mask_tier,
		"workers": workers.duplicate(true),
		"dixi_dirt": dixi_dirt.duplicate(),
		"dixi_progress": dixi_progress.duplicate(),
		"stats": stats.duplicate(),
		"achievements": achievements.duplicate(),
		"goal_index": goal_index,
		"passive_rate": passive_rate,
		"play_time": play_time,
		"player_stench": player_stench,
		"last_saved_unix": last_saved_unix,
		"sites": sites.duplicate(),
		"site_dixis": site_dixis.duplicate(),
		"story_seen": story_seen.duplicate(),
		"finale_done": finale_done,
		"van_pos": [van_pos.x, van_pos.y] if van_pos.is_finite() else [],
		"van_yaw": van_yaw,
		"eggs_found": eggs_found.duplicate(),
	}


static func from_dict(d: Dictionary) -> GameState:
	var s := GameState.new()
	s.money = maxf(0.0, float(d.get("money", 0.0)))
	s.location = int(d.get("location", 0))
	var ups: Variant = d.get("upgrades", {})
	if ups is Dictionary:
		for k: Variant in ups:
			s.upgrades[str(k)] = int(ups[k])
	s.tool_tier = int(d.get("tool_tier", 0))
	s.mask_tier = int(d.get("mask_tier", 0))
	s.worker_tool_tier = int(d.get("worker_tool_tier", 0))
	s.worker_mask_tier = int(d.get("worker_mask_tier", 0))
	for w: Variant in d.get("workers", []):
		if w is Dictionary:
			s.workers.append({
				"name": str(w.get("name", "Kevin")),
				"level": int(w.get("level", 1)),
				"xp": float(w.get("xp", 0.0)),
				"site": str(w.get("site", "festwiese")),
			})
	for v: Variant in d.get("dixi_dirt", []):
		s.dixi_dirt.append(float(v))
	for v: Variant in d.get("dixi_progress", []):
		s.dixi_progress.append(float(v))
	var st: Variant = d.get("stats", {})
	if st is Dictionary:
		for k: Variant in st:
			s.stats[str(k)] = float(st[k])
	for a: Variant in d.get("achievements", []):
		s.achievements.append(str(a))
	s.goal_index = int(d.get("goal_index", 0))
	s.passive_rate = float(d.get("passive_rate", 0.0))
	s.play_time = float(d.get("play_time", 0.0))
	s.player_stench = float(d.get("player_stench", 0.0))
	s.last_saved_unix = float(d.get("last_saved_unix", 0.0))
	var site_list: Variant = d.get("sites", ["festwiese"])
	if site_list is Array and not (site_list as Array).is_empty():
		s.sites.clear()
		for v: Variant in site_list:
			if not s.sites.has(str(v)):
				s.sites.append(str(v))
	if not s.sites.has("festwiese"):
		s.sites.insert(0, "festwiese")
	var sd: Variant = d.get("site_dixis", {})
	if sd is Dictionary:
		for k: Variant in sd:
			s.site_dixis[str(k)] = int(sd[k])
	for v: Variant in d.get("story_seen", []):
		s.story_seen.append(str(v))
	s.finale_done = bool(d.get("finale_done", false))
	var vp: Variant = d.get("van_pos", [])
	if vp is Array and (vp as Array).size() == 2:
		s.van_pos = Vector2(float(vp[0]), float(vp[1]))
	s.van_yaw = float(d.get("van_yaw", 0.0))
	for v: Variant in d.get("eggs_found", []):
		s.eggs_found.append(str(v))
	return s
