extends AnimatableBody3D

@export var speed := 5.0
@export var lane_x := 2.8
@export var start_z := -44.0
@export var end_z := 44.0
@export var travel_direction := 1.0
@export var car_color := Color(0.72, 0.18, 0.12)
@export var signal_controller: Node
@export var stop_line_z := 0.0
@export var stop_distance := 8.0

const FOLLOW_DISTANCE := 7.0
const LANE_TOLERANCE := 1.2

func _ready() -> void:
	add_to_group("traffic_cars")
	_build_visual()

func _build_visual() -> void:
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(1.65, 0.75, 3.5)
	body.mesh = body_mesh
	body.position.y = 0.72
	var paint := StandardMaterial3D.new()
	paint.albedo_color = car_color
	paint.roughness = 0.4
	body.material_override = paint
	add_child(body)

	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.3, 0.5, 1.7)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 1.3, -0.1)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.12, 0.22, 0.28)
	cabin.material_override = glass
	add_child(cabin)

	var window_material := StandardMaterial3D.new()
	window_material.albedo_color = Color(0.16, 0.28, 0.34)
	window_material.roughness = 0.24
	window_material.metallic = 0.12
	_add_detail_box("Vidro lateral esquerdo", Vector3(-0.665, 1.31, -0.10), Vector3(0.025, 0.34, 1.28), window_material)
	_add_detail_box("Vidro lateral direito", Vector3(0.665, 1.31, -0.10), Vector3(0.025, 0.34, 1.28), window_material)
	_add_detail_box("Parabrisa", Vector3(0, 1.31, 0.78), Vector3(1.12, 0.34, 0.025), window_material)
	_add_detail_box("Vidro traseiro", Vector3(0, 1.31, -0.98), Vector3(1.12, 0.34, 0.025), window_material)

	var tire_material := StandardMaterial3D.new()
	tire_material.albedo_color = Color(0.025, 0.028, 0.032)
	tire_material.roughness = 0.98
	var hub_material := StandardMaterial3D.new()
	hub_material.albedo_color = Color(0.48, 0.50, 0.52)
	hub_material.metallic = 0.72
	hub_material.roughness = 0.32
	for side in [-1.0, 1.0]:
		for axle_z in [-1.08, 1.08]:
			_add_wheel(Vector3(side * 0.83, 0.38, axle_z), tire_material, hub_material)

	var front_lights := StandardMaterial3D.new()
	front_lights.albedo_color = Color(1.0, 0.88, 0.58)
	front_lights.emission_enabled = true
	front_lights.emission = Color(1.0, 0.78, 0.42) * 0.35
	var rear_lights := StandardMaterial3D.new()
	rear_lights.albedo_color = Color(0.55, 0.025, 0.018)
	rear_lights.emission_enabled = true
	rear_lights.emission = Color(0.65, 0.025, 0.012) * 0.25
	for side in [-1.0, 1.0]:
		_add_detail_box("Farol", Vector3(side * 0.57, 0.69, 1.765), Vector3(0.28, 0.16, 0.035), front_lights)
		_add_detail_box("Lanterna traseira", Vector3(side * 0.57, 0.69, -1.765), Vector3(0.24, 0.15, 0.035), rear_lights)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.8, 1.35, 3.7)
	collision.shape = shape
	collision.position.y = 0.72
	add_child(collision)


func _add_detail_box(label: String, pos: Vector3, dimensions: Vector3, material: Material) -> void:
	var detail := MeshInstance3D.new()
	detail.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	detail.mesh = mesh
	detail.position = pos
	detail.material_override = material
	add_child(detail)

func _add_wheel(pos: Vector3, tire_material: Material, hub_material: Material) -> void:
	var tire := MeshInstance3D.new()
	tire.name = "Pneu"
	var tire_mesh := CylinderMesh.new()
	tire_mesh.top_radius = 0.34
	tire_mesh.bottom_radius = 0.34
	tire_mesh.height = 0.18
	tire.mesh = tire_mesh
	tire.position = pos
	tire.rotation.z = PI * 0.5
	tire.material_override = tire_material
	add_child(tire)

	var hub := MeshInstance3D.new()
	hub.name = "Calota"
	var hub_mesh := CylinderMesh.new()
	hub_mesh.top_radius = 0.17
	hub_mesh.bottom_radius = 0.17
	hub_mesh.height = 0.19
	hub.mesh = hub_mesh
	hub.position = pos
	hub.rotation.z = PI * 0.5
	hub.material_override = hub_material
	add_child(hub)

func _distance_to_car_ahead() -> float:
	var nearest_gap := INF
	for other in get_tree().get_nodes_in_group("traffic_cars"):
		if other == self or not is_instance_valid(other):
			continue
		if absf(other.lane_x - lane_x) > LANE_TOLERANCE:
			continue
		if signf(other.travel_direction) != signf(travel_direction):
			continue
		var gap: float = (other.global_position.z - global_position.z) * travel_direction
		if gap > 0.0:
			nearest_gap = minf(nearest_gap, gap)
	return nearest_gap

func _can_wrap_to_start() -> bool:
	for other in get_tree().get_nodes_in_group("traffic_cars"):
		if other == self or not is_instance_valid(other):
			continue
		if absf(other.lane_x - lane_x) > LANE_TOLERANCE:
			continue
		if signf(other.travel_direction) != signf(travel_direction):
			continue
		if absf(other.global_position.z - start_z) < FOLLOW_DISTANCE:
			return false
	return true

func _physics_process(delta: float) -> void:
	var gap := _distance_to_car_ahead()
	var allowed_speed := speed
	if gap < FOLLOW_DISTANCE:
		allowed_speed = 0.0
	elif gap < FOLLOW_DISTANCE + 5.0:
		allowed_speed = speed * clampf((gap - FOLLOW_DISTANCE) / 5.0, 0.0, 1.0)

	if is_instance_valid(signal_controller):
		if travel_direction > 0.0 and position.z < stop_line_z and position.z > stop_line_z - stop_distance:
			if not bool(signal_controller.get("forward_go")):
				allowed_speed = 0.0
		elif travel_direction < 0.0 and position.z > stop_line_z and position.z < stop_line_z + stop_distance:
			if not bool(signal_controller.get("reverse_go")):
				allowed_speed = 0.0

	position.z += allowed_speed * travel_direction * delta

	var reached_end := position.z >= end_z if travel_direction > 0.0 else position.z <= end_z
	if reached_end:
		if _can_wrap_to_start():
			position.z = start_z
		else:
			position.z = end_z
