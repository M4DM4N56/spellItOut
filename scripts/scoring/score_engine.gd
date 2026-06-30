extends Node
class_name Score_Engine

@export var word_length_bonus: Word_Length_Bonus_Config
@export var rules: Score_Rules_Config
@export var MAX_TRIGGERS: int = 64

enum EventType { ADD, MUL_SUM, RETRIGGER }

var _base_ctx: Dictionary = { }

# this is the third pass of this file and im exhausted
# wrote this and finally got to a point where im happy

# hardly any comments because i knew what i was doing at this point and its 
# honestly as clean as it could possibly get

class Trigger:
	var index: int
	var inst: Tile_Instance
	var retrigger_depth: int = 0

	func _init(p_index: int, p_inst: Tile_Instance, p_depth: int = 0) -> void:
		index = p_index
		inst = p_inst
		retrigger_depth = p_depth



class Op:
	var type: int
	var add_amount: int = 0
	var mul_amount: float = 1.0
	var retrigger_count: int = 0
	var source: String = ""
	var meta: Dictionary = {}
	var popup: String = ""

	func _init(p_type: int) -> void:
		type = p_type



func score_word(tile_insts_in_order: Array[Tile_Instance], word: String, run_state: Run_State = null, base_ctx: Dictionary = {}) -> Dictionary:
	var breakdown := Score_Breakdown.new()
	breakdown.reset(word)
	
	_base_ctx = base_ctx.duplicate(true)
	_base_ctx["word"] = word
	_base_ctx["word_len"] = word.length()

	# build loose trigger queue from tile instances
	# this is flexible, it will likely change with retriggers
	var triggers := _build_trigger_queue(tile_insts_in_order)

	var sum: int = 0
	var idx: int = 0
	var processed: int = 0
	var tile_count: int = tile_insts_in_order.size()
	
	# apply BEFORE_WORD 
	sum = _apply_before_word_passives(sum, word, tile_insts_in_order, run_state, breakdown)

	# apply AFTER_TILE and AFTER_SLOT
	while idx < triggers.size() and processed < MAX_TRIGGERS:
		var trig: Trigger = triggers[idx]
		processed += 1

		var ops := _collect_ops_for_trigger(trig, sum, word, tile_count, run_state)

		for op in ops:
			sum = _apply_op(sum, op, breakdown, triggers, idx, trig, true)

		idx += 1

	# apply AFTER_WORD
	sum = _apply_in_hand_after_word(sum, breakdown)
	sum = _apply_after_word_passives(sum, word, tile_insts_in_order, run_state, breakdown)
	
	breakdown.set_final(sum)
	_base_ctx.clear()
	return {"score": sum, "breakdown": breakdown}


func _build_trigger_queue(tile_insts: Array[Tile_Instance]) -> Array[Trigger]:
	var triggers: Array[Trigger] = []
	
	for i in range(tile_insts.size()):
		var inst := tile_insts[i]
		# idk why but i have to protect against this or the game can sometimes just set score to 0?????
		if inst == null:
			continue
		triggers.append(Trigger.new(i, inst))
		
	return triggers


# OP collection -------------------------------------------------------

func _apply_before_word_passives(sum: int, _word: String, tile_insts: Array[Tile_Instance], run_state: Run_State, breakdown: Score_Breakdown) -> int:
	if run_state == null or run_state.passives.is_empty():
		return sum

	var ctx := _make_ctx({
		"tile_count": tile_insts.size(),
		"tile_insts": tile_insts,
		"current_sum": sum,
		"hook": "before_word"
	})

	for rule in run_state.passives:
		if rule == null or rule.hook != Passive_Rule.Hook.BEFORE_WORD:
			continue

		var out_events := rule.apply(ctx)
		for ev_dict in out_events:
			if typeof(ev_dict) != TYPE_DICTIONARY:
				continue

			var op := _op_from_passive_dict(ev_dict, rule)
			if op == null:
				continue

			# anchor to equipped passive slot
			op.meta["anchor"] = "passive"
			op.meta["rule_id"] = rule.id
			op.meta["hook"] = "before_word"

			sum = _apply_op(sum, op, breakdown, null, -1, null, false)
			ctx["current_sum"] = sum

	return sum



