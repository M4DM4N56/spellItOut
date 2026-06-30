extends Node2D
class_name Tile_Manager

@export var tile_scene: PackedScene
var active_tiles: Array[Tile] = []

func spawn_tile(tile_instance: Tile_Instance, position: Vector2) -> Tile:
	if tile_scene == null:
		push_error("Tile_Manager: tile_scene is not assigned!")
		return null

	var tile := tile_scene.instantiate() as Tile
	tile.tile_instance = tile_instance
	add_child(tile)

	# Set position after adding, so any Node/Control ordering behaves predictably
	tile.global_position = position

	tile.update_visuals()
	active_tiles.append(tile)
	return tile

func spawn_tile_into_slot(tile_instance: Tile_Instance, slot: Slot) -> Tile:
	var tile := spawn_tile(tile_instance, slot.global_position)
	if tile == null:
		return null

	# Always use the authoritative slot entrypoint
	slot.place_tile(tile)
	return tile
