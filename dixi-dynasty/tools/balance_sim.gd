extends SceneTree
## Balancing-Simulation: Ein Bot spielt das Dorffest wie ein normaler Spieler
## und gibt aus, wann welcher Meilenstein erreicht wird.
##
## Start (im Ordner dixi-dynasty):
##   godot --headless -s res://tools/balance_sim.gd
## Optional:  -- --minutes=40 --runs=5 --efficiency=0.75

const DT := 0.1

var minutes: float = 40.0
var runs: int = 5
var efficiency: float = 0.75


func _init() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--minutes="):
			minutes = float(arg.get_slice("=", 1))
		elif arg.begins_with("--runs="):
			runs = int(arg.get_slice("=", 1))
		elif arg.begins_with("--efficiency="):
			efficiency = float(arg.get_slice("=", 1))
	var data := GameData.load_from("res://data")
	var all_results: Array[Dictionary] = []
	for r in runs:
		all_results.append(_run(data, 1000 + r * 7919, r == 0))
	_print_summary(all_results)
	quit()


func _run(data: GameData, seed_value: int, verbose: bool) -> Dictionary:
	var state := GameState.new()
	state.money = float(data.balance.get("start_money", 0.0))
	var world := World.new(data, state, seed_value)
	var bot := Bot.new(world, efficiency, seed_value)
	var result := {"events": [], "first_upgrade": -1.0, "first_worker": -1.0, "phase_done": -1.0, "money_at": {}}
	world.purchased.connect(func(id: String) -> void:
		var t := world.time
		result["events"].append("%7s  kauft %-14s (Geld danach %s)" % [Fmt.duration(t), id, Fmt.number(state.money)])
		if id != "worker_hire" and float(result["first_upgrade"]) < 0.0:
			result["first_upgrade"] = t
		if id == "worker_hire" and float(result["first_worker"]) < 0.0:
			result["first_worker"] = t)
	world.goal_completed.connect(func(index: int, _reward: float) -> void:
		var g: Dictionary = data.goals[index]
		result["events"].append("%7s  ZIEL  %s" % [Fmt.duration(world.time), g["id"]])
		if g["id"] == "finale":
			result["phase_done"] = world.time)
	world.site_opened.connect(func(i: int) -> void:
		result["events"].append("%7s  GEBIET %s" % [Fmt.duration(world.time), world.sites[i]["id"]]))
	var total_steps: int = int(minutes * 60.0 / DT)
	for i in total_steps:
		bot.tick(DT)
		world.tick(DT)
		var t: float = world.time
		if int(t * 10.0) % 3000 == 0:
			var minute: int = int(round(t / 60.0))
			result["money_at"][minute] = {"earned": state.stat("earned"), "passive": state.passive_rate}
	result["stats"] = state.stats.duplicate()
	for c: Dictionary in world.purchased.get_connections():
		world.purchased.disconnect(c["callable"])
	for c: Dictionary in world.goal_completed.get_connections():
		world.goal_completed.disconnect(c["callable"])
	world.dispose()
	if verbose:
		print("\n=== Lauf 1 (Seed %d) – Ereignisse ===" % seed_value)
		for e: String in result["events"]:
			print(e)
		print("\nVerdient gesamt je 5 Minuten:")
		var keys: Array = result["money_at"].keys()
		keys.sort()
		for m: int in keys:
			var row: Dictionary = result["money_at"][m]
			print("  %3d min: verdient %8s   passiv %s/s" % [m, Fmt.number(float(row["earned"])), Fmt.number(float(row["passive"]))])
		print("\nStatistik: ", _fmt_stats(state.stats))
	return result


func _fmt_stats(stats: Dictionary) -> String:
	var parts: PackedStringArray = []
	for k: String in ["cleans", "cleans_bio", "pukes", "slips", "cigs", "pees", "poops"]:
		parts.append("%s=%d" % [k, int(stats.get(k, 0.0))])
	return ", ".join(parts)


func _print_summary(results: Array[Dictionary]) -> void:
	print("\n=== Zusammenfassung über %d Läufe (Effizienz %.0f %%) ===" % [results.size(), efficiency * 100.0])
	for key: String in ["first_upgrade", "first_worker", "phase_done"]:
		var vals: Array[float] = []
		for r in results:
			vals.append(float(r[key]))
		vals.sort()
		var shown: PackedStringArray = []
		for v in vals:
			shown.append("–" if v < 0.0 else Fmt.duration(v))
		print("  %-14s %s" % [key, ", ".join(shown)])
	print("  Ziele:  erstes Upgrade ~1 min | erster Mitarbeiter 8–12 min | Finale (phase_done) 3–4 h")


