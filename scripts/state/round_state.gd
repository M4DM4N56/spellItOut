extends Resource
class_name Round_State

# stat tracker variables
@export var starting_discards: int = 3
@export var starting_hands: int = 4
@export var round_words: Array[String] = []

@export var round_play_letter_counts: Dictionary = {}
@export var round_discard_letter_counts: Dictionary = {}
@export var round_play_tag_counts: Dictionary = {}
@export var round_discard_tag_counts: Dictionary = {}

var hands_left : int = 0
var discards_left : int = 0
var score : int = 0
var threshold : int = 0

func start_round(p_starting_hands: int, p_starting_discards: int, threshold_score: int) -> void:
	starting_hands = p_starting_hands
	starting_discards = p_starting_discards
	
	hands_left = p_starting_hands
	discards_left = p_starting_discards
	
	score = 0
	threshold = threshold_score
	
	# clear per-round stats
	round_words.clear()
	round_play_letter_counts.clear()
	round_discard_letter_counts.clear()
	round_play_tag_counts.clear()
	round_discard_tag_counts.clear()
