class_name WorkerAI
extends RefCounted
## Entscheidungen der Mitarbeiter: Raucherpause, nächstes Dixi, rumstehen.


static func think(w: World, a: Actor, delta: float) -> void:
	if a.is_stunned():
		return
	var base: Dictionary = w.data.workers["base"]
	if a.stench >= float(base["smoke_threshold"]) and a.cig_cooldown <= 0.0:
		w.worker_smoke_break(a)
		return
	if a.task == Actor.Task.CLEAN and a.task_dixi != null and a.task_dixi.stage() > 0:
		return
	a.think -= delta
	if a.think > 0.0:
		return
	a.think = float(base["think_delay"])
	var best: Dixi = _best_dixi(w, a)
	if best != null:
		a.task = Actor.Task.CLEAN
		a.task_dixi = best
		a.target_pos = best.door_pos()
		a.state = Actor.State.WALKING
	elif a.task != Actor.Task.WANDER:
		var spots: Array = w.sites[a.site]["idle_spots"]
		var spot: Array = spots[(a.worker_index + w.rng.randi()) % spots.size()]
		a.task = Actor.Task.WANDER
		a.task_dixi = null
		a.target_pos = Vector2(spot[0], spot[1]) + Vector2(w.rng.randf_range(-30, 30), w.rng.randf_range(-20, 20))
		a.state = Actor.State.WALKING


static func _best_dixi(w: World, a: Actor) -> Dixi:
	var best: Dixi = null
	var best_score: float = 0.0
	var speed: float = w.clean_speed_of(a)
	for d in w.dixis:
		if d.site != a.site:
			continue
		var s: int = d.stage()
		if s == 0:
			continue
		if w.player.task_dixi == d:
			continue
		var taken := false
		for other in w.workers:
			if other != a and other.task_dixi == d:
				taken = true
		if taken:
			continue
		var stage: Dictionary = w.data.stage(s)
		var time: float = a.pos.distance_to(d.door_pos()) / w.mod("worker_move_speed") \
			+ maxf(0.1, float(stage["clean_time"]) - d.progress) / speed
		var score: float = float(stage["reward"]) / time
		if score > best_score:
			best_score = score
			best = d
	return best