class Bot:
	## Simuliert einen normalen Spieler: putzt das lohnendste Dixi, hält gedrückt,
	## raucht bei viel Gestank, kauft das günstigste leistbare Upgrade.
	var world: World
	var eff: float
	var rng := RandomNumberGenerator.new()
	var pause: float = 3.0
	var decide: float = 0.0
	var home: int = 0
	var goal_cost: float = INF

	func _init(p_world: World, p_eff: float, seed_value: int) -> void:
		world = p_world
		eff = p_eff
		rng.seed = seed_value + 17

	func tick(delta: float) -> void:
		var p: Actor = world.player
		world.input_hold = p.task == Actor.Task.CLEAN and p.task_dixi != null
		if pause > 0.0:
			pause -= delta
			world.input_hold = false
			return
		decide -= delta
		if decide > 0.0:
			return
		decide = 0.4
		if p.stench > 55.0 and world.can_smoke():
			world.player_smoke()
		_shop()
		_drive()
		var busy: bool = p.task == Actor.Task.CLEAN and p.task_dixi != null and p.task_dixi.stage() > 0
		if busy or p.is_stunned() or p.state == Actor.State.WALKING:
			return
		# Menschliche Pausen: zwischen zwei Dixis kurz nachdenken / gucken.
		pause = rng.randf_range(0.3, 2.0) * (1.0 - eff) * 3.0
		var best := _best()
		if best != null:
			world.player_go_clean(best)
		if rng.randf() < 0.01:
			world.player_toilet(Actor.Task.PEE)

	func _best() -> Dixi:
		var best: Dixi = null
		var best_score: float = -INF
		for d in world.dixis:
			var s: int = d.stage()
			if s == 0 or d.site != home:
				continue
			var st: Dictionary = world.data.stage(s)
			var t: float = world.player.pos.distance_to(d.door_pos()) / world.mod("move_speed") \
				+ float(st["clean_time"]) / world.mod("clean_speed")
			# Menschlich: das dreckigste Dixi zuerst, bei Gleichstand das nähere.
			var score: float = s * 100.0 - t
			if score > best_score:
				best_score = score
				best = d
		return best

	## Mit dem Transporter ins neueste Gebiet fahren (dort gibt es am meisten Geld).
	func _drive() -> void:
		if world.finale_ready():
			world.finish_finale()
		var newest := 0
		for i in world.sites.size():
			if world.site_unlocked[i]:
				newest = i
		if newest != home:
			home = newest
			world.player_stop_task()
			world.state.add_stat("van_m", world.player.pos.distance_to(world.site_center(home)) / 100.0)
			world.player.pos = world.site_center(home)
			world.player.target_pos = world.player.pos
			pause = 40.0  # Fahrzeit

	func _shop() -> void:
		# Wie ein Spieler, der der "Nächstes Ziel"-Anzeige folgt: auf das Ziel sparen.
		var goal: Dictionary = world.progression.current_goal()
		var gtype := str(goal.get("type", ""))
		var goal_item: String = {"tool_tier": "tool", "mask_tier": "mask", "workers": "worker_hire",
			"worker_tool_tier": "worker_tool", "sites": "site_unlock", "dixis": "dixi_order"}.get(gtype, "")
		if gtype == "upgrade":
			goal_item = str(goal.get("key", ""))
		elif gtype == "eggs" and rng.randf() < 0.01:
			world.find_egg("sim_%d" % world.state.eggs_found.size())  # Erkunden simulieren
		if goal_item != "":
			if Shop.buy(world, goal_item):
				return
			var it := Shop.find(world, goal_item)
			if not it.is_empty() and not bool(it["maxed"]) and not bool(it["locked_phase"]):
				goal_cost = float(it["cost"])
			else:
				goal_cost = INF
		else:
			goal_cost = INF
		# Ab und zu in den anderen Gebieten Leute einstellen / Dixis bestellen (wie ein Spieler, der rumfährt).
		var keep := world.player.pos
		for si in world.sites.size():
			if not world.site_unlocked[si]:
				continue
			world.player.pos = world.site_center(si)
			_buy_cheapest()
		world.player.pos = keep

	func _buy_cheapest() -> void:
		var cheapest: Dictionary = {}
		for it in Shop.items(world):
			if bool(it["maxed"]) or bool(it["locked_phase"]) or bool(it["needs_worker"]):
				continue
			if float(it["cost"]) > goal_cost * 0.15:
				continue
			if cheapest.is_empty() or float(it["cost"]) < float(cheapest["cost"]):
				cheapest = it
		if not cheapest.is_empty() and Shop.can_buy(world, cheapest):
			Shop.buy(world, str(cheapest["id"]))
