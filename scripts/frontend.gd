extends Control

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

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_shell()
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
	header.add_theme_stylebox_override("panel", _style_panel(Color("#17232b"), 0))
	outer.add_child(header)
	var headrow := HBoxContainer.new()
	headrow.add_theme_constant_override("separation", 12)
	header.add_child(headrow)
	var brand := VBoxContainer.new()
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand.add_child(_label("ENTREVIDAS", 23, ACCENT, true))
	brand.add_child(_label("Pequenas escolhas. Grandes histórias.", 11, MUTED))
	headrow.add_child(brand)
	headrow.add_child(_label("PRÉVIA DE INTERFACE", 11, MINT, true))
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
	var pages := [["inicio","⌂  Início"],["personagem","☺  Pessoas"],["jogo","◈  Vida"],["construcao","⌂  Casa"],["bairro","◇  Bairro"],["profissoes","✦  Carreira"],["opcoes","⚙  Opções"]]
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
		"carreira": show_page("profissoes")
		"voltar": show_page("inicio")
		_: pass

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

func _page_home() -> void:
	page_host.add_child(_label("SUA VIDA, DO SEU JEITO", 13, MINT, true))
	var row := _columns()
	var left: VBoxContainer = row[0]
	var right: VBoxContainer = row[1]
	left.add_child(_label("Uma história que só você pode contar.", 30, INK, true))
	left.add_child(_card("ENTREVIDAS", "Crie personagens, cuide da casa, conheça o bairro e descubra caminhos. Não existe um jeito certo de viver.", ACCENT))
	left.add_child(_button("COMEÇAR UMA NOVA VIDA", "novo", true))
	left.add_child(_button("CONTINUAR", "continuar"))
	left.add_child(_button("OPÇÕES", "voltar"))
	var art := ColorRect.new()
	art.custom_minimum_size = Vector2(0, 330)
	art.size_flags_vertical = Control.SIZE_EXPAND_FILL
	art.color = Color("#344e4c")
	var artbox := VBoxContainer.new()
	artbox.alignment = BoxContainer.ALIGNMENT_CENTER
	artbox.add_theme_constant_override("separation", 10)
	artbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.add_child(artbox)
	var skyline := _label("⌂       ◇       ⌂\n\n      ◇       ⌂", 52, Color("#f0c58b"), true)
	skyline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	artbox.add_child(skyline)
	var caption := _label("UM BAIRRO CHEIO DE POSSIBILIDADES", 13, INK, true)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	artbox.add_child(caption)
	right.add_child(art)

