extends Passive_Condition
class_name Cond_Word_Scored_Before_Run


func is_met(ctx: Dictionary) -> bool:
	var stats: Stats_Snapshot = ctx.get("stats")
	return stats.has_scored_word_before_in_run()
