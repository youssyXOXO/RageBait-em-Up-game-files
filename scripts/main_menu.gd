extends Control

var can_touch : bool = false
# TODO : draw game title label
@export var audio_curve : Curve
@export var tick_curve : Curve
func _ready() -> void:
	$HBoxContainer/audio2.value = int(tick_curve.sample(AudioServer.get_bus_volume_db(2)))
	$HBoxContainer/audio.value = int(tick_curve.sample(AudioServer.get_bus_volume_db(1)))
	MusicManager.play(0)
	await get_tree().create_timer(1.0).timeout
	can_touch = true
func _input(event: InputEvent) -> void:
	if can_touch == false:
		return
	if event is InputEventKey:
		if event.is_pressed():
			Transition.change_scene("res://scenes/world.tscn")
	if event is InputEventMouseButton:
		if event.is_pressed():
			if !($HBoxContainer.get_rect() as Rect2).has_point(event.position):
				Transition.change_scene("res://scenes/world.tscn")

func _process(delta: float) -> void:
	$Icon.rotation_degrees = sin(Global.time * 2) * 5


func _on_audio_2_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(2,audio_curve.sample(value))


func _on_audio_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(1,audio_curve.sample(value))


func _on_audio_2_mouse_entered() -> void:
	MouseCross.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_audio_mouse_exited() -> void:
	MouseCross.show()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
