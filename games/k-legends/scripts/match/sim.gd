class_name Sim
extends RefCounted
## Deterministic 5v5 match core: lanes, minions, towers, jungle, bosses, economy, respawn, victory.
## No scene nodes. The view layer reads units/projectiles and drains `events`. All numbers: PROPOSITION.

const HALF := Vector2(40.0, 22.0)
const LANE_Y := [-16.0, 0.0, 16.0]
const WAVE_SECONDS := 30
const MATCH_LIMIT_SECONDS := 1200
const OBST := [Vector3(0, -8, 2.2), Vector3(0, 8, 2.2), Vector3(-14, -8, 1.6), Vector3(14, 8, 1.6), Vector3(-14, 8, 1.6), Vector3(14, -8, 1.6)]

var tick := 0
var rng := RandomNumberGenerator.new()
var units: Array = []
var heroes: Array = []
var projectiles: Array = []
var events: Array = []
var by_id: Dictionary = {}
var next_id := 1
var score := [0, 0]
var towers_down := [0, 0]
var winner := -1
var over := false
var team_buff := [{}, {}]   # team -> {atk: x, until: tick}
var camps: Array = []
var bots: Dictionary = {}   # hero id -> BotAI
var stats := {"kills": 0, "hits": 0, "dodges": 0, "projectiles": 0, "minions_killed": 0}


func seed_rng(s: int) -> void:
	rng.seed = s


# ------------------------------------------------------------------ setup
## team_picks: [[hero ids team0], [hero ids team1]]; human = hero id of the player (team 0 slot 0) or "" for all bots.
func setup(team_picks: Array, player_slot: int = 0, level0: int = 1) -> void:
	var roster: Dictionary = Roster.all()
	for t in 2:
		var sx: float = -34.0 if t == 0 else 34.0
		for i in team_picks[t].size():
			var f := Fighter.new()
			var y: float = -8.0 + i * 4.0
			f.setup(_new_id(), t, roster[team_picks[t][i]], level0, Vector2(sx + (2.0 if t == 0 else -2.0), y))
			f.is_player = (t == 0 and i == player_slot and player_slot >= 0)
			f.lane = _lane_for_role(String(f.hero["role"]), i)
			_add(f)
			heroes.append(f)
			if not f.is_player:
				bots[f.id] = BotAI.new(f)
		_build_base(t)
	_build_jungle()


func _new_id() -> int:
	next_id += 1
	return next_id - 1


func _add(u) -> void:
	units.append(u)
	by_id[u.id] = u


func _lane_for_role(role: String, i: int) -> int:
	match role:
		"Tank", "Fighter":
			return 0 if i % 2 == 0 else 2
		"Mage", "Support":
			return 1
		_:
			return 2 if i % 2 == 0 else 0


func lane_path(team: int, lane: int) -> Array:
	var y: float = LANE_Y[lane]
	var pts: Array = []
	if lane == 1:
		pts = [Vector2(-34, 0), Vector2(0, 0), Vector2(34, 0)]
	else:
		pts = [Vector2(-34, y * 0.35), Vector2(-26, y), Vector2(26, y), Vector2(34, y * 0.35)]
	if team == 1:
		pts.reverse()
	return pts


func _build_base(t: int) -> void:
	var sx: float = -1.0 if t == 0 else 1.0
	var core := Unit.new()
	core.id = _new_id(); core.team = t; core.kind = "core"; core.name_s = "Grand Écran"
	core.pos = Vector2(sx * 37.0, 0); core.home = core.pos; core.radius = 1.8
	core.max_hp = 7000.0; core.hp = 7000.0; core.defense = 40.0; core.atk = 0.0
	core.model = "core"
	_add(core)
	for lane in 3:
		var y: float = LANE_Y[lane]
		for k in 2:
			var tw := Unit.new()
			tw.id = _new_id(); tw.team = t; tw.kind = "tower"; tw.lane = lane; tw.wp_idx = k
			tw.name_s = "Tour %d-%d" % [lane, k]
			var x: float = sx * (20.0 if k == 0 else 29.0)
			tw.pos = Vector2(x, y * (1.0 if k == 0 else 0.75)); tw.home = tw.pos; tw.radius = 1.1
			tw.max_hp = 4200.0; tw.hp = 4200.0; tw.defense = 40.0; tw.atk = 85.0
			tw.atk_range = 9.0; tw.atk_period = 75; tw.ranged = true; tw.model = "tower"
			_add(tw)


