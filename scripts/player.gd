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
var visual_root: Node3D
var walk_time := 0.0
var idle_time := 0.0
var left_leg: MeshInstance3D
var right_leg: MeshInstance3D
var left_arm: MeshInstance3D
var right_arm: MeshInstance3D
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
var work_in_progress := false
var work_action_timer := 0.0
var work_animation_time := 0.0
var pending_work_reward := 0
var pending_work_type := "kiosk"
var home_owned := false
var interaction_button: Button
var interaction_kind := ""
var vehicle_nearby: Node3D
var food_position := Vector3(6.2, 0.0, 12.0)
var rest_position := Vector3(0.0, 0.0, -43.0)
var home_position := Vector3(-15.5, 0.0, -29.4)
var rental_position := Vector3(15.5, 0.0, -25.0)
var delivery_position := Vector3(-7.8, 0.0, -8.0)
var inside_home := false
var home_interior_root: Node3D
var second_job_cooldown := 0.0
var current_work_type := "kiosk"
const FOOD_COST := 15
const HOME_COST := 1500
const RENT_COST := 100
const DELIVERY_PAY := 90
const SAVE_PATH := "user://vida_brasileira_save.cfg"
var save_timer := 0.0
var humanoid_bones: Dictionary = {}
var humanoid_skeleton: Skeleton3D
var character_created := false
var creator_open := false
var character_name := "Meu personagem"
var appearance := {"skin": 1, "hair_color": 0, "shirt": 0, "pants": 0, "hair_style": 0, "accessory": 0}
var creator_panel: Control
var creator_name_input: LineEdit
var creator_values: Dictionary = {}
var creator_options := {
	"skin": ["Clara", "Média", "Escura"],
	"hair_color": ["Preto", "Castanho", "Loiro", "Ruivo"],
	"shirt": ["Azul", "Branco", "Vermelho", "Verde"],
	"pants": ["Preto", "Jeans", "Bege"],
	"hair_style": ["Curto", "Topete", "Comprido"],
	"accessory": ["Nenhum", "Óculos", "Boné"]
}

func _ready() -> void:
	_build_character()
	_build_camera()
	_build_mobile_controls()
	_build_life_hud()
	_build_home_interior()
	_load_game()
	if not character_created:
		_open_character_creator()
	else:
		_apply_appearance()

