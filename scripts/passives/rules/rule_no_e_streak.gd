extends Passive_Rule
class_name Rule_No_E_Streak_Add

var streak: int = 0

func _init() -> void:
	hook = Hook.AFTER_WORD


func apply(_ctx: Dictionary) -> Array:
	if streak <= 0:
		return []

	var name := display_name if display_name != "" else id
	return [{
		"type": "add",
		"amount": streak,
		"source": name,
		"rule_id": id
	}]


func on_word_submitted(ctx: Dictionary) -> void:
	var word := str(ctx.get("word", "")).to_upper()

	# reset if E found in word, else increment by 2
	if word.find("E") != -1:
		streak = 0
	else:
		streak += 3
