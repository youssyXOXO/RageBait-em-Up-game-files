extends RigidBody2D

@onready var timer: Timer = $Timer
@export var bomb_bullets_num : Curve
func _ready() -> void:
	if Global.boss.lasers_mode == true:
		queue_free()
	timer.wait_time = randf_range(1.2,1.4)
	timer.start()
	await get_tree().create_timer(0.15).timeout
	add_constant_torque(-550  * [1,-1].pick_random())

func explode():
	var num : int = int(bomb_bullets_num.sample(Global.boss.crank))
	for i in range(num):
		var bullet : enemy_bullet = preload("res://scenes/enemy_bullet.tscn").instantiate()
		get_parent().add_child(bullet)
		bullet.global_position = global_position
		bullet.dir = Vector2.from_angle((TAU/9) * i)
		bullet.scale = Vector2.ONE * 2.75
		bullet.speed = 200
	$boom.play()
	var tween = create_tween()
	tween.tween_property($Sprite2D,"scale",Vector2.ZERO,0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tween.play()
	await tween.finished
	queue_free()


func _on_timer_timeout() -> void:
	explode()
