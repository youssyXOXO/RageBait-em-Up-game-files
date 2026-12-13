extends State

var angle : float = 0
@onready var timer: Timer = $Timer
@export var bomb_send_time_curve : Curve

func enter():
	var tween = create_tween()
	tween.tween_property(state_parent,"scale:y",-1.0,0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tween.play()
	await tween.finished
	timer.start()
	state_parent.animation.speed_scale = 1.15
	


func _on_timer_timeout() -> void:
	timer.wait_time = bomb_send_time_curve.sample(Global.boss.crank)
	angle = randf_range((2 * PI)/3,PI/4)
	var tween = create_tween()
	tween.tween_property(state_parent,"rotation",angle - PI/2,0.2).set_trans(Tween.TRANS_CIRC).set_ease(Tween.EASE_OUT)
	tween.play()
	
	
	for i in range(2):
		var bomb : RigidBody2D = preload("res://scenes/bombs.tscn").instantiate()
		state_parent.get_parent().get_parent().add_child(bomb)
		bomb.global_position = state_parent.global_position + Vector2(0,-48)
		bomb.apply_central_impulse(Vector2.from_angle(angle + randf_range(-0.6,0.6)) * -550)
		bomb.z_index = 1
	throw_anim()

func throw_anim():
	var tween = create_tween()
	tween.tween_property(state_parent.sprite,"scale",Vector2.ONE * 2,0.8).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT).from(Vector2(2.8,1))
	tween.play()


func exit():
	timer.stop()
	angle = 0
	var tween = create_tween().set_parallel(true)
	tween.tween_property(state_parent,"scale:y",1.0,0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tween.tween_property(state_parent,"rotation",0,0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CIRC)
	tween.play()
	await tween.finished
