extends Node
class_name Stats_Tracker

# external references
var hand_slots: Hand_Slot_Manager
var score_slots: Score_Slot_Manager
var run: Run_State
var round: Round_State

var _hand_letter_counts: Dictionary = {}
var _hand_tag_counts: Dictionary = {}
var _scoring_letter_counts: Dictionary = {}
var _scoring_tag_counts: Dictionary = {}

var _recompute_queued: bool = false

func configure(
	p_hand: Hand_Slot_Manager, 
	p_score: Score_Slot_Manager, 
	p_run: Run_State, 
	p_round: Round_State
) -> void:
	hand_slots = p_hand
	score_slots = p_score
	run = p_run
	round = p_round

	_connect_slot_signals()
	_recompute_all_now()


func _connect_slot_signals() -> void:
	if hand_slots != null:
		for s in hand_slots.slots:
			if not s.occupancy_changed.is_connected(_on_board_changed):
				s.occupancy_changed.connect(_on_board_changed)
	
	if score_slots != null:
		for s in score_slots.slots:
			if not s.occupancy_changed.is_connected(_on_board_changed):
				s.occupancy_changed.connect(_on_board_changed)


func _on_board_changed() -> void:
	# avoids recomputing everything at every possible moment
	if _recompute_queued:
		return
		
	_recompute_queued = true
	call_deferred("_recompute_all_now")


func _recompute_all_now() -> void:
	_recompute_queued = false
	_hand_letter_counts = _count_letters_in_slots(hand_slots.slots)
	_hand_tag_counts = _count_tags_in_slots(hand_slots.slots)
	_scoring_letter_counts = _count_letters_in_slots(score_slots.get_slots())
	_scoring_tag_counts = _count_tags_in_slots(score_slots.get_slots())


# honestly pretty self-explanatory
func _count_letters_in_slots(slots: Array) -> Dictionary:
	var d: Dictionary = {}
	for s in slots:
		if s == null or s.current_tile == null:
			continue
		var inst = s.current_tile.tile_instance
		if inst == null:
			continue
		var txt = inst.get_text().to_upper()
		d[txt] = int(d.get(txt, 0)) + 1
	return d


func _count_tags_in_slots(slots: Array) -> Dictionary:
	var d: Dictionary = {}
	for s in slots:
		if s == null or s.current_tile == null:
			continue
		var inst = s.current_tile.tile_instance
		if inst == null:
			continue
		for tag in inst.get_tags():
			var t := str(tag).to_lower()
			d[t] = int(d.get(t, 0)) + 1
	return d
	


# cumulative run/round stats -----------------------------------------

func record_word_submitted(word: String, scoring_insts: Array[Tile_Instance]) -> void:
	if run == null or round == null:
		return

	# word histories stored in their scripts
	run.run_words.append(word)
	round.round_words.append(word)

	# played counts
	_increment_letter_counts(round.round_play_letter_counts, scoring_insts)
	_increment_letter_counts(run.run_play_letter_counts, scoring_insts)
	_increment_tag_counts(round.round_play_tag_counts, scoring_insts)
	_increment_tag_counts(run.run_play_tag_counts, scoring_insts)
	
	for i in range(word.length()):
		var ch := word.substr(i, 1)
		run.run_vowels_played_total += run.count_vowels_in_text(ch)
		run.run_consonants_played_total += run.count_consonants_in_text(ch)


func record_tiles_discarded(scoring_insts: Array[Tile_Instance]) -> void:
	if run == null or round == null:
		return

	_increment_letter_counts(round.round_discard_letter_counts, scoring_insts)
	_increment_letter_counts(run.run_discard_letter_counts, scoring_insts)
	_increment_tag_counts(round.round_discard_tag_counts, scoring_insts)
	_increment_tag_counts(run.run_discard_tag_counts, scoring_insts)


func _increment_letter_counts(target: Dictionary, insts: Array[Tile_Instance]) -> void:
	for inst in insts:
		if inst == null:
			continue
		var l := inst.get_text().to_upper()
		target[l] = int(target.get(l, 0)) + 1


