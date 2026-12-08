class_name ShakeCamera
extends Camera2D
## Kamera mit kurzem, weich abklingendem Wackeln.

var _strength: float = 0.0


func shake(amount: float) -> void:
	_strength = maxf(_strength, amount)


func _process(delta: float) -> void:
	if _strength <= 0.05:
		offset = Vector2.ZERO
		return
	offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _strength
	_strength = lerpf(_strength, 0.0, minf(1.0, delta * 8.0))
