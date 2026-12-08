extends Node

var current_scene: Scene

func load_next_scene(scene_root: Node) -> void:
	if current_scene == null or current_scene.next_scene.is_empty():
		push_warning("Aucune scène suivante définie.")
		return

	var packed: PackedScene = load(current_scene.next_scene)
	if packed == null:
		push_error("Impossible de charger : " + current_scene.next_scene)
		return

	# Retire l'ancienne scène
	current_scene.queue_free()

	# Ajoute la nouvelle
	var next: Node = packed.instantiate()
	scene_root.add_child(next)

	# Met à jour la scène courante si le nœud est de type Scene
	current_scene = next