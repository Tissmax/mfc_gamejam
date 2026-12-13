extends Node2D
class_name Item

signal used(item: Item)

@export var sprite: Sprite2D
@export var detection: Area2D
@export var click_action := "mouse_click"
@export var consume_on_use := true               # l'item disparaît après usage
@export var hover_scale := 1.08
@export var effect: Effect
@export var sound: AudioStreamPlayer

const ITEM_EFFECT_LABEL: PackedScene = preload("res://scenes/items/item_effect.tscn")

var _hovered := false
var _used := false
var _tween: Tween
var _scale: Vector2

func _ready() -> void:
	detection.input_pickable = true
	detection.mouse_entered.connect(_on_mouse_entered)
	detection.mouse_exited.connect(_on_mouse_exited)
	detection.input_event.connect(_on_input_event)
	_scale = sprite.scale

func _on_mouse_entered() -> void:
	if _used:
		return
	_hovered = true
	_animate(_scale * hover_scale)

func _on_mouse_exited() -> void:
	if _used:
		return
	_hovered = false
	_animate(_scale)

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if _used or not event.is_action_pressed(click_action):
		return
	get_viewport().set_input_as_handled()   # évite que le clic compte ailleurs
	_use()

# Item
func _use() -> void:
	if _used:
		return
	_used = true                      # d'abord, pour éviter un double usage
	sound.play()
	apply_effect()
	used.emit(self)
	_spawn_effect_label()
	if consume_on_use:
		_play_consume_animation()

func apply_effect() -> void:
	match effect.target_property:
		Effect.Property.SATISFACTION_MULTIPLIER:
			GameManager.handle_satisfaction_multiplier(effect)
		Effect.Property.ARTIFICIAL_CLICKS:
			GameManager.handle_extra_clicks(effect)
		Effect.Property.FLAT_SATISFACTION:
			GameManager.satisfaction += effect.value


func _animate(target_scale: Vector2) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(sprite, "scale", target_scale, 0.1) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _play_consume_animation() -> void:
	detection.input_pickable = false
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(sprite, "scale", _scale * 1.4, 0.15)
	_tween.tween_property(sprite, "modulate:a", 0.0, 0.15)
	_tween.chain().tween_callback(_queue_free)

func _queue_free() -> void:
	sprite.queue_free()
	detection.queue_free()
	if sound.playing:
		await sound.finished
		queue_free()
		return
	queue_free()

func _spawn_effect_label() -> void:
	var label: Control = ITEM_EFFECT_LABEL.instantiate()
	label.type = effect.target_property
	label.value = effect.value

	match effect.target_property:
		Effect.Property.FLAT_SATISFACTION:
			# Bonus flat : apparaît à la position de l'item, dans le monde
			label.time_left = 1.0
			label.item_position = global_position
			get_tree().current_scene.add_child(label)
		_:
			# Effets temporaires : dans le noeud Control de la scène
			label.time_left = effect.time   # adapte au nom réel de ton champ
			var container := get_tree().get_first_node_in_group("effect_labels_container")
			container.add_child(label)
