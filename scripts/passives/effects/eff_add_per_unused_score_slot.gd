extends Passive_Effect
class_name Eff_Add_Per_Unused_Score_Slot

@export var amount_per_slot: int = 5

func make_event(ctx: Dictionary, rule_id: String, display_name: String) -> Dictionary:
	var used := int(ctx.get("tile_count", 0))
	var capacity := int(ctx.get("score_slot_capacity", 0))

	if capacity <= 0:
		return {}

	var unused = max(0, capacity - used)
	if unused <= 0:
		return {}

	return {
		"type": "add",
		"amount": unused * amount_per_slot,
		"source": display_name if display_name != "" else rule_id,
		"rule_id": rule_id
	}
	
