extends Passive_Condition
class_name Cond_Trigger_Index_Between

@export var min_index: int = 0
@export var max_index: int = 0

func is_met(ctx: Dictionary) -> bool:
	var idx := int(ctx.get("trigger_index", -1))
	return idx >= min_index and idx <= max_index