func _build_jungle() -> void:
	var defs := [
		{"model": "stone_golem", "name": "Bassiste Géant", "hp": 900.0, "atk": 40.0, "gold": 70, "xp": 90, "r": 1.0, "boss": false},
		{"model": "skeleton_warrior", "name": "Danseur Fantôme", "hp": 600.0, "atk": 34.0, "gold": 45, "xp": 60, "r": 0.6, "boss": false},
		{"model": "lich", "name": "Chanteur Spectral", "hp": 520.0, "atk": 46.0, "gold": 50, "xp": 65, "r": 0.6, "boss": false},
		{"model": "basilisk_serpent", "name": "Serpent de Câble", "hp": 700.0, "atk": 38.0, "gold": 55, "xp": 70, "r": 0.8, "boss": false},
	]
	var slots := [Vector2(-12, -9.5), Vector2(-12, 9.5), Vector2(12, -9.5), Vector2(12, 9.5), Vector2(-22, -4.5), Vector2(-22, 4.5), Vector2(22, -4.5), Vector2(22, 4.5)]
	for i in slots.size():
		_spawn_camp(i, slots[i], defs[i % defs.size()])
	_spawn_camp(100, Vector2(0, -14), {"model": "chinese_dragon", "name": "Dragon des Projecteurs", "hp": 3200.0, "atk": 70.0, "gold": 150, "xp": 200, "r": 1.6, "boss": true, "buff": "atk"})
	_spawn_camp(101, Vector2(0, 14), {"model": "armored_demon_lord", "name": "Seigneur du Final", "hp": 4800.0, "atk": 95.0, "gold": 250, "xp": 320, "r": 1.7, "boss": true, "buff": "wave"})


func _spawn_camp(cid: int, p: Vector2, d: Dictionary) -> void:
	var m := Unit.new()
	m.id = _new_id(); m.team = 2; m.kind = "boss" if d["boss"] else "monster"
	m.camp_id = cid; m.name_s = d["name"]; m.model = d["model"]
	m.pos = p; m.home = p; m.radius = d["r"]
	m.max_hp = d["hp"]; m.hp = d["hp"]; m.atk = d["atk"]; m.defense = 25.0 if d["boss"] else 12.0
	m.speed = 3.2; m.atk_range = m.radius + 1.4; m.atk_period = 80; m.aggro = 4.5; m.leash = 11.0
	m.gold_value = d["gold"]; m.xp_value = d["xp"]
	m.respawn_ticks = int((150.0 if d["boss"] else 45.0) * Balance.TPS)
	if d.has("buff"):
		m.set_meta("buff", d["buff"])
	camps.append({"def": d, "pos": p, "cid": cid})
	_add(m)


# ------------------------------------------------------------------ queries used by Fighter / Unit
func enemies_of(team: int) -> Array:
	var r: Array = []
	for u in units:
		if u.alive and u.team != team and u.targetable() and _attackable(u):
			r.append(u)
	return r


func allies_of(team: int) -> Array:
	var r: Array = []
	for u in units:
		if u.alive and u.team == team:
			r.append(u)
	return r


func unit_by_id(i: int):
	return by_id.get(i, null)


func _attackable(u) -> bool:
	if u.kind == "tower" and u.wp_idx == 1:
		return _tower_alive(u.team, u.lane, 0) == false
	if u.kind == "core":
		return _tower_alive(u.team, 0, 1) == false or _tower_alive(u.team, 1, 1) == false or _tower_alive(u.team, 2, 1) == false
	return true


func _tower_alive(team: int, lane: int, k: int) -> bool:
	for u in units:
		if u.kind == "tower" and u.team == team and u.lane == lane and u.wp_idx == k:
			return u.alive
	return false


func clamp_move(from: Vector2, to: Vector2, radius: float) -> Vector2:
	var p := Vector2(clampf(to.x, -HALF.x + radius, HALF.x - radius), clampf(to.y, -HALF.y + radius, HALF.y - radius))
	for o in OBST:
		var c := Vector2(o.x, o.y)
		var d := p.distance_to(c)
		if d < o.z + radius:
			p = c + (p - c).normalized() * (o.z + radius) if d > 0.001 else from
	return p


