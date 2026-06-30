extends Upgrade_Effect
class_name Effect_Adjust_Letter_Count

@export var letter: String = "A"
# how much add/subtract from current count
@export var delta : int = 1


func apply_to_run(run_state: Run_State) -> void:
	if run_state == null:
		return
	var l := letter.to_upper()
	run_state.adjust_letter_count(l, delta)
