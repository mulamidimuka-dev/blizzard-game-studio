class_name UnitView
extends Node3D
## 3D presentation of one sim Unit. Heroes: Superhero rig + shared UAL1 animation library (+hair/brows on Head bone).
## Static models (monsters, some heroes): procedural motion. Structures: built from primitives.

static var _ual: AnimationLibrary = null
const ANIM_MAP := {"idle": "Idle", "run": "Jog_Fwd", "attack0": "Sword_Attack", "attack1": "Punch_Jab", "attack2": "Punch_Cross",
	"roll": "Roll", "stun": "Hit_Chest", "dead": "Death01", "dance": "Dance", "attack": "Sword_Attack"}

var u
var model_root: Node3D
var ap: AnimationPlayer
var cur_anim := ""
var bar: MeshInstance3D
var bar_mat: StandardMaterial3D
var label: Label3D
var static_model := false
var base_scale := 1.0
var t := 0.0
var team_color := Color.WHITE


static func ual_lib() -> AnimationLibrary:
	if _ual == null:
		var inst: Node = (load("res://assets/anim/UAL1_Standard.glb") as PackedScene).instantiate()
		var a: AnimationPlayer = inst.find_child("AnimationPlayer", true, false)
		_ual = a.get_animation_library("")
		for n in _ual.get_animation_list():
			var an: Animation = _ual.get_animation(n)
			if n in ["Idle", "Jog_Fwd", "Walk", "Sprint", "Dance", "Sword_Idle"]:
				an.loop_mode = Animation.LOOP_LINEAR
	return _ual


static func make(unit) -> UnitView:
	var v := UnitView.new()
	v.u = unit
	v._build()
	return v


func _mat(c: Color, emis: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.55
	if emis > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emis
	return m


func _tint(node: Node, c: Color) -> void:
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).material_override = _mat(c)


func _build() -> void:
	team_color = Color(0.2, 0.55, 1.0) if u.team == 0 else (Color(1.0, 0.25, 0.4) if u.team == 1 else Color(0.8, 0.7, 0.2))
	model_root = Node3D.new()
	add_child(model_root)
	match u.kind:
		"hero":
			_build_hero()
		"minion":
			_build_static("mannequin_woman" if u.model.ends_with("ranged") else "mannequin_man", 1.05 if u.model.ends_with("ranged") else 1.15, true)
			_tint_team(0.55)
		"monster", "boss":
			_build_static(u.model, float(u.radius) * 2.1 / 1.0 if u.kind == "monster" else 4.0, false)
		"tower":
			_build_tower()
		"core":
			_build_core()
	_make_bar()


func _tint_team(k: float) -> void:
	var c := team_color.lerp(Color.WHITE, 0.25)
	_tint(model_root, c)


func _build_hero() -> void:
	var hero: Dictionary = u.hero
	var vis: Dictionary = hero["visual"]
	var rig := String(vis["rig"])
	var skin: Color = vis["skin"]
	if rig == "static":
		_build_static(String(vis["model"]), 2.0 * float(vis["scale"]), false)
		_ring()
		return
	var body_path := "res://assets/characters/body_male.glb" if rig == "superhero_male" else "res://assets/characters/body_female.glb"
	var body: Node3D = (load(body_path) as PackedScene).instantiate()
	model_root.add_child(body)
	var sk: Skeleton3D = body.find_child("Skeleton3D", true, false)
	for mi in body.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi
		if m.name == "Eyes":
			m.material_override = _mat(Color(0.05, 0.05, 0.06))
		elif m.name == "Eyebrows":
			m.material_override = _mat(Color(0.05, 0.04, 0.04))
		else:
			m.material_override = _mat(skin)
	# outfit tint: body mesh is skin only in these GLBs, so add a coloured "stage suit" shell via vertex-less trick:
	# keep skin on head/hands is impossible without UVs, so colour the whole body with the hero colour mixed with skin.
	for mi in body.find_children("SuperHero*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).material_override = _mat(skin.lerp(hero["color"], 0.42))
	ap = AnimationPlayer.new()
	body.add_child(ap)
	ap.root_node = NodePath("..")
	ap.add_animation_library("", ual_lib())
	# hair + brows on head bone
	var hair := String(vis.get("hair", "none"))
	if sk != null and hair != "none":
		var path := "res://assets/characters/hair_%s.glb" % hair
		if ResourceLoader.exists(path):
			var ba := BoneAttachment3D.new()
			sk.add_child(ba)
			ba.bone_name = "Head"
			var h: Node3D = (load(path) as PackedScene).instantiate()
			ba.add_child(h)
			for mi in h.find_children("*", "MeshInstance3D", true, false):
				(mi as MeshInstance3D).material_override = _mat(Color(0.06, 0.045, 0.04))
	if String(vis.get("accessory", "")) == "pendant_bar" and sk != null:
		var ba2 := BoneAttachment3D.new()
		sk.add_child(ba2)
		ba2.bone_name = "neck_01" if sk.find_bone("neck_01") >= 0 else "Head"
		var bar_m := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.02, 0.09, 0.015)
		bar_m.mesh = bm
		bar_m.material_override = _mat(Color(0.9, 0.8, 0.45), 1.2)
		bar_m.position = Vector3(0, -0.12, 0.1)
		ba2.add_child(bar_m)
	base_scale = float(vis["scale"])
	model_root.scale = Vector3.ONE * base_scale
	_ring()
	play("idle")


func _ring() -> void:
	var r := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = float(u.radius) * 1.05
	tm.outer_radius = float(u.radius) * 1.25
	r.mesh = tm
	r.material_override = _mat(team_color, 1.5)
	r.position.y = 0.04
	add_child(r)


