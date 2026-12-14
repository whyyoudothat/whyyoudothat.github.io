class_name World
extends RefCounted
## Die komplette Spielsimulation ohne Grafik. Wird von der Spielszene UND
## vom Balancing-Skript benutzt – so stimmt die Simulation mit dem Spiel überein.

@warning_ignore_start("unused_signal")
signal dixi_cleaned(dixi: Dixi, reward: float, actor: Actor, stage: int)
signal guest_finished(dixi: Dixi, guest: Guest, tip: float)
signal actor_puked(actor: Actor)
signal actor_slipped(actor: Actor)
signal actor_smoked(actor: Actor)
signal actor_entered_dixi(actor: Actor, dixi: Dixi, kind: int)
signal actor_left_dixi(actor: Actor, dixi: Dixi, kind: int)
signal puddle_spawned(puddle: Puddle)
signal worker_hired(actor: Actor)
signal worker_leveled(actor: Actor)
signal purchased(item_id: String)
signal goal_completed(index: int, reward: float)
signal achievement_unlocked(id: String)
signal site_opened(site: int)
signal dixi_added(dixi: Dixi)
signal story_event(id: String)
@warning_ignore_restore("unused_signal")

const MAX_STEP := 0.1

var data: GameData
var state: GameState
var mods: Dictionary = {}
var rng := RandomNumberGenerator.new()
var location: Dictionary = {}
var bounds := Rect2()
var dixis: Array[Dixi] = []
var player: Actor
var workers: Array[Actor] = []
var guests: Array[Guest] = []
var puddles: Array[Puddle] = []
var progression: Progression
var time: float = 0.0
## Eingaben vom Spieler (von der Spielszene oder dem Bot gesetzt).
var input_hold: bool = false
var input_move: Vector2 = Vector2.ZERO
## Ich-Perspektive: Tempo-Faktor des Spielers (Sprinten). input_move darf kürzer als 1 sein
## (weiches Anlaufen/Abbremsen); der Bot und Klick-Wege nutzen beides nicht.
var player_speed_mul: float = 1.0
## Wie nah (in Weltpixeln, 100 px = 1 m) der Spieler an der Tür sein muss.
## Klick-Steuerung läuft bis direkt vor die Tür; in der Ich-Perspektive reicht Armlänge.
var player_reach: float = 6.0
var pee_cooldown: float = 0.0
var poop_cooldown: float = 0.0
var guest_timer: float = 1.0
## Gebiete der offenen Welt (aus data/locations.json)
var sites: Array = []
var site_unlocked: Array[bool] = []
var site_guest_timer: Array[float] = []
var _passive_accum: float = 0.0
var _passive_timer: float = 0.0


func _init(p_data: GameData, p_state: GameState, seed_value: int = 0) -> void:
	data = p_data
	state = p_state
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	location = data.location(state.location)
	var layout: Dictionary = location["layout"]
	var b: Array = layout["bounds"]
	bounds = Rect2(Vector2(b[0], b[1]), Vector2(float(b[2]) - float(b[0]), float(b[3]) - float(b[1])))
	sites = location.get("sites", [])
	for i in sites.size():
		var sid: String = sites[i]["id"]
		site_unlocked.append(state.sites.has(sid))
		site_guest_timer.append(1.0 + float(i) * 0.37)
		if site_unlocked[i] and not state.site_dixis.has(sid):
			state.site_dixis[sid] = int(sites[i].get("start_dixis", 3))
	var start_dirt: Array = data.balance.get("start_dirt", [])
	var k := 0
	for si in sites.size():
		if not site_unlocked[si]:
			continue
		for slot in site_dixi_count(si):
			var d := _make_dixi(si, slot)
			if k < state.dixi_dirt.size():
				d.dirt = state.dixi_dirt[k]
				d.progress = state.dixi_progress[k] if k < state.dixi_progress.size() else 0.0
			elif si == 0 and slot < start_dirt.size():
				d.dirt = float(start_dirt[slot])
			else:
				d.dirt = rng.randf_range(0.5, 2.2)
			dixis.append(d)
			k += 1
	_reindex()
	player = Actor.new()
	var ps: Array = layout["player_start"]
	player.pos = Vector2(ps[0], ps[1])
	player.target_pos = player.pos
	player.stench = state.player_stench
	for i in state.workers.size():
		_spawn_worker(i)
	refresh_mods()
	progression = Progression.new(self)


