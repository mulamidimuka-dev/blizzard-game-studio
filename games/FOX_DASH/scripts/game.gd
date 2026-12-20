extends Node3D

const LANES := [-2.35, 0.0, 2.35]
const SEGMENT_LENGTH := 32.0
const SEGMENT_COUNT := 7
const BIOME_NAMES := ["VERDANT CANOPY", "MOONLIT RUINS", "ASTRAL FRONTIER", "EMBERWILD"]
const TRACK_COLORS := [
	Color(0.075, 0.19, 0.16),
	Color(0.12, 0.15, 0.22),
	Color(0.055, 0.13, 0.19),
	Color(0.22, 0.105, 0.075)
]
const SKY_COLORS := [
	Color(0.055, 0.16, 0.19),
	Color(0.075, 0.09, 0.17),
	Color(0.025, 0.075, 0.15),
	Color(0.22, 0.075, 0.045)
]
const CHARACTER_ROSTER := [
	{"id":"ember", "name":"EMBER", "title":"THE FOREST FOX", "cost":0, "perk":"A little extra value from every coin.", "color":Color(0.96,0.39,0.12)},
	{"id":"nox", "name":"NOX", "title":"THE SHADE RUNNER", "cost":350, "perk":"Longer magnet duration.", "color":Color(0.20,0.18,0.38)},
	{"id":"ziri", "name":"ZIRI", "title":"THE STARBOUND", "cost":500, "perk":"Starts each run with a short magnet.", "color":Color(0.10,0.72,0.76)},
	{"id":"volt", "name":"VOLT", "title":"THE SPARK UNIT", "cost":700, "perk":"One free shield charge per run.", "color":Color(0.62,0.72,0.79)},
	{"id":"moss", "name":"MOSS", "title":"THE WILDHEART", "cost":900, "perk":"Slightly higher jump arc.", "color":Color(0.30,0.62,0.27)},
	{"id":"cinder", "name":"CINDER", "title":"THE ASH DRAKE", "cost":1200, "perk":"Longer burst power-up.", "color":Color(0.82,0.20,0.12)}
]

var rng := RandomNumberGenerator.new()
var world_environment: WorldEnvironment
var player: Node3D
var player_model: Node3D
var camera: Camera3D
var segments: Array[Node3D] = []
var obstacles: Array[Node3D] = []
var pickups: Array[Node3D] = []
var leg_pivots: Array[Node3D] = []
var arm_pivots: Array[Node3D] = []
var tail_pivot: Node3D

var state := "menu"
var lane_index := 1
var player_speed := 8.0
var distance_run := 0.0
var run_coins := 0
var run_score := 0
var wallet_coins := 0
var best_score := 0
var best_distance := 0
var total_coins_collected := 0
var total_distance := 0
var total_dodges := 0
var unlocked_characters: Array = ["ember"]
var selected_character := "ember"
var claimed_missions: Array = []

var jump_velocity := 0.0
var sliding_time := 0.0
var magnet_time := 0.0
var boost_time := 0.0
var shield_charges := 0
var current_biome := -1
var segment_counter := 0
var anim_clock := 0.0
var autosave_clock := 0.0
var touch_origin := Vector2.ZERO

var canvas: CanvasLayer
var ui_root: Control
var hud: Control
var action_bar: Control
var menu_center: CenterContainer
var menu_panel: PanelContainer
var menu_box: VBoxContainer
var score_label: Label
var coin_label: Label
var power_label: Label
var biome_label: Label
var menu_note := ""


func _ready() -> void:
	rng.randomize()
	_load_save()
	_build_world()
	_build_runner()
	_build_camera()
	_build_ui()
	_reset_track()
	_show_menu()


func _process(delta: float) -> void:
	if state == "running":
		anim_clock += delta
		autosave_clock += delta
		if autosave_clock >= 5.0:
			autosave_clock = 0.0
			_save_game()
		_animate_runner()
		_update_camera(delta)
		_update_pickups(delta)
		_update_obstacles(delta)
		_refresh_hud()
	elif player != null and camera != null:
		_update_camera(delta)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_game()
		if state == "running":
			_pause_run()


func _physics_process(delta: float) -> void:
	if state != "running" or player == null:
		return

	if Input.is_action_just_pressed("ui_left"):
		_change_lane(-1)
	if Input.is_action_just_pressed("ui_right"):
		_change_lane(1)
	if Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("ui_accept"):
		_jump()
	if Input.is_action_just_pressed("ui_down"):
		_slide()

	var character := _character_data(selected_character)
	var jump_bonus := 1.12 if selected_character == "moss" else 1.0
	if jump_velocity != 0.0 or player.position.y > 0.0:
		player.position.y += jump_velocity * delta
		jump_velocity -= 22.0 * jump_bonus * delta
		if player.position.y <= 0.0:
			player.position.y = 0.0
			jump_velocity = 0.0

	sliding_time = maxf(0.0, sliding_time - delta)
	magnet_time = maxf(0.0, magnet_time - delta)
	boost_time = maxf(0.0, boost_time - delta)

	var base_speed := minf(14.2, 8.0 + distance_run / 850.0)
	player_speed = base_speed + (4.0 if boost_time > 0.0 else 0.0)
	player.position.x = move_toward(player.position.x, LANES[lane_index], delta * 15.0)
	player.position.z -= player_speed * delta
	distance_run += player_speed * delta
	run_score = int(distance_run * 2.0) + run_coins * 25

	_update_track()
	_check_obstacle_collisions()
	if state != "running":
		return

	if int(distance_run / 900.0) % 4 != current_biome:
		_apply_biome(int(distance_run / 900.0) % 4)


