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

const FOLLOW_DISTANCE := 8.0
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

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.8, 1.35, 3.7)
	collision.shape = shape
	collision.position.y = 0.72
	add_child(collision)

func _has_car_ahead() -> bool:
	for other in get_tree().get_nodes_in_group("traffic_cars"):
		if other == self or not is_instance_valid(other):
			continue
		if absf(other.lane_x - lane_x) > LANE_TOLERANCE:
			continue
		if signf(other.travel_direction) != signf(travel_direction):
			continue
		var gap := (other.global_position.z - global_position.z) * travel_direction
		if gap > 0.0 and gap < FOLLOW_DISTANCE:
			return true
	return false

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

func _process(delta: float) -> void:
	var allowed := not _has_car_ahead()
	if is_instance_valid(signal_controller):
		if travel_direction > 0.0 and position.z < stop_line_z and position.z > stop_line_z - stop_distance:
			allowed = allowed and bool(signal_controller.get("forward_go"))
		elif travel_direction < 0.0 and position.z > stop_line_z and position.z < stop_line_z + stop_distance:
			allowed = allowed and bool(signal_controller.get("reverse_go"))

	if allowed:
		position.z += speed * travel_direction * delta

	if travel_direction > 0.0 and position.z > end_z:
		if _can_wrap_to_start():
			position.z = start_z
		else:
			position.z = end_z
	elif travel_direction < 0.0 and position.z < end_z:
		if _can_wrap_to_start():
			position.z = start_z
		else:
			position.z = end_z
