extends Passive_Effect
class_name Eff_Mul_By_Round_Discard_Letters

@export var letters: Array[String] = ["X", "Y", "Z"]
@export var base: float = 1.0
@export var per: float = 0.5

func make_event(ctx: Dictionary, rule_id: String, display_name: String) -> Dictionary:
	var stats: Stats_Snapshot = ctx.get("stats")
	if stats == null:
		return {}

	var count := 0
	for l in letters:
		count += int(stats.round_discard_letter_counts.get(str(l).to_upper(), 0))

	var factor := base + per * float(count)

	if is_equal_approx(factor, 1.0):
		return {}

	return {
		"type": "mul_sum",
		"amount": factor,
		"source": (display_name if display_name != "" else rule_id),
		"rule_id": rule_id
	}
