class_name Cooldowns
extends RefCounted
## Cooldown Management, tick-exact.

var left: Dictionary = {}
var total: Dictionary = {}


func start(key: String, ticks: int) -> void:
	left[key] = maxi(ticks, 0)
	total[key] = maxi(ticks, 0)


func is_ready(key: String) -> bool:
	return int(left.get(key, 0)) <= 0


func tick() -> void:
	for k in left.keys():
		if int(left[k]) > 0:
			left[k] = int(left[k]) - 1


func fraction(key: String) -> float:
	var t := int(total.get(key, 0))
	if t <= 0:
		return 0.0
	return clampf(float(left.get(key, 0)) / float(t), 0.0, 1.0)


func refund(key: String, frac: float) -> void:
	if not left.has(key):
		return
	left[key] = maxi(0, int(left[key]) - int(float(total[key]) * frac))


func reset_all() -> void:
	for k in left.keys():
		left[k] = 0
