extends Passive_Condition
class_name Cond_Current_Tile_Has_Tag

@export var tag: String = "wooden"

func is_met(ctx: Dictionary) -> bool:
	var tile_inst: Tile_Instance = ctx.get("tile_inst")
	if tile_inst == null:
		return false

	return tile_inst.has_tag(tag.to_lower())
