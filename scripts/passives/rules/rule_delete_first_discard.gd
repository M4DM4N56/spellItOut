extends Passive_Rule
class_name Rule_Delete_First_Discard_Two

var _triggered_this_round: bool = false


func _init() -> void:
	hook = Hook.AFTER_WORD


func on_round_start(_ctx: Dictionary) -> void:
	_triggered_this_round = false


func on_tiles_discarded(ctx: Dictionary) -> void:
	if _triggered_this_round:
		return

	_triggered_this_round = true

	var discard_count := int(ctx.get("discard_count", -1))
	if discard_count != 2:
		return

	var insts: Array = ctx.get("discard_insts", [])
	if insts.size() < 2:
		return

	var dm: Deck_Manager = ctx.get("deck_manager")
	if dm != null:
		for x in insts:
			var inst := x as Tile_Instance
			if inst != null:
				dm.discard_pile.erase(inst)

	var run_state: Run_State = ctx.get("run_state")
	if run_state == null:
		run_state = ctx.get("run")

	if run_state != null:
		for x in insts:
			var inst := x as Tile_Instance
			if inst == null or inst.tile_data == null:
				continue
			run_state.adjust_letter_count(inst.tile_data.text, -1)


func apply(_ctx: Dictionary) -> Array:
	return []
