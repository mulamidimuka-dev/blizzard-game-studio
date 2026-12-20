class_name MatchView
extends Node3D
## Runs a Sim in real time and renders it: arena, units, projectiles, floating numbers, camera, HUD, living-arena ants.

signal finished(result)

var sim: Sim
var hud: Hud
var audio: AudioHub
var views := {}
var me
var acc := 0.0
var cam: Camera3D
var proj_nodes: Array = []
var proj_mat: StandardMaterial3D
var ants: Array = []
var pops: Array = []
var shake := 0.0
var done := false
var cam_target := Vector3.ZERO


func start(picks: Array, player_hero: String, p_audio: AudioHub, seed_v: int) -> void:
	audio = p_audio
	sim = Sim.new()
	sim.seed_rng(seed_v)
	sim.setup(picks, 0)
	for h in sim.heroes:
		if h.is_player:
			me = h
	_build_world()
	hud = Hud.new()
	hud.sim = sim
	hud.me = me
	add_child(hud)
	hud.shop_buy.connect(func(id): me.buy(id); audio.play("power-up-01", 0.6))
	hud.announce("Match 5 contre 5 !")
	audio.play_music("battle1" if seed_v % 2 == 0 else "battle2")


func _build_world() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.05, 0.03, 0.12)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.55, 0.5, 0.75)
	e.ambient_light_energy = 0.9
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, 30, 0)
	sun.light_energy = 1.1
	add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Sim.HALF * 2.0 + Vector2(6, 6)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.17, 0.14, 0.3)
	ground.material_override = gm
	add_child(ground)
	# lanes
	for lane in 3:
		for t in 2:
			var path: Array = sim.lane_path(t, lane)
			for i in path.size() - 1:
				_strip(path[i], path[i + 1], Color(0.28, 0.22, 0.5))
	# obstacles as stage pillars
	for o in Sim.OBST:
		var p := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = o.z * 0.9; cm.bottom_radius = o.z; cm.height = 2.6
		p.mesh = cm
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.3, 0.25, 0.45)
		m.emission_enabled = true
		m.emission = Color(0.6, 0.3, 1.0)
		m.emission_energy_multiplier = 0.4
		p.material_override = m
		p.position = Vector3(o.x, 1.3, o.y)
		add_child(p)
	# border light posts
	for i in 12:
		var x: float = -Sim.HALF.x + 7.0 * i
		for z in [-Sim.HALF.y, Sim.HALF.y]:
			var l := OmniLight3D.new()
			l.position = Vector3(x, 2.5, z)
			l.light_color = Color(1.0, 0.4, 0.8) if i % 2 == 0 else Color(0.4, 0.8, 1.0)
			l.omni_range = 9.0
			l.light_energy = 0.6
			add_child(l)
	# living arena: ants (idea: the ants!)
	var am := StandardMaterial3D.new()
	am.albedo_color = Color(0.02, 0.02, 0.02)
	for i in 36:
		var a := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.07; sm.height = 0.14
		a.mesh = sm
		a.material_override = am
		a.position = Vector3(sim.rng.randf_range(-38, 38), 0.07, sim.rng.randf_range(-20, 20))
		add_child(a)
		ants.append({"n": a, "dir": Vector2.from_angle(sim.rng.randf() * TAU)})
	# camera
	cam = Camera3D.new()
	cam.fov = 42.0
	add_child(cam)
	proj_mat = StandardMaterial3D.new()
	proj_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	proj_mat.albedo_color = Color(1, 0.9, 0.5)
	for i in 64:
		var n := MeshInstance3D.new()
		var sm2 := SphereMesh.new()
		sm2.radius = 0.28; sm2.height = 0.56
		n.mesh = sm2
		n.material_override = proj_mat
		n.visible = false
		add_child(n)
		proj_nodes.append(n)


func _strip(a: Vector2, b: Vector2, col: Color) -> void:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	var len := a.distance_to(b)
	q.size = Vector2(len, 4.0)
	q.orientation = PlaneMesh.FACE_Y
	m.mesh = q
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	m.material_override = mat
	var mid := (a + b) * 0.5
	m.position = Vector3(mid.x, 0.02, mid.y)
	m.rotation.y = -(b - a).angle()
	add_child(m)