func _build_static(model: String, height: float, is_minion: bool) -> void:
	static_model = not is_minion
	var path := "res://assets/models/%s.glb" % model
	if not ResourceLoader.exists(path):
		path = "res://assets/models/mannequin_man.glb"
	var m: Node3D = (load(path) as PackedScene).instantiate()
	model_root.add_child(m)
	var bb := AABB()
	var first := true
	for c in m.find_children("*", "MeshInstance3D", true, false):
		var a: AABB = (c as MeshInstance3D).get_aabb()
		bb = a if first else bb.merge(a)
		first = false
	var h: float = maxf(bb.size.y, 0.01)
	base_scale = height / h
	model_root.scale = Vector3.ONE * base_scale
	model_root.position.y = -bb.position.y * base_scale
	if is_minion:
		ap = m.find_children("*", "AnimationPlayer", true, false)[0] if not m.find_children("*", "AnimationPlayer", true, false).is_empty() else null
		if ap != null:
			ap.play("Run")
			ap.get_animation("Run").loop_mode = Animation.LOOP_LINEAR
			ap.get_animation("Idle").loop_mode = Animation.LOOP_LINEAR


func _build_tower() -> void:
	var col := _mat(Color(0.22, 0.22, 0.3))
	var base := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.8; cm.bottom_radius = 1.1; cm.height = 3.2
	base.mesh = cm; base.material_override = col; base.position.y = 1.6
	add_child(base)
	var orb := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.55; sm.height = 1.1
	orb.mesh = sm; orb.material_override = _mat(team_color, 2.5); orb.position.y = 3.6
	add_child(orb)
	var l := OmniLight3D.new()
	l.light_color = team_color; l.omni_range = 5.0; l.light_energy = 1.2; l.position.y = 3.6
	add_child(l)


func _build_core() -> void:
	var frame := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.6, 5.0, 4.4)
	frame.mesh = bm; frame.material_override = _mat(Color(0.12, 0.12, 0.18)); frame.position.y = 2.5
	add_child(frame)
	var scr := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(3.9, 4.4)
	scr.mesh = qm; scr.material_override = _mat(team_color, 3.0)
	scr.position = Vector3(0.36 if u.team == 0 else -0.36, 2.6, 0)
	scr.rotation.y = PI / 2 if u.team == 0 else -PI / 2
	add_child(scr)


func _make_bar() -> void:
	bar = MeshInstance3D.new()
	var qm := QuadMesh.new()
	var w := 1.6 if u.kind in ["hero", "boss", "tower", "core"] else 0.9
	qm.size = Vector2(w, 0.14)
	bar.mesh = qm
	bar_mat = StandardMaterial3D.new()
	bar_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bar_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	bar_mat.albedo_color = team_color
	bar.material_override = bar_mat
	var hgt := 2.6
	match u.kind:
		"minion": hgt = 1.7
		"tower": hgt = 4.6
		"core": hgt = 5.6
		"boss": hgt = 5.2
		"monster": hgt = float(u.radius) * 2.4 + 0.6
	bar.position.y = hgt
	add_child(bar)
	if u.kind == "hero" or u.kind == "boss":
		label = Label3D.new()
		label.text = u.name_s
		label.font_size = 36
		label.pixel_size = 0.006
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.position.y = hgt + 0.3
		add_child(label)


func play(a: String) -> void:
	if ap == null or a == cur_anim:
		return
	cur_anim = a
	var n: String = ANIM_MAP.get(a, "")
	if a.begins_with("skill_"):
		n = "Spell_Simple_Shoot"
	if u.kind == "minion":
		n = "Run" if a == "run" else ("Idle" if a == "idle" else "Wave" if false else "Run")
	if n == "" or not ap.has_animation(n):
		n = "Idle" if ap.has_animation("Idle") else ""
	if n != "":
		ap.play(n, 0.12)
		if a.begins_with("attack") or a.begins_with("skill_") or a == "roll":
			ap.speed_scale = 1.6
		else:
			ap.speed_scale = 1.0


func sync(delta: float, alpha: float) -> void:
	t += delta
	visible = u.alive or u.kind == "hero"
	if not u.alive:
		if u.kind == "hero":
			play("dead")
		return
	var p: Vector2 = u.pos
	if u is Fighter:
		p = (u as Fighter).prev_pos.lerp(u.pos, alpha)
	position = Vector3(p.x, 0, p.y)
	var yaw := atan2(u.facing.x, u.facing.y)
	if u.kind in ["hero", "minion", "monster", "boss"]:
		model_root.rotation.y = lerp_angle(model_root.rotation.y, yaw, clampf(delta * 14.0, 0, 1))
	if u.kind == "hero":
		play(u.anim)
		if static_model:
			model_root.position.y = absf(sin(t * (9.0 if u.anim == "run" else 2.5))) * 0.12
	elif static_model and u.kind in ["monster", "boss"]:
		var pulse := 1.0 + sin(t * (6.0 if u.anim == "attack" else 2.0)) * 0.025
		model_root.scale = Vector3.ONE * base_scale * pulse
	if u.kind == "minion":
		play("run" if u.anim != "attack" else "idle")
	if bar_mat != null:
		var f: float = u.hp_frac()
		bar.scale.x = maxf(f, 0.001)
		bar_mat.albedo_color = Color(0.2, 0.9, 0.35).lerp(Color(0.95, 0.2, 0.2), 1.0 - f) if u.kind == "hero" else team_color
