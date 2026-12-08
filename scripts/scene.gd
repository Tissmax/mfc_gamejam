class_name Scene
extends Sprite2D

@export_file("*.tscn") var next_scene: String
@export var scene_change_threshold: float = 25.0

func animate() -> void:
  if frame + 1 >= hframes:
    frame = 0
  else:
    frame += 1
