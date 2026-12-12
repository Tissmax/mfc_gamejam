extends ProgressBar

const SMOOTH_TIME := 0.25   # durée de rattrapage en secondes
const SMOOTH_SPEED := 8.0   # plus grand = plus réactif

var tween: Tween
var target: float = 0.0

func _ready() -> void:
	min_value = 0.0
	max_value = 1.0
	step = 0.0
	value = target
	GameManager.satisfaction_changed.connect(_on_satisfaction_changed)
	GameManager.level_changed.connect(_on_level_changed)

func _on_satisfaction_changed(_satisfaction: float) -> void:
	target = GameManager.get_level_progress()

func _process(delta: float) -> void:
	value = lerpf(value, target, 1.0 - exp(-SMOOTH_SPEED * delta))

func _on_level_changed(_level: int) -> void:
	value = target   # saute directement à la nouvelle valeur, sans glisser