func _build_character() -> void:
	visual_root = Node3D.new()
	visual_root.name = "ModeloVisual"
	add_child(visual_root)
	# A colisão física precisa existir mesmo quando o modelo GLB é carregado.
	var body_collision := CollisionShape3D.new()
	var body_shape := CapsuleShape3D.new()
	body_shape.radius = 0.31
	body_shape.height = 1.85
	body_collision.shape = body_shape
	body_collision.position.y = 0.93
	add_child(body_collision)
	if _install_humanoid_model(visual_root, 1.0):
		return

	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.57, 0.36, 0.25)
	skin.roughness = 0.88
	var shirt := StandardMaterial3D.new()
	shirt.albedo_color = Color(0.055, 0.19, 0.29)
	shirt.roughness = 0.92
	var shirt_detail := StandardMaterial3D.new()
	shirt_detail.albedo_color = Color(0.09, 0.29, 0.40)
	shirt_detail.roughness = 0.9
	var pants := StandardMaterial3D.new()
	pants.albedo_color = Color(0.075, 0.09, 0.12)
	pants.roughness = 0.94
	var hair := StandardMaterial3D.new()
	hair.albedo_color = Color(0.035, 0.024, 0.018)
	hair.roughness = 0.95
	var eyes := StandardMaterial3D.new()
	eyes.albedo_color = Color(0.018, 0.014, 0.012)
	eyes.roughness = 0.4
	var white := StandardMaterial3D.new()
	white.albedo_color = Color(0.88, 0.84, 0.76)
	var shoe_material := StandardMaterial3D.new()
	shoe_material.albedo_color = Color(0.025, 0.03, 0.038)
	shoe_material.roughness = 0.72
	var belt_material := StandardMaterial3D.new()
	belt_material.albedo_color = Color(0.12, 0.075, 0.045)
	belt_material.roughness = 0.8

	# Silhueta mais natural: tronco, ombros e cintura com volumes separados.
	_add_character_capsule("Tronco", Vector3(0, 1.20, 0), 0.235, 0.78, shirt)
	_add_character_sphere("Ombros", Vector3(0, 1.49, 0), 0.255, shirt)
	_add_character_capsule("Pescoco", Vector3(0, 1.66, 0), 0.078, 0.17, skin)
	_add_character_sphere("Cabeca", Vector3(0, 1.88, 0.015), 0.188, skin)
	_add_character_sphere("Queixo", Vector3(0, 1.79, 0.075), 0.105, skin)

	# Cabelo com laterais, nuca e topo definidos.
	_add_character_sphere("CabeloTopo", Vector3(0, 2.015, -0.025), 0.193, hair)
	_add_character_sphere("CabeloNuca", Vector3(0, 1.88, -0.125), 0.155, hair)
	_add_character_sphere("CabeloLateralE", Vector3(-0.16, 1.91, -0.015), 0.075, hair)
	_add_character_sphere("CabeloLateralD", Vector3(0.16, 1.91, -0.015), 0.075, hair)
	_add_character_sphere("Franja", Vector3(0, 1.99, 0.135), 0.105, hair)
	_add_character_sphere("OrelhaEsquerda", Vector3(-0.184, 1.86, 0.01), 0.038, skin)
	_add_character_sphere("OrelhaDireita", Vector3(0.184, 1.86, 0.01), 0.038, skin)

	# Rosto discreto, com olhos, sobrancelhas, nariz e boca.
	_add_character_sphere("OlhoEsquerdo", Vector3(-0.064, 1.895, 0.184), 0.014, eyes)
	_add_character_sphere("OlhoDireito", Vector3(0.064, 1.895, 0.184), 0.014, eyes)
	_add_character_box("SobrancelhaEsquerda", Vector3(-0.064, 1.928, 0.18), Vector3(0.047, 0.012, 0.018), hair)
	_add_character_box("SobrancelhaDireita", Vector3(0.064, 1.928, 0.18), Vector3(0.047, 0.012, 0.018), hair)
	_add_character_sphere("Nariz", Vector3(0, 1.865, 0.205), 0.022, skin)
	_add_character_box("Boca", Vector3(0, 1.815, 0.181), Vector3(0.052, 0.009, 0.012), eyes)

	# Acabamento da roupa: gola, costuras, cintura, cinto e bolsos.
	_add_character_box("GolaFrente", Vector3(0, 1.565, 0.205), Vector3(0.13, 0.07, 0.035), shirt_detail)
	_add_character_box("FaixaCintura", Vector3(0, 0.88, 0), Vector3(0.39, 0.10, 0.34), pants)
	_add_character_box("Cinto", Vector3(0, 0.925, 0.012), Vector3(0.405, 0.045, 0.355), belt_material)
	_add_character_box("Fivela", Vector3(0, 0.925, 0.195), Vector3(0.065, 0.052, 0.018), white)
	_add_character_box("BolsoEsquerdo", Vector3(-0.115, 1.18, 0.218), Vector3(0.085, 0.12, 0.018), shirt_detail)
	_add_character_box("BolsoDireito", Vector3(0.115, 1.18, 0.218), Vector3(0.085, 0.12, 0.018), shirt_detail)
	_add_character_box("TenisEsquerdo", Vector3(-0.145, 0.085, 0.105), Vector3(0.235, 0.15, 0.38), shoe_material)
	_add_character_box("TenisDireito", Vector3(0.145, 0.085, 0.105), Vector3(0.235, 0.15, 0.38), shoe_material)

	left_arm = _add_character_limb("BracoEsquerdo", Vector3(-0.27, 1.48, 0), Vector3(-0.39, 0.84, 0), 0.085, shirt)
	right_arm = _add_character_limb("BracoDireito", Vector3(0.27, 1.48, 0), Vector3(0.39, 0.84, 0), 0.085, shirt)
	_add_character_sphere("MaoEsquerda", Vector3(-0.39, 0.76, 0), 0.061, skin)
	_add_character_sphere("MaoDireita", Vector3(0.39, 0.76, 0), 0.061, skin)
	left_leg = _add_character_limb("PernaEsquerda", Vector3(-0.13, 0.82, 0), Vector3(-0.145, 0.18, 0), 0.105, pants)
	right_leg = _add_character_limb("PernaDireita", Vector3(0.13, 0.82, 0), Vector3(0.145, 0.18, 0), 0.105, pants)


func _install_humanoid_model(target: Node3D, model_scale: float) -> bool:
	var packed := load("res://models/humanoid_character.glb") as PackedScene
	if packed == null:
		push_warning("Modelo humanoide não foi importado; usando personagem provisório.")
		return false
	var model := packed.instantiate() as Node3D
	if model == null:
		return false
	model.name = "ModeloHumanoide"
	model.scale = Vector3.ONE * model_scale
	target.add_child(model)
	var skeleton := _find_skeleton(model)
	humanoid_skeleton = skeleton
	if skeleton != null:
		for bone_name in ["thigh_l", "thigh_r", "upperarm_l", "upperarm_r", "lowerarm_l", "lowerarm_r", "spine_02", "neck_01", "Head"]:
			var bone_index := skeleton.find_bone(bone_name)
			if bone_index >= 0:
				humanoid_bones[bone_name] = bone_index
	return true

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null

func _add_character_capsule(label: String, pos: Vector3, radius: float, height: float, material: Material) -> void:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = label
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh_node.mesh = mesh
	mesh_node.position = pos
	mesh_node.material_override = material
	visual_root.add_child(mesh_node)

func _add_character_sphere(label: String, pos: Vector3, radius: float, material: Material) -> void:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = label
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh_node.mesh = mesh
	mesh_node.position = pos
	mesh_node.material_override = material
	visual_root.add_child(mesh_node)

func _add_character_box(label: String, pos: Vector3, dimensions: Vector3, material: Material) -> void:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_node.mesh = mesh
	mesh_node.position = pos
	mesh_node.material_override = material
	visual_root.add_child(mesh_node)

