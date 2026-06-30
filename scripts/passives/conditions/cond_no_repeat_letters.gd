extends Passive_Condition
class_name Cond_Word_Has_No_Repeated_Letters

func is_met(ctx: Dictionary) -> bool:
	var word := str(ctx.get("word", "")).to_upper()
	if word == "":
		return false

	var seen: Dictionary = {}

	for i in range(word.length()):
		var ch := word.substr(i, 1)
		if ch < "A" or ch > "Z":
			continue

		if seen.has(ch):
			return false
		seen[ch] = true

	return true
