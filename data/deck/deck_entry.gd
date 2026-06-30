extends Resource
class_name Deck_Entry

# the default deck entry. (basic A1 tile, 1 occurance)
@export var tile_data: Tile_Data
@export var count: int = 1

# tags applied for this run to all instances created from this entry
# not applied to tile_data itself to preserve tile_data template-ness
@export var entry_tags: Array[String] = []
