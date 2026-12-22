extends Control

class SceneIllustration extends Control:
	var kind := "home"
	func _draw() -> void:
		var w := size.x
		var h := size.y
		var ground := Color("#263f3d")
		var wall := Color("#d7c6a4")
		var wood := Color("#805b45")
		var light := Color("#efbd76")
		draw_rect(Rect2(Vector2.ZERO, size), Color("#344e4c"))
		if kind == "home":
			draw_rect(Rect2(0, h * 0.72, w, h * 0.28), ground)
			for i in range(3):
				var x := w * (0.18 + i * 0.31)
				draw_rect(Rect2(x, h * 0.38, w * 0.2, h * 0.34), wall)
				draw_colored_polygon(PackedVector2Array([Vector2(x - 12, h * 0.38), Vector2(x + w * 0.1, h * 0.19), Vector2(x + w * 0.2 + 12, h * 0.38)]), Color("#a86e55"))
				draw_rect(Rect2(x + w * 0.07, h * 0.51, w * 0.06, h * 0.21), wood)
				draw_rect(Rect2(x + w * 0.02, h * 0.44, w * 0.045, h * 0.07), Color("#8db6ae"))
				draw_rect(Rect2(x + w * 0.135, h * 0.44, w * 0.045, h * 0.07), Color("#8db6ae"))
			draw_circle(Vector2(w * 0.82, h * 0.18), min(w, h) * 0.07, light)
		elif kind == "character":
			draw_rect(Rect2(0, h * 0.78, w, h * 0.22), Color("#314a45"))
			draw_circle(Vector2(w * 0.5, h * 0.29), min(w, h) * 0.13, Color("#b87955"))
			draw_arc(Vector2(w * 0.5, h * 0.29), min(w, h) * 0.135, PI, TAU, 32, Color("#342b2a"), 13.0)
			draw_rect(Rect2(w * 0.34, h * 0.44, w * 0.32, h * 0.39), Color("#6e9b91"), true, 12.0)
			draw_rect(Rect2(w * 0.28, h * 0.48, w * 0.09, h * 0.32), Color("#b87955"), true, 8.0)
			draw_rect(Rect2(w * 0.63, h * 0.48, w * 0.09, h * 0.32), Color("#b87955"), true, 8.0)
			draw_rect(Rect2(w * 0.38, h * 0.79, w * 0.09, h * 0.17), Color("#35434d"))
			draw_rect(Rect2(w * 0.53, h * 0.79, w * 0.09, h * 0.17), Color("#35434d"))
		elif kind == "room":
			draw_rect(Rect2(0, h * 0.67, w, h * 0.33), Color("#9b8067"))
			draw_rect(Rect2(w * 0.08, h * 0.12, w * 0.84, h * 0.55), wall)
			draw_rect(Rect2(w * 0.13, h * 0.2, w * 0.2, h * 0.25), Color("#8bb5ae"))
			draw_line(Vector2(w * 0.23, h * 0.2), Vector2(w * 0.23, h * 0.45), Color("#e7e0cc"), 4)
			draw_line(Vector2(w * 0.13, h * 0.325), Vector2(w * 0.33, h * 0.325), Color("#e7e0cc"), 4)
			draw_rect(Rect2(w * 0.42, h * 0.47, w * 0.38, h * 0.18), Color("#527d73"), true, 14)
			draw_rect(Rect2(w * 0.46, h * 0.4, w * 0.3, h * 0.12), Color("#e4d7bd"), true, 12)
			draw_rect(Rect2(w * 0.69, h * 0.15, w * 0.13, h * 0.23), Color("#d69b5f"))
			draw_rect(Rect2(w * 0.72, h * 0.18, w * 0.07, h * 0.17), Color("#f5d89d"))
		elif kind == "game_room":
			var floor_poly := PackedVector2Array([Vector2(w * 0.08, h * 0.48), Vector2(w * 0.52, h * 0.18), Vector2(w * 0.94, h * 0.48), Vector2(w * 0.5, h * 0.92)])
			draw_colored_polygon(floor_poly, Color("#b58e68"))
			draw_colored_polygon(PackedVector2Array([Vector2(w * 0.08, h * 0.48), Vector2(w * 0.52, h * 0.18), Vector2(w * 0.52, h * 0.02), Vector2(w * 0.08, h * 0.30)]), Color("#e8d9bd"))
			draw_colored_polygon(PackedVector2Array([Vector2(w * 0.52, h * 0.18), Vector2(w * 0.94, h * 0.48), Vector2(w * 0.94, h * 0.30), Vector2(w * 0.52, h * 0.02)]), Color("#d8c6a8"))
			for i in range(4):
				var x := w * (0.18 + i * 0.19)
				draw_line(Vector2(x, h * 0.28), Vector2(x, h * 0.44), Color("#8bb5ae"), 5)
			# Bancada de cozinha e armários
			draw_colored_polygon(PackedVector2Array([Vector2(w * 0.12, h * 0.47), Vector2(w * 0.48, h * 0.24), Vector2(w * 0.58, h * 0.31), Vector2(w * 0.22, h * 0.55)]), Color("#e9e2d5"))
			draw_colored_polygon(PackedVector2Array([Vector2(w * 0.22, h * 0.55), Vector2(w * 0.58, h * 0.31), Vector2(w * 0.58, h * 0.39), Vector2(w * 0.22, h * 0.63)]), Color("#b7a995"))
			# Ilha central
			draw_colored_polygon(PackedVector2Array([Vector2(w * 0.38, h * 0.61), Vector2(w * 0.59, h * 0.48), Vector2(w * 0.79, h * 0.61), Vector2(w * 0.57, h * 0.76)]), Color("#eee9df"))
			draw_colored_polygon(PackedVector2Array([Vector2(w * 0.38, h * 0.61), Vector2(w * 0.57, h * 0.76), Vector2(w * 0.57, h * 0.84), Vector2(w * 0.38, h * 0.69)]), Color("#9d8068"))
			draw_colored_polygon(PackedVector2Array([Vector2(w * 0.57, h * 0.76), Vector2(w * 0.79, h * 0.61), Vector2(w * 0.79, h * 0.69), Vector2(w * 0.57, h * 0.84)]), Color("#826a59"))
			# Geladeira e fogão
			draw_rect(Rect2(w * 0.78, h * 0.20, w * 0.10, h * 0.24), Color("#d9ddd8"), true, 6)
			draw_line(Vector2(w * 0.83, h * 0.21), Vector2(w * 0.83, h * 0.42), Color("#87938e"), 3)
			draw_rect(Rect2(w * 0.28, h * 0.34, w * 0.10, h * 0.08), Color("#3b4142"), true, 5)
			for i in range(4):
				draw_circle(Vector2(w * (0.30 + (i % 2) * 0.045), h * (0.36 + floor(i / 2) * 0.035)), 4, Color("#d9d1c0"))
			# Três moradores estilizados no ambiente
			for person in [[0.30,0.59,"#c17d55","#e4a45f"],[0.64,0.48,"#a96e4e","#82aaa4"],[0.48,0.78,"#d39a70","#d47c63"]]:
				var px := w * float(person[0])
				var py := h * float(person[1])
				draw_circle(Vector2(px, py + h * 0.075), min(w, h) * 0.018, Color("#5b5148"))
				draw_circle(Vector2(px, py - h * 0.035), min(w, h) * 0.035, Color(str(person[2])))
				draw_colored_polygon(PackedVector2Array([Vector2(px - w * 0.035, py + h * 0.005), Vector2(px + w * 0.035, py + h * 0.005), Vector2(px + w * 0.045, py + h * 0.12), Vector2(px - w * 0.045, py + h * 0.12)]), Color(str(person[3])))
			draw_circle(Vector2(w * 0.49, h * 0.12), min(w,h) * 0.035, Color("#82c9df"))
		elif kind == "plan":
			draw_rect(Rect2(0, 0, w, h), Color("#d8d0b7"))
			var line := Color("#59665e")
			draw_rect(Rect2(w * 0.08, h * 0.1, w * 0.84, h * 0.8), line)
			draw_rect(Rect2(w * 0.1, h * 0.12, w * 0.4, h * 0.36), Color("#c5d3c3"))
			draw_rect(Rect2(w * 0.52, h * 0.12, w * 0.38, h * 0.36), Color("#d8c4a4"))
			draw_rect(Rect2(w * 0.1, h * 0.5, w * 0.8, h * 0.38), Color("#b6c8bc"))
			draw_rect(Rect2(w * 0.48, h * 0.1, w * 0.035, h * 0.8), line)
			draw_rect(Rect2(w * 0.08, h * 0.48, w * 0.84, h * 0.035), line)
		elif kind == "map":
			draw_rect(Rect2(0, 0, w, h), Color("#456b59"))
			for i in range(5):
				var y := h * (0.15 + i * 0.18)
				draw_line(Vector2(0, y), Vector2(w, y + 20), Color("#b4b08e"), 16)
			for i in range(4):
				var x := w * (0.12 + i * 0.24)
				draw_rect(Rect2(x, h * 0.25, w * 0.14, h * 0.15), Color("#d8c8a6"), true, 8)
				draw_colored_polygon(PackedVector2Array([Vector2(x - 5, h * 0.25), Vector2(x + w * 0.07, h * 0.12), Vector2(x + w * 0.145, h * 0.25)]), Color("#a96e58"))
				draw_circle(Vector2(x + w * 0.07, h * 0.62), min(w, h) * 0.055, Color("#8fc39a"))
				draw_rect(Rect2(x + w * 0.066, h * 0.62, w * 0.008, h * 0.15), wood)

