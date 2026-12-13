class_name ItemSpawner
extends Node

signal item_spawned(item: Node2D)
signal item_removed(scene: PackedScene)

## Les emplacements possibles (assignés dans l'inspecteur)
@export var markers: Array[Marker2D] = []
## Optionnel : si "markers" est vide, on prend tous les Marker2D enfants de ce node
@export var markers_root: Node
## Les items qui peuvent apparaître (un seul exemplaire de chaque à la fois)
@export var item_scenes: Array[PackedScene] = []
## Où ajouter les items dans la scène (par défaut : le parent du spawner)
@export var spawn_container: Node
@export var spawn_interval := 5.0
## 0 = pas de limite autre que le nombre de markers / d'items
@export var max_items := 0
@export var autostart := true

var _timer: Timer
# PackedScene -> true : items actuellement présents dans le jeu
var _active_scenes: Dictionary = {}
# Marker2D -> true : markers actuellement occupés
var _occupied_markers: Dictionary = {}


func _ready() -> void:
  if markers.is_empty() and markers_root != null:
    for child in markers_root.get_children():
      if child is Marker2D:
        markers.append(child)
  if spawn_container == null:
    spawn_container = get_parent()

  _timer = Timer.new()
  _timer.wait_time = spawn_interval
  _timer.one_shot = false
  _timer.timeout.connect(spawn_random_item)
  add_child(_timer)
  if autostart:
    _timer.start()


func start() -> void:
  _timer.start()

func stop() -> void:
  _timer.stop()


## Fait apparaître un item aléatoire sur un marker libre.
## Retourne null si rien ne peut apparaître (tout est déjà présent ou occupé).
func spawn_random_item() -> Node2D:
  if max_items > 0 and _occupied_markers.size() >= max_items:
    return null

  var scenes := _get_available_scenes()
  var free_markers := _get_free_markers()
  if scenes.is_empty() or free_markers.is_empty():
    return null

  var scene: PackedScene = scenes.pick_random()
  var marker: Marker2D = free_markers.pick_random()
  return _spawn(scene, marker)


func _spawn(scene: PackedScene, marker: Marker2D) -> Node2D:
  var item := scene.instantiate() as Node2D
  if item == null:
    push_warning("ItemSpawner : la scène doit avoir un Node2D à la racine.")
    return null

  spawn_container.add_child(item)
  item.global_position = marker.global_position

  _active_scenes[scene] = true
  _occupied_markers[marker] = true

  # Quand l'item quitte la scène (ramassé, expiré, queue_free...), on libère tout
  item.tree_exited.connect(_on_item_removed.bind(scene, marker), CONNECT_ONE_SHOT)

  item_spawned.emit(item)
  return item


func _on_item_removed(scene: PackedScene, marker: Marker2D) -> void:
  _active_scenes.erase(scene)
  _occupied_markers.erase(marker)
  item_removed.emit(scene)


func _get_available_scenes() -> Array[PackedScene]:
  var result: Array[PackedScene] = []
  for scene in item_scenes:
    if scene != null and not _active_scenes.has(scene):
      result.append(scene)
  return result


func _get_free_markers() -> Array[Marker2D]:
  var result: Array[Marker2D] = []
  for marker in markers:
    if is_instance_valid(marker) and not _occupied_markers.has(marker):
      result.append(marker)
  return result