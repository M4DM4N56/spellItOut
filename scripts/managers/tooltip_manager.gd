extends CanvasLayer
class_name Tooltip_Manager

@export var tooltip_scene: PackedScene = preload("res://scenes/tooltip/tooltip.tscn")

@export var y_offset: float = 2.0
@export var screen_padding: float = 8.0

@export var max_width: float = 320.0

var _tooltip: Control = null
var _label: RichTextLabel = null

# owner system to combat signal races causing tooltip jankiness
var _owner: Object = null


func _ready() -> void:
	layer = 30 # for the love of god keep it on top at all times
	_make_tooltip_instance()

func _make_tooltip_instance() -> void:
	_tooltip = tooltip_scene.instantiate() as Control
	add_child(_tooltip)
	_tooltip.visible = false
	_tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_label = _tooltip.get_node_or_null("MarginContainer/RichTextLabel") as RichTextLabel

	_label.bbcode_enabled = true
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func hide_tooltip(is_owner: Object = null) -> void:
	# owner-based hide system
	# only hide a tooltip if tooltip belongs to the owning class (the class that called it)
	if is_owner != null and is_owner != _owner:
		return
		
	_owner = null
	if _tooltip:
		_tooltip.visible = false


# tooltips for node2D and child elements
func show_above_world_rect(is_owner: Object, bbcode: String, world_rect: Rect2, width: float = -1.0) -> void:
	var screen_rect := _world_rect_to_screen_rect(world_rect)
	show_above_screen_rect(is_owner, bbcode, screen_rect, width)


# tooltips for ui elements
func show_above_control(is_owner: Object, bbcode: String, control: Control, width: float = -1.0) -> void:
	if control == null:
		return
	show_above_screen_rect(is_owner, bbcode, control.get_global_rect(), width)


# core method, everything becomes a SCREEN rect
func show_above_screen_rect(is_owner: Object, bbcode: String, screen_rect: Rect2, width: float = -1.0) -> void:
	if _tooltip == null or _label == null:
		return
	
	# transfer ownership of tooltip upon creation
	_owner = is_owner

	_label.bbcode_text = bbcode

	# apply max width, height grows automatically
	var w := width
	
	if w <= 0.0:
		w = max_width
	
	if w > 0.0:
		_tooltip.custom_minimum_size = Vector2(w, 0)
	else:
		_tooltip.custom_minimum_size = Vector2.ZERO

	_tooltip.visible = true
	_tooltip.reset_size()

	var anchor_center := screen_rect.position + screen_rect.size * 0.5
	var anchor_top := screen_rect.position

	var tooltip_size := _tooltip.size
	var desired := Vector2(
		anchor_center.x - tooltip_size.x * 0.5,
		anchor_top.y - tooltip_size.y - y_offset
	)

	_tooltip.position = _clamp_to_screen(desired, tooltip_size)


# --- converters / helpers ---
func _world_rect_to_screen_rect(world_rect: Rect2) -> Rect2:
	var tl := _world_to_screen(world_rect.position)
	var br := _world_to_screen(world_rect.position + world_rect.size)
	return Rect2(tl, br - tl)


func _world_to_screen(world_pos: Vector2) -> Vector2:
	var xf: Transform2D = get_viewport().get_canvas_transform()
	return xf * world_pos


func _clamp_to_screen(pos: Vector2, size: Vector2) -> Vector2:
	var vp := get_viewport().get_visible_rect().size
	var x = clamp(pos.x, screen_padding, vp.x - size.x - screen_padding)
	var y = clamp(pos.y, screen_padding, vp.y - size.y - screen_padding)
	return Vector2(x, y)
