extends CharacterBody3D

@export var move_speed := 5.0
@export var gravity := 18.0
var mobile_direction := Vector2.ZERO

func _ready() -> void:
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.42
	body_mesh.height = 1.8
	var visual := MeshInstance3D.new()
	visual.mesh = body_mesh
	var uniform := StandardMaterial3D.new()
	uniform.albedo_color = Color(0.28, 0.34, 0.23)
	visual.material_override = uniform
	visual.position.y = 0.9
	add_child(visual)

	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)

	var camera := Camera3D.new()
	camera.position = Vector3(0, 5.0, 8.0)
	camera.rotation_degrees = Vector3(-24, 0, 0)
	camera.current = true
	add_child(camera)

func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if mobile_direction.length() > 0.1:
		input_dir = mobile_direction
	var direction := (global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()
