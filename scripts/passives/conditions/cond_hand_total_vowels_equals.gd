extends Passive_Condition
class_name Cond_Hand_Total_Vowels_Equals

@export var required_count: int = 3

func is_met(ctx: Dictionary) -> bool:
	var stats: Stats_Snapshot = ctx.get("stats")
	if stats == null:
		return false

	var hand_slot_insts = ctx.get("hand_slot_insts", [])
	if typeof(hand_slot_insts) != TYPE_ARRAY:
		return false

	var total := 0
	for inst in hand_slot_insts:
		if inst == null:
			continue
		total += stats.count_vowels_in_text(inst.get_text())

	return total == required_count
