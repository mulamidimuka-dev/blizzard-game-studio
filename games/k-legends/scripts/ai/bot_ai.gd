class_name BotAI
extends RefCounted
## Bot controller for non-player heroes: lane push, fight, kite/retreat, skill use, shopping.
## Presses the same inputs a human would (press / set_move / set_aim) so precision systems are exercised.

var f
var think_every := 3
var skill_reach := {}
var retreat := false
var dash_cd_note := 0


func _init(fighter) -> void:
	f = fighter
	for s in f.hero["skills"]:
		skill_reach[s["id"]] = _reach(s)


func _reach(s: Dictionary) -> float:
	match String(s["kind"]):
		"arc": return float(s.get("range", 2.0))
		"circle": return float(s.get("radius", 3.0)) * 0.8
		"line": return float(s.get("range", 8.0)) * 0.85
		"ground": return float(s.get("cast_range", 7.0))
		"dash": return float(s.get("dist", 4.0)) + 1.0
	return 3.0


func think(sim) -> void:
	if (sim.tick + f.id) % think_every != 0:
		return
	_shop(sim)
	var base := Vector2(-34.0 if f.team == 0 else 34.0, 0.0)
	if f.hp_frac() < 0.28:
		retreat = true
	elif f.hp_frac() > 0.8:
		retreat = false
	if retreat:
		f.set_move((base - f.pos).normalized())
		if f.can_start("dash") and f.hp_frac() < 0.2:
			f.press("dash", sim.tick)
		return
	var tgt = Targeting.acquire(f, sim.enemies_of(f.team), f.facing, 9.0)
	if tgt != null:
		var d: float = f.pos.distance_to(tgt.pos)
		f.set_aim((tgt.pos - f.pos).normalized())
		var brange: float = float(f.hero["basic"].get("range", 2.0))
		var keep: float = brange * 0.85
		if tgt.kind == "tower" and _outnumbered(sim):
			f.set_move((base - f.pos).normalized())
			return
		if d > keep:
			f.set_move((tgt.pos - f.pos).normalized())
		elif f.hero["basic"]["kind"] == "line" and d < keep * 0.5:
			f.set_move((f.pos - tgt.pos).normalized() * 0.7)
		else:
			f.set_move(Vector2.ZERO)
		for sid in ["ult", "s2", "s1"]:
			if f.cds.is_ready(sid) and d <= float(skill_reach[sid]) and not f.status.has("silence"):
				if sid == "ult" and tgt.kind != "hero" and tgt.kind != "boss":
					continue
				f.press(sid, sim.tick)
				break
		if d <= brange + tgt.radius:
			f.press("attack", sim.tick)
		return
	f.set_aim(Vector2.ZERO)
	var path: Array = sim.lane_path(f.team, f.lane)
	var best: Vector2 = path[path.size() - 1]
	for p in path:
		if f.pos.distance_to(p) > 2.0 and (p.x - f.pos.x) * (1.0 if f.team == 0 else -1.0) > 0.0:
			best = p
			break
	f.set_move((best - f.pos).normalized())


func _outnumbered(sim) -> bool:
	var e := 0
	for h in sim.heroes:
		if h.team != f.team and h.alive and h.pos.distance_to(f.pos) < 12.0:
			e += 1
	return e >= 3


func _shop(sim) -> void:
	if f.pos.distance_to(Vector2(-34.0 if f.team == 0 else 34.0, f.pos.y)) > 6.0 or f.items.size() >= ItemDB.SLOTS:
		return
	for it_id in ItemDB.recommended(String(f.hero["role"])):
		if f.items.has(it_id):
			continue
		if f.buy(String(it_id)):
			return
