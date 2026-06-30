extends Passive_Condition
class_name Cond_Word_Ends_With

@export var suffix: String = "Y"


func is_met(ctx: Dictionary) -> bool:
	var word := str(ctx.get("word", "")).to_upper()
	return word.ends_with(suffix.to_upper())
