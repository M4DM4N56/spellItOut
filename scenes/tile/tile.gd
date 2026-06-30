extends Node2D
class_name Tile

@onready var visual: Node2D = $Visual
@onready var tile_sprite: Sprite2D = $Visual/tilesprite
@onready var text_label: Label = $Visual/Text_Label
@onready var score_label: Label = $Visual/Score_Label

@export var tile_instance: Tile_Instance
@export var tween_time: float = 0.08

@export var tex_plain: Texture2D
@export var tex_wooden: Texture2D
@export var tex_plastic: Texture2D
@export var tex_steel: Texture2D
@export var tex_paper: Texture2D

var current_slot: Slot = null

func _ready() -> void:
	update_visuals()


func animate_to(target_global: Vector2) -> void:
	var tween := get_tree().create_tween()
	tween.tween_property(self, "global_position", target_global, tween_time).set_ease(Tween.EASE_OUT)


func update_visuals() -> void:
	if tile_instance == null or tile_instance.tile_data == null:
		return
	text_label.text = tile_instance.get_text()
	score_label.text = str(tile_instance.get_score())
	
	var tags := tile_instance.get_tags()

	# update the tile sprite based on tags
	if tile_sprite != null:
		if tags.has("wooden") and tex_wooden != null:
			tile_sprite.texture = tex_wooden
		elif tags.has("plastic") and tex_plastic != null:
			tile_sprite.texture = tex_plastic
		elif tags.has("steel") and tex_steel != null:
			tile_sprite.texture = tex_steel
		elif tags.has("paper") and tex_steel != null:
			tile_sprite.texture = tex_paper
		elif tex_plain != null:
			tile_sprite.texture = tex_plain


func _on_hitbox_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.is_action_pressed("click"):
		InputManager.quick_move(self)
		

func _on_hitbox_mouse_entered() -> void:
	visual.scale = Vector2(1.08, 1.08)

	# show tooltip above tile
	var bb = Tooltip_Formatter.format_tile(tile_instance, GameFlow.run_state)
	var r  = _get_world_rect_for_tooltip()
	TooltipManager.show_above_world_rect(self, bb, r, 64)


func _on_hitbox_mouse_exited() -> void:
	TooltipManager.hide_tooltip(self)
	visual.scale = Vector2.ONE


func _get_world_rect_for_tooltip() -> Rect2:
	# use sprite bounds if available, else fallback to a 48x48 rect
	var size := Vector2(48, 48)
	if tile_sprite != null and tile_sprite.texture != null:
		size = tile_sprite.texture.get_size()

	var top_left := global_position - size * 0.5
	return Rect2(top_left, size)
