extends Resource
# tile data: an immutable tile template, a data type
class_name Tile_Data

# base tile attributes (A1 as default)
@export var text: String = "A" # tile text
@export var base_score: int = 1 # tile base score
@export var tags: Array[String] = [] # tags
