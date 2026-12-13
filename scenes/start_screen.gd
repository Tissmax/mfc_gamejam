extends Control

signal intro_finished

@export var descriptions: Array[String]
@export var durations: Array[float]
@export var final_scale := Vector2(1.5, 1.5)
@export var final_duration := 1.5

@onready var start: Label = $Start
@onready var description: RichTextLabel = $Description
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var hit: AudioStreamPlayer = $Hit
@onready var flickering_point_light_2d: PointLight2D = $FlickeringPointLight2D
@onready var point_light_2d: PointLight2D = $PointLight2D
var _tween: Tween

func _input(event: InputEvent) -> void:
	if descriptions.is_empty() or durations.is_empty():
		return
	if event.is_action_pressed("click"):
		flickering_point_light_2d.hide()
		if start:
			start.queue_free()
		var is_last: bool
		if descriptions.size() == 1:
			is_last = true
		var d:String= descriptions.pop_front()
		var duration = durations.pop_front()
		description.text = d
		description.visible_characters = 0
		if is_last:
			description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			description.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if _tween:
			_tween.kill()
		_tween = create_tween()
		_tween.tween_property(description, "visible_characters", d.length(), duration)
		hit.play()
		if is_last:
			#Animation de début de jeux
			await _tween.finished
			_play_final_animation()

func _play_final_animation() -> void:
	# Le pivot au centre : le label grossit depuis son milieu
	description.pivot_offset = description.size / 2.0

	await get_tree().create_timer(2).timeout
	var tween := create_tween().set_parallel(true)
	# tween.tween_property(description, "scale", final_scale, final_duration) \
	# .set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	intro_finished.emit()
	point_light_2d.hide()
	tween.tween_property(self, "modulate:a", 0.0, final_duration)
	await tween.finished

	queue_free()
