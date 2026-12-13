extends Sprite2D


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	


func _process(_delta: float) -> void:
	rotation_degrees = sin(Global.time * 3) * 6
	position = get_global_mouse_position().clamp(Vector2(0,0),Vector2(648,1024))