func _add_character_limb(label: String, from: Vector3, to: Vector3, radius: float, material: Material) -> MeshInstance3D:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = label
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = from.distance_to(to) + radius * 1.7
	mesh_node.mesh = mesh
	mesh_node.position = (from + to) * 0.5
	mesh_node.look_at(mesh_node.position + (to - from).normalized(), Vector3.FORWARD)
	mesh_node.rotate_object_local(Vector3.RIGHT, PI * 0.5)
	mesh_node.material_override = material
	visual_root.add_child(mesh_node)
	return mesh_node

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.55, 0)
	add_child(camera_pivot)
	var arm := SpringArm3D.new()
	arm.spring_length = 6.4
	arm.margin = 0.18
	arm.rotation_degrees.x = -14
	camera_pivot.add_child(arm)
	var camera := Camera3D.new()
	camera.current = true
	camera.fov = 68.0
	arm.add_child(camera)

func _build_mobile_controls() -> void:
	var hud := CanvasLayer.new()
	hud.name = "ControlesMobile"
	hud.layer = 20
	add_child(hud)

	var root := Control.new()
	root.name = "HUD"
	hud_root = root
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	hud.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var joystick := Control.new()
	joystick.name = "Joystick"
	joystick.set_script(JOYSTICK_SCRIPT)
	joystick.custom_minimum_size = Vector2(150.0, 150.0)
	joystick.z_index = 30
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

	var update_button := Button.new()
	update_button.name = "AtualizarJogo"
	update_button.text = "BAIXAR ATUALIZAÇÃO"
	update_button.anchor_left = 1.0
	update_button.anchor_right = 1.0
	update_button.anchor_top = 0.0
	update_button.anchor_bottom = 0.0
	update_button.offset_left = -158.0
	update_button.offset_top = 18.0
	update_button.offset_right = -18.0
	update_button.offset_bottom = 66.0
	update_button.focus_mode = Control.FOCUS_NONE
	update_button.add_theme_font_size_override("font_size", 16)
	update_button.add_theme_color_override("font_color", Color(1, 1, 1))
	update_button.add_theme_stylebox_override("normal", _make_button_style(Color(0.08, 0.34, 0.58, 0.96)))
	update_button.add_theme_stylebox_override("pressed", _make_button_style(Color(0.04, 0.22, 0.40, 1.0)))
	update_button.pressed.connect(_open_update_page)
	root.add_child(update_button)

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
	style.bg_color = Color(0.018, 0.032, 0.048, 0.94)
	style.border_color = Color(0.22, 0.48, 0.66, 0.88)
	style.set_border_width_all(2)
	style.set_corner_radius_all(16)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.32)
	style.shadow_size = 8
	style.content_margin_left = 15
	style.content_margin_right = 15
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style

func _work() -> void:
	if work_in_progress:
		return
	if energy < 15.0:
		status_label.text = "Você precisa descansar antes de trabalhar novamente."
		return
	if current_work_type == "delivery":
		if second_job_cooldown > 0.0:
			status_label.text = "Aguarde para aceitar outra entrega."
			return
		pending_work_reward = DELIVERY_PAY
		pending_work_type = "delivery"
	else:
		if work_cooldown > 0.0:
			status_label.text = "Aguarde para trabalhar novamente."
			return
		pending_work_reward = 60
		pending_work_type = "kiosk"
	work_in_progress = true
	work_action_timer = 4.0
	work_animation_time = 0.0
	work_button.disabled = true
	work_button.text = "TRABALHANDO..."
	interaction_button.disabled = true
	status_label.text = "Você está trabalhando... aguarde terminar a tarefa."
	_save_game()

func _finish_work_action() -> void:
	work_in_progress = false
	if pending_work_type == "delivery":
		money += pending_work_reward
		second_job_cooldown = 12.0
		status_label.text = "Entrega concluída: você recebeu R$ %d,00." % pending_work_reward
	else:
		money += pending_work_reward
		work_cooldown = 8.0
		status_label.text = "Turno concluído: você recebeu R$ %d,00." % pending_work_reward
	energy = maxf(0.0, energy - 18.0)
	hunger = maxf(0.0, hunger - 10.0)
	pending_work_reward = 0
	work_button.disabled = false
	interaction_button.disabled = false
	work_button.text = "TRABALHAR  +R$ 60" if pending_work_type == "kiosk" else "FAZER ENTREGA  +R$ 90"
	_update_life_hud()
	_save_game()

