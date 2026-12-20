class_name Targeting
extends RefCounted
## Targeting Precision: acquisition, priority, soft lock (aim assist), leash and target retention.


## Score: lower is better. Combines distance, angular offset from the aim direction and low HP.
static func score(me, e, aim: Vector2) -> float:
	var to: Vector2 = e.pos - me.pos
	var d := to.length()
	var s := d
	if aim.length() > 0.1:
		s += rad_to_deg(absf(aim.normalized().angle_to(to))) * 0.05
	s += (e.hp / e.max_hp) * 1.5
	return s


static func acquire(me, enemies: Array, aim: Vector2, rng_range: float = Balance.ACQUIRE_RANGE):
	var best = null
	var best_s := INF
	for e in enemies:
		if not e.alive or e.team == me.team:
			continue
		if me.pos.distance_to(e.pos) > rng_range:
			continue
		var s := score(me, e, aim)
		if s < best_s:
			best_s = s
			best = e
	return best


## Keeps the current target while it stays alive and inside the leash radius; otherwise re-acquires.
static func retain_or_acquire(me, enemies: Array, aim: Vector2):
	var cur = me.target
	if cur != null and cur.alive and cur.team != me.team \
			and me.pos.distance_to(cur.pos) <= Balance.ACQUIRE_RANGE * Balance.LEASH_FACTOR:
		return cur
	return acquire(me, enemies, aim)


## Explicit target switch: next enemy by angle, clockwise or counter-clockwise from the current one.
static func switch_target(me, enemies: Array, clockwise: bool = true):
	var cands: Array = []
	for e in enemies:
		if e.alive and e.team != me.team and me.pos.distance_to(e.pos) <= Balance.ACQUIRE_RANGE:
			cands.append(e)
	if cands.is_empty():
		return null
	if me.target == null or not cands.has(me.target):
		return acquire(me, cands, Vector2.ZERO)
	cands.sort_custom(func(a, b):
		return (a.pos - me.pos).angle() < (b.pos - me.pos).angle())
	var i: int = cands.find(me.target)
	i = (i + (1 if clockwise else -1) + cands.size()) % cands.size()
	return cands[i]


## Soft lock: bend the aim direction toward the best enemy when it is inside the assist cone.
static func assist_aim(me, enemies: Array, aim: Vector2, range_limit: float) -> Vector2:
	if aim.length() < 0.01:
		aim = me.facing
	aim = aim.normalized()
	var best = null
	var best_a := Balance.AIM_ASSIST_MAX_DEG
	for e in enemies:
		if not e.alive or e.team == me.team:
			continue
		var to: Vector2 = e.pos - me.pos
		if to.length() > range_limit + e.radius:
			continue
		var a := rad_to_deg(absf(aim.angle_to(to)))
		if a < best_a:
			best_a = a
			best = e
	if best == null:
		return aim
	return (best.pos - me.pos).normalized()
