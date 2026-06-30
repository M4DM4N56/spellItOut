extends Resource
class_name Bonus_Rule

enum RuleType {ADD, MUL_SUM}

@export var start_index: int = 0
@export var end_index: int = 0

# word must be at least this many tiles long for the rule to activate
@export var min_tiles: int = 0

@export var rule_type: RuleType = RuleType.ADD

# for ADD
@export var add_amount: int = 0

# for MUl_SUM
@export var mul_amount: int = 1.0

# what the slot should display
@export var display_text: String = ""
