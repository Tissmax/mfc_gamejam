extends Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	animation_player.play("normal")
	GameManager.level_changed.connect(_on_new_level)

func _on_new_level(level: int):
	var previous_level = GameManager.get_next_level(level - 1) 
	match GameManager.current_level:
		GameManager.Levels.DEPRESSED:
			animation_player.play("normal_depressed_trans")
			await animation_player.animation_finished
			animation_player.play("depressed")
		GameManager.Levels.NORMAL:
			animation_player.play("normal")
		GameManager.Levels.HAPPY:
			if previous_level == GameManager.Levels.EXITED:
				animation_player.play("happy")
			else:
				animation_player.play("normal_happy_trans")
				await animation_player.animation_finished
				animation_player.play("happy")
		GameManager.Levels.EXITED:
			if previous_level == GameManager.Levels.CRAZY:
				animation_player.play("exited")
			else:
				animation_player.play("happy_exited_trans")
				await animation_player.animation_finished
				animation_player.play("exited")
		GameManager.Levels.CRAZY:
			animation_player.play("exited_crazy_trans")
			await  animation_player.animation_finished
			animation_player.play("crazy")
			