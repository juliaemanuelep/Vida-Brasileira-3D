extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const RESIDENT_SCRIPT = preload("res://scripts/resident.gd")
const VEHICLE_SCRIPT = preload("res://scripts/vehicle.gd")
const TRAFFIC_SCRIPT = preload("res://scripts/traffic_car.gd")
const TRAFFIC_LIGHT_SCRIPT = preload("res://scripts/traffic_light.gd")

func _ready() -> void:
	_build_environment()
	_build_city()
	_build_player()

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.20, 0.42, 0.67)
	sky_material.sky_horizon_color = Color(0.72, 0.79, 0.84)
	sky_material.ground_bottom_color = Color(0.18, 0.20, 0.19)
	sky_material.ground_horizon_color = Color(0.55, 0.59, 0.58)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.72
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.05
	environment.tonemap_white = 5.0
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.68, 0.76, 0.82)
	environment.fog_density = 0.0018
	environment.fog_sun_scatter = 0.18
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 1.04
	environment.adjustment_contrast = 1.08
	environment.adjustment_saturation = 1.12
	world.environment = environment
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.35
	sun.light_color = Color(1.0, 0.91, 0.78)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 85.0
	sun.directional_shadow_fade_start = 0.82
	add_child(sun)

func _build_city() -> void:
	_add_box("Terreno", Vector3(0, -0.35, 0), Vector3(100, 0.5, 100), Color(0.22, 0.34, 0.23), true)
	_add_world_boundaries()
	_add_box("Rua", Vector3(0, -0.06, 0), Vector3(12, 0.12, 100), Color(0.12, 0.13, 0.14), false)
	_add_box("Calcada esquerda", Vector3(-8, 0.02, 0), Vector3(4, 0.2, 100), Color(0.55, 0.54, 0.50), true)
	_add_box("Calcada direita", Vector3(8, 0.02, 0), Vector3(4, 0.2, 100), Color(0.62, 0.61, 0.57), true)
	_add_box("Faixa de grama oeste", Vector3(-12.1, -0.02, 0), Vector3(4.0, 0.12, 100), Color(0.25, 0.38, 0.22), false)
	_add_box("Faixa de grama leste", Vector3(12.1, -0.02, 0), Vector3(4.0, 0.12, 100), Color(0.25, 0.38, 0.22), false)
	for z in range(-46, 50, 4):
		_add_box("Junta calcada oeste", Vector3(-8.0, 0.126, float(z)), Vector3(3.9, 0.012, 0.035), Color(0.43, 0.44, 0.42), false)
		_add_box("Junta calcada leste", Vector3(8.0, 0.126, float(z)), Vector3(3.9, 0.012, 0.035), Color(0.43, 0.44, 0.42), false)

	for z in range(-42, 50, 8):
		_add_box("Faixa", Vector3(0, 0.015, z), Vector3(0.16, 0.025, 3.2), Color(0.92, 0.89, 0.72), false)

	for i in range(6):
		var z := -35.0 + float(i) * 14.0
		_add_building(Vector3(-15.5, 0, z), Color(0.72, 0.48, 0.34) if i % 2 == 0 else Color(0.76, 0.70, 0.55), 5.0 + float(i % 3))
		_add_building(Vector3(15.5, 0, z + 5.0), Color(0.70, 0.72, 0.68) if i % 2 == 0 else Color(0.78, 0.61, 0.42), 5.5 + float((i + 1) % 3))

	_add_box("Praca", Vector3(0, 0.03, -48), Vector3(25, 0.2, 18), Color(0.28, 0.42, 0.27), true)
	_add_box("Ponto de onibus", Vector3(-5.5, 1.3, -43), Vector3(0.15, 2.6, 5), Color(0.18, 0.30, 0.38), false)
	_add_workplace()
	_add_food_stall()
	_add_rest_area()
	_add_delivery_point()
	_add_rental_room()
	_add_parked_car()
	_add_traffic()
	_add_residents()
	_add_street_furniture()
	_add_crosswalk()

