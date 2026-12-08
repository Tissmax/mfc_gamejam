extends Node2D

@export_file('*.tscn') var first_scene: String
@export_range(1, 25) var progress_decrease_rate = 1.0
@export var click_rate_curve: Curve
@export var click_window: float = 1.0

@onready var scene_root: Node2D = %SceneRoot 
@onready var ui: Control = $Ui

var satisfaction_bar: ProgressBar
var label: Label

var current_scene: Scene
var is_heart_beat_synced: bool = false
var satisfaction: float:
		set(value):
			satisfaction = value
			satisfaction_bar.value = value

var heart_beat_synced_count: float
var handler: SatisfactionHandler

func _ready() -> void:
	load_scene(first_scene)
	satisfaction_bar = ui.satisfaction_bar
	label = ui.label
	satisfaction_bar.value = satisfaction
	handler = SatisfactionHandler.new(click_rate_curve, click_window)
	# SoundManager.play()

func _process(delta: float) -> void:
	if handler.get_clicks_per_second() < 2.5:
		satisfaction = clampf(satisfaction - (delta * progress_decrease_rate), 0, 100)
		SoundManager.current_satisfaction = satisfaction
	label.text = str(handler.get_clicks_per_second())

func load_scene(scene_path: String) -> void:
	if current_scene:
		current_scene.queue_free()
	var scene = load(scene_path) as PackedScene
	var instance = scene.instantiate()
	scene_root.add_child(instance)
	current_scene = instance

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("click"):
		handler.register_click()
		current_scene.animate()
		_handle_satisfaction()
		_handle_heartbeat()
	if Input.is_action_just_released("click"):
		current_scene.animate()

func _handle_satisfaction() -> void:
	var value = clampf(handler.get_satisfaction(), 0, 100)
	print(value)
	satisfaction += value 

func _handle_heartbeat() -> void:
	if is_heart_beat_synced:
		heart_beat_synced_count = clampf(heart_beat_synced_count + 2, 0, 100)
	else:
		heart_beat_synced_count = clampf(heart_beat_synced_count - 2, 0, 100)

func _on_heart_beat(heart_beat_delay: float) -> void:
	is_heart_beat_synced = true
	await get_tree().create_timer(heart_beat_delay).timeout
	is_heart_beat_synced = false