const BG := Color("#101820")
const PANEL := Color("#1c2a32")
const PANEL_2 := Color("#263943")
const INK := Color("#f3f0e8")
const MUTED := Color("#aab8b8")
const ACCENT := Color("#e7a85b")
const MINT := Color("#83c9b2")
const ROSE := Color("#d98278")

var current_page := "inicio"
var page_host: VBoxContainer
var nav_buttons: Dictionary = {}
var sim_clock_label: Label
var sim_money_label: Label
var sim_action_label: Label
var sim_need_bars: Dictionary = {}
var sim_notice_label: Label
var sim_refresh_timer: Timer

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_shell()
	LifeSim.state_changed.connect(_refresh_game_hud)
	LifeSim.notification_added.connect(_show_sim_notification)
	sim_refresh_timer = Timer.new()
	sim_refresh_timer.wait_time = 1.0
	sim_refresh_timer.timeout.connect(_refresh_game_hud)
	add_child(sim_refresh_timer)
	sim_refresh_timer.start()
	show_page("inicio")

func _style_panel(color: Color = PANEL, radius: int = 18) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.corner_radius_top_left = radius
	s.corner_radius_top_right = radius
	s.corner_radius_bottom_left = radius
	s.corner_radius_bottom_right = radius
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 12
	s.content_margin_bottom = 12
	return s

