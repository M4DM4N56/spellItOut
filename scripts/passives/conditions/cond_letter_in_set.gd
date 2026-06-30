extends Passive_Condition
class_name Cond_Letter_In_Set

@export var letters: String = "AEIOUY"
@export var min_matches: int = 1

func is_met(ctx: Dictionary) -> bool:
	var inst: Tile_Instance = ctx.get("tile_inst")
	if inst == null:
		return false

	var tile_text := inst.get_text().to_upper()
	var allowed := letters.to_upper()

	var matches := 0

	# iterate through every character in tile
	for i in range(tile_text.length()):
		var ch := tile_text.substr(i, 1)
		if allowed.find(ch) != -1:
			matches += 1

	return matches >= min_matches
