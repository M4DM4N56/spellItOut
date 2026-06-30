extends Passive_Condition
class_name Cond_Last_Hand

@export var hands_left_equals: int = 0


func is_met(ctx: Dictionary) -> bool:
	var stats: Stats_Snapshot = ctx.get("stats")
	return stats.hands_left == hands_left_equals
