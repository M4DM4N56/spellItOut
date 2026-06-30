extends Passive_Rule
class_name Rule_Mul_If_Two_Pairs

@export var factor: float = 2.0


func _init() -> void:
	hook = Hook.AFTER_WORD


func apply(ctx: Dictionary) -> Array:
	var stats: Stats_Snapshot = ctx.get("stats")
	var word: String = str(ctx.get("word", ""))

	# prefer snapshot counts if available
	# should work, but theres always issues with stats{} :(
	var counts: Dictionary = {}
	if stats != null:
		counts = stats.word_letter_counts
	else:
		# else: count letters in word manually
		for ch in word.to_upper():
			if ch < "A" or ch > "Z":
				continue
			counts[ch] = int(counts.get(ch, 0)) + 1


	var pairs := 0
	for k in counts.keys():
		if int(counts[k]) >= 2:
			pairs += 1
			if pairs >= 2:
				return [{
					"type": "mul_sum",
					"amount": factor,
					"source": display_name if display_name != "" else ("two pairs x" + str(factor)),
					"rule_id": id
				}]

	return []
