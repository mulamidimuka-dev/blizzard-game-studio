extends Node3D

const PlayerScript = preload("res://scripts/player_controller.gd")
const AssetForge = preload("res://scripts/asset_forge.gd")
const BEACON_POSITION := Vector3(0, 1.8, -15.0)
const REQUIRED_SYNCS := 3

var player: FrequencyRunner
var hud: CanvasLayer
var status_label: Label
var progress_label: Label
var economy_label: Label
var interaction_hint: Label
var dialogue_panel: ColorRect
var dialogue_name: Label
var dialogue_text: Label
var completion_panel: ColorRect
var completion_message: Label
var guide_npc: Node3D
var dialogue_open := false
var dialogue_step := 0
var active_interactable := ""
var beacon_core: MeshInstance3D
var sync_count := 0
var sync_sequence_active := false
var sync_started_at := 0.0
var sync_panel: ColorRect
var sync_track: ColorRect
var sync_marker: ColorRect
const SYNC_BEAT_PERIOD := 1.1
const SYNC_TARGET_PHASE := 0.76
const SYNC_TOLERANCE := 0.105
var collected_shards := 0
var shards: Array[Node3D] = []
var mission_complete := false
var groove_credits := 0
var runner_xp := 0
var reward_claimed := false
var save_key := "user://disco_fiasco_save.cfg"

func _ready() -> void:
    _setup_input()
    _build_world()
    _spawn_player()
    _build_hud()
    _set_status("OBJECTIF : explore le quartier, récupère 3 fragments puis synchronise le Groove Beacon.")
    _load_progress()
    _start_original_soundtrack()


func _start_original_soundtrack() -> void:
    var music := AudioStreamPlayer.new()
    music.name = "Original Grooveverse soundtrack"
    music.stream = AssetForge.make_music_loop()
    music.volume_db = -15.0
    music.bus = "Master"
    add_child(music)
    music.play()

func _setup_input() -> void:
    var actions := {
        "move_forward": KEY_W, "move_back": KEY_S, "move_left": KEY_A,
        "move_right": KEY_D, "jump": KEY_SPACE, "pulse": KEY_E, "interact": KEY_F, "groove_dash": KEY_SHIFT
    }
    for action in actions:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        var key_event := InputEventKey.new()
        key_event.keycode = actions[action]
        InputMap.action_add_event(action, key_event)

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
    _add_building(Vector3(-13, 0, -10), Vector3(7, 8, 8), Color(0.92, 0.43, 0.26))
    _add_building(Vector3(13, 0, -13), Vector3(8, 11, 8), Color(0.18, 0.59, 0.63))
    _add_building(Vector3(-15, 0, 8), Vector3(7, 6, 7), Color(0.87, 0.69, 0.30))
    _add_building(Vector3(15, 0, 8), Vector3(8, 9, 7), Color(0.71, 0.42, 0.66))
    _add_palm(-8, -1)
    _add_palm(9, -2)
    _add_palm(-10, 12)
    _add_palm(11, 12)
    _build_beacon()
    _build_frequency_shards()
    _build_guide_npc()
    AssetForge.add_street_furniture(self)

func _build_guide_npc() -> void:
    guide_npc = Node3D.new()
    guide_npc.name = "KALU RHYME - Guide"
    guide_npc.position = Vector3(-4.0, 0.0, 3.0)
    add_child(guide_npc)

    var body := MeshInstance3D.new()
    var body_mesh := CapsuleMesh.new()
    body_mesh.radius = 0.38
    body_mesh.height = 1.65
    body.mesh = body_mesh
    body.position.y = 0.84
    var body_mat := StandardMaterial3D.new()
    body_mat.albedo_color = Color(0.12, 0.34, 0.42)
    body_mat.metallic = 0.18
    body_mat.roughness = 0.48
    body.material_override = body_mat
    guide_npc.add_child(body)

    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.25
    head_mesh.height = 0.5
    head.mesh = head_mesh
    head.position.y = 1.78
    var head_mat := StandardMaterial3D.new()
    head_mat.albedo_color = Color(0.42, 0.24, 0.16)
    head.material_override = head_mat
    guide_npc.add_child(head)

    var name_tag := Label3D.new()
    name_tag.text = "KALU RHYME  •  GUIDE"
    name_tag.position = Vector3(0, 2.35, 0)
    name_tag.font_size = 32
    name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    name_tag.modulate = Color(1.0, 0.83, 0.42)
    guide_npc.add_child(name_tag)

