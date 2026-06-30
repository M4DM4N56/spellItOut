extends Control
class_name Shop_Screen

@onready var shop_positions_root: Node2D = $ShopUpgradePositions
@onready var cards_root: Node2D = $Cards
@onready var next_button: Button = $UI/NextButton

@onready var equipped_panel: Equipped_Passives_Panel = $UI/EquippedPanel/EquippedPassivesPanel

@export var upgrade_card_scene: PackedScene
@export var equipped_slot_scene: PackedScene

@export var passive_pool: Array[Upgrade_Data] = []
@export var deck_pool: Array[Upgrade_Data] = []
@export var max_picks: int = 3

@export var rarity_weights := {
	Upgrade_Data.Rarity.COMMON: 45.0,
	Upgrade_Data.Rarity.UNCOMMON: 35.0,
	Upgrade_Data.Rarity.RARE: 20.0
}

var _cards: Array[Upgrade_Card] = []
var _equipped_slots: Array[Equipped_Passive_Slot] = []

var _picked_count: int = 0


func _ready() -> void:
	_spawn_shop_offers()
	equipped_panel.refresh_from_run(GameFlow.run_state)
	_update_ui()


func _spawn_shop_offers() -> void:
	_clear_cards()
	
	if upgrade_card_scene == null:
		return
		
	var pos_nodes: Array[Node] = shop_positions_root.get_children()
	var run = GameFlow.run_state
	
	if run == null:
		return
		
	var offers: Array[Upgrade_Data] = []
	offers.append_array(_pick_random_upgrades(passive_pool, 3, run))
	offers.append_array(_pick_random_upgrades(deck_pool, 4, run))
	
	# if pools somehow drop below 7, spawn what is possible
	for i in range(min(offers.size(), 7)):
		var u := offers[i]
		var marker := pos_nodes[i] as Node2D
		
		var card := upgrade_card_scene.instantiate() as Upgrade_Card
		cards_root.add_child(card)
		card.global_position = marker.global_position
		card.set_upgrade(u)
		card.picked.connect(_on_card_clicked)
		
		_cards.append(card)


func _pick_random_upgrades(pool: Array[Upgrade_Data], count: int, run: Run_State) -> Array[Upgrade_Data]:
	# filter by repeatable/taken upgrades
	var candidates: Array[Upgrade_Data] = []
	for u in pool:
		if u == null:
			continue
		if not u.repeatable and run.has_upgrade(u.id):
			continue
		candidates.append(u)
		
	var out: Array[Upgrade_Data] = []
	if candidates.is_empty():
		return out
	
	# 
	for i in range(min(count, candidates.size())):
		var picked := _weighted_pick_and_remove(candidates)
		if picked != null:
			out.append(picked)
	
	return out


# weighted picks
func _weighted_pick_and_remove(candidates: Array[Upgrade_Data]) -> Upgrade_Data:
	var total := 0.0
	for u in candidates:
		total += _weight_for(u)
	
	if total <= 0.0:
		# fallback is a uniform random
		var idx := randi() % candidates.size()
		var u := candidates[idx]
		candidates.remove_at(idx)
		return u
	
	var roll := randf() * total
	var acc := 0.0
	for i in range(candidates.size()):
		var u := candidates[i]
		acc += _weight_for(u)
		if roll <= acc:
			candidates.remove_at(i)
			return u
	
	var last = candidates.back()
	candidates.pop_back()
	return last


func _weight_for(u: Upgrade_Data) -> float:
	if u == null:
		return 0.0
	return float(rarity_weights.get(u.rarity))
	

func _on_card_clicked(card: Upgrade_Card) -> void:
	if card == null or card.upgrade == null:
		return
	if card.is_picked:
		return
	if _picked_count >= max_picks:
		return
		
	var run = GameFlow.run_state
	if run == null:
		return

	# if is passive but no room, do nothing
	if card.upgrade.kind == Upgrade_Data.UpgradeKind.PASSIVE:
		if not _has_free_passive_slot(run):
			return

	var before_equipped := _equipped_passive_count(run)

	card.upgrade.apply_to_run(run)

	var after_equipped := _equipped_passive_count(run)
	var applied_ok := true

	if card.upgrade.kind == Upgrade_Data.UpgradeKind.PASSIVE:
		applied_ok = after_equipped > before_equipped

	if not applied_ok:
		return

	_picked_count += 1
	card.set_picked(true)

	# update equipped passives immediately
	equipped_panel.refresh_from_run(run)
	_update_ui()


func _update_ui() -> void:
	
	# disable cards when max reached
	var lock := _picked_count >= max_picks
	for c in _cards:
		if c == null:
			continue
		# gray out cards if locked out
		if  lock and not c.is_picked:
			c.modulate = Color(1, 1, 1, 0.35)
		else:
			c.modulate = Color(1, 1, 1, 1)
		
	# update passives display
	equipped_panel.refresh_from_run(GameFlow.run_state)


func _clear_cards() -> void:
	for c in _cards:
		if is_instance_valid(c):
			c.queue_free()
	_cards.clear()
	_picked_count = 0
	

func _on_next_pressed() -> void:
	GameFlow.shop_done()


func _equipped_passive_count(run: Run_State) -> int:
	if run == null:
		return 0
	run.ensure_passive_capacity()
	var n := 0
	for r in run.passives:
		if r != null:
			n += 1
	return n


func _has_free_passive_slot(run: Run_State) -> bool:
	if run == null:
		return false
	return run.get_first_free_passive_slot() != -1

# test_upgrade.apply_to_run(GameFlow.run_state)
# print("applied upgrade:", test_upgrade.id, "passives now:", GameFlow.run_state.passives.size())
