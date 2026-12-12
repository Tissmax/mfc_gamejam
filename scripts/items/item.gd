extends Node2D
class_name Item

signal used(item: Item)

@export var sprite: Sprite2D
@export var detection: Area2D
@export var hover_tint := Color(1.3, 1.3, 1.3)   # > 1 = plus lumineux
@export var click_action := "mouse_click"
@export var consume_on_use := true               # l'item disparaît après usage
@export var description: String = ""
@export var hover_scale := 1.08
@export var effect: Effect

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
	_hovered = true
	_animate(hover_tint, _scale * hover_scale)

func _on_mouse_exited() -> void:
	_hovered = false
	_animate(Color.WHITE, _scale)

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if _used or not event.is_action_pressed(click_action):
		return
	get_viewport().set_input_as_handled()   # évite que le clic compte ailleurs
	_use()

func _use() -> void:
	apply_effect()
	used.emit(self)
	_used = true
	if consume_on_use:
		_play_consume_animation()

func apply_effect() -> void:
	match effect.target_property:
		Effect.Property.SATISFACTION_GROWTH_RATE:
			GameManager.handle_satisfaction_growth_change(effect.value)

func _animate(tint: Color, target_scale: Vector2) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(sprite, "modulate", tint, 0.1)
	_tween.tween_property(sprite, "scale", target_scale, 0.1) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _play_consume_animation() -> void:
	detection.input_pickable = false
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(sprite, "scale", _scale * 1.4, 0.15)
	_tween.tween_property(sprite, "modulate:a", 0.0, 0.15)
	_tween.chain().tween_callback(queue_free)