func _collect_ops_for_trigger(trig: Trigger, current_sum: int, word: String, tile_count: int, run_state: Run_State) -> Array[Op]:
	var ops: Array[Op] = []

	if trig.inst == null or trig.inst.tile_data == null:
		return ops

	# TILE PHASE
	ops.append_array(_collect_tile_ops(trig, current_sum, word, tile_count, run_state))

	# SLOT PHASE
	ops.append_array(_collect_slot_ops(trig, current_sum, word, tile_count, run_state))

	return ops


func _collect_tile_ops(trig: Trigger, current_sum: int, word: String, tile_count: int, run_state: Run_State) -> Array[Op]:
	var ops: Array[Op] = []

	var inst := trig.inst
	var letter := inst.get_text().to_upper()

	# base score of tiles (just adding base)
	ops.append(_op_add(
		inst.get_score(),
		_tile_label(trig) + " base",
		{"hook": "after_tile", "anchor": "tile", "trigger_index": trig.index}
	))

	# letter rules (legacy)
	if rules != null and rules.letter_add.has(letter):
		ops.append(_op_add(
			int(rules.letter_add[letter]),
			_tile_label(trig) + " letter",
			{"hook": "after_tile", "anchor": "tile", "trigger_index": trig.index}
		))

	if rules != null and rules.letter_mul_sum.has(letter):
		ops.append(_op_mul(
			float(rules.letter_mul_sum[letter]),
			_tile_label(trig) + " letter",
			{"hook": "after_tile", "anchor": "tile", "trigger_index": trig.index}
		))

	# tag rules
	for tag in inst.get_tags():
		if rules != null and rules.tag_add.has(tag):
			ops.append(_op_add(
				int(rules.tag_add[tag]),
				_tile_label(trig) + " tag:" + tag,
				{"hook": "after_tile", "anchor": "tile", "trigger_index": trig.index}
			))

		if rules != null and rules.tag_mul_sum.has(tag):
			ops.append(_op_mul(
				float(rules.tag_mul_sum[tag]),
				_tile_label(trig) + " tag:" + tag,
				{"hook": "after_tile", "anchor": "tile", "trigger_index": trig.index}
			))

	# retriggers - only originals can retrigger
	if trig.retrigger_depth == 0:
		if rules != null and rules.letter_retrigger.has(letter):
			ops.append(_op_retrigger(
				int(rules.letter_retrigger[letter]),
				_tile_label(trig) + " effect",
				{"hook": "after_tile", "anchor": "tile", "trigger_index": trig.index}
			))

		for tag in inst.get_tags():
			if rules != null and rules.tag_retrigger.has(tag):
				ops.append(_op_retrigger(
					int(rules.tag_retrigger[tag]),
					_tile_label(trig) + " tag:" + tag,
					{"hook": "after_tile", "anchor": "tile", "trigger_index": trig.index}
				))

	# passives AFTER_TILE
	ops.append_array(_collect_passive_ops(Passive_Rule.Hook.AFTER_TILE, trig, current_sum, word, tile_count, run_state))

	return ops


func _collect_slot_ops(trig: Trigger, current_sum: int, word: String, tile_count: int, run_state: Run_State) -> Array[Op]:
	var ops: Array[Op] = []

	# dlot bonuses
	ops.append_array(_collect_slot_bonus_ops(trig, tile_count))

	# passives AFTER_SLOT
	ops.append_array(_collect_passive_ops(Passive_Rule.Hook.AFTER_SLOT, trig, current_sum, word, tile_count, run_state))

	return ops


