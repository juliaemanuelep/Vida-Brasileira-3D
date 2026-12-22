extends Node
## Núcleo de simulação de vida do ENTREVIDAS.
## Mantém o estado da família, relógio, necessidades, economia, carreira e relações.

signal state_changed
signal notification_added(message: String)
signal action_finished(action_name: String)

const SAVE_PATH := "user://entrevidas_save.cfg"
const MINUTES_PER_REAL_SECOND := 5.0
const AUTOSAVE_SECONDS := 20.0

var resident := {
	"name": "Alex",
	"age_stage": "Adulto",
	"personality": ["Criativo", "Sociável"],
	"dream": "Abrir o próprio negócio",
	"home": "Casa inicial"
}
var clock := {"day": 1, "hour": 8, "minute": 0}
var money := 1250
var needs := {"hunger": 82.0, "energy": 88.0, "hygiene": 75.0, "bladder": 90.0, "fun": 62.0, "social": 58.0}
var skills := {"cooking": 1, "technology": 1, "creativity": 1, "fitness": 1, "charisma": 1}
var career := {"track": "Nenhuma", "rank": 0, "salary": 0, "performance": 50.0, "employed": false}
var relationships := {"Lia": {"level": 35.0, "label": "Conhecida"}, "Bruno": {"level": 12.0, "label": "Conhecido"}}
var inventory: Array[Dictionary] = []
var current_action := ""
var action_remaining := 0.0
var action_total := 0.0
var _autosave_elapsed := 0.0
var _clock_accumulator := 0.0

func _ready() -> void:
	_load_game()
	set_process(true)

func _process(delta: float) -> void:
	_clock_accumulator += delta * MINUTES_PER_REAL_SECOND
	while _clock_accumulator >= 1.0:
		_clock_accumulator -= 1.0
		_advance_minute()
	if current_action != "":
		action_remaining -= delta
		if action_remaining <= 0.0:
			_finish_action()
	_autosave_elapsed += delta
	if _autosave_elapsed >= AUTOSAVE_SECONDS:
		_autosave_elapsed = 0.0
		save_game()

func _advance_minute() -> void:
	clock.minute += 1
	if clock.minute >= 60:
		clock.minute = 0
		clock.hour += 1
		if clock.hour >= 24:
			clock.hour = 0
			clock.day += 1
	needs.hunger = maxf(0.0, needs.hunger - 0.018)
	needs.energy = maxf(0.0, needs.energy - (0.010 if clock.hour >= 22 or clock.hour < 6 else 0.004))
	needs.hygiene = maxf(0.0, needs.hygiene - 0.006)
	needs.bladder = maxf(0.0, needs.bladder - 0.012)
	needs.fun = maxf(0.0, needs.fun - 0.004)
	needs.social = maxf(0.0, needs.social - 0.003)
	if clock.minute == 0:
		state_changed.emit()

func start_action(action_id: String) -> bool:
	if current_action != "":
		return false
	var actions := {
		"eat": {"label":"Comer", "duration":5.0},
		"sleep": {"label":"Dormir", "duration":18.0},
		"shower": {"label":"Tomar banho", "duration":6.0},
		"toilet": {"label":"Usar banheiro", "duration":3.0},
		"watch": {"label":"Assistir TV", "duration":8.0},
		"socialize": {"label":"Conversar", "duration":7.0},
		"cook": {"label":"Preparar refeição", "duration":8.0},
		"work": {"label":"Trabalhar", "duration":20.0}
	}
	if not actions.has(action_id):
		return false
	if action_id == "eat" and money < 15:
		notification_added.emit("Dinheiro insuficiente para comprar comida.")
		return false
	current_action = action_id
	action_total = float(actions[action_id].duration)
	action_remaining = action_total
	notification_added.emit("Começou: " + str(actions[action_id].label))
	state_changed.emit()
	return true

func _finish_action() -> void:
	var finished := current_action
	current_action = ""
	action_remaining = 0.0
	match finished:
		"eat":
			money -= 15
			needs.hunger = minf(100.0, needs.hunger + 42.0)
		"sleep":
			needs.energy = minf(100.0, needs.energy + 75.0)
			needs.hunger = maxf(0.0, needs.hunger - 8.0)
		"shower":
			needs.hygiene = 100.0
		"toilet":
			needs.bladder = 100.0
		"watch":
			needs.fun = minf(100.0, needs.fun + 38.0)
		"socialize":
			needs.social = minf(100.0, needs.social + 30.0)
			_adjust_relationship("Lia", 5.0)
		"cook":
			needs.hunger = minf(100.0, needs.hunger + 28.0)
			skills.cooking = int(skills.cooking) + 1
		"work":
			if bool(career.employed):
				money += int(career.salary)
				career.performance = minf(100.0, float(career.performance) + 4.0)
				needs.energy = maxf(0.0, needs.energy - 12.0)
	action_finished.emit(finished)
	notification_added.emit("Concluído: " + finished)
	state_changed.emit()

func _adjust_relationship(person: String, amount: float) -> void:
	if not relationships.has(person):
		relationships[person] = {"level": 0.0, "label": "Conhecido"}
	var relation: Dictionary = relationships[person]
	relation.level = clampf(float(relation.level) + amount, 0.0, 100.0)
	relation.label = "Melhor amigo" if relation.level >= 80.0 else ("Amigo" if relation.level >= 50.0 else "Conhecido")
	relationships[person] = relation

func set_career(track: String, salary: int) -> void:
	career = {"track": track, "rank": 1, "salary": salary, "performance": 50.0, "employed": true}
	notification_added.emit("Você começou a carreira: " + track)
	state_changed.emit()
	save_game()

func buy_item(item_id: String, price: int) -> bool:
	if price < 0 or money < price:
		return false
	money -= price
	inventory.append({"id": item_id, "paid": price})
	state_changed.emit()
	save_game()
	return true

func get_clock_text() -> String:
	return "Dia %d · %02d:%02d" % [int(clock.day), int(clock.hour), int(clock.minute)]

func get_action_progress() -> float:
	if action_total <= 0.0:
		return 0.0
	return clampf(1.0 - action_remaining / action_total, 0.0, 1.0)

func save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("sim", "resident", resident)
	cfg.set_value("sim", "clock", clock)
	cfg.set_value("sim", "money", money)
	cfg.set_value("sim", "needs", needs)
	cfg.set_value("sim", "skills", skills)
	cfg.set_value("sim", "career", career)
	cfg.set_value("sim", "relationships", relationships)
	cfg.set_value("sim", "inventory", inventory)
	var err := cfg.save(SAVE_PATH)
	if err != OK:
		push_warning("Não foi possível salvar o Entrevidas: %s" % error_string(err))

func _load_game() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	resident = cfg.get_value("sim", "resident", resident)
	clock = cfg.get_value("sim", "clock", clock)
	money = int(cfg.get_value("sim", "money", money))
	needs = cfg.get_value("sim", "needs", needs)
	skills = cfg.get_value("sim", "skills", skills)
	career = cfg.get_value("sim", "career", career)
	relationships = cfg.get_value("sim", "relationships", relationships)
	inventory = cfg.get_value("sim", "inventory", inventory)
	state_changed.emit()