func _process(delta: float) -> void:
	if sim == null or done:
		return
	acc += minf(delta, 0.1)
	var steps := 0
	while acc >= Balance.DT and steps < Balance.MAX_STEPS_PER_FRAME:
		_feed_input()
		sim.step()
		acc -= Balance.DT
		steps += 1
		if sim.over:
			break
	_events()
	_sync(delta)
	if sim.over and not done:
		done = true
		await get_tree().create_timer(2.5).timeout
		finished.emit({"won": sim.winner == 0, "kills": me.kills, "deaths": me.deaths, "assists": me.assists, "score": sim.score.duplicate(),
			"time": sim.tick / Balance.TPS, "damage": int(me.damage_dealt), "level": me.level})


func _feed_input() -> void:
	if not me.alive:
		hud.consume_presses()
		return
	me.set_move(hud.move_vec)
	if hud.move_vec.length() > 0.2:
		me.set_aim(Vector2.ZERO)
	for a in hud.consume_presses():
		me.press(a, sim.tick)


func _events() -> void:
	for ev in sim.drain_events():
		match ev["t"]:
			"hit":
				var v = sim.unit_by_id(int(ev["v"]))
				if v != null and (v == me or sim.unit_by_id(int(ev["a"])) == me or v.kind == "hero"):
					_pop(v.pos, str(int(ev["d"])), Color(1, 0.85, 0.2) if ev["crit"] else Color.WHITE)
				if v == me:
					shake = 0.25
				audio.play("impact-02" if not ev["crit"] else "impact-04", 0.5)
			"death":
				if ev["kind"] == "hero":
					audio.play("glitch-06", 0.7)
					var u = sim.unit_by_id(int(ev["id"]))
					if u != null:
						hud.feed_add("%s est K.O." % u.name_s)
			"action":
				audio.play("whoosh-01" if ev["skill"] in ["", "attack"] else "whoosh-03", 0.4)
			"announce":
				hud.announce(String(ev["text"]))
				audio.play("ui-notification-04")
			"respawn":
				pass
			"dodge":
				_pop(sim.unit_by_id(int(ev["id"])).pos, "ESQUIVE", Color(0.5, 1, 1))


func _pop(p: Vector2, text: String, col: Color) -> void:
	if pops.size() > 24:
		return
	var l := Label3D.new()
	l.text = text
	l.font_size = 48
	l.pixel_size = 0.008
	l.modulate = col
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.position = Vector3(p.x + sim.rng.randf_range(-0.4, 0.4), 2.6, p.y)
	add_child(l)
	pops.append({"n": l, "t": 0.0})


func _sync(delta: float) -> void:
	var alpha := acc / Balance.DT
	for u in sim.units:
		if not views.has(u.id):
			var v := UnitView.make(u)
			add_child(v)
			views[u.id] = v
		(views[u.id] as UnitView).sync(delta, alpha)
	for id in views.keys():
		if not sim.by_id.has(id):
			(views[id] as UnitView).queue_free()
			views.erase(id)
	# projectiles
	for i in proj_nodes.size():
		var n: MeshInstance3D = proj_nodes[i]
		if i < sim.projectiles.size():
			var p: Dictionary = sim.projectiles[i]
			n.visible = true
			n.position = Vector3(p["pos"].x, 1.1, p["pos"].y)
		else:
			n.visible = false
	# floating numbers
	for p in pops:
		p["t"] += delta
		(p["n"] as Label3D).position.y += delta * 1.6
		(p["n"] as Label3D).modulate.a = clampf(1.2 - p["t"], 0, 1)
	for p in pops.filter(func(x): return x["t"] > 1.2):
		(p["n"] as Label3D).queue_free()
	pops = pops.filter(func(x): return x["t"] <= 1.2)
	# ants wander
	for a in ants:
		var n: MeshInstance3D = a["n"]
		if sim.rng.randf() < 0.02:
			a["dir"] = Vector2.from_angle(sim.rng.randf() * TAU)
		n.position += Vector3(a["dir"].x, 0, a["dir"].y) * delta * 0.35
		n.position.x = clampf(n.position.x, -38, 38)
		n.position.z = clampf(n.position.z, -20, 20)
	# camera follows the player (isometric)
	var tp := Vector3(me.pos.x, 0, me.pos.y)
	cam_target = cam_target.lerp(tp, clampf(delta * 6.0, 0, 1))
	shake = maxf(shake - delta, 0.0)
	var off := Vector3(sim.rng.randf_range(-1, 1), 0, sim.rng.randf_range(-1, 1)) * shake * 0.4
	cam.position = cam_target + Vector3(0, 12.5, 8.5) + off
	cam.look_at(cam_target + off, Vector3.UP)
