extends Node3D

@export var green_duration := 12.0
@export var yellow_duration := 3.0
@export var red_duration := 12.0
var phase_time := 0.0
var phase := 0
var forward_go := true
var reverse_go := false
var lamps: Array[MeshInstance3D] = []

func _ready() -> void:
	_build_signal()
	_update_lamps()

func _process(delta: float) -> void:
	phase_time += delta
	var duration := green_duration if phase == 0 or phase == 2 else yellow_duration
	if phase_time >= duration:
		phase_time = 0.0
		phase = (phase + 1) % 4
		_update_lamps()

func _build_signal() -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.10
	pole_mesh.bottom_radius = 0.13
	pole_mesh.height = 5.0
	pole.mesh = pole_mesh
	pole.position = Vector3(0, 2.5, 0)
	var pole_material := StandardMaterial3D.new()
	pole_material.albedo_color = Color(0.18, 0.19, 0.20)
	pole.material_override = pole_material
	add_child(pole)

	var housing := MeshInstance3D.new()
	var housing_mesh := BoxMesh.new()
	housing_mesh.size = Vector3(0.75, 1.8, 0.5)
	housing.mesh = housing_mesh
	housing.position = Vector3(0, 4.0, 0)
	var housing_material := StandardMaterial3D.new()
	housing_material.albedo_color = Color(0.035, 0.04, 0.045)
	housing.material_override = housing_material
	add_child(housing)

	var colors := [Color(0.9, 0.08, 0.06), Color(1.0, 0.62, 0.05), Color(0.08, 0.85, 0.22)]
	for i in range(3):
		var lamp := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.22
		sphere.height = 0.44
		lamp.mesh = sphere
		lamp.position = Vector3(0, 4.55 - float(i) * 0.55, 0.29)
		var material := StandardMaterial3D.new()
		material.albedo_color = colors[i] * 0.22
		material.emission_enabled = true
		material.emission = colors[i] * 0.08
		lamp.material_override = material
		lamps.append(lamp)
		add_child(lamp)

func _update_lamps() -> void:
	forward_go = phase == 0
	reverse_go = phase == 2
	for i in range(lamps.size()):
		var colors := [Color(0.9, 0.08, 0.06), Color(1.0, 0.62, 0.05), Color(0.08, 0.85, 0.22)]
		var active := (phase == 0 and i == 2) or ((phase == 1 or phase == 3) and i == 1) or (phase == 2 and i == 0)
		var material := lamps[i].material_override as StandardMaterial3D
		material.albedo_color = colors[i] if active else colors[i] * 0.18
		material.emission = colors[i] * (0.8 if active else 0.04)
