extends Area2D
class_name enemy_bullet



var dir : Vector2 = Vector2.ZERO
var speed : int = 300
func _ready() -> void:
	if Global.boss.lasers_mode == true:
		queue_free()
		return

func _process(delta: float) -> void:
	position += dir * speed * delta
	rotation = dir.angle()


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.take_damage(dir.angle())
		if body.is_dashing:
			return
	
	queue_free()