func resolve_move(from: Vector2, to: Vector2, radius: float) -> Vector2:
	return clamp_move(from, to, radius)


func spawn_projectile(p: Dictionary) -> void:
	p["travel"] = 0.0
	p["hit"] = {}
	projectiles.append(p)
	stats["projectiles"] += 1


# ------------------------------------------------------------------ event hooks
func on_action(f, spec: Dictionary) -> void:
	events.append({"t": "action", "id": f.id, "kind": String(spec.get("kind", "")), "skill": String(spec.get("skill_id", spec.get("id", "")))})


func on_ground_marker(f, p: Vector2, r: float) -> void:
	events.append({"t": "ground", "id": f.id, "pos": p, "r": r})


func on_heal(u, amount: float) -> void:
	if amount >= 1.0:
		events.append({"t": "heal", "id": u.id, "v": amount})


func on_dodge(victim, attacker) -> void:
	stats["dodges"] += 1
	if victim is Fighter:
		victim.on_dodged()
	events.append({"t": "dodge", "id": victim.id})


func on_hit(attacker, victim, r: Dictionary) -> void:
	stats["hits"] += 1
	if victim is Fighter and attacker is Fighter:
		victim.assist_ids[attacker.id] = tick
	events.append({"t": "hit", "a": attacker.id, "v": victim.id, "d": r["damage"], "crit": r["crit"]})


func on_death(u, killer) -> void:
	events.append({"t": "death", "id": u.id, "kind": u.kind})
	var kt: int = killer.team if killer != null else (1 - u.team)
	match u.kind:
		"hero":
			stats["kills"] += 1
			if kt < 2 and kt != u.team:
				score[kt] += 1
			if killer is Fighter:
				killer.kills += 1
				killer.streak += 1
				killer.gold += 300 + 40 * mini(killer.streak, 5)
				killer.add_xp(100 + 15 * u.level)
			for h in heroes:
				if h != killer and h.team == kt and u.assist_ids.get(h.id, -99999) >= tick - 600:
					h.assists += 1; h.gold += 120
			u.respawn_left = int((4.0 + 0.8 * u.level) * Balance.TPS)
		"minion":
			stats["minions_killed"] += 1
			_reward(killer, u.gold_value, u.xp_value, u.pos)
		"monster", "boss":
			_reward(killer, u.gold_value, u.xp_value, u.pos)
			u.respawn_left = u.respawn_ticks
			if u.has_meta("buff") and kt < 2:
				if u.get_meta("buff") == "atk":
					team_buff[kt] = {"atk": 0.12, "until": tick + 180 * Balance.TPS}
				else:
					_super_wave(kt)
				events.append({"t": "announce", "text": u.name_s + " vaincu", "team": kt})
		"tower":
			towers_down[u.team] += 1
			events.append({"t": "announce", "text": "Tour détruite", "team": 1 - u.team})
			for h in heroes:
				if h.team == kt:
					h.gold += 150
		"core":
			over = true
			winner = kt
			events.append({"t": "announce", "text": "Victoire !", "team": kt})


func _reward(killer, gold: int, xp: int, at: Vector2) -> void:
	if killer is Fighter:
		killer.gold += gold
	for h in heroes:
		if h.alive and killer != null and h.team == killer.team and h.pos.distance_to(at) <= 14.0:
			h.add_xp(xp)


func _super_wave(team: int) -> void:
	for lane in 3:
		for i in 4:
			_spawn_minion(team, lane, "melee", true)


# ------------------------------------------------------------------ minions
func _spawn_minion(team: int, lane: int, type: String, boosted: bool = false) -> void:
	var path: Array = lane_path(team, lane)
	var m := Unit.new()
	m.id = _new_id(); m.team = team; m.kind = "minion"; m.lane = lane; m.wp_idx = 1
	m.name_s = "Fan %s" % type; m.model = "minion_" + type
	m.pos = path[0] + Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)); m.home = m.pos
	var grow: float = 1.0 + float(tick) / float(Balance.TPS) / 600.0
	m.radius = 0.5
	m.max_hp = (330.0 if type == "melee" else 220.0) * grow * (1.6 if boosted else 1.0)
	m.hp = m.max_hp; m.atk = (20.0 if type == "melee" else 28.0) * grow; m.defense = 8.0
	m.speed = 3.1; m.ranged = type == "ranged"; m.atk_range = 5.5 if m.ranged else 1.3
	m.atk_period = 70; m.aggro = 6.5; m.gold_value = 22; m.xp_value = 38
	_add(m)