func _build_beacon() -> void:
    beacon_core = MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.85
    sphere.height = 1.7
    beacon_core.mesh = sphere
    beacon_core.position = BEACON_POSITION + Vector3(0, 1.1, 0)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.98, 0.76, 0.24)
    mat.emission_enabled = true
    mat.emission = Color(0.95, 0.42, 0.08)
    mat.emission_energy_multiplier = 1.4
    beacon_core.material_override = mat
    add_child(beacon_core)

    var ring := MeshInstance3D.new()
    var torus := TorusMesh.new()
    torus.inner_radius = 1.25
    torus.outer_radius = 1.38
    ring.mesh = torus
    ring.position = BEACON_POSITION + Vector3(0, 0.9, 0)
    ring.rotation_degrees.x = 90
    var ring_mat := StandardMaterial3D.new()
    ring_mat.albedo_color = Color(0.13, 0.82, 0.82)
    ring_mat.emission_enabled = true
    ring_mat.emission = Color(0.05, 0.48, 0.52)
    ring_mat.emission_energy_multiplier = 1.1
    ring.material_override = ring_mat
    add_child(ring)

func _build_frequency_shards() -> void:
    var positions := [Vector3(-5, 0.9, -5), Vector3(5, 0.9, -12), Vector3(-4, 0.9, -20)]
    for index in range(positions.size()):
        var shard := MeshInstance3D.new()
        shard.name = "Frequency Shard %d" % (index + 1)
        var mesh := SphereMesh.new()
        mesh.radius = 0.38
        mesh.height = 0.76
        shard.mesh = mesh
        shard.position = positions[index]
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(0.18, 0.88, 0.83)
        mat.emission_enabled = true
        mat.emission = Color(0.05, 0.48, 0.55)
        mat.emission_energy_multiplier = 1.5
        shard.material_override = mat
        add_child(shard)
        shards.append(shard)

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
        _add_box("Facade Light", pos + Vector3(0, float(floor_index) * 2.0, size.z * 0.501), Vector3(size.x * 0.58, 0.18, 0.06), Color(0.96, 0.84, 0.57))
    AssetForge.add_building_details(self, pos, size, color)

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
    player.pulse_requested.connect(_on_pulse_requested)
    add_child(player)

func _build_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var panel := ColorRect.new()
    panel.color = Color(0.035, 0.07, 0.1, 0.82)
    panel.position = Vector2(12, 12)
    panel.size = Vector2(minf(450.0, get_viewport().get_visible_rect().size.x - 24.0), 132)
    hud.add_child(panel)

    var title := Label.new()
    title.text = "DISCO FIASCO  |  KINSHASA GOLD"
    title.position = Vector2(24, 18)
    title.add_theme_font_size_override("font_size", 18)
    title.add_theme_color_override("font_color", Color(1.0, 0.78, 0.38))
    hud.add_child(title)

    status_label = Label.new()
    status_label.position = Vector2(24, 48)
    status_label.size = Vector2(minf(410.0, get_viewport().get_visible_rect().size.x - 48.0), 38)
    status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    status_label.add_theme_font_size_override("font_size", 16)
    hud.add_child(status_label)

    progress_label = Label.new()
    progress_label.position = Vector2(24, 88)
    progress_label.add_theme_font_size_override("font_size", 15)
    progress_label.add_theme_color_override("font_color", Color(0.36, 0.9, 0.79))
    hud.add_child(progress_label)
    economy_label = Label.new()
    economy_label.position = Vector2(24, 108)
    economy_label.add_theme_font_size_override("font_size", 14)
    economy_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.38))
    hud.add_child(economy_label)
    _refresh_progress()
    _refresh_economy()

    interaction_hint = Label.new()
    interaction_hint.position = Vector2(12, get_viewport().get_visible_rect().size.y * 0.58)
    interaction_hint.size = Vector2(get_viewport().get_visible_rect().size.x - 24.0, 30)
    interaction_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    interaction_hint.add_theme_font_size_override("font_size", 17)
    interaction_hint.add_theme_color_override("font_color", Color(1.0, 0.91, 0.67))
    hud.add_child(interaction_hint)
    _build_dialogue_panel()
    _build_completion_panel()
    _build_sync_panel()

    _add_touch_button("ACT", Vector2(0.86, 0.625), "interact", Color(0.78, 0.47, 0.2))
    _add_touch_button("SYNC", Vector2(0.86, 0.72), "pulse", Color(0.91, 0.57, 0.19))
    _add_touch_button("JUMP", Vector2(0.86, 0.815), "jump", Color(0.17, 0.61, 0.66))
    _add_touch_button("DASH", Vector2(0.86, 0.91), "groove_dash", Color(0.62, 0.34, 0.72))
    _add_touch_button("↑", Vector2(0.145, 0.72), "move_forward", Color(0.16, 0.43, 0.52))
    _add_touch_button("↓", Vector2(0.145, 0.91), "move_back", Color(0.16, 0.43, 0.52))
    _add_touch_button("←", Vector2(0.09, 0.815), "move_left", Color(0.16, 0.43, 0.52))
    _add_touch_button("→", Vector2(0.245, 0.815), "move_right", Color(0.16, 0.43, 0.52))

