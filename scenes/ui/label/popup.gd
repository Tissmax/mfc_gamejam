extends Control
## Popup "fontaine" : jaillit depuis un point, monte, puis retombe en s'effaçant.

var color: Color
var text: String
var origin: Vector2  # point de départ (position locale dans le parent)

@export var spread_x: Vector2 = Vector2(-120.0, 120.0)       # dérive horizontale (min, max)
@export var peak_height: Vector2 = Vector2(80.0, 160.0)      # hauteur du jaillissement
@export var fall_distance: Vector2 = Vector2(40.0, 120.0)    # chute sous le point de départ
@export var rise_duration: float = 0.35
@export var fall_duration: float = 0.5
@export var max_rotation: float = 0.4                        # radians

@onready var label: Label = $Label


func _ready() -> void:
  # label_settings est une ressource partagée : on la duplique pour que
  # chaque popup ait sa propre couleur.
  label.label_settings = label.label_settings.duplicate()
  label.label_settings.font_color = color
  label.text = text

  pivot_offset = size / 2.0
  position = origin - size / 2.0
  scale = Vector2(0.5, 0.5)

  var start := position
  var end_x := start.x + randf_range(spread_x.x, spread_x.y)
  var peak_y := start.y - randf_range(peak_height.x, peak_height.y)
  var end_y := start.y + randf_range(fall_distance.x, fall_distance.y)
  var total := rise_duration + fall_duration

  var tween := create_tween()
  tween.set_parallel(true)

  # Horizontal : mouvement constant
  tween.tween_property(self, "position:x", end_x, total)

  # Vertical : montée qui ralentit, puis chute qui accélère (effet gravité)
  tween.tween_property(self, "position:y", peak_y, rise_duration) \
    .set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
  tween.tween_property(self, "position:y", end_y, fall_duration) \
    .set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(rise_duration)

  # Petit "pop" au départ
  tween.tween_property(self, "scale", Vector2.ONE, 0.15) \
    .set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

  # Rotation légère
  tween.tween_property(self, "rotation", randf_range(-max_rotation, max_rotation), total)

  # Fondu pendant la fin de la chute
  tween.tween_property(self, "modulate:a", 0.0, fall_duration * 0.4) \
    .set_delay(rise_duration + fall_duration * 0.6)

  # Suppression une fois tout terminé
  tween.chain().tween_callback(queue_free)