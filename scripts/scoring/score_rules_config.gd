extends Resource
class_name Score_Rules_Config

@export var tag_add: Dictionary = {
	"paper": 14,
}

@export var tag_mul_sum: Dictionary = {
	"wooden": 1.75,
}

@export var tag_retrigger: Dictionary = {
	"steel": 2,
}

@export var in_hand_mul: Dictionary = {
	"plastic": 1.25,
}

# obsolete now, was kinda good for hard-coded testing though
# kinda scared to delete it and the logic around it in score_engine
@export var letter_add: Dictionary = {} # "A": 10
@export var letter_mul_sum: Dictionary = {} # "B": 2.0
@export var letter_retrigger: Dictionary = {} # "C": 1