func _build_home_interior() -> void:
	home_interior_root = Node3D.new()
	home_interior_root.name = "InteriorDaCasa"
	home_interior_root.position = Vector3(1000.0, 0.0, 1000.0)
	get_tree().current_scene.add_child(home_interior_root)
	_add_interior_box("Piso", Vector3(0, -0.15, 0), Vector3(10, 0.3, 10), Color(0.48, 0.39, 0.30), true)
	_add_interior_box("Parede fundo", Vector3(0, 1.5, -5), Vector3(10, 3, 0.25), Color(0.78, 0.74, 0.66), true)
	_add_interior_box("Parede esquerda", Vector3(-5, 1.5, 0), Vector3(0.25, 3, 10), Color(0.78, 0.74, 0.66), true)
	_add_interior_box("Parede direita", Vector3(5, 1.5, 0), Vector3(0.25, 3, 10), Color(0.78, 0.74, 0.66), true)
	_add_interior_box("Parede frente", Vector3(0, 1.5, 5), Vector3(10, 3, 0.25), Color(0.78, 0.74, 0.66), true)
	_add_interior_box("Cama", Vector3(-2.5, 0.45, -2.0), Vector3(2.5, 0.55, 3.5), Color(0.25, 0.38, 0.55), false)
	_add_interior_box("Mesa", Vector3(2.5, 0.8, -1.5), Vector3(2.0, 0.12, 1.2), Color(0.34, 0.20, 0.12), false)
	_add_interior_box("Armario", Vector3(3.8, 1.2, 3.5), Vector3(1.5, 2.4, 0.8), Color(0.38, 0.25, 0.16), false)
	home_interior_root.visible = false

func _add_interior_box(label: String, pos: Vector3, dimensions: Vector3, color: Color, collision: bool) -> void:
	var holder: Node3D = StaticBody3D.new() if collision else Node3D.new()
	holder.name = label
	holder.position = pos
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material_override = material
	holder.add_child(mesh)
	if collision:
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		shape_node.shape = shape
		holder.add_child(shape_node)
	home_interior_root.add_child(holder)

func _enter_home() -> void:
	inside_home = true
	home_interior_root.visible = true
	global_position = Vector3(1000.0, 1.2, 996.0)
	status_label.text = "Você entrou na sua casa. Toque em SAIR para voltar."
	_save_game()

func _leave_home() -> void:
	inside_home = false
	home_interior_root.visible = false
	global_position = home_position + Vector3(0, 1.2, 2.0)
	status_label.text = "Você saiu de casa."
	_save_game()

func _update_life_hud() -> void:
	money_label.text = "DINHEIRO  R$ %d,00" % money
	hunger_bar.value = hunger
	energy_bar.value = energy

func _interact() -> void:
	match interaction_kind:
		"exit":
			_leave_home()
			return
		"vehicle":
			if is_instance_valid(vehicle_nearby) and vehicle_nearby.has_method("enter_vehicle"):
				vehicle_nearby.enter_vehicle(self)
			return
		"delivery":
			_work()
			return
		"rent":
			if money < RENT_COST:
				status_label.text = "Você precisa de R$ 100 para alugar um quarto."
				return
			money -= RENT_COST
			energy = 100.0
			status_label.text = "Você alugou um quarto e descansou. -R$ 100,00."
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
					status_label.text = "Esta casa custa R$ 1.500. Trabalhe para juntar o dinheiro e comprá-la."
					return
				money -= HOME_COST
				home_owned = true
				_update_life_hud()
				_save_game()
				_enter_home()
				return
			else:
				_enter_home()
				return
	_update_life_hud()
	_save_game()

func _update_interaction() -> void:
	if inside_home:
		interaction_kind = "exit"
		interaction_button.visible = true
		interaction_button.text = "SAIR DE CASA"
		work_button.visible = false
		return
	var nearest := ""
	var nearest_distance := 99999.0
	var distance_food := global_position.distance_to(food_position)
	var distance_rest := global_position.distance_to(rest_position)
	var distance_home := global_position.distance_to(home_position)
	var distance_rental := global_position.distance_to(rental_position)
	vehicle_nearby = null
	for candidate in get_tree().get_nodes_in_group("drivable_vehicle"):
		if candidate is Node3D and global_position.distance_to(candidate.global_position) < 4.5:
			vehicle_nearby = candidate
			break

	if is_instance_valid(vehicle_nearby):
		nearest = "vehicle"
		nearest_distance = global_position.distance_to(vehicle_nearby.global_position)
	if distance_food < 4.0 and distance_food < nearest_distance:
		nearest = "food"
		nearest_distance = distance_food
	if distance_rest < 4.0 and distance_rest < nearest_distance:
		nearest = "rest"
		nearest_distance = distance_rest
	if distance_home < 4.5 and distance_home < nearest_distance:
		nearest = "home"
		nearest_distance = distance_home
	if distance_rental < 4.0 and distance_rental < nearest_distance:
		nearest = "rent"
		nearest_distance = distance_rental

	interaction_kind = nearest
	interaction_button.visible = nearest != ""
	match nearest:
		"vehicle":
			interaction_button.text = "DIRIGIR CARRO"
		"food":
			interaction_button.text = "COMPRAR COMIDA  -R$ 15"
		"rest":
			interaction_button.text = "DESCANSAR"
		"home":
			interaction_button.text = "ENTRAR EM CASA" if home_owned else "COMPRAR E ENTRAR  -R$ 1.500"
		"rent":
			interaction_button.text = "ALUGAR QUARTO  -R$ 100"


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

