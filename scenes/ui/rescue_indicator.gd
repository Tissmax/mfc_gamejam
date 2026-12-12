extends Control

signal success
signal failure

@export var duration := 1.2
@export var early_tolerance := 0.2
@export var late_tolerance := 0.05
@export var max_radius := 120.0
@export var target_radius := 40.0
@export var ease_curve := 2.0
@export var burst_duration := 0.25
@export var TARGET_COLOR := Color(0.55, 0.9, 0.55, 0.8)
@export var TARGET_COLOR_HIT := Color(0.7, 1.0, 0.7, 0.95)
@export var SUCCESS_COLOR := Color(0.55, 0.9, 0.55)
@export var FAILURE_COLOR := Color(0.9, 0.3, 0.3)
@export var LATE_ZONE_COLOR := Color(0,0,0,0)

var _t := 0.0
var _active := false
var _bursts: Array = []   # chaque burst : { "t": float (0→1), "color": Color }

var _suppressed := false   # true = cible et anneau masqués (trop de clics)

func start() -> void:
	_t = 0.0
	_active = true
	_suppressed = false
	visible = true

func _too_much() -> bool:
	return !GameManager.is_clicking_too_little()

func _in_window() -> bool:
	return _t >= duration - early_tolerance and _t <= duration + late_tolerance

func _process(delta: float) -> void:
	if _active:
		if _suppressed:
			# le joueur se calme : l'indicateur revient avec un cycle neuf
			if not _too_much():
				_suppressed = false
				_t = 0.0
		else:
			_t += delta
			if _t > duration + late_tolerance:
				_register(false)
				_t = 0.0

	for b in _bursts:
		b.t += delta / burst_duration
	_bursts = _bursts.filter(func(b): return b.t < 1.0)

	if not _active and _bursts.is_empty():
		visible = false
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if _active and not _suppressed and event.is_action_pressed("click"):
		var ok := _in_window()
		_register(ok)
		if ok:
			_t = 0.0
		get_viewport().set_input_as_handled()

func _register(ok: bool) -> void:
	if ok:
		success.emit()
	else:
		failure.emit()
		if _too_much():
			_suppressed = true   # on masque la cible et l'anneau
	_play_burst(ok)

func _radius_at(t: float) -> float:
	var progress := clampf(t / duration, 0.0, 1.0)
	return lerpf(max_radius, target_radius, ease(progress, ease_curve))

func _draw() -> void:
	if _active and not _suppressed:
		var r_early := _radius_at(duration - early_tolerance)
		var radius := _radius_at(_t)
		var in_window := _in_window()

		# Zone d'échec "trop tard" : le disque intérieur
		draw_circle(Vector2.ZERO, target_radius, LATE_ZONE_COLOR)

		# Zone de réussite : la bande entre target_radius et r_early
		var band_color := TARGET_COLOR_HIT if in_window else TARGET_COLOR
		var mid := (r_early + target_radius) * 0.5
		var width := r_early - target_radius
		draw_arc(Vector2.ZERO, mid, 0.0, TAU, 64, band_color, width)

		# Anneau mobile
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, Color.WHITE, 5.0)

	for b in _bursts:
		var c: Color = b.color
		c.a = 1.0 - b.t
		var eased := 1.0 - pow(1.0 - b.t, 4.0)
		draw_circle(Vector2.ZERO, lerpf(0.0, max_radius, eased), c)

# Ajoute un cercle qui s'étend du centre vers le bord
func _play_burst(ok: bool) -> void:
	_bursts.append({"t": 0.0, "color": SUCCESS_COLOR if ok else FAILURE_COLOR})