extends CharacterBody3D

@export var walk_speed := 1.35
@export var patrol_points := PackedVector3Array()
var target_index := 0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _physics_process(delta: float) -> void:
	if patrol_points.is_empty():
		return
	var target: Vector3 = patrol_points[target_index]
	var offset := target - global_position
	offset.y = 0.0
	if offset.length() < 0.45:
		target_index = (target_index + 1) % patrol_points.size()
		return
	var direction := offset.normalized()
	velocity.x = direction.x * walk_speed
	velocity.z = direction.z * walk_speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 4.0)
	move_and_slide()
