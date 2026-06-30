extends Passive_Rule
class_name Rule_Retrigger_If_Letter_In_Set

@export var letters: String = "LMNOP"
@export var retrigger_count: int = 1

func _init() -> void:
	hook = Hook.AFTER_TILE

func apply(ctx: Dictionary) -> Array:
	var inst: Tile_Instance = ctx.get("tile_inst")
	if inst == null:
		return []

	var letter := inst.get_text().to_upper()

	if letters.to_upper().find(letter) == -1:
		return []

	var count = max(0, retrigger_count)
	if count == 0:
		return []

	return [{
		"type": "retrigger",
		"amount": count,
		"source": (display_name if display_name != "" else ("Retrigger " + letters)),
		"rule_id": id
	}]
