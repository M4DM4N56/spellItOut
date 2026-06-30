extends Passive_Rule
class_name Rule_Add_If_Letter_In_Set

@export var letters: String = "AEIOUY"
@export var add_amount: int = 6

func _init() -> void:
	hook = Hook.AFTER_TILE

func apply(ctx: Dictionary) -> Array:
	var inst: Tile_Instance = ctx.get("tile_inst")
	if inst == null:
		return []

	var letter := inst.get_text().to_upper()
	var factor := 0

	# checker for multi-letter tiles, iterate through each letter
	for l in letter:
		if letters.to_upper().find(l) != -1:
			factor += 1
	
	if factor == 0:
		return []

	return [{
		"type": "add",
		"amount": add_amount * factor,
		"source": (display_name if display_name != "" else ("+" + str(add_amount) + " " + letters)),
		"rule_id": id
	}]
