extends State

var angle : float = 0
var time : float = 0.0
@export var arms_num_curve : Curve
@export var arm_spawn_time_curve : Curve
@onready var timer: Timer = $Timer
var move : bool = false
func enter():
	var tween = create_tween()
	tween.tween_property(state_parent,"scale:y",-1.0,0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tween.play()
	await tween.finished
	timer.start()
	state_parent.animation.play("shoot")
	time = 0
	move = true

func update(delta : float):
	if move:
		time += delta
		state_parent.position.x = sin(time * 2) * 50
		state_parent.position.y = cos(time * 2) * 50

func _on_timer_timeout() -> void:
	timer.wait_time = arm_spawn_time_curve.sample(Global.boss.crank)
	var num = int(arms_num_curve.sample(Global.boss.crank))
	for i in range(num):
		var bullet : enemy_bullet = preload("res://scenes/enemy_bullet.tscn").instantiate()
		state_parent.get_parent().get_parent().add_child(bullet)
		bullet.global_position = state_parent.global_position + Vector2.RIGHT.rotated((TAU/num) * i + angle) * 16 + Vector2(0,-64)
		bullet.dir = Vector2.from_angle((TAU/num) * i + angle)
		bullet.scale = Vector2.ONE * 2.5 
		bullet.z_index = 1
	angle += 0.1

func exit():
	move = false
	var tween = create_tween().set_parallel(true)
	tween.tween_property(state_parent,"scale:y",1.0,0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tween.tween_property(state_parent,"position",Vector2.ZERO,0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.play()
	state_parent.animation.stop()
	timer.stop()
	angle = 0
	
