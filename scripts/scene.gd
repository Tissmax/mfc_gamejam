class_name Scene
extends Sprite2D

@export_file("*.tscn") var next_satisfaction_scene: String
@export_file("*.tscn") var next_heartsync_scene: String
@export var satisfacation_scene_change_threshold: float = 25.0
@export var heartsync_scene_change_threshold: float = 25.0

func animate() -> void:
  if frame + 1 >= hframes:
    frame = 0
  else:
    frame += 1
