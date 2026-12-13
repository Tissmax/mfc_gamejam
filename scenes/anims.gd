extends Node
## Lance aléatoirement l'animation "default" d'un des enfants (AnimatedSprite2D),
## en évitant de choisir deux fois de suite le même, puis attend 5 à 7 secondes.

@export var min_delay: float = 5.0
@export var max_delay: float = 7.0
@export var animation_name: StringName = &"default"

var _last_sprite: AnimatedSprite2D = null


func _ready() -> void:
	randomize()
	_run_loop()


func _run_loop() -> void:
	while is_inside_tree():
		var sprite := _pick_random_sprite()
		sprite.show()
		if sprite != null:
			sprite.play(animation_name)
			_last_sprite = sprite
		await _last_sprite.animation_finished
		_last_sprite.hide()
		await get_tree().create_timer(randf_range(min_delay, max_delay)).timeout


func _pick_random_sprite() -> AnimatedSprite2D:
	var candidates: Array[AnimatedSprite2D] = []
	for child in get_children():
		if child is AnimatedSprite2D:
			candidates.append(child)

	if candidates.is_empty():
		return null

	# Exclut le précédent s'il y a d'autres choix possibles
	if candidates.size() > 1 and _last_sprite in candidates:
		candidates.erase(_last_sprite)

	return candidates.pick_random()