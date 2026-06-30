extends Node2D
class_name Upgrade_Card

signal picked(card: Upgrade_Card)

@onready var label: Label = $Visual/Text_Label
@onready var sprite: Sprite2D = $Visual/tilesprite

@export var upgrade: Upgrade_Data

var is_picked: bool = false


func _ready() -> void:
	_refresh()


func _refresh() -> void:
	if label != null and upgrade != null:
		label.text = upgrade.title
		
	if sprite != null:
		if is_picked:
			sprite.modulate = Color(0.6, 0.6, 0.6, 0.6)
		else:
			sprite.modulate = Color(1, 1, 1, 1)


func set_picked(on: bool) -> void:
	is_picked = on
	_refresh()


func set_upgrade(u: Upgrade_Data) -> void:
	upgrade = u
	is_picked = false
	_refresh()


func _on_hitbox_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.is_action_pressed("click"):
		emit_signal("picked", self)


func _on_hitbox_mouse_entered() -> void:
	if upgrade == null:
		return

	var bb := Tooltip_Formatter.format_upgrade(upgrade)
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
