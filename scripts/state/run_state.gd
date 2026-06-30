extends Resource
class_name Run_State

@export var level: int = 1

# nulls to limit number of upgrades
@export var passives: Array[Passive_Rule] = [null, null, null, null, null, null]
@export var taken_upgrade_ids: Array[String] = []

@export var deck_config: Deck_Config

# stat tracker variables
@export var run_words: Array[String] = []
@export var run_play_letter_counts: Dictionary = {}
@export var run_discard_letter_counts: Dictionary = {}
@export var run_play_tag_counts: Dictionary = {}
@export var run_discard_tag_counts: Dictionary = {}

@export var run_hands_used_total: int = 0
@export var run_discards_used_total: int = 0
@export var run_hands_unused_total: int = 0
@export var run_discards_unused_total: int = 0

@export var run_vowels_played_total: int = 0
@export var run_consonants_played_total: int = 0

var all_letters_are_vowels_count: int = 0

const MAX_PASSIVES: int = 6
const MATERIAL_TAGS := ["wooden", "plastic", "steel", "paper"]

func reset_to_defaults(default_deck: Deck_Config) -> void:
	level = 1
	passives.clear()
	taken_upgrade_ids.clear()
	
	if default_deck == null: 
		deck_config = null
		return
	
	# deep duplicate so upgrades can mutate asset safely
	deck_config = default_deck.duplicate(true)
	
	run_words.clear()
	run_play_letter_counts.clear()
	run_discard_letter_counts.clear()
	run_play_tag_counts.clear()
	run_discard_tag_counts.clear()

	run_hands_used_total = 0
	run_discards_used_total = 0
	run_hands_unused_total = 0
	run_discards_unused_total = 0
	run_vowels_played_total = 0
	run_consonants_played_total = 0


func add_unused_from_round(round: Round_State) -> void:
	run_hands_unused_total += max(0, round.hands_left)
	run_discards_unused_total += max(0, round.discards_left)
	

func has_upgrade(id: String) -> bool:
	return taken_upgrade_ids.has(id)
	

func add_upgrade(id: String) -> void:
	if id != "" and not taken_upgrade_ids.has(id):
		taken_upgrade_ids.append(id)


func _find_entry_by_letter(letter: String) -> Deck_Entry:
	if deck_config == null:
		return null
	letter = letter.to_upper()
	
	for e in deck_config.entries:
		if e == null or e.tile_data == null:
			continue
		if e.tile_data.text.to_upper() == letter:
			return e
	return null
	
	
func adjust_letter_count(letter: String, delta: int) -> void:
	var e := _find_entry_by_letter(letter)
	if e == null:
		return
		
	e.count = max(0, e.count + delta) # clamp


func multiply_letter_count(letter: String, factor: float) -> void:
	var e := _find_entry_by_letter(letter)
	if e == null:
		return
		
	var new_count := int(round(float(e.count)*factor))
	e.count = max(0, new_count)
	

func replace_letter_tile_data(letter: String, new_tile_data: Tile_Data) -> void:
	if new_tile_data == null:
		return
	var e := _find_entry_by_letter(letter)
	if e == null:
		return
	e.tile_data = new_tile_data

	
func set_letter_tag(letter: String, tag: String, enable: bool) -> void:
	var e := _find_entry_by_letter(letter)
	if e == null or e.tile_data == null:
		return
	
	tag = tag.to_lower()
	
	if MATERIAL_TAGS.has(tag):
		# materials are exclusive, rerout to set_letter_material for those tags
		if enable:
			set_letter_material(letter, tag)
		else:
			set_letter_material(letter, "")
		return
	
	# if enable, give tiles the tag, if disable, remove tag
	if enable:
		# use entry_tags from deck entry and not from the tiles tile_data tags
		# keeps tile_data template-like across runs
		if not e.entry_tags.has(tag):
			e.entry_tags.append(tag)
	else:
		e.entry_tags.erase(tag)


