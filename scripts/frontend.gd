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
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 14
	s.content_margin_bottom = 14
	return s

func _label(value: String, size: int = 18, color: Color = INK, bold: bool = false) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color("#00000000"))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if bold:
		l.add_theme_color_override("font_color", INK)
	return l

func _button(value: String, action: String, primary: bool = false) -> Button:
	var b := Button.new()
	b.text = value
	b.custom_minimum_size = Vector2(0, 54)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 16)
	b.add_theme_color_override("font_color", BG if primary else INK)
	b.add_theme_stylebox_override("normal", _style_panel(ACCENT if primary else PANEL_2, 14))
	b.add_theme_stylebox_override("hover", _style_panel(MINT if primary else Color("#354b55"), 14))
	b.add_theme_stylebox_override("pressed", _style_panel(MINT, 14))
	b.pressed.connect(_on_action.bind(action))
	return b

func _card(title_text: String, description: String = "", accent: Color = ACCENT) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style_panel())
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var heading := _label(title_text, 19, accent, true)
	box.add_child(heading)
	if description != "":
		box.add_child(_label(description, 15, MUTED))
	return panel

func _section(parent: VBoxContainer, title_text: String, subtitle: String = "") -> void:
	parent.add_child(_label(title_text, 23, INK, true))
	if subtitle != "":
		parent.add_child(_label(subtitle, 14, MUTED))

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
	headrow.add_child(brand)
	brand.add_child(_label("ENTREVIDAS", 25, ACCENT, true))
	brand.add_child(_label("Pequenas escolhas. Grandes histórias.", 12, MUTED))
	headrow.add_child(_label("●  DEMO VISUAL", 11, MINT, true))
	var nav_scroll := ScrollContainer.new()
	nav_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	nav_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	nav_scroll.custom_minimum_size.y = 62
	outer.add_child(nav_scroll)
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 7)
	nav_scroll.add_child(nav)
	var pages := [["inicio","Início"],["personagem","Pessoas"],["jogo","Vida"],["construcao","Casa"],["bairro","Bairro"],["profissoes","Carreira"],["opcoes","Opções"]]
	for item in pages:
		var b := Button.new()
		b.text = item[1]
		b.custom_minimum_size = Vector2(104, 46)
		b.add_theme_font_size_override("font_size", 14)
		b.add_theme_stylebox_override("normal", _style_panel(PANEL, 12))
		b.add_theme_stylebox_override("hover", _style_panel(PANEL_2, 12))
		b.pressed.connect(show_page.bind(item[0]))
		nav.add_child(b)
		nav_buttons[item[0]] = b
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	page_host = VBoxContainer.new()
	page_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_host.add_theme_constant_override("separation", 16)
	page_host.add_theme_constant_override("margin_left", 18)
	page_host.add_theme_constant_override("margin_right", 18)
	page_host.add_theme_constant_override("margin_top", 18)
	page_host.add_theme_constant_override("margin_bottom", 26)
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
	page_host.add_child(_label("Uma história que só você pode contar.", 31, INK, true))
	var hero := _card("ENTREVIDAS", "Crie personagens, cuide da casa, conheça o bairro e descubra caminhos. Não existe um jeito certo de viver.", ACCENT)
	page_host.add_child(hero)
	var art := ColorRect.new()
	art.custom_minimum_size = Vector2(0, 210)
	art.color = Color("#344e4c")
	var artbox := VBoxContainer.new()
	artbox.alignment = BoxContainer.ALIGNMENT_CENTER
	artbox.add_theme_constant_override("separation", 6)
	art.add_child(artbox)
	var skyline := _label("⌂     ◇       ⌂       ◇      ⌂", 48, Color("#f0c58b"), true)
	skyline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	artbox.add_child(skyline)
	var caption := _label("UM BAIRRO CHEIO DE POSSIBILIDADES", 13, INK, true)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	artbox.add_child(caption)
	page_host.add_child(art)
	page_host.add_child(_button("COMEÇAR UMA NOVA VIDA", "novo", true))
	page_host.add_child(_button("CONTINUAR (PRÉVIA)", "continuar"))
	page_host.add_child(_button("OPÇÕES", "voltar"))

