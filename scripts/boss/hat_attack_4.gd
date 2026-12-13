extends State

var angle : float = 0
@onready var timer: Timer = $Timer
var extra : int = 0
@export var shotgun_num_bullets_curve : Curve
@export var shotgun_time_curve : Curve
func enter():
	timer.start()
	state_parent.animation.play("pull")
	
	

func update(delta : float):
	pass

func _on_timer_timeout() -> void:
	timer.wait_time = shotgun_time_curve.sample(Global.boss.crank)
	state_parent.animation.play("pull")
	spawn()


func exit():
	var tween = create_tween()
	tween.tween_property(state_parent,"position:x",0,0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.play()
	state_parent.animation.stop()
	timer.stop()
	angle = 0
	
func spawn():
	var num : int = int(shotgun_num_bullets_curve.sample(Global.boss.crank))
	extra = [0,1][[0,1].find(extra) - 1]
	for i in range(num + extra):
		#var bomb_chnace = [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1].pick_random()
		#if bomb_chnace == 1:
			#var bomb : RigidBody2D = preload("res://scenes/bombs.tscn").instantiate()
			#state_parent.get_parent().get_parent().add_child(bomb)
			#bomb.global_position = state_parent.global_position + Vector2(-96,64) + Vector2(192.0/(10 + extra)* i,0)
			#bomb.z_index = 1
			#return
		var bullet : enemy_bullet = preload("res://scenes/enemy_bullet.tscn").instantiate()
		state_parent.get_parent().get_parent().add_child(bullet)
		bullet.global_position = state_parent.global_position + Vector2(-96,64) + Vector2(192.0/(num - 1 + extra)* i,0)
		bullet.dir = state_parent.global_position.direction_to((bullet.position))
		bullet.scale = randf_range(2,3) * Vector2.ONE
		bullet.z_index = 1
	