func _input(event: InputEvent) -> void:
	if state != "running":
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_A, KEY_LEFT:
				_change_lane(-1)
			KEY_D, KEY_RIGHT:
				_change_lane(1)
			KEY_W, KEY_UP, KEY_SPACE:
				_jump()
			KEY_S, KEY_DOWN:
				_slide()
			KEY_ESCAPE:
				_pause_run()
	if event is InputEventScreenTouch:
		if event.pressed:
			touch_origin = event.position
		else:
			var swipe: Vector2 = event.position - touch_origin
			if swipe.length() > 38.0:
				if absf(swipe.x) > absf(swipe.y):
					_change_lane(1 if swipe.x > 0.0 else -1)
				elif swipe.y < 0.0:
					_jump()
				else:
					_slide()


func _build_world() -> void:
	world_environment = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = SKY_COLORS[0]
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.64, 0.76, 0.72)
	env.ambient_light_energy = 0.82
	world_environment.environment = env
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sun.light_energy = 1.25
	sun.shadow_enabled = false
	add_child(sun)


func _build_runner() -> void:
	player = Node3D.new()
	player.name = "Runner"
	add_child(player)
	player_model = _create_character_model(selected_character)
	player_model.position.y = 0.22
	player.add_child(player_model)


func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "FollowCamera"
	camera.current = true
	camera.fov = 68.0
	camera.position = Vector3(0.0, 5.2, 9.5)
	add_child(camera)
	camera.look_at(Vector3(0.0, 1.0, -7.0), Vector3.UP)


func _update_camera(delta: float) -> void:
	if player == null:
		return
	var target := player.global_position + Vector3(0.0, 5.0, 9.4)
	camera.global_position = camera.global_position.lerp(target, minf(1.0, delta * 4.5))
	camera.look_at(player.global_position + Vector3(0.0, 1.1, -7.5), Vector3.UP)


func _reset_track() -> void:
	obstacles.clear()
	pickups.clear()
	for segment in segments:
		if is_instance_valid(segment):
			segment.queue_free()
	segments.clear()
	for i in range(SEGMENT_COUNT):
		var segment := Node3D.new()
		segment.name = "TrackSegment_%02d" % i
		segment.position.z = -float(i) * SEGMENT_LENGTH
		add_child(segment)
		segments.append(segment)
		_populate_segment(segment)
	segment_counter = SEGMENT_COUNT


func _populate_segment(segment: Node3D) -> void:
	var ground := MeshInstance3D.new()
	ground.name = "Ground"
	var plane := PlaneMesh.new()
	plane.size = Vector2(8.6, SEGMENT_LENGTH)
	ground.mesh = plane
	ground.position.z = -SEGMENT_LENGTH * 0.5
	ground.material_override = _material(TRACK_COLORS[maxi(0, current_biome)], false)
	segment.add_child(ground)

	for x in [-4.28, 4.28]:
		var rail := MeshInstance3D.new()
		var rail_mesh := BoxMesh.new()
		rail_mesh.size = Vector3(0.16, 0.32, SEGMENT_LENGTH)
		rail.mesh = rail_mesh
		rail.position = Vector3(x, 0.13, -SEGMENT_LENGTH * 0.5)
		rail.material_override = _material(Color(0.20, 0.38, 0.32), true)
		segment.add_child(rail)

	for lane_mark in [-1.18, 1.18]:
		var line := MeshInstance3D.new()
		var line_mesh := BoxMesh.new()
		line_mesh.size = Vector3(0.035, 0.018, SEGMENT_LENGTH - 0.4)
		line.mesh = line_mesh
		line.position = Vector3(lane_mark, 0.018, -SEGMENT_LENGTH * 0.5)
		line.material_override = _material(Color(0.42, 0.59, 0.48), false)
		segment.add_child(line)

	for i in range(7):
		var side := -1.0 if i % 2 == 0 else 1.0
		var z := -rng.randf_range(2.0, SEGMENT_LENGTH - 2.0)
		var x := side * rng.randf_range(5.0, 8.0)
		if current_biome == 2:
			_create_crystal(segment, Vector3(x, 0.0, z), rng.randf_range(0.7, 1.4))
		elif current_biome == 1:
			_create_ruin(segment, Vector3(x, 0.0, z))
		elif current_biome == 3:
			_create_ember_tree(segment, Vector3(x, 0.0, z))
		else:
			_create_tree(segment, Vector3(x, 0.0, z), rng.randf_range(0.8, 1.3))

	var first_lane := rng.randi_range(0, 2)
	var second_lane := (first_lane + rng.randi_range(1, 2)) % 3
	_spawn_obstacle(segment, first_lane, -rng.randf_range(10.0, 14.0), _random_obstacle_kind())
	_spawn_obstacle(segment, second_lane, -rng.randf_range(22.0, 27.0), _random_obstacle_kind())

	var coin_lane := (first_lane + 1) % 3
	for i in range(5):
		_spawn_pickup(segment, coin_lane, -5.0 - float(i) * 1.15, "coin")

	if segment_counter % 3 == 0:
		var power_lane := rng.randi_range(0, 2)
		var power_kind: String = ["magnet", "shield", "boost"][rng.randi_range(0, 2)]
		_spawn_pickup(segment, power_lane, -18.0, power_kind)


