class_name Mods
extends RefCounted
## Berechnet alle abgeleiteten Werte (Tempo, Geld-Faktor, Gestank …)
## aus Basiswerten + gekauften Upgrades.


static func compute(data: GameData, state: GameState) -> Dictionary:
	var tool: Dictionary = data.tools[clampi(state.tool_tier, 0, data.tools.size() - 1)]
	var mask: Dictionary = data.masks[clampi(state.mask_tier, 0, data.masks.size() - 1)]
	var wtool: Dictionary = data.tools[clampi(state.worker_tool_tier, 0, data.tools.size() - 1)]
	var wmask: Dictionary = data.masks[clampi(state.worker_mask_tier, 0, data.masks.size() - 1)]
	var wbase: Dictionary = data.workers.get("base", {})
	var m := {
		"reward_mult": 1.0,
		"clean_speed": float(tool.get("speed", 1.0)),
		"move_speed": data.num("player", "move_speed", 250.0),
		"stench_mult": float(mask.get("stench_mult", 1.0)),
		"slip_chance": data.num("slip", "chance", 0.5),
		"tip_per_use": 0.0,
		"cig_duration": data.num("cigarette", "duration", 30.0),
		"cig_cooldown": data.num("cigarette", "cooldown", 60.0),
		"guest_rate": float(data.location(state.location).get("guest_rate", 1.0)),
		"worker_clean_speed": float(wtool.get("speed", 1.0)) * float(wbase.get("clean_speed", 0.75)),
		"worker_stench_mult": float(wmask.get("stench_mult", 1.0)),
		"worker_move_speed": float(wbase.get("move_speed", 200.0)),
		"worker_slip_chance": float(wbase.get("slip_chance", 0.5)),
		"van_speed": 1.0,
	}
	for up: Dictionary in data.upgrades:
		var level: int = state.upgrade_level(str(up["id"]))
		if level <= 0:
			continue
		for eff: Dictionary in up.get("effects", []):
			var key: String = eff["stat"]
			var value: float = float(eff["value"])
			if not m.has(key):
				push_warning("Mods: unknown stat '%s'" % key)
				continue
			if eff.get("op", "mul") == "add":
				m[key] = float(m[key]) + value * level
			else:
				m[key] = float(m[key]) * pow(value, level)
	return m
