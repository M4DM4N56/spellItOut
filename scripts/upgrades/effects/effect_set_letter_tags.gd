extends Upgrade_Effect
class_name Effect_Set_Letter_Tag

@export var letter: String = "A"
@export var tag: String = "plastic"
@export var enable: bool = true

func apply_to_run(run_state: Run_State) -> void:
	var l = letter.to_upper()
	run_state.set_letter_tag(l, tag, enable)