func _random_obstacle_kind() -> String:
	return ["jump", "slide", "dodge"][rng.randi_range(0, 2)]


func _update_track() -> void:
	var farthest_z := 0.0
	for segment in segments:
		farthest_z = minf(farthest_z, segment.position.z)
	for segment in segments:
		if segment.position.z > player.position.z + SEGMENT_LENGTH:
			for obstacle in obstacles.duplicate():
				if is_instance_valid(obstacle) and obstacle.get_parent() == segment:
					obstacles.erase(obstacle)
			for pickup in pickups.duplicate():
				if is_instance_valid(pickup) and pickup.get_parent() == segment:
					pickups.erase(pickup)
			for child in segment.get_children():
				child.queue_free()
			segment.position.z = farthest_z - SEGMENT_LENGTH
			farthest_z = segment.position.z
			segment_counter += 1
			_populate_segment(segment)


func _spawn_obstacle(parent: Node3D, lane: int, z: float, kind: String) -> void:
	var obstacle := Node3D.new()
	obstacle.name = "Hazard_" + kind
	obstacle.position = Vector3(LANES[lane], 0.0, z)
	obstacle.set_meta("lane", lane)
	obstacle.set_meta("kind", kind)
	obstacle.set_meta("triggered", false)
	parent.add_child(obstacle)
	var brown := Color(0.34, 0.19, 0.10)
	var thorn := Color(0.16, 0.31, 0.19)
	if kind == "jump":
		var log_mesh := CylinderMesh.new()
		log_mesh.top_radius = 0.30
		log_mesh.bottom_radius = 0.30
		log_mesh.height = 2.05
		_add_mesh(obstacle, log_mesh, _material(brown), Vector3(0.0, 0.34, 0.0), Vector3.ONE, Vector3(0.0, 0.0, 90.0))
		for side in [-0.65, 0.65]:
			_add_sphere(obstacle, thorn, Vector3(side, 0.55, 0.0), Vector3(0.30, 0.30, 0.30), true)
	elif kind == "slide":
		for side in [-0.83, 0.83]:
			var post := CylinderMesh.new()
			post.top_radius = 0.11
			post.bottom_radius = 0.15
			post.height = 2.0
			_add_mesh(obstacle, post, _material(Color(0.36,0.43,0.34)), Vector3(side, 1.0, 0.0))
		var beam := BoxMesh.new()
		beam.size = Vector3(1.95, 0.28, 0.42)
		_add_mesh(obstacle, beam, _material(Color(0.72,0.42,0.17), true), Vector3(0.0, 2.0, 0.0))
	else:
		for i in range(4):
			var rock := SphereMesh.new()
			rock.radius = 0.48
			rock.height = 0.9
			var px := -0.48 + float(i % 2) * 0.92
			var pz := -0.20 + float(i / 2) * 0.42
			_add_mesh(obstacle, rock, _material(Color(0.17,0.27,0.25)), Vector3(px, 0.42, pz), Vector3(1.0, 1.0 + float(i % 2) * 0.35, 1.0))
	obstacles.append(obstacle)


func _spawn_pickup(parent: Node3D, lane: int, z: float, kind: String) -> void:
	var pickup := Node3D.new()
	pickup.name = "Pickup_" + kind
	pickup.position = Vector3(LANES[lane], 1.15 if kind == "coin" else 1.45, z)
	pickup.set_meta("lane", lane)
	pickup.set_meta("kind", kind)
	parent.add_child(pickup)
	if kind == "coin":
		var ring := TorusMesh.new()
		ring.inner_radius = 0.18
		ring.outer_radius = 0.28
		_add_mesh(pickup, ring, _material(Color(1.0,0.72,0.13), true), Vector3.ZERO, Vector3.ONE, Vector3(90.0,0.0,0.0))
	else:
		var orb := SphereMesh.new()
		orb.radius = 0.30
		orb.height = 0.62
		var color := Color(0.12,0.78,0.95) if kind == "magnet" else (Color(0.34,0.90,0.55) if kind == "shield" else Color(1.0,0.38,0.12))
		_add_mesh(pickup, orb, _material(color, true), Vector3.ZERO)
		var halo := TorusMesh.new()
		halo.inner_radius = 0.36
		halo.outer_radius = 0.42
		_add_mesh(pickup, halo, _material(color, true), Vector3.ZERO, Vector3.ONE, Vector3(90.0,0.0,0.0))
	pickups.append(pickup)


func _update_obstacles(delta: float) -> void:
	for obstacle in obstacles.duplicate():
		if not is_instance_valid(obstacle):
			obstacles.erase(obstacle)
			continue
		obstacle.rotate_y(delta * 0.18)
		if not obstacle.get_meta("triggered", false) and player.position.z < obstacle.global_position.z - 0.8:
			obstacle.set_meta("triggered", true)
			total_dodges += 1
		if player.position.z < obstacle.global_position.z - 3.0:
			obstacles.erase(obstacle)
			obstacle.queue_free()


