extends Node
class_name Replay_Sfx_Player

@export var streams: Array[AudioStream] = []
@export var pool_size: int = 8

var _players: Array[AudioStreamPlayer] = []
var _next_index: int = 0


func _ready() -> void:
	# use a pool of 
	for i in range(pool_size):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)


func play_random(volume_db: float, pitch_scale: float) -> void:
	if streams.is_empty() or _players.is_empty():
		return

	var player := _players[_next_index]
	_next_index = (_next_index + 1) % _players.size()

	player.stop()
	player.stream = streams[randi() % streams.size()]
	player.volume_db = volume_db
	player.pitch_scale = pitch_scale
	player.play()
