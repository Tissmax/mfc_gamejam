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
	satisfaction_bar = ui.satisfaction_bar
	label = ui.label
	satisfaction_bar.value = satisfaction
	handler = SatisfactionHandler.new(click_rate_curve, click_window)
	
	SceneManager.scene_changed.connect(_on_scene_changed)
	SceneManager.scene_root = scene_root
	SceneManager.load_scene(first_scene)
	# SoundManager.play()

func _process(delta: float) -> void:
	if handler.get_clicks_per_second() < 2.5:
		satisfaction = clampf(satisfaction - (delta * progress_decrease_rate), 0, 100)
		SoundManager.current_satisfaction = satisfaction
	label.text = str(handler.get_clicks_per_second())

	if current_scene.heartsync_scene_change_threshold <= heart_beat_synced_count:
		SceneManager.load_next_heartsync()
	
	if current_scene.satisfacation_scene_change_threshold <= satisfaction:
		SceneManager.load_next_satisfaction()
	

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
	satisfaction += value 

func _handle_heartbeat() -> void:
	if is_heart_beat_synced and handler.get_clicks_per_second() < 2:
		heart_beat_synced_count = clampf(heart_beat_synced_count + 5, 0, 100)
	else:
		heart_beat_synced_count = clampf(heart_beat_synced_count - 5, 0, 100)
	print(heart_beat_synced_count)

func _on_heart_beat(heart_beat_delay: float) -> void:
	is_heart_beat_synced = true
	await get_tree().create_timer(heart_beat_delay).timeout
	is_heart_beat_synced = false

func _on_scene_changed(scene: Scene):
	current_scene = scene