class_name DamageResolver
extends RefCounted
## Damage Resolver + Defense System. Always consumes exactly one rng draw so runs stay deterministic.


static func mitigation(defense: float) -> float:
	return Balance.DEFENSE_K / (Balance.DEFENSE_K + maxf(defense, 0.0))


static func resolve(attacker, target, power: float, rng: RandomNumberGenerator) -> Dictionary:
	var raw: float = attacker.atk * power
	var crit: bool = rng.randf() < attacker.crit
	if crit:
		raw *= Balance.CRIT_MULT
	var dmg: float = maxf(Balance.MIN_DAMAGE, raw * mitigation(target.defense) * Balance.DMG_SCALE)
	var absorbed: float = target.status.absorb(dmg)
	return {"raw": raw, "damage": dmg, "absorbed": absorbed, "hp_loss": dmg - absorbed, "crit": crit}
