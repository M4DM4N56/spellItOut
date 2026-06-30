extends Passive_Effect
class_name Eff_Add_Per_Upgraded_Hand_Tile

@export var amount_per_tile: int = 6
@export var upgraded_tags: Array[String] = ["paper", "wooden", "plastic", "steel"]

func make_event(ctx: Dictionary, rule_id: String, display_name: String) -> Dictionary:
	var hand_slot_insts = ctx.get("hand_slot_insts", [])
	if typeof(hand_slot_insts) != TYPE_ARRAY:
		return {}

	var count := 0

	for inst in hand_slot_insts:
		if inst == null:
			continue

		var counted := false
		for t in upgraded_tags:
			var tag := str(t).to_lower()
			if inst.has_tag(tag):
				count += 1
				counted = true
				break

		if counted:
			continue

	if count <= 0:
		return {}

	return {
		"type": "add",
		"amount": count * amount_per_tile,
		"source": display_name if display_name != "" else rule_id,
		"rule_id": rule_id
	}
