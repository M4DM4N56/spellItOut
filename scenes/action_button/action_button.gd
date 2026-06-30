extends Button
class_name Action_Button

@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var sub_label: Label = $VBoxContainer/SubLabel

@export var title: String = ""
# little something to make submit/discards easier to work with
@export var show_remaining: bool = true


func _ready() -> void:
	_refresh()


func set_title(t: String) -> void:
	title = t
	_refresh()


func set_remaining(current: int, label: String = "Remaining") -> void:
	if not show_remaining:
		return
	sub_label.text = "%s: %d" % [label, current]


func set_subtext(p_text: String) -> void:
	sub_label.text = p_text


func hide_subtext() -> void:
	sub_label.text = ""


func _refresh() -> void:
	if title_label:
		title_label.text = title
	if sub_label and show_remaining and sub_label.text == "":
		sub_label.text = "Remaining: 0"
