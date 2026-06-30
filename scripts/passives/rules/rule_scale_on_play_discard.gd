extends Passive_Rule
class_name Rule_Scale_On_Play_Discard

@export var clamp_min: int = 0
@export var clamp_max: int = 9999

var bonus: int = 0

func _init() -> void:
	hook = Hook.AFTER_WORD

func apply(_ctx: Dictionary) -> Array:
	if bonus == 0:
		return []
	return [{
		"type": "add",
		"amount": bonus,
		"source": display_name if display_name != "" else id,
		"rule_id": id
	}]

func on_word_submitted(_ctx: Dictionary) -> void:
	bonus = clamp(bonus + 6, clamp_min, clamp_max)

func on_tiles_discarded(_ctx: Dictionary) -> void:
	bonus = clamp(bonus - 3, clamp_min, clamp_max)
