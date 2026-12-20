class_name Unit
extends RefCounted
## Base class for every damageable thing in a match: heroes, minions, towers, monsters, bosses, cores.
## Pure simulation data (no scene nodes), so the whole match can run headless and deterministically.

var id := 0
var team := 0                 # 0 / 1 = players' teams, 2 = neutral
var kind := "minion"          # hero | minion | tower | monster | boss | core
var pos := Vector2.ZERO
var facing := Vector2.RIGHT
var radius := 0.5
var max_hp := 100.0
var hp := 100.0
var atk := 10.0
var defense := 0.0
var speed := 3.0
var crit := 0.0
var alive := true
var invulnerable := false
var spawn_invuln := 0
var iframes := 0
var status := StatusSet.new()
var target = null
var atk_range := 1.5
var atk_cd := 0
var atk_period := 60
var ranged := false
var home := Vector2.ZERO
var lane := 0
var wp_idx := 0
var model := ""
var name_s := ""
var gold_value := 20
var xp_value := 30
var anim := "idle"
var last_hit_by := -1
var aggro := 5.0
var leash := 12.0
var respawn_left := 0
var respawn_ticks := 0
var camp_id := -1
var stolen := 0.0


func hp_frac() -> float:
	return hp / maxf(max_hp, 1.0)


func targetable() -> bool:
	return alive and not invulnerable and spawn_invuln <= 0


## Common damage entry. `skill` may carry a status dict {type, dur (s), val}.
func receive_hit(sim, attacker, power: float, skill: Dictionary = {}) -> Dictionary:
	if not alive or invulnerable or spawn_invuln > 0:
		return {"hit": false}
	if iframes > 0:
		sim.on_dodge(self, attacker)
		return {"hit": false, "dodged": true}
	var r: Dictionary = DamageResolver.resolve(attacker, self, power, sim.rng)
	hp -= float(r["hp_loss"])
	last_hit_by = attacker.id
	_apply_status(skill)
	sim.on_hit(attacker, self, r)
	if hp <= 0.0:
		die(sim, attacker)
	r["hit"] = true
	return r


func _apply_status(skill: Dictionary) -> void:
	if skill.has("status"):
		var s: Dictionary = skill["status"]
		var dur: float = float(s["dur"]) * (1.0 - tenacity_value())
		status.add(String(s["type"]), int(dur * Balance.TPS), float(s.get("val", 0.0)), last_hit_by)


func tenacity_value() -> float:
	return 0.0


func apply_knock(from: Vector2, amount: float) -> void:
	var d := pos - from
	if d.length() < 0.001:
		d = Vector2.RIGHT
	pos += d.normalized() * amount


func die(sim, killer) -> void:
	if not alive:
		return
	alive = false
	hp = 0.0
	status.clear()
	sim.on_death(self, killer)
