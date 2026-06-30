extends Passive_Condition
class_name Cond_Word_Has_Letter_At_Least

@export var min_count: int = 3

func is_met(ctx: Dictionary) -> bool:
	var stats: Stats_Snapshot = ctx.get("stats")
	if stats == null:
		return false

	for k in stats.word_letter_counts.keys():
		if int(stats.word_letter_counts[k]) >= min_count:
			return true
	return false
