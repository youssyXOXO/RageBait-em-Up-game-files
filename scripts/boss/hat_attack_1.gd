extends State

var time : float = 0.0
@onready var timer: Timer = $Timer
@export var bullets_num_curve : Curve
@export var bullets_wave_curve : Curve
var move : bool = false
func enter():
	var tween = create_tween()
	tween.tween_property(state_parent,"scale:y",-1.0,0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tween.play()
	await tween.finished
	state_parent.animation.play("pull")
	await get_tree().create_timer(0.4).timeout
	timer.start()
	await state_parent.animation.animation_finished
	state_parent.animation.play("vomit")
	time = 0.0
	move = true

func update(_delta : float):
	if move:
		time += _delta
		state_parent.position.x = sin(time * 2) * 100



func exit():
	move = false
	state_parent.animation.stop()
	timer.stop()
	await get_tree().create_timer(0.4).timeout
	var tween = create_tween()
	tween.tween_property(state_parent.sprite,"scale",Vector2.ONE * 2,0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC).from(Vector2(2.6,1.2))
	tween.play()
	await get_tree().create_timer(0.1).timeout
	var num : int = int(bullets_wave_curve.sample(Global.boss.crank))
	for i in range(num):
		var bullet : enemy_bullet = preload("res://scenes/enemy_bullet.tscn").instantiate()
		state_parent.get_parent().get_parent().add_child(bullet)
		bullet.global_position = state_parent.global_position + Vector2(0,-64)
		bullet.dir = Vector2.from_angle((TAU/num) * i)
		bullet.scale = Vector2.ONE * 2.5
	await tween.finished
	var tween2 = create_tween()
	tween2.tween_property(state_parent,"scale:y",1.0,0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tween2.play()
	await tween2.finished
	var tween1 = create_tween()
	tween1.tween_property(state_parent,"position:x",0,0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween1.play()
	


func _on_timer_timeout() -> void:
	var num : int = int(bullets_num_curve.sample(Global.boss.crank))
	for i in range(num):
		var bullet : enemy_bullet = preload("res://scenes/enemy_bullet.tscn").instantiate()
		state_parent.get_parent().get_parent().add_child(bullet)
		var angle : float = randf_range(-TAU,TAU)
		bullet.global_position = state_parent.global_position + Vector2(0,-64) + Vector2.RIGHT.rotated(angle) * 16
		bullet.dir = Vector2.from_angle(angle)
		bullet.scale = Vector2.ONE * randf_range(1.5,3)
		bullet.z_index = 1
