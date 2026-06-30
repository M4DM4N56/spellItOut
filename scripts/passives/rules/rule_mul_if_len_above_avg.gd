extends Passive_Rule
class_name Rule_Avg_Len_Streak_Mul

@export var step: float = 0.5
@export var max_multiplier: float = 9999.0

# initial state
var current_multiplier: float = 1.0


func _init() -> void:
	hook = Hook.AFTER_WORD


func apply(ctx: Dictionary) -> Array:
	var stats: Stats_Snapshot = ctx.get("stats")
	if stats == null:
		return []

	var avg := _compute_average(stats)
	if avg <= 0.0:
		return []


	if float(stats.word_len) > avg:
		current_multiplier = min(max_multiplier, current_multiplier + step)
	elif float(stats.word_len) < avg:
		current_multiplier = 1.0


	if is_equal_approx(current_multiplier, 1.0):
		return []

	return [{
		"type": "mul_sum",
		"amount": current_multiplier,
		"source": display_name if display_name != "" else id,
		"rule_id": id
	}]


func _compute_average(stats: Stats_Snapshot) -> float:
	var words: Array[String] = stats.run_words
	if words.is_empty():
		return 0.0

	var sum := 0.0
	for w in words:
		sum += float(w.length())
	return sum / float(words.size())
