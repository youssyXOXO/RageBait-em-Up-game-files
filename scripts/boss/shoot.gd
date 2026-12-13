extends State


@onready var timer: Timer = $Timer
@export var player : Player
func enter():
	timer.start()


func exit():
	timer.stop()

func _on_timer_timeout() -> void:
	var num : int = 2
	for i in range(num):
		var bullet : enemy_bullet = preload("res://scenes/enemy_bullet.tscn").instantiate()
		state_parent.get_parent().add_child(bullet)
		bullet.global_position = state_parent.global_position
		bullet.dir = Vector2.from_angle(state_parent.global_position.direction_to(player.global_position).angle())
		bullet.scale = Vector2.ONE * 2
