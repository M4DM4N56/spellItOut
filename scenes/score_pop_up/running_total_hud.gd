extends Node2D
class_name Running_Total_HUD

@onready var bg: CanvasItem = $BG
@onready var sum_label: Label = $SumLabel

func set_visible_state(on: bool) -> void:
	visible = on

func set_value(value: int) -> void:
	sum_label.text = "+ " + str(value)

func set_text(text: String) -> void:
	sum_label.text = text
