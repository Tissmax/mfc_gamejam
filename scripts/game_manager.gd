extends Node

signal satisfaction_changed(value: float)
signal level_changed(level: Levels)
signal game_end

const DOWN_MARGIN := 2.0

enum Levels {
	DEPRESSED,
	NORMAL,
	HAPPY,
	EXITED,
	CRAZY,
}

var clicks_to_next_level: Dictionary[Levels, int]
var clicks_loss_per_level: Dictionary[Levels, int]

var handler := SatisfactionHandler.new()
var current_level: Levels = Levels.NORMAL
var satisfaction: float = 10.0
var max_low_click_multiplier:= 22.0
var loss_curve: Curve
var _game_ended := false
# --- Clic ---
var base_click_value := 1.0
var min_cps := 5.0         # en dessous, la satisfaction baisse

# source (Effect) -> valeur
var _multipliers: Dictionary = {}
var _extra_clicks: Dictionary = {}

# Clics par seconde (vrais clics du joueur, sans les bonus)
var clicks: float:
	get():
		return handler.get_clicks_per_second()

var satisfaction_multiplier: float:
	get():
		var m := 1.0
		for v in _multipliers.values():
			m *= v
		return m

var clicks_per_click: int:
	get():
		var n := 0
		for v in _extra_clicks.values():
			n += int(v)
		return n


# ---------- API appelée par l'UI ----------
func register_click() -> void:
	handler.register_click()          # mesure la cadence
	add_satisfaction(get_click_value())

func get_click_value() -> float:
	return (base_click_value + clicks_per_click) * satisfaction_multiplier

func add_satisfaction(amount: float) -> void:
	if clicks_to_next_level.is_empty():
		return
	satisfaction = clampf(satisfaction + amount, 0.0, get_max_satisfaction())
	satisfaction_changed.emit(satisfaction)
	_check_level_change()
	_check_victory()

func is_clicking_too_little() -> bool:
	return clicks < min_cps


# ---------- Effets ----------
func handle_satisfaction_multiplier(effect: Effect) -> void:
	_apply_timed(_multipliers, effect, effect.value)

func handle_extra_clicks(effect: Effect) -> void:
	_apply_timed(_extra_clicks, effect, effect.value)

func _apply_timed(store: Dictionary, effect: Effect, value: float) -> void:
	store[effect] = value
	if effect.time > 0.0:
		get_tree().create_timer(effect.time).timeout.connect(
			func(): store.erase(effect)
		)

# ---------- Boucle ----------
func _process(delta: float) -> void:
	if clicks_to_next_level.is_empty():
		return
	var loss: float = get_loss_per_second() * get_low_click_multiplier()
	satisfaction = maxf(satisfaction - loss * delta, 0.0)
	satisfaction_changed.emit(satisfaction)
	_check_level_change()
	_check_victory()

# ---------- Niveaux ----------
func _check_level_change() -> void:
	if current_level < Levels.CRAZY and satisfaction >= get_clicks_to_unlock():
		update_level(1)
	elif current_level > Levels.DEPRESSED and satisfaction < get_lower_threshold() - DOWN_MARGIN:
		update_level(-1)

func update_level(direction: int = 1) -> void:
	current_level = get_next_level(direction)
	level_changed.emit(current_level)

func get_lower_threshold() -> float:
	if current_level == Levels.DEPRESSED:
		return 0.0
	return float(clicks_to_next_level[(current_level - 1) as Levels])

func get_level_progress() -> float:
	if clicks_to_next_level.is_empty():
		return 0.0
	var low := get_lower_threshold()
	var high := float(get_clicks_to_unlock())
	if high <= low:
		return 0.0
	return clampf((satisfaction - low) / (high - low), 0.0, 1.0)

func get_next_level(direction: int):
	var index = current_level + direction
	if index >= Levels.size():
		return Levels.CRAZY
	if index < 0:
		return Levels.DEPRESSED
	return index as Levels

func get_clicks_to_unlock():
	if current_level == Levels.CRAZY:
		return get_max_satisfaction()
	return clicks_to_next_level[current_level]

func get_click_loss():
	return clicks_loss_per_level[current_level]

func get_max_satisfaction() -> float:
	if clicks_to_next_level.is_empty():
		return 0.0
	# plus grand seuil défini parmi les niveaux qui ont un "next"
	var m := 0.0
	for level in clicks_to_next_level:
		if level != Levels.CRAZY:
			m = maxf(m, float(clicks_to_next_level[level]))
	return m * 1.5

func start() -> void:
	_game_ended = false
	current_level = Levels.NORMAL
	var low := get_lower_threshold()
	var high := float(get_clicks_to_unlock())
	satisfaction = (low + high) * 0.5   # milieu de la plage du niveau
	level_changed.emit(current_level)
	satisfaction_changed.emit(satisfaction)

func get_loss_per_second() -> float:
	if loss_curve == null:
		return 0.0
	return loss_curve.sample_baked(current_level)

func get_low_click_multiplier() -> float:
	if clicks >= min_cps:
		return 1.0
	var deficit := 1.0 - clicks / min_cps   # 0 si on est au seuil, 1 si on ne clique plus
	return lerpf(1.0, max_low_click_multiplier, deficit)

func _check_victory() -> void:
	if _game_ended:
		return
	if current_level == Levels.CRAZY and satisfaction >= get_max_satisfaction():
		_game_ended = true
		game_end.emit()