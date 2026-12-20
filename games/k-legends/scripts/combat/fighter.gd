class_name Fighter
extends Unit
## Hero simulation: Character Controller, Movement, Combat State Machine, Attack/Skill execution,
## Defense/Evasion, Combo Framework, Cooldowns, Items and Progression.
## Pure data + logic (no scene nodes): runs headless and deterministically (rng comes from the Sim).
## All numbers come from Balance / Roster / ItemDB and are PROPOSITIONS until validated.

enum S { IDLE, MOVE, STARTUP, ACTIVE, RECOVERY, DASH, STUN, DEAD }

var hero: Dictionary = {}
var hero_id := ""
var level := 1
var is_player := false
var state: int = S.IDLE

var cdr := 0.0
var tenacity := 0.0
var regen_bonus := 0.0

var cur: Dictionary = {}
var cur_action := ""
var phase_tick := 0
var combo_idx := 0
var combo_window := 0
var move_input := Vector2.ZERO
var aim_input := Vector2.ZERO
var dash_origin := Vector2.ZERO
var dash_target := Vector2.ZERO
var ground_target := Vector2.ZERO
var prev_pos := Vector2.ZERO

var buffer := InputBuffer.new()
var cds := Cooldowns.new()
var registry := HitRegistry.new()

var kills := 0
var deaths := 0
var assists := 0
var damage_dealt := 0.0
var damage_taken := 0.0
var gold := 500
var xp := 0
var items: Array = []
var last_skill: Dictionary = {}
var action_serial := 0
var burn_acc := 0
var regen_acc := 0
var streak := 0
var assist_ids: Dictionary = {}   # attacker id -> tick of last damage (for assists)


func tenacity_value() -> float:
	return tenacity


func setup(p_id: int, p_team: int, p_hero: Dictionary, p_level: int, start: Vector2) -> void:
	id = p_id
	team = p_team
	kind = "hero"
	hero = p_hero
	hero_id = String(p_hero["id"])
	name_s = String(p_hero["name"])
	level = maxi(p_level, 1)
	radius = float(p_hero["radius"])
	pos = start
	prev_pos = start
	home = start
	facing = Vector2.RIGHT if p_team == 0 else Vector2.LEFT
	recompute_stats(true)
	hp = max_hp
	alive = true
	spawn_invuln = Balance.SPAWN_INVULN_TICKS
	state = S.IDLE


func recompute_stats(full: bool = false) -> void:
	var frac := 1.0
	if max_hp > 0.0 and not full:
		frac = hp / max_hp
	var sc := Balance.level_scale(level)
	var b := {"hp": 0.0, "atk": 0.0, "def": 0.0, "speed": 0.0, "crit": 0.0, "cdr": 0.0, "tenacity": 0.0, "regen": 0.0}
	for it_id in items:
		var it: Dictionary = ItemDB.get_item(String(it_id))
		for k in b.keys():
			b[k] += float(it.get(k, 0.0))
	max_hp = float(hero["hp"]) * sc + b["hp"]
	atk = float(hero["atk"]) * sc + b["atk"]
	defense = float(hero["def"]) * sc + b["def"]
	speed = float(hero["speed"]) + b["speed"]
	crit = clampf(float(hero["crit"]) + b["crit"], 0.0, 0.9)
	cdr = clampf(float(hero["cdr"]) + b["cdr"], 0.0, 0.4)
	tenacity = clampf(float(hero["tenacity"]) + b["tenacity"], 0.0, 0.6)
	regen_bonus = b["regen"]
	hp = max_hp if full else max_hp * frac


# ---------------------------------------------------------------- inputs
func press(action: String, tick: int) -> void:
	buffer.press(action, tick)


func set_move(v: Vector2) -> void:
	move_input = v.limit_length(1.0)


func set_aim(v: Vector2) -> void:
	aim_input = v


func _aim_dir() -> Vector2:
	if aim_input.length() > 0.1:
		return aim_input.normalized()
	if target != null and target.alive:
		return (target.pos - pos).normalized()
	return facing


func skill_def(sid: String) -> Dictionary:
	for s in hero["skills"]:
		if s["id"] == sid:
			return s
	return {}