func _spawn_wave() -> void:
	for t in 2:
		for lane in 3:
			for i in 3:
				_spawn_minion(t, lane, "melee")
			_spawn_minion(t, lane, "ranged")


# ------------------------------------------------------------------ main step
func step() -> void:
	if over:
		return
	tick += 1
	if tick == 1 or tick % (WAVE_SECONDS * Balance.TPS) == 0:
		_spawn_wave()
	for u in units.duplicate():
		match u.kind:
			"hero":
				_step_hero(u)
			"minion":
				_step_minion(u)
			"tower":
				_step_tower(u)
			"monster", "boss":
				_step_monster(u)
	_step_projectiles()
	for k in 2:
		if not team_buff[k].is_empty() and int(team_buff[k]["until"]) < tick:
			team_buff[k] = {}
	if tick % 60 == 0:
		_sweep_dead()
	if tick >= MATCH_LIMIT_SECONDS * Balance.TPS and not over:
		over = true
		winner = 0 if (score[0] + towers_down[1] * 2) >= (score[1] + towers_down[0] * 2) else 1


func _sweep_dead() -> void:
	var keep: Array = []
	for u in units:
		if u.alive or u.kind == "hero" or u.kind == "monster" or u.kind == "boss" or u.kind == "tower" or u.kind == "core":
			keep.append(u)
		else:
			by_id.erase(u.id)
	units = keep


func _step_hero(f) -> void:
	if not f.alive:
		f.respawn_left -= 1
		if f.respawn_left <= 0:
			f.respawn(Vector2(-34.0 if f.team == 0 else 34.0, f.pos.y * 0.0 + (-4.0 + (f.id % 5) * 2.0)))
			events.append({"t": "respawn", "id": f.id})
		return
	if bots.has(f.id):
		bots[f.id].think(self)
	var bonus: float = 1.0 + float(team_buff[f.team].get("atk", 0.0))
	var base_atk: float = f.atk
	f.atk = base_atk * bonus
	f.step(self)
	f.atk = base_atk
	if tick % 30 == 0:
		f.gold += 2


func _nearest_enemy(u, rng_: float, include_heroes: bool = true):
	var best = null
	var bd := rng_
	for e in units:
		if not e.alive or e.team == u.team:
			continue
		if not e.targetable() or not _attackable(e):
			continue
		if e.kind == "hero" and not include_heroes:
			continue
		var d: float = u.pos.distance_to(e.pos) - e.radius
		if d < bd:
			bd = d
			best = e
	return best


func _melee_or_shoot(u, tgt) -> void:
	if u.atk_cd > 0:
		u.atk_cd -= 1
		return
	u.atk_cd = u.atk_period
	if u.ranged:
		spawn_projectile({"owner": u.id, "team": u.team, "pos": u.pos, "dir": (tgt.pos - u.pos).normalized(), "speed": 14.0,
			"range": u.atk_range + 2.0, "radius": 0.25, "power": 1.0, "pierce": false, "skill": {}, "color": Color(1, 0.8, 0.3)})
	else:
		tgt.receive_hit(self, u, 1.0, {})


func _step_minion(m) -> void:
	if not m.alive:
		return
	m.status.tick()
	if m.atk_cd > 0:
		m.atk_cd -= 1
	if m.status.has("stun"):
		return
	var path: Array = lane_path(m.team, m.lane)
	var tgt = _nearest_enemy(m, m.aggro)
	if tgt != null:
		var d: float = m.pos.distance_to(tgt.pos) - tgt.radius
		if d <= m.atk_range:
			m.atk_cd = maxi(m.atk_cd - 1, 0)
			m.facing = (tgt.pos - m.pos).normalized()
			m.anim = "attack"
			_melee_or_shoot(m, tgt)
			return
		_walk_to(m, tgt.pos)
		return
	m.anim = "run"
	if m.wp_idx >= path.size():
		return
	var wp: Vector2 = path[m.wp_idx]
	if m.pos.distance_to(wp) < 1.0:
		m.wp_idx += 1
	else:
		_walk_to(m, wp)


