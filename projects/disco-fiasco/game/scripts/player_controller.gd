extends CharacterBody3D
class_name FrequencyRunner

signal health_changed(value: float)
signal fired

@export var move_speed := 6.4
@export var acceleration := 22.0
@export var jump_velocity := 7.0
@export var max_health := 100.0
var health := 100.0
var look_sensitivity := 0.003
var camera_pivot: Node3D
var camera: Camera3D
var gravity := 18.0

func _ready() -> void:
    health = max_health
    _build_body()
    _build_camera()

func _build_body() -> void:
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    var body_mesh := MeshInstance3D.new()
    body_mesh.mesh = capsule
    body_mesh.position.y = 0.92
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.95, 0.55, 0.19)
    material.metallic = 0.22
    material.roughness = 0.38
    body_mesh.material_override = material
    add_child(body_mesh)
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
    camera.rotation.x = deg_to_rad(-9)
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
    var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var basis := camera_pivot.global_transform.basis
    var direction := (basis.x * input_vec.x + -basis.z * input_vec.y)
    direction.y = 0
    direction = direction.normalized()
    velocity.x = move_toward(velocity.x, direction.x * move_speed, acceleration * delta)
    velocity.z = move_toward(velocity.z, direction.z * move_speed, acceleration * delta)
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_velocity
    move_and_slide()

func take_damage(amount: float) -> void:
    health = maxf(0.0, health - amount)
    health_changed.emit(health)

func fire() -> void:
    fired.emit()
