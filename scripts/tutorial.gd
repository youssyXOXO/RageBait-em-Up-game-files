extends RichTextLabel

var tips : Array = [
	["[br] [wave][bgcolor=white][color=black] wasd[/color][/bgcolor] to move",4.0],
	["[br] [wave][bgcolor=white][color=black] shift[/color][/bgcolor] to focus",4.0],
	["[br] [wave][bgcolor=white][color=black] RMB[/color][/bgcolor] to dash",3.0],
	["[br] [wave][bgcolor=white][color=black] esc[/color][/bgcolor] to pause",2.0],
	["[font_size=24]hold[/font_size] [br] [shake : level=15][bgcolor=ff2b6b][color=black] lmb[/color][/bgcolor] to shoot",0]
]
@export var health_bar : RichTextLabel
var initial_pos : Vector2
func _ready() -> void:
	health_bar.hide()
	if Global.level_restarted:
		var tween = create_tween()
		tween.tween_property(health_bar,"scale",Vector2.ONE,0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC).from(Vector2(1.8,0.2))
		tween.play()
		health_bar.show()
		Global.player.gloves.show()
		var tween1 = create_tween()
		tween1.tween_property(Global.player.gloves,"scale:x",2,1.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC).from(0.0)
		tween1.play()
		Global.player.can_shoot = true
		queue_free()
		return
	
	initial_pos = position
	for i in range(tips.size()):
		text = tips[i][0]
		var tween = create_tween().set_parallel(true)
		tween.tween_property(self,"position",initial_pos,0.9).from(initial_pos + Vector2(0,20))
		tween.tween_property(self,"modulate:a",1.0,0.7).from(0.0)
		tween.play()
		if i + 1 != tips.size():
			await get_tree().create_timer(tips[i][1],false).timeout
			continue
		else:
			Global.player.gloves.show()
			var tween1 = create_tween()
			tween1.tween_property(Global.player.gloves,"scale:x",2,1.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC).from(0.0)
			tween1.play()
			await tween1.finished
			Global.player.can_shoot = true
			var tween2 = create_tween()
			tween2.tween_property(health_bar,"scale",Vector2.ONE,0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC).from(Vector2(1.8,0.2))
			tween2.play()
			health_bar.show()
		

func disappear():
	var tween = create_tween().set_parallel(true)
	tween.tween_property(self,"position",initial_pos - Vector2(30,0),0.9)
	tween.tween_property(self,"modulate:a",0.0,0.7)
	tween.play()
	await tween.finished
	queue_free()
