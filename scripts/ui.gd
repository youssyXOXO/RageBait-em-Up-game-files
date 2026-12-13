extends CanvasLayer


var can_pause : bool = true
@onready var pause_screen: ColorRect = $pause_screen
# TODO : draw the sound and music checkbox
# TODO : add sound or music disabling button

func _ready() -> void:
	$pause_screen/HBoxContainer/music.button_pressed = AudioServer.is_bus_mute(1)
	$pause_screen/HBoxContainer/audio.button_pressed = AudioServer.is_bus_mute(2)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause") and !Transition.animation_player.is_playing() and Dialogue.visible == false and can_pause:
		get_tree().paused = !pause_screen.visible
		pause_screen.visible = !pause_screen.visible
		if get_tree().paused == true:
			MouseCross.hide()
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			MouseCross.show()
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN


func _on_audio_pressed() -> void:
	AudioServer.set_bus_mute(2,!AudioServer.is_bus_mute(2))


func _on_music_pressed() -> void:
	AudioServer.set_bus_mute(1,!AudioServer.is_bus_mute(1))


func _on_button_pressed() -> void:
	Transition.change_scene("",true)
