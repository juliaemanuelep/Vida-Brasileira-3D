extends CharacterBody3D

const SPEED := 5.0
const JUMP_VELOCITY := 4.5
const JOYSTICK_SCRIPT = preload("res://scripts/virtual_joystick.gd")

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var move_vector := Vector2.ZERO
var jump_requested := false
var look_touch_id := -1
var last_touch_position := Vector2.ZERO
var camera_pivot: Node3D
var money := 0
var hunger := 100.0
var energy := 100.0
var work_button: Button
var money_label: Label
var hunger_bar: ProgressBar
var energy_bar: ProgressBar
var status_label: Label
var hud_root: Control
var work_position := Vector3(7.8, 0.0, -8.0)
var work_cooldown := 0.0
var home_owned := false
var interaction_button: Button
var interaction_kind := ""
var food_position := Vector3(6.2, 0.0, 12.0)
var rest_position := Vector3(0.0, 0.0, -43.0)
var home_position := Vector3(-15.5, 0.0, -30.0)
const FOOD_COST := 15
const HOME_COST := 1500

func _ready() -> void:
	_build_character()
	_build_camera()
	_build_mobile_controls()
	_build_life_hud()

func _build_character() -> void:
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	var visual := MeshInstance3D.new()
	visual.mesh = capsule
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.18, 0.34, 0.52)
	material.roughness = 0.72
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

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.55, 0)
	add_child(camera_pivot)
	var arm := SpringArm3D.new()
	arm.spring_length = 6.0
	arm.margin = 0.15
	arm.rotation_degrees.x = -12
	camera_pivot.add_child(arm)
	var camera := Camera3D.new()
	camera.current = true
	camera.fov = 72.0
	arm.add_child(camera)

func _build_mobile_controls() -> void:
	var hud := CanvasLayer.new()
	hud.name = "ControlesMobile"
	add_child(hud)

	var root := Control.new()
	root.name = "HUD"
	hud_root = root
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	hud.add_child(root)

	var joystick := Control.new()
	joystick.name = "Joystick"
	joystick.set_script(JOYSTICK_SCRIPT)
	joystick.anchor_left = 0.0
	joystick.anchor_top = 1.0
	joystick.anchor_right = 0.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 28.0
	joystick.offset_top = -178.0
	joystick.offset_right = 178.0
	joystick.offset_bottom = -28.0
	joystick.connect("vector_changed", Callable(self, "_on_joystick_changed"))
	root.add_child(joystick)

	var jump_button := Button.new()
	jump_button.name = "Pular"
	jump_button.text = "PULAR"
	jump_button.anchor_left = 1.0
	jump_button.anchor_top = 1.0
	jump_button.anchor_right = 1.0
	jump_button.anchor_bottom = 1.0
	jump_button.offset_left = -158.0
	jump_button.offset_top = -112.0
	jump_button.offset_right = -28.0
	jump_button.offset_bottom = -28.0
	jump_button.focus_mode = Control.FOCUS_NONE
	jump_button.add_theme_font_size_override("font_size", 19)
	jump_button.add_theme_color_override("font_color", Color(1, 1, 1))
	jump_button.add_theme_stylebox_override("normal", _make_button_style(Color(0.10, 0.38, 0.62, 0.92)))
	jump_button.add_theme_stylebox_override("pressed", _make_button_style(Color(0.06, 0.25, 0.43, 0.98)))
	jump_button.add_theme_stylebox_override("hover", _make_button_style(Color(0.14, 0.46, 0.72, 0.96)))
	jump_button.pressed.connect(_request_jump)
	root.add_child(jump_button)

	var hint := Label.new()
	hint.text = "Arraste o lado direito para olhar"
	hint.anchor_left = 0.5
	hint.anchor_right = 0.5
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.offset_left = -150.0
	hint.offset_right = 150.0
	hint.offset_top = -38.0
	hint.offset_bottom = -12.0
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.72))
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(hint)

