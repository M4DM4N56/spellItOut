extends Passive_Effect
class_name Eff_Mul_By_Word_Tag_Count_Pow

@export var tag: String = "wooden"
@export var per_tile_factor: float = 0.25

func make_event(ctx: Dictionary, rule_id: String, display_name: String) -> Dictionary:
	var stats: Stats_Snapshot = ctx.get("stats")
	if stats == null:
		return {}

	var t := tag.to_lower()
	var n := int(stats.word_tag_counts.get(t, 0))
	if n <= 0:
		return {}

	var factor := pow(per_tile_factor, n)
	if is_equal_approx(factor, 1.0):
		return {}

	return {
		"type": "mul_sum",
		"amount": factor,
		"source": (display_name if display_name != "" else rule_id),
		"rule_id": rule_id
	}
