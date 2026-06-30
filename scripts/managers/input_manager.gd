extends Node

signal submit_requested

var selected_tile: Tile = null
var hand_slots: Hand_Slot_Manager = null
var score_slots: Score_Slot_Manager = null

# when true, all player interaction should be blocked (used during score pop ups rn)
var input_locked: bool = false


func configure(p_hand: Hand_Slot_Manager, p_score: Score_Slot_Manager) -> void:
	hand_slots = p_hand
	score_slots = p_score


func lock_input() -> void:
	input_locked = true


func unlock_input() -> void:
	input_locked = false


func is_locked() -> bool:
	return input_locked


# send tile to first free opposite zone
func quick_move(tile: Tile) -> void:
	if tile == null or input_locked:
		return

	var dest: Slot = null

	# check which slot type the tile originates from, set destination to first available tile in opposite type
	if tile.current_slot != null and tile.current_slot.is_in_group("hand_slot"):
		dest = score_slots.get_first_free_slot()
	elif tile.current_slot != null and tile.current_slot.is_in_group("score_slot"):
		dest = hand_slots.get_first_free_slot()
	else:
		dest = hand_slots.get_first_free_slot()

	if dest == null:
		return

	dest.place_tile(tile)


func try_play_letter(letter: String) -> bool:
	if input_locked or hand_slots == null or score_slots == null:
		return false
		
	var dest := score_slots.get_first_free_slot()
	if dest == null:
		return false
		
	letter = letter.to_upper()
	
	for s in hand_slots.slots:
		if s.current_tile == null:
			continue
			
		var t := s.current_tile
		if t.tile_instance == null:
			continue
		
		var txt := t.tile_instance.get_text().to_upper()
		
		if txt == letter:
			return dest.place_tile(t)
			
	return false


func return_rightmost_scoring_to_hand() -> void:
	if input_locked or hand_slots == null or score_slots == null:
		return
	
	# set destination as the first available hand slot
	var dest := hand_slots.get_first_free_slot()
	if dest == null:
		return
		
	var scoring := score_slots.get_slots()
	# iterate backwards, starting from the end of the scoring row
	for i in range(scoring.size() -1, -1, -1):
		var s := scoring[i]
		# if there is a tile, move it and break the loop
		if s.current_tile != null:
			dest.place_tile(s.current_tile)
			return
			

func return_all_scoring_to_hand() -> void:
	if input_locked or hand_slots == null or score_slots == null:
		return
		
	for s in score_slots.get_slots():
		if s.current_tile == null:
			continue
		# set destination to first available hand slot, move tile there
		var dest := hand_slots.get_first_free_slot()
		if dest == null:
			return
			
		dest.place_tile(s.current_tile)


func _unhandled_input(event: InputEvent) -> void:
	
	if input_locked:
		return
	
	# TODO: multi-letter tiles are not compatible with the current system. work this out when we get there
	# handles a-z typing anywhere
	if event is InputEventKey and event.pressed and not event.echo:
		var k = event.keycode
		
		# submit word
		if event.is_action_pressed("submit_word"):
			emit_signal("submit_requested")
			return

		# return tiles
		if event.is_action_pressed("return_all"):
			return_all_scoring_to_hand()
			return

		# backspace
		if event.is_action_pressed("return_one"):
			return_rightmost_scoring_to_hand()
			return
		
		if k >= KEY_A and k <= KEY_Z:
			var letter := char(k)
			try_play_letter(letter)
		
		
