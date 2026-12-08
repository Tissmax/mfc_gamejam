class_name AdjustableSprite
extends Sprite2D

func _ready() -> void:
  var parent_ctrl := get_parent() as Control
  if parent_ctrl:
    parent_ctrl.resized.connect(_ajuster)
  else:
    get_viewport().size_changed.connect(_ajuster)
  _ajuster()

func _ajuster():
    if texture == null:
        return
    var cible: Vector2
    var parent_ctrl := get_parent() as Control
    if parent_ctrl:
        cible = parent_ctrl.size
    else:
        cible = get_viewport_rect().size

    var s := minf(cible.x / texture.get_width(), cible.y / texture.get_height())
    scale = Vector2(s, s)   # "Fit" : tout visible, ratio conservé
    position = cible / 2.0  # centré (centered = true par défaut)
  
func animate() -> void:
  if frame + 1 >= hframes:
    frame = 0
  else:
    frame += 1