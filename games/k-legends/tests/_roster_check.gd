extends SceneTree

func _init() -> void:
	var errs: Array = []
	var all: Dictionary = Roster.all()
	var order: Array = Roster.order()
	if all.size() != 30: errs.append("count %d" % all.size())
	if order.size() != 30: errs.append("order size %d" % order.size())
	for id in order:
		if not all.has(id): errs.append("order id missing " + id)
	var roles := {}
	var kinds := ["arc", "circle", "line", "ground", "dash", "buff"]
	var req := ["id", "name", "role", "tagline", "color", "accent", "skin", "hp", "atk", "def", "speed", "radius", "crit", "cdr", "tenacity", "basic", "skills", "agency", "visual"]
	var rng := {"hp": [780, 1700], "atk": [40, 80], "def": [20, 72], "speed": [5.2, 7.2], "radius": [0.38, 0.58], "crit": [0.03, 0.25], "cdr": [0, 0.12], "tenacity": [0, 0.3]}
	var statics := []
	var agencies := {}
	var echo_n := 0
	for id in all:
		var h: Dictionary = all[id]
		for f in req:
			if not h.has(f): errs.append("%s missing %s" % [id, f])
		if h.get("id") != id: errs.append(id + " id mismatch")
		roles[h.role] = roles.get(h.role, 0) + 1
		agencies[h.agency] = agencies.get(h.agency, 0) + 1
		for k in rng:
			if h[k] < rng[k][0] or h[k] > rng[k][1]: errs.append("%s %s out of range %s" % [id, k, h[k]])
		var b: Dictionary = h.basic
		if b.kind not in ["arc", "line"]: errs.append(id + " basic kind")
		for f in ["power", "startup", "active", "recovery", "steps", "recovery_move"]:
			if not b.has(f): errs.append("%s basic %s" % [id, f])
		if b.steps.size() != 3: errs.append(id + " steps")
		var sk: Array = h.skills
		if sk.size() != 3: errs.append(id + " skills size")
		var ids := ["s1", "s2", "ult"]
		for i in sk.size():
			var s: Dictionary = sk[i]
			if s.id != ids[i]: errs.append("%s skill id %s" % [id, s.id])
			if s.kind not in kinds: errs.append("%s kind %s" % [id, s.kind])
			for f in ["name", "desc", "cd", "startup", "active", "recovery", "recovery_move"]:
				if not s.has(f): errs.append("%s %s missing %s" % [id, s.id, f])
			if s.kind != "buff" and not s.has("power"): errs.append("%s %s power" % [id, s.id])
			match s.kind:
				"arc": if not (s.has("range") and s.has("arc")): errs.append("%s %s arc fields" % [id, s.id])
				"circle": if not s.has("radius"): errs.append("%s %s radius" % [id, s.id])
				"line": if not (s.has("range") and s.has("speed") and s.has("proj_radius")): errs.append("%s %s line fields" % [id, s.id])
				"ground": if not (s.has("cast_range") and s.has("radius")): errs.append("%s %s ground fields" % [id, s.id])
				"dash": if not (s.has("dist") and s.has("radius")): errs.append("%s %s dash fields" % [id, s.id])
			if s.has("echo"): echo_n += 1
			if s.has("status") and s.status.type not in ["stun", "slow", "burn", "silence"]: errs.append(id + " status type")
			var cd: float = s.cd
			if i == 0 and (cd < 4 or cd > 9): errs.append("%s s1 cd %s" % [id, cd])
			if i == 1 and (cd < 6 or cd > 11): errs.append("%s s2 cd %s" % [id, cd])
			if i == 2 and (cd < 26 or cd > 34): errs.append("%s ult cd %s" % [id, cd])
		var v: Dictionary = h.visual
		for f in ["rig", "model", "hair", "brows", "skin", "scale", "accessory"]:
			if not v.has(f): errs.append("%s visual %s" % [id, f])
		if v.rig not in ["superhero_male", "superhero_female", "static"]: errs.append(id + " rig")
		if v.scale < 0.9 or v.scale > 1.15: errs.append("%s scale %s" % [id, v.scale])
		if v.rig == "static":
			statics.append(id)
			if not FileAccess.file_exists("res://assets/models/%s.glb" % v.model): errs.append("%s model %s" % [id, v.model])
			if v.model in ["stone_golem", "armored_demon_lord", "chinese_dragon"]: errs.append(id + " reserved model")
		elif v.model != "": errs.append(id + " model nonempty")
	for r in ["Fighter", "Mage", "Tank", "Assassin", "Support", "Marksman"]:
		if roles.get(r, 0) != 5: errs.append("role %s = %s" % [r, roles.get(r, 0)])
	if echo_n != 1: errs.append("echo count %d" % echo_n)
	print("roles ", roles, " agencies ", agencies, " statics ", statics)
	if errs.is_empty():
		print("OK")
	else:
		for e in errs: print("ERR ", e)
	quit()
