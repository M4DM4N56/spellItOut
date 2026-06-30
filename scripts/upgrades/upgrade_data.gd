extends Resource
class_name Upgrade_Data

enum UpgradeKind { PASSIVE, DECK }
enum Rarity { COMMON, UNCOMMON, RARE } # for later ;)

@export var id: String = ""
@export var title: String = ""
@export_multiline var description: String = ""

@export var kind: UpgradeKind = UpgradeKind.PASSIVE
@export var repeatable: bool = false
@export var rarity: Rarity = Rarity.COMMON

@export var effects: Array[Upgrade_Effect] = []


func apply_to_run(run_state: Run_State) -> void:
	if run_state == null:
		return
		
	if not repeatable and run_state.has_upgrade(id):
		return
		
	run_state.add_upgrade(id)
	
	# apply each effect to the run
	for e in effects:
		if e == null:
			continue
		e.apply_to_run(run_state)
