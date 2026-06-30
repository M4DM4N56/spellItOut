extends Node2D
class_name Score_Slot_Manager

@export var slot_scene: PackedScene
@export var rows: int = 1
@export var cols: int = 10
@export var cell_size: Vector2 = Vector2(48, 48)
@export var center_grid: bool = true

# remember: dont call this in other scripts, use get_slots()
var slots: Array[Slot] = [] 

@onready var anchor: Node2D = $ScoreAnchor

func _ready() -> void:
	rebuild_grid()

func rebuild_grid() -> void:
	# delete existing grid
	for s in slots:
		if is_instance_valid(s):
			s.queue_free()
	slots.clear()

	if slot_scene == null:
		push_error("error: Score_Slot_Manager: slot_scene not assigned")
		return

	var grid_size := Vector2((cols - 1) * cell_size.x, (rows - 1) * cell_size.y)
	var origin := anchor.global_position
	if center_grid:
		origin -= grid_size * 0.5

	for r in range(rows):
		for c in range(cols):
			var slot := slot_scene.instantiate() as Score_Slot
			add_child(slot)
			slot.slot_index = c
			slot.global_position = origin + Vector2(c * cell_size.x, r * cell_size.y)

			# groups for click-to-move routing
			slot.add_to_group("dropable")
			slot.add_to_group("score_slot")

			slots.append(slot)
			
			
func update_bonus_labels(tile_count: int, bonus_config: Word_Length_Bonus_Config) -> void:
	if bonus_config == null:
		# hide if no bonus config
		for s in slots:
			var ss := s as Score_Slot
			if ss != null:
				ss.set_bonus_display("", false)
		return

	for s in slots:
		var ss := s as Score_Slot
		if ss == null:
			continue

		var text := bonus_config.get_display_for_slot(ss.slot_index)

		
		var occupied := ss.current_tile != null
		# eligible if number of tiles in scoring makes rules possible
		var eligible := bonus_config.get_rules_for_slot(ss.slot_index, tile_count).size() > 0
		
		# if slot is occupied and if scoring rule is eligible, update the bonus score text
		var active   := eligible and occupied
		ss.set_bonus_display(text, active)


func get_first_free_slot() -> Slot:
	for s in slots:
		if s.is_free():
			return s
	return null

func get_slots() -> Array[Slot]:
	return slots
