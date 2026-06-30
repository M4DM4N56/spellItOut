extends Passive_Effect
class_name Eff_Add_Const

@export var amount: int = 20

func make_event(_ctx: Dictionary, rule_id: String, display_name: String) -> Dictionary:
	return {
		"type": "add",
		"amount": amount,
		"source": display_name if display_name != "" else rule_id,
		"rule_id": rule_id
	}
