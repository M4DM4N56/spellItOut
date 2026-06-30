extends RefCounted
class_name Stats_Snapshot

# current word being scored
var word: String = ""
var word_len: int = 0
var word_letter_counts: Dictionary = { }
var word_tag_counts: Dictionary = { }
var word_vowel_count: int = 0
var word_consonant_count: int = 0

# current board state
var hand_letter_counts: Dictionary = { }
var hand_tag_counts: Dictionary = { }
var scoring_letter_counts: Dictionary = { }
var scoring_tag_counts: Dictionary = { }

# round/run hands and discards
var hands_left: int = 0
var discards_left: int = 0
var discards_used_round: int = 0
var hands_used_round: int = 0

# previous words
var round_words: Array[String] = []
var run_words: Array[String] = []

# cumulative counts
# play/discard letters
var round_play_letter_counts: Dictionary = { }
var run_play_letter_counts: Dictionary = { }
var round_discard_letter_counts: Dictionary = { }
var run_discard_letter_counts: Dictionary = { }
# play/discard tags
var round_play_tag_counts: Dictionary = { }
var run_play_tag_counts: Dictionary = { }
var round_discard_tag_counts: Dictionary = { }
var run_discard_tag_counts: Dictionary = { }

# run totals
var run_hands_used_total: int = 0
var run_discards_used_total: int = 0
var run_hands_unused_total: int = 0
var run_discards_unused_total: int = 0
var run_vowels_played_total: int = 0
var run_consonants_played_total: int = 0

# deck stats
var deck_size_total: int = 0
var deck_tag_counts: Dictionary = {} 
var all_letters_are_vowels: bool = false


# query helpers -----------------------------------------------

func count_hand_letter(letter: String) -> int:
	return int(hand_letter_counts.get(letter.to_upper(), 0))

func count_hand_tag(tag: String) -> int:
	return int(hand_tag_counts.get(tag.to_lower(), 0))

func count_word_letter(letter: String) -> int:
	return int(word_letter_counts.get(letter.to_upper(), 0))

func count_word_tag(tag: String) -> int:
	return int(word_tag_counts.get(tag.to_lower(), 0))

func count_run_letter_discarded(letter: String) -> int:
	return int(run_discard_letter_counts.get(letter.to_upper(), 0))

func has_scored_word_before_in_round() -> bool:
	return round_words.has(word)

func has_scored_word_before_in_run() -> bool:
	return run_words.has(word)

func last_hand() -> bool:
	return hands_left <= 0

func no_discards_used() -> bool:
	return discards_used_round <= 0


# vowel/consonant logic

func count_vowels_in_text(text: String) -> int:
	if all_letters_are_vowels:
		return Text_Classifier.alpha_count(text)
	return Text_Classifier.count_base_vowels(text)


func count_consonants_in_text(text: String) -> int:
	if all_letters_are_vowels:
		return 0
	return Text_Classifier.count_base_consonants(text)


func text_is_vowel(text: String) -> bool:
	if all_letters_are_vowels:
		return true
	return Text_Classifier.has_base_vowel(text)


func text_is_consonant(text: String) -> bool:
	if all_letters_are_vowels:
		return true
	return Text_Classifier.has_base_consonant(text)