func _page_character() -> void:
	page_host.add_child(_label("CRIAR MORADORES  /  PERSONALIZAÇÃO", 13, MINT, true))
	page_host.add_child(_label("Quem vai viver esta história?", 27, INK, true))
	var row := _columns()
	var left: VBoxContainer = row[0]
	var right: VBoxContainer = row[1]
	var avatar := _card("PRÉVIA DO PERSONAGEM", "Modelo 3D personalizável — integração visual futura.", MINT)
	var art := ColorRect.new()
	art.custom_minimum_size = Vector2(0, 270)
	art.color = Color("#40565a")
	var a := _label("◉\nPERSONAGEM 3D", 24, INK, true)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	a.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	a.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.add_child(a)
	avatar.add_child(art)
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
	page_host.add_child(_label("ROTINA E HISTÓRIAS  /  CASA", 13, MINT, true))
	var row := _columns()
	var left: VBoxContainer = row[0]
	var right: VBoxContainer = row[1]
	var scene := _card("SALA DE ESTAR · PRÉVIA DO MUNDO", "Área ilustrativa do ambiente.", ACCENT)
	var room := ColorRect.new()
	room.custom_minimum_size = Vector2(0, 390)
	room.color = Color("#52645c")
	var roomlabel := _label("▱          ▣          ◇\n\n\n      SALA DE ESTAR\n      PERSONAGEM 3D", 25, INK, true)
	roomlabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	roomlabel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	roomlabel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	room.add_child(roomlabel)
	scene.add_child(room)
	left.add_child(scene)
	left.add_child(_card("FILA DE AÇÕES", "Preparar café  ·  Conversar com vizinha  ·  Tomar banho", MINT))
	left.add_child(_card("DESEJOS E SONHO DE VIDA", "Aprender uma receita nova  ·  Fazer uma amizade  ·  Abrir o próprio negócio", ACCENT))
	right.add_child(_card("SEG · 08:30", "Dia e hora", MINT))
	var stats := GridContainer.new()
	stats.columns = 2
	stats.add_theme_constant_override("h_separation", 8)
	stats.add_theme_constant_override("v_separation", 8)
	for data in [["DINHEIRO","$ 1.250"],["FOME","72%"],["ENERGIA","85%"],["HIGIENE","60%"],["BANHEIRO","90%"],["DIVERSÃO","48%"],["AMIZADE","55%"]]:
		stats.add_child(_metric(data[0], data[1]))
	right.add_child(stats)
	right.add_child(_section_box("VELOCIDADE", "Ⅱ Pausar     ▶ Normal     ▶▶ Rápido", ACCENT))
	right.add_child(_card("CARREIRA E HABILIDADES", "Culinária Lv. 2  ·  Tecnologia Lv. 1  ·  Criatividade Lv. 3", MINT))
	right.add_child(_card("RELACIONAMENTOS", "Lia — Amiga  ·  Bruno — Conhecido", ROSE))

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
	var floor := ColorRect.new()
	floor.custom_minimum_size = Vector2(0, 390)
	floor.color = Color("#8b8b78")
	var floor_label := _label("┌────────────────────┐\n│       SALA      │ QUARTO       │\n│                 │              │\n├─────────────────┴───────┐      │\n│       COZINHA           │      │\n└─────────────────────────┴──────┘", 20, Color("#202b2c"), true)
	floor_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	floor_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	floor_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	floor.add_child(floor_label)
	left.add_child(floor)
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
	var map := ColorRect.new()
	map.custom_minimum_size = Vector2(0, 420)
	map.color = Color("#3b5650")
	var maptext := _label("⌂ CASA         ✿ PARQUE\n\n\n      ━━━━━ RUA ━━━━━\n\n\n☕ CAFETERIA       ⌂ VIZINHOS", 23, INK, true)
	maptext.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	maptext.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	maptext.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	map.add_child(maptext)
	left.add_child(map)
	right.add_child(_card("CASA DA LIA", "Uma vizinha para conhecer e convidar para conversar.", ROSE))
	right.add_child(_button("VISITAR VIZINHA", "continuar"))
	right.add_child(_card("CAFETERIA DO LARGO", "Um lugar para fazer amizades e passar o tempo.", ACCENT))
	right.add_child(_button("VISITAR CAFETERIA", "continuar"))
	right.add_child(_card("PARQUE DAS ÁRVORES", "Caminhos, bancos e espaço para relaxar.", MINT))
	right.add_child(_button("IR AO PARQUE", "continuar"))
	right.add_child(_button("PROCURAR OUTRA CASA", "construcao"))

func _page_careers() -> void:
	page_host.add_child(_label("PROFISSÕES  /  TRABALHO E CONQUISTAS", 13, MINT, true))
	page_host.add_child(_label("Escolha seu caminho", 27, INK, true))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	page_host.add_child(grid)
	grid.add_child(_career_card("CULINÁRIA", "Auxiliar · Cozinheiro · Chef · Chef executivo", "Habilidade: Culinária", "$ 900 / semana"))
	grid.add_child(_career_card("TECNOLOGIA", "Suporte · Técnico · Desenvolvedor · Especialista", "Habilidade: Tecnologia", "$ 1.100 / semana"))
	grid.add_child(_career_card("ARTES", "Assistente · Artista · Criador · Diretor criativo", "Habilidade: Criatividade", "$ 850 / semana"))
	var row := _columns()
	row[0].add_child(_card("DESEMPENHO NO TRABALHO", "Pontualidade · Humor · Habilidade · Relação com colegas", MINT))
	row[1].add_child(_card("ESCOLHAS NO EXPEDIENTE", "Ajudar colega  ·  Fazer hora extra  ·  Aprender uma técnica", ACCENT))

func _career_card(name: String, ranks: String, skill: String, salary: String) -> PanelContainer:
	var p := _card(name, ranks, ACCENT)
	var box := p.get_child(0) as VBoxContainer
	box.add_child(_label(skill, 13, MINT))
	box.add_child(_label("Salário inicial: " + salary, 13, INK))
	box.add_child(_label("Desempenho: ▰▰▰▱▱", 12, MUTED))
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