func _animate_walk(moving: bool, delta: float) -> void:
	idle_time += delta
	if work_in_progress:
		_animate_work_pose(delta)
		return
	var swing := sin(walk_time) * 0.42 if moving else 0.0
	var idle_breath := sin(idle_time * 1.8) * 0.009
	var blend := 1.0 - exp(-delta * 12.0)
	if is_instance_valid(left_leg) and is_instance_valid(right_leg):
		left_leg.rotation.x = lerpf(left_leg.rotation.x, swing, blend)
		right_leg.rotation.x = lerpf(right_leg.rotation.x, -swing, blend)
	if is_instance_valid(left_arm) and is_instance_valid(right_arm):
		left_arm.rotation.x = lerpf(left_arm.rotation.x, -swing * 0.78, blend)
		right_arm.rotation.x = lerpf(right_arm.rotation.x, swing * 0.78, blend)
	var body_bob := sin(walk_time * 2.0) * 0.035 if moving else idle_breath
	visual_root.position.y = lerpf(visual_root.position.y, body_bob, blend)
	var body_lean := -move_vector.x * 0.045 if moving else 0.0
	visual_root.rotation.z = lerpf(visual_root.rotation.z, body_lean, blend)
	if is_instance_valid(humanoid_skeleton):
		var gait := sin(walk_time) * 0.42 if moving else 0.0
		for bone_name in humanoid_bones:
			var bone_index: int = humanoid_bones[bone_name]
			var angle := 0.0
			match bone_name:
				"thigh_l": angle = gait
				"thigh_r": angle = -gait
				"upperarm_l": angle = -gait * 0.65
				"upperarm_r": angle = gait * 0.65
				"lowerarm_l": angle = -0.08 + gait * 0.12
				"lowerarm_r": angle = -0.08 - gait * 0.12
				"spine_02": angle = sin(idle_time * 1.8) * 0.012 if not moving else 0.0
				"neck_01": angle = sin(idle_time * 1.25) * 0.018
				"Head": angle = sin(idle_time * 1.25 + 0.5) * 0.012
			humanoid_skeleton.set_bone_pose_rotation(bone_index, Quaternion(Vector3.RIGHT, angle))

func _animate_work_pose(delta: float) -> void:
	work_animation_time += delta
	var rhythm := sin(work_animation_time * 8.0)
	var blend := 1.0 - exp(-delta * 10.0)
	# Movimento repetido dos braços, como se estivesse executando uma tarefa.
	if is_instance_valid(left_arm) and is_instance_valid(right_arm):
		left_arm.rotation.x = lerpf(left_arm.rotation.x, -0.75 + rhythm * 0.22, blend)
		right_arm.rotation.x = lerpf(right_arm.rotation.x, -0.75 - rhythm * 0.22, blend)
	if is_instance_valid(visual_root):
		visual_root.rotation.z = lerpf(visual_root.rotation.z, 0.055, blend)
		visual_root.position.y = lerpf(visual_root.position.y, 0.0, blend)
	if is_instance_valid(humanoid_skeleton):
		for bone_name in humanoid_bones:
			var bone_index: int = humanoid_bones[bone_name]
			var angle := 0.0
			match bone_name:
				"upperarm_l": angle = -0.72 + rhythm * 0.20
				"upperarm_r": angle = -0.72 - rhythm * 0.20
				"lowerarm_l": angle = -0.35 - rhythm * 0.12
				"lowerarm_r": angle = -0.35 + rhythm * 0.12
				"spine_02": angle = 0.08
			humanoid_skeleton.set_bone_pose_rotation(bone_index, Quaternion(Vector3.RIGHT, angle))

func _on_joystick_changed(value: Vector2) -> void:
	move_vector = value

const UPDATE_APK_URL := "https://github.com/juliaemanuelep/Vida-Brasileira-3D/releases/download/android-latest/VidaBrasileira3D.apk"
var update_download_manager
var update_download_id: int = -1
var update_poll_timer := 0.0
var update_is_downloading := false
var update_download_ready := false

func _open_update_page() -> void:
	if OS.get_name() == "Android" and update_download_ready:
		_open_downloaded_apk()
		return
	if OS.get_name() != "Android":
		OS.shell_open(UPDATE_APK_URL)
		status_label.text = "O download interno está disponível na versão Android."
		return
	if not Engine.has_singleton("AndroidRuntime"):
		status_label.text = "Não foi possível iniciar o serviço de atualização neste Android."
		return
	var android_runtime = Engine.get_singleton("AndroidRuntime")
	var Uri = JavaClassWrapper.wrap("android.net.Uri")
	var Request = JavaClassWrapper.wrap("android.app.DownloadManager$Request")
	var context = android_runtime.getApplicationContext()
	update_download_manager = context.getSystemService("download")
	var request = Request.Request(Uri.parse(UPDATE_APK_URL))
	request.setTitle("Vida Brasileira 3D")
	request.setDescription("Baixando a atualização do jogo...")
	request.setMimeType("application/vnd.android.package-archive")
	request.setNotificationVisibility(Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED)
	request.setAllowedOverMetered(true)
	request.setAllowedOverRoaming(false)
	update_download_id = int(update_download_manager.enqueue(request))
	update_is_downloading = true
	update_poll_timer = 0.0
	status_label.text = "Baixando atualização em segundo plano. Você pode continuar jogando."

func _process(delta: float) -> void:
	if not update_is_downloading or update_download_id < 0:
		return
	update_poll_timer += delta
	if update_poll_timer < 1.0:
		return
	update_poll_timer = 0.0
	_check_update_download()

