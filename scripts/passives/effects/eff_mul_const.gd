extends Passive_Effect
class_name Eff_Mul_Const

@export var factor: float = 2.0

func make_event(_ctx: Dictionary, rule_id: String, display_name: String) -> Dictionary:
	return {
		"type": "mul_sum",
		"amount": factor,
		"source": display_name if display_name != "" else rule_id,
		"rule_id": rule_id
	}
