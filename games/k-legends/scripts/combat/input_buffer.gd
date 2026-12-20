class_name InputBuffer
extends RefCounted
## Input Precision: buffering, priority, simultaneous presses and anti-duplication.

const PRIORITY := {"attack": 1, "s1": 2, "s2": 3, "ult": 4, "dash": 5}

var entries: Array = []           # [{action, tick}]
var last_press: Dictionary = {}   # action -> tick of the last accepted press
var accepted := 0
var rejected_dupes := 0


func press(action: String, tick: int) -> bool:
	if not PRIORITY.has(action):
		return false
	if last_press.has(action) and tick - int(last_press[action]) < Balance.INPUT_DEDUPE_TICKS:
		rejected_dupes += 1
		return false
	last_press[action] = tick
	entries.append({"action": action, "tick": tick})
	accepted += 1
	return true


func prune(tick: int) -> void:
	var keep: Array = []
	for e in entries:
		if tick - int(e["tick"]) <= Balance.INPUT_BUFFER_TICKS:
			keep.append(e)
	entries = keep


## Returns the highest-priority buffered action that `can_start` accepts, removing every
## buffered copy of it (so one press can never fire twice). Returns "" when nothing qualifies.
func consume_best(tick: int, can_start: Callable) -> String:
	prune(tick)
	var best := ""
	var best_p := -1
	for e in entries:
		var a: String = e["action"]
		var p: int = PRIORITY[a]
		if p > best_p and can_start.call(a):
			best = a
			best_p = p
	if best != "":
		var keep: Array = []
		for e in entries:
			if e["action"] != best:
				keep.append(e)
		entries = keep
	return best


func clear() -> void:
	entries.clear()