func _check_update_download() -> void:
	if update_download_manager == null:
		update_is_downloading = false
		status_label.text = "Não foi possível acompanhar o download."
		return
	var DownloadManager = JavaClassWrapper.wrap("android.app.DownloadManager")
	var Query = JavaClassWrapper.wrap("android.app.DownloadManager$Query")
	var query = Query.Query()
	query.setFilterById(update_download_id)
	var cursor = update_download_manager.query(query)
	if cursor == null:
		return
	if not cursor.moveToFirst():
		cursor.close()
		return
	var status_column = cursor.getColumnIndex(DownloadManager.COLUMN_STATUS)
	var reason_column = cursor.getColumnIndex(DownloadManager.COLUMN_REASON)
	var downloaded_column = cursor.getColumnIndex(DownloadManager.COLUMN_BYTES_DOWNLOADED_SO_FAR)
	var total_column = cursor.getColumnIndex(DownloadManager.COLUMN_TOTAL_SIZE_BYTES)
	var download_status = cursor.getInt(status_column)
	var download_reason = cursor.getInt(reason_column)
	var downloaded_bytes = cursor.getLong(downloaded_column)
	var total_bytes = cursor.getLong(total_column)
	cursor.close()
	if download_status == DownloadManager.STATUS_SUCCESSFUL:
		update_is_downloading = false
		update_download_ready = true
		_open_downloaded_apk()
	elif download_status == DownloadManager.STATUS_FAILED:
		update_is_downloading = false
		status_label.text = "Falha no download (código %d). Tente novamente." % download_reason
	elif download_status == DownloadManager.STATUS_RUNNING:
		if total_bytes > 0:
			var progress_percent := int(float(downloaded_bytes) / float(total_bytes) * 100.0)
			status_label.text = "Baixando atualização: %d%%" % progress_percent
		else:
			status_label.text = "Baixando atualização..."
	elif download_status == DownloadManager.STATUS_PENDING or download_status == DownloadManager.STATUS_PAUSED:
		status_label.text = "Aguardando conexão para baixar a atualização..."

func _open_downloaded_apk() -> void:
	var android_runtime = Engine.get_singleton("AndroidRuntime")
	var Intent = JavaClassWrapper.wrap("android.content.Intent")
	var Settings = JavaClassWrapper.wrap("android.provider.Settings")
	var Uri = JavaClassWrapper.wrap("android.net.Uri")
	var activity = android_runtime.getActivity()
	var package_name = activity.getPackageName()
	if android_runtime.getApplicationContext().getPackageManager().canRequestPackageInstalls() == false:
		var settings_intent = Intent.Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES)
		settings_intent.setData(Uri.parse("package:" + package_name))
		activity.startActivity(settings_intent)
		status_label.text = "Permita instalar atualizações para este app e toque novamente em BAIXAR ATUALIZAÇÃO."
		return
	var apk_uri = update_download_manager.getUriForDownloadedFile(update_download_id)
	if apk_uri == null:
		status_label.text = "Download concluído, mas não foi possível localizar o APK."
		return
	var install_intent = Intent.Intent(Intent.ACTION_VIEW)
	install_intent.setDataAndType(apk_uri, "application/vnd.android.package-archive")
	install_intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
	install_intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
	activity.startActivity(install_intent)
	update_download_ready = false
	status_label.text = "Atualização baixada. Confirme a instalação na tela do Android."

func _request_jump() -> void:
	jump_requested = true

func _physics_process(delta: float) -> void:
	if creator_open:
		velocity = Vector3.ZERO
		return
	if global_position.y < -20.0:
		global_position = Vector3(0.0, 1.2, 12.0)
		velocity = Vector3.ZERO
		inside_home = false
		if is_instance_valid(home_interior_root):
			home_interior_root.visible = false
		status_label.text = "Você voltou para uma área segura."
	save_timer += delta
	if save_timer >= 10.0:
		save_timer = 0.0
		_save_game()
	work_cooldown = maxf(0.0, work_cooldown - delta)
	if work_in_progress:
		work_action_timer -= delta
		if work_action_timer <= 0.0:
			_finish_work_action()
	second_job_cooldown = maxf(0.0, second_job_cooldown - delta)
	hunger = maxf(0.0, hunger - delta * 0.10)
	energy = maxf(0.0, energy - delta * 0.035)
	if is_instance_valid(work_button):
		var near_work := global_position.distance_to(work_position) < 4.0
		var near_delivery := global_position.distance_to(delivery_position) < 4.0
		work_button.visible = near_work or (near_delivery and work_in_progress)
		if work_in_progress:
			work_button.text = "TRABALHANDO..."
		elif near_work:
			current_work_type = "kiosk"
			work_button.text = "AGUARDE %.0f s" % work_cooldown if work_cooldown > 0.0 else "TRABALHAR  +R$ 60"
		elif near_delivery:
			current_work_type = "delivery"
			work_button.visible = true
			work_button.text = "AGUARDE %.0f s" % second_job_cooldown if second_job_cooldown > 0.0 else "FAZER ENTREGA  +R$ 90"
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
	if work_in_progress:
		direction = Vector3.ZERO
		velocity.x = 0.0
		velocity.z = 0.0
	direction = direction.normalized()

	if direction.length() > 0.01:
		walk_time += delta * 9.0
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		visual_root.rotation.y = lerp_angle(visual_root.rotation.y, atan2(direction.x, direction.z), delta * 8.0)
		_animate_walk(true, delta)
	else:
		_animate_walk(false, delta)
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, SPEED * 5.0 * delta)

	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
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
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x - drag_delta.y * 0.004, -0.65, 0.25)

