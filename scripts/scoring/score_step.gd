extends RefCounted
class_name Score_Step

enum Op { ADD, MUL_SUM, RETRIGGER }

var op: int = Op.ADD

# running sum state
var before: int = 0
var after: int = 0

# operation delta
var add_amount: int = 0
var mul_amount: float = 1.0
var retrigger_count: int = 0

# human-friendly reads for backtracking + popups
var source: String = ""
var popup: String = ""

# meta of step { hook, trigger_index, anchor, rule_id }
var meta: Dictionary = {}

func to_dict() -> Dictionary:
	# for replay controller + debugging
	var kind := "add"
	if op == Op.MUL_SUM:
		kind = "mul"
	elif op == Op.RETRIGGER:
		kind = "rtr"
		
	return {
		"kind": kind,
		"before": before,
		"after": after,
		"source": source,
		"popup": popup,
		"meta": meta,
	}