func _label(value: String, size: int = 18, color: Color = INK, bold: bool = false) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color if not bold else INK)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func _button(value: String, action: String, primary: bool = false) -> Button:
	var b := Button.new()
	b.text = value
	b.custom_minimum_size = Vector2(0, 48)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 15)
	b.add_theme_color_override("font_color", BG if primary else INK)
	b.add_theme_stylebox_override("normal", _style_panel(ACCENT if primary else PANEL_2, 13))
	b.add_theme_stylebox_override("hover", _style_panel(MINT if primary else Color("#354b55"), 13))
	b.add_theme_stylebox_override("pressed", _style_panel(MINT, 13))
	b.pressed.connect(_on_action.bind(action))
	return b

func _card(title_text: String, description: String = "", accent: Color = ACCENT) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style_panel())
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	panel.add_child(box)
	box.add_child(_label(title_text, 17, accent, true))
	if description != "":
		box.add_child(_label(description, 14, MUTED))
	return panel

func _section(parent: VBoxContainer, title_text: String, subtitle: String = "") -> void:
	parent.add_child(_label(title_text, 21, INK, true))
	if subtitle != "":
		parent.add_child(_label(subtitle, 13, MUTED))

func _column(parent: Container, expand: bool = true) -> VBoxContainer:
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", 12)
	if expand:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(c)
	return c