func _page_character() -> void:
	page_host.add_child(_label("CRIAR MORADORES", 13, MINT, true))
	page_host.add_child(_label("Quem vai viver esta história?", 29, INK, true))
	var avatar := _card("PRÉVIA DO PERSONAGEM", "Espaço reservado para o modelo 3D personalizável.", MINT)
	var art := ColorRect.new()
	art.custom_minimum_size = Vector2(0, 170)
	art.color = Color("#40565a")
	var a := _label("◉\nPERSONAGEM 3D", 24, INK, true)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	a.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	art.add_child(a)
	avatar.add_child(art)
	page_host.add_child(avatar)
	_add_field("Nome", "Ex.: Alex")
	_add_choice("Tom de pele", ["Claro","Médio","Escuro","Retinto"])
	_add_choice("Cabelo", ["Curto","Cacheado","Comprido","Tranças","Raspado"])
	_add_choice("Cor do cabelo", ["Preto","Castanho","Loiro","Ruivo","Colorido"])
	_add_choice("Roupa", ["Casual","Urbana","Clássica","Esportiva"])
	_add_choice("Personalidade", ["Criativo","Sociável","Determinado","Tranquilo","Curioso"])
	_add_choice("Sonho de vida", ["Ter uma família","Ser referência na carreira","Criar algo incrível","Conhecer o mundo"])
	_add_choice("Fase da vida", ["Jovem","Adulto","Idoso"])
	page_host.add_child(_button("＋ ADICIONAR OUTRO MORADOR", "pessoas"))
	page_host.add_child(_button("CONFIRMAR PERSONAGENS (VISUAL)", "continuar", true))

func _add_field(caption: String, hint: String) -> void:
	var box := VBoxContainer.new()
	box.add_child(_label(caption, 15, MUTED, true))
	var field := LineEdit.new()
	field.placeholder_text = hint
	field.custom_minimum_size.y = 52
	field.add_theme_stylebox_override("normal", _style_panel(PANEL_2, 12))
	field.add_theme_color_override("font_color", INK)
	box.add_child(field)
	page_host.add_child(box)

func _add_choice(caption: String, choices: Array) -> void:
	var box := VBoxContainer.new()
	box.add_child(_label(caption, 15, MUTED, true))
	var pick := OptionButton.new()
	pick.custom_minimum_size.y = 50
	pick.add_theme_stylebox_override("normal", _style_panel(PANEL_2, 12))
	pick.add_theme_color_override("font_color", INK)
	for choice in choices:
		pick.add_item(str(choice))
	box.add_child(pick)
	page_host.add_child(box)

func _page_game() -> void:
	page_host.add_child(_label("ROTINA E HISTÓRIAS", 13, MINT, true))
	page_host.add_child(_label("Casa, vida e escolhas", 29, INK, true))
	var scene := _card("SALA DE ESTAR · PRÉVIA DO MUNDO", "Área ilustrativa. A movimentação e os objetos interativos serão implementados depois.", ACCENT)
	var room := ColorRect.new()
	room.custom_minimum_size = Vector2(0, 230)
	room.color = Color("#52645c")
	var roomlabel := _label("▱       ▣       ◇\n\n      SALA DE ESTAR\n      PERSONAGEM 3D", 23, INK, true)
	roomlabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	roomlabel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	room.add_child(roomlabel)
	scene.add_child(room)
	page_host.add_child(scene)
	var stats := GridContainer.new()
	stats.columns = 2
	stats.add_child(_metric("DIA E HORA", "Seg · 08:30"))
	stats.add_child(_metric("DINHEIRO", "$ 1.250"))
	stats.add_child(_metric("FOME", "72%"))
	stats.add_child(_metric("ENERGIA", "85%"))
	stats.add_child(_metric("HIGIENE", "60%"))
	stats.add_child(_metric("DIVERSÃO", "48%"))
	stats.add_child(_metric("BANHEIRO", "90%"))
	stats.add_child(_metric("AMIZADE", "55%"))
	page_host.add_child(stats)
	_section(page_host, "CONTROLES DA SIMULAÇÃO", "Elementos visuais — ainda sem comportamento de jogo.")
	var speeds := HBoxContainer.new()
	for t in ["Ⅱ Pausar","▶ Normal","▶▶ Rápido"]:
		speeds.add_child(_button(t, "continuar"))
	page_host.add_child(speeds)
	page_host.add_child(_card("FILA DE AÇÕES", "Preparar café  ·  Conversar com vizinha  ·  Tomar banho", MINT))
	page_host.add_child(_card("DESEJOS E SONHO DE VIDA", "Aprender uma receita nova  ·  Fazer uma amizade  ·  Abrir o próprio negócio", ACCENT))
	page_host.add_child(_card("CARREIRA E HABILIDADES", "Culinária  Lv. 2   ·   Tecnologia  Lv. 1   ·   Criatividade  Lv. 3", MINT))
	page_host.add_child(_card("RELACIONAMENTOS", "Lia — Amiga   ·   Bruno — Conhecido", ROSE))

func _metric(title_text: String, value: String) -> PanelContainer:
	var p := _card(title_text, value, MINT)
	p.custom_minimum_size = Vector2(0, 78)
	return p

