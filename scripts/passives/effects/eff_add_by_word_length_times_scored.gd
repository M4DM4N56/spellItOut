extends Passive_Effect
class_name Eff_Add_By_Word_Length_Times_Scored

@export var per: int = 1


func make_event(ctx: Dictionary, rule_id: String, display_name: String) -> Dictionary:
	var stats: Stats_Snapshot = ctx.get("stats")
	if stats == null:
		return {}

	var target_len := stats.word_len
	var words: Array[String] = stats.run_words

	var count := 1
	for w in words:
		if w.length() == target_len:
			count += 1

	if count <= 0:
		return {}

	return {
		"type": "add",
		"amount": per * count,
		"source": (display_name if display_name != "" else rule_id),
		"rule_id": rule_id
	}