func _columns() -> Array:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_host.add_child(row)
	return [_column(row), _column(row)]

func _build_shell() -> void:
	var bg := ColorRect.new()
	bg.color = BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var outer := VBoxContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("separation", 0)
	add_child(outer)
	var header := PanelContainer.new()
	header.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	header.add_theme_stylebox_override("panel", _style_panel(Color("#17232b"), 0))
	outer.add_child(header)
	var headrow := HBoxContainer.new()
	headrow.custom_minimum_size.y = 68
	headrow.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	headrow.add_theme_constant_override("separation", 12)
	header.add_child(headrow)
	var brand := VBoxContainer.new()
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand.add_child(_label("ENTREVIDAS", 23, ACCENT, true))
	brand.add_child(_label("Pequenas escolhas. Grandes histórias.", 11, MUTED))
	headrow.add_child(brand)
	var preview_label := _label("PRÉVIA DE INTERFACE", 11, MINT, true)
	preview_label.custom_minimum_size.x = 150
	preview_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	headrow.add_child(preview_label)
	var update_button := Button.new()
	update_button.text = "↓  ATUALIZAR"
	update_button.custom_minimum_size = Vector2(142, 44)
	update_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	update_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	update_button.add_theme_font_size_override("font_size", 13)
	update_button.add_theme_color_override("font_color", BG)
	update_button.add_theme_stylebox_override("normal", _style_panel(ACCENT, 12))
	update_button.add_theme_stylebox_override("hover", _style_panel(MINT, 12))
	update_button.add_theme_stylebox_override("pressed", _style_panel(MINT, 12))
	update_button.pressed.connect(_open_update_page)
	headrow.add_child(update_button)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 0)
	outer.add_child(body)
	var sidebar := PanelContainer.new()
	sidebar.custom_minimum_size.x = 148
	sidebar.add_theme_stylebox_override("panel", _style_panel(Color("#17232b"), 0))
	body.add_child(sidebar)
	var nav := VBoxContainer.new()
	nav.add_theme_constant_override("separation", 8)
	sidebar.add_child(nav)
	var pages := [["inicio","⌂  Início"],["personagem","☺  Pessoas"],["jogo","◈  Jogo"],["construcao","⌂  Casa"],["bairro","◇  Bairro"],["opcoes","⚙  Opções"]]
	for item in pages:
		var b := Button.new()
		b.text = item[1]
		b.custom_minimum_size = Vector2(0, 48)
		b.add_theme_font_size_override("font_size", 14)
		b.add_theme_stylebox_override("normal", _style_panel(PANEL, 12))
		b.add_theme_stylebox_override("hover", _style_panel(PANEL_2, 12))
		b.add_theme_color_override("font_color", INK)
		b.pressed.connect(show_page.bind(item[0]))
		nav.add_child(b)
		nav_buttons[item[0]] = b
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 0)
	body.add_child(content)
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)
	page_host = VBoxContainer.new()
	page_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_host.add_theme_constant_override("separation", 14)
	page_host.add_theme_constant_override("margin_left", 20)
	page_host.add_theme_constant_override("margin_right", 20)
	page_host.add_theme_constant_override("margin_top", 16)
	page_host.add_theme_constant_override("margin_bottom", 20)
	scroll.add_child(page_host)

func _open_update_page() -> void:
	OS.shell_open("https://github.com/juliaemanuelep/Vida-Brasileira-3D/releases/download/android-latest/VidaBrasileira3D.apk")

func _clear_page() -> void:
	for child in page_host.get_children():
		child.queue_free()

