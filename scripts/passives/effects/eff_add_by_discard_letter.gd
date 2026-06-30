extends Passive_Effect
class_name Eff_Add_By_Discard_Letter

@export var letter: String = "E"
@export var per: int = 3

func make_event(ctx: Dictionary, rule_id: String, display_name: String) -> Dictionary:
	var stats: Stats_Snapshot = ctx.get("stats")

	var n := stats.count_run_letter_discarded(letter)
	if n <= 0:
		return {}

	return {
		"type": "add",
		"amount": per * n,
		"source": display_name if display_name != "" else rule_id,
		"rule_id": rule_id
	}
