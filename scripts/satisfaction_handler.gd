class_name SatisfactionHandler
extends RefCounted

var smoothing: float = 0.3
var _cps: float = 0.0
var _last_click: float = -1.0

func _init(p_smoothing: float = 0.3) -> void:
  smoothing = p_smoothing

func register_click() -> void:
  var now := Time.get_ticks_msec() / 1000.0
  if _last_click >= 0.0:
    var instant := 1.0 / maxf(now - _last_click, 0.001)
    _cps = lerpf(_cps, instant, smoothing)
  _last_click = now

func get_clicks_per_second() -> float:
  if _last_click < 0.0:
    return 0.0
  var now := Time.get_ticks_msec() / 1000.0
  # La valeur retombe si le joueur arrête de cliquer
  return snappedf(minf(_cps, 1.0 / maxf(now - _last_click, 0.001)), 0.1)