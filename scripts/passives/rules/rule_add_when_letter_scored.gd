extends Passive_Rule
class_name Rule_Add_When_Letter_Scored

@export var letter: String = "K"
@export var add_amount: int = 4

func _init() -> void:
	hook = Hook.AFTER_TILE

func apply(ctx: Dictionary) -> Array:
	var inst: Tile_Instance = ctx.get("tile_inst")
	if inst == null:
		return []

	var txt := inst.get_text().to_upper()
	var factor := 0

	# checker for multi-letter tiles, iterate through each letter
	for l in txt:
		if letter.to_upper().find(l) != -1:
			factor += 1
	
	if factor == 0:
		return []

	return [{
		"type": "add",
		"amount": add_amount * factor,
		"source": (display_name if display_name != "" else (letter.to_upper() + " +" + str(add_amount))),
		"rule_id": id
	}]
