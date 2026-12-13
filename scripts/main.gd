extends Node

@export_range(1, 25) var progress_decrease_rate = 1.0
@export var click_loss: Curve
@export var click_window: float = 1.0
@export var clicks_to_next_level: Dictionary[GameManager.Levels, int]
@export var clicks_loss_per_level: Dictionary[GameManager.Levels, int]
@export var label_popup_color: Color
@onready var click_rate: Label = %ClickRate
@onready var indicator = %RescueIndicator
@onready var effect_root: Control = %EffectRoot
@onready var satisfaction_bar: TextureProgressBar = %SatisfactionBar
@onready var popup_spawn: Marker2D = $PopupSpawn
@onready var camera_2d: Camera2D = $Camera2D
#Sons
@onready var hit: AudioStreamPlayer = %Hit
@onready var emotion_change: AudioStreamPlayer = %EmotionChange
@onready var fond: AnimatedSprite2D = $Fond
@onready var lights: Node2D = $Lights
@onready var end_sprites: Sprite2D = $EndSprites
@export var nb_hits_to_loose: int
var succesfull_hits: int
var cursor_normal = load("res://assets/Cursor.png")
var cursor_click = load("res://assets/CursorClic.png")

const LOOSE_SCREEN = preload("res://scenes/loose_screen.tscn")
const WIN_SCREEN = preload("res://scenes/win_screen.tscn")
const POUPUP_SCENE = preload("res://scenes/ui/label/popup.tscn")

func _ready() -> void:
	# Tout est en pause, sauf l'écran de start
	get_tree().paused = true
	Input.set_custom_mouse_cursor(cursor_normal)
	GameManager.handler = SatisfactionHandler.new()
	GameManager.clicks_to_next_level = clicks_to_next_level
	GameManager.clicks_loss_per_level = clicks_loss_per_level
	GameManager.loss_curve = click_loss
	GameManager.start()
	GameManager.level_changed.connect(_on_new_level)
	GameManager.game_end.connect(_on_game_end)
	indicator.success.connect(_on_success)
	indicator.failure.connect(_on_failure)
	indicator.start()
	fond.play("hit")

func _process(_delta: float) -> void:
	click_rate.text = str(GameManager.clicks)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				Input.set_custom_mouse_cursor(cursor_click)
			else:
				Input.set_custom_mouse_cursor(cursor_normal)
	if Input.is_action_just_pressed("click"):
		GameManager.register_click()
		create_satisfaction_popup()
		_on_hit()

func _on_success() -> void:
	succesfull_hits += 1
	succesfull_hits = clampi(succesfull_hits, 0, nb_hits_to_loose)
	if succesfull_hits >= nb_hits_to_loose:
		fond.play("win")
		await fond.animation_finished
		load_win_or_loose(LOOSE_SCREEN)

func _on_failure() -> void:
	succesfull_hits = 0

func create_satisfaction_popup() -> void:
	if GameManager.is_clicking_too_little():
		return
	var popup = POUPUP_SCENE.instantiate()
	popup.text = str(int(GameManager.get_click_value()))
	popup.color = label_popup_color
	popup.origin = popup_spawn.global_position
	add_child(popup)

func _on_new_level(level: int) -> void:
	emotion_change.play()
	camera_2d.shake(camera_2d.default_intensity + level)

func _on_hit():
	hit.play()
	fond.play()


func _on_item_spawned(item: Item) -> void:
	item.used.connect(_on_item_use)

func on_item_removed(item: PackedScene) -> void:
	if item.is_connected(&"used", _on_item_use):
		item.used.disconnect(_on_item_use)

func _on_item_use(_item: Item) -> void:
	camera_2d.shake(7.0)

func _on_start_screen_intro_finished() -> void:
	get_tree().paused = false
	lights.show()

func _on_game_end() -> void:
	fond.play("loose")
	await fond.animation_finished
	get_tree().paused = true
	load_win_or_loose(WIN_SCREEN)

func load_win_or_loose(scene: Resource):
	lights.hide()
	var s = scene.instantiate()
	s.connect(&"intro_finished", queue_free)
	add_child(s)
	get_tree().paused = true