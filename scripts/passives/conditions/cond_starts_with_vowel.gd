extends Passive_Condition
class_name Cond_Starts_With_Vowel

func is_met(ctx: Dictionary) -> bool:
	var stats: Stats_Snapshot = ctx.get("stats")
	if stats == null:
		return false
	
	var word := str(ctx.get("word", ""))
	var first := word.substr(0, 1).to_upper()

	return stats.text_is_vowel(first)
