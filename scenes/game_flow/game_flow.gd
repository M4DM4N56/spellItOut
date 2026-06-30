extends Node
class_name Game_Flow

@export var threshold_config: Threshold_Config

@export var start_scene: PackedScene
@export var game_scene: PackedScene
@export var shop_scene: PackedScene

@export var default_deck: Deck_Config
@export var starting_hands: int = 4
@export var starting_discards: int = 3

# just for debugging, remember to set to false later
@export var debug_passives: Array[Upgrade_Data] = []
@export var debug_deck_effects: Array[Upgrade_Data] = []

@export var enable_debug_passives: bool = false
@export var enable_debug_deck_effects: bool = false

@export var print_deck_histogram_on_start: bool = true

var run_state: Run_State
var round_state: Round_State

var _pending_scene: PackedScene = null
var _scene_change_queued: bool = false

# filled with push_errs because im so paranoid of this thing breaking agian

func _ready() -> void:
	go_to_start()


func go_to_start() -> void:
	_reset_all_state()
	if start_scene == null:
		push_error("gameflow: start_scene not assigned")
		return
	_request_scene_change(start_scene)


func start_new_run() -> void:
	_reset_all_state()
	run_state.reset_to_defaults(default_deck)
	
	if enable_debug_passives:
		for u in debug_passives:
			if u == null:
				continue
			var uu := u.duplicate(true) as Upgrade_Data
			uu.apply_to_run(run_state)
	if enable_debug_deck_effects:
		for e in debug_deck_effects:
			if e == null:
				continue
			var ee := e.duplicate(true) as Upgrade_Data
			ee.apply_to_run(run_state)

	if print_deck_histogram_on_start:
		print(run_state.get_deck_histogram_text())
		
	_start_round()

	if game_scene == null:
		push_error("gameflow: game_scene not assigned")
		return
	_request_scene_change(game_scene)


# called by game when round beaten
func on_round_won() -> void:
	run_state.level += 1
	
	if shop_scene == null:
		push_error("gameflow: shop_scene not assigned (skipping shop)")
		_start_round()
		_request_scene_change(game_scene)
		return
		
	_request_scene_change(shop_scene)


func shop_done() -> void:
	_start_round()
	_request_scene_change(game_scene)


func on_round_lost() -> void:
	go_to_start()


func _reset_all_state() -> void:
	run_state = Run_State.new()
	round_state = Round_State.new()
	run_state.deck_config = default_deck


func _start_round() -> void:
	var threshold: int = threshold_config.threshold_for_level(run_state.level)
	round_state.start_round(starting_hands, starting_discards, threshold)


func _request_scene_change(scene: PackedScene) -> void:
	_pending_scene = scene
	if _scene_change_queued:
		return
	_scene_change_queued = true
	call_deferred("_apply_scene_change")


func _apply_scene_change() -> void:
	_scene_change_queued = false

	if _pending_scene == null:
		return

	var scene := _pending_scene
	_pending_scene = null

	# Debug: show what we think is happening
	print("gameflow: changing scene to:", scene.resource_path)

	var err := get_tree().change_scene_to_packed(scene)
	if err != OK:
		push_error("gameflow: change_scene failed with code: " + str(err))