func _build_life_hud() -> void:
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(235, 116)
	panel.add_theme_stylebox_override("panel", _make_panel_style())
	hud_root.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	panel.add_child(column)

	money_label = Label.new()
	money_label.text = "DINHEIRO  R$ 0,00"
	money_label.add_theme_font_size_override("font_size", 17)
	money_label.add_theme_color_override("font_color", Color(0.75, 0.92, 1.0))
	column.add_child(money_label)

	var hunger_title := Label.new()
	hunger_title.text = "FOME"
	hunger_title.add_theme_font_size_override("font_size", 11)
	column.add_child(hunger_title)
	hunger_bar = _make_stat_bar()
	column.add_child(hunger_bar)

	var energy_title := Label.new()
	energy_title.text = "ENERGIA"
	energy_title.add_theme_font_size_override("font_size", 11)
	column.add_child(energy_title)
	energy_bar = _make_stat_bar()
	column.add_child(energy_bar)

	status_label = Label.new()
	status_label.text = "Você está começando do zero."
	status_label.position = Vector2(18, 143)
	status_label.add_theme_font_size_override("font_size", 12)
	status_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.88))
	hud_root.add_child(status_label)

	work_button = Button.new()
	work_button.text = "PROCURAR TRABALHO"
	work_button.visible = false
	work_button.anchor_left = 0.5
	work_button.anchor_right = 0.5
	work_button.anchor_top = 1.0
	work_button.anchor_bottom = 1.0
	work_button.offset_left = -105
	work_button.offset_right = 105
	work_button.offset_top = -105
	work_button.offset_bottom = -55
	work_button.focus_mode = Control.FOCUS_NONE
	work_button.add_theme_stylebox_override("normal", _make_button_style(Color(0.10, 0.42, 0.28, 0.96)))
	work_button.add_theme_stylebox_override("pressed", _make_button_style(Color(0.06, 0.28, 0.18, 1.0)))
	work_button.pressed.connect(_work)
	hud_root.add_child(work_button)

	interaction_button = Button.new()
	interaction_button.text = "INTERAGIR"
	interaction_button.visible = false
	interaction_button.anchor_left = 0.5
	interaction_button.anchor_right = 0.5
	interaction_button.anchor_top = 1.0
	interaction_button.anchor_bottom = 1.0
	interaction_button.offset_left = -115
	interaction_button.offset_right = 115
	interaction_button.offset_top = -165
	interaction_button.offset_bottom = -115
	interaction_button.focus_mode = Control.FOCUS_NONE
	interaction_button.add_theme_stylebox_override("normal", _make_button_style(Color(0.12, 0.34, 0.52, 0.96)))
	interaction_button.add_theme_stylebox_override("pressed", _make_button_style(Color(0.07, 0.23, 0.38, 1.0)))
	interaction_button.pressed.connect(_interact)
	hud_root.add_child(interaction_button)

func _make_stat_bar() -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(205, 13)
	bar.min_value = 0
	bar.max_value = 100
	bar.value = 100
	bar.show_percentage = false
	return bar

func _make_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.045, 0.065, 0.88)
	style.border_color = Color(0.20, 0.42, 0.58, 0.9)
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 9
	style.content_margin_bottom = 9
	return style

func _work() -> void:
	if work_cooldown > 0.0 or energy < 15.0:
		status_label.text = "Você precisa descansar antes de trabalhar novamente."
		return
	money += 60
	energy = maxf(0.0, energy - 18.0)
	hunger = maxf(0.0, hunger - 10.0)
	work_cooldown = 8.0
	status_label.text = "Trabalho concluído: você recebeu R$ 60,00."
	_update_life_hud()

func _update_life_hud() -> void:
	money_label.text = "DINHEIRO  R$ %d,00" % money
	hunger_bar.value = hunger
	energy_bar.value = energy

