extends Passive_Effect
class_name Eff_Mul_By_Deck_Tag

@export var tag: String = "wooden"
@export var base: float = 1.0
@export var per: float = 0.25

func make_event(ctx: Dictionary, rule_id: String, display_name: String) -> Dictionary:
	var stats: Stats_Snapshot = ctx.get("stats")
	if stats == null:
		return {}

	var t := tag.to_lower()
	var count := int(stats.deck_tag_counts.get(t, 0))
	var factor := base + per * float(count)

	if is_equal_approx(factor, 1.0):
		return {}

	return {
		"type": "mul_sum",
		"amount": factor,
		"source": (display_name if display_name != "" else rule_id),
		"rule_id": rule_id,
		"popup": "x" + str(factor)  # optional if you want custom popup text
	}
