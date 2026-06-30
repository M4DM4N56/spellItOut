extends Passive_Effect
class_name Eff_Mul_Per_Hand_Tag_Linear

@export var tag: String = "plastic"
@export var bonus_per_tile: float = 0.1
@export var base_multiplier: float = 1.0

func make_event(ctx: Dictionary, rule_id: String, display_name: String) -> Dictionary:
	var stats: Stats_Snapshot = ctx.get("stats")
	if stats == null:
		return {}

	var count := stats.count_hand_tag(tag)
	if count <= 0:
		return {}

	var mul := base_multiplier + bonus_per_tile * float(count)
	if mul <= 0.0 or is_equal_approx(mul, 1.0):
		return {}

	return {
		"type": "mul_sum",
		"amount": mul,
		"source": display_name if display_name != "" else rule_id,
		"rule_id": rule_id
	}
