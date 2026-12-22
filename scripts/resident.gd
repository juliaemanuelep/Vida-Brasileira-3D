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
var humanoid_skeleton: Skeleton3D
var humanoid_bones: Dictionary = {}

func _ready() -> void:
	_build_resident()

func _build_resident() -> void:
	visual_root = Node3D.new()
	add_child(visual_root)
	if _install_humanoid_model():
		return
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

func _install_humanoid_model() -> bool:
	var packed := load("res://models/humanoid_character.glb") as PackedScene
	if packed == null:
		push_warning("Modelo humanoide não foi importado; usando morador provisório.")
		return false
	var model := packed.instantiate() as Node3D
	if model == null:
		return false
	model.name = "ModeloHumanoide"
	model.scale = Vector3(0.88, 0.88, 0.88)
	visual_root.add_child(model)
	humanoid_skeleton = _find_skeleton(model)
	if humanoid_skeleton != null:
		for bone_name in ["thigh_l", "thigh_r", "upperarm_l", "upperarm_r", "lowerarm_l", "lowerarm_r", "spine_02", "neck_01", "Head"]:
			var bone_index := humanoid_skeleton.find_bone(bone_name)
			if bone_index >= 0:
				humanoid_bones[bone_name] = bone_index
	_apply_resident_appearance(model)
	return true

func _apply_resident_appearance(model: Node3D) -> void:
	var palette := [
		resident_color,
		Color(0.12, 0.34, 0.52),
		Color(0.48, 0.20, 0.16),
		Color(0.20, 0.38, 0.24),
		Color(0.34, 0.28, 0.48)
	]
	var variant := int(get_instance_id() % palette.size())
	for node in _collect_meshes(model):
		var mesh_node := node as MeshInstance3D
		if mesh_node == null:
			continue
		if mesh_node.name == "SuperHero_Male":
			var clothing := StandardMaterial3D.new()
			clothing.albedo_color = palette[variant]
			clothing.roughness = 0.86
			mesh_node.material_override = clothing
		elif mesh_node.name == "Face":
			var skin := StandardMaterial3D.new()
			skin.albedo_color = Color(0.62, 0.39, 0.27).lerp(resident_color, 0.16)
			skin.roughness = 0.9
			mesh_node.material_override = skin
	var height_variation := 0.94 + float((get_instance_id() / 7) % 13) / 100.0
	model.scale = Vector3(0.88, 0.88 * height_variation, 0.88)

func _collect_meshes(node: Node) -> Array[Node]:
	var found: Array[Node] = []
	for child in node.get_children():
		if child is MeshInstance3D:
			found.append(child)
		found.append_array(_collect_meshes(child))
	return found

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null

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
	if is_instance_valid(left_leg) and is_instance_valid(right_leg):
		left_leg.rotation.x = lerpf(left_leg.rotation.x, swing, blend)
		right_leg.rotation.x = lerpf(right_leg.rotation.x, -swing, blend)
	if is_instance_valid(left_arm) and is_instance_valid(right_arm):
		left_arm.rotation.x = lerpf(left_arm.rotation.x, -swing * 0.72, blend)
		right_arm.rotation.x = lerpf(right_arm.rotation.x, swing * 0.72, blend)
	var body_bob := sin(walk_time * 2.0) * 0.025 if moving else breath
	visual_root.position.y = lerpf(visual_root.position.y, body_bob, minf(1.0, delta * 7.0))
	if is_instance_valid(humanoid_skeleton):
		for bone_name in humanoid_bones:
			var bone_index: int = humanoid_bones[bone_name]
			var angle := 0.0
			match bone_name:
				"thigh_l": angle = swing
				"thigh_r": angle = -swing
				"upperarm_l": angle = -swing * 0.65
				"upperarm_r": angle = swing * 0.65
				"lowerarm_l": angle = -0.08 + swing * 0.10
				"lowerarm_r": angle = -0.08 - swing * 0.10
				"spine_02": angle = breath * 0.7 if not moving else 0.0
				"neck_01": angle = sin(idle_time * 1.2) * 0.018
				"Head": angle = sin(idle_time * 1.2 + 0.5) * 0.012
			humanoid_skeleton.set_bone_pose_rotation(bone_index, Quaternion(Vector3.RIGHT, angle))
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()
