extends Node
class_name Score_Replay_Controller

@export var pop_up_scene: PackedScene
@export var replay_profile: Score_Replay_Profile

@export var pop_up_y_offset: float = 16.0

# where popups are spawned
@export var popups_root_path: NodePath
@export var running_sum_hud_path: NodePath
@export var sfx_player_path: NodePath

var _popups_root: Node2D = null

# for the sum total label
var _sum_hud: Running_Total_HUD = null

var _sfx_player: Replay_Sfx_Player = null


func _ready() -> void:
	
	# instantiate popup node
	_popups_root = get_node_or_null(popups_root_path) as Node2D
	
	# instantiate running sum node + children
	_sum_hud = get_node_or_null(running_sum_hud_path) as Running_Total_HUD
	if _sum_hud != null:
		_sum_hud.set_visible_state(false)

	_sfx_player = get_node_or_null(sfx_player_path) as Replay_Sfx_Player


# play() plays the breakdown steps sequentially
# anchor_resolver object contains
# 	- get_pop_up_world_position(step: Dictionary) -> Vector2
func play(breakdown: Score_Breakdown, anchor_resolver: Object) -> void:

	# make running sum visisible, set to 0
	_set_sum_visible(true)
	
	var running := 0
	var step_dicts := breakdown.get_step_dicts()

	if step_dicts.size() > 0:
		running = int(step_dicts[0].get("before", 0))
	_update_sum_label(running)
	
	for i in range(step_dicts.size()):
		var step: Dictionary = step_dicts[i]
		var pos := Vector2.ZERO

		if anchor_resolver != null and anchor_resolver.has_method("get_popup_world_position"):
			pos = anchor_resolver.call("get_popup_world_position", step)

		var kind := str(step.get("kind", ""))

		# update running sum before popup appears
		if kind != "rtr":
			running = int(step.get("after", running))
			_update_sum_label(running)

		# spawn popup and its sfx
		_play_step_sfx(i)
		_spawn_popup(step, pos, i)
		
		
		await get_tree().create_timer(_get_gap_for_step(i)).timeout

	# let the final sum sit
	var final_pause := replay_profile.final_pause_sec / _get_speed_multiplier()
	if final_pause > 0.0:
		await get_tree().create_timer(final_pause).timeout

	_set_sum_visible(false)


func _spawn_popup(step: Dictionary, screen_pos: Vector2, step_index: int) -> void:
	var p := pop_up_scene.instantiate() as Score_Popup
	_popups_root.add_child(p)

	p.global_position = screen_pos + Vector2(0, -pop_up_y_offset)

	var text := _popup_text_for_step(step)
	var kind := str(step.get("kind", "add"))

	p.play(text, kind, _get_popup_speed_for_step(step_index))


func _popup_text_for_step(step: Dictionary) -> String:
	return str(step["popup"])


func _get_popup_speed_for_step(step_index: int) -> float:
	if replay_profile == null:
		return 1.0

	# grows as the replay progresses
	var speed := 1.0 / maxf(pow(replay_profile.acceleration_ratio, step_index), 0.05)
	speed *= _get_speed_multiplier()

	# cap so it doesn't get ridiculous
	return min(speed, 6.0)



func _set_sum_visible(on: bool) -> void:
	if _sum_hud != null:
		_sum_hud.set_visible_state(on)

func _update_sum_label(value: int) -> void:
	if _sum_hud != null:
		_sum_hud.set_value(value)



# timing ------------------------------
func _get_speed_multiplier() -> float:
	if Engine.has_singleton("GameSettings"):
		return GameSettings.get_replay_speed()
	return 1.0

func _get_gap_for_step(step_index: int) -> float:
	var gap := replay_profile.start_gap_sec * pow(replay_profile.acceleration_ratio, step_index)
	gap = max(gap, replay_profile.min_gap_sec)
	return gap / _get_speed_multiplier()



# audio ------------------------------
func _play_step_sfx(step_index: int) -> void:
	if _sfx_player == null or replay_profile == null:
		return

	var pitch := replay_profile.base_pitch + replay_profile.pitch_step * step_index
	pitch = min(pitch, replay_profile.pitch_max)

	_sfx_player.play_random(GameSettings.score_sfx_volume_db, pitch)
