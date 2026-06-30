extends Resource
class_name Tile_Instance

@export var tile_data: Tile_Data

# tile_data = template/datatype of tile
# tile_instance is a single, mutable tile

# runtime modifiers
var bonus_score: int = 0
var multiplier: float = 1.0
var overridden_text: String = ""
var instance_tags: Array[String] = [] # tags added to tiles mid-run

# -------- EFFECTIVE VALUES -------- #

# if tile letter is overridden, use new letter it
func get_text() -> String:
	if overridden_text != "":
		return overridden_text
	return tile_data.text

# if tile score is modified, use modifications 
func get_score() -> int:
	return int((tile_data.base_score + bonus_score) * multiplier)



func get_tags() -> Array[String]:
	var out: Array[String] = []
	
	# base template tags
	if tile_data != null:
		for t in tile_data.tags:
			if not out.has(t):
				out.append(t)
	
	# runtime tags (upgrades and such)
	for t in instance_tags:
		if not out.has(t):
			out.append(t)
	
	return out



func has_tag(tag: String) -> bool:
	tag = tag.to_lower()
	for t in get_tags():
		if t.to_lower() == tag:
			return true
	return false


func remove_tag(tag: String) -> void:
	instance_tags.erase(tag)
