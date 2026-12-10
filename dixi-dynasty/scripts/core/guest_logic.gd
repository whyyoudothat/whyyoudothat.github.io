class_name GuestLogic
extends RefCounted
## Festbesucher: kommen aus dem Bierzelt, benutzen ein Dixi, gehen zurück.


static func tick(w: World, delta: float) -> void:
	# Jedes freigeschaltete Gebiet schickt eigene Besucher; mehr Dixis = mehr Andrang.
	for si in w.sites.size():
		if not w.site_unlocked[si]:
			continue
		w.site_guest_timer[si] -= delta
		if w.site_guest_timer[si] > 0.0:
			continue
		var n := maxi(1, w.site_dixi_count(si))
		var rate := maxf(0.1, w.mod("guest_rate")) * float(w.sites[si].get("guest_rate", 1.0)) * float(n) / 3.0
		var interval: float = w.data.num("guests", "interval", 2.0) / rate
		w.site_guest_timer[si] = interval * w.rng.randf_range(0.7, 1.3)
		var cap := mini(int(w.data.num("guests", "max_alive", 12.0)) + (n - 3) * 3, 48)
		if _alive_at(w, si) < cap:
			_spawn(w, si)
	for i in range(w.guests.size() - 1, -1, -1):
		var g: Guest = w.guests[i]
		_update(w, g, delta)
		if g.done:
			w.guests.remove_at(i)


static func _spawn_point(w: World, site: int) -> Vector2:
	var s: Array = w.sites[site]["guest_spawn"]
	return Vector2(s[0], s[1])


static func _alive_at(w: World, site: int) -> int:
	var n := 0
	for g in w.guests:
		if g.site == site:
			n += 1
	return n


static func _pick_dixi(w: World, site: int) -> Dixi:
	var total: float = 0.0
	var options: Array[Dixi] = []
	var weights: Array[float] = []
	for d in w.dixis:
		if d.site != site:
			continue
		var queue: int = _queue_size(w, d)
		if queue >= 2:
			continue
		var weight: float = (5.0 - d.stage()) / (1.0 + queue * 2.0)
		if _blocked(w, d):
			weight *= 0.4
		options.append(d)
		weights.append(weight)
		total += weight
	if options.is_empty():
		return null
	var roll: float = w.rng.randf() * total
	for i in options.size():
		roll -= weights[i]
		if roll <= 0.0:
			return options[i]
	return options.back()


static func _queue_size(w: World, d: Dixi) -> int:
	var n := 0
	for g in w.guests:
		if g.dixi == d and g.state != Guest.State.LEAVING:
			n += 1
	return n


static func _spawn(w: World, site: int) -> void:
	var d := _pick_dixi(w, site)
	if d == null:
		return
	var g := Guest.new()
	g.site = site
	g.pos = _spawn_point(w, site) + Vector2(w.rng.randf_range(-120, 120), w.rng.randf_range(-20, 60))
	g.dixi = d
	var queue: int = _queue_size(w, d)
	# Schlange mit Abstand vor der Tür (nicht im Türrahmen, wo der Putzer steht)
	g.target = d.door_pos() + Vector2(w.rng.randf_range(-12, 12) + queue * 16.0, 58.0 + queue * 60.0)
	g.speed = w.data.num("guests", "walk_speed", 150.0) * w.rng.randf_range(0.85, 1.15)
	g.look = w.rng.randi()
	w.guests.append(g)


static func _walk(g: Guest, delta: float) -> bool:
	var to: Vector2 = g.target - g.pos
	var step: float = g.speed * delta
	if to.length() <= step:
		g.pos = g.target
		return true
	g.pos += to.normalized() * step
	return false


static func _leave(w: World, g: Guest) -> void:
	g.state = Guest.State.LEAVING
	g.target = _spawn_point(w, g.site) + Vector2(w.rng.randf_range(-140, 140), w.rng.randf_range(-10, 80))


static func _blocked(w: World, d: Dixi) -> bool:
	if d.occupant != null:
		return true
	if w.player.task_dixi == d and w.player.state == Actor.State.WORKING:
		return true
	for a in w.workers:
		if a.task_dixi == d and a.state == Actor.State.WORKING:
			return true
	return false


static func _update(w: World, g: Guest, delta: float) -> void:
	match g.state:
		Guest.State.TO_DIXI:
			if _walk(g, delta):
				g.state = Guest.State.WAITING
		Guest.State.WAITING:
			g.waited += delta
			if not _blocked(w, g.dixi) and _first_in_line(w, g):
				g.dixi.occupant = g
				g.pos = g.dixi.door_pos()
				g.state = Guest.State.INSIDE
				g.timer = w.data.num("guests", "use_time", 1.5)
			elif g.waited > w.data.num("guests", "give_up_after", 6.0):
				_leave(w, g)
		Guest.State.INSIDE:
			g.timer -= delta
			if g.timer <= 0.0:
				_finish(w, g)
		Guest.State.LEAVING:
			if _walk(g, delta):
				g.done = true


static func _first_in_line(w: World, g: Guest) -> bool:
	for other in w.guests:
		if other == g:
			return true
		if other.dixi == g.dixi and other.state == Guest.State.WAITING:
			return false
	return true


static func _finish(w: World, g: Guest) -> void:
	var d: Dixi = g.dixi
	d.occupant = null
	g.disgusted = d.stage() >= 3
	d.dirt = minf(w.data.num("dirt", "max", 3.0), d.dirt + w.data.num("dirt", "per_use", 0.5))
	var tip: float = w.mod("tip_per_use") * w.site_reward_mult(d.site)
	w.earn(tip, true)
	if w.rng.randf() < w.data.num("slip", "puddle_chance_per_use", 0.15):
		w.spawn_puddle_near(d.door_pos())
	_leave(w, g)
	w.guest_finished.emit(d, g, tip)
