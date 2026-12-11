extends Node

var handler: SatisfactionHandler
var effects: Array[Effect]:
	set(value):
		_apply_effects(value)

var clicks: float:
	get():
		return handler.get_clicks_per_second()
var satisfaction: float:
	get():
		return clampf(handler.get_satisfaction(), 0, 100)

func is_clicking_too_much():
	return clicks < 5

func _apply_effects(value: Variant):
	if value is Array:
		for v in value:
			v.apply()
	else:
		value.apply()
