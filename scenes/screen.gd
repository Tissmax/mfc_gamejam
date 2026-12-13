extends Control

signal intro_finished

@export var descriptions: Array[String]
@export var durations: Array[float]
@export var final_scale := Vector2(1.5, 1.5)
@export var final_duration := 1.5
@export var pause_between_texts := 0.0   # petite pause après chaque texte, à ajuster

@onready var description: RichTextLabel = $Description
@onready var point_light_2d: PointLight2D = $PointLight2D

func _ready() -> void:
  _play_intro()

func _play_intro() -> void:
  var count := mini(descriptions.size(), durations.size())

  for i in count:
    var d := descriptions[i]
    description.text = d
    description.visible_characters = 0

    var tween := create_tween()
    tween.tween_property(description, "visible_characters", d.length(), durations[i])
    await tween.finished

    if i < count - 1 and pause_between_texts > 0.0:
      await get_tree().create_timer(pause_between_texts).timeout

  _play_final_animation()

func _play_final_animation() -> void:
  # Le pivot au centre : le label grossit depuis son milieu
  description.pivot_offset = description.size / 2.0

  await get_tree().create_timer(2.0).timeout

  var tween := create_tween().set_parallel(true)
  # tween.tween_property(description, "scale", final_scale, final_duration) \
  #   .set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
  tween.tween_property(self, "modulate:a", 0.0, final_duration)

  intro_finished.emit()
  point_light_2d.hide()

  await tween.finished
  queue_free()