func _check_obstacle_collisions() -> void:
	for obstacle in obstacles:
		if not is_instance_valid(obstacle) or obstacle.get_meta("triggered", false):
			continue
		if absf(player.position.z - obstacle.global_position.z) > 0.52:
			continue
		if int(obstacle.get_meta("lane", -1)) != lane_index:
			continue
		var kind: String = obstacle.get_meta("kind", "dodge")
		var cleared := (kind == "jump" and player.position.y > 0.58) or (kind == "slide" and sliding_time > 0.12)
		obstacle.set_meta("triggered", true)
		if not cleared:
			if shield_charges > 0 or boost_time > 0.0:
				shield_charges = maxi(0, shield_charges - 1)
			else:
				_game_over()
				return


func _update_pickups(delta: float) -> void:
	for pickup in pickups.duplicate():
		if not is_instance_valid(pickup):
			pickups.erase(pickup)
			continue
		pickup.rotate_y(delta * 1.7)
		pickup.rotate_z(delta * 0.35)
		var dz := absf(player.position.z - pickup.global_position.z)
		var same_lane := int(pickup.get_meta("lane", -1)) == lane_index
		var magnet_pull := magnet_time > 0.0 and dz < 7.0
		if dz < 0.88 and (same_lane or magnet_pull):
			_collect_pickup(pickup)
			pickups.erase(pickup)
			pickup.queue_free()
		elif player.position.z < pickup.global_position.z - 2.0:
			pickups.erase(pickup)
			pickup.queue_free()


func _collect_pickup(pickup: Node3D) -> void:
	var kind: String = pickup.get_meta("kind", "coin")
	if kind == "coin":
		var bonus := 2 if selected_character == "ember" else 1
		run_coins += bonus
		wallet_coins += bonus
		total_coins_collected += bonus
	else:
		match kind:
			"magnet":
				magnet_time = 14.0 if selected_character == "nox" else (8.0 if selected_character == "ziri" else 10.0)
			"shield":
				shield_charges = 1
			"boost":
				boost_time = 9.0 if selected_character == "cinder" else 6.0


func _hit_obstacle() -> void:
	if shield_charges > 0:
		shield_charges -= 1
		return
	if boost_time > 0.0:
		return
	_game_over()


func _change_lane(direction: int) -> void:
	if state != "running":
		return
	lane_index = clampi(lane_index + direction, 0, 2)


func _jump() -> void:
	if state == "running" and player.position.y <= 0.02 and sliding_time <= 0.0:
		jump_velocity = 8.3


func _slide() -> void:
	if state == "running" and player.position.y <= 0.02:
		sliding_time = 0.78


func _animate_runner() -> void:
	if player_model == null:
		return
	var stride := sin(anim_clock * 14.0) * 0.52
	for i in range(leg_pivots.size()):
		leg_pivots[i].rotation.x = stride * (1.0 if i % 2 == 0 else -1.0)
	for i in range(arm_pivots.size()):
		arm_pivots[i].rotation.x = -stride * (1.0 if i % 2 == 0 else -1.0)
	if tail_pivot != null:
		tail_pivot.rotation.z = sin(anim_clock * 5.0) * 0.18
	player_model.scale.y = 0.55 if sliding_time > 0.0 else 1.0
	player_model.position.y = 0.22 + (sin(anim_clock * 14.0) * 0.035 if player.position.y <= 0.02 else 0.0)


func _apply_biome(index: int) -> void:
	current_biome = index
	world_environment.environment.background_color = SKY_COLORS[index]
	for segment in segments:
		var ground := segment.get_node_or_null("Ground") as MeshInstance3D
		if ground != null:
			ground.material_override = _material(TRACK_COLORS[index])
	biome_label.text = BIOME_NAMES[index]


func _create_tree(parent: Node3D, pos: Vector3, size: float) -> void:
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.16 * size
	trunk.bottom_radius = 0.30 * size
	trunk.height = 2.1 * size
	_add_mesh(parent, trunk, _material(Color(0.25,0.16,0.10)), pos + Vector3(0.0,1.0*size,0.0))
	for i in range(3):
		var crown := SphereMesh.new()
		crown.radius = 0.95 * size
		crown.height = 1.45 * size
		var color := Color(0.12,0.38,0.24) if i % 2 == 0 else Color(0.18,0.48,0.29)
		_add_mesh(parent, crown, _material(color), pos + Vector3(0.0,(1.9 + float(i)*0.45)*size,0.0), Vector3(1.0,0.9,1.0))
	var glow := SphereMesh.new()
	glow.radius = 0.12
	glow.height = 0.24
	_add_mesh(parent, glow, _material(Color(0.55,0.88,0.47), true), pos + Vector3(0.62,2.5*size,0.1))


func _create_crystal(parent: Node3D, pos: Vector3, size: float) -> void:
	var crystal := PrismMesh.new()
	crystal.size = Vector3(0.75*size,2.2*size,0.75*size)
	_add_mesh(parent, crystal, _material(Color(0.16,0.63,0.84), true), pos + Vector3(0.0,1.0*size,0.0), Vector3.ONE, Vector3(0.0,0.0,rng.randf_range(-12.0,12.0)))
	var shard := PrismMesh.new()
	shard.size = Vector3(0.42*size,1.25*size,0.42*size)
	_add_mesh(parent, shard, _material(Color(0.42,0.82,0.94), true), pos + Vector3(0.5,0.58*size,0.12), Vector3.ONE, Vector3(0.0,0.0,18.0))


