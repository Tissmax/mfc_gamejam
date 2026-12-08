extends Node

var current_sound: AudioStreamMP3
var player: AudioStreamPlayer
var playing: bool = false
var current_satisfaction: float = 0
var loops_by_satisfaction: Dictionary[int, String] = {
	0: "",
	25:"",
	50:"",
	75:""
}
var loaded: Array[int]

func _process(_delta: float) -> void:
	if playing:
		if current_satisfaction <= 25:
			play_new_sound(0)
		if current_satisfaction > 25 and current_satisfaction <= 50:
			play_new_sound(25)
		if current_satisfaction > 50 and current_satisfaction <= 75:
			play_new_sound(50)
		if current_satisfaction > 75:
			play_new_sound(75)

func play_new_sound(index: int):
	var sound =	load_mp3(index)
	if !sound:
		return
	if !current_sound:
		setup_player(sound)
	await player.finished
	setup_player(sound)

func load_mp3(index: int) -> AudioStreamMP3:
	if check_loaded(index):
		return
	else:
		var path = loops_by_satisfaction[index]
		loaded.append(index)
		var file = FileAccess.open(path, FileAccess.READ)
		var sound = AudioStreamMP3.new()
		sound.data = file.get_buffer(file.get_length())
		sound.loop = true
		return sound

func play():
	playing = true
	player = AudioStreamPlayer.new()
	add_child(player)
	
func stop():
	playing = false
	if player:
		player.queue_free()

func check_loaded(key: int) -> bool:
	return loaded.has(key)

func setup_player(sound: AudioStreamMP3):
	current_sound = sound
	player.stream = sound
	player.play()
