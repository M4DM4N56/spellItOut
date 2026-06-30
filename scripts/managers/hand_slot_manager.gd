extends Node2D
class_name Hand_Slot_Manager

@export var slot_scene: PackedScene
@export var rows: int = 4
@export var cols: int = 4
@export var cell_size: Vector2 = Vector2(48, 48) # used for spacing between slots

# true = centered around anchor
@export var center_grid: bool = true

var slots: Array[Slot] = []

@onready var anchor: Node2D = $HandAnchor

func _ready() -> void:
	rebuild_grid()

func rebuild_grid() -> void:
	# delete existing slots
	for s in slots:
		if is_instance_valid(s):
			s.queue_free()
	slots.clear()

	if slot_scene == null:
		push_error("Hand_Slot_Manager: slot_scene is not assigned!")
		return

	# compute optional centering offset
	var grid_size := Vector2((cols - 1) * cell_size.x, (rows - 1) * cell_size.y)
	var origin := anchor.global_position

	if center_grid:
		origin -= grid_size * 0.5

	# Build slots row-major (top-left to bottom-right)
	for r in range(rows):
		for c in range(cols):
			var slot := slot_scene.instantiate() as Slot
			add_child(slot)

			slot.global_position = origin + Vector2(c * cell_size.x, r * cell_size.y)

			# Ensure tiles can detect it
			if not slot.is_in_group("dropable"):
				slot.add_to_group("dropable")
			slot.add_to_group("hand_slot")

			slots.append(slot)


func capacity() -> int:
	return rows * cols


func get_slot(index: int) -> Slot:
	if index < 0 or index >= slots.size():
		return null
	return slots[index]


func get_first_free_slot() -> Slot:
	for s in slots:
		if s.is_free():
			return s
	return null


func get_all_free_slots() -> Array[Slot]:
	var free: Array[Slot] = []
	for s in slots:
		if s.is_free():
			free.append(s)
	return free
