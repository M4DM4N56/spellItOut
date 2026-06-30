extends Passive_Condition
class_name Cond_Letter_Is_Vowel


func is_met(ctx: Dictionary) -> bool:
	var stats: Stats_Snapshot = ctx.get("stats")
	
	var tile_inst: Tile_Instance = ctx.get("tile_inst")
	
	return stats.text_is_vowel(tile_inst.get_text())
