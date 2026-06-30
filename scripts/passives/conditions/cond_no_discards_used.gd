extends Passive_Condition
class_name Cond_No_Discards_Used


func is_met(ctx: Dictionary) -> bool:
	var stats: Stats_Snapshot = ctx.get("stats")
	return stats.discards_used_round <= 0
