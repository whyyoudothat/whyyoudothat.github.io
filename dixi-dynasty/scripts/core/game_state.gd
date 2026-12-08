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
	return s
