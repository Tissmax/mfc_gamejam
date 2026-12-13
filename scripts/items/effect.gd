class_name Effect
extends Resource

enum Property {
	SATISFACTION_MULTIPLIER,
	ARTIFICIAL_CLICKS,
	FLAT_SATISFACTION
}

@export var target_property: Property 
@export var value: int
@export_range(0,120) var time: int