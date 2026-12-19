extends Node3D

const ARENA_SIZE := 36.0
const PLAYER_SPEED := 5.2
const RIVAL_SPEED := 3.25
const ATTACK_RANGE := 2.65

var player: CharacterBody3D
var rival: CharacterBody3D
var player_model: Node3D
var rival_model: Node3D
var camera: Camera3D

var player_hp := 100.0
var rival_hp := 100.0
var attack_cooldown := 0.0
var special_cooldown := 0.0
var rival_cooldown := 0.0
var transform_time := 0.0
var match_finished := false

var touch_move := Vector2.ZERO
var attack_requested := false
var special_requested := false
var transform_requested := false

var player_bar: ProgressBar
var rival_bar: ProgressBar
var result_label: Label
var rematch_button: Button
var status_label: Label


func _ready() -> void:
	_setup_input()
	_build_world()
	player = _create_fighter("XERON", Vector3(-4.0, 0.0, 0.0), true)
	rival = _create_fighter("RIVAL", Vector3(4.0, 0.0, 0.0), false)
	player_model = player.get_node("Model")
	rival_model = rival.get_node("Model")
	_build_camera()
	_build_hud()
	_refresh_hud()


func _process(delta: float) -> void:
	if player != null and rival != null:
		_update_camera(delta)
	_refresh_hud()


func _physics_process(delta: float) -> void:
	if match_finished:
		return

	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	special_cooldown = maxf(0.0, special_cooldown - delta)
	rival_cooldown = maxf(0.0, rival_cooldown - delta)

	if transform_time > 0.0:
		transform_time = maxf(0.0, transform_time - delta)
		if transform_time == 0.0:
			_set_transformation(false)

	_update_player(delta)
	_update_rival(delta)

	if attack_requested:
		attack_requested = false
		_perform_attack(player, rival, true)
	if special_requested:
		special_requested = false
		_perform_special()
	if transform_requested:
		transform_requested = false
		_perform_transformation()

	if player_hp <= 0.0:
		_finish_match(false)
	elif rival_hp <= 0.0:
		_finish_match(true)


func _setup_input() -> void:
	_bind_key("move_forward", KEY_W)
	_bind_key("move_forward", KEY_UP)
	_bind_key("move_back", KEY_S)
	_bind_key("move_back", KEY_DOWN)
	_bind_key("move_left", KEY_A)
	_bind_key("move_left", KEY_LEFT)
	_bind_key("move_right", KEY_D)
	_bind_key("move_right", KEY_RIGHT)
	_bind_key("attack", KEY_J)
	_bind_key("attack", KEY_SPACE)
	_bind_key("special", KEY_K)
	_bind_key("transform", KEY_L)


func _bind_key(action: StringName, keycode: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventKey.new()
	event.keycode = keycode
	InputMap.action_add_event(action, event)


func _build_world() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.018, 0.028, 0.045)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.42, 0.52, 0.66)
	environment.ambient_light_energy = 0.72
	world.environment = environment
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52.0, -28.0, 0.0)
	sun.light_energy = 1.25
	sun.shadow_enabled = false
	add_child(sun)

	var floor_body := StaticBody3D.new()
	floor_body.name = "ArenaFloor"
	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(ARENA_SIZE, 1.0, ARENA_SIZE)
	floor_collision.shape = floor_shape
	floor_collision.position.y = -0.55
	floor_body.add_child(floor_collision)
	add_child(floor_body)

	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(ARENA_SIZE, ARENA_SIZE)
	floor_mesh.mesh = plane
	floor_mesh.position.y = -0.06
	floor_mesh.material_override = _make_material(Color(0.12, 0.19, 0.22))
	add_child(floor_mesh)

	var ring := MeshInstance3D.new()
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 13.8
	ring_mesh.outer_radius = 14.05
	ring.mesh = ring_mesh
	ring.position.y = 0.025
	ring.material_override = _make_material(Color(0.08, 0.62, 0.66), true)
	add_child(ring)

	for index in range(16):
		var angle := TAU * float(index) / 16.0
		var pillar := MeshInstance3D.new()
		var pillar_mesh := CylinderMesh.new()
		pillar_mesh.top_radius = 0.22
		pillar_mesh.bottom_radius = 0.38
		pillar_mesh.height = 2.8
		pillar.mesh = pillar_mesh
		pillar.position = Vector3(cos(angle) * 15.5, 1.4, sin(angle) * 15.5)
		pillar.material_override = _make_material(Color(0.16, 0.22, 0.27))
		add_child(pillar)


