extends Line2D
class_name Laser_ray
var dir : Vector2 = Vector2.RIGHT

@onready var animation: AnimationPlayer = $AnimationPlayer
@onready var collision: CollisionShape2D = $hitbox/CollisionShape2D

@onready var hitbox: Area2D = $hitbox
var play_sound : bool = false
func _process(delta: float) -> void:
	if Global.boss.alive == false:
		queue_free()

func _ready() -> void:
	animation.play("idle")
	var tween = create_tween()
	tween.tween_method(func(element):set_point_position(1,element),Vector2.ZERO,dir * 1400,0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.play()
	await tween.finished
	collision.rotation = dir.angle()
	#await get_tree().create_timer(0.15).timeout
	collision.disabled = false
	await get_tree().process_frame
	if tween:tween.kill()
	if play_sound:
		$hit.play()
	tween = create_tween()
	tween.tween_property(self,"width",32,0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC).from(0)
	tween.play()
	animation.play("laser")
	await get_tree().create_timer(0.4).timeout
	hitbox.queue_free()
	if tween:tween.kill()
	tween = create_tween()
	tween.tween_property(self,"width",0,0.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	tween.play()
	await tween.finished
	queue_free()



func _on_hitbox_body_entered(body: Node2D) -> void:
	if body is Player:
		body.take_damage(dir.angle() - PI/2)
