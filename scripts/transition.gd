extends CanvasLayer

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func change_scene(file : String,restart : bool = false):
	var target : String
	if restart == true:
		target = get_tree().current_scene.scene_file_path
		Global.level_restarted = true
	else:
		target = file
		Global.level_restarted = false
	get_tree().paused = true
	animation_player.play("show")
	await animation_player.animation_finished
	get_tree().change_scene_to_file(target)
	animation_player.play_backwards("show")
	await animation_player.animation_finished
	get_tree().paused = false
	
