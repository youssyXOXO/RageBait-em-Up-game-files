extends CharacterBody2D
class_name Player

#TODO : death counter
var is_dashing : bool = false
var is_knockbacking : bool = false
var dash_force : int = 64000
var input_vec : Vector2 = Vector2.ZERO
var dash_dir : Vector2 = Vector2.RIGHT
var time : float = 0.0
var speed : int = 27000
var speed_ratio : float = 1.0
var dodging : bool = false
var alive : bool = true
var invincible : bool = false
var health : int = 10
var vibrating : bool = false
var can_shoot : bool = false
signal took_damage
@onready var sprite: Sprite2D = $sprite
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var heart: Sprite2D = $heart
@onready var heart_animation: AnimationPlayer = $heart/heartAnimation

@onready var dash_timer: Timer = $dash_timer
@onready var dash_cooldown: Timer = $dash_cooldown
@onready var dash_ghost: CPUParticles2D = $dash_ghost
@onready var trails: CPUParticles2D = $trails

@onready var gloves: Sprite2D = $Gloves
@onready var shoot_cooldown: Timer = $shoot_cooldown
@onready var shoot_effect: AnimatedSprite2D = $Gloves/shoot_effect

@onready var left_shreed: CPUParticles2D = $left_shreed
@onready var right_shreed: CPUParticles2D = $right_shreed
@export var camera : Camera
func _ready() -> void:
	heart_animation.play("pulse")
	trails.emitting = true
	Global.player = self

func _process(delta: float) -> void:
	time += delta
	anim()
	if !alive:
		return
	Move(delta)
	dash(delta)
	aim_and_shoot()
	dodge()

func aim_and_shoot():
	var angle_to_mouse : float = global_position.angle_to_point(get_global_mouse_position())
	gloves.position = Vector2(64,0).rotated(angle_to_mouse)
	gloves.rotation = global_position.angle_to_point(get_global_mouse_position())
	
	gloves.scale.y = 2 * sign(gloves.position.x)
	
	if Input.is_action_pressed("shoot") and shoot_cooldown.is_stopped() and can_shoot:
		var bullet : player_bullet = preload("res://scenes/player_bullet.tscn").instantiate()
		bullet.dir = Vector2.RIGHT.rotated(angle_to_mouse).normalized()
		get_parent().add_child(bullet)
		bullet.position = gloves.global_position + bullet.dir * 16
		shoot_cooldown.start()
		shoot_effect.play("pop")
		$shoot.play()
		var tween = create_tween()
		tween.tween_property(gloves,"scale",Vector2(2,gloves.scale.y),0.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT).from(Vector2(2.4,0.7 * sign(gloves.scale.x)))
		tween.play()

func Move(delta : float):
	if !is_dashing and !is_knockbacking:
		var x = Input.get_axis("ui_left","ui_right")
		var y = Input.get_axis("ui_up","ui_down")
		input_vec = Vector2(x,y).normalized()
		velocity = input_vec * speed * speed_ratio * delta
	move_and_slide()

func dash(delta : float):
	if !dash_timer.is_stopped():
		velocity = dash_dir * dash_force * delta
	if Input.is_action_just_pressed("dash") and dash_timer.is_stopped() and dash_cooldown.is_stopped() and input_vec != Vector2.ZERO and !is_knockbacking:
		if Input.is_action_pressed("dodge"):
			Input.action_release("dodge")
		invincible = true
		$dash.play()
		dash_dir = input_vec
		input_vec = Vector2.ZERO
		is_dashing = true
		dash_ghost.emitting = true
		dash_timer.start()
		var tween = create_tween()
		tween.tween_property(sprite,"scale",Vector2(1,1),0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC).from(Vector2(1.6,0.4))
		tween.play()
		
	
func anim():
	if alive == false:
		if vibrating:
			heart.offset.x = randf_range(-1,1) * 2
			heart.offset.y = randf_range(-1,1) * 2
		else:
			heart.offset = Vector2.ZERO
		return
	if !is_dashing:
		if velocity == Vector2.ZERO:
			sprite.scale.y = 1 + (sin(time * 4)/10)
			sprite.rotation = 0
		else:
			sprite.rotation = sin(time * 8)/7
			sprite.scale.y = 1


func dodge():
	if Input.is_action_just_pressed("dodge"):
		heart.show()
		heart.z_index = 1
		dodging = true
		(sprite.material as ShaderMaterial).set_shader_parameter("skin",Color(1,1,1,0.3))
		collision.scale = Vector2.ONE * 0.4
		speed_ratio = 0.6
		await get_tree().process_frame
	if Input.is_action_just_released("dodge"):
		heart.hide()
		heart.z_index = 0
		dodging = false
		(sprite.material as ShaderMaterial).set_shader_parameter("skin",Color(1,1,1,1))
		collision.scale = Vector2.ONE
		speed_ratio = 1.0
		await get_tree().process_frame


func _on_dash_timer_timeout() -> void:
	velocity = Vector2.ZERO
	is_dashing = false
	dash_cooldown.start()
	dash_ghost.emitting = false
	invincible = false


func take_damage(hit_angle : float):
	if invincible:
		return
	emit_signal("took_damage")
	health -= 1
	invincible = true
	is_knockbacking = true
	input_vec = Vector2.ZERO
	
	if health != 0:camera.shake(4.0,0.1)
	velocity = Vector2.from_angle(hit_angle) * 17000 * get_process_delta_time()
	var flash_sprite : Sprite2D = sprite if dodging == false else heart
	(flash_sprite.material as ShaderMaterial).set_shader_parameter("flash",true)
	Engine.time_scale = 0.5
	await get_tree().create_timer(0.15,true,false,true).timeout
	Engine.time_scale = 1.0
	$hurt.play()
	(flash_sprite.material as ShaderMaterial).set_shader_parameter("flash",false)
	is_knockbacking = false
	if health == 0:
		die()
		return
	invincible = false
	velocity = Vector2.ZERO


func die():
	var tween = create_tween()
	tween.tween_property(gloves,"scale",Vector2.ZERO,0.8).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_ELASTIC).from(Vector2(1.8,2.2 * sign(gloves.scale.y)))
	tween.play()
	Global.emit_signal("player_died")
	heart_animation.stop()
	alive = false
	velocity = Vector2.ZERO
	(sprite.material as ShaderMaterial).set_shader_parameter("skin",Color(1,1,1,0.2))
	speed_ratio = 0.0
	camera.shake(3.0,1.55)
	vibrating = true
	Engine.time_scale = 0.35
	await get_tree().create_timer(0.3,true,false,true).timeout
	Engine.time_scale = 1.0
	await get_tree().create_timer(0.95).timeout
	vibrating = false
	await get_tree().create_timer(0.6).timeout
	heart.frame = 1
	await get_tree().create_timer(0.4).timeout
	heart.hide()
	$die.play()
	left_shreed.restart()
	right_shreed.restart()
	Global.death_counter += 1
	await get_tree().create_timer(0.7).timeout
	Transition.change_scene("",true)