func _create_ruin(parent: Node3D, pos: Vector3) -> void:
	var pillar := CylinderMesh.new()
	pillar.top_radius = 0.28
	pillar.bottom_radius = 0.42
	pillar.height = 2.5
	_add_mesh(parent, pillar, _material(Color(0.34,0.36,0.42)), pos + Vector3(0.0,1.2,0.0))
	var cap := TorusMesh.new()
	cap.inner_radius = 0.33
	cap.outer_radius = 0.45
	_add_mesh(parent, cap, _material(Color(0.22,0.65,0.68), true), pos + Vector3(0.0,2.35,0.0))


func _create_ember_tree(parent: Node3D, pos: Vector3) -> void:
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.18
	trunk.bottom_radius = 0.34
	trunk.height = 2.4
	_add_mesh(parent, trunk, _material(Color(0.22,0.11,0.09)), pos + Vector3(0.0,1.1,0.0))
	for i in range(3):
		var flame := SphereMesh.new()
		flame.radius = 0.72 - float(i)*0.1
		flame.height = 1.35
		_add_mesh(parent, flame, _material(Color(0.80,0.22,0.08) if i%2==0 else Color(1.0,0.43,0.08), true), pos + Vector3(0.0,2.0+float(i)*0.4,0.0), Vector3(0.9,1.0,0.9))


func _create_character_model(character_id: String) -> Node3D:
	leg_pivots.clear()
	arm_pivots.clear()
	tail_pivot = null
	var data := _character_data(character_id)
	var primary: Color = data.get("color", Color(0.9,0.4,0.1))
	var dark := primary.darkened(0.34)
	var light := primary.lightened(0.42)
	var root := Node3D.new()
	root.name = "Character_" + character_id

	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.39
	body_mesh.height = 1.05
	_add_mesh(root, body_mesh, _material(primary), Vector3(0.0,0.92,0.0), Vector3(1.0,1.0,0.82))

	var belly := SphereMesh.new()
	belly.radius = 0.30
	belly.height = 0.58
	_add_mesh(root, belly, _material(Color(0.96,0.82,0.61)), Vector3(0.0,0.92,-0.30), Vector3(0.82,1.0,0.45))

	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.43 if character_id != "ziri" else 0.48
	head_mesh.height = 0.78 if character_id != "ziri" else 0.88
	_add_mesh(root, head_mesh, _material(primary), Vector3(0.0,1.78,-0.05), Vector3(1.0,0.92,0.92))

	var muzzle := SphereMesh.new()
	muzzle.radius = 0.20
	muzzle.height = 0.25
	_add_mesh(root, muzzle, _material(Color(0.98,0.84,0.69)), Vector3(0.0,1.61,-0.42), Vector3(1.0,0.72,0.85))

	for side in [-1.0,1.0]:
		var ear := CylinderMesh.new()
		ear.top_radius = 0.015
		ear.bottom_radius = 0.18
		ear.height = 0.52
		ear.radial_segments = 7
		var ear_y := 2.25 if character_id != "volt" else 2.20
		_add_mesh(root, ear, _material(dark), Vector3(side*0.25,ear_y,-0.02), Vector3(1.0,1.0,0.85), Vector3(0.0,0.0,side*10.0))
		var eye := SphereMesh.new()
		eye.radius = 0.075
		eye.height = 0.12
		_add_mesh(root, eye, _material(Color(0.025,0.035,0.045), true), Vector3(side*0.17,1.83,-0.405), Vector3(1.0,1.0,0.6))

	for side in [-1.0,1.0]:
		var leg_pivot := Node3D.new()
		leg_pivot.position = Vector3(side*0.22,0.43,0.0)
		root.add_child(leg_pivot)
		var leg := CapsuleMesh.new()
		leg.radius = 0.15
		leg.height = 0.66
		_add_mesh(leg_pivot, leg, _material(dark), Vector3(0.0,-0.12,0.0))
		leg_pivots.append(leg_pivot)

		var arm_pivot := Node3D.new()
		arm_pivot.position = Vector3(side*0.43,1.25,0.0)
		root.add_child(arm_pivot)
		var arm := CapsuleMesh.new()
		arm.radius = 0.12
		arm.height = 0.62
		_add_mesh(arm_pivot, arm, _material(primary), Vector3(0.0,-0.20,0.0))
		arm_pivots.append(arm_pivot)

	tail_pivot = Node3D.new()
	tail_pivot.position = Vector3(0.0,0.80,0.42)
	root.add_child(tail_pivot)
	var tail := SphereMesh.new()
	tail.radius = 0.43
	tail.height = 0.92
	_add_mesh(tail_pivot, tail, _material(light), Vector3(0.0,0.10,0.36), Vector3(0.85,0.85,1.25), Vector3(55.0,0.0,0.0))
	var tail_tip := SphereMesh.new()
	tail_tip.radius = 0.20
	tail_tip.height = 0.42
	_add_mesh(tail_pivot, tail_tip, _material(Color(0.98,0.88,0.70)), Vector3(0.0,0.23,0.68), Vector3(0.82,0.82,0.7))

	if character_id == "ziri":
		for side in [-1.0,1.0]:
			var alien_eye := SphereMesh.new()
			alien_eye.radius = 0.13
			alien_eye.height = 0.20
			_add_mesh(root, alien_eye, _material(Color(0.015,0.035,0.065), true), Vector3(side*0.25,1.83,-0.39), Vector3(1.0,1.0,0.6))
		var antenna := CylinderMesh.new()
		antenna.top_radius = 0.025
		antenna.bottom_radius = 0.04
		antenna.height = 0.42
		_add_mesh(root, antenna, _material(light,true), Vector3(0.0,2.42,0.0))
	elif character_id == "volt":
		var chest := BoxMesh.new()
		chest.size = Vector3(0.46,0.34,0.12)
		_add_mesh(root, chest, _material(Color(0.06,0.82,0.95),true), Vector3(0.0,1.10,-0.34))
		for side in [-1.0,1.0]:
			var shoulder := SphereMesh.new()
			shoulder.radius = 0.22
			shoulder.height = 0.36
			_add_mesh(root, shoulder, _material(light,true), Vector3(side*0.48,1.40,0.0))
	elif character_id == "moss":
		for side in [-1.0,1.0]:
			var horn := CylinderMesh.new()
			horn.top_radius = 0.012
			horn.bottom_radius = 0.13
			horn.height = 0.62
			_add_mesh(root, horn, _material(Color(0.43,0.31,0.16)), Vector3(side*0.32,2.28,0.0), Vector3.ONE, Vector3(0.0,0.0,side*-28.0))
			var leaf := SphereMesh.new()
			leaf.radius = 0.24
			leaf.height = 0.46
			_add_mesh(root, leaf, _material(Color(0.20,0.62,0.28),true), Vector3(side*0.48,1.12,-0.15), Vector3(0.65,1.0,0.5))
	elif character_id == "cinder":
		for side in [-1.0,1.0]:
			var wing := SphereMesh.new()
			wing.radius = 0.42
			wing.height = 0.88
			_add_mesh(root, wing, _material(Color(0.47,0.10,0.08)), Vector3(side*0.60,1.25,0.18), Vector3(0.45,1.0,1.25), Vector3(0.0,0.0,side*35.0))
	elif character_id == "nox":
		for side in [-1.0,1.0]:
			var horn := CylinderMesh.new()
			horn.top_radius = 0.012
			horn.bottom_radius = 0.11
			horn.height = 0.48
			_add_mesh(root, horn, _material(Color(0.08,0.07,0.16),true), Vector3(side*0.32,2.28,0.02), Vector3.ONE, Vector3(0.0,0.0,side*18.0))

	return root