func _build_sync_panel() -> void:
    var viewport_size := get_viewport().get_visible_rect().size
    sync_panel = ColorRect.new()
    sync_panel.name = "Groove Timing Challenge"
    sync_panel.size = Vector2(minf(390.0, viewport_size.x - 40.0), 142.0)
    sync_panel.position = (viewport_size - sync_panel.size) * 0.5
    sync_panel.color = Color(0.025, 0.055, 0.075, 0.96)
    sync_panel.visible = false
    hud.add_child(sync_panel)

    var title := Label.new()
    title.text = "GROOVE SYNC  •  TIMING"
    title.position = Vector2(16, 10)
    title.size = Vector2(sync_panel.size.x - 32, 28)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 19)
    title.add_theme_color_override("font_color", Color(1.0, 0.78, 0.38))
    sync_panel.add_child(title)

    var hint := Label.new()
    hint.text = "TAPE SYNC QUAND LE MARQUEUR ENTRE DANS LA ZONE DORÉE"
    hint.position = Vector2(14, 43)
    hint.size = Vector2(sync_panel.size.x - 28, 32)
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    hint.add_theme_font_size_override("font_size", 12)
    hint.add_theme_color_override("font_color", Color(0.9, 0.94, 0.92))
    sync_panel.add_child(hint)

    sync_track = ColorRect.new()
    sync_track.position = Vector2(24, 91)
    sync_track.size = Vector2(sync_panel.size.x - 48, 18)
    sync_track.color = Color(0.12, 0.2, 0.23, 1.0)
    sync_panel.add_child(sync_track)

    var target := ColorRect.new()
    target.position = Vector2(24.0 + sync_track.size.x * (SYNC_TARGET_PHASE - SYNC_TOLERANCE), 88)
    target.size = Vector2(sync_track.size.x * SYNC_TOLERANCE * 2.0, 24)
    target.color = Color(0.95, 0.68, 0.22, 0.9)
    sync_panel.add_child(target)

    sync_marker = ColorRect.new()
    sync_marker.position = Vector2(24, 86)
    sync_marker.size = Vector2(7, 28)
    sync_marker.color = Color(0.2, 0.95, 0.88, 1.0)
    sync_panel.add_child(sync_marker)

func _update_sync_marker() -> void:
    if not sync_sequence_active or not is_instance_valid(sync_marker) or not is_instance_valid(sync_track):
        return
    var elapsed := Time.get_ticks_msec() / 1000.0 - sync_started_at
    var phase := fposmod(elapsed, SYNC_BEAT_PERIOD) / SYNC_BEAT_PERIOD
    sync_marker.position.x = 24.0 + phase * sync_track.size.x