func _collect_slot_bonus_ops(trig: Trigger, tile_count: int) -> Array[Op]:
	var ops: Array[Op] = []

	if word_length_bonus == null:
		return ops

	var rules_for_slot := word_length_bonus.get_rules_for_slot(trig.index, tile_count)
	for r in rules_for_slot:
		match r.rule_type:
			Bonus_Rule.RuleType.ADD:
				if r.add_amount != 0:
					ops.append(_op_add(
						int(r.add_amount),
						"Slot[" + str(trig.index) + "] bonus",
						{"hook": "after_slot", "anchor": "slot", "trigger_index": trig.index}
					))
			Bonus_Rule.RuleType.MUL_SUM:
				if r.mul_amount > 0.0 and r.mul_amount != 1.0:
					ops.append(_op_mul(
						float(r.mul_amount),
						"Slot[" + str(trig.index) + "] bonus",
						{"hook": "after_slot", "anchor": "slot", "trigger_index": trig.index}
					))

	return ops


func _collect_passive_ops(hook: int, trig: Trigger, current_sum: int, _word: String, tile_count: int, run_state: Run_State) -> Array[Op]:
	var ops: Array[Op] = []
	if run_state == null or run_state.passives.is_empty():
		return ops

	var ctx := _make_ctx({
		"tile_count": tile_count,
		"trigger_index": trig.index,
		"tile_inst": trig.inst,
		"current_sum": current_sum,
		"retrigger_depth": trig.retrigger_depth,
		"hook": _hook_name(hook)
	})

	for rule in run_state.passives:
		if rule == null or rule.hook != hook:
			continue

		var out_events := rule.apply(ctx)

		for ev_dict in out_events:
			if typeof(ev_dict) != TYPE_DICTIONARY:
				continue

			var op := _op_from_passive_dict(ev_dict, rule)
			if op == null:
				continue

			if op.type == EventType.RETRIGGER and trig.retrigger_depth > 0:
				continue

			# anchor passives above equipped slots
			op.meta["anchor"] = "passive"
			op.meta["rule_id"] = rule.id
			op.meta["hook"] = _hook_name(hook)

			ops.append(op)

	return ops


func _apply_after_word_passives(sum: int, _word: String, tile_insts: Array[Tile_Instance], run_state: Run_State, breakdown: Score_Breakdown) -> int:
	if run_state == null or run_state.passives.is_empty():
		return sum

	var ctx := _make_ctx({
		"tile_count": tile_insts.size(),
		"tile_insts": tile_insts,
		"current_sum": sum,
		"hook": "after_word"
	})

	for rule in run_state.passives:
		if rule == null or rule.hook != Passive_Rule.Hook.AFTER_WORD:
			continue

		var out_events := rule.apply(ctx)
		for ev_dict in out_events:
			if typeof(ev_dict) != TYPE_DICTIONARY:
				continue

			var op := _op_from_passive_dict(ev_dict, rule)
			if op == null:
				continue

			op.meta["anchor"] = "passive"
			op.meta["rule_id"] = rule.id
			op.meta["hook"] = "after_word"

			sum = _apply_op(sum, op, breakdown, null, -1, null, false)
			ctx["current_sum"] = sum

	return sum
	

func _apply_in_hand_after_word(sum: int, breakdown: Score_Breakdown) -> int:
	if rules == null or rules.in_hand_mul.is_empty():
		return sum

	var hand_slot_insts = _base_ctx.get("hand_slot_insts", [])
	if typeof(hand_slot_insts) != TYPE_ARRAY:
		return sum

	# iterate actual hand slot indices
	for i in range(hand_slot_insts.size()):
		var inst: Tile_Instance = hand_slot_insts[i]
		if inst == null:
			continue

		# IMPORTANT: don't rely on get_tags() (it may not include template tags)
		# Instead check tags by key, using has_tag().
		for tag in rules.in_hand_mul.keys():
			var t := str(tag).to_lower()
			if not inst.has_tag(t):
				continue

			var mul := float(rules.in_hand_mul[tag])
			if mul <= 0.0 or mul == 1.0:
				continue

			var op := _op_mul(
				mul,
				"Hand " + t,
				{
					"hook": "after_word",
					"anchor": "hand",
					"hand_index": i
				}
			)

			sum = _apply_op(sum, op, breakdown, null, -1, null, false)

	return sum


# apply + record OPs -------------------------------------------------------------

