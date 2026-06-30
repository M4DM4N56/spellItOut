extends Passive_Condition
class_name Cond_Trigger_Is_Last_Tile

func is_met(ctx: Dictionary) -> bool:
	var trigger_index := int(ctx.get("trigger_index", -1))
	var tile_count := int(ctx.get("tile_count", 0))

	if tile_count <= 0:
		return false

	return trigger_index == tile_count - 1
