extends Passive_Effect
class_name Eff_Mul_By_Discarded_Tag_Count

@export var tag: String = "plastic"
@export var per: float = 0.1
@export var base_multiplier: float = 1.0


func make_event(ctx: Dictionary, rule_id: String, display_name: String) -> Dictionary:
	var stats: Stats_Snapshot = ctx.get("stats")
	if stats == null:
		return {}

	var t := tag.to_lower()
	var counts: Dictionary = stats.run_discard_tag_counts
	var n := int(counts.get(t, 0))

	if n <= 0:
		return {}

	var mul := base_multiplier + float(n) * per
	if mul <= 0.0 or mul == 1.0:
		return {}

	return {
		"type": "mul_sum",
		"amount": mul,
		"source": (display_name if display_name != "" else rule_id),
		"rule_id": rule_id
	}
