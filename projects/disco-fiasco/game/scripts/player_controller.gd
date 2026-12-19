extends CharacterBody3D
class_name FrequencyRunner

signal pulse_requested

const AssetForge = preload("res://scripts/asset_forge.gd")
var runner_parts: Dictionary = {}

@export var move_speed := 6.4
@export var acceleration := 22.0
@export var jump_velocity := 7.0
var look_sensitivity := 0.003
var camera_pivot: Node3D
var camera: Camera3D
var gravity := 18.0
var dash_cooldown := 0.0
var dash_time := 0.0
var dash_direction := Vector3.ZERO
var dash_speed := 17.0

func _ready() -> void:
    _build_body()
    _build_camera()

func _build_body() -> void:
    runner_parts = AssetForge.build_runner(self)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 1.8
    collision.shape = shape
    collision.position.y = 0.92
    add_child(collision)

func _build_camera() -> void:
    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 1.55, 0)
    add_child(camera_pivot)
    camera = Camera3D.new()
    camera.position = Vector3(0, 1.1, 5.2)
    # Godot cameras look along local -Z: positive X rotation points the lens down.
    # The previous negative pitch aimed above the horizon and hid the whole district.
    camera.rotation.x = deg_to_rad(16)
    camera.current = true
    camera_pivot.add_child(camera)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        camera_pivot.rotate_y(-event.relative.x * look_sensitivity)
        camera.rotate_x(-event.relative.y * look_sensitivity)
        camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-55), deg_to_rad(35))
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventScreenDrag:
        camera_pivot.rotate_y(-event.relative.x * look_sensitivity * 1.7)
        camera.rotate_x(-event.relative.y * look_sensitivity * 1.7)
        camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-55), deg_to_rad(35))

func _physics_process(delta: float) -> void:
    dash_cooldown = maxf(0.0, dash_cooldown - delta)
    dash_time = maxf(0.0, dash_time - delta)
    var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var basis := camera_pivot.global_transform.basis
    var direction := (basis.x * input_vec.x + basis.z * input_vec.y)
    direction.y = 0
    direction = direction.normalized()
    if Input.is_action_just_pressed("groove_dash") and dash_cooldown <= 0.0:
        dash_direction = direction if direction.length() > 0.1 else -camera_pivot.global_transform.basis.z
        dash_direction.y = 0
        dash_direction = dash_direction.normalized()
        dash_time = 0.2
        dash_cooldown = 1.35
    if dash_time > 0.0:
        velocity.x = dash_direction.x * dash_speed
        velocity.z = dash_direction.z * dash_speed
    else:
        velocity.x = move_toward(velocity.x, direction.x * move_speed, acceleration * delta)
        velocity.z = move_toward(velocity.z, direction.z * move_speed, acceleration * delta)
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_velocity
    if Input.is_action_just_pressed("pulse"):
        pulse_requested.emit()
    move_and_slide()
    _animate_runner()

func _animate_runner() -> void:
    if runner_parts.is_empty():
        return
    var horizontal_speed := Vector2(velocity.x, velocity.z).length()
    var stride := sin(Time.get_ticks_msec() * 0.014) * clampf(horizontal_speed / move_speed, 0.0, 1.0)
    var arm_a: Node3D = runner_parts.get("left_arm")
    var arm_b: Node3D = runner_parts.get("right_arm")
    var leg_a: Node3D = runner_parts.get("left_leg")
    var leg_b: Node3D = runner_parts.get("right_leg")
    if is_instance_valid(arm_a): arm_a.rotation.x = -stride * 0.48
    if is_instance_valid(arm_b): arm_b.rotation.x = stride * 0.48
    if is_instance_valid(leg_a): leg_a.rotation.x = stride * 0.58
    if is_instance_valid(leg_b): leg_b.rotation.x = -stride * 0.58