func _character_data(character_id: String) -> Dictionary:
	for entry in CHARACTER_ROSTER:
		if entry["id"] == character_id:
			return entry
	return CHARACTER_ROSTER[0]


func _add_mesh(parent: Node3D, mesh: Mesh, material: Material, pos: Vector3, scale: Vector3 = Vector3.ONE, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = pos
	instance.scale = scale
	instance.rotation_degrees = rot
	parent.add_child(instance)
	return instance


func _add_sphere(parent: Node3D, color: Color, pos: Vector3, scale: Vector3 = Vector3.ONE, glow: bool = false) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 0.35
	mesh.height = 0.7
	return _add_mesh(parent, mesh, _material(color,glow), pos, scale)


func _material(color: Color, glow: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.72
	if glow:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 0.55
	return material


func _build_ui() -> void:
	canvas = CanvasLayer.new()
	add_child(canvas)
	ui_root = Control.new()
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(ui_root)

	hud = Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	hud.offset_left = 18
	hud.offset_right = -18
	hud.offset_top = 16
	hud.offset_bottom = 122
	ui_root.add_child(hud)

	var stats := VBoxContainer.new()
	stats.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	stats.offset_left = 0
	stats.offset_right = -110
	stats.offset_top = 0
	stats.offset_bottom = 100
	hud.add_child(stats)

	score_label = _label("DISTANCE 0 M  ·  SCORE 0", 24, Color(1.0,0.96,0.82))
	stats.add_child(score_label)
	coin_label = _label("✦ 0", 22, Color(1.0,0.77,0.22))
	stats.add_child(coin_label)
	biome_label = _label(BIOME_NAMES[0], 14, Color(0.67,0.88,0.77))
	stats.add_child(biome_label)
	power_label = _label("", 15, Color(0.55,0.9,1.0))
	stats.add_child(power_label)

	var pause := _button("Ⅱ", _pause_run, Vector2(78,64))
	pause.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pause.position = Vector2(-80,0)
	hud.add_child(pause)

	action_bar = HBoxContainer.new()
	action_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	action_bar.offset_left = 12
	action_bar.offset_right = -12
	action_bar.offset_top = -112
	action_bar.offset_bottom = -18
	action_bar.add_theme_constant_override("separation", 8)
	ui_root.add_child(action_bar)
	action_bar.add_child(_button("◀", func(): _change_lane(-1), Vector2(76,82)))
	action_bar.add_child(_button("JUMP", _jump, Vector2(0,82), true))
	action_bar.add_child(_button("SLIDE", _slide, Vector2(0,82), true))
	action_bar.add_child(_button("▶", func(): _change_lane(1), Vector2(76,82)))

	menu_center = CenterContainer.new()
	menu_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(menu_center)
	menu_panel = PanelContainer.new()
	menu_panel.custom_minimum_size = Vector2(560, 0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.025,0.065,0.075,0.96)
	panel_style.border_color = Color(0.26,0.68,0.48,0.9)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(22)
	panel_style.content_margin_left = 24
	panel_style.content_margin_right = 24
	panel_style.content_margin_top = 28
	panel_style.content_margin_bottom = 28
	menu_panel.add_theme_stylebox_override("panel", panel_style)
	menu_center.add_child(menu_panel)
	menu_box = VBoxContainer.new()
	menu_box.add_theme_constant_override("separation", 12)
	menu_panel.add_child(menu_box)


func _label(text_value: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _button(text_value: String, callback: Callable, button_size: Vector2 = Vector2(300,60), expand: bool = false) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = button_size
	if expand:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 20)
	button.add_theme_color_override("font_color", Color(0.95,0.98,0.92))
	button.add_theme_color_override("font_hover_color", Color(1.0,0.82,0.38))
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.10,0.28,0.23)
	style.border_color = Color(0.28,0.70,0.49)
	style.set_border_width_all(1)
	style.set_corner_radius_all(14)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	button.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.15,0.40,0.31)
	button.add_theme_stylebox_override("hover", hover)
	button.pressed.connect(callback)
	return button


