extends Node2D

@onready var deck_manager: Deck_Manager = $DeckManager
@onready var tile_manager: Tile_Manager = $TileManager
@onready var hand_slot_manager: Hand_Slot_Manager = $HandSlotManager
@onready var score_slot_manager: Score_Slot_Manager = $ScoreSlotManager
@onready var score_engine: Score_Engine = $ScoreEngine

@onready var score_label: Label = $UI/ScoreLabel
@onready var info_label: Label = $UI/InfoLabel

@onready var submit_button: Button = $UI/HUD/SubmitButton
@onready var discard_button: Button = $UI/HUD/DiscardButton
@onready var return_all_button: Button = $UI/HUD/ReturnAllButton

@onready var equipped_panel: Equipped_Passives_Panel = $UI/EquippedPanel/EquippedPassivesPanel

@onready var replay : Score_Replay_Controller = $UI/ScoreReplayController
@onready var stats: Stats_Tracker = $StatsTracker

# draw up to this many tiles (usually = hand capacity, but can be less? well see)
@export var draw_count: int = 16

@export var min_word_length: int = 5
@export var max_discard_tiles: int = 5

# this file has become a godfile and i know it needs a huge refactor
# i just pray the technical debt doesnt catch up to me before deliverable 3

# state references from gameflow
var run: Run_State
var round: Round_State

# safety variable to stop auto loss on deck making
var initializing_round: bool = true

# prevents overwriting end-of-round messages
var round_over: bool = false

var _is_replaying: bool = false


func _ready():
	# pull state from gameflow
	initializing_round = true
	run = GameFlow.run_state
	round = GameFlow.round_state
	
	if run == null or round == null:
		push_error("game.gd: gameflow didnt provide run/round states")
		return
		
	# configure click controller with appropriate slot managers
	InputManager.configure(hand_slot_manager, score_slot_manager)
	stats.configure(hand_slot_manager, score_slot_manager, run, round)
	
	# connect the signals if not already connected
	# if statement blocks double-connections
	if not InputManager.submit_requested.is_connected(_on_submit_pressed):
		InputManager.submit_requested.connect(_on_submit_pressed)
		
	# start round deck from runstate composition
	deck_manager.start_round_from_run(run)
	
	equipped_panel.refresh_from_run(run)
	connect_slot_signals()
	draw_starting_hand()
	
	var ctx := _make_event_ctx("", [], {"event": "round_start"})
	_notify_passives("on_round_start", ctx)
	
	initializing_round = false
	update_hud()



# UI---------------------------------------------------------------
func set_info(message: String, is_error: bool = false) -> void:
	info_label.text = message

	if is_error:
		info_label.modulate = Color(1.0, 0.40, 0.40, 0.7)  # soft red
	else:
		info_label.modulate = Color(1, 1, 1, 0.8)


func set_info_if_active(message: String, is_error: bool = false) -> void:
	if round_over:
		return
	set_info(message, is_error)
	

func end_round_message(message: String, is_error: bool) -> void:
	round_over = true
	set_info(message, is_error)
	submit_button.disabled = true
	discard_button.disabled = true



# signals -------------------------------------------------------	

func connect_slot_signals() -> void:
	for s in hand_slot_manager.slots:
		s.occupancy_changed.connect(update_hud)
	for s in score_slot_manager.get_slots():
		s.occupancy_changed.connect(update_hud)



# drawing/refilling -------------------------------------------------------	

func draw_starting_hand() -> void:
	# make sure grid exists
	if hand_slot_manager.slots.size() == 0:
		hand_slot_manager.rebuild_grid()

	var free_slots := hand_slot_manager.get_all_free_slots()

	# draw at most: draw_count or free slots
	var n : int = min(draw_count, free_slots.size())

	for i in range(n):
		var tile_instance : Tile_Instance = deck_manager.draw_one()
		if tile_instance == null:
			return
		tile_manager.spawn_tile_into_slot(tile_instance, free_slots[i])


func refill_hand_to_capacity():
	# fill every empty hand slot from the deck
	var free_slots: Array[Slot] = hand_slot_manager.get_all_free_slots()

	for slot in free_slots:
		var tile_instance : Tile_Instance = deck_manager.draw_one()
		if tile_instance == null:
			return
		tile_manager.spawn_tile_into_slot(tile_instance, slot)



func _on_return_all_pressed() -> void:
	if round_over or _is_replaying or InputManager.is_locked():
		return
	
	var scoring_slots := score_slot_manager.get_slots()
	var hand_free_slots := hand_slot_manager.get_all_free_slots()
	
	var hand_i : int = 0
	
	for s in scoring_slots:
		if s.current_tile == null:
			continue
		if hand_i >= hand_free_slots.size():
			break
			
		var tile := s.current_tile
		var dest := hand_free_slots[hand_i]
		hand_i += 1
		
		s.detach_tile()
		dest.place_tile(tile)
	
	update_hud()


# scoring row helpers -------------------------------------------------------	

