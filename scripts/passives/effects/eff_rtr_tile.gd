extends Passive_Effect
class_name Eff_Rtr_Tile

@export var amount: int = 1

func make_event(_ctx: Dictionary, rule_id: String, display_name: String) -> Dictionary:
	return {
		"type": "retrigger",
		"amount": amount,
		"source": display_name if display_name != "" else rule_id,
		"rule_id": rule_id
	}