func can_start(a: String) -> bool:
	if not alive or state == S.STUN or state == S.DEAD:
		return false
	if a == "dash":
		return cds.is_ready("dash") and (state == S.IDLE or state == S.MOVE or state == S.RECOVERY)
	if a != "attack":
		if not cds.is_ready(a) or status.has("silence"):
			return false
	if state == S.IDLE or state == S.MOVE:
		return true
	# Cancel window: a skill may interrupt the second half of a basic-attack recovery.
	if state == S.RECOVERY and cur_action == "attack" and a != "attack":
		return phase_tick >= int(cur.get("recovery", 10)) / 2
	return false


# ---------------------------------------------------------------- tick
func step(sim) -> void:
	if not alive:
		return
	prev_pos = pos
	cds.tick()
	status.tick()
	buffer.prune(sim.tick)
	if spawn_invuln > 0:
		spawn_invuln -= 1
	if iframes > 0:
		iframes -= 1
	_tick_burn(sim)
	_tick_regen()
	target = Targeting.retain_or_acquire(self, sim.enemies_of(team), _aim_dir())

	if status.has("stun") and state != S.STUN:
		state = S.STUN
		cur = {}
		cur_action = ""
		buffer.clear()
		iframes = 0
	if state == S.STUN:
		if status.has("stun"):
			anim = "stun"
			return
		state = S.IDLE

	match state:
		S.IDLE, S.MOVE:
			_free(sim)
		S.STARTUP:
			phase_tick += 1
			if phase_tick >= int(cur.get("startup", 0)):
				_enter_active(sim)
		S.ACTIVE:
			_active(sim)
		S.RECOVERY:
			_recovery(sim)
		S.DASH:
			_dash(sim)


func _free(sim) -> void:
	var a := buffer.consume_best(sim.tick, Callable(self, "can_start"))
	if a != "":
		start_action(a, sim)
		return
	if combo_window > 0:
		combo_window -= 1
	else:
		combo_idx = 0
	_move_apply(move_input, 1.0, sim, true)


func _move_apply(dir: Vector2, mult: float, sim, set_state: bool) -> void:
	var spd := speed * status.speed_mult() * mult
	if dir.length() > 0.05:
		_turn_toward(dir)
		pos = sim.resolve_move(pos, pos + dir.normalized() * dir.length() * spd * Balance.DT, radius)
		if set_state:
			state = S.MOVE
			anim = "run"
	elif set_state:
		state = S.IDLE
		anim = "idle"


func _turn_toward(dir: Vector2) -> void:
	var a := facing.angle()
	var diff := wrapf(dir.angle() - a, -PI, PI)
	var step := deg_to_rad(Balance.TURN_RATE_DEG_PER_TICK)
	facing = Vector2.from_angle(a + clampf(diff, -step, step))


# ---------------------------------------------------------------- actions
func start_action(a: String, sim) -> void:
	action_serial += 1
	registry.reset()
	cur_action = a
	phase_tick = 0
	var enemies: Array = sim.enemies_of(team)

	if a == "dash":
		cur = {"kind": "evade", "startup": 0, "active": Balance.DASH_TICKS, "recovery": 4, "power": 0.0}
		var dir := move_input if move_input.length() > 0.1 else facing
		dir = dir.normalized()
		facing = dir
		dash_origin = pos
		dash_target = sim.clamp_move(pos, pos + dir * Balance.DASH_DIST, radius)
		iframes = Balance.DASH_IFRAMES
		cds.start("dash", int(Balance.DASH_CD_S * Balance.TPS))
		state = S.DASH
		anim = "roll"
		sim.on_action(self, cur)
		return

	var spec: Dictionary
	if a == "attack":
		var b: Dictionary = hero["basic"]
		var st := combo_idx % 3
		spec = b.duplicate()
		spec["power"] = float(b["power"]) * float(b["steps"][st])
		spec["step"] = st
		spec["cur_kind"] = String(b["kind"])
		combo_idx = (combo_idx + 1) % 3
		anim = "attack%d" % st
		facing = Targeting.assist_aim(self, enemies, _aim_dir(), float(b.get("range", 2.0)))
	else:
		var own := skill_def(a)
		var cd_s := float(own.get("cd", 6.0))
		spec = own.duplicate()
		if own.get("echo", false) and not last_skill.is_empty():
			spec = last_skill.duplicate()
		else:
			last_skill = own.duplicate()
		spec["cur_kind"] = String(spec["kind"])
		spec["skill_id"] = a
		cds.start(a, int(cd_s * (1.0 - cdr) * Balance.TPS))
		anim = "skill_" + a
		var reach := float(spec.get("range", spec.get("cast_range", spec.get("dist", 4.0))))
		facing = Targeting.assist_aim(self, enemies, _aim_dir(), reach)
	cur = spec
	state = S.STARTUP
	if int(cur.get("startup", 0)) <= 0:
		_enter_active(sim)


