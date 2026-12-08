class_name SatisfactionHandler
extends RefCounted

var satisfaction_curve: Curve
var window_duration: float
var _cps: float = 0.0
var _last_click: float = -1.0
var smoothing: float = 0.3

func _init(p_satisfaction_curve: Curve, p_window_duration: float = 2.0, p_smoothing: float = 0.3) -> void:
	satisfaction_curve = p_satisfaction_curve
	window_duration = p_window_duration
	smoothing = p_smoothing

func register_click() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if _last_click >= 0.0:
		var instant := 1.0 / maxf(now - _last_click, 0.001)
		_cps = lerpf(_cps, instant, smoothing)
	_last_click = now

func get_clicks_per_second() -> float:
	var now := Time.get_ticks_msec() / 1000.0
	# Ne dépasse jamais 1 / (temps depuis le dernier clic) : la valeur retombe si on arrête
	if _last_click >= 0.0:
		return snappedf(minf(_cps, 1.0 / maxf(now - _last_click, 0.001)), 0.1)
	return 0.0

func get_satisfaction() -> float:
	print(get_clicks_per_second())
	return satisfaction_curve.sample_baked(get_clicks_per_second())
	