## Löst alle Querverweise (Dixi <-> Gast/Akteur), damit nichts im Speicher hängen bleibt.
func dispose() -> void:
	for d in dixis:
		d.occupant = null
	for g in guests:
		g.dixi = null
	player.task_dixi = null
	player.inside_dixi = null
	for w in workers:
		w.task_dixi = null
		w.inside_dixi = null
	guests.clear()
	puddles.clear()


func refresh_mods() -> void:
	mods = Mods.compute(data, state)


func mod(key: String) -> float:
	return float(mods.get(key, 0.0))


## Schreibt den Laufzeit-Zustand zurück in den GameState (vor dem Speichern).
func sync_to_state() -> void:
	state.dixi_dirt.clear()
	state.dixi_progress.clear()
	for d in dixis:
		state.dixi_dirt.append(d.dirt)
		state.dixi_progress.append(d.progress)
	state.player_stench = player.stench
	for w in workers:
		if w.worker_index < state.workers.size():
			state.workers[w.worker_index]["level"] = w.level
			state.workers[w.worker_index]["xp"] = w.xp


# --------------------------------------------------------------------------
# Haupt-Tick
# --------------------------------------------------------------------------

func tick(delta: float) -> void:
	var remaining: float = minf(delta, 1.0)
	while remaining > 0.0:
		var step: float = minf(remaining, MAX_STEP)
		_step(step)
		remaining -= step


func _step(delta: float) -> void:
	time += delta
	state.play_time += delta
	pee_cooldown = maxf(0.0, pee_cooldown - delta)
	poop_cooldown = maxf(0.0, poop_cooldown - delta)
	GuestLogic.tick(self, delta)
	_player_input(delta)
	_tick_actor(player, delta)
	for w in workers:
		WorkerAI.think(self, w, delta)
		_tick_actor(w, delta)
	_tick_puddles(delta)
	_heal_occupancy()
	_tick_passive(delta)
	progression.tick(delta)


func _player_input(delta: float) -> void:
	if input_hold:
		player.clean_hold = data.num("player", "hold_after_click", 0.35)
	else:
		player.clean_hold = maxf(0.0, player.clean_hold - delta)
	if player.driving:
		return
	if input_move.length_squared() > 0.01 and not player.is_stunned():
		player.task = Actor.Task.NONE
		player.task_dixi = null
		player.state = Actor.State.WALKING
		var mag := minf(input_move.length(), 1.0)
		var step: float = mod("move_speed") * player_speed_mul * delta * 1.01 * mag
		player.target_pos = bounds_clamp(player.pos + input_move.normalized() * step)


# --------------------------------------------------------------------------
# Spieler-Befehle (von UI / Klicks / Bot)
# --------------------------------------------------------------------------

func player_go_clean(d: Dixi) -> void:
	_assign_task(player, Actor.Task.CLEAN, d)


## Ich-Perspektive: Spieler steht schon vor dem Dixi und schaut es an -> dort putzen.
func player_clean_at(d: Dixi) -> void:
	if player.is_stunned() or player.state == Actor.State.IN_DIXI:
		return
	player.task = Actor.Task.CLEAN
	player.task_dixi = d
	player.target_pos = player.pos
	if player.state == Actor.State.WALKING:
		player.state = Actor.State.IDLE


## Ich-Perspektive: Putzen abbrechen (weggeschaut oder losgelaufen).
func player_stop_task() -> void:
	if player.task == Actor.Task.CLEAN:
		player.task = Actor.Task.NONE
		player.task_dixi = null
		if player.state == Actor.State.WORKING:
			player.state = Actor.State.IDLE


func player_go_to(p: Vector2) -> void:
	player.task = Actor.Task.NONE
	player.task_dixi = null
	player.target_pos = bounds_clamp(p)
	if not player.is_stunned():
		player.state = Actor.State.WALKING


func can_smoke() -> bool:
	return player.cig_cooldown <= 0.0 and state.money >= data.num("cigarette", "price", 2.0) \
		and player.state != Actor.State.IN_DIXI


func player_smoke() -> bool:
	if not can_smoke():
		return false
	state.money -= data.num("cigarette", "price", 2.0)
	_light_cigarette(player)
	return true


func toilet_cooldown(kind: int) -> float:
	return pee_cooldown if kind == Actor.Task.PEE else poop_cooldown