func _page_build() -> void:
	page_host.add_child(_label("SEU ESPAÇO, SUAS REGRAS", 13, MINT, true))
	page_host.add_child(_label("Construir e decorar", 29, INK, true))
	page_host.add_child(_card("PLANTA DA CASA", "Prévia do ambiente. Selecione categorias para organizar a construção.", ACCENT))
	var floor := ColorRect.new()
	floor.custom_minimum_size = Vector2(0, 240)
	floor.color = Color("#8b8b78")
	var floor_label := _label("┌──────────────┐\n│  SALA   │ QUARTO │\n│        │        │\n├────────┴───┐    │\n│  COZINHA   │    │\n└────────────┴────┘", 22, Color("#202b2c"), true)
	floor_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	floor_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	floor.add_child(floor_label)
	page_host.add_child(floor)
	_add_choice("Categoria", ["Paredes","Pisos","Móveis","Decoração"])
	_add_choice("Item", ["Sofá","Cama","Geladeira","Fogão","Mesa","Cadeira","Pia","Chuveiro","Luminária","Planta"])
	var actions := HBoxContainer.new()
	actions.add_child(_button("↻ Girar", "casa"))
	actions.add_child(_button("$ Vender", "casa"))
	page_host.add_child(actions)
	page_host.add_child(_label("Catálogo visual · 10 móveis da primeira versão", 14, MUTED))

func _page_neighborhood() -> void:
	page_host.add_child(_label("ALÉM DA SUA PORTA", 13, MINT, true))
	page_host.add_child(_label("Conheça o bairro", 29, INK, true))
	var map := ColorRect.new()
	map.custom_minimum_size = Vector2(0, 250)
	map.color = Color("#3b5650")
	var maptext := _label("⌂ CASA      ✿ PARQUE\n\n      ━━━ RUA ━━━\n\n☕ CAFETERIA      ⌂ VIZINHOS", 21, INK, true)
	maptext.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	maptext.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	map.add_child(maptext)
	page_host.add_child(map)
	page_host.add_child(_card("CASA DA LIA", "Uma vizinha para conhecer e convidar para conversar.", ROSE))
	page_host.add_child(_button("VISITAR VIZINHA", "continuar"))
	page_host.add_child(_card("CAFETERIA DO LARGO", "Um lugar para fazer amizades e passar o tempo.", ACCENT))
	page_host.add_child(_button("VISITAR CAFETERIA", "continuar"))
	page_host.add_child(_card("PARQUE DAS ÁRVORES", "Caminhos, bancos e espaço para relaxar.", MINT))
	page_host.add_child(_button("IR AO PARQUE", "continuar"))
	page_host.add_child(_button("PROCURAR OUTRA CASA", "construcao"))

func _page_careers() -> void:
	page_host.add_child(_label("TRABALHO E CONQUISTAS", 13, MINT, true))
	page_host.add_child(_label("Escolha seu caminho", 29, INK, true))
	page_host.add_child(_career_card("CULINÁRIA", "Cozinheiro auxiliar · Cozinheiro · Chef de cozinha · Chef executivo", "Habilidade: Culinária", "$ 900 / semana"))
	page_host.add_child(_career_card("TECNOLOGIA", "Suporte júnior · Técnico · Desenvolvedor · Especialista", "Habilidade: Tecnologia", "$ 1.100 / semana"))
	page_host.add_child(_career_card("ARTES", "Assistente · Artista · Criador reconhecido · Diretor criativo", "Habilidade: Criatividade", "$ 850 / semana"))
	page_host.add_child(_card("DESEMPENHO NO TRABALHO", "Pontualidade · Humor · Habilidade · Relação com colegas", MINT))
	page_host.add_child(_card("ESCOLHAS NO EXPEDIENTE", "Ajudar colega  ·  Fazer hora extra  ·  Aprender uma técnica", ACCENT))

func _career_card(name: String, ranks: String, skill: String, salary: String) -> PanelContainer:
	var p := _card(name, ranks, ACCENT)
	var box := p.get_child(0) as VBoxContainer
	box.add_child(_label(skill, 14, MINT))
	box.add_child(_label("Salário inicial: " + salary, 14, INK))
	box.add_child(_label("Desempenho: ▰▰▰▱▱  ·  Escolhas diárias", 13, MUTED))
	return p

func _page_options() -> void:
	page_host.add_child(_label("PREFERÊNCIAS", 13, MINT, true))
	page_host.add_child(_label("Opções", 29, INK, true))
	_add_choice("Volume", ["Silencioso","Baixo","Médio","Alto"])
	_add_choice("Qualidade visual", ["Econômica","Equilibrada","Alta"])
	_add_choice("Idioma", ["Português"])
	page_host.add_child(_card("ACESSIBILIDADE", "Textos legíveis, botões grandes e interface adaptada para toque.", MINT))
	page_host.add_child(_button("VOLTAR AO INÍCIO", "voltar"))
