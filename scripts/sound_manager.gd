class_name SoundManager
extends Node

const BPM := 100.0          # à adapter à tes morceaux
const BEATS_PER_BAR := 4
const BEATS_PER_LOOP := 32  # nombre de temps d'une boucle complète (ex. 4 mesures)
const FADE_BEATS := 1.0

var loops_by_satisfaction: Dictionary[GameManager.Levels, String] = {
  GameManager.Levels.DEPRESSED: "res://assets/musique/depressed.mp3",
  GameManager.Levels.NORMAL: "res://assets/musique/normal.mp3",
  GameManager.Levels.EXITED: "res://assets/musique/exited.mp3",
  GameManager.Levels.CRAZY: "res://assets/musique/crazy.mp3",
  GameManager.Levels.HAPPY: "res://assets/musique/happy.mp3",
}

var player: AudioStreamPlayer
var playback: AudioStreamPlaybackInteractive
var clip_by_level: Dictionary = {}   # niveau -> index du clip

func _ready() -> void:
  var interactive := AudioStreamInteractive.new()
  interactive.clip_count = loops_by_satisfaction.size()

  var i := 0
  for level in loops_by_satisfaction:
    var stream: AudioStreamMP3 = load(loops_by_satisfaction[level])
    stream.loop = true
    stream.bpm = BPM
    stream.beat_count = BEATS_PER_LOOP
    stream.bar_beats = BEATS_PER_BAR
    interactive.set_clip_name(i, str(level))
    interactive.set_clip_stream(i, stream)
    clip_by_level[level] = i
    i += 1

  # Toute transition, de n'importe quel clip vers n'importe quel autre :
  # attendre la prochaine mesure, repartir du début du nouveau clip, crossfade.
  interactive.add_transition(
    AudioStreamInteractive.CLIP_ANY,
    AudioStreamInteractive.CLIP_ANY,
    AudioStreamInteractive.TRANSITION_FROM_TIME_NEXT_BAR,
    AudioStreamInteractive.TRANSITION_TO_TIME_START,
    AudioStreamInteractive.FADE_CROSS,
    FADE_BEATS
  )
  interactive.initial_clip = clip_by_level[GameManager.current_level]

  player = AudioStreamPlayer.new()
  add_child(player)
  player.stream = interactive
  player.play()
  playback = player.get_stream_playback()

  GameManager.level_changed.connect(_on_new_level)

func _on_new_level(level: int) -> void:
  if clip_by_level.has(level) and playback.get_current_clip_index() != clip_by_level[level]:
    playback.switch_to_clip(clip_by_level[level])

func stop() -> void:
  if player:
    player.stop()  