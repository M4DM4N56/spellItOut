extends Node
class_name Deck_Manager

@export var deck_config: Deck_Config

var draw_pile: Array[Tile_Instance] = []
var discard_pile: Array[Tile_Instance] = []


func start_round_from_run(run: Run_State) -> void:
	if run == null or run.deck_config == null:
		push_error("deck_manager: run_state or run_state.deck_config is null")
		draw_pile.clear()
		discard_pile.clear()
		return

	deck_config = run.deck_config
	_build_draw_pile_from_config()
	discard_pile.clear()

	print("loaded deck tiles: ", draw_pile.size())
	
	#for i in draw_pile.size():
		#print(draw_pile[i].get_text())


func _build_draw_pile_from_config() -> void:
	draw_pile.clear()

	if deck_config == null:
		return

	for entry in deck_config.entries:
		for i in range(entry.count):
			var inst := Tile_Instance.new()
			inst.tile_data = entry.tile_data
			inst.instance_tags = entry.entry_tags.duplicate()
			draw_pile.append(inst)

	draw_pile.shuffle()
	

func draw_one() -> Tile_Instance:
	if draw_pile.is_empty():
		return null
	# print("draws pile: ", draw_pile.size())
	return draw_pile.pop_back()
	

func discard(inst: Tile_Instance) -> void:
	if inst == null:
		return
	discard_pile.append(inst)
	# print("discard pile:", discard_pile.size())
