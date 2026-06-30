extends Area2D
class_name Slot

signal occupancy_changed

var current_tile: Tile = null

func is_free() -> bool:
	return current_tile == null

func attach_tile(tile: Tile) -> void:
	current_tile = tile
	tile.current_slot = self
	emit_signal("occupancy_changed")

func detach_tile() -> Tile:
	var t := current_tile
	if t != null:
		t.current_slot = null
	current_tile = null
	emit_signal("occupancy_changed")
	return t

# only succeeds if slot is free, returns true if placement happened
func place_tile(tile: Tile) -> bool:
	if tile == null:
		return false

	# already here, just snap
	if tile.current_slot == self:
		tile.animate_to(global_position)
		return true

	if not is_free():
		return false
		
	var from_slot: Slot = tile.current_slot
	
	# all tiles should be attached to a slot, this is just safety
	if from_slot != null:
		from_slot.detach_tile()
		
	attach_tile(tile)
	tile.animate_to(global_position)
	return true
