extends Node3D

const PlayerScript = preload("res://scripts/player_controller.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
var player: FrequencyRunner
var enemy: FrequencyRaider
var hud: CanvasLayer
var status_label: Label
var mission_complete := false
var shots_fired := 0
var save_key := "user://disco_fiasco_save.cfg"

func _ready() -> void:
    _setup_input()
    _build_world()
    _spawn_player()
    _spawn_enemy()
    _build_hud()
    _set_status("MISSION: Restore the groove beacon. Defeat the raider.")
    _load_progress()

func _setup_input() -> void:
    var actions := {
        "move_forward": KEY_W, "move_back": KEY_S, "move_left": KEY_A,
        "move_right": KEY_D, "jump": KEY_SPACE, "fire": KEY_F
    }
    for action in actions:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        var key_event := InputEventKey.new()
        key_event.keycode = actions[action]
        InputMap.action_add_event(action, key_event)
    if not InputMap.has_action("fire"):
        InputMap.add_action("fire")
    var mouse_event := InputEventMouseButton.new()
    mouse_event.button_index = MOUSE_BUTTON_LEFT
    InputMap.action_add_event("fire", mouse_event)

func _build_world() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.18, 0.43, 0.62)
    sky_mat.sky_horizon_color = Color(0.92, 0.72, 0.47)
    sky_mat.ground_bottom_color = Color(0.13, 0.19, 0.23)
    sky_mat.ground_horizon_color = Color(0.58, 0.48, 0.37)
    sky.sky_material = sky_mat
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.72, 0.78, 0.82)
    env.ambient_light_energy = 0.65
    world_env.environment = env
    add_child(world_env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_color = Color(1.0, 0.79, 0.57)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)

    _add_box("District Ground", Vector3(0, -0.35, 0), Vector3(64, 0.7, 64), Color(0.72, 0.59, 0.43))
    _add_box("Sunset Boulevard", Vector3(0, 0.015, -4), Vector3(10, 0.04, 56), Color(0.23, 0.27, 0.30))
    _add_box("Golden Walkway", Vector3(0, 0.04, 5), Vector3(22, 0.05, 14), Color(0.91, 0.72, 0.43))
    _add_box("Beacon Plinth", Vector3(0, 0.65, -15), Vector3(2.6, 1.3, 2.6), Color(0.12, 0.64, 0.65))
    _add_box("Beacon Crown", Vector3(0, 2.0, -15), Vector3(1.5, 1.5, 1.5), Color(0.98, 0.72, 0.24))
    _add_building(Vector3(-13, 0, -10), Vector3(7, 8, 8), Color(0.92, 0.43, 0.26))
    _add_building(Vector3(13, 0, -13), Vector3(8, 11, 8), Color(0.18, 0.59, 0.63))
    _add_building(Vector3(-15, 0, 8), Vector3(7, 6, 7), Color(0.87, 0.69, 0.30))
    _add_building(Vector3(15, 0, 8), Vector3(8, 9, 7), Color(0.71, 0.42, 0.66))
    _add_palm(-8, -1)
    _add_palm(9, -2)
    _add_palm(-10, 12)
    _add_palm(11, 12)

