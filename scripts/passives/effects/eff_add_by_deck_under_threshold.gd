extends Passive_Effect
class_name Eff_Add_By_Deck_Under_Threshold

@export var threshold: int = 50
@export var per_card_bonus: int = 6

func make_event(ctx: Dictionary, rule_id: String, display_name: String) -> Dictionary:
	var stats: Stats_Snapshot = ctx.get("stats")
	if stats == null:
		return {}

	var under := threshold - stats.deck_size_total
	if under <= 0:
		return {}

	var add := under * per_card_bonus
	if add == 0:
		return {}

	return {
		"type": "add",
		"amount": add,
		"source": (display_name if display_name != "" else rule_id),
		"rule_id": rule_id
	}
