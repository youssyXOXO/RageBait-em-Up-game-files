extends Node

var current : AudioStreamPlayer
@onready var songs : Dictionary = {
	1 : $boss_fight,
	0 : $main_menu,
	2 : $end_scene,
	3 : $AudioStreamPlayer
}

func play(idx : int):
	if current:
		var original = current.volume_db
		var tween = create_tween()
		tween.tween_property(current,"volume_db",-95,1.6)
		tween.play()
		await tween.finished
		current.stop()
		current.volume_db = original
		current = songs.get(idx)
		var original1 = current.volume_db
		var tween1 = create_tween()
		tween1.tween_property(current,"volume_db",original1,1.6).from(-75)
		tween1.play()
		await get_tree().process_frame
		current.play()
		return
	current = songs.get(idx)
	current.play()

func stop():
	if current:
		current.stop()
		current = null
		
