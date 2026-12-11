class_name Effect
extends Resource

enum Property {
	SATISFACTION_GROWTH_RATE,
	CLICK_RATE,
	ARTIFICIAL_CLICKS
}

@export var target_property: Property 
@export var value: float

