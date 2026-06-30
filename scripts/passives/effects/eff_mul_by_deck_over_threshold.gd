extends Passive_Effect
class_name Eff_Mul_By_Deck_Over_Threshold

@export var threshold: int = 50
@export var per_card_bonus: float = 0.25
@export var base_multiplier: float = 1.0

func make_event(ctx: Dictionary, rule_id: String, display_name: String) -> Dictionary:
	var stats: Stats_Snapshot = ctx.get("stats")
	if stats == null:
		return {}

	var over := stats.deck_size_total - threshold
	if over <= 0:
		return {}

	var mul := base_multiplier + float(over) * per_card_bonus
	if mul <= 0.0 or mul == 1.0:
		return {}

	return {
		"type": "mul_sum",
		"amount": mul,
		"source": (display_name if display_name != "" else rule_id),
		"rule_id": rule_id
	}
