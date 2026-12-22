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
var idle_time := 0.0

func _ready() -> void:
	_build_resident()

func _build_resident() -> void:
	visual_root = Node3D.new()
	add_child(visual_root)
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.68, 0.43, 0.31)
	skin.roughness = 0.9
	var shirt := StandardMaterial3D.new()
	shirt.albedo_color = resident_color
	shirt.roughness = 0.92
	var detail := StandardMaterial3D.new()
	detail.albedo_color = resident_color.lightened(0.18)
	var pants := StandardMaterial3D.new()
	pants.albedo_color = Color(0.12, 0.13, 0.16)
	var hair := StandardMaterial3D.new()
	hair.albedo_color = Color(0.08, 0.055, 0.035)
	var eyes := StandardMaterial3D.new()
	eyes.albedo_color = Color(0.025, 0.018, 0.014)
	var shoes := StandardMaterial3D.new()
	shoes.albedo_color = Color(0.035, 0.04, 0.05)
	_add_capsule("Tronco", Vector3(0, 1.08, 0), 0.21, 0.82, shirt)
	_add_capsule("Pescoco", Vector3(0, 1.48, 0), 0.08, 0.18, skin)
	_add_sphere("Cabeca", Vector3(0, 1.68, 0), 0.18, skin)
	_add_sphere("Cabelo", Vector3(0, 1.80, -0.015), 0.185, hair)
	_add_sphere("CabeloLateralE", Vector3(-0.15, 1.70, -0.005), 0.065, hair)
	_add_sphere("CabeloLateralD", Vector3(0.15, 1.70, -0.005), 0.065, hair)
	_add_sphere("OrelhaE", Vector3(-0.176, 1.66, 0), 0.032, skin)
	_add_sphere("OrelhaD", Vector3(0.176, 1.66, 0), 0.032, skin)
	_add_sphere("OlhoE", Vector3(-0.061, 1.69, 0.166), 0.012, eyes)
	_add_sphere("OlhoD", Vector3(0.061, 1.69, 0.166), 0.012, eyes)
	_add_box("SobrancelhaE", Vector3(-0.061, 1.718, 0.164), Vector3(0.042, 0.009, 0.012), hair)
	_add_box("SobrancelhaD", Vector3(0.061, 1.718, 0.164), Vector3(0.042, 0.009, 0.012), hair)
	_add_sphere("Nariz", Vector3(0, 1.655, 0.184), 0.018, skin)
	_add_box("Gola", Vector3(0, 1.43, 0.19), Vector3(0.12, 0.055, 0.025), detail)
	_add_box("BolsoCamisa", Vector3(0.105, 1.16, 0.205), Vector3(0.07, 0.10, 0.018), detail)
	left_arm = _add_limb("BracoEsquerdo", Vector3(-0.25, 1.34, 0), Vector3(-0.34, 0.68, 0), 0.075, shirt)
	right_arm = _add_limb("BracoDireito", Vector3(0.25, 1.34, 0), Vector3(0.34, 0.68, 0), 0.075, shirt)
	_add_sphere("MaoEsquerda", Vector3(-0.34, 0.64, 0), 0.075, skin)
	_add_sphere("MaoDireita", Vector3(0.34, 0.64, 0), 0.075, skin)
	left_leg = _add_limb("PernaEsquerda", Vector3(-0.12, 0.68, 0), Vector3(-0.13, 0.1, 0), 0.095, pants)
	right_leg = _add_limb("PernaDireita", Vector3(0.12, 0.68, 0), Vector3(0.13, 0.1, 0), 0.095, pants)
	_add_box("TenisE", Vector3(-0.13, 0.075, 0.09), Vector3(0.20, 0.13, 0.31), shoes)
	_add_box("TenisD", Vector3(0.13, 0.075, 0.09), Vector3(0.20, 0.13, 0.31), shoes)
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

func _add_box(label: String, pos: Vector3, dimensions: Vector3, material: Material) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	node.mesh = mesh
	node.position = pos
	node.material_override = material
	visual_root.add_child(node)

func _add_limb(label: String, from: Vector3, to: Vector3, radius: float, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = from.distance_to(to) + radius * 1.5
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
	var swing := sin(walk_time) * 0.38 if moving else 0.0
	idle_time += delta
	var breath := sin(idle_time * 1.7) * 0.008
	var blend := minf(1.0, delta * 9.0)
	left_leg.rotation.x = lerpf(left_leg.rotation.x, swing, blend)
	right_leg.rotation.x = lerpf(right_leg.rotation.x, -swing, blend)
	left_arm.rotation.x = lerpf(left_arm.rotation.x, -swing * 0.72, blend)
	right_arm.rotation.x = lerpf(right_arm.rotation.x, swing * 0.72, blend)
	var body_bob := sin(walk_time * 2.0) * 0.025 if moving else breath
	visual_root.position.y = lerpf(visual_root.position.y, body_bob, minf(1.0, delta * 7.0))
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()