func _open_character_creator() -> void:
	creator_open = true
	var overlay := Control.new()
	overlay.name = "CriadorDePersonagem"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	hud_root.add_child(overlay)
	creator_panel = overlay
	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.045, 0.07, 0.94)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(shade)
	var panel := PanelContainer.new()
	panel.anchor_left = 0.08
	panel.anchor_top = 0.07
	panel.anchor_right = 0.92
	panel.anchor_bottom = 0.93
	panel.add_theme_stylebox_override("panel", _make_panel_style())
	overlay.add_child(panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	panel.add_child(layout)
	var title := Label.new()
	title.text = "CRIE SEU PERSONAGEM"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.55, 0.82, 1.0))
	layout.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Escolha sua aparência antes de começar sua vida."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 15)
	layout.add_child(subtitle)
	creator_name_input = LineEdit.new()
	creator_name_input.placeholder_text = "Nome do personagem"
	creator_name_input.text = character_name if character_created else ""
	creator_name_input.custom_minimum_size.y = 46
	layout.add_child(creator_name_input)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(scroll)
	var options_column := VBoxContainer.new()
	options_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	options_column.add_theme_constant_override("separation", 8)
	scroll.add_child(options_column)
	for key in ["skin", "hair_color", "hair_style", "shirt", "pants", "accessory"]:
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 8)
		options_column.add_child(line)
		var label := Label.new()
		label.text = _creator_label(key)
		label.custom_minimum_size.x = 145
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		line.add_child(label)
		var choice := OptionButton.new()
		choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for option in creator_options[key]:
			choice.add_item(option)
		choice.selected = int(appearance.get(key, 0))
		choice.item_selected.connect(_on_appearance_selected.bind(key))
		line.add_child(choice)
		creator_values[key] = choice
	var finish := Button.new()
	finish.text = "CONFIRMAR E COMEÇAR"
	finish.custom_minimum_size.y = 54
	finish.add_theme_font_size_override("font_size", 18)
	finish.add_theme_stylebox_override("normal", _make_button_style(Color(0.08, 0.38, 0.62, 1.0)))
	finish.pressed.connect(_finish_character_creation)
	layout.add_child(finish)
	_apply_appearance()

func _creator_label(key: String) -> String:
	match key:
		"skin": return "Tom de pele"
		"hair_color": return "Cor do cabelo"
		"hair_style": return "Penteado"
		"shirt": return "Parte de cima"
		"pants": return "Parte de baixo"
		"accessory": return "Acessórios"
	return key

func _on_appearance_selected(index: int, key: String) -> void:
	appearance[key] = index
	_apply_appearance()

