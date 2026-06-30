extends Node
class_name Game_Settings

@export_range(0.25, 4.0, 0.05) var score_replay_speed: float = 1.0
@export_range(-40.0, 6.0, 0.5) var score_sfx_volume_db: float = 0.0


func get_replay_speed() -> float:
	return max(score_replay_speed, 0.01)
