extends CharacterBody3D

@export var walk_speed := 1.35
@export var patrol_points := PackedVector3Array()
@export var resident_color := Color(0.48, 0.25, 0.18)
var target_index := 0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var visual_root: Node3D
var left_leg: MeshInstance3D
var right_leg: MeshInstance3D
var left_arm: MeshInstance3D
var right_arm: MeshInstance3D
var walk_time := 0.0

func _ready() -> void:
	_build_resident()

func _build_resident() -> void:
	visual_root = Node3D.new()
	add_child(visual_root)
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.68, 0.43, 0.31)
	var shirt := StandardMaterial3D.new()
	shirt.albedo_color = resident_color
	var pants := StandardMaterial3D.new()
	pants.albedo_color = Color(0.12, 0.13, 0.16)
	var hair := StandardMaterial3D.new()
	hair.albedo_color = Color(0.08, 0.055, 0.035)
	_add_capsule("Tronco", Vector3(0, 1.08, 0), 0.21, 0.82, shirt)
	_add_capsule("Pescoco", Vector3(0, 1.48, 0), 0.08, 0.18, skin)
	_add_sphere("Cabeca", Vector3(0, 1.68, 0), 0.18, skin)
	_add_sphere("Cabelo", Vector3(0, 1.80, -0.015), 0.185, hair)
	left_arm = _add_limb("BracoEsquerdo", Vector3(-0.25, 1.34, 0), Vector3(-0.34, 0.68, 0), 0.075, shirt)
	right_arm = _add_limb("BracoDireito", Vector3(0.25, 1.34, 0), Vector3(0.34, 0.68, 0), 0.075, shirt)
	_add_sphere("MaoEsquerda", Vector3(-0.34, 0.64, 0), 0.075, skin)
	_add_sphere("MaoDireita", Vector3(0.34, 0.64, 0), 0.075, skin)
	left_leg = _add_limb("PernaEsquerda", Vector3(-0.12, 0.68, 0), Vector3(-0.13, 0.1, 0), 0.095, pants)
	right_leg = _add_limb("PernaDireita", Vector3(0.12, 0.68, 0), Vector3(0.13, 0.1, 0), 0.095, pants)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.28
	shape.height = 1.65
	collision.shape = shape
	collision.position.y = 0.82
	add_child(collision)

func _add_capsule(label: String, pos: Vector3, radius: float, height: float, material: Material) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	node.mesh = mesh
	node.position = pos
	node.material_override = material
	visual_root.add_child(node)

func _add_sphere(label: String, pos: Vector3, radius: float, material: Material) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	node.mesh = mesh
	node.position = pos
	node.material_override = material
	visual_root.add_child(node)

func _add_limb(label: String, from: Vector3, to: Vector3, radius: float, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = from.distance_to(to)
	node.mesh = mesh
	node.position = (from + to) * 0.5
	node.look_at(node.position + (to - from).normalized(), Vector3.FORWARD)
	node.rotate_object_local(Vector3.RIGHT, PI * 0.5)
	node.material_override = material
	visual_root.add_child(node)
	return node

func _physics_process(delta: float) -> void:
	if patrol_points.is_empty():
		return
	var target: Vector3 = patrol_points[target_index]
	var offset := target - global_position
	offset.y = 0.0
	var moving := offset.length() >= 0.45
	if not moving:
		target_index = (target_index + 1) % patrol_points.size()
		velocity.x = move_toward(velocity.x, 0.0, walk_speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed * 5.0 * delta)
	else:
		var direction := offset.normalized()
		velocity.x = direction.x * walk_speed
		velocity.z = direction.z * walk_speed
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 4.0)
		walk_time += delta * 7.0
		var swing := sin(walk_time) * 0.42
		left_leg.rotation.x = swing
		right_leg.rotation.x = -swing
		left_arm.rotation.x = -swing * 0.7
		right_arm.rotation.x = swing * 0.7
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()
