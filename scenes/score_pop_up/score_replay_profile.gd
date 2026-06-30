extends Resource
class_name Score_Replay_Profile

@export var start_gap_sec: float = 0.15
@export var min_gap_sec: float = 0.015
@export var acceleration_ratio: float = 0.90
@export var final_pause_sec: float = 0.40

@export var rise_time: float = 0.1
@export var hold_time: float = 0.3
@export var fade_time: float = 0.2

@export var base_pitch: float = 0.95
@export var pitch_step: float = 0.035
@export var pitch_max: float = 1.55
