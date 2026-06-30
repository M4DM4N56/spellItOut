extends Upgrade_Effect
class_name Effect_Add_Passive_Rule

@export var rule: Passive_Rule
@export var duplicate_on_add: bool = true

@export var upgrade_id: String = ""


func apply_to_run(run_state: Run_State) -> void:
	if run_state == null or rule == null:
		return
	
	var inst := rule.duplicate(true) as Passive_Rule
	inst.origin_upgrade_id = upgrade_id

	# try to equip
	var ok := run_state.add_passive_rule(inst)
	if not ok:
		# maybe in fifth pass we can give some player feedback
		pass
		
func set_upgrade_id(uid: String) -> void:
	upgrade_id = uid
