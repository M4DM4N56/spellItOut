extends Passive_Rule
class_name Rule_Add_From_Leftover_Discards

var bonus: int = 0


func _init() -> void:
	hook = Hook.AFTER_WORD


func apply(_ctx: Dictionary) -> Array:
	if bonus <= 0:
		return []

	var name := display_name if display_name != "" else id
	return [{
		"type": "add",
		"amount": bonus,
		"source": name,
		"rule_id": id
	}]


func on_round_end(ctx: Dictionary, _won: bool) -> void:
	var stats: Stats_Snapshot = ctx.get("stats")
	if stats == null:
		return
	
	bonus += max(0, stats.discards_left)
