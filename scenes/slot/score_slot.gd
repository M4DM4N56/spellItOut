extends Slot
class_name Score_Slot

@onready var bonus_label: Label = $BonusLabel

var slot_index: int = -1

func set_bonus_display(text: String, active: bool) -> void:
	if bonus_label == null:
		return

	bonus_label.text = text
	if text == "":
		bonus_label.visible = false
		return
		
	bonus_label.visible = true
	
	if active:
		bonus_label.modulate = Color(1, 1, 1, 1)
		bonus_label.position.y = 16
	else:
		bonus_label.modulate = Color(1, 1, 1, 0.60)
		bonus_label.position.y = 12