func _apply_appearance() -> void:
	var skin_colors: Array[Color] = [Color(0.88, 0.68, 0.52), Color(0.57, 0.36, 0.25), Color(0.30, 0.17, 0.12)]
	var hair_colors: Array[Color] = [Color(0.035, 0.024, 0.018), Color(0.20, 0.095, 0.045), Color(0.72, 0.53, 0.24), Color(0.48, 0.12, 0.055)]
	var shirt_colors: Array[Color] = [Color(0.055, 0.19, 0.29), Color(0.82, 0.82, 0.78), Color(0.55, 0.08, 0.10), Color(0.10, 0.34, 0.20)]
	var pants_colors: Array[Color] = [Color(0.075, 0.09, 0.12), Color(0.12, 0.22, 0.38), Color(0.48, 0.36, 0.23)]
	var skin: Color = skin_colors[clampi(int(appearance.get("skin", 1)), 0, skin_colors.size() - 1)]
	var hair: Color = hair_colors[clampi(int(appearance.get("hair_color", 0)), 0, hair_colors.size() - 1)]
	var shirt: Color = shirt_colors[clampi(int(appearance.get("shirt", 0)), 0, shirt_colors.size() - 1)]
	var pants: Color = pants_colors[clampi(int(appearance.get("pants", 0)), 0, pants_colors.size() - 1)]
	_apply_material_category(visual_root, ["skin", "body", "face"], skin)
	_apply_material_category(visual_root, ["hair"], hair)
	_apply_material_category(visual_root, ["shirt", "top", "cloth"], shirt)
	_apply_material_category(visual_root, ["pants", "trouser"], pants)
	if visual_root.has_node("CabeloTopo"):
		var hair_nodes := ["CabeloTopo", "CabeloNuca", "CabeloLateralE", "CabeloLateralD", "Franja"]
		for node_name in hair_nodes:
			var hair_node := visual_root.get_node_or_null(node_name) as MeshInstance3D
			if hair_node != null and hair_node.material_override is StandardMaterial3D:
				var material := (hair_node.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
				material.albedo_color = hair
				hair_node.material_override = material
			var shirt_node := visual_root.get_node_or_null("Tronco") as MeshInstance3D
			if shirt_node != null:
				var shirt_material := StandardMaterial3D.new()
				shirt_material.albedo_color = shirt
				shirt_node.material_override = shirt_material
			var pants_node := visual_root.get_node_or_null("FaixaCintura") as MeshInstance3D
			if pants_node != null:
				var pants_material := StandardMaterial3D.new()
				pants_material.albedo_color = pants
				pants_node.material_override = pants_material
		_apply_accessory()

func _apply_material_category(node: Node, keywords: Array, color: Color) -> void:
	if node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		var material_name := str(mesh_node.name).to_lower()
		for keyword in keywords:
			if material_name.contains(str(keyword)):
				var material := StandardMaterial3D.new()
				material.albedo_color = color
				mesh_node.material_override = material
				break
	for child in node.get_children():
		_apply_material_category(child, keywords, color)

func _apply_accessory() -> void:
	if visual_root == null:
		return
	for old_name in ["AcessorioOculos", "AcessorioBone", "CabeloEstiloExtra"]:
		var old := visual_root.get_node_or_null(old_name)
		if old != null:
			old.queue_free()
	var style := int(appearance.get("hair_style", 0))
	if style == 1:
		var top := MeshInstance3D.new()
		top.name = "CabeloEstiloExtra"
		var mesh := SphereMesh.new()
		mesh.radius = 0.15
		mesh.height = 0.22
		top.mesh = mesh
		top.position = Vector3(0, 2.10, 0.02)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.06, 0.035, 0.02)
		top.material_override = mat
		visual_root.add_child(top)
	elif style == 2:
		var side := MeshInstance3D.new()
		side.name = "CabeloEstiloExtra"
		var mesh := CapsuleMesh.new()
		mesh.radius = 0.095
		mesh.height = 0.55
		side.mesh = mesh
		side.position = Vector3(0, 1.70, -0.10)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.08, 0.045, 0.025)
		side.material_override = mat
		visual_root.add_child(side)
	var accessory := int(appearance.get("accessory", 0))
	if accessory == 1:
		for side in [-1.0, 1.0]:
			var lens := MeshInstance3D.new()
			lens.name = "AcessorioOculos"
			var mesh := BoxMesh.new()
			mesh.size = Vector3(0.09, 0.055, 0.018)
			lens.mesh = mesh
			lens.position = Vector3(0.064 * side, 1.90, 0.195)
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.025, 0.025, 0.03)
			lens.material_override = mat
			visual_root.add_child(lens)
	elif accessory == 2:
		var cap := MeshInstance3D.new()
		cap.name = "AcessorioBone"
		var mesh := SphereMesh.new()
		mesh.radius = 0.21
		mesh.height = 0.12
		cap.mesh = mesh
		cap.position = Vector3(0, 2.04, 0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.12, 0.30, 0.48)
		cap.material_override = mat
		visual_root.add_child(cap)

func _finish_character_creation() -> void:
	character_name = creator_name_input.text.strip_edges()
	if character_name.is_empty():
		character_name = "Meu personagem"
	character_created = true
	creator_open = false
	if is_instance_valid(creator_panel):
		creator_panel.queue_free()
	status_label.text = "Bem-vindo(a), %s! Sua vida começa agora." % character_name
	_save_game()

func _save_game() -> void:
	var save := ConfigFile.new()
	save.set_value("player", "money", money)
	save.set_value("player", "hunger", hunger)
	save.set_value("player", "energy", energy)
	save.set_value("player", "home_owned", home_owned)
	save.set_value("player", "position", global_position if global_position.y > -10.0 else Vector3(0.0, 1.2, 12.0))
	save.set_value("player", "inside_home", inside_home)
	save.set_value("player", "character_created", character_created)
	save.set_value("player", "character_name", character_name)
	save.set_value("player", "appearance", appearance)
	var result := save.save(SAVE_PATH)
	if result != OK:
		push_warning("Não foi possível salvar o progresso: %s" % error_string(result))

func _load_game() -> void:
	var save := ConfigFile.new()
	var result := save.load(SAVE_PATH)
	if result != OK:
		_update_life_hud()
		return
	character_created = bool(save.get_value("player", "character_created", false))
	character_name = str(save.get_value("player", "character_name", "Meu personagem"))
	appearance = save.get_value("player", "appearance", appearance)
	money = int(save.get_value("player", "money", 0))
	hunger = clampf(float(save.get_value("player", "hunger", 100.0)), 0.0, 100.0)
	energy = clampf(float(save.get_value("player", "energy", 100.0)), 0.0, 100.0)
	home_owned = bool(save.get_value("player", "home_owned", false))
	global_position = save.get_value("player", "position", Vector3(0, 1.2, 12))
	if global_position.y < -10.0:
		global_position = Vector3(0.0, 1.2, 12.0)
	inside_home = bool(save.get_value("player", "inside_home", false)) and home_owned
	home_interior_root.visible = inside_home
	if inside_home:
		interaction_kind = "exit"
		interaction_button.visible = true
		interaction_button.text = "SAIR DE CASA"
	_update_life_hud()
	status_label.text = "Progresso carregado automaticamente."

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_save_game()
