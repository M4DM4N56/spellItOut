extends Passive_Rule
class_name Rule_All_Letters_Are_Vowels


func apply(_ctx: Dictionary) -> Array:
	# doesnt really affect score
	return []


func on_added_to_run(run_state: Run_State) -> void:
	if run_state == null:
		return
	run_state.push_all_letters_are_vowels()
	print("ALL VOWELS ADDED. run says:", run_state.all_letters_are_vowels())


func on_removed_from_run(run_state: Run_State) -> void:
	if run_state == null:
		return
	run_state.pop_all_letters_are_vowels()
