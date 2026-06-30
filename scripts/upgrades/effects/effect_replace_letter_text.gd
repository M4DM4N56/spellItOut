extends Upgrade_Effect
class_name Effect_Replace_Tile_Data

@export var from_text: String = "Q"
@export var to_tile_data: Tile_Data

func apply_to_run(run_state: Run_State) -> void:
	if run_state == null:
		return
	run_state.replace_letter_tile_data(from_text, to_tile_data)
