extends Node2D
class_name Equipped_Passives_Panel

@export var slot_scene: PackedScene

@onready var positions_root: Node = $Positions
@onready var slots_root: Node2D = $Slots

var _slots: Array[Equipped_Passive_Slot] = []

func _ready() -> void:
	_spawn_slots()

func _spawn_slots() -> void:
	# clear old slots
	for s in _slots:
		if is_instance_valid(s):
			s.queue_free()
	_slots.clear()

	var pos_nodes := positions_root.get_children()

	for i in range(6):
		var marker := pos_nodes[i] as Node2D
		var slot := slot_scene.instantiate() as Equipped_Passive_Slot
		slots_root.add_child(slot)
		slot.global_position = marker.global_position
		slot.slot_index = i
		
		if not slot.remove_requested.is_connected(_on_remove_requested):
			slot.remove_requested.connect(_on_remove_requested)
			
		_slots.append(slot)


func refresh_from_run(run: Run_State) -> void:
	if run == null:
		_clear_all()
		return

	# ensure slots exist (in case called before _ready)
	if _slots.size() == 0:
		_spawn_slots()

	for i in range(_slots.size()):
		var ui_slot := _slots[i]
		if ui_slot == null:
			continue

		if i < run.passives.size() and run.passives[i] != null:
			ui_slot.set_rule(run.passives[i])
		else:
			ui_slot.clear_rule()


func _clear_all() -> void:
	for s in _slots:
		if s != null:
			s.clear_rule()


# let score engine + breakdown point to a slot position by index
func get_slot_global_position(index: int) -> Vector2:
	if index < 0 or index >= _slots.size() or _slots[index] == null:
		return global_position
	return _slots[index].global_position


func get_position_for_rule_id(run: Run_State, rule_id: String) -> Vector2:
	if run == null or rule_id == "":
		return get_global_transform_with_canvas().origin

	for i in range(min(run.passives.size(), _slots.size())):
		var r := run.passives[i]
		if r != null and r.id == rule_id:
			var slot := _slots[i]
			if slot != null:
				return slot.get_global_transform_with_canvas().origin

	return get_global_transform_with_canvas().origin
	
	
func _on_remove_requested(index: int) -> void:
	if GameFlow == null or GameFlow.run_state == null:
		return

	var run = GameFlow.run_state

	var removed: Passive_Rule = run.remove_passive_at(index)
	if removed == null:
		return

	if removed.origin_upgrade_id != "":
		run.forget_upgrade(removed.origin_upgrade_id)

	refresh_from_run(run)