func _kind() -> String:
	return String(cur.get("cur_kind", cur.get("kind", "arc")))


func _enter_active(sim) -> void:
	state = S.ACTIVE
	phase_tick = 0
	var k := _kind()
	match k:
		"line":
			var rng_l := float(cur.get("range", 9.0))
			sim.spawn_projectile({
				"owner": id, "team": team, "pos": pos + facing * (radius + 0.3), "dir": facing,
				"speed": float(cur.get("speed", 15.0)), "range": rng_l,
				"radius": float(cur.get("proj_radius", 0.35)), "power": float(cur.get("power", 1.0)),
				"pierce": bool(cur.get("pierce", false)), "skill": cur.duplicate(), "color": hero.get("accent", Color.WHITE),
			})
		"ground":
			var cr := float(cur.get("cast_range", 7.0))
			var best = null
			var bd := INF
			for e in sim.enemies_of(team):
				if e.alive and e.targetable():
					var d: float = pos.distance_to(e.pos)
					if d <= cr and d < bd:
						bd = d
						best = e
			ground_target = best.pos if best != null else pos + facing * cr * 0.7
			sim.on_ground_marker(self, ground_target, float(cur.get("radius", 3.0)))
		"dash":
			dash_origin = pos
			var dir := -facing if cur.get("back", false) else facing
			dash_target = sim.clamp_move(pos, pos + dir * float(cur.get("dist", 4.0)), radius)
		"buff":
			_apply_buff(sim)
	if cur.has("self_shield"):
		status.add("shield", int(float(cur.get("shield_dur", 4.0)) * Balance.TPS), float(cur["self_shield"]), id)
	sim.on_action(self, cur)
	_active_hits(sim)


func _active(sim) -> void:
	phase_tick += 1
	if _kind() == "dash":
		var t := clampf(float(phase_tick) / float(maxi(int(cur.get("active", 1)), 1)), 0.0, 1.0)
		var before := pos
		pos = sim.resolve_move(pos, dash_origin.lerp(dash_target, t), radius)
		_sweep_hits(sim, before, pos)
	else:
		_active_hits(sim)
	if phase_tick >= int(cur.get("active", 1)):
		state = S.RECOVERY
		phase_tick = 0


func _active_hits(sim) -> void:
	var k := _kind()
	if k == "line" or k == "dash" or k == "buff":
		return
	for e in sim.enemies_of(team):
		if not e.alive:
			continue
		var hit := false
		match k:
			"arc":
				hit = HitDetection.arc_hit(pos, facing, float(cur.get("range", 2.0)), float(cur.get("arc", 100.0)), e.pos, e.radius)
			"circle":
				hit = HitDetection.circle_hit(pos, float(cur.get("radius", 3.0)), e.pos, e.radius)
			"ground":
				hit = HitDetection.circle_hit(ground_target, float(cur.get("radius", 3.0)), e.pos, e.radius)
		if hit:
			_hit_unit(sim, e)


func _sweep_hits(sim, a: Vector2, b: Vector2) -> void:
	for e in sim.enemies_of(team):
		if e.alive and HitDetection.segment_circle_hit(a, b, float(cur.get("radius", 1.0)), e.pos, e.radius):
			_hit_unit(sim, e)


func _hit_unit(sim, e) -> void:
	if not e.alive or not registry.try_hit(e.id, sim.tick):
		return
	var r: Dictionary = e.receive_hit(sim, self, float(cur.get("power", 1.0)), cur)
	if not r.get("hit", false):
		return
	damage_dealt += float(r["damage"])
	if cur.has("knock"):
		e.pos = sim.resolve_move(e.pos, e.pos + (e.pos - pos).normalized() * float(cur["knock"]), e.radius)
	if cur.has("pull"):
		var to: Vector2 = pos - e.pos
		var d := maxf(to.length() - radius - e.radius, 0.0)
		e.pos = sim.resolve_move(e.pos, e.pos + to.normalized() * minf(float(cur["pull"]), d), e.radius)