func _build_dialogue_panel() -> void:
    var viewport_size := get_viewport().get_visible_rect().size
    dialogue_panel = ColorRect.new()
    dialogue_panel.position = Vector2(12, 132)
    dialogue_panel.size = Vector2(minf(440.0, viewport_size.x - 24.0), 154)
    dialogue_panel.color = Color(0.025, 0.055, 0.075, 0.94)
    dialogue_panel.visible = false
    hud.add_child(dialogue_panel)

    dialogue_name = Label.new()
    dialogue_name.position = Vector2(14, 10)
    dialogue_name.size = Vector2(dialogue_panel.size.x - 28, 28)
    dialogue_name.text = "KALU RHYME"
    dialogue_name.add_theme_font_size_override("font_size", 19)
    dialogue_name.add_theme_color_override("font_color", Color(1.0, 0.78, 0.38))
    dialogue_panel.add_child(dialogue_name)

    dialogue_text = Label.new()
    dialogue_text.position = Vector2(14, 44)
    dialogue_text.size = Vector2(dialogue_panel.size.x - 28, 82)
    dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    dialogue_text.add_theme_font_size_override("font_size", 16)
    dialogue_text.add_theme_color_override("font_color", Color(0.92, 0.95, 0.94))
    dialogue_panel.add_child(dialogue_text)

    var hint := Label.new()
    hint.position = Vector2(14, 124)
    hint.size = Vector2(dialogue_panel.size.x - 28, 22)
    hint.text = "F / ACT  •  continuer"
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    hint.add_theme_font_size_override("font_size", 13)
    hint.add_theme_color_override("font_color", Color(0.37, 0.86, 0.78))
    dialogue_panel.add_child(hint)

func _build_completion_panel() -> void:
    var viewport_size := get_viewport().get_visible_rect().size
    completion_panel = ColorRect.new()
    completion_panel.size = Vector2(minf(520.0, viewport_size.x - 32.0), 218.0)
    completion_panel.position = (viewport_size - completion_panel.size) * 0.5
    completion_panel.color = Color(0.025, 0.055, 0.075, 0.97)
    completion_panel.visible = false
    hud.add_child(completion_panel)

    var title := Label.new()
    title.text = "KINSHASA GOLD RESTAURÉE !"
    title.position = Vector2(16, 18)
    title.size = Vector2(completion_panel.size.x - 32, 34)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(1.0, 0.78, 0.38))
    completion_panel.add_child(title)

    completion_message = Label.new()
    completion_message.text = "Les trois fragments sont réunis. Récompense : 500 Groove Credits et 250 Runner XP. Le Grooveverse t'attend !"
    completion_message.position = Vector2(22, 66)
    completion_message.size = Vector2(completion_panel.size.x - 44, 72)
    completion_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    completion_message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    completion_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    completion_message.add_theme_font_size_override("font_size", 16)
    completion_message.add_theme_color_override("font_color", Color(0.92, 0.95, 0.94))
    completion_panel.add_child(completion_message)

    var continue_button := Button.new()
    continue_button.text = "CONTINUER L'EXPLORATION"
    continue_button.position = Vector2(24, 158)
    continue_button.size = Vector2(completion_panel.size.x - 48, 42)
    continue_button.add_theme_font_size_override("font_size", 17)
    continue_button.pressed.connect(_continue_after_mission)
    completion_panel.add_child(continue_button)

func _continue_after_mission() -> void:
    completion_panel.visible = false
    sync_sequence_active = false
    if is_instance_valid(sync_panel):
        sync_panel.visible = false
    _set_status("FÉLICITATIONS ! Explore librement Kinshasa Gold. Kalu a encore des histoires à raconter.")

func _dialogue_lines() -> Array[String]:
    if mission_complete:
        return [
            "Tu as rendu son rythme à Kinshasa Gold. Le quartier ne t'oubliera pas, Frequency Runner.",
            "Garde l'oreille ouverte. Les autres fréquences appellent déjà depuis l'horizon."
        ]
    if collected_shards >= 3:
        return [
            "Parfait, tu as les trois fragments. Le Groove Beacon est juste au bout du boulevard.",
            "Approche-toi du Beacon et utilise SYNC trois fois pour stabiliser sa fréquence."
        ]
    return [
        "Bienvenue dans Kinshasa Gold ! Je suis Kalu Rhyme. Le Grand Fiasco a dispersé trois fragments dans le quartier.",
        "Explore les rues et approche-toi des fragments turquoise pour les récupérer. Ils réagissent à ta présence.",
        "Quand tu auras les trois fragments, rejoins le Groove Beacon au bout du boulevard. Je compte sur toi !"
    ]

