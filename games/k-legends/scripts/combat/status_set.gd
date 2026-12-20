class_name StatusSet
extends RefCounted
## Status Effects: stun, slow, haste, shield, burn, invuln. Durations are in ticks.

var fx: Dictionary = {}   # type -> {left, val, src}


func add(type: String, ticks: int, val: float = 0.0, src: int = -1) -> void:
	if ticks <= 0:
		return
	if fx.has(type):
		var e: Dictionary = fx[type]
		e["left"] = maxi(int(e["left"]), ticks)
		e["val"] = maxf(float(e["val"]), val)
		e["src"] = src
	else:
		fx[type] = {"left": ticks, "val": val, "src": src}


func has(type: String) -> bool:
	return fx.has(type)


func value(type: String) -> float:
	return float(fx[type]["val"]) if fx.has(type) else 0.0


func source(type: String) -> int:
	return int(fx[type]["src"]) if fx.has(type) else -1


func tick() -> void:
	var dead: Array = []
	for k in fx.keys():
		fx[k]["left"] = int(fx[k]["left"]) - 1
		if int(fx[k]["left"]) <= 0:
			dead.append(k)
	for k in dead:
		fx.erase(k)


func speed_mult() -> float:
	var m := 1.0
	if fx.has("slow"):
		m *= 1.0 - clampf(value("slow"), 0.0, 0.8)
	if fx.has("haste"):
		m *= 1.0 + value("haste")
	return m


## Spends shield points against `amount`; returns how much was absorbed.
func absorb(amount: float) -> float:
	if not fx.has("shield"):
		return 0.0
	var s := float(fx["shield"]["val"])
	var a := minf(s, amount)
	fx["shield"]["val"] = s - a
	if s - a <= 0.001:
		fx.erase("shield")
	return a


func clear() -> void:
	fx.clear()
