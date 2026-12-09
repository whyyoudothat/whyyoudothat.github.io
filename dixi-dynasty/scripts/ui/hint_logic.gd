class_name HintLogic
extends RefCounted
## Kontext-Hinweis unten im Bild: sagt neuen Spielern, was gerade zu tun ist.


static func hint_for(w: World) -> String:
	var p := w.player
	match p.state:
		Actor.State.PUKING:
			return "HINT_CTX_PUKING"
		Actor.State.SLIPPING:
			return "HINT_CTX_SLIPPING"
		Actor.State.IN_DIXI:
			return "HINT_CTX_IN_DIXI"
	if p.stench > 70.0 and w.can_smoke() and p.cig_active <= 0.0:
		return "HINT_CTX_SMOKE"
	if p.task == Actor.Task.CLEAN and p.task_dixi != null:
		var at_door := p.pos.distance_to(p.task_dixi.door_pos()) < w.player_reach + 2.0
		if at_door:
			if p.task_dixi.occupant != null:
				return "HINT_CTX_OCCUPIED"
			if p.task_dixi.stage() == 0:
				return "HINT_CTX_ALREADY_CLEAN"
			if p.state != Actor.State.WORKING:
				return "HINT_CTX_HOLD"
			return ""
		return ""
	var any_dirty := false
	for d in w.dixis:
		if d.stage() > 0:
			any_dirty = true
	if any_dirty and w.state.stat("cleans") < 3:
		return "HINT_CTX_CLICK_DIXI"
	if w.state.stat("cleans") < 6 and w.state.stat("cleans_bio") < 1:
		return "HINT_CTX_DIRTIER"
	return ""