func _on_action(action: String) -> void:
	match action:
		"novo": show_page("personagem")
		"continuar": show_page("jogo")
		"pessoas": show_page("personagem")
		"casa": show_page("construcao")
		"bairro": show_page("bairro")
		"voltar": show_page("inicio")
		"opcoes": show_page("opcoes")
		"vida": show_page("vida")
		"carreira": show_page("profissoes")
		"celular": show_page("celular")
		_:
			if action.begins_with("sim:"):
				var action_id := action.trim_prefix("sim:")
				if not LifeSim.start_action(action_id):
					_show_sim_notification("Não foi possível iniciar essa ação agora.")
				_refresh_game_hud()
			elif action.begins_with("job:"):
				var job_id := action.trim_prefix("job:")
				match job_id:
					"cooking": LifeSim.set_career("Culinária", 900)
					"technology": LifeSim.set_career("Tecnologia", 1100)
					"arts": LifeSim.set_career("Artes", 850)
				show_page("profissoes")

func show_page(page: String) -> void:
	current_page = page
	_clear_page()
	for key in nav_buttons:
		var b: Button = nav_buttons[key]
		b.add_theme_stylebox_override("normal", _style_panel(ACCENT if key == page else PANEL, 12))
		b.add_theme_color_override("font_color", BG if key == page else INK)
	match page:
		"inicio": _page_home()
		"personagem": _page_character()
		"jogo": _page_game()
		"construcao": _page_build()
		"bairro": _page_neighborhood()
		"profissoes": _page_careers()
		"opcoes": _page_options()
		"celular": _page_phone()
		"vida": _page_life()

func _illustration(kind: String, height: float) -> Control:
	var art := SceneIllustration.new()
	art.kind = kind
	art.custom_minimum_size = Vector2(0, height)
	art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return art

func _page_home() -> void:
	page_host.add_child(_label("SUA VIDA, DO SEU JEITO", 13, MINT, true))
	var row := _columns()
	var left: VBoxContainer = row[0]
	var right: VBoxContainer = row[1]
	left.add_child(_label("Uma história que só você pode contar.", 30, INK, true))
	left.add_child(_card("ENTREVIDAS", "Crie personagens, cuide da casa, conheça o bairro e descubra caminhos. Não existe um jeito certo de viver.", ACCENT))
	left.add_child(_button("COMEÇAR UMA NOVA VIDA", "novo", true))
	left.add_child(_button("CONTINUAR", "continuar"))
	left.add_child(_button("OPÇÕES", "opcoes"))
	var art := _illustration("home", 330)
	right.add_child(art)
	right.add_child(_card("UM NOVO COMEÇO", "Seu primeiro lar está esperando. Conheça pessoas, descubra lugares e construa sua própria rotina.", MINT))

func _page_character() -> void:
	page_host.add_child(_label("CRIAR MORADORES  /  PERSONALIZAÇÃO", 13, MINT, true))
	page_host.add_child(_label("Quem vai viver esta história?", 27, INK, true))
	var row := _columns()
	var left: VBoxContainer = row[0]
	var right: VBoxContainer = row[1]
	var avatar := _card("PRÉVIA DO PERSONAGEM", "Modelo 3D personalizável — integração visual futura.", MINT)
	avatar.add_child(_illustration("character", 270))
	left.add_child(avatar)
	left.add_child(_button("＋ ADICIONAR OUTRO MORADOR", "pessoas"))
	_add_field_to(left, "Nome", "Ex.: Alex")
	_add_choice_to(left, "Fase da vida", ["Jovem","Adulto","Idoso"])
	_add_choice_to(left, "Tom de pele", ["Claro","Médio","Escuro","Retinto"])
	_add_choice_to(right, "Cabelo", ["Curto","Cacheado","Comprido","Tranças","Raspado"])
	_add_choice_to(right, "Cor do cabelo", ["Preto","Castanho","Loiro","Ruivo","Colorido"])
	_add_choice_to(right, "Roupa", ["Casual","Urbana","Clássica","Esportiva"])
	_add_choice_to(right, "Personalidade", ["Criativo","Sociável","Determinado","Tranquilo","Curioso"])
	_add_choice_to(right, "Sonho de vida", ["Ter uma família","Ser referência na carreira","Criar algo incrível","Conhecer o mundo"])
	right.add_child(_button("CONFIRMAR PERSONAGEM (VISUAL)", "continuar", true))

