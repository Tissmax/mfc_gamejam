extends TextureProgressBar

const SMOOTH_TIME := 0.25   # durée de rattrapage en secondes
const SMOOTH_SPEED := 8.0   # plus grand = plus réactif

var tween: Tween
var target: float = 0.0
var face_by_level: Dictionary[GameManager.Levels, String] = {
	GameManager.Levels.DEPRESSED: "res://assets/faces/VisageDepressed.png",
  GameManager.Levels.NORMAL: "res://assets/faces/VisageNormal.png",
  GameManager.Levels.EXITED: "res://assets/faces/VisageExcited.png",
  GameManager.Levels.CRAZY: "res://assets/faces/VisageEuphoric.png",
  GameManager.Levels.HAPPY: "res://assets/faces/VisageHappy.png",
}

@onready var face: TextureRect = $Face

func update_face_position(_new_value = 0):
		var progress = value / max_value

		# Limites de la zone de remplissage
		var top = 5.0
		var bottom = size.y - 5.0

		# Centrage horizontal
		face.position.x = ((size.x - face.size.x) / 2) + 6

		# Position verticale
		face.position.y = lerp(
				bottom,
				top,
				progress + 0.1
		) - face.size.y / 2


func _ready() -> void:
	min_value = 0.0
	max_value = 1.0
	step = 0.0
	value = target
	GameManager.satisfaction_changed.connect(_on_satisfaction_changed)
	GameManager.level_changed.connect(_on_level_changed)
	value_changed.connect(update_face_position)
	update_face_position(value)

func load_texture(level: int) -> Resource:
	var path = face_by_level[level]
	return load(path)

func _on_satisfaction_changed(_satisfaction: float) -> void:
	target = GameManager.get_level_progress()

func _process(delta: float) -> void:
	value = lerpf(value, target, 1.0 - exp(-SMOOTH_SPEED * delta))

func _on_level_changed(level: int) -> void:
	value = target   # saute directement à la nouvelle valeur, sans glisser
	face.texture = load_texture(level)