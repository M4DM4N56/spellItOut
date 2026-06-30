extends Resource
class_name Passive_Rule

enum Hook { BEFORE_WORD, AFTER_TILE, AFTER_SLOT, AFTER_WORD }

@export var id: String = ""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var hook: Hook = Hook.AFTER_WORD
@export var rarity: Upgrade_Data.Rarity = Upgrade_Data.Rarity.COMMON

@export var origin_upgrade_id: String = ""

func apply(_ctx: Dictionary) -> Array:
	# overridden by children
	# returns a list of ScoreEvent-like dictionaries for ScoreEvent
	# { "type": "add", "amount": float, "source": String }
	return []

func on_round_start(_ctx: Dictionary) -> void:
	pass

func on_word_submitted(_ctx: Dictionary) -> void:
	pass

func on_tiles_discarded(_ctx: Dictionary) -> void:
	pass

func on_round_end(_ctx: Dictionary, _won: bool) -> void:
	pass
