extends CharacterBody3D

const JOYSTICK_SCRIPT = preload("res://scripts/virtual_joystick.gd")
@export var drive_speed := 12.0
@export var reverse_speed := 5.0
@export var turn_speed := 1.65
var driver: CharacterBody3D
var move_input := Vector2.ZERO
var camera_pivot: Node3D
var vehicle_camera: Camera3D
var vehicle_hud: CanvasLayer
var look_touch_id := -1
var last_touch_position := Vector2.ZERO
var current_speed := 0.0
var exit_button: Button
var speed_label: Label
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	add_to_group("drivable_vehicle")
	_build_vehicle()
	_build_camera()
	_build_controls()

func _build_vehicle() -> void:
	var body_mesh := MeshInstance3D.new()
	var body_box := BoxMesh.new()
	body_box.size = Vector3(2.0, 0.85, 4.1)
	body_mesh.mesh = body_box
	body_mesh.position.y = 0.85
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.10, 0.30, 0.58)
	paint.metallic = 0.28
	paint.roughness = 0.32
	body_mesh.material_override = paint
	add_child(body_mesh)

	var cabin := MeshInstance3D.new()
	var cabin_box := BoxMesh.new()
	cabin_box.size = Vector3(1.55, 0.62, 2.0)
	cabin.mesh = cabin_box
	cabin.position = Vector3(0, 1.55, -0.12)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.12, 0.25, 0.32)
	glass.metallic = 0.35
	glass.roughness = 0.2
	cabin.material_override = glass
	add_child(cabin)

	for side in [-1.0, 1.0]:
		for axle in [-1.35, 1.35]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.38
			wheel_mesh.bottom_radius = 0.38
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(side * 1.02, 0.42, axle)
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.025, 0.025, 0.03)
			wheel.material_override = rubber
			add_child(wheel)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 1.2, 4.1)
	collision.shape = shape
	collision.position.y = 0.85
	add_child(collision)

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 2.0, 0)
	add_child(camera_pivot)
	var arm := SpringArm3D.new()
	arm.spring_length = 8.0
	arm.margin = 0.25
	arm.rotation_degrees.x = -12
	camera_pivot.add_child(arm)
	vehicle_camera = Camera3D.new()
	vehicle_camera.fov = 76.0
	arm.add_child(vehicle_camera)

func _build_controls() -> void:
	vehicle_hud = CanvasLayer.new()
	vehicle_hud.name = "ControlesDoCarro"
	vehicle_hud.layer = 21
	add_child(vehicle_hud)
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	vehicle_hud.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var joystick := Control.new()
	joystick.set_script(JOYSTICK_SCRIPT)
	joystick.custom_minimum_size = Vector2(150.0, 150.0)
	joystick.z_index = 30
	joystick.anchor_left = 0.0
	joystick.anchor_top = 1.0
	joystick.anchor_right = 0.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 28
	joystick.offset_top = -178
	joystick.offset_right = 178
	joystick.offset_bottom = -28
	joystick.connect("vector_changed", Callable(self, "_on_joystick_changed"))
	root.add_child(joystick)

	exit_button = Button.new()
	exit_button.text = "SAIR DO CARRO"
	exit_button.z_index = 31
	exit_button.focus_mode = Control.FOCUS_NONE
	exit_button.anchor_left = 1.0
	exit_button.anchor_right = 1.0
	exit_button.anchor_top = 1.0
	exit_button.anchor_bottom = 1.0
	exit_button.offset_left = -190
	exit_button.offset_right = -25
	exit_button.offset_top = -95
	exit_button.offset_bottom = -35
	exit_button.pressed.connect(exit_vehicle)
	root.add_child(exit_button)

	speed_label = Label.new()
	speed_label.position = Vector2(24, 22)
	speed_label.z_index = 31
	speed_label.add_theme_font_size_override("font_size", 20)
	speed_label.add_theme_color_override("font_color", Color(1, 1, 1))
	root.add_child(speed_label)
	vehicle_hud.visible = false

func _on_joystick_changed(value: Vector2) -> void:
	move_input = value

func enter_vehicle(character: CharacterBody3D) -> void:
	if driver != null:
		return
	driver = character
	driver.visible = false
	driver.set_physics_process(false)
	driver.collision_layer = 0
	driver.collision_mask = 0
	var player_hud := driver.get_node_or_null("ControlesMobile")
	if player_hud != null:
		player_hud.visible = false
	var player_camera := driver.get_node_or_null("CameraPivot/SpringArm3D/Camera3D")
	if player_camera != null:
		player_camera.current = false
	vehicle_camera.current = true
	vehicle_hud.visible = true
	global_position.y = maxf(global_position.y, 0.0)
	velocity = Vector3.ZERO

func exit_vehicle() -> void:
	if driver == null:
		return
	var character := driver
	driver = null
	vehicle_hud.visible = false
	character.global_position = global_position + global_transform.basis.x * 2.2 + Vector3(0, 0.3, 0)
	character.visible = true
	character.collision_layer = 1
	character.collision_mask = 1
	character.set_physics_process(true)
	var player_hud := character.get_node_or_null("ControlesMobile")
	if player_hud != null:
		player_hud.visible = true
	var player_camera := character.get_node_or_null("CameraPivot/SpringArm3D/Camera3D")
	if player_camera != null:
		player_camera.current = true

func _physics_process(delta: float) -> void:
	if driver == null:
		return
	var throttle := -move_input.y
	var steering := move_input.x
	var target_speed := drive_speed if throttle > 0.0 else reverse_speed
	current_speed = move_toward(current_speed, throttle * target_speed, 10.0 * delta)
	if absf(current_speed) > 0.15:
		rotation.y -= steering * turn_speed * delta * signf(current_speed)
	velocity.x = -global_transform.basis.z.x * current_speed
	velocity.z = -global_transform.basis.z.z * current_speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.2
	move_and_slide()
	for collision_index in range(get_slide_collision_count()):
		var hit := get_slide_collision(collision_index)
		if absf(hit.get_normal().y) < 0.55:
			current_speed *= 0.72
			break
	speed_label.text = "VELOCIDADE  %d km/h" % int(absf(current_speed) * 5.0)

func _unhandled_input(event: InputEvent) -> void:
	if driver == null:
		return
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.65:
			look_touch_id = event.index
			last_touch_position = event.position
		elif not event.pressed and event.index == look_touch_id:
			look_touch_id = -1
	elif event is InputEventScreenDrag and event.index == look_touch_id and event.position.x > get_viewport().get_visible_rect().size.x * 0.60:
		var drag_delta: Vector2 = event.position - last_touch_position
		last_touch_position = event.position
		camera_pivot.rotation.y -= drag_delta.x * 0.006
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x - drag_delta.y * 0.004, -0.55, 0.15)