func _increment_tag_counts(target: Dictionary, insts: Array[Tile_Instance]) -> void:
	for inst in insts:
		if inst == null:
			continue
		for tag in inst.get_tags():
			var t := str(tag).to_lower()
			target[t] = int(target.get(t, 0)) + 1


# snapshot generation --------------------------------------------------------------

func make_snapshot(word: String, scoring_insts: Array[Tile_Instance]) -> Stats_Snapshot:
	# ensure live counts are current
	_recompute_all_now()

	var snap := Stats_Snapshot.new()
	snap.word = word
	snap.word_len = word.length()

	# current board state counts
	snap.deck_tag_counts = _count_deck_tags(run)
	
	snap.hand_letter_counts = _hand_letter_counts.duplicate(true)
	snap.hand_tag_counts = _hand_tag_counts.duplicate(true)
	snap.scoring_letter_counts = _scoring_letter_counts.duplicate(true)
	snap.scoring_tag_counts = _scoring_tag_counts.duplicate(true)

	# word counts
	snap.word_letter_counts = _count_letters_in_insts(scoring_insts)
	snap.word_tag_counts = _count_tags_in_insts(scoring_insts)

	# round/run numbers
	snap.hands_left = round.hands_left
	snap.discards_left = round.discards_left
	snap.discards_used_round = round.starting_discards - round.discards_left  
	snap.deck_size_total = run.get_deck_size_total()

	# historical words
	snap.round_words = round.round_words.duplicate()
	snap.run_words = run.run_words.duplicate()

	# cumulative counts
	snap.round_play_letter_counts = round.round_play_letter_counts.duplicate(true)
	snap.run_play_letter_counts = run.run_play_letter_counts.duplicate(true)
	snap.round_discard_letter_counts = round.round_discard_letter_counts.duplicate(true)
	snap.run_discard_letter_counts = run.run_discard_letter_counts.duplicate(true)

	snap.round_play_tag_counts = round.round_play_tag_counts.duplicate(true)
	snap.run_play_tag_counts = run.run_play_tag_counts.duplicate(true)
	snap.round_discard_tag_counts = round.round_discard_tag_counts.duplicate(true)
	snap.run_discard_tag_counts = run.run_discard_tag_counts.duplicate(true)
	
	snap.hands_used_round = round.starting_hands - round.hands_left
	snap.discards_used_round = round.starting_discards - round.discards_left

	snap.run_hands_used_total = run.run_hands_used_total
	snap.run_discards_used_total = run.run_discards_used_total
	snap.run_hands_unused_total = run.run_hands_unused_total
	snap.run_discards_unused_total = run.run_discards_unused_total
	snap.run_vowels_played_total = run.run_vowels_played_total
	snap.run_consonants_played_total = run.run_consonants_played_total
	
	snap.all_letters_are_vowels = run.all_letters_are_vowels()

	var v := 0
	var c := 0

	for i in range(word.length()):
		var ch := word.substr(i, 1)
		if snap.text_is_vowel(ch):
			v += 1
		elif snap.text_is_consonant(ch):
			c += 1

	snap.word_vowel_count = v
	snap.word_consonant_count = c

	return snap


func _count_letters_in_insts(insts: Array[Tile_Instance]) -> Dictionary:
	var d: Dictionary = {}
	for inst in insts:
		if inst == null:
			continue
		var txt := inst.get_text().to_upper()
		d[txt] = int(d.get(txt, 0)) + 1
	return d


func _count_tags_in_insts(insts: Array[Tile_Instance]) -> Dictionary:
	var d: Dictionary = {}
	for inst in insts:
		if inst == null:
			continue
		for tag in inst.get_tags():
			var t := str(tag).to_lower()
			d[t] = int(d.get(t, 0)) + 1
	return d
	

func _count_deck_tags(p_run: Run_State) -> Dictionary:
	var d: Dictionary = {}
	if p_run == null or p_run.deck_config == null:
		return d

	for e in p_run.deck_config.entries:
		if e == null:
			continue
		var cnt := int(e.count)
		if "entry_tags" in e and e.entry_tags != null:
			for tag in e.entry_tags:
				var t := str(tag).to_lower()
				d[t] = int(d.get(t, 0)) + cnt
	return d
