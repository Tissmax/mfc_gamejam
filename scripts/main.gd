extends Control

@export_range(1, 25) var progress_decrease_rate = 1.0
@export var click_rate_curve: Curve
@export var click_window: float = 1.0
@export var clicks_to_next_level: Dictionary[GameManager.Levels, int]
@export var clicks_loss_per_level: Dictionary[GameManager.Levels, int]
@export var label_popup_color: Color

@onready var click_rate: Label = %ClickRate
@onready var indicator = %RescueIndicator
@onready var effect_root: Control = %EffectRoot
@onready var satisfaction_bar: TextureProgressBar = %SatisfactionBar
@onready var popup_spawn: Marker2D = $PopupSpawn

const POUPUP_SCENE = preload("res://scenes/ui/label/popup.tscn")

func _ready() -> void:
	GameManager.handler = SatisfactionHandler.new(click_rate_curve, click_window)
	GameManager.clicks_to_next_level = clicks_to_next_level
	GameManager.clicks_loss_per_level = clicks_loss_per_level
	GameManager.progress_decrease_rate = progress_decrease_rate
	GameManager.start()
	indicator.success.connect(_on_success)
	indicator.failure.connect(_on_failure)
	indicator.start()

func _process(_delta: float) -> void:
	click_rate.text = str(GameManager.clicks)

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("click"):
		GameManager.handler.register_click()
		create_satisfaction_popup()

func _on_success() -> void:
	pass

func _on_failure() -> void:
	pass

func _on_item_used(item: Item) -> void:
	var label = Label.new()
	label.text = item.description
	effect_root.add_child(label)
	GameManager.handle_item(item)

func create_satisfaction_popup() -> void:
	if GameManager.is_clicking_too_little():
		return
	var popup = POUPUP_SCENE.instantiate()
	popup.text = str(int(GameManager.handler.get_satisfaction_rate()))
	popup.color = label_popup_color
	popup.origin = popup_spawn.global_position
	add_child(popup)
