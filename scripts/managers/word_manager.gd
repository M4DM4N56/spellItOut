extends Node
class_name Word_Manager

@export var word_file: String = "res://data/configs/words.txt"

var words := {}  # dictionary used as set: words["APPLE"] = true

func _ready() -> void:
	load_words()

func load_words() -> void:
	# clear anything from words
	words.clear()
	var f := FileAccess.open(word_file, FileAccess.READ)
	if f == null:
		push_error("Word_Manager: could not open word file")
		return

	# iterate through every line of txt, append cleaned word to words
	while not f.eof_reached():
		var line := f.get_line().strip_edges()
		words[line] = true

	print("loaded dictionary words: ", words.size())

func is_valid(word: String) -> bool:
	# super simple `is word in words` logic
	if word == null:
		return false
	return words.has(word.to_upper())
