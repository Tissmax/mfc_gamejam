extends Node

signal satisfaction_changed(value: float)
signal level_changed(level: Levels)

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
var handler: SatisfactionHandler
var current_level: Levels = Levels.NORMAL
var effects: Array[Effect]:
	set(value):
		_apply_effects(value)

var progress_decrease_rate

var clicks: float:
	get():
		return handler.get_clicks_per_second()

var satisfaction: float = 10

func _process(delta: float) -> void:
	if handler == null or clicks_to_next_level.is_empty():
		return
	var rate := handler.get_satisfaction_rate()
	if is_clicking_too_little():
		rate *= progress_decrease_rate
	satisfaction = clampf(satisfaction + rate * delta, 0.0, get_max_satisfaction())
	satisfaction_changed.emit(satisfaction)

	if current_level < Levels.CRAZY and satisfaction >= get_clicks_to_unlock():
		update_level(1)
	elif current_level > Levels.DEPRESSED and satisfaction < get_lower_threshold() - DOWN_MARGIN:
		update_level(-1)

func update_level(direction: int = 1) -> void:
	current_level = get_next_level(direction)
	level_changed.emit(current_level)   # on ne touche plus à satisfaction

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

func is_clicking_too_little():
	return clicks < 5

func _apply_effects(value: Variant):
	if value is Array:
		for v in value:
			v.apply()
	else:
		value.apply()

func get_clicks_to_unlock():
	if current_level == Levels.CRAZY:
		return get_max_satisfaction()
	return clicks_to_next_level[current_level]

func get_click_loss():
	return clicks_loss_per_level[current_level]

func handle_item(_item: Item):
	pass

func get_max_satisfaction() -> float:
	if clicks_to_next_level.is_empty():
		return 0.0
	# plus grand seuil défini parmi les niveaux qui ont un "next"
	var m := 0.0
	for level in clicks_to_next_level:
		if level != Levels.CRAZY:
			m = maxf(m, float(clicks_to_next_level[level])) * 1.5
	return m

func start() -> void:
	current_level = Levels.NORMAL
	var low := get_lower_threshold()
	var high := float(get_clicks_to_unlock())
	satisfaction = (low + high) * 0.5   # milieu de la plage du niveau
	level_changed.emit(current_level)
	satisfaction_changed.emit(satisfaction)

