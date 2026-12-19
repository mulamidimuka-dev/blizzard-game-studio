extends CharacterBody3D
class_name FrequencyRaider

signal defeated
@export var max_health := 65.0
@export var move_speed := 2.4
@export var attack_range := 2.1
var health := 65.0
var target: Node3D
var attack_clock := 0.0
var gravity := 18.0

func _ready() -> void:
    health = max_health
    var mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.48
    capsule.height = 1.9
    mesh.mesh = capsule
    mesh.position.y = 0.95
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.22, 0.55, 0.58)
    mat.metallic = 0.35
    mat.roughness = 0.42
    mesh.material_override = mat
    add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.48
    shape.height = 1.9
    collision.shape = shape
    collision.position.y = 0.95
    add_child(collision)

func _physics_process(delta: float) -> void:
    if not is_instance_valid(target):
        return
    var to_target := target.global_position - global_position
    to_target.y = 0
    if to_target.length() > attack_range:
        var dir := to_target.normalized()
        velocity.x = dir.x * move_speed
        velocity.z = dir.z * move_speed
        look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z))
    else:
        velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
        attack_clock += delta
        if attack_clock >= 1.5:
            attack_clock = 0.0
            if target.has_method("take_damage"):
                target.take_damage(8.0)
    if not is_on_floor():
        velocity.y -= gravity * delta
    move_and_slide()

func take_damage(amount: float) -> void:
    health -= amount
    if health <= 0.0:
        defeated.emit()
        queue_free()
