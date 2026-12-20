extends Node3D

@export var speed := 5.0
@export var lane_x := 2.8
@export var start_z := -44.0
@export var end_z := 44.0
@export var travel_direction := 1.0
@export var car_color := Color(0.72, 0.18, 0.12)
@export var signal_controller: Node
@export var stop_line_z := 0.0
@export var stop_distance := 8.0

func _ready() -> void:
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

	var collision := AnimatableBody3D.new()
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.8, 1.3, 3.6)
	shape_node.shape = shape
	shape_node.position.y = 0.7
	collision.add_child(shape_node)
	add_child(collision)

func _process(delta: float) -> void:
	var allowed := true
	if is_instance_valid(signal_controller):
		if travel_direction > 0.0 and position.z < stop_line_z and position.z > stop_line_z - stop_distance:
			allowed = bool(signal_controller.get("forward_go"))
		elif travel_direction < 0.0 and position.z > stop_line_z and position.z < stop_line_z + stop_distance:
			allowed = bool(signal_controller.get("reverse_go"))
	if allowed:
		position.z += speed * travel_direction * delta
	if travel_direction > 0.0 and position.z > end_z:
		position.z = start_z
	elif travel_direction < 0.0 and position.z < end_z:
		position.z = start_z