func _add_field_to(parent: VBoxContainer, caption: String, hint: String) -> void:
	var box := VBoxContainer.new()
	box.add_child(_label(caption, 14, MUTED, true))
	var field := LineEdit.new()
	field.placeholder_text = hint
	field.custom_minimum_size.y = 46
	field.add_theme_stylebox_override("normal", _style_panel(PANEL_2, 12))
	field.add_theme_color_override("font_color", INK)
	box.add_child(field)
	parent.add_child(box)

func _add_choice_to(parent: VBoxContainer, caption: String, choices: Array) -> void:
	var box := VBoxContainer.new()
	box.add_child(_label(caption, 14, MUTED, true))
	var pick := OptionButton.new()
	pick.custom_minimum_size.y = 46
	pick.add_theme_stylebox_override("normal", _style_panel(PANEL_2, 12))
	pick.add_theme_color_override("font_color", INK)
	for choice in choices:
		pick.add_item(str(choice))
	box.add_child(pick)
	parent.add_child(box)

func _page_game() -> void:
	page_host.add_child(_label("CASA DOS MORAES  ·  SIMULAÇÃO EM ANDAMENTO", 13, MINT, true))
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	page_host.add_child(top)
	sim_clock_label = _label("", 16, INK, true)
	sim_money_label = _label("", 16, ACCENT, true)
	top.add_child(_card("HORÁRIO", ""))
	top.get_child(0).add_child(sim_clock_label)
	top.add_child(_card("DINHEIRO", ""))
	top.get_child(1).add_child(sim_money_label)
	var phone_button := _button("▣  CELULAR DO PERSONAGEM", "celular", true)
	phone_button.custom_minimum_size = Vector2(220, 58)
	top.add_child(phone_button)
	var world := PanelContainer.new()
	world.add_theme_stylebox_override("panel", _style_panel(Color("#263b39"), 16))
	var world_box := VBoxContainer.new()
	world_box.add_theme_constant_override("separation", 6)
	world.add_child(world_box)
	world_box.add_child(_illustration("game_room", 285))
	world_box.add_child(_label("Alex · Cozinha     Lia · Conversa     Noah · Estuda", 13, INK, true))
	page_host.add_child(world)
	var phone_bar := HBoxContainer.new()
	phone_bar.add_theme_constant_override("separation", 8)
	page_host.add_child(phone_bar)
	phone_bar.add_child(_button("▣  ABRIR CELULAR", "celular", true))
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 10)
	page_host.add_child(columns)
	var needs_box := _column(columns)
	needs_box.add_child(_label("NECESSIDADES", 16, MINT, true))
	sim_need_bars.clear()
	for item in [["hunger","Fome"],["energy","Energia"],["hygiene","Higiene"],["bladder","Banheiro"],["fun","Diversão"],["social","Social"]]:
		var line := VBoxContainer.new()
		line.add_child(_label(item[1], 12, MUTED))
		var bar := ProgressBar.new()
		bar.min_value = 0
		bar.max_value = 100
		bar.custom_minimum_size.y = 13
		bar.show_percentage = false
		line.add_child(bar)
		needs_box.add_child(line)
		sim_need_bars[item[0]] = bar
	var actions_box := _column(columns)
	actions_box.add_child(_label("AÇÕES DO PERSONAGEM", 16, ACCENT, true))
	sim_action_label = _label("Nenhuma ação em andamento", 13, MUTED)
	actions_box.add_child(sim_action_label)
	var action_grid := GridContainer.new()
	action_grid.columns = 2
	action_grid.add_theme_constant_override("h_separation", 6)
	action_grid.add_theme_constant_override("v_separation", 6)
	actions_box.add_child(action_grid)
	for item in [["Comer","eat"],["Dormir","sleep"],["Tomar banho","shower"],["Banheiro","toilet"],["Assistir TV","watch"],["Conversar","socialize"],["Cozinhar","cook"],["Trabalhar","work"]]:
		var action_button := _button(item[0], "sim:" + item[1], false)
		action_button.custom_minimum_size = Vector2(0, 42)
		action_grid.add_child(action_button)
	sim_notice_label = _label("", 12, MINT)
	actions_box.add_child(sim_notice_label)
	_refresh_game_hud()

