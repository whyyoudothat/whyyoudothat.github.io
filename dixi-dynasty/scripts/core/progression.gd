class_name Progression
extends RefCounted
## "Nächstes Ziel"-Kette und Erfolge. Hält nur eine schwache Referenz auf die
## Welt, damit keine Referenz-Zyklen entstehen.

var _world_ref: WeakRef
var _timer: float = 0.0
var world: World:
	get:
		return _world_ref.get_ref() as World


func _init(p_world: World) -> void:
	_world_ref = weakref(p_world)


func tick(delta: float) -> void:
	_timer += delta
	if _timer < 0.5:
		return
	_timer = 0.0
	check()


func check() -> void:
	var st: GameState = world.state
	var goals: Array = world.data.goals
	while st.goal_index < goals.size():
		var g: Dictionary = goals[st.goal_index]
		if str(g["type"]) == "phase_complete" and not is_phase_complete():
			break
		var p: Vector2 = progress(g)
		if p.x < p.y:
			break
		var reward: float = float(g.get("reward", 0.0))
		world.earn(reward, false)
		st.goal_index += 1
		world.goal_completed.emit(st.goal_index - 1, reward)
	for ev: Dictionary in world.data.story:
		var eid: String = ev["id"]
		if st.story_seen.has(eid) or not _story_due(ev):
			continue
		st.story_seen.append(eid)
		world.story_event.emit(eid)
		break
	for ach: Dictionary in world.data.achievements:
		var id: String = ach["id"]
		if st.achievements.has(id):
			continue
		if st.stat(str(ach["key"])) >= float(ach["target"]):
			st.achievements.append(id)
			world.achievement_unlocked.emit(id)


func _story_due(ev: Dictionary) -> bool:
	var st: GameState = world.state
	match str(ev["type"]):
		"time":
			return st.play_time >= float(ev.get("value", 0.0))
		"stat":
			return st.stat(str(ev["key"])) >= float(ev.get("value", 1.0))
		"site":
			return st.sites.has(str(ev["key"]))
		"upgrade":
			return st.upgrade_level(str(ev["key"])) > 0
	return false


func current_goal() -> Dictionary:
	var goals: Array = world.data.goals
	if world.state.goal_index >= goals.size():
		return {}
	return goals[world.state.goal_index]


## Rückgabe: (aktueller Wert, Zielwert)
func progress(g: Dictionary) -> Vector2:
	var st: GameState = world.state
	var target: float = float(g.get("target", 1.0))
	match str(g["type"]):
		"stat":
			return Vector2(st.stat(str(g["key"])), target)
		"tool_tier":
			return Vector2(st.tool_tier, target)
		"mask_tier":
			return Vector2(st.mask_tier, target)
		"workers":
			return Vector2(st.workers.size(), target)
		"worker_tool_tier":
			return Vector2(st.worker_tool_tier, target)
		"sites":
			return Vector2(st.sites.size(), target)
		"dixis":
			var total := 0
			for k: String in st.site_dixis:
				total += int(st.site_dixis[k])
			return Vector2(total, target)
		"upgrade":
			return Vector2(st.upgrade_level(str(g.get("key", ""))), target)
		"eggs":
			return Vector2(st.eggs_found.size(), target)
		"finale":
			return Vector2(1.0 if st.finale_done else 0.0, target)
		"phase_complete":
			var items := Shop.items(world)
			var done := 0
			var total := 0
			for it in items:
				if bool(it["locked_phase"]):
					continue
				total += 1
				if bool(it["maxed"]):
					done += 1
			return Vector2(done, maxi(total, 1))
	return Vector2(0, target)


func is_phase_complete() -> bool:
	var p := progress({"type": "phase_complete"})
	return p.x >= p.y
