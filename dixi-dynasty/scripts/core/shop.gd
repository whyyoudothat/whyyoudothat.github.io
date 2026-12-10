class_name Shop
extends RefCounted
## Alles Kaufbare: Werkzeug, Maske, Upgrades, Mitarbeiter + deren Ausrüstung.

const CAT_GEAR := "gear"
const CAT_UPGRADES := "upgrades"
const CAT_TEAM := "team"
const CAT_WORLD := "world"


static func phase(w: World) -> int:
	return w.highest_phase()


static func items(w: World) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	out.append(_tier_item(w, "tool", w.data.tools, w.state.tool_tier, "cost", CAT_GEAR, "tool"))
	out.append(_tier_item(w, "mask", w.data.masks, w.state.mask_tier, "cost", CAT_GEAR, "mask"))
	for up: Dictionary in w.data.upgrades:
		var id: String = up["id"]
		var level: int = w.state.upgrade_level(id)
		var max_level: int = int(up["max_level"])
		out.append({
			"id": id, "category": CAT_GEAR if id == "rubber_boots" else CAT_UPGRADES,
			"icon": str(up.get("icon", id)),
			"name": str(up["name"]), "desc": str(up["desc"]),
			"level": level, "max_level": max_level,
			"cost": float(up["base_cost"]) * pow(float(up["growth"]), level),
			"maxed": level >= max_level,
			"locked_phase": int(up.get("phase", 1)) > phase(w),
			"phase": int(up.get("phase", 1)),
			"needs_worker": false,
		})
	var hire: Dictionary = w.data.workers["hire"]
	var count: int = w.state.workers.size()
	var here: int = w.shop_site()
	var max_here: int = int(w.sites[here].get("max_workers", 1))
	var at_here: int = w.workers_at_site(here)
	out.append({
		"id": "worker_hire", "category": CAT_TEAM, "icon": "worker",
		"name": "SHOP_HIRE", "desc": "SHOP_HIRE_DESC", "site_name": str(w.sites[here]["name"]),
		"level": at_here, "max_level": max_here,
		"cost": float(hire["base_cost"]) * pow(float(hire["growth"]), count) * sqrt(w.site_reward_mult(here)),
		"maxed": at_here >= max_here, "locked_phase": false, "phase": 1, "needs_worker": false,
	})
	# Offene Welt: Dixis nachbestellen und neue Gebiete freischalten
	var n_dixi := w.site_dixi_count(here)
	out.append({
		"id": "dixi_order", "category": CAT_WORLD, "icon": "dixi",
		"name": "SHOP_DIXI_ORDER", "desc": "SHOP_DIXI_ORDER_DESC", "site_name": str(w.sites[here]["name"]),
		"level": n_dixi, "max_level": w.site_max_dixis(here),
		"cost": w.dixi_order_cost(here),
		"maxed": n_dixi >= w.site_max_dixis(here), "locked_phase": false, "phase": 1, "needs_worker": false,
	})
	var nxt := w.next_locked_site()
	if nxt >= 0:
		out.append({
			"id": "site_unlock", "category": CAT_WORLD, "icon": "map",
			"name": str(w.sites[nxt]["name"]), "desc": str(w.sites[nxt]["desc"]),
			"level": nxt, "max_level": w.sites.size(),
			"cost": float(w.sites[nxt]["unlock_cost"]),
			"maxed": false, "locked_phase": false, "phase": int(w.sites[nxt].get("phase", 1)), "needs_worker": false,
		})
	var wt := _tier_item(w, "worker_tool", w.data.tools, w.state.worker_tool_tier, "worker_cost", CAT_TEAM, "tool")
	wt["needs_worker"] = count == 0
	out.append(wt)
	var wm := _tier_item(w, "worker_mask", w.data.masks, w.state.worker_mask_tier, "worker_cost", CAT_TEAM, "mask")
	wm["needs_worker"] = count == 0
	out.append(wm)
	return out


static func _tier_item(w: World, id: String, tiers: Array, current: int, cost_key: String, cat: String, icon: String) -> Dictionary:
	var next: int = current + 1
	var maxed: bool = next >= tiers.size()
	var tier: Dictionary = tiers[mini(next, tiers.size() - 1)]
	var name_key: String = str(tier["name"])
	if id.begins_with("worker_"):
		name_key = "SHOP_" + id.to_upper()
	return {
		"id": id, "category": cat, "icon": icon + ":" + str(tier["id"]),
		"name": name_key, "desc": str(tier["desc"]), "tier_name": str(tier["name"]),
		"level": current, "max_level": tiers.size() - 1,
		"cost": float(tier[cost_key]),
		"maxed": maxed,
		"locked_phase": not maxed and int(tier.get("phase", 1)) > phase(w),
		"phase": int(tier.get("phase", 1)),
		"needs_worker": false,
	}


static func find(w: World, id: String) -> Dictionary:
	for it in items(w):
		if it["id"] == id:
			return it
	return {}


static func can_buy(w: World, it: Dictionary) -> bool:
	if it.is_empty() or bool(it["maxed"]) or bool(it["locked_phase"]) or bool(it["needs_worker"]):
		return false
	return w.state.money + 0.0001 >= float(it["cost"])


static func buy(w: World, id: String) -> bool:
	var it := find(w, id)
	if not can_buy(w, it):
		return false
	if not w.spend(float(it["cost"])):
		return false
	match id:
		"tool":
			w.state.tool_tier += 1
		"mask":
			w.state.mask_tier += 1
		"worker_tool":
			w.state.worker_tool_tier += 1
		"worker_mask":
			w.state.worker_mask_tier += 1
		"worker_hire":
			w.hire_worker()
		"dixi_order":
			w.add_dixi(w.shop_site())
		"site_unlock":
			w.unlock_site(w.next_locked_site())
		_:
			w.state.upgrades[id] = w.state.upgrade_level(id) + 1
	if id not in ["worker_hire", "dixi_order", "site_unlock"]:
		w.state.add_stat("upgrades_bought")
	w.refresh_mods()
	w.purchased.emit(id)
	return true