func _refresh_game_hud() -> void:
	if not is_inside_tree() or sim_clock_label == null:
		return
	sim_clock_label.text = LifeSim.get_clock_text()
	sim_money_label.text = "§ %d" % int(LifeSim.money)
	for key in sim_need_bars:
		var bar: ProgressBar = sim_need_bars[key]
		bar.value = float(LifeSim.needs.get(key, 0.0))
	if sim_action_label != null:
		if LifeSim.current_action == "":
			sim_action_label.text = "Nenhuma ação em andamento"
		else:
			sim_action_label.text = "Em andamento: %s · %d%%" % [LifeSim.current_action, int(LifeSim.get_action_progress() * 100.0)]

func _show_sim_notification(message: String) -> void:
	if sim_notice_label != null:
		sim_notice_label.text = message

func _section_box(title_text: String, body: String, accent: Color) -> PanelContainer:
	return _card(title_text, body, accent)

func _metric(title_text: String, value: String) -> PanelContainer:
	var p := _card(title_text, value, MINT)
	p.custom_minimum_size = Vector2(0, 72)
	return p

func _page_build() -> void:
	page_host.add_child(_label("CONSTRUÇÃO  /  PERSONALIZE SUA CASA", 13, MINT, true))
	var row := _columns()
	var left: VBoxContainer = row[0]
	var right: VBoxContainer = row[1]
	left.add_child(_label("Construir e decorar", 27, INK, true))
	left.add_child(_card("PLANTA DA CASA", "Prévia do ambiente e dos cômodos.", ACCENT))
	left.add_child(_illustration("plan", 390))
	_add_choice_to(right, "Categoria", ["Paredes","Pisos","Móveis","Decoração"])
	_add_choice_to(right, "Item", ["Sofá","Cama","Geladeira","Fogão","Mesa","Cadeira","Pia","Chuveiro","Luminária","Planta"])
	right.add_child(_card("FERRAMENTAS", "Selecione um objeto para posicionar na planta.", MINT))
	var actions := HBoxContainer.new()
	actions.add_child(_button("↻ Girar", "casa"))
	actions.add_child(_button("$ Vender", "casa"))
	right.add_child(actions)
	right.add_child(_label("Catálogo visual · 10 móveis na primeira versão", 13, MUTED))

func _page_neighborhood() -> void:
	page_host.add_child(_label("BAIRRO  /  LUGARES E PESSOAS", 13, MINT, true))
	page_host.add_child(_label("Conheça o bairro", 27, INK, true))
	var row := _columns()
	var left: VBoxContainer = row[0]
	var right: VBoxContainer = row[1]
	left.add_child(_illustration("map", 420))
	right.add_child(_card("CASA DA LIA", "Uma vizinha para conhecer e convidar para conversar.", ROSE))
	right.add_child(_button("VISITAR VIZINHA", "continuar"))
	right.add_child(_card("CAFETERIA DO LARGO", "Um lugar para fazer amizades e passar o tempo.", ACCENT))
	right.add_child(_button("VISITAR CAFETERIA", "continuar"))
	right.add_child(_card("PARQUE DAS ÁRVORES", "Caminhos, bancos e espaço para relaxar.", MINT))
	right.add_child(_button("IR AO PARQUE", "continuar"))
	right.add_child(_button("PROCURAR OUTRA CASA", "construcao"))

