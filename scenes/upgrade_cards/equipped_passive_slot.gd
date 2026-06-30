extends Node2D
class_name Equipped_Passive_Slot

@onready var label: Label = $Visual/Text_Label
@onready var sprite: Sprite2D = $Visual/tilesprite
@export var slot_index: int = -1

signal remove_requested(slot_index: int)

var rule: Passive_Rule = null


func set_rule(p_rule: Passive_Rule) -> void:
	rule = p_rule
	_refresh()


func clear_rule() -> void:
	rule = null
	_refresh()


func _refresh() -> void:
	if label != null and rule != null and rule.display_name != "":
		label.text = rule.display_name
	
	if sprite != null:
		if rule == null:
			sprite.modulate = Color(1, 1, 1, 0.25)
		else: 
			sprite.modulate = Color(1, 1, 1, 1)


func _on_area_2d_mouse_entered() -> void:
	if rule == null:
		return
	var bb := Tooltip_Formatter.format_passive(rule)
	var r := _get_world_rect_for_tooltip()
	TooltipManager.show_above_world_rect(self, bb, r, 96)


func _on_hitbox_mouse_exited() -> void:
	TooltipManager.hide_tooltip(self)


func _get_world_rect_for_tooltip() -> Rect2:
	var size := Vector2(96, 96)
	if sprite != null and sprite.texture != null:
		size = sprite.texture.get_size() * sprite.scale
	var top_left := global_position - size * 0.5
	return Rect2(top_left, size)
	


func _on_hitbox_input_event(_vp, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.is_action_pressed("remove_upgrade"):
		print("remove requested")
		emit_signal("remove_requested", slot_index)
