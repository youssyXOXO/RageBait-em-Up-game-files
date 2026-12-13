extends CharacterBody2D
class_name Enemy

@export var sprite : Sprite2D
@export var health : int = 3
@export_range(1.0,2.5,0.25) var knockback_ratio : float = 1.0
var stop_updating : bool = false
func _ready() -> void:
	pass
func _process(delta: float) -> void:
	move_and_slide()
	if !stop_updating:
		update(delta)

func update(_delta):
	pass


func exit():
	pass

func take_damage(hit_angle : float):
	health -= 1
	if health == 0:
		return
	take_knockback(hit_angle)
	var sprite_original_scale : Vector2 = sprite.scale
	(sprite.material as ShaderMaterial).set_shader_parameter("flash",true)
	var tween = create_tween()
	tween.tween_property(sprite,"scale",sprite_original_scale,0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC).from(sprite_original_scale*1.5)
	tween.play()
	await get_tree().create_timer(0.15).timeout
	(sprite.material as ShaderMaterial).set_shader_parameter("flash",false)
	
func take_knockback(dir_angle):
	var dir = Vector2.from_angle(dir_angle)
	stop_updating = true
	exit()
	velocity = dir * 20000 * knockback_ratio * get_process_delta_time()
	await get_tree().create_timer(0.05).timeout
	velocity = Vector2.ZERO
	stop_updating = false