func get_deck_histogram_text() -> String:
	if deck_config == null or deck_config.entries.is_empty():
		return "Deck is empty."

	# Collect and sort by letter for readability
	var rows: Array[Dictionary] = []
	for e in deck_config.entries:
		if e == null or e.tile_data == null:
			continue

		var letter := str(e.tile_data.text).to_upper()
		var count := int(e.count)

		# get material tag
		var material := _get_material_from_entry(e)

		rows.append({
			"letter": letter,
			"count": count,
			"material": material
		})

	rows.sort_custom(func(a, b):
		return String(a["letter"]) < String(b["letter"])
	)

	var out := "=== DECK HISTOGRAM ===\n"
	for r in rows:
		out += "%s: %d, %s\n" % [r["letter"], r["count"], r["material"]]
	return out


func _get_material_from_entry(e: Deck_Entry) -> String:
	# Adjust list if you add more material types
	var material_tags := ["wooden", "plastic", "steel"]

	# Prefer entry_tags if you have them
	if e.has_method("get") and e.get("entry_tags") != null:
		for m in material_tags:
			if e.entry_tags.has(m):
				return m
		return "plain"

	# Fallback: if entry_tags doesn't exist, try tile_data.tags
	if e.tile_data != null:
		for m in material_tags:
			if e.tile_data.tags.has(m):
				return m
	return "plain"
	

func get_deck_size_total() -> int:
	if deck_config == null:
		return 0
	var total := 0
	for e in deck_config.entries:
		if e != null:
			total += int(e.count)
	return total
	

func ensure_passive_capacity() -> void:
	# make absolute sure array stays at 6
	if passives.size() < MAX_PASSIVES:
		while passives.size() < MAX_PASSIVES:
			passives.append(null)
	elif passives.size() > MAX_PASSIVES:
		passives.resize(MAX_PASSIVES)


func get_first_free_passive_slot() -> int:
	ensure_passive_capacity()
	for i in range(passives.size()):
		if passives[i] == null:
			return i
	return -1


func add_passive_rule(rule: Passive_Rule) -> bool:
	if rule == null:
		return false

	ensure_passive_capacity()
	var idx := get_first_free_passive_slot()
	if idx == -1:
		return false

	passives[idx] = rule

	if rule.has_method("on_added_to_run"):
		rule.on_added_to_run(self)

	return true


func remove_passive_at(index: int) -> Passive_Rule:
	ensure_passive_capacity()
	if index < 0 or index >= passives.size():
		return null

	var r := passives[index]
	if r == null:
		return null

	if r.has_method("on_removed_from_run"):
		r.on_removed_from_run(self)

	passives[index] = null
	return r


func forget_upgrade(id: String) -> void:
	taken_upgrade_ids.erase(id)


func set_letter_material(letter: String, material_tag: String) -> void:
	var e := _find_entry_by_letter(letter)
	if e == null:
		return

	material_tag = material_tag.to_lower()

	for t in MATERIAL_TAGS:
		e.entry_tags.erase(t)

	if material_tag != "":
		if not e.entry_tags.has(material_tag):
			e.entry_tags.append(material_tag)


func all_letters_are_vowels() -> bool:
	return all_letters_are_vowels_count > 0


func push_all_letters_are_vowels() -> void:
	all_letters_are_vowels_count += 1


func pop_all_letters_are_vowels() -> void:
	all_letters_are_vowels_count = max(0, all_letters_are_vowels_count - 1)



func count_vowels_in_text(text: String) -> int:
	if all_letters_are_vowels():
		return Text_Classifier.alpha_count(text)
	return Text_Classifier.count_base_vowels(text)


func count_consonants_in_text(text: String) -> int:
	if all_letters_are_vowels():
		return 0
	return Text_Classifier.count_base_consonants(text)


func text_has_vowel(text: String) -> bool:
	return count_vowels_in_text(text) > 0


func text_has_consonant(text: String) -> bool:
	return count_consonants_in_text(text) > 0
