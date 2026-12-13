extends Node2D
class_name Boss



var crank : int = 1
var health : int = 500
var first_hit : bool = false
var lasers_count : int = 3
@export var health_to_crank_curve : Curve
@export var tutorial : RichTextLabel
@onready var sleep_particle: CPUParticles2D = $sleep_particle
@onready var hat_sprite : AnimatedSprite2D = $hat/Sprite2D
@export var lasers_markers1 : Node2D
@onready var laser_timer: Timer = $laser_timer
var lasers_mode : bool = false
@export var lasers_count_curve : Curve
var last_attack_idx : int = 4
signal boss_beaten
var alive : bool = true
func _ready() -> void:
	hat_sprite.play("asleep")
	Global.boss = self
	Global.player_died.connect(player_died)

func _process(_delta: float) -> void:
	if lasers_mode == false:
		crank = int(health_to_crank_curve.sample(health))

func _on_hat_take_damage() -> void:
	health -= 1
	if health == 0:
		if lasers_mode:
			emit_signal("boss_beaten")
			laser_timer.stop()
			alive = false
		else:
			health = 100
			lasers_mode = true
			if $hat/states_manager.current_state:
				$hat/states_manager.current_state.exit()
				
			laser_timer.stop()
			Dialogue.talk(["[shake]no, i cannot allow to lose my [color=ff2163]temper[/color]. not again!!","[shake]You asked for this, Burn in [color=ff2163]hell!!!"])
			laser_timer.wait_time = 0.8
			lasers_count = 7
			laser_timer.start()
			var tween = create_tween()
			tween.tween_property(hat_sprite,"scale",Vector2.ONE * 2,0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC).from(Vector2(2.6,1))
			tween.play()
			await tween.finished
			hat_sprite.play("evil")
			
	if first_hit == false:
		Global.player.can_shoot = false
		first_hit = true
		if tutorial:
			tutorial.disappear()
		(hat_sprite.material as ShaderMaterial).set_shader_parameter("flash",true)
		var tween = create_tween()
		tween.tween_property(self,"scale",Vector2.ONE,0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC).from(Vector2(1.65,0.25))
		tween.play()
		sleep_particle.emitting = false
		await get_tree().create_timer(0.15).timeout
		hat_sprite.play("idle")
		(hat_sprite.material as ShaderMaterial).set_shader_parameter("flash",false)
		await get_tree().create_timer(0.8).timeout
		if Global.level_restarted==false:
			Dialogue.talk(["[shake] who dares to wake me up","[shake]you are done, prepare for [color=ff3270]hell"])
		else:
			Dialogue.talk(["[wave]let's just get this over with..."])
		start_attack()
		Global.player.can_shoot = true
		return
	(hat_sprite.material as ShaderMaterial).set_shader_parameter("flash",true)
	var tween1 = create_tween()
	tween1.tween_property(self,"scale",Vector2.ONE,0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC).from(Vector2(1.35,0.65))
	tween1.play()
	await get_tree().create_timer(0.15).timeout
	(hat_sprite.material as ShaderMaterial).set_shader_parameter("flash",false)

func start_attack():
	laser_timer.start()
	$hat/states_manager.change_state_to($hat/states_manager/hat_attack3)


func _on_laser_timer_timeout() -> void:
	#laser_timer.wait_time = randf_range(0.6,1)
	var indexes = range(4)
	indexes.erase(last_attack_idx)
	lasers(indexes.pick_random())


func lasers(idx : int):
	lasers_count = int(lasers_count_curve.sample(crank))
	last_attack_idx = idx
	match idx:
		0:
			for i in range(lasers_count):
				var laser : Laser_ray = preload("res://scenes/laser.tscn").instantiate()
				laser.dir = Vector2.DOWN
				get_parent().add_child(laser)
				laser.position = Vector2((i + 1) * (648.0 / (lasers_count + 1)),-32)
				if i < 2:
					laser.play_sound = true
				
		1:
			for i in range(lasers_count):
				var laser : Laser_ray = preload("res://scenes/laser.tscn").instantiate()
				laser.dir = Vector2.RIGHT
				get_parent().add_child(laser)
				laser.position = Vector2(-32,(i + 1) * (648.0 / (lasers_count + 1)) + 400)
				if i < 2:
					laser.play_sound = true
		2:
			for mark in lasers_markers1.get_children():
				var laser : Laser_ray = preload("res://scenes/laser.tscn").instantiate()
				laser.dir = mark.position.direction_to(Global.player.position)
				get_parent().add_child(laser)
				laser.position = mark.position
				if mark.get_index() < 2:
					laser.play_sound = true
				await get_tree().process_frame
		3:
			for i in range(int(lasers_count * 3.5)):
				var laser : Laser_ray = preload("res://scenes/laser.tscn").instantiate()
				laser.dir = Vector2.from_angle(randf_range(-PI/2,PI/2))
				get_parent().add_child(laser)
				laser.position = Vector2(-32,i * (1024.0 / (int(lasers_count * 3.5))))
				if i % 3 == 0:
					laser.play_sound = true
				await get_tree().process_frame
				
		4:
			for i in range(int(lasers_count * 3.5)):
				var laser : Laser_ray = preload("res://scenes/laser.tscn").instantiate()
				laser.dir = Vector2.from_angle(randf_range(-PI,PI))
				get_parent().add_child(laser)
				laser.position = Vector2(i * (648.0 / (int(lasers_count * 3.5))),-32)
				if i % 3 == 0:
					laser.play_sound = true
				await get_tree().process_frame

func player_died():
	laser_timer.stop()
	if $hat/states_manager.current_state:
		$hat/states_manager.current_state.exit()