func player_toilet(kind: int) -> bool:
	if toilet_cooldown(kind) > 0.0 or player.state == Actor.State.IN_DIXI or player.driving:
		return false
	var best: Dixi = null
	var best_dist: float = INF
	for d in dixis:
		var dist: float = d.door_pos().distance_to(player.pos)
		if d.occupant != null:
			dist += 2000.0
		if dist < best_dist:
			best_dist = dist
			best = d
	if best == null:
		return false
	_assign_task(player, kind, best)
	return true


func _assign_task(a: Actor, task: int, d: Dixi) -> void:
	a.task = task
	a.task_dixi = d
	a.target_pos = d.door_pos()
	if not a.is_stunned():
		a.state = Actor.State.WALKING


# --------------------------------------------------------------------------
# Akteure
# --------------------------------------------------------------------------

func _tick_actor(a: Actor, delta: float) -> void:
	a.cig_cooldown = maxf(0.0, a.cig_cooldown - delta)
	a.cig_active = maxf(0.0, a.cig_active - delta)
	match a.state:
		Actor.State.PUKING, Actor.State.SMOKING:
			a.stun -= delta
			if a.stun <= 0.0:
				_resume(a)
		Actor.State.SLIPPING:
			a.stun -= delta
			var slide: float = data.num("slip", "slide_speed", 200.0) * clampf(a.stun, 0.0, 1.0)
			a.pos = bounds_clamp(a.pos + a.slide_dir * slide * delta)
			if a.stun <= 0.0:
				_resume(a)
		Actor.State.IN_DIXI:
			a.stun -= delta
			if a.stun <= 0.0:
				_leave_dixi(a)
		Actor.State.WALKING:
			_move(a, delta)
		Actor.State.IDLE, Actor.State.WORKING:
			_at_target(a, delta)
	_tick_stench(a, delta)


func _move(a: Actor, delta: float) -> void:
	var speed: float = mod("worker_move_speed") if a.is_worker else mod("move_speed")
	if a == player:
		speed *= player_speed_mul
	var to: Vector2 = a.target_pos - a.pos
	var dist: float = to.length()
	var step: float = speed * delta
	if dist <= step:
		a.pos = a.target_pos
		if dist > 0.01:
			a.move_dir = to / dist
			if absf(a.move_dir.x) > 0.1:
				a.facing = signf(a.move_dir.x)
		_check_slip(a)
		if a.state == Actor.State.SLIPPING:
			return
		a.move_dir = Vector2.ZERO
		a.state = Actor.State.IDLE
		_at_target(a, 0.0)
		return
	a.move_dir = to / dist
	if absf(a.move_dir.x) > 0.1:
		a.facing = signf(a.move_dir.x)
	a.pos += a.move_dir * step
	_check_slip(a)


func _at_target(a: Actor, delta: float) -> void:
	var d: Dixi = a.task_dixi
	var reach: float = 6.0 if a.is_worker else maxf(6.0, player_reach)
	if d == null or a.pos.distance_to(d.door_pos()) > reach:
		if a.state == Actor.State.WORKING:
			a.state = Actor.State.IDLE
		return
	match a.task:
		Actor.Task.CLEAN:
			_work(a, d, delta)
		Actor.Task.PEE, Actor.Task.POOP:
			if d.occupant == null:
				_enter_dixi(a, d)


func _work(a: Actor, d: Dixi, delta: float) -> void:
	var s: int = d.stage()
	var wants: bool = a.is_worker or a.clean_hold > 0.0
	if s == 0 or d.occupant != null or not wants:
		a.state = Actor.State.IDLE
		if s == 0 and a.is_worker:
			a.task = Actor.Task.NONE
			a.task_dixi = null
		return
	a.state = Actor.State.WORKING
	d.progress += delta * clean_speed_of(a)
	if d.progress >= float(data.stage(s)["clean_time"]):
		_complete_clean(a, d, s)


func clean_speed_of(a: Actor) -> float:
	if not a.is_worker:
		return mod("clean_speed")
	var per_level: float = float(data.workers["level"]["speed_per_level"])
	return mod("worker_clean_speed") * (1.0 + per_level * (a.level - 1))


func _complete_clean(a: Actor, d: Dixi, s: int) -> void:
	var reward: float = dixi_reward(d, s)
	d.dirt = 0.0
	d.progress = 0.0
	state.add_stat("cleans")
	if s == 3:
		state.add_stat("cleans_bio")
	earn(reward, a.is_worker)
	if a.is_worker:
		_give_xp(a, float(s))
		a.task = Actor.Task.NONE
		a.task_dixi = null
	a.state = Actor.State.IDLE
	dixi_cleaned.emit(d, reward, a, s)


