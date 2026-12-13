extends Camera2D
class_name Camera

var frequency : float = 1.0
var shaking : bool = false
var decay : float = 0
func shake(freq : float,time : float):
	decay = time
	shaking = true
	frequency = freq
	

func _process(delta: float) -> void:
	if shaking:
		if decay > 0:
			decay -= delta
			offset.x = randf_range(-frequency,frequency)
			offset.y = randf_range(-frequency,frequency)
		else:
			shaking = false
