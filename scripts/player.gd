extends CharacterBody3D

const SPEED := 5.0
const JUMP_VELOCITY := 4.5
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var move_vector := Vector2.ZERO
var look_touch_id := -1
var last_touch_position := Vector2.ZERO
var camera_pivot: Node3D

func _ready() -> void:
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	var visual := MeshInstance3D.new()
	visual.mesh = capsule
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.18, 0.34, 0.52)
	visual.material_override = material
	visual.position.y = 0.9
	add_child(visual)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 1.8
	collision.shape = shape
	collision.position.y = 0.9
	add_child(collision)

	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.55, 0)
	add_child(camera_pivot)
	var arm := SpringArm3D.new()
	arm.spring_length = 6.0
	arm.rotation_degrees.x = -12
	camera_pivot.add_child(arm)
	var camera := Camera3D.new()
	camera.current = true
	arm.add_child(camera)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		if Input.is_action_just_pressed("ui_accept"):
			velocity.y = JUMP_VELOCITY

	var input_vector := Vector2.ZERO
	input_vector.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	input_vector.y = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	input_vector += move_vector
	input_vector = input_vector.limit_length(1.0)

	var basis := camera_pivot.global_transform.basis
	var forward := -basis.z
	var right := basis.x
	var direction := (right * input_vector.x + forward * -input_vector.y)
	direction.y = 0
	direction = direction.normalized()
	if direction.length() > 0.01:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 8.0)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0, SPEED * 5.0 * delta)
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.45:
			look_touch_id = event.index
			last_touch_position = event.position
		elif not event.pressed and event.index == look_touch_id:
			look_touch_id = -1
	elif event is InputEventScreenDrag and event.index == look_touch_id:
		var delta := event.position - last_touch_position
		last_touch_position = event.position
		camera_pivot.rotation.y -= delta.x * 0.006
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x - delta.y * 0.004, -0.65, 0.25)