func _give_xp(a: Actor, amount: float) -> void:
	var lv: Dictionary = data.workers["level"]
	if a.level >= int(lv["max_level"]):
		return
	a.xp += amount
	var need: float = float(lv["xp_base"]) * pow(float(lv["xp_growth"]), a.level - 1)
	if a.xp >= need:
		a.xp -= need
		a.level += 1
		worker_leveled.emit(a)


func _tick_stench(a: Actor, delta: float) -> void:
	var max_stench: float = data.num("stench", "max", 100.0)
	if a.state == Actor.State.WORKING and a.task_dixi != null:
		if a.cig_active <= 0.0:
			var rate: float = float(data.stage(a.task_dixi.stage())["stench"])
			var mult: float = mod("worker_stench_mult") if a.is_worker else mod("stench_mult")
			a.stench += rate * mult * delta
	elif a.state != Actor.State.PUKING:
		a.stench = maxf(0.0, a.stench - data.num("stench", "drain_per_sec", 8.0) * delta)
	if a.stench >= max_stench:
		_puke(a)


func _puke(a: Actor) -> void:
	a.stench = 0.0
	a.state = Actor.State.PUKING
	a.stun = data.num("stench", "puke_duration", 3.0)
	a.move_dir = Vector2.ZERO
	state.add_stat("pukes")
	actor_puked.emit(a)


func _light_cigarette(a: Actor) -> void:
	a.cig_active = mod("cig_duration")
	a.cig_cooldown = mod("cig_cooldown")
	if not a.is_worker:
		state.add_stat("cigs")
	actor_smoked.emit(a)


func worker_smoke_break(a: Actor) -> void:
	_light_cigarette(a)
	a.state = Actor.State.SMOKING
	a.stun = float(data.workers["base"]["smoke_break"])
	a.move_dir = Vector2.ZERO


func _resume(a: Actor) -> void:
	a.stun = 0.0
	a.state = Actor.State.IDLE
	if a.task != Actor.Task.NONE and a.pos.distance_to(a.target_pos) > 6.0:
		a.state = Actor.State.WALKING
	elif a.task == Actor.Task.NONE and a.pos.distance_to(a.target_pos) > 6.0 and not a.is_worker:
		a.state = Actor.State.WALKING


func _enter_dixi(a: Actor, d: Dixi) -> void:
	var key: String = "pee" if a.task == Actor.Task.PEE else "poop"
	d.occupant = a
	a.inside_dixi = d
	a.inside_kind = a.task
	a.state = Actor.State.IN_DIXI
	a.stun = data.num(key, "duration", 3.0)
	actor_entered_dixi.emit(a, d, a.task)


func _leave_dixi(a: Actor) -> void:
	var d: Dixi = a.inside_dixi
	var kind: int = a.inside_kind
	var key: String = "pee" if kind == Actor.Task.PEE else "poop"
	a.inside_dixi = null
	a.inside_kind = Actor.Task.NONE
	a.state = Actor.State.IDLE
	a.stun = 0.0
	if d != null:
		if d.occupant == a:
			d.occupant = null
		if kind == Actor.Task.POOP and d.stage() == 3:
			state.add_stat("poops_bio")
		d.dirt = minf(data.num("dirt", "max", 3.0), d.dirt + data.num(key, "dirt", 0.5))
	state.add_stat(key + "s")
	if kind == Actor.Task.PEE:
		pee_cooldown = data.num("pee", "cooldown", 20.0)
	else:
		poop_cooldown = data.num("poop", "cooldown", 90.0)
	# Wurde währenddessen ein neuer Befehl gegeben, wird der jetzt ausgeführt.
	if a.task == kind:
		a.task = Actor.Task.CLEAN if d != null else Actor.Task.NONE
		a.task_dixi = d
	_resume(a)
	actor_left_dixi.emit(a, d, kind)


## Sicherheitsnetz: Ein Dixi darf nie dauerhaft "besetzt" hängen bleiben.
func _heal_occupancy() -> void:
	for d in dixis:
		var o: Object = d.occupant
		if o == null:
			continue
		if o is Actor:
			var a := o as Actor
			if a.state != Actor.State.IN_DIXI or a.inside_dixi != d:
				d.occupant = null
		elif o is Guest:
			var g := o as Guest
			if g.state != Guest.State.INSIDE or g.dixi != d or not guests.has(g):
				d.occupant = null


# --------------------------------------------------------------------------
# Pfützen & Ausrutschen
# --------------------------------------------------------------------------

