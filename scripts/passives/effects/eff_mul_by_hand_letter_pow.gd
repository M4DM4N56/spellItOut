extends Passive_Effect
class_name Eff_Mul_By_Hand_Letter_Pow

@export var letter: String = "U"
@export var per_tile_factor: float = 1.5

func make_event(ctx: Dictionary, rule_id: String, display_name: String) -> Dictionary:
	var stats: Stats_Snapshot = ctx.get("stats")

	var n := stats.count_hand_letter(letter)
	if n <= 0:
		return {}

	var factor := pow(per_tile_factor, n)
	return {
		"type": "mul_sum",
		"amount": factor,
		"source": display_name if display_name != "" else rule_id,
		"rule_id": rule_id
	}