func _add_world_boundaries() -> void:
	_add_invisible_wall("Limite Norte", Vector3(0, 2.0, -50.5), Vector3(102, 4.0, 1.0))
	_add_invisible_wall("Limite Sul", Vector3(0, 2.0, 50.5), Vector3(102, 4.0, 1.0))
	_add_invisible_wall("Limite Oeste", Vector3(-50.5, 2.0, 0), Vector3(1.0, 4.0, 102))
	_add_invisible_wall("Limite Leste", Vector3(50.5, 2.0, 0), Vector3(1.0, 4.0, 102))

func _add_invisible_wall(label: String, pos: Vector3, dimensions: Vector3) -> void:
	var wall := StaticBody3D.new()
	wall.name = label
	wall.position = pos
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	wall.add_child(collision)
	add_child(wall)

func _add_food_stall() -> void:
	_add_box("Barraca de comida", Vector3(8.2, 1.0, 12.0), Vector3(2.4, 2.0, 2.4), Color(0.66, 0.30, 0.16), true)
	_add_box("Balcao da comida", Vector3(6.8, 0.75, 12.0), Vector3(0.35, 0.9, 2.0), Color(0.38, 0.22, 0.13), false)
	_add_box("Cobertura da barraca", Vector3(8.2, 2.15, 12.0), Vector3(3.0, 0.18, 3.0), Color(0.78, 0.68, 0.34), false)

func _add_rest_area() -> void:
	_add_box("Banco da praca", Vector3(0.0, 0.55, -43.0), Vector3(2.4, 0.18, 0.65), Color(0.36, 0.20, 0.12), false)
	_add_box("Encosto do banco", Vector3(0.0, 0.95, -43.28), Vector3(2.4, 0.7, 0.16), Color(0.36, 0.20, 0.12), false)

func _add_delivery_point() -> void:
	_add_box("Ponto de entregas", Vector3(-9.1, 1.0, -8.0), Vector3(2.2, 2.0, 2.2), Color(0.28, 0.36, 0.20), true)
	_add_box("Balcao entregas", Vector3(-7.9, 0.8, -8.0), Vector3(0.35, 0.9, 2.0), Color(0.40, 0.25, 0.14), false)

func _add_rental_room() -> void:
	_add_box("Pousada", Vector3(15.5, 1.5, -25.0), Vector3(6.5, 3.0, 7.0), Color(0.67, 0.58, 0.44), true)
	_add_box("Porta pousada", Vector3(15.5, 1.0, -21.4), Vector3(1.0, 2.0, 0.12), Color(0.22, 0.13, 0.08), false)
	_add_box("Placa pousada", Vector3(15.5, 2.5, -28.6), Vector3(2.0, 0.55, 0.12), Color(0.12, 0.32, 0.48), false)

func _add_parked_car() -> void:
	var car := CharacterBody3D.new()
	car.name = "CarroDirigivel"
	car.set_script(VEHICLE_SCRIPT)
	car.position = Vector3(-3.2, 0.0, 5.0)
	add_child(car)

func _add_traffic() -> void:
	var traffic_light := Node3D.new()
	traffic_light.name = "SemaforoPrincipal"
	traffic_light.set_script(TRAFFIC_LIGHT_SCRIPT)
	traffic_light.position = Vector3(5.4, 0.0, 0.0)
	add_child(traffic_light)

	var colors := [Color(0.72, 0.18, 0.12), Color(0.78, 0.76, 0.65), Color(0.12, 0.36, 0.58)]
	var lanes := [-2.8, 2.8, -2.8]
	var positions := [-40.0, 40.0, -20.0]
	for i in range(3):
		var traffic_car := AnimatableBody3D.new()
		traffic_car.name = "CarroTransito_%d" % i
		traffic_car.set_script(TRAFFIC_SCRIPT)
		traffic_car.set("speed", 3.5 + float(i) * 0.45)
		traffic_car.set("lane_x", lanes[i])
		traffic_car.set("start_z", -43.0 if i != 1 else 43.0)
		traffic_car.set("end_z", 43.0 if i != 1 else -43.0)
		traffic_car.set("travel_direction", 1.0 if i != 1 else -1.0)
		traffic_car.set("car_color", colors[i])
		traffic_car.set("signal_controller", traffic_light)
		traffic_car.set("stop_line_z", 0.0)
		traffic_car.position = Vector3(lanes[i], 0.0, positions[i])
		if i == 1:
			traffic_car.rotation.y = PI
		add_child(traffic_car)

