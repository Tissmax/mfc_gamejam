extends Camera2D
## Léger screen shake : l'intensité diminue progressivement jusqu'à zéro.

@export var default_intensity: float = 6.0  # amplitude max en pixels
@export var default_duration: float = 0.25  # durée en secondes

var _intensity: float = 0.0
var _duration: float = 0.0
var _time_left: float = 0.0


func shake(intensity: float = default_intensity, duration: float = default_duration) -> void:
  _intensity = intensity
  _duration = maxf(duration, 0.001)
  _time_left = _duration


func _process(delta: float) -> void:
  if _time_left > 0.0:
    _time_left = maxf(_time_left - delta, 0.0)
    var strength := _intensity * (_time_left / _duration)  # décroissance linéaire
    offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength
  elif offset != Vector2.ZERO:
    offset = Vector2.ZERO