func _advance_dialogue() -> void:
    var lines := _dialogue_lines()
    if not dialogue_open:
        dialogue_open = true
        dialogue_step = 0
        dialogue_panel.visible = true
    elif dialogue_step + 1 >= lines.size():
        dialogue_open = false
        dialogue_panel.visible = false
        _set_status("KALU RHYME : « Bonne route, Frequency Runner ! »")
        return
    else:
        dialogue_step += 1
    dialogue_text.text = lines[dialogue_step]

func _add_touch_button(text_value: String, offset: Vector2, action: String, color: Color) -> void:
    var button := TouchScreenButton.new()
    var viewport_size := get_viewport().get_visible_rect().size
    button.position = Vector2(viewport_size.x * offset.x, viewport_size.y * offset.y)
    var shape := RectangleShape2D.new()
    shape.size = Vector2(72, 64)
    button.shape = shape
    button.action = action
    var draw_node := ColorRect.new()
    draw_node.color = color
    draw_node.size = shape.size
    draw_node.position = -shape.size * 0.5
    button.add_child(draw_node)
    var label := Label.new()
    label.text = text_value
    label.position = -shape.size * 0.5
    label.size = shape.size
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    label.add_theme_font_size_override("font_size", 22)
    label.add_theme_color_override("font_color", Color(1, 1, 1))
    label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
    label.add_theme_constant_override("shadow_offset_x", 1)
    label.add_theme_constant_override("shadow_offset_y", 1)
    button.add_child(label)
    hud.add_child(button)

func _process(delta: float) -> void:
    _update_sync_marker()
    if Input.is_action_just_pressed("interact"):
        if dialogue_open:
            _advance_dialogue()
        elif active_interactable == "kalu":
            _advance_dialogue()
        elif active_interactable.begins_with("shard:"):
            _collect_shard(int(active_interactable.get_slice(":", 1)))
        elif active_interactable == "beacon":
            _on_pulse_requested()

    active_interactable = ""
    if dialogue_open:
        interaction_hint.text = ""
    elif is_instance_valid(player):
        if is_instance_valid(guide_npc) and player.global_position.distance_to(guide_npc.global_position) <= 3.2:
            active_interactable = "kalu"
            interaction_hint.text = "F  /  ACT  •  KALU RHYME"
        else:
            var nearest_shard := -1
            var nearest_distance := 2.25
            for index in range(shards.size()):
                if is_instance_valid(shards[index]):
                    var shard_distance := player.global_position.distance_to(shards[index].global_position)
                    if shard_distance < nearest_distance:
                        nearest_distance = shard_distance
                        nearest_shard = index
            if nearest_shard >= 0:
                active_interactable = "shard:%d" % nearest_shard
                interaction_hint.text = "F  /  ACT  •  FRAGMENT DE FRÉQUENCE"
            elif player.global_position.distance_to(BEACON_POSITION) <= 4.2:
                active_interactable = "beacon"
                interaction_hint.text = "F  /  ACT  •  GROOVE BEACON"
            else:
                interaction_hint.text = ""

    for index in range(shards.size() - 1, -1, -1):
        var shard := shards[index]
        if is_instance_valid(shard):
            shard.rotate_y(delta * 1.8)
            shard.position.y = 0.9 + sin(Time.get_ticks_msec() * 0.004 + float(index)) * 0.16
    if is_instance_valid(beacon_core):
        beacon_core.rotate_y(delta * 0.8)
        beacon_core.scale = Vector3.ONE * (1.0 + sin(Time.get_ticks_msec() * 0.003) * 0.045)

func _collect_shard(index: int) -> void:
    if index < 0 or index >= shards.size():
        return
    var shard := shards[index]
    if not is_instance_valid(shard):
        return
    shard.queue_free()
    shards.remove_at(index)
    collected_shards += 1
    _refresh_progress()
    _save_progress()
    _set_status("FRAGMENT RÉCUPÉRÉ • %d/3. Continue l'exploration !" % collected_shards)

