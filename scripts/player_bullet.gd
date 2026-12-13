extends Area2D
class_name player_bullet

# TODO : bullet colliding explode particles
var dir : Vector2 = Vector2.ZERO
var speed : int = 750
func _process(delta: float) -> void:
	position += dir * speed * delta
	rotation = dir.angle()


func _on_body_entered(body: Node2D) -> void:
	if body is Enemy:
		body.take_damage(dir.angle())
	queue_free()
