extends SceneTree
## Headless tests: precision systems + full 5v5 bot match. Prints PASS/FAIL lines and exits non-zero on failure.
var fails := 0

func ok(c: bool, name: String, info: String = "") -> void:
	print(("PASS " if c else "FAIL ") + name + ((" | " + info) if info != "" else ""))
	if not c: fails += 1

func _init() -> void:
	# --- InputBuffer
	var b := InputBuffer.new()
	b.press("attack", 10); b.press("attack", 11)
	ok(b.entries.size() == 1, "input dedupe inside 2 ticks", str(b.entries.size()))
	b.press("s1", 12)
	var got := b.consume_best(13, func(a): return true)
	ok(got == "s1", "input priority s1 over attack", got)
	b.clear(); b.press("attack", 0); b.prune(7)
	ok(b.entries.is_empty(), "input buffer expires after 6 ticks")
	# --- HitDetection
	ok(HitDetection.arc_hit(Vector2.ZERO, Vector2.RIGHT, 2.0, 90.0, Vector2(1.5, 0.2), 0.4), "arc hit in cone")
	ok(not HitDetection.arc_hit(Vector2.ZERO, Vector2.RIGHT, 2.0, 90.0, Vector2(-1.5, 0), 0.4), "arc miss behind")
	ok(HitDetection.segment_circle_hit(Vector2(0, 0), Vector2(30, 0), 0.2, Vector2(15, 0.3), 0.4), "swept projectile no tunnelling")
	# --- Damage
	var rng := RandomNumberGenerator.new(); rng.seed = 1
	var h: Dictionary = Roster.all()
	var a := Fighter.new(); a.setup(1, 0, h["dominic_d"], 1, Vector2.ZERO)
	var v := Fighter.new(); v.setup(2, 1, h["kai_bastion"], 1, Vector2(1, 0))
	a.crit = 0.0
	var r := DamageResolver.resolve(a, v, 1.0, rng)
	var expect: float = a.atk * 100.0 / (100.0 + v.defense) * Balance.DMG_SCALE
	ok(absf(r["damage"] - expect) < 0.01, "damage formula atk*100/(100+def)", "%.2f vs %.2f" % [r["damage"], expect])
	# --- Status / shield
	v.status.add("shield", 60, 50.0)
	var r2 := DamageResolver.resolve(a, v, 1.0, rng)
	ok(r2["absorbed"] > 0.0 and v.status.absorb(0.0) == 0.0, "shield absorbs first", str(r2["absorbed"]))
	# --- Match
	var sim := Sim.new(); sim.seed_rng(42)
	var order: Array = Roster.order()
	var t0: Array = [order[0], order[5], order[10], order[15], order[20]]
	var t1: Array = [order[25], order[6], order[11], order[16], order[21]]
	sim.setup([t0, t1], -1)
	ok(sim.heroes.size() == 10, "5v5 = 10 heroes", str(sim.heroes.size()))
	var t_start := Time.get_ticks_msec()
	var max_ticks := 60 * 60 * 20
	while not sim.over and sim.tick < max_ticks:
		sim.step()
		if sim.tick % 600 == 0: sim.drain_events()
	var ms := Time.get_ticks_msec() - t_start
	var secs := float(sim.tick) / 60.0
	ok(sim.tick > 3600, "match ran > 60 s of game time", "%.0f s sim in %d ms" % [secs, ms])
	ok(sim.stats["hits"] > 200, "combat produced hits", str(sim.stats))
	ok(sim.stats["kills"] > 0, "heroes killed each other", "score %s" % str(sim.score))
	ok(sim.stats["minions_killed"] > 20, "minions fought", str(sim.stats["minions_killed"]))
	var dmg := 0.0
	for hh in sim.heroes: dmg += hh.damage_dealt
	ok(dmg > 1000.0, "damage dealt by heroes", "%.0f" % dmg)
	var nan_found := false
	for u in sim.units:
		if is_nan(u.pos.x) or is_nan(u.hp): nan_found = true
	ok(not nan_found, "no NaN positions/hp")
	var in_bounds := true
	for u in sim.units:
		if absf(u.pos.x) > Sim.HALF.x + 0.01 or absf(u.pos.y) > Sim.HALF.y + 0.01: in_bounds = false
	ok(in_bounds, "all units inside arena")
	print("RESULT over=%s winner=%d tick=%d score=%s towers_down=%s" % [sim.over, sim.winner, sim.tick, str(sim.score), str(sim.towers_down)])
	# --- Determinism
	var s2 := Sim.new(); s2.seed_rng(42); s2.setup([t0, t1], -1)
	var s3 := Sim.new(); s3.seed_rng(42); s3.setup([t0, t1], -1)
	for i in 3000:
		s2.step(); s3.step()
	var same := true
	for i in s2.heroes.size():
		if s2.heroes[i].pos != s3.heroes[i].pos or s2.heroes[i].hp != s3.heroes[i].hp: same = false
	ok(same, "deterministic: same seed -> same state after 3000 ticks")
	print("TOTAL FAILS: %d" % fails)
	quit(1 if fails > 0 else 0)