func _interact() -> void:
	match interaction_kind:
		"food":
			if money < FOOD_COST:
				status_label.text = "Você precisa de R$ 15 para comprar uma refeição."
				return
			if hunger >= 95.0:
				status_label.text = "Você não está com fome agora."
				return
			money -= FOOD_COST
			hunger = minf(100.0, hunger + 45.0)
			status_label.text = "Você comeu uma refeição. -R$ 15,00."
		"rest":
			energy = minf(100.0, energy + 35.0)
			status_label.text = "Você descansou um pouco no banco."
		"home":
			if not home_owned:
				if money < HOME_COST:
					status_label.text = "A casa custa R$ 1.500. Continue trabalhando."
					return
				money -= HOME_COST
				home_owned = true
				status_label.text = "Casa comprada! Agora você tem um lar."
			else:
				energy = 100.0
				hunger = maxf(0.0, hunger - 8.0)
				status_label.text = "Você dormiu em casa e recuperou as energias."
	_update_life_hud()

func _update_interaction() -> void:
	var nearest := ""
	var nearest_distance := 99999.0
	var distance_food := global_position.distance_to(food_position)
	var distance_rest := global_position.distance_to(rest_position)
	var distance_home := global_position.distance_to(home_position)
	if distance_food < 4.0 and distance_food < nearest_distance:
		nearest = "food"
		nearest_distance = distance_food
	if distance_rest < 4.0 and distance_rest < nearest_distance:
		nearest = "rest"
		nearest_distance = distance_rest
	if distance_home < 4.5 and distance_home < nearest_distance:
		nearest = "home"
		nearest_distance = distance_home
	interaction_kind = nearest
	interaction_button.visible = nearest != ""
	match nearest:
		"food":
			interaction_button.text = "COMPRAR COMIDA  -R$ 15"
		"rest":
			interaction_button.text = "DESCANSAR"
		"home":
			interaction_button.text = "ENTRAR E DORMIR" if home_owned else "COMPRAR CASA  -R$ 1.500"

func _make_button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 18
	style.corner_radius_top_right = 18
	style.corner_radius_bottom_left = 18
	style.corner_radius_bottom_right = 18
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = Color(0.65, 0.83, 1.0, 0.8)
	style.content_margin_left = 10
	style.content_margin_right = 10
	return style

func _on_joystick_changed(value: Vector2) -> void:
	move_vector = value

func _request_jump() -> void:
	jump_requested = true

func _physics_process(delta: float) -> void:
	work_cooldown = maxf(0.0, work_cooldown - delta)
	hunger = maxf(0.0, hunger - delta * 0.10)
	energy = maxf(0.0, energy - delta * 0.035)
	if is_instance_valid(work_button):
		var near_work := global_position.distance_to(work_position) < 4.0
		work_button.visible = near_work
		if near_work and work_cooldown > 0.0:
			work_button.text = "AGUARDE %.0f s" % work_cooldown
		elif near_work:
			work_button.text = "TRABALHAR  +R$ 60"
	_update_interaction()
	_update_life_hud()
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif jump_requested or Input.is_action_just_pressed("ui_accept"):
		velocity.y = JUMP_VELOCITY
	jump_requested = false

	var input_vector := Vector2.ZERO
	input_vector.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	input_vector.y = Input.get_action_strength("ui_up") - Input.get_action_strength("ui_down")
	input_vector += move_vector
	input_vector = input_vector.limit_length(1.0)

	var basis := camera_pivot.global_transform.basis
	var forward := -basis.z
	var right := basis.x
	var direction := right * input_vector.x + forward * input_vector.y
	direction.y = 0.0
	direction = direction.normalized()

	if direction.length() > 0.01:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 8.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, SPEED * 5.0 * delta)

	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.45:
			look_touch_id = event.index
			last_touch_position = event.position
		elif not event.pressed and event.index == look_touch_id:
			look_touch_id = -1
	elif event is InputEventScreenDrag and event.index == look_touch_id:
		var drag_delta := event.position - last_touch_position
		last_touch_position = event.position
		camera_pivot.rotation.y -= drag_delta.x * 0.006
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x - drag_delta.y * 0.004, -0.65, 0.25)
