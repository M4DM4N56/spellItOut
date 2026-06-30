extends TextureRect

@export var drift_speed := Vector2(-0.2, -0.1)
var _uv := Vector2.ZERO

func _ready() -> void:

	if material == null:
		material = ShaderMaterial.new()
		material.shader = load("res://shaders/tiled_bg.gdshader")

func _process(delta: float) -> void:
	_uv += drift_speed * delta
	(material as ShaderMaterial).set_shader_parameter("uv_offset", _uv)