func _create_fighter(fighter_name: String, spawn: Vector3, is_player: bool) -> CharacterBody3D:
	var body := CharacterBody3D.new()
	body.name = fighter_name
	body.position = spawn
	body.set_meta("is_player", is_player)

	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.43
	capsule.height = 2.1
	collision.shape = capsule
	collision.position.y = 1.05
	body.add_child(collision)

	var model := Node3D.new()
	model.name = "Model"
	body.add_child(model)

	var main_color := Color(0.08, 0.66, 0.72) if is_player else Color(0.72, 0.24, 0.17)
	var material := _make_material(main_color)

	var torso := CapsuleMesh.new()
	torso.radius = 0.39
	torso.height = 1.0
	_add_part(model, torso, material, Vector3(0.0, 1.22, 0.0))

	var head := SphereMesh.new()
	head.radius = 0.34
	head.height = 0.68
	_add_part(model, head, material, Vector3(0.0, 1.98, 0.0))

	var muzzle := SphereMesh.new()
	muzzle.radius = 0.17
	muzzle.height = 0.24
	_add_part(model, muzzle, material, Vector3(0.0, 1.88, -0.28))

	for side in [-1.0, 1.0]:
		var ear := CylinderMesh.new()
		ear.bottom_radius = 0.15
		ear.top_radius = 0.015
		ear.height = 0.42
		_add_part(model, ear, material, Vector3(side * 0.21, 2.34, 0.0), Vector3(0.0, 0.0, side * -8.0))

		var arm := CapsuleMesh.new()
		arm.radius = 0.14
		arm.height = 0.76
		_add_part(model, arm, material, Vector3(side * 0.52, 1.22, -0.015), Vector3(0.0, 0.0, side * -14.0))

		var leg := CapsuleMesh.new()
		leg.radius = 0.17
		leg.height = 0.82
		_add_part(model, leg, material, Vector3(side * 0.22, 0.48, 0.0))

	var tail := CapsuleMesh.new()
	tail.radius = 0.12
	tail.height = 0.8
	_add_part(model, tail, material, Vector3(0.0, 0.94, 0.43), Vector3(62.0, 0.0, 0.0))

	var aura := MeshInstance3D.new()
	var aura_mesh := TorusMesh.new()
	aura_mesh.inner_radius = 0.53
	aura_mesh.outer_radius = 0.62
	aura.mesh = aura_mesh
	aura.position.y = 0.08
	aura.material_override = _make_material(Color(0.05, 0.65, 0.72), true)
	model.add_child(aura)

	add_child(body)
	return body


