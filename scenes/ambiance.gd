extends PointLight2D

@export var flash_color: Color
@export var base_color: Color

func _ready():
  GameManager.level_changed.connect(_on_new_level)
  var grad: GradientTexture2D = texture as GradientTexture2D
  grad.gradient.set_color(2,base_color)

func _on_new_level(_level: int) -> void:
  var grad: GradientTexture2D = texture as GradientTexture2D
  var set_center := func(c: Color): grad.gradient.set_color(2, c)

  var tween := create_tween()
  tween.tween_method(set_center, base_color, flash_color, 0.25)
  tween.tween_method(set_center, flash_color, base_color, 0.15)
  
