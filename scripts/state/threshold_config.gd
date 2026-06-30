extends Resource
class_name Threshold_Config

@export var base : int = 30
@export var linear_growth_rate: float = 12
@export var exponential_growth_rate: float = 1.12


func threshold_for_level(level: int) -> int:
	# 40 mins of fooling around on desmos for this 
	return (floor( pow(exponential_growth_rate, level) * (base + (linear_growth_rate * level)) ))
