extends Upgrade_Effect
class_name Effect_Multiply_Letter_Count

@export var letter: String = "A"
# how much we multiply the tile count by
@export var factor: float = 1


func apply_to_run(run_state: Run_State) -> void:
	if run_state == null:
		return
	var l := letter.to_upper()
	run_state.multiply_letter_count(l, factor)
