extends Control

@export var satisfaction_bar: ProgressBar
@export_range(1, 25) var progress_decrease_rate = 1.0
@export var click_rate_curve: Curve
@export var click_window: float = 1.0

@onready var click_rate: Label = %ClickRate
@onready var scene_root: PanelContainer = %SceneRoot 
@onready var indicator = %RescueIndicator
@onready var portrait: TextureRect = %Portrait
@onready var effect_root: Control = %EffectRoot

var is_heart_beat_synced: bool = false
var satisfaction: float:
		set(value):
			satisfaction = value
			satisfaction_bar.value = value
			portrait.current_satisfaction = value


func _ready() -> void:
	GameManager.handler = SatisfactionHandler.new(click_rate_curve, click_window)
	satisfaction_bar.value = satisfaction
	indicator.success.connect(_on_success)
	indicator.failure.connect(_on_failure)
	indicator.start()

func _process(delta: float) -> void:
	if GameManager.is_clicking_too_much():
		satisfaction = clampf(satisfaction - (delta * progress_decrease_rate), 0, 100)
	click_rate.text = str(GameManager.clicks)

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("click"):
		GameManager.handler.register_click()
		satisfaction = GameManager.satisfaction


func _on_success() -> void:
	pass

func _on_failure() -> void:
	pass


func _on_item_used(item: Item) -> void:
	var label = Label.new()
	label.text = item.description
	effect_root.add_child(label)