func spawn_puddle_near(p: Vector2) -> void:
	if puddles.size() >= int(data.num("slip", "max_puddles", 4.0)):
		return
	var pd := Puddle.new()
	pd.pos = bounds_clamp(p + Vector2(rng.randf_range(-70, 70), rng.randf_range(40, 140)))
	pd.radius = data.num("slip", "radius", 30.0) * rng.randf_range(0.85, 1.2)
	pd.max_life = data.num("slip", "puddle_lifetime", 45.0)
	pd.life = pd.max_life
	pd.seed_value = rng.randi()
	puddles.append(pd)
	puddle_spawned.emit(pd)


func _tick_puddles(delta: float) -> void:
	for i in range(puddles.size() - 1, -1, -1):
		puddles[i].life -= delta
		if puddles[i].life <= 0.0:
			puddles.remove_at(i)


func _check_slip(a: Actor) -> void:
	var inside: Puddle = null
	for pd in puddles:
		if a.pos.distance_to(pd.pos) < pd.radius:
			inside = pd
			break
	if inside == null or inside == a.last_puddle:
		a.last_puddle = inside
		return
	a.last_puddle = inside
	var chance: float = mod("worker_slip_chance") if a.is_worker else mod("slip_chance")
	if rng.randf() < chance:
		a.state = Actor.State.SLIPPING
		a.stun = data.num("slip", "duration", 1.0)
		a.slide_dir = a.move_dir
		state.add_stat("slips")
		actor_slipped.emit(a)


# --------------------------------------------------------------------------
# Geld & Mitarbeiter
# --------------------------------------------------------------------------

func earn(amount: float, passive: bool) -> void:
	if amount <= 0.0:
		return
	state.money += amount
	state.add_stat("earned", amount)
	if passive:
		_passive_accum += amount


func _tick_passive(delta: float) -> void:
	_passive_timer += delta
	if _passive_timer < 1.0:
		return
	var sample: float = _passive_accum / _passive_timer
	var k: float = 1.0 - exp(-_passive_timer / data.num("offline", "ema_seconds", 60.0))
	state.passive_rate += (sample - state.passive_rate) * k
	_passive_accum = 0.0
	_passive_timer = 0.0


func spend(amount: float) -> bool:
	if state.money + 0.0001 < amount:
		return false
	state.money = maxf(0.0, state.money - amount)
	return true


func hire_worker(site: int = -1) -> Actor:
	if site < 0:
		site = shop_site()
	var names: Array = data.workers.get("names", ["Kevin"])
	var n: String = str(names[state.workers.size() % names.size()])
	state.workers.append({"name": n, "level": 1, "xp": 0.0, "site": str(sites[site]["id"])})
	state.add_stat("workers_hired")
	var w := _spawn_worker(state.workers.size() - 1)
	worker_hired.emit(w)
	return w


func _spawn_worker(i: int) -> Actor:
	var w := Actor.new()
	w.is_worker = true
	w.worker_index = i
	w.display_name = str(state.workers[i].get("name", "Kevin"))
	w.level = int(state.workers[i].get("level", 1))
	w.xp = float(state.workers[i].get("xp", 0.0))
	w.site = maxi(0, site_index(str(state.workers[i].get("site", "festwiese"))))
	var spawn: Array = sites[w.site]["guest_spawn"] if not sites.is_empty() else [0, 0]
	w.pos = Vector2(spawn[0], spawn[1]) + Vector2(60.0 * (i % 4), -20.0)
	w.target_pos = w.pos
	workers.append(w)
	return w


func bounds_clamp(p: Vector2) -> Vector2:
	return Vector2(clampf(p.x, bounds.position.x, bounds.end.x), clampf(p.y, bounds.position.y, bounds.end.y))


func is_dixi_targeted(d: Dixi) -> bool:
	if player.task_dixi == d:
		return true
	for w in workers:
		if w.task_dixi == d:
			return true
	return false


func dixi_at(p: Vector2) -> Dixi:
	for d in dixis:
		if d.click_rect().has_point(p):
			return d
	return null


# --------------------------------------------------------------------------
# Offene Welt: Gebiete, Dixi-Lieferungen
# --------------------------------------------------------------------------

func site_index(id: String) -> int:
	for i in sites.size():
		if str(sites[i]["id"]) == id:
			return i
	return -1


func site_center(i: int) -> Vector2:
	var c: Array = sites[i]["center"]
	return Vector2(c[0], c[1])