func _add_part(parent: Node3D, mesh: Mesh, material: Material, local_position: Vector3, local_rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position = local_position
	part.rotation_degrees = local_rotation
	parent.add_child(part)
	return part


func _make_material(color: Color, glowing: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.68
	material.metallic = 0.12
	if glowing:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 1.4
	return material


func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "CombatCamera"
	camera.fov = 66.0
	camera.position = Vector3(0.0, 5.0, 11.0)
	add_child(camera)
	camera.current = true
	camera.look_at(Vector3(0.0, 1.0, 0.0), Vector3.UP)


func _update_camera(delta: float) -> void:
	var midpoint := (player.global_position + rival.global_position) * 0.5
	midpoint.y += 1.05
	var separation := player.global_position.distance_to(rival.global_position)
	var distance := clampf(8.5 + separation * 0.26, 8.5, 13.5)
	var desired_position := midpoint + Vector3(0.0, 4.4, distance)
	camera.global_position = camera.global_position.lerp(desired_position, clampf(delta * 3.2, 0.0, 1.0))
	camera.look_at(midpoint, Vector3.UP)


func _update_player(delta: float) -> void:
	var axis := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	axis = (axis + touch_move).limit_length(1.0)

	var forward := -camera.global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right := camera.global_transform.basis.x
	right.y = 0.0
	right = right.normalized()

	var direction := (right * axis.x + forward * -axis.y).normalized()
	_move_body(player, direction, PLAYER_SPEED * (1.12 if transform_time > 0.0 else 1.0), delta)

	if Input.is_action_just_pressed("attack"):
		attack_requested = true
	if Input.is_action_just_pressed("special"):
		special_requested = true
	if Input.is_action_just_pressed("transform"):
		transform_requested = true


func _update_rival(delta: float) -> void:
	var offset := player.global_position - rival.global_position
	offset.y = 0.0
	var distance := offset.length()
	var direction := Vector3.ZERO
	if distance > 2.15:
		direction = offset.normalized()
	else:
		rival.look_at(Vector3(player.global_position.x, rival.global_position.y, player.global_position.z), Vector3.UP)
		if rival_cooldown <= 0.0:
			_perform_attack(rival, player, false)

	_move_body(rival, direction, RIVAL_SPEED, delta)


func _move_body(body: CharacterBody3D, direction: Vector3, speed: float, delta: float) -> void:
	if direction.length_squared() > 0.0025:
		body.look_at(body.global_position + direction, Vector3.UP)
		body.velocity.x = direction.x * speed
		body.velocity.z = direction.z * speed
	else:
		body.velocity.x = move_toward(body.velocity.x, 0.0, speed * 5.0 * delta)
		body.velocity.z = move_toward(body.velocity.z, 0.0, speed * 5.0 * delta)

	if not body.is_on_floor():
		body.velocity.y -= 9.8 * delta
	elif body.velocity.y < 0.0:
		body.velocity.y = 0.0

	body.move_and_slide()


func _perform_attack(attacker: CharacterBody3D, defender: CharacterBody3D, is_player: bool) -> void:
	if is_player:
		if attack_cooldown > 0.0:
			return
		attack_cooldown = 0.48
	else:
		if rival_cooldown > 0.0:
			return
		rival_cooldown = 1.25

	var distance := attacker.global_position.distance_to(defender.global_position)
	var color := Color(0.12, 0.88, 0.96) if is_player else Color(1.0, 0.34, 0.2)
	_spawn_pulse(attacker.global_position + Vector3.UP * 1.25, color, 1.25)

	if distance <= ATTACK_RANGE:
		var damage := 12.0 if is_player else 8.0
		if is_player and transform_time > 0.0:
			damage *= 1.35
		_apply_hit(attacker, defender, damage, 3.2)


func _perform_special() -> void:
	if special_cooldown > 0.0:
		return
	special_cooldown = 5.0
	_spawn_pulse(player.global_position + Vector3.UP, Color(0.12, 0.82, 1.0), 4.5)
	if player.global_position.distance_to(rival.global_position) <= 5.4:
		_apply_hit(player, rival, 21.0, 5.0)


func _apply_hit(attacker: CharacterBody3D, defender: CharacterBody3D, damage: float, push_strength: float) -> void:
	if defender == rival:
		rival_hp = maxf(0.0, rival_hp - damage)
	else:
		player_hp = maxf(0.0, player_hp - damage)

	var push := defender.global_position - attacker.global_position
	push.y = 0.0
	if push.length_squared() < 0.001:
		push = Vector3.FORWARD
	defender.velocity += push.normalized() * push_strength + Vector3.UP * 0.65

	var tint := Color(0.12, 0.86, 0.95) if defender == rival else Color(1.0, 0.32, 0.2)
	_spawn_pulse(defender.global_position + Vector3.UP * 1.1, tint, 2.0)
	_refresh_hud()


func _perform_transformation() -> void:
	if transform_time > 0.0:
		return
	transform_time = 9.0
	_set_transformation(true)
	_spawn_pulse(player.global_position + Vector3.UP, Color(0.3, 0.95, 1.0), 3.2)


func _set_transformation(enabled: bool) -> void:
	player_model.scale = Vector3.ONE * (1.14 if enabled else 1.0)
	_set_model_glow(player_model, enabled, Color(0.18, 0.9, 1.0))


func _set_model_glow(model: Node3D, enabled: bool, tint: Color) -> void:
	for child in model.get_children():
		if child is MeshInstance3D and child.material_override is StandardMaterial3D:
			var material := (child.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
			material.emission_enabled = enabled
			if enabled:
				material.emission = tint
				material.emission_energy_multiplier = 1.8
			child.material_override = material


func _spawn_pulse(at_position: Vector3, color: Color, final_scale: float) -> void:
	var pulse := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.42
	sphere.height = 0.84
	pulse.mesh = sphere
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(color.r, color.g, color.b, 0.38)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.emission_enabled = true
	material.emission = color
	pulse.material_override = material
	pulse.global_position = at_position
	add_child(pulse)
	var tween := create_tween()
	tween.tween_property(pulse, "scale", Vector3.ONE * final_scale, 0.24)
	tween.tween_callback(pulse.queue_free)


func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 5
	add_child(canvas)

	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(root)

	var title := _make_label("BESTIAL DOMINION", Vector2(490, 12), Vector2(300, 30), 22)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(title)

	var studio := _make_label("BLIZZARD GAME STUDIO", Vector2(520, 42), Vector2(240, 18), 10)
	studio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	studio.modulate = Color(0.55, 0.72, 0.78)
	root.add_child(studio)

	root.add_child(_make_label("XERON", Vector2(28, 22), Vector2(180, 24), 18))
	root.add_child(_make_label("CHALLENGER", Vector2(1070, 22), Vector2(180, 24), 18))

	player_bar = ProgressBar.new()
	player_bar.position = Vector2(28, 52)
	player_bar.size = Vector2(330, 20)
	player_bar.max_value = 100.0
	player_bar.show_percentage = false
	root.add_child(player_bar)

	rival_bar = ProgressBar.new()
	rival_bar.position = Vector2(922, 52)
	rival_bar.size = Vector2(330, 20)
	rival_bar.max_value = 100.0
	rival_bar.show_percentage = false
	root.add_child(rival_bar)

	status_label = _make_label("1V1  •  COMBAT LAB", Vector2(520, 70), Vector2(240, 22), 12)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.modulate = Color(0.72, 0.84, 0.88)
	root.add_child(status_label)

	_add_move_button(root, "◀", Vector2(24, 590), Vector2(-1.0, 0.0))
	_add_move_button(root, "▶", Vector2(166, 590), Vector2(1.0, 0.0))
	_add_move_button(root, "▲", Vector2(95, 520), Vector2(0.0, -1.0))
	_add_move_button(root, "▼", Vector2(95, 650), Vector2(0.0, 1.0))

	_add_action_button(root, "HIT", Vector2(1090, 570), Vector2(150, 72), Callable(self, "_request_attack"))
	_add_action_button(root, "BURST", Vector2(930, 620), Vector2(140, 62), Callable(self, "_request_special"))
	_add_action_button(root, "SHIFT", Vector2(1090, 475), Vector2(150, 62), Callable(self, "_request_transform"))

	result_label = _make_label("", Vector2(390, 270), Vector2(500, 70), 34)
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_label.visible = false
	root.add_child(result_label)

	rematch_button = Button.new()
	rematch_button.text = "REMATCH"
	rematch_button.position = Vector2(540, 360)
	rematch_button.size = Vector2(200, 58)
	rematch_button.visible = false
	rematch_button.pressed.connect(_restart_match)
	root.add_child(rematch_button)


func _make_label(text_value: String, position_value: Vector2, size_value: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.text = text_value
	label.position = position_value
	label.size = size_value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(0.9, 0.96, 0.98))
	return label


func _add_move_button(root: Control, text_value: String, position_value: Vector2, axis: Vector2) -> void:
	var button := Button.new()
	button.text = text_value
	button.position = position_value
	button.size = Vector2(64, 64)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 24)
	root.add_child(button)
	button.button_down.connect(func() -> void: touch_move = axis)
	button.button_up.connect(func() -> void: touch_move = Vector2.ZERO)


func _add_action_button(root: Control, text_value: String, position_value: Vector2, size_value: Vector2, callback: Callable) -> void:
	var button := Button.new()
	button.text = text_value
	button.position = position_value
	button.size = size_value
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 18)
	root.add_child(button)
	button.pressed.connect(callback)


func _request_attack() -> void:
	attack_requested = true


func _request_special() -> void:
	special_requested = true


func _request_transform() -> void:
	transform_requested = true


func _refresh_hud() -> void:
	if player_bar != null:
		player_bar.value = player_hp
	if rival_bar != null:
		rival_bar.value = rival_hp
	if status_label != null:
		var shift_text := "SHIFT ACTIVE" if transform_time > 0.0 else "SHIFT READY"
		var burst_text := "BURST READY" if special_cooldown <= 0.0 else "BURST RECHARGING"
		status_label.text = "1V1  •  " + shift_text + "  •  " + burst_text


func _finish_match(player_won: bool) -> void:
	match_finished = true
	result_label.text = "DOMINION VICTORY" if player_won else "TRY AGAIN"
	result_label.visible = true
	rematch_button.visible = true


func _restart_match() -> void:
	player_hp = 100.0
	rival_hp = 100.0
	attack_cooldown = 0.0
	special_cooldown = 0.0
	rival_cooldown = 0.0
	transform_time = 0.0
	match_finished = false
	player.global_position = Vector3(-4.0, 0.0, 0.0)
	rival.global_position = Vector3(4.0, 0.0, 0.0)
	_set_transformation(false)
	result_label.visible = false
	rematch_button.visible = false
	_refresh_hud()
