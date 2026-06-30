extends Resource
class_name Word_Length_Bonus_Config


@export var rounding: Rounding = Rounding.FLOOR
# from the bonus rule resource, create an array of them
@export var rules: Array[Bonus_Rule] = []


# rounding rule for multipliers
enum Rounding {FLOOR, ROUND, CEIL}


func get_rules_for_slot(index: int, tile_count: int) -> Array[Bonus_Rule]:
	var out: Array[Bonus_Rule] = []

	for r in rules:
		if tile_count >= r.min_tiles and index >= r.start_index and index <= r.end_index:
			out.append(r)
	
	return out


func get_display_for_slot(index: int) -> String:
	for r in rules:
		if index >= r.start_index and index <= r.end_index and r.display_text != "":
			return r.display_text
	return ""
