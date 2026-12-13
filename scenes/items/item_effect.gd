extends Control

signal total_changed(total: float)

# À renseigner avant add_child()
var time_left: float
var type: Effect.Property
var value: float
var item_position: Vector2

@export var label: Label
@export var icons: Dictionary[Effect.Property, Texture2D]
@onready var texture_rect: TextureRect = $TextureRect

const BLINK_DURATION := 3.0     # le clignotement démarre quand il reste 3 s
const BLINK_INTERVAL := 0.2     # durée d'un état allumé / éteint
const BLINK_MIN_ALPHA := 0.2    # opacité pendant la phase "éteinte" (0.0 = invisible)

# Types dont les labels fusionnent entre eux
const STACKABLE_TYPES := [
	Effect.Property.SATISFACTION_MULTIPLIER,
	Effect.Property.ARTIFICIAL_CLICKS,
]
# Parmi eux, ceux dont les valeurs se multiplient (les autres s'additionnent)
const MULTIPLICATIVE_TYPES := [
	Effect.Property.SATISFACTION_MULTIPLIER,
]

# Chaque effet consommé garde sa propre valeur et son propre temps restant
var entries: Array[Dictionary] = []


func _ready() -> void:
	texture_rect.texture = icons[type]
	if type in STACKABLE_TYPES:
		var existing := _find_existing()
		if existing != null:
			existing.add_entry(value, time_left)
			queue_free()
			return
		add_to_group(_group_name())

	add_entry(value, time_left)

	# Bonus flat -> à la position de l'item, sinon position du parent Control
	if item_position != Vector2.ZERO:
		global_position = item_position - size / 2.0


func _process(delta: float) -> void:
	var changed := false
	var soonest := INF

	for i in range(entries.size() - 1, -1, -1):
		entries[i].time_left -= delta
		if entries[i].time_left <= 0.0:
			entries.remove_at(i)
			changed = true
		else:
			soonest = minf(soonest, entries[i].time_left)

	if entries.is_empty():
		queue_free()
		return

	if changed:
		_update()

	# Clignotement quand l'effet qui expire en premier a moins de BLINK_DURATION secondes
	if soonest <= BLINK_DURATION:
		var is_on := int(soonest / BLINK_INTERVAL) % 2 == 0
		modulate.a = 1.0 if is_on else BLINK_MIN_ALPHA
	else:
		modulate.a = 1.0


func add_entry(entry_value: float, entry_time: float) -> void:
	entries.append({"value": entry_value, "time_left": entry_time})
	_update()


func get_total_value() -> float:
	if type in MULTIPLICATIVE_TYPES:
		var total := 1.0
		for entry in entries:
			total *= entry.value
		return total
	var total := 0.0
	for entry in entries:
		total += entry.value
	return total


func _update() -> void:
	_refresh_text()
	total_changed.emit(get_total_value())


func _group_name() -> String:
	return "effect_label_%d" % type


func _find_existing() -> Label:
	for node in get_tree().get_nodes_in_group(_group_name()):
		if node != self and not node.is_queued_for_deletion():
			return node
	return null


func _refresh_text() -> void:
	var total := get_total_value()
	match type:
		Effect.Property.SATISFACTION_MULTIPLIER:
			label.text = "x%s" % snappedf(total, 0.01)
		Effect.Property.ARTIFICIAL_CLICKS:
			label.text = "+%d" % int(total)
		_:
			label.text = "%s %s" % ["+", snappedf(total, 0.01)]
