extends Area2D


var time : float = 0.0
var valid : bool = true
@export var shadow : Sprite2D
@onready var sprite: AnimatedSprite2D = $Sprite2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var animation: AnimationPlayer = $AnimationPlayer
signal take_damage()
func _process(delta: float) -> void:
	time += delta
	sprite.position.y = sin(time * 2) * 8
	sprite.rotation_degrees = sin(time * 3) * 7.5
	shadow.position = position + Vector2(0,96)
	shadow.rotation_degrees = sin(time * 3) * 2
	shadow.scale = (Vector2(1.55,0.723) * sprite.scale) / Vector2(2,2)


func _on_area_entered(area: Area2D) -> void:
	if area is player_bullet:
		emit_signal("take_damage")
		area.queue_free()