func get_scoring_tiles_in_order() -> Array[Tile]:
	var tiles: Array[Tile] = []
	for s in score_slot_manager.get_slots():
		if s.current_tile != null:
			tiles.append(s.current_tile)
	return tiles
	

func get_scoring_tile_instances_in_order() -> Array[Tile_Instance]:
	var insts: Array[Tile_Instance] = []
	for s in score_slot_manager.get_slots():
		if s.current_tile != null and s.current_tile.tile_instance != null:
			insts.append(s.current_tile.tile_instance)
	return insts


func build_word_from_tiles(tiles: Array[Tile]) -> String:
	var word := ""
	for t in tiles:
		word += t.tile_instance.get_text()
	return word


func consume_tiles_from_scoring_row(tiles: Array[Tile]) -> void:
	# removes tile nodes from the scene + clears their slots
	for t in tiles:
		if t == null:
			continue

		var slot := t.current_slot
		if slot != null:
			slot.detach_tile()

		if t.tile_instance != null:
			deck_manager.discard(t.tile_instance)
		t.queue_free()


func scoring_has_gaps() -> bool:
	var found_empty := false
	for s in score_slot_manager.get_slots():
		if s.current_tile == null:
			found_empty = true
		elif found_empty:
			return true
	return false
	


# popup helpers -------------------------------------------------------

func get_popup_world_position(step: Dictionary) -> Vector2:
	var meta = step.get("meta", {})
	if typeof(meta) != TYPE_DICTIONARY:
		return get_global_transform_with_canvas().origin

	var anchor := str(meta.get("anchor", ""))

	match anchor:
		"passive":
			var rule_id := str(meta.get("rule_id", ""))
			return equipped_panel.get_position_for_rule_id(run, rule_id)

		"tile":
			var idx := int(meta.get("trigger_index", -1))
			var slots := score_slot_manager.get_slots()
			var s := slots[idx]
			
			return s.current_tile.global_position
			
		"slot":
			var idx := int(meta.get("trigger_index", -1))
			var slots := score_slot_manager.get_slots()
			var s := slots[idx]
			
			return s.get_global_transform_with_canvas().origin 
			
		"hand":
			var i := int(meta.get("hand_index", -1))
			if i >= 0 and i < hand_slot_manager.slots.size():
				var hs := hand_slot_manager.slots[i]
				if hs != null and hs.current_tile != null:
					return hs.current_tile.get_global_transform_with_canvas().origin
				if hs != null:
					return hs.get_global_transform_with_canvas().origin
			return equipped_panel.get_global_transform_with_canvas().origin
		
		_:
			return get_global_transform_with_canvas().origin



# passive slot helpers -----------------------------------------------------------
func remove_passive_slot(index: int) -> void:
	var r := run.remove_passive_at(index)
	if r == null:
		return

	# allow upgrade to appear again if it was non-repeatable
	if r.origin_upgrade_id != "":
		run.forget_upgrade(r.origin_upgrade_id)

	equipped_panel.refresh_from_run(run)



# score event helpers -------------------------------------------------------
func _make_event_ctx(word: String, insts: Array[Tile_Instance], extra: Dictionary = {}) -> Dictionary:
	# create snapshot for this moment
	var snap := stats.make_snapshot(word, insts)
	var ctx := {"stats": snap, "word": word, "word_len": word.length(), "run_state": run}
	for k in extra.keys():
		ctx[k] = extra[k]
	return ctx


func _notify_passives(method_name: String, ctx: Dictionary, won: bool = false) -> void:
	if run == null or run.passives.is_empty():
		return

	for rule in run.passives:
		if rule == null:
			continue

		# only call if method exists in that rule scritp
		if rule.has_method(method_name):
			if method_name == "on_round_end":
				rule.call(method_name, ctx, won)
			else:
				rule.call(method_name, ctx)



# lose condition helper -------------------------------------------------------	
func count_tiles_in_hand() -> int:
	var c := 0
	for s in hand_slot_manager.slots:
		if s.current_tile != null:
			c += 1
	return c


func count_tiles_in_scoring() -> int:
	var c := 0
	for s in score_slot_manager.get_slots():
		if s.current_tile != null:
			c += 1
	return c



# round end detection -------------------------------------------------------	
func check_round_end_conditions() -> void:
	if round_over or initializing_round:
		return
		
	# WIN: threshold passed
	if round.score >= round.threshold:
		end_round_message("You pass the round!!", false)
		run.add_unused_from_round(round)
		var ctx_end := _make_event_ctx("", [], {"event": "round_end"})
		_notify_passives("on_round_end", ctx_end, true)
		GameFlow.on_round_won()
		return
		
	# LOSE: threshold failed
	if round.hands_left <= 0 and round.score < round.threshold:
		end_round_message("Out of hands. You lose!", true)
		run.add_unused_from_round(round)
		var ctx_end := _make_event_ctx("", [], {"event": "round_end"})
		_notify_passives("on_round_end", ctx_end, false)
		GameFlow.on_round_lost()
		return
	
	# LOSE: no more tiles
	if deck_manager.draw_pile.size() == 0 and count_tiles_in_hand() == 0 and count_tiles_in_scoring() == 0:
		end_round_message("No tiles to play. You lose!", true)
		run.add_unused_from_round(round)
		var ctx_end := _make_event_ctx("", [], {"event": "round_end"})
		_notify_passives("on_round_end", ctx_end, false)
		GameFlow.on_round_lost()
		return


