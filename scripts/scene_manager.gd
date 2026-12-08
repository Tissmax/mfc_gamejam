extends Node

var current_scene: Scene
var scene_root: Node

signal scene_changed(scene: Scene)

func load_scene(path: String) -> void:
	var packed: PackedScene = load(path)
	if packed == null:
		push_error("Impossible de charger : " + path)
		return

	# Retire l'ancienne scène
	if current_scene:
		current_scene.queue_free()

	# Ajoute la nouvelle
	var next: Node = packed.instantiate()
	scene_root.add_child(next)

	# Met à jour la scène courante si le nœud est de type Scene
	current_scene = next
	scene_changed.emit(current_scene)

func load_next_satisfaction() -> void:
	load_scene(current_scene.next_satisfaction_scene)

func load_next_heartsync() -> void:
	load_scene(current_scene.next_heartsync_scene)
