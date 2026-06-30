extends Passive_Condition
class_name Cond_More_Vowels_Than_Consonants

func is_met(ctx: Dictionary) -> bool:
	var stats: Stats_Snapshot = ctx.get("stats")
	return stats.word_vowel_count > stats.word_consonant_count