func _add_residents() -> void:
	for i in range(5):
		var resident := CharacterBody3D.new()
		resident.name = "Morador_%d" % i
		resident.set_script(RESIDENT_SCRIPT)
		resident.set("patrol_points", PackedVector3Array([
			Vector3(-6.0 + float(i) * 2.2, 0.0, -36.0),
			Vector3(-6.0 + float(i) * 2.2, 0.0, -29.0),
			Vector3(-3.0 + float(i) * 1.4, 0.0, -29.0),
			Vector3(-3.0 + float(i) * 1.4, 0.0, -36.0)
		]))
		resident.position = Vector3(-5.0 + float(i) * 2.5, 0.0, -34.0 + float(i % 2) * 5.0)
		resident.set("resident_color", [Color(0.48, 0.25, 0.18), Color(0.20, 0.38, 0.48), Color(0.35, 0.42, 0.22)][i % 3])
		add_child(resident)

func _add_street_furniture() -> void:
	for z in [-36.0, -20.0, -4.0, 12.0, 28.0, 44.0]:
		_add_tree(Vector3(-11.0, 0.0, z), 1.0 + fmod(absf(z), 3.0) * 0.12)
		_add_tree(Vector3(11.0, 0.0, z + 5.0), 1.1)
	for z in [-30.0, -10.0, 10.0, 30.0]:
		_add_streetlight(Vector3(-6.0, 0.0, z))
		_add_streetlight(Vector3(6.0, 0.0, z + 8.0))

func _add_crosswalk() -> void:
	var stripe_material := Color(0.88, 0.89, 0.84)
	for i in range(6):
		var stripe_z := -5.0 + float(i) * 0.95
		_add_box("Faixa de pedestres %d" % i, Vector3(0.0, 0.025, stripe_z), Vector3(9.4, 0.035, 0.52), stripe_material, false)

	_add_box("Guia da rua esquerda", Vector3(-6.08, 0.12, 0.0), Vector3(0.16, 0.24, 100.0), Color(0.66, 0.65, 0.60), false)
	_add_box("Guia da rua direita", Vector3(6.08, 0.12, 0.0), Vector3(0.16, 0.24, 100.0), Color(0.66, 0.65, 0.60), false)

func _add_tree(pos: Vector3, scale_factor: float) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.18 * scale_factor
	trunk_mesh.bottom_radius = 0.25 * scale_factor
	trunk_mesh.height = 2.2 * scale_factor
	trunk.mesh = trunk_mesh
	trunk.position = pos + Vector3(0.0, 1.1 * scale_factor, 0.0)
	var trunk_material := StandardMaterial3D.new()
	trunk_material.albedo_color = Color(0.27, 0.16, 0.09)
	trunk.material_override = trunk_material
	add_child(trunk)

	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.15 * scale_factor
	crown_mesh.height = 2.1 * scale_factor
	crown.mesh = crown_mesh
	crown.position = pos + Vector3(0.0, 2.55 * scale_factor, 0.0)
	var leaves := StandardMaterial3D.new()
	leaves.albedo_color = Color(0.12, 0.32, 0.16)
	leaves.roughness = 0.95
	crown.material_override = leaves
	add_child(crown)

func _add_streetlight(pos: Vector3) -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.055
	pole_mesh.bottom_radius = 0.075
	pole_mesh.height = 4.6
	pole.mesh = pole_mesh
	pole.position = pos + Vector3(0.0, 2.3, 0.0)
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.12, 0.14, 0.16)
	pole.material_override = metal
	add_child(pole)

	var arm := MeshInstance3D.new()
	var arm_mesh := BoxMesh.new()
	arm_mesh.size = Vector3(0.9, 0.08, 0.08)
	arm.mesh = arm_mesh
	arm.position = pos + Vector3(0.42, 4.45, 0.0)
	arm.material_override = metal
	add_child(arm)

	var lamp := MeshInstance3D.new()
	var lamp_mesh := BoxMesh.new()
	lamp_mesh.size = Vector3(0.38, 0.12, 0.32)
	lamp.mesh = lamp_mesh
	lamp.position = pos + Vector3(0.82, 4.38, 0.0)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.95, 0.83, 0.58)
	glow.emission_enabled = true
	glow.emission = Color(0.95, 0.78, 0.48) * 0.55
	lamp.material_override = glow
	add_child(lamp)