func _menu_frame(title_text: String, subtitle: String) -> void:
	for child in menu_box.get_children():
		child.free()
	menu_box.add_child(_label("BLIZZARD GAME STUDIO", 13, Color(0.48,0.83,0.63)))
	menu_box.add_child(_label(title_text, 36, Color(1.0,0.84,0.43)))
	menu_box.add_child(_label(subtitle, 15, Color(0.75,0.86,0.81)))


func _show_menu() -> void:
	state = "menu"
	hud.visible = false
	action_bar.visible = false
	menu_center.visible = true
	_menu_frame("FOX DASH", "THE LOST FOREST")
	menu_box.add_child(_label("RUN WILD. FIND YOUR WAY HOME.", 16, Color(0.88,0.94,0.85)))
	menu_box.add_child(_label("BEST SCORE  " + str(best_score) + "     BEST DISTANCE  " + str(best_distance) + " M", 14, Color(0.95,0.77,0.32)))
	menu_box.add_child(_button("START RUN", _start_run, Vector2(0,66), true))
	menu_box.add_child(_button("CHARACTER SELECT", _show_characters, Vector2(0,58), true))
	menu_box.add_child(_button("MISSIONS & REWARDS", _show_missions, Vector2(0,58), true))
	menu_box.add_child(_label("Swipe or use the four action buttons to run.", 13, Color(0.60,0.76,0.69)))
	menu_box.add_child(_label("✦ " + str(wallet_coins) + " FOREST TOKENS", 16, Color(1.0,0.77,0.22)))


func _show_characters() -> void:
	state = "characters"
	hud.visible = false
	action_bar.visible = false
	menu_center.visible = true
	_menu_frame("RUNNER ROSTER", "Choose your runner. Every character has a passive perk.")
	for entry in CHARACTER_ROSTER:
		var id: String = entry["id"]
		var unlocked := unlocked_characters.has(id)
		var suffix := "  ·  SELECTED" if selected_character == id else ("  ·  UNLOCKED" if unlocked else "  ·  " + str(entry["cost"]) + " TOKENS")
		var button := _button(entry["name"] + "  /  " + entry["title"] + suffix, func(): _select_character(id), Vector2(0,54), true)
		button.add_theme_font_size_override("font_size", 15)
		menu_box.add_child(button)
		menu_box.add_child(_label(entry["perk"], 12, Color(0.65,0.79,0.73)))
	menu_box.add_child(_label("WALLET  ✦ " + str(wallet_coins), 15, Color(1.0,0.77,0.22)))
	menu_box.add_child(_button("BACK", _show_menu, Vector2(0,56), true))


func _select_character(id: String) -> void:
	var data := _character_data(id)
	if not unlocked_characters.has(id):
		var cost := int(data.get("cost",0))
		if wallet_coins < cost:
			menu_note = "You need " + str(cost - wallet_coins) + " more tokens."
			_show_characters()
			menu_box.add_child(_label(menu_note, 13, Color(1.0,0.55,0.38)))
			return
		wallet_coins -= cost
		unlocked_characters.append(id)
	selected_character = id
	if player_model != null:
		player_model.queue_free()
	player_model = _create_character_model(selected_character)
	player_model.position.y = 0.22
	player.add_child(player_model)
	_save_game()
	_show_characters()


func _show_missions() -> void:
	state = "missions"
	hud.visible = false
	action_bar.visible = false
	menu_center.visible = true
	_menu_frame("FIELD MISSIONS", "Complete goals during any run. Progress is saved locally.")
	var missions := [
		{"id":"coins", "name":"TOKEN TRAIL", "desc":"Collect 50 forest tokens.", "value":total_coins_collected, "goal":50, "reward":150},
		{"id":"distance", "name":"LONG WAY HOME", "desc":"Travel 1,200 metres in total.", "value":total_distance, "goal":1200, "reward":200},
		{"id":"dodge", "name":"QUICK PAWS", "desc":"Pass 25 hazards safely.", "value":total_dodges, "goal":25, "reward":250}
	]
	for mission in missions:
		var done := claimed_missions.has(mission["id"])
		var progress := mini(int(mission["value"]), int(mission["goal"]))
		menu_box.add_child(_label(mission["name"] + "  ·  " + str(progress) + "/" + str(mission["goal"]), 18, Color(0.97,0.88,0.62)))
		menu_box.add_child(_label(mission["desc"] + "  |  Reward: " + str(mission["reward"]) + " tokens", 12, Color(0.68,0.82,0.75)))
		if done:
			menu_box.add_child(_label("REWARD CLAIMED", 12, Color(0.40,0.90,0.62)))
		elif progress >= int(mission["goal"]):
			menu_box.add_child(_button("CLAIM " + str(mission["reward"]) + " TOKENS", func(): _claim_mission(mission["id"]), Vector2(0,48), true))
		else:
			var bar := ProgressBar.new()
			bar.max_value = mission["goal"]
			bar.value = progress
			bar.custom_minimum_size = Vector2(0,12)
			menu_box.add_child(bar)
	menu_box.add_child(_button("BACK", _show_menu, Vector2(0,56), true))