func site_dixi_count(i: int) -> int:
	return int(state.site_dixis.get(str(sites[i]["id"]), 0))


func site_max_dixis(i: int) -> int:
	return (sites[i]["dixis"] as Array).size()


## Das Gebiet, in dem der Spieler gerade ist (-1 = unterwegs).
func current_site() -> int:
	var best := -1
	var best_d := INF
	for i in sites.size():
		var dist := player.pos.distance_to(site_center(i))
		if dist < float(sites[i].get("radius", 4000.0)) and dist < best_d:
			best_d = dist
			best = i
	return best


## Für den Shop: aktuelles Gebiet, sonst das nächste freigeschaltete.
func shop_site() -> int:
	var c := current_site()
	if c >= 0 and site_unlocked[c]:
		return c
	var best := 0
	var best_d := INF
	for i in sites.size():
		if not site_unlocked[i]:
			continue
		var dist := player.pos.distance_to(site_center(i))
		if dist < best_d:
			best_d = dist
			best = i
	return best


## Das nächste noch gesperrte Gebiet (-1 = alle offen).
func next_locked_site() -> int:
	for i in sites.size():
		if not site_unlocked[i]:
			return i
	return -1


func highest_phase() -> int:
	var p := 1
	for i in sites.size():
		if site_unlocked[i]:
			p = maxi(p, int(sites[i].get("phase", 1)))
	return p


func unlock_site(i: int) -> void:
	if i < 0 or i >= sites.size() or site_unlocked[i]:
		return
	site_unlocked[i] = true
	var sid: String = sites[i]["id"]
	if not state.sites.has(sid):
		state.sites.append(sid)
	state.site_dixis[sid] = 0
	for slot in int(sites[i].get("start_dixis", 3)):
		add_dixi(i)
	state.add_stat("sites")
	site_opened.emit(i)


func dixi_order_cost(i: int) -> float:
	var n := site_dixi_count(i) - int(sites[i].get("start_dixis", 3))
	return float(sites[i].get("dixi_base_cost", 100.0)) * pow(float(sites[i].get("dixi_growth", 1.5)), maxi(n, 0))


## Neues Dixi an den nächsten freien Platz des Gebiets stellen.
func add_dixi(i: int) -> Dixi:
	var count := site_dixi_count(i)
	if count >= site_max_dixis(i):
		return null
	var d := _make_dixi(i, count)
	d.dirt = rng.randf_range(0.6, 2.0)
	dixis.append(d)
	state.site_dixis[str(sites[i]["id"])] = count + 1
	_reindex()
	state.add_stat("dixis_total")
	dixi_added.emit(d)
	return d


func _make_dixi(si: int, slot: int) -> Dixi:
	var d := Dixi.new()
	d.site = si
	d.slot = slot
	var p: Array = sites[si]["dixis"][slot]
	d.pos = Vector2(p[0], p[1])
	return d


## Reihenfolge = Gebiet, dann Platz (so passt die gespeicherte Dreck-Liste immer).
func _reindex() -> void:
	dixis.sort_custom(func(a: Dixi, b: Dixi) -> bool:
		return a.site < b.site or (a.site == b.site and a.slot < b.slot))
	for i in dixis.size():
		dixis[i].index = i


## Was das Putzen eines Dixis auf dieser Dreckstufe bringt.
func dixi_reward(d: Dixi, s: int) -> float:
	return float(data.stage(s)["reward"]) * mod("reward_mult") * site_reward_mult(d.site)


func site_reward_mult(i: int) -> float:
	return float(sites[i].get("reward_mult", 1.0)) if i >= 0 and i < sites.size() else 1.0


func dixis_at_site(i: int) -> Array[Dixi]:
	var out: Array[Dixi] = []
	for d in dixis:
		if d.site == i:
			out.append(d)
	return out


func workers_at_site(i: int) -> int:
	var n := 0
	for w in workers:
		if w.site == i:
			n += 1
	return n


## Ein Geheimnis gefunden (true = neu).
func find_egg(id: String) -> bool:
	if state.eggs_found.has(id):
		return false
	state.eggs_found.append(id)
	state.add_stat("eggs")
	return true


## Das Finale: der Braumeister ist geplatzt.
func finish_finale() -> void:
	if state.finale_done:
		return
	state.finale_done = true
	state.add_stat("finale")
	if not state.story_seen.has("finale"):
		state.story_seen.append("finale")
	story_event.emit("finale")


func finale_ready() -> bool:
	return not state.finale_done and state.upgrade_level("beer_cannon") > 0