func _apply_buff(sim) -> void:
	var group: Array = [self]
	if cur.has("ally_radius"):
		for u in sim.allies_of(team):
			if u != self and u.kind == "hero" and u.alive and pos.distance_to(u.pos) <= float(cur["ally_radius"]):
				group.append(u)
	for u in group:
		if cur.has("shield"):
			u.status.add("shield", int(float(cur.get("shield_dur", 4.0)) * Balance.TPS), float(cur["shield"]), id)
		if cur.has("heal_power"):
			u.heal(atk * float(cur["heal_power"]), sim)
		if cur.has("haste"):
			u.status.add("haste", int(float(cur.get("haste_dur", 3.0)) * Balance.TPS), float(cur["haste"]), id)


func _recovery(sim) -> void:
	phase_tick += 1
	var a := buffer.consume_best(sim.tick, Callable(self, "can_start"))
	if a != "":
		start_action(a, sim)
		return
	var rm := float(cur.get("recovery_move", 0.0))
	if rm > 0.0:
		_move_apply(move_input, rm, sim, false)
	if phase_tick >= int(cur.get("recovery", 10)):
		if cur_action == "attack":
			combo_window = Balance.COMBO_WINDOW_TICKS
		cur = {}
		cur_action = ""
		state = S.IDLE
		anim = "idle"


func _dash(sim) -> void:
	phase_tick += 1
	var t := clampf(float(phase_tick) / float(maxi(int(cur.get("active", 1)), 1)), 0.0, 1.0)
	pos = sim.resolve_move(pos, dash_origin.lerp(dash_target, t), radius)
	if phase_tick >= int(cur.get("active", 1)):
		state = S.RECOVERY
		phase_tick = 0


## Called by the Sim when an attack is dodged by invulnerability frames.
func on_dodged() -> void:
	if state == S.DASH and phase_tick <= Balance.PERFECT_DODGE_TICKS:
		cds.refund("dash", Balance.PERFECT_DODGE_REFUND)


# ---------------------------------------------------------------- health, items, life cycle
func heal(amount: float, sim = null) -> void:
	if not alive:
		return
	hp = minf(max_hp, hp + amount)
	if sim != null:
		sim.on_heal(self, amount)


func true_damage(sim, amount: float, src_id: int) -> void:
	var absorbed := status.absorb(amount)
	var loss := amount - absorbed
	hp -= loss
	damage_taken += loss
	last_hit_by = src_id
	if hp <= 0.0:
		die(sim, sim.unit_by_id(src_id))


func _tick_burn(sim) -> void:
	if not status.has("burn"):
		burn_acc = 0
		return
	burn_acc += 1
	if burn_acc >= 30:
		burn_acc = 0
		true_damage(sim, status.value("burn") * 0.5, status.source("burn"))


func _tick_regen() -> void:
	regen_acc += 1
	if regen_acc >= Balance.TPS:
		regen_acc = 0
		heal(max_hp * 0.005 + regen_bonus)


func buy(item_id: String) -> bool:
	var it := ItemDB.get_item(item_id)
	if it.is_empty() or items.size() >= ItemDB.SLOTS or gold < int(it["cost"]):
		return false
	if it.get("unique", false) and items.has(item_id):
		return false
	if it.get("once_per_match", false) and items.has(item_id):
		return false
	gold -= int(it["cost"])
	items.append(item_id)
	recompute_stats()
	return true


func sell(slot: int) -> bool:
	if slot < 0 or slot >= items.size():
		return false
	var it := ItemDB.get_item(String(items[slot]))
	gold += int(float(it.get("cost", 0)) * ItemDB.SELL_RATIO)
	items.remove_at(slot)
	recompute_stats()
	return true


func add_xp(amount: int) -> bool:
	xp += amount
	var leveled := false
	while level < 15 and xp >= Balance.xp_for_level(level):
		xp -= Balance.xp_for_level(level)
		level += 1
		leveled = true
	if leveled:
		recompute_stats()
	return leveled


func die(sim, killer) -> void:
	if not alive:
		return
	super.die(sim, killer)
	state = S.DEAD
	deaths += 1
	streak = 0
	cur = {}
	cur_action = ""
	buffer.clear()
	move_input = Vector2.ZERO
	anim = "dead"


func respawn(at: Vector2) -> void:
	alive = true
	hp = max_hp
	pos = at
	prev_pos = at
	state = S.IDLE
	status.clear()
	iframes = 0
	spawn_invuln = Balance.SPAWN_INVULN_TICKS
	combo_idx = 0
	combo_window = 0
	anim = "idle"