func _claim_mission(id: String) -> void:
	if claimed_missions.has(id):
		return
	var reward := 0
	match id:
		"coins":
			if total_coins_collected < 50: return
			reward = 150
		"distance":
			if total_distance < 1200: return
			reward = 200
		"dodge":
			if total_dodges < 25: return
			reward = 250
	claimed_missions.append(id)
	wallet_coins += reward
	_save_game()
	_show_missions()


func _start_run() -> void:
	state = "running"
	distance_run = 0.0
	run_coins = 0
	run_score = 0
	player_speed = 8.0
	lane_index = 1
	jump_velocity = 0.0
	sliding_time = 0.0
	magnet_time = 0.0
	boost_time = 0.0
	shield_charges = 1 if selected_character == "volt" else 0
	if selected_character == "ziri":
		magnet_time = 4.0
	player.position = Vector3(0.0,0.0,0.0)
	player_model.scale = Vector3.ONE
	player_model.position.y = 0.22
	_apply_biome(0)
	_reset_track()
	menu_center.visible = false
	hud.visible = true
	action_bar.visible = true
	_refresh_hud()


func _pause_run() -> void:
	if state != "running":
		return
	state = "paused"
	menu_center.visible = true
	_menu_frame("PAUSED", "Take a breath. Your run is waiting.")
	menu_box.add_child(_button("RESUME", _resume_run, Vector2(0,62), true))
	menu_box.add_child(_button("RESTART RUN", _start_run, Vector2(0,56), true))
	menu_box.add_child(_button("MAIN MENU", _leave_run, Vector2(0,56), true))


func _resume_run() -> void:
	if state != "paused":
		return
	state = "running"
	menu_center.visible = false
	hud.visible = true
	action_bar.visible = true


func _leave_run() -> void:
	_save_game()
	_show_menu()


func _game_over() -> void:
	if state != "running":
		return
	state = "gameover"
	best_score = maxi(best_score, run_score)
	best_distance = maxi(best_distance, int(distance_run))
	total_distance += int(distance_run)
	_save_game()
	hud.visible = false
	action_bar.visible = false
	menu_center.visible = true
	_menu_frame("RUN COMPLETE", "The forest keeps your best.")
	menu_box.add_child(_label("SCORE  " + str(run_score), 25, Color(1.0,0.84,0.43)))
	menu_box.add_child(_label("DISTANCE  " + str(int(distance_run)) + " M", 17, Color(0.83,0.93,0.86)))
	menu_box.add_child(_label("TOKENS  +" + str(run_coins) + "     WALLET  " + str(wallet_coins), 17, Color(1.0,0.77,0.22)))
	menu_box.add_child(_button("RUN AGAIN", _start_run, Vector2(0,62), true))
	menu_box.add_child(_button("MISSIONS", _show_missions, Vector2(0,56), true))
	menu_box.add_child(_button("MAIN MENU", _leave_run, Vector2(0,56), true))


func _refresh_hud() -> void:
	if score_label == null:
		return
	score_label.text = "DISTANCE  " + str(int(distance_run)) + " M   ·   SCORE  " + str(run_score)
	coin_label.text = "✦ " + str(run_coins) + "   /   WALLET " + str(wallet_coins)
	biome_label.text = BIOME_NAMES[maxi(0,current_biome)]
	var active: Array[String] = []
	if magnet_time > 0.0: active.append("MAGNET " + str(int(ceil(magnet_time))) + "s")
	if boost_time > 0.0: active.append("BURST " + str(int(ceil(boost_time))) + "s")
	if shield_charges > 0: active.append("SHIELD READY")
	power_label.text = "  ·  ".join(active)


func _save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("profile","wallet_coins",wallet_coins)
	config.set_value("profile","best_score",best_score)
	config.set_value("profile","best_distance",best_distance)
	config.set_value("profile","selected_character",selected_character)
	config.set_value("profile","unlocked_characters",unlocked_characters)
	config.set_value("missions","coins",total_coins_collected)
	config.set_value("missions","distance",total_distance)
	config.set_value("missions","dodges",total_dodges)
	config.set_value("missions","claimed",claimed_missions)
	config.save("user://fox_dash_save.cfg")


func _load_save() -> void:
	var config := ConfigFile.new()
	if config.load("user://fox_dash_save.cfg") != OK:
		return
	wallet_coins = int(config.get_value("profile","wallet_coins",0))
	best_score = int(config.get_value("profile","best_score",0))
	best_distance = int(config.get_value("profile","best_distance",0))
	selected_character = str(config.get_value("profile","selected_character","ember"))
	unlocked_characters = config.get_value("profile","unlocked_characters",["ember"])
	total_coins_collected = int(config.get_value("missions","coins",0))
	total_distance = int(config.get_value("missions","distance",0))
	total_dodges = int(config.get_value("missions","dodges",0))
	claimed_missions = config.get_value("missions","claimed",[])
	if not unlocked_characters.has("ember"):
		unlocked_characters.append("ember")
	if not unlocked_characters.has(selected_character):
		selected_character = "ember"