func _page_phone() -> void:
	page_host.add_child(_label("DISPOSITIVO PESSOAL", 13, MINT, true))
	page_host.add_child(_label("Celular de Alex", 27, INK, true))
	var row := _columns()
	var left: VBoxContainer = row[0]
	var right: VBoxContainer = row[1]
	var phone := PanelContainer.new()
	phone.custom_minimum_size = Vector2(0, 420)
	phone.add_theme_stylebox_override("panel", _style_panel(Color("#070b10"), 28))
	var screen := VBoxContainer.new()
	screen.add_theme_constant_override("separation", 16)
	phone.add_child(screen)
	screen.add_child(_label("09:41   ●  Wi-Fi  ▰", 12, MUTED))
	screen.add_child(_label("Olá, Alex", 25, INK, true))
	screen.add_child(_label("O que você quer consultar?", 14, MUTED))
	screen.add_child(_button("♡  MINHA VIDA", "vida", true))
	screen.add_child(_button("▣  CARREIRA E TRABALHO", "carreira"))
	screen.add_child(_button("←  VOLTAR AO JOGO", "continuar"))
	left.add_child(phone)
	right.add_child(_card("CELULAR DO PERSONAGEM", "As opções de vida pessoal e carreira ficam disponíveis aqui, dentro do aparelho que o morador poderá consultar.", MINT))
	right.add_child(_card("NA PRÓXIMA ETAPA", "Abertura do celular como uma interação do personagem no cenário 3D, com animação de pegar e olhar o aparelho.", ACCENT))

func _page_life() -> void:
	page_host.add_child(_label("CELULAR  /  VIDA PESSOAL", 13, MINT, true))
	page_host.add_child(_label("Minha vida", 27, INK, true))
	var row := _columns()
	row[0].add_child(_card("SONHO DE VIDA", "Construir uma família e ter uma casa acolhedora.", ACCENT))
	row[0].add_child(_card("DESEJOS ATUAIS", "Fazer uma amizade · Preparar uma refeição · Descansar", MINT))
	row[1].add_child(_card("PERSONALIDADE", "Criativo · Sociável · Curioso", ROSE))
	row[1].add_child(_card("RELACIONAMENTOS", "Lia — Amiga · Bruno — Conhecido", MINT))
	page_host.add_child(_button("VOLTAR AO CELULAR", "celular"))

func _page_careers() -> void:
	page_host.add_child(_label("CELULAR  /  TRABALHO E CONQUISTAS", 13, MINT, true))
	page_host.add_child(_label("Escolha seu caminho", 27, INK, true))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	page_host.add_child(grid)
	grid.add_child(_career_card("CULINÁRIA", "Auxiliar · Cozinheiro · Chef · Chef executivo", "Habilidade: Culinária", "$ 900 / semana", "job:cooking"))
	grid.add_child(_career_card("TECNOLOGIA", "Suporte · Técnico · Desenvolvedor · Especialista", "Habilidade: Tecnologia", "$ 1.100 / semana", "job:technology"))
	grid.add_child(_career_card("ARTES", "Assistente · Artista · Criador · Diretor criativo", "Habilidade: Criatividade", "$ 850 / semana", "job:arts"))
	var row := _columns()
	row[0].add_child(_card("DESEMPENHO NO TRABALHO", "Pontualidade · Humor · Habilidade · Relação com colegas", MINT))
	row[1].add_child(_card("ESCOLHAS NO EXPEDIENTE", "Ajudar colega  ·  Fazer hora extra  ·  Aprender uma técnica", ACCENT))
	page_host.add_child(_button("VOLTAR AO CELULAR", "celular"))

func _career_card(name: String, ranks: String, skill: String, salary: String, action: String) -> PanelContainer:
	var p := _card(name, ranks, ACCENT)
	var box := p.get_child(0) as VBoxContainer
	box.add_child(_label(skill, 13, MINT))
	box.add_child(_label("Salário inicial: " + salary, 13, INK))
	box.add_child(_label("Desempenho: ▰▰▰▱▱", 12, MUTED))
	box.add_child(_button("ESCOLHER CARREIRA", action, true))
	return p

func _page_options() -> void:
	page_host.add_child(_label("PREFERÊNCIAS", 13, MINT, true))
	page_host.add_child(_label("Opções", 27, INK, true))
	var row := _columns()
	_add_choice_to(row[0], "Volume", ["Silencioso","Baixo","Médio","Alto"])
	_add_choice_to(row[0], "Qualidade visual", ["Econômica","Equilibrada","Alta"])
	_add_choice_to(row[1], "Idioma", ["Português"])
	row[1].add_child(_card("ACESSIBILIDADE", "Textos legíveis, botões grandes e interface adaptada para toque.", MINT))
	row[1].add_child(_button("VOLTAR AO INÍCIO", "voltar"))