func _add_box(label: String, pos: Vector3, size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.name = label
    body.position = pos
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.72
    mesh.material_override = mat
    body.add_child(mesh)
    var col := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    col.shape = shape
    body.add_child(col)
    add_child(body)

func _add_building(pos: Vector3, size: Vector3, color: Color) -> void:
    _add_box("District Architecture", pos + Vector3(0, size.y * 0.5, 0), size, color)
    for floor_index in range(1, int(size.y / 2.0)):
        var window_color := Color(0.96, 0.84, 0.57)
        _add_box("Facade Light", pos + Vector3(0, float(floor_index) * 2.0, size.z * 0.501), Vector3(size.x * 0.58, 0.18, 0.06), window_color)

func _add_palm(x: float, z: float) -> void:
    var trunk := MeshInstance3D.new()
    var cylinder := CylinderMesh.new()
    cylinder.top_radius = 0.12
    cylinder.bottom_radius = 0.2
    cylinder.height = 3.8
    trunk.mesh = cylinder
    trunk.position = Vector3(x, 1.9, z)
    var bark := StandardMaterial3D.new()
    bark.albedo_color = Color(0.38, 0.23, 0.14)
    trunk.material_override = bark
    add_child(trunk)
    for i in range(5):
        var leaf := MeshInstance3D.new()
        var leaf_mesh := SphereMesh.new()
        leaf_mesh.radius = 0.65
        leaf_mesh.height = 0.22
        leaf.mesh = leaf_mesh
        leaf.position = Vector3(x + cos(float(i) * TAU / 5.0) * 0.8, 3.8, z + sin(float(i) * TAU / 5.0) * 0.8)
        leaf.scale = Vector3(1.8, 0.35, 0.7)
        var green := StandardMaterial3D.new()
        green.albedo_color = Color(0.21, 0.48, 0.28)
        leaf.material_override = green
        add_child(leaf)

func _spawn_player() -> void:
    player = PlayerScript.new()
    player.name = "DOMINIC-01"
    player.position = Vector3(0, 1, 7)
    player.health_changed.connect(_on_health_changed)
    player.fired.connect(_fire_weapon)
    add_child(player)

func _spawn_enemy() -> void:
    enemy = EnemyScript.new()
    enemy.name = "Frequency Raider"
    enemy.position = Vector3(2, 1, -9)
    enemy.target = player
    enemy.defeated.connect(_on_enemy_defeated)
    add_child(enemy)

func _build_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var panel := ColorRect.new()
    panel.color = Color(0.035, 0.07, 0.1, 0.82)
    panel.position = Vector2(18, 18)
    panel.size = Vector2(410, 112)
    hud.add_child(panel)
    var title := Label.new()
    title.text = "DISCO FIASCO  |  KINSHASA GOLD"
    title.position = Vector2(32, 25)
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(1.0, 0.78, 0.38))
    hud.add_child(title)
    status_label = Label.new()
    status_label.position = Vector2(32, 62)
    status_label.size = Vector2(380, 54)
    status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    status_label.add_theme_font_size_override("font_size", 16)
    hud.add_child(status_label)
    _add_touch_button("FIRE", Vector2(-150, -135), "fire", Color(0.91, 0.35, 0.25))
    _add_touch_button("JUMP", Vector2(-275, -135), "jump", Color(0.17, 0.61, 0.66))
    _add_touch_button("↑", Vector2(110, -210), "move_forward", Color(0.16, 0.43, 0.52))
    _add_touch_button("↓", Vector2(110, -95), "move_back", Color(0.16, 0.43, 0.52))
    _add_touch_button("←", Vector2(45, -150), "move_left", Color(0.16, 0.43, 0.52))
    _add_touch_button("→", Vector2(175, -150), "move_right", Color(0.16, 0.43, 0.52))

func _add_touch_button(text_value: String, offset: Vector2, action: String, color: Color) -> void:
    var button := TouchScreenButton.new()
    button.position = Vector2(get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y) + offset
    var shape := RectangleShape2D.new()
    shape.size = Vector2(104, 88)
    button.shape = shape
    button.action = action
    var draw_node := ColorRect.new()
    draw_node.color = color
    draw_node.size = shape.size
    draw_node.position = -shape.size * 0.5
    button.add_child(draw_node)
    hud.add_child(button)

func _process(_delta: float) -> void:
    if Input.is_action_just_pressed("fire"):
        _fire_weapon()

func _fire_weapon() -> void:
    if mission_complete or not is_instance_valid(enemy):
        return
    shots_fired += 1
    var origin := player.camera.global_position
    var end := origin + -player.camera.global_transform.basis.z * 55.0
    var query := PhysicsRayQueryParameters3D.create(origin, end)
    query.exclude = [player.get_rid()]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if not hit.is_empty() and hit.collider == enemy:
        enemy.take_damage(24.0)
        _set_status("HIT CONFIRMED  •  Raider integrity: %d%%" % int(maxf(0, enemy.health / enemy.max_health * 100.0)))
    else:
        _set_status("FREQUENCY SHOT  •  Keep your aim steady.")

func _on_enemy_defeated() -> void:
    mission_complete = true
    _set_status("MISSION COMPLETE  •  Beacon restored. Press R to replay.")
    _save_progress()

func _on_health_changed(value: float) -> void:
    if value <= 0:
        _set_status("RUNNER DOWN  •  Press R to restart the encounter.")

func _set_status(value: String) -> void:
    if is_instance_valid(status_label):
        status_label.text = value

func _save_progress() -> void:
    var config := ConfigFile.new()
    config.set_value("profile", "mission_complete", mission_complete)
    config.set_value("profile", "shots_fired", shots_fired)
    config.save(save_key)

func _load_progress() -> void:
    var config := ConfigFile.new()
    if config.load(save_key) == OK:
        shots_fired = int(config.get_value("profile", "shots_fired", 0))

func _unhandled_key_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and event.keycode == KEY_R:
        get_tree().reload_current_scene()