func _add_workplace() -> void:
	_add_box("Quiosque de empregos", Vector3(9.1, 1.0, -8.0), Vector3(2.2, 2.0, 2.2), Color(0.16, 0.30, 0.38), true)
	_add_box("Balcao do quiosque", Vector3(7.9, 0.85, -8.0), Vector3(0.35, 1.0, 2.0), Color(0.48, 0.31, 0.18), false)
	_add_box("Placa do trabalho", Vector3(9.1, 2.25, -9.18), Vector3(1.6, 0.55, 0.08), Color(0.10, 0.42, 0.62), false)

func _add_building(pos: Vector3, wall_color: Color, height: float) -> void:
	_add_box("Casa", pos + Vector3(0, height * 0.5, 0), Vector3(7, height, 8), wall_color, true)
	_add_box("Fundacao da casa", pos + Vector3(0, 0.16, 0), Vector3(7.12, 0.32, 8.12), wall_color.darkened(0.28), false)
	_add_box("Base da fachada", pos + Vector3(0, 0.22, 4.06), Vector3(7.05, 0.42, 0.16), wall_color.darkened(0.22), false)
	_add_box("Piso da varanda", pos + Vector3(0, 0.12, 4.62), Vector3(3.8, 0.18, 1.2), Color(0.55, 0.52, 0.46), false)
	_add_box("Marquise frontal", pos + Vector3(0, 3.45, 4.34), Vector3(4.2, 0.16, 0.72), wall_color.darkened(0.12), false)
	_add_box("Faixa superior", pos + Vector3(0, height - 0.22, 4.08), Vector3(7.08, 0.22, 0.16), wall_color.lightened(0.18), false)
	_add_box("Telhado", pos + Vector3(0, height + 0.25, 0), Vector3(7.5, 0.5, 8.5), Color(0.24, 0.13, 0.11), false)
	_add_box("Beiral frontal", pos + Vector3(0, height + 0.12, 4.28), Vector3(7.6, 0.18, 0.38), Color(0.19, 0.11, 0.10), false)
	_add_box("Moldura porta", pos + Vector3(0, 1.05, 4.12), Vector3(1.42, 2.12, 0.16), Color(0.90, 0.82, 0.67), false)
	_add_box("Porta", pos + Vector3(0, 1.0, 4.22), Vector3(1.08, 1.95, 0.12), Color(0.20, 0.11, 0.07), false)
	_add_box("Degrau", pos + Vector3(0, 0.12, 4.48), Vector3(1.55, 0.24, 0.72), Color(0.48, 0.46, 0.42), false)
	for side in [-1.0, 1.0]:
		var window_x: float = side * 2.05
		_add_box("Moldura janela", pos + Vector3(window_x, 2.55, 4.12), Vector3(1.48, 1.34, 0.16), Color(0.88, 0.82, 0.69), false)
		_add_box("Vidro janela", pos + Vector3(window_x, 2.57, 4.22), Vector3(1.20, 1.08, 0.08), Color(0.16, 0.34, 0.43), false)
		_add_box("Divisoria janela", pos + Vector3(window_x, 2.57, 4.28), Vector3(0.07, 1.08, 0.06), Color(0.82, 0.78, 0.67), false)
		_add_box("Peitoril janela", pos + Vector3(window_x, 1.88, 4.22), Vector3(1.58, 0.12, 0.28), Color(0.88, 0.82, 0.69), false)
	_add_box("Coluna frontal esquerda", pos + Vector3(-3.35, height * 0.5, 4.08), Vector3(0.22, height, 0.2), wall_color.lightened(0.12), false)
	_add_box("Coluna frontal direita", pos + Vector3(3.35, height * 0.5, 4.08), Vector3(0.22, height, 0.2), wall_color.lightened(0.12), false)

func _add_box(label: String, pos: Vector3, dimensions: Vector3, color: Color, collision: bool) -> void:
	var body := StaticBody3D.new() if collision else Node3D.new()
	body.name = label
	body.position = pos
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	material.metallic = 0.0
	material.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	if collision:
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		shape_node.shape = shape
		body.add_child(shape_node)
	add_child(body)

func _build_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Jogador"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 1.2, 12)
	add_child(player)
