extends Passive_Condition
class_name Cond_Word_Len_Equals

@export var length: int = 6

func is_met(ctx: Dictionary) -> bool:
	return int(ctx.get("word_len", 0)) == length
