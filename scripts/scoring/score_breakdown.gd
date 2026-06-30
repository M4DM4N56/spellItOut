extends Resource
class_name Score_Breakdown

var steps: Array[Score_Step] = []
var word: String = ""
var final_score: int = 0


func reset(p_word: String) -> void:
	steps.clear()
	word = p_word
	final_score = 0


func add_step(step: Score_Step) -> void:
	steps.append(step)


func set_final(score: int) -> void:
	final_score = score


func get_step_dicts() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s in steps:
		if typeof(s) == TYPE_DICTIONARY:
			out.append(s)
		else:
			# Score_Step object
			out.append(s.to_dict())
	return out


func print_calculation() -> String:
	var out := ""
	out += "=== SCORE BREAKDOWN ===\n"
	out += "Word: " + word + "\n"
	out += "-----------------------\n"

	for i in range(steps.size()):
		var s := steps[i]
		out += str(i + 1) + ". "

		var kind := "ADD"
		if s.op == Score_Step.Op.MUL_SUM: kind = "MUL"
		elif s.op == Score_Step.Op.RETRIGGER: kind = "RTR"

		out += "[" + kind + "] " + s.source + " : "
		out += str(s.before) + " -> " + str(s.after)

		if s.popup != "":
			out += "  (" + s.popup + ")"
		out += "\n"

	out += "-----------------------\n"
	out += "FINAL: " + str(final_score) + "\n"
	
	return out