func _walk_to(u, p: Vector2) -> void:
	var dir: Vector2 = p - u.pos
	if dir.length() < 0.05:
		return
	u.facing = dir.normalized()
	u.pos = resolve_move(u.pos, u.pos + u.facing * u.speed * u.status.speed_mult() * Balance.DT, u.radius)


func _step_tower(t) -> void:
	if not t.alive:
		return
	if t.atk_cd > 0:
		t.atk_cd -= 1
		return
	var tgt = _nearest_enemy(t, t.atk_range, false)
	if tgt == null:
		tgt = _nearest_enemy(t, t.atk_range, true)
	if tgt == null:
		return
	t.atk_cd = t.atk_period
	events.append({"t": "tower_shot", "id": t.id, "v": tgt.id})
	tgt.receive_hit(self, t, 1.0 if tgt.kind != "minion" else 1.6, {})


func _step_monster(m) -> void:
	if not m.alive:
		if m.respawn_left > 0:
			m.respawn_left -= 1
			if m.respawn_left == 0:
				m.alive = true; m.hp = m.max_hp; m.pos = m.home; m.status.clear(); m.aggro = 4.5
		return
	m.status.tick()
	if m.atk_cd > 0:
		m.atk_cd -= 1
	if m.status.has("stun"):
		return
	var tgt = null
	if m.target != null and m.target.alive and m.pos.distance_to(m.home) < m.leash:
		tgt = m.target
	else:
		m.target = null
		tgt = _nearest_enemy(m, m.aggro)
		if m.last_hit_by >= 0 and m.hp < m.max_hp:
			var h = unit_by_id(m.last_hit_by)
			if h != null and h.alive and m.pos.distance_to(h.pos) < m.leash:
				tgt = h
		m.target = tgt
	if tgt == null or m.pos.distance_to(m.home) >= m.leash:
		m.target = null
		if m.pos.distance_to(m.home) > 0.3:
			_walk_to(m, m.home)
			m.hp = minf(m.max_hp, m.hp + m.max_hp * 0.002)
		return
	var d: float = m.pos.distance_to(tgt.pos) - tgt.radius
	if d <= m.atk_range:
		m.facing = (tgt.pos - m.pos).normalized()
		m.anim = "attack"
		if m.atk_cd <= 0:
			m.atk_cd = m.atk_period
			tgt.receive_hit(self, m, 1.0, {})
	else:
		_walk_to(m, tgt.pos)


func _step_projectiles() -> void:
	var keep: Array = []
	for p in projectiles:
		var step_len: float = float(p["speed"]) * Balance.DT
		var a: Vector2 = p["pos"]
		var b: Vector2 = a + (p["dir"] as Vector2) * step_len
		p["travel"] += step_len
		var owner = unit_by_id(int(p["owner"]))
		var dead := false
		if DetectionHelper.blocked(a, b, OBST):
			dead = true
		else:
			for e in units:
				if not e.alive or e.team == int(p["team"]) or not e.targetable() or not _attackable(e):
					continue
				if p["hit"].has(e.id):
					continue
				if HitDetection.segment_circle_hit(a, b, float(p["radius"]), e.pos, e.radius):
					p["hit"][e.id] = true
					if owner != null:
						var r: Dictionary = e.receive_hit(self, owner, float(p["power"]), p["skill"])
						if owner is Fighter and r.get("hit", false):
							owner.damage_dealt += float(r["damage"])
					if not p["pierce"]:
						dead = true
						break
		p["pos"] = b
		if p["travel"] >= float(p["range"]):
			dead = true
		if not dead:
			keep.append(p)
	projectiles = keep


func team_hp_fraction(team: int) -> float:
	var s := 0.0
	var m := 0.0
	for h in heroes:
		if h.team == team:
			s += h.hp; m += h.max_hp
	return s / maxf(m, 1.0)


func drain_events() -> Array:
	var e := events
	events = []
	return e
