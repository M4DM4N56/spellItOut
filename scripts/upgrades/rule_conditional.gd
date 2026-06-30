extends Passive_Rule
class_name Rule_Conditional

@export var conditions: Array[Passive_Condition] = []
@export var effects: Array[Passive_Effect] = []


func apply(ctx: Dictionary) -> Array:
	# conditions are AND-wise, not OR-wise
	for c in conditions:
		if c == null:
			continue
		if not c.is_met(ctx):
			return []
	
	var out: Array = []
	var name: String
	
	if display_name != "":
		name = display_name
	else:
		name = ""
	
	for e in effects:
		if e == null:
			continue
		var ev := e.make_event(ctx, id, name)
		if typeof(ev) == TYPE_DICTIONARY and ev.has("type"):
			out.append(ev)
	
	return out