func _apply_op(sum: int, op: Op, breakdown: Score_Breakdown, triggers: Variant, insert_after_idx: int, trig: Trigger, allow_retrigger_insert: bool) -> int:
	var before := sum
	var after := sum
	var step := Score_Step.new()
	
	step.source = op.source
	step.meta = op.meta.duplicate()
	step.before = before

	match op.type:
		EventType.ADD:
			after = before + op.add_amount
			step.op = Score_Step.Op.ADD
			step.add_amount = op.add_amount
			step.popup = "+" + str(op.add_amount)

		EventType.MUL_SUM:
			after = _apply_mul(before, op.mul_amount) # always floor
			step.op = Score_Step.Op.MUL_SUM
			step.mul_amount = op.mul_amount
			step.popup = "x" + str(op.mul_amount)

		EventType.RETRIGGER:
			step.op = Score_Step.Op.RETRIGGER
			step.retrigger_count = op.retrigger_count
			step.popup = "again!" if op.retrigger_count <= 1 else ("again x" + str(op.retrigger_count))

			if not allow_retrigger_insert or triggers == null or trig == null or insert_after_idx < 0:
				# ignored safely
				step.after = before
				breakdown.add_step(step)
				return before

			# insert retriggers
			for _r in range(op.retrigger_count):
				if triggers.size() >= MAX_TRIGGERS:
					break
				triggers.insert(insert_after_idx + 1, Trigger.new(trig.index, trig.inst, trig.retrigger_depth + 1))

			# retrigger does not afect sum
			step.after = before
			breakdown.add_step(step)
			return before

	step.after = after
	breakdown.add_step(step)
	return after


# OP builders --------------------------------------------------------

func _op_add(amount: int, source: String, meta: Dictionary) -> Op:
	var op := Op.new(EventType.ADD)
	op.add_amount = max(0, int(amount)) if amount < 0 else int(amount)
	op.source = source
	op.meta = meta
	return op


func _op_mul(mul: float, source: String, meta: Dictionary) -> Op:
	var op := Op.new(EventType.MUL_SUM)
	op.mul_amount = float(mul)
	op.source = source
	op.meta = meta
	return op


func _op_retrigger(count: int, source: String, meta: Dictionary) -> Op:
	var op := Op.new(EventType.RETRIGGER)
	op.retrigger_count = max(0, int(count))
	op.source = source
	op.meta = meta
	return op


func _op_from_passive_dict(ev_dict: Dictionary, rule: Passive_Rule) -> Op:
	var kind := str(ev_dict.get("type", ""))
	var amount = ev_dict.get("amount", 0)

	var source := str(ev_dict.get("source", ""))
	if source == "":
		source = rule.display_name if rule.display_name != "" else rule.id

	match kind:
		"add":
			return _op_add(int(floor(float(amount))), source, {})
		"mul_sum":
			return _op_mul(float(amount), source, {})
		"retrigger":
			return _op_retrigger(int(floor(float(amount))), source, {})
		_:
			return null


func _hook_name(hook: int) -> String:
	match hook:
		Passive_Rule.Hook.BEFORE_WORD: return "before_word"
		Passive_Rule.Hook.AFTER_TILE: return "after_tile"
		Passive_Rule.Hook.AFTER_SLOT: return "after_slot"
		Passive_Rule.Hook.AFTER_WORD: return "after_word"
		_: return "unknown"


func _tile_label(trig: Trigger) -> String:
	var t := "?"
	if trig.inst != null:
		t = trig.inst.get_text()
	return "Tile[" + str(trig.index) + "](" + t + ")"


func _make_ctx(extra: Dictionary) -> Dictionary:
	# merge base ctx (stats) with per-hook fields
	# kind of messy but dont want to write this file for the fifth time so a bandage
	# solution will do
	var ctx := _base_ctx.duplicate(true)
	for k in extra.keys():
		ctx[k] = extra[k]
	return ctx


func _apply_mul(sum: int, mul: float) -> int:
	# round down always
	return int(floor(float(sum) * float(mul)))
