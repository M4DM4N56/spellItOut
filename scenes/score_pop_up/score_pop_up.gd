extends Node2D
class_name Score_Popup

signal finished


@onready var Text: RichTextLabel = $Text
@onready var bg: AnimatedSprite2D = $AnimatedBG

# pixel measurements
@export var rise: float = 22.0 				# how many pixels above subject = target
@export var drift_during_fade: float = 16 	# how high to drift upwards on fade out

# timings
@export var rise_time: float = 0.1
@export var hold_time: float = 0.3
@export var fade_time: float = 0.2


func play(text: String, kind: String, time_scale: float = 1.0) -> void:
	Text.text = text
	
	# figure out which background accompanies the text
	if bg != null:
		# fall back to "add" if missing
		var anim := kind if bg.sprite_frames != null and bg.sprite_frames.has_animation(kind) else "add"
		bg.animation = anim
		bg.frame = 0
		bg.play()

	modulate.a = 1.0

	var scaled_rise := rise_time / maxf(time_scale, 0.01)
	var scaled_hold := hold_time / maxf(time_scale, 0.01)
	var scaled_fade := fade_time / maxf(time_scale, 0.01)

	var start := global_position
	var peak := start + Vector2(0, -rise)
	var end := peak + Vector2(0, -drift_during_fade)

	var t := get_tree().create_tween()

	# 1: fast rise
	t.tween_property(self, "global_position", peak, scaled_rise)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_OUT)

	# 2: hold
	t.tween_interval(scaled_hold)
	
	# 3a: fade
	t.tween_property(self, "modulate:a", 0, scaled_fade)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_OUT)
	
	t.finished.connect(func():
		emit_signal("finished")
		queue_free()
	)
	
	# 3b: drift up
	t.parallel().tween_property(self, "global_position", end, scaled_fade)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_OUT)
