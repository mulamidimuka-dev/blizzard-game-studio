extends RefCounted

const GOLD := Color(1.0, 0.72, 0.28)
const TEAL := Color(0.12, 0.78, 0.76)
const INK := Color(0.035, 0.075, 0.105)

static func _material(color: Color, metallic: float = 0.0, roughness: float = 0.55, glow: Color = Color.BLACK) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.metallic = metallic
    mat.roughness = roughness
    if glow != Color.BLACK:
        mat.emission_enabled = true
        mat.emission = glow
        mat.emission_energy_multiplier = 1.0
    return mat

static func _mesh(parent: Node3D, label: String, shape: Mesh, pos: Vector3, mat: Material, scale: Vector3 = Vector3.ONE, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = label
    node.mesh = shape
    node.position = pos
    node.scale = scale
    node.rotation_degrees = rot
    node.material_override = mat
    parent.add_child(node)
    return node

static func _box(parent: Node3D, label: String, pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
    var shape := BoxMesh.new()
    shape.size = size
    return _mesh(parent, label, shape, pos, mat)

static func _capsule(parent: Node3D, label: String, pos: Vector3, radius: float, height: float, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
    var shape := CapsuleMesh.new()
    shape.radius = radius
    shape.height = height
    return _mesh(parent, label, shape, pos, mat, Vector3.ONE, rot)

static func build_runner(root: Node3D) -> Dictionary:
    var rig := Node3D.new()
    rig.name = "DOMINIC-01 • Original stylized runner"
    root.add_child(rig)

    var skin := _material(Color(0.38, 0.20, 0.13), 0.0, 0.7)
    var jacket := _material(Color(0.94, 0.39, 0.16), 0.12, 0.38)
    var jacket_dark := _material(Color(0.12, 0.23, 0.31), 0.28, 0.36)
    var pants := _material(Color(0.075, 0.12, 0.17), 0.18, 0.5)
    var gold := _material(GOLD, 0.62, 0.26, Color(0.62, 0.28, 0.045))
    var cyan := _material(TEAL, 0.42, 0.24, Color(0.025, 0.42, 0.4))
    var white := _material(Color(0.93, 0.91, 0.82), 0.08, 0.34)
    var hair := _material(Color(0.035, 0.045, 0.055), 0.12, 0.46)

    _capsule(rig, "Tailored jacket torso", Vector3(0, 1.12, 0), 0.34, 0.88, jacket)
    _box(rig, "Asymmetric chest panel", Vector3(0.0, 1.26, -0.295), Vector3(0.36, 0.34, 0.055), jacket_dark)
    _box(rig, "Chest gold insignia", Vector3(0.13, 1.34, -0.333), Vector3(0.12, 0.08, 0.025), gold)
    _box(rig, "Waist belt", Vector3(0, 0.76, 0), Vector3(0.62, 0.105, 0.38), jacket_dark)
    _box(rig, "Belt buckle", Vector3(0, 0.77, -0.205), Vector3(0.14, 0.09, 0.035), gold)
    _capsule(rig, "Neck", Vector3(0, 1.66, 0), 0.13, 0.25, skin)
    _mesh(rig, "Expressive head", SphereMesh.new(), Vector3(0, 1.91, 0), skin, Vector3(0.82, 1.0, 0.78))
    _mesh(rig, "Sculpted hair cap", SphereMesh.new(), Vector3(0, 2.04, 0.025), hair, Vector3(0.86, 0.48, 0.84))
    _box(rig, "Hairline fringe", Vector3(0, 1.99, -0.19), Vector3(0.47, 0.13, 0.16), hair)
    _mesh(rig, "Left eye", SphereMesh.new(), Vector3(-0.095, 1.93, -0.205), jacket_dark, Vector3(0.12, 0.08, 0.045))
    _mesh(rig, "Right eye", SphereMesh.new(), Vector3(0.095, 1.93, -0.205), jacket_dark, Vector3(0.12, 0.08, 0.045))

    var left_arm := Node3D.new()
    left_arm.name = "Left animated arm"
    left_arm.position = Vector3(-0.39, 1.43, 0)
    rig.add_child(left_arm)
    _capsule(left_arm, "Left sleeve", Vector3(0, -0.25, 0), 0.135, 0.62, jacket, Vector3(0, 0, -13))
    _mesh(left_arm, "Left glove", SphereMesh.new(), Vector3(-0.055, -0.57, -0.015), skin, Vector3(0.72, 0.9, 0.72))
    _box(left_arm, "Left wrist cuff", Vector3(0, -0.48, 0), Vector3(0.25, 0.12, 0.24), gold)

    var right_arm := Node3D.new()
    right_arm.name = "Right animated arm"
    right_arm.position = Vector3(0.39, 1.43, 0)
    rig.add_child(right_arm)
    _capsule(right_arm, "Right sleeve", Vector3(0, -0.25, 0), 0.135, 0.62, jacket, Vector3(0, 0, 13))
    _mesh(right_arm, "Right glove", SphereMesh.new(), Vector3(0.055, -0.57, -0.015), skin, Vector3(0.72, 0.9, 0.72))
    _box(right_arm, "Pulse wrist module", Vector3(0, -0.48, -0.02), Vector3(0.25, 0.13, 0.27), cyan)

    var left_leg := Node3D.new()
    left_leg.name = "Left animated leg"
    left_leg.position = Vector3(-0.17, 0.68, 0)
    rig.add_child(left_leg)
    _capsule(left_leg, "Left tapered trouser leg", Vector3(0, -0.24, 0), 0.145, 0.62, pants)
    _box(left_leg, "Left knee guard", Vector3(0, -0.12, -0.12), Vector3(0.2, 0.18, 0.09), jacket_dark)
    _box(left_leg, "Left runner boot", Vector3(0, -0.57, -0.085), Vector3(0.27, 0.17, 0.43), white)
    _box(left_leg, "Left sole", Vector3(0, -0.66, -0.08), Vector3(0.29, 0.055, 0.45), gold)

    var right_leg := Node3D.new()
    right_leg.name = "Right animated leg"
    right_leg.position = Vector3(0.17, 0.68, 0)
    rig.add_child(right_leg)
    _capsule(right_leg, "Right tapered trouser leg", Vector3(0, -0.24, 0), 0.145, 0.62, pants)
    _box(right_leg, "Right knee guard", Vector3(0, -0.12, -0.12), Vector3(0.2, 0.18, 0.09), jacket_dark)
    _box(right_leg, "Right runner boot", Vector3(0, -0.57, -0.085), Vector3(0.27, 0.17, 0.43), white)
    _box(right_leg, "Right sole", Vector3(0, -0.66, -0.08), Vector3(0.29, 0.055, 0.45), gold)

    _box(rig, "Shoulder plate left", Vector3(-0.38, 1.56, 0), Vector3(0.25, 0.16, 0.34), gold)
    _box(rig, "Shoulder plate right", Vector3(0.38, 1.56, 0), Vector3(0.25, 0.16, 0.34), jacket_dark)
    _box(rig, "Runner scarf", Vector3(0.02, 1.61, 0.13), Vector3(0.54, 0.09, 0.18), cyan)
    return {"root": rig, "left_arm": left_arm, "right_arm": right_arm, "left_leg": left_leg, "right_leg": right_leg}

static func add_building_details(root: Node3D, origin: Vector3, size: Vector3, base_color: Color) -> void:
    var frame := _material(base_color.darkened(0.34), 0.32, 0.42)
    var glass := _material(Color(0.09, 0.22, 0.29), 0.48, 0.2, Color(0.035, 0.13, 0.17))
    var lit_glass := _material(Color(0.95, 0.72, 0.39), 0.18, 0.3, Color(0.48, 0.23, 0.07))
    var accent := _material(base_color.lightened(0.22), 0.2, 0.4)
    var floors := maxi(2, int(size.y / 2.1))
    var columns := maxi(2, int(size.x / 2.5))
    for floor_index in range(floors):
        var y := origin.y + 1.15 + float(floor_index) * 1.85
        for col in range(columns):
            var x := origin.x - size.x * 0.5 + size.x * (float(col) + 0.5) / float(columns)
            var pane_mat: Material = lit_glass if (floor_index + col) % 4 == 0 else glass
            _box(root, "Facade window", Vector3(x, y, origin.z + size.z * 0.501), Vector3(size.x / float(columns) * 0.58, 0.92, 0.07), pane_mat)
            _box(root, "Window sill", Vector3(x, y - 0.51, origin.z + size.z * 0.515), Vector3(size.x / float(columns) * 0.72, 0.07, 0.16), frame)
        _box(root, "Facade belt", Vector3(origin.x, y - 0.95, origin.z + size.z * 0.52), Vector3(size.x + 0.08, 0.09, 0.13), accent)
    _box(root, "Roof crown", Vector3(origin.x, origin.y + size.y + 0.16, origin.z), Vector3(size.x + 0.45, 0.28, size.z + 0.45), frame)
    _box(root, "Vertical signature", Vector3(origin.x + size.x * 0.38, origin.y + size.y * 0.54, origin.z + size.z * 0.54), Vector3(0.18, size.y * 0.72, 0.12), _material(GOLD, 0.48, 0.25, Color(0.4, 0.18, 0.02)))

static func add_street_furniture(root: Node3D) -> void:
    var metal := _material(Color(0.16, 0.22, 0.25), 0.72, 0.3)
    var warm := _material(Color(1.0, 0.72, 0.32), 0.25, 0.26, Color(0.85, 0.39, 0.08))
    var teal := _material(TEAL, 0.35, 0.3, Color(0.03, 0.38, 0.36))
    var wood := _material(Color(0.48, 0.25, 0.13), 0.05, 0.7)
    for x in [-5.8, 5.8]:
        var lamp_x := float(x)
        var post := CylinderMesh.new()
        post.top_radius = 0.055
        post.bottom_radius = 0.085
        post.height = 4.3
        _mesh(root, "Boulevard lamp post", post, Vector3(lamp_x, 2.15, -4.0), metal)
        _box(root, "Lamp arm", Vector3(lamp_x + 0.36, 4.2, -4.0), Vector3(0.8, 0.07, 0.08), metal)
        _mesh(root, "Warm lamp globe", SphereMesh.new(), Vector3(lamp_x + 0.72, 4.12, -4.0), warm, Vector3(0.28, 0.18, 0.28))
    for z in [-1.5, 7.5]:
        var bench_x := -6.1 if z < 0.0 else 6.1
        _box(root, "Public bench seat", Vector3(bench_x, 0.55, z), Vector3(2.0, 0.12, 0.52), wood)
        _box(root, "Public bench back", Vector3(bench_x, 0.91, z + 0.2), Vector3(2.0, 0.55, 0.12), wood)
        for leg_x in [-0.75, 0.75]:
            _box(root, "Bench support", Vector3(bench_x + leg_x, 0.28, z), Vector3(0.1, 0.55, 0.1), metal)
    for planter_pos in [Vector3(-9.0, 0.35, 4.2), Vector3(9.0, 0.35, 4.2), Vector3(-7.0, 0.35, -16.5), Vector3(7.0, 0.35, -16.5)]:
        _box(root, "Stone planter", planter_pos, Vector3(1.5, 0.7, 1.5), metal)
        _mesh(root, "Planter foliage", SphereMesh.new(), planter_pos + Vector3(0, 0.55, 0), teal, Vector3(0.8, 0.55, 0.8))

static func make_music_loop() -> AudioStreamWAV:
    const SAMPLE_RATE := 22050
    const SECONDS := 8.0
    const BPM := 120.0
    var count := int(SAMPLE_RATE * SECONDS)
    var data := PackedByteArray()
    data.resize(count * 2)
    var bass_notes := [55.0, 55.0, 73.42, 82.41, 65.41, 65.41, 82.41, 73.42, 55.0, 55.0, 73.42, 98.0, 82.41, 73.42, 65.41, 73.42]
    var melody := [587.33, 659.25, 783.99, 659.25, 523.25, 587.33, 659.25, 493.88]
    var chord_roots := [146.83, 98.0, 130.81, 110.0]
    for i in range(count):
        var t := float(i) / float(SAMPLE_RATE)
        var beat_index := int(floor(t / 0.5))
        var beat_phase := fposmod(t, 0.5)
        var sample := 0.0
        if beat_index % 4 == 0 or beat_index % 4 == 2:
            if beat_phase < 0.22:
                var env := exp(-beat_phase * 18.0)
                var freq := 105.0 - 65.0 * (beat_phase / 0.22)
                sample += sin(TAU * freq * beat_phase) * env * 0.62
        if beat_index % 4 == 1 or beat_index % 4 == 3:
            if beat_phase < 0.13:
                var snare_env := exp(-beat_phase * 24.0)
                sample += sin(float(i) * 78.233) * snare_env * 0.23
        var hat_phase := fposmod(t, 0.25)
        if hat_phase < 0.035:
            sample += sin(float(i) * 127.17) * exp(-hat_phase * 90.0) * 0.075
        var note_index := int(floor(t / 0.25)) % bass_notes.size()
        var note_phase := fposmod(t, 0.25)
        sample += (sin(TAU * bass_notes[note_index] * note_phase) + 0.22 * sin(TAU * bass_notes[note_index] * 2.0 * note_phase)) * exp(-note_phase * 4.8) * 0.24
        var bar_index := int(floor(t / 2.0)) % 4
        var chord_phase := fposmod(t, 0.5)
        if chord_phase < 0.28:
            var root := chord_roots[bar_index]
            sample += (sin(TAU * root * chord_phase) + sin(TAU * root * 1.19 * chord_phase) + sin(TAU * root * 1.5 * chord_phase)) * exp(-chord_phase * 7.0) * 0.055
        var melody_index := int(floor(t / 0.5)) % melody.size()
        var melody_phase := fposmod(t, 0.5)
        if melody_phase > 0.12 and melody_phase < 0.38:
            var local_phase := melody_phase - 0.12
            sample += (sin(TAU * melody[melody_index] * local_phase) + 0.25 * sin(TAU * melody[melody_index] * 2.0 * local_phase)) * exp(-local_phase * 8.0) * 0.08
        sample = tanh(sample * 1.35) * 0.78
        data.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
    var stream := AudioStreamWAV.new()
    stream.data = data
    stream.mix_rate = SAMPLE_RATE
    stream.format = AudioStreamWAV.FORMAT_16_BITS
    stream.stereo = false
    stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
    stream.loop_begin = 0
    stream.loop_end = count
    return stream