func _on_pulse_requested() -> void:
    if mission_complete:
        _set_status("MISSION TERMINÉE • Le Groove Beacon est restauré.")
        return
    var distance := player.global_position.distance_to(BEACON_POSITION)
    if distance > 4.2:
        _set_status("APPROCHE-TOI DU GROOVE BEACON POUR LE SYNCHRONISER.")
        return
    if collected_shards < 3:
        _set_status("IL MANQUE DES FRAGMENTS DE FRÉQUENCE : %d/3." % collected_shards)
        return
    if not sync_sequence_active:
        sync_sequence_active = true
        sync_started_at = Time.get_ticks_msec() / 1000.0
        sync_panel.visible = true
        _set_status("GROOVE SYNC ACTIVÉ • Suis le marqueur et tape sur le temps.")
        return
    _try_sync_hit()

func _try_sync_hit() -> void:
    var elapsed := Time.get_ticks_msec() / 1000.0 - sync_started_at
    var phase := fposmod(elapsed, SYNC_BEAT_PERIOD) / SYNC_BEAT_PERIOD
    var timing_error := absf(phase - SYNC_TARGET_PHASE)
    if timing_error > SYNC_TOLERANCE:
        _set_status("HORS TEMPS • Attends le prochain passage dans la zone dorée.")
        return

    sync_count += 1
    _refresh_progress()
    _save_progress()
    if sync_count >= REQUIRED_SYNCS:
        sync_sequence_active = false
        sync_panel.visible = false
        mission_complete = true
        _grant_mission_rewards()
        _set_status("MISSION ACCOMPLIE • +500 Groove Credits • +250 XP")
        completion_panel.visible = true
        _save_progress()
    else:
        _set_status("PERFECT GROOVE ! Synchronisation %d/%d." % [sync_count, REQUIRED_SYNCS])

func _refresh_progress() -> void:
    if is_instance_valid(progress_label):
        progress_label.text = "FRAGMENTS %d/3  •  GROOVE SYNC %d/%d" % [collected_shards, sync_count, REQUIRED_SYNCS]

func _refresh_economy() -> void:
    if is_instance_valid(economy_label):
        economy_label.text = "GROOVE CREDITS  %d     •     RUNNER XP  %d" % [groove_credits, runner_xp]

func _grant_mission_rewards() -> void:
    if reward_claimed:
        return
    groove_credits += 500
    runner_xp += 250
    reward_claimed = true
    _refresh_economy()

func _set_status(value: String) -> void:
    if is_instance_valid(status_label):
        status_label.text = value

func _save_progress() -> void:
    var config := ConfigFile.new()
    config.set_value("profile", "mission_complete", mission_complete)
    config.set_value("profile", "sync_count", sync_count)
    config.set_value("profile", "collected_shards", collected_shards)
    config.set_value("profile", "groove_credits", groove_credits)
    config.set_value("profile", "runner_xp", runner_xp)
    config.set_value("profile", "reward_claimed", reward_claimed)
    config.save(save_key)

func _load_progress() -> void:
    var config := ConfigFile.new()
    if config.load(save_key) == OK:
        sync_count = int(config.get_value("profile", "sync_count", 0))
        collected_shards = int(config.get_value("profile", "collected_shards", 0))
        groove_credits = int(config.get_value("profile", "groove_credits", 0))
        runner_xp = int(config.get_value("profile", "runner_xp", 0))
        reward_claimed = bool(config.get_value("profile", "reward_claimed", false))
        for index in range(min(collected_shards, shards.size())):
            shards[index].queue_free()
        if collected_shards > 0:
            shards = shards.slice(collected_shards)
        mission_complete = bool(config.get_value("profile", "mission_complete", false))
        _refresh_progress()
        _refresh_economy()
        if mission_complete and not reward_claimed:
            _grant_mission_rewards()
            _save_progress()
        if mission_complete:
            _set_status("MISSION ACCOMPLIE • Kinshasa Gold retrouve son rythme !")
            if is_instance_valid(completion_panel):
                completion_panel.visible = true
