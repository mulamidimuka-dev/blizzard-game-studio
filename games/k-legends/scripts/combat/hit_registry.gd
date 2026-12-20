class_name HitRegistry
extends RefCounted
## Prevents unintended double impacts: one hit per target per action.

var hits: Dictionary = {}


func try_hit(target_id: int, tick: int, lockout: int = Balance.HIT_REGISTRY_TICKS) -> bool:
	if hits.has(target_id) and tick - int(hits[target_id]) < lockout:
		return false
	hits[target_id] = tick
	return true


func reset() -> void:
	hits.clear()
