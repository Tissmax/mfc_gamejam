extends Scene

@export var heart_beat_delay: float = 0.5
@export var heart_beat_off_time: float = 2.0

@onready var timer: Timer = $Timer

var is_massage: bool = true

signal heart_beat(heart_beat_delay: float)

func _ready() -> void:
	timer.one_shot = true
	timer.autostart = false
	timer.start(heart_beat_off_time)

func _on_timer_timeout() -> void:  
	if is_massage:
		heart_beat.emit(heart_beat_delay)
		timer.start(heart_beat_delay)
		is_massage = false
	else:
		is_massage = true
		timer.start(heart_beat_off_time)
	animate()