func _on_submit_pressed() -> void:
	# ignore if round is over
	if round_over or _is_replaying:
		return

	var tiles := get_scoring_tiles_in_order()
	var word := build_word_from_tiles(tiles)
		
	if tiles.is_empty() or word.length() < min_word_length:
		update_hud()
		return

	if not WordManager.is_valid(word):
		set_info("invalid", true)
		return
		
	round.hands_left -= 1
	run.run_hands_used_total += 1

	# score it
	var insts := get_scoring_tile_instances_in_order()
	var hand_slot_insts: Array[Tile_Instance] = []
	hand_slot_insts.resize(hand_slot_manager.slots.size())

	for i in range(hand_slot_manager.slots.size()):
		var s := hand_slot_manager.slots[i]
		if s != null and s.current_tile != null:
			hand_slot_insts[i] = s.current_tile.tile_instance
		else:
			hand_slot_insts[i] = null

	var snap := stats.make_snapshot(word, insts)

	var base_ctx := {
		"stats": snap,
		"hand_slot_insts": hand_slot_insts,
		"score_slot_capacity": score_slot_manager.get_slots().size()
	}

	var result := score_engine.score_word(insts, word, run, base_ctx)

	var word_score: int = result["score"]
	var breakdown: Score_Breakdown = result["breakdown"]
	
	# notify events of submission right after word scoring
	var ctx_submit := _make_event_ctx(word, insts, {
		"event": "word_submitted",
		"word_score": word_score
	})
	_notify_passives("on_word_submitted", ctx_submit)
	
	# lock + replay -------------
	_is_replaying = true
	InputManager.lock_input()
	_disable_action_buttons(true)
	
	await replay.play(breakdown, self)
	
	# commit results -------------
	_disable_action_buttons(false)
	_is_replaying = false
	InputManager.unlock_input()
	stats.record_word_submitted(word, insts)
	
	# audit log
	round.score += word_score
	print(breakdown.print_calculation())
	# consume tiles + refill
	consume_tiles_from_scoring_row(tiles)
	refill_hand_to_capacity()
	
	
	update_hud()

	print("SUBMIT:", word, " +", word_score, " total:", round.score, " hands_left:", round.hands_left)
	# if the update triggers win/lose, dont update info label
	if round_over:
		return


func _on_discard_pressed() -> void:
	# ignore if player has won/lost, or if doing score replay
	if round_over or _is_replaying or InputManager.is_locked():
		return
	
	var tiles := get_scoring_tiles_in_order()
	var insts := get_scoring_tile_instances_in_order()
	
	stats.record_tiles_discarded(insts)
	consume_tiles_from_scoring_row(tiles)
	refill_hand_to_capacity()

	round.discards_left -= 1
	run.run_discards_used_total += 1
	
	var ctx_discard := _make_event_ctx("", insts, {
		"event": "tiles_discarded",
		"discard_count": insts.size(),
		"discard_insts": insts,
		"deck_manager": deck_manager,
	})
	_notify_passives("on_tiles_discarded", ctx_discard)

	update_hud()



# hud -------------------------------------------------------------------

func _disable_action_buttons(disabled: bool) -> void:
	submit_button.disabled = disabled
	discard_button.disabled = disabled
	return_all_button.disabled = disabled


func update_hud() -> void:
	
	submit_button.set_remaining(round.hands_left, "Remaining")
	discard_button.set_remaining(round.discards_left, "Remaining")
	
	var tile_count = get_scoring_tiles_in_order().size()
	score_label.text = str(round.score) + "/" + str(round.threshold)
	score_slot_manager.update_bonus_labels(tile_count, ScoreEngine.word_length_bonus)


	# check scoring row for button enable rules
	var tiles := get_scoring_tiles_in_order()
	var scoring_empty := tiles.is_empty()
	var word := build_word_from_tiles(tiles)
	var word_len := word.length()
	var has_gap := scoring_has_gaps()

	
	var submit_enabled := true
	var discard_enabled := true
	
	# submit enabled?
	if round.hands_left <= 0 or scoring_empty or word_len < min_word_length or has_gap:
		submit_enabled = false

	# discard enabled?
	if round.discards_left <= 0 or scoring_empty or tiles.size() > max_discard_tiles:
		discard_enabled = false
	
	var locked := round_over or _is_replaying or InputManager.is_locked()
	submit_button.disabled = locked or not submit_enabled
	discard_button.disabled = locked or not discard_enabled
	return_all_button.disabled = locked or (tile_count == 0)


	# check win/lose after state updates
	check_round_end_conditions()

	# if round end UI is locked
	if round_over:
		return

	var status := ""
	if not scoring_empty and submit_enabled:
		if WordManager.is_valid(word):
			status = "valid"
		else:
			status = "invalid"
	
	set_info_if_active(status, false)
