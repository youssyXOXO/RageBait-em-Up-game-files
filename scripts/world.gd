extends Node2D


# TODO : add collision barriers in top of screen so player wont just sit there nad hit boss
@export var crank_rotation_curve : Curve
@onready var anger_crank: Sprite2D = $anger_crank
@onready var calibr: Sprite2D = $anger_crank/calibr
@onready var nerv_mark: Sprite2D = $anger_crank/nerv_mark
@export var eleven_curve : Curve
@export var vibration_curve : Curve
@export var barrier_width : Curve
var frequency : float = 0.0
func _ready() -> void:
	
	MusicManager.play(1)
	var tween = create_tween().set_loops()
	tween.tween_property(nerv_mark,"scale",Vector2.ONE,0.5).set_ease(Tween.EASE_OUT_IN).set_trans(Tween.TRANS_SINE).from(Vector2.ONE * 0.5)
	tween.tween_property(nerv_mark,"scale",Vector2.ONE * 0.5,0.3).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tween.play()

func _on_bullet_detector_area_entered(area: Area2D) -> void:
	if area is enemy_bullet or area is player_bullet:
		area.queue_free()

func _process(_delta: float) -> void:
	$barrier/Line2D.width = barrier_width.sample($player.global_position.y - $barrier.global_position.y)
	$RichTextLabel2.text = "[shake level=" + str(Global.boss.crank + 6)+"]Di[color=ff1f62]ffi[color=white]cul[color=ff1f62]ty"
	frequency = vibration_curve.sample(Global.player.health)
	$UI/health_bar.position = Vector2(41,935) + Vector2(randf_range(-frequency,frequency),randf_range(-frequency,frequency))
	$UI/health_bar.text = "[wave freq=3.0][bgcolor=ff1f62] " +str(Global.player.health)+" "
	anger_crank.rotation_degrees = sin(Global.time * 1.5) * 6
	if Global.boss.lasers_mode == false:
		calibr.rotation_degrees = crank_rotation_curve.sample(Global.boss.health) + randf_range(-Global.boss.crank - 3,Global.boss.crank - 3)
	else:
		calibr.rotation_degrees = 110 + eleven_curve.sample(Global.boss.health)
	


func _on_boss_boss_beaten() -> void:
	Global.player.collision.set_deferred("disabled",true)
	await get_tree().process_frame
	$UI.can_pause = false
	$ColorRect.show()
	Global.player.global_position = Vector2(324,810)
	Dialogue.talk(["[shake level=17]DAMN you..."],0,0.3)
	await get_tree().create_timer(1.0).timeout
	Input.action_release("dodge")
	($player.sprite.material as ShaderMaterial).set_shader_parameter("skin",Color(1,1,1,1))
	MusicManager.play(3)
	AudioServer.set_bus_volume_db(1,AudioServer.get_bus_volume_db(1)-25)
	Global.player.heart.hide()
	$AnimationPlayer.play("call")
	Global.player.gloves.hide()
	Global.player.can_shoot = false
	Global.player.speed = 0
	await $AnimationPlayer.animation_finished
	Dialogue.talk(["wait! what are you doing","[shake]are you snitching??!"])
	await get_tree().create_timer(1.0,false).timeout
	$AnimationPlayer.play("boom")
	
	
	

func police_officer_talk():
	Dialogue.talk(["universe anger police management here","we recieved a report about somebody violating the only rule of our [color=ff3270]hateless[/color] universe wich is saying[shake level=19][color=ff1f62] cuss words"],1)
	await get_tree().create_timer(0.4,false).timeout
	Dialogue.talk(["officer wait!! i can explain"])
	await get_tree().create_timer(0.4,false).timeout
	Dialogue.talk(["actually you can not, you are a [color=ed205e]threat[/color] for our universe, u shall not persist"],1)
	await get_tree().create_timer(0.4,false).timeout
	$ColorRect.show()
	$boss.hide()
	MusicManager.stop()
	$AnimationPlayer.play("gunshot")
	await get_tree().create_timer(3.0).timeout
	$Blood.show()
	$Blood2.show()
	$ColorRect.hide()
	await get_tree().create_timer(1.0,false).timeout
	Dialogue.talk(["we succesfully neutralized the [color=ff3270]threat","thank you lil man for reporting this crime", "[wave]you are such a good boy"],1)
	await get_tree().create_timer(0.3,false).timeout
	$yay.play()
	await get_tree().create_timer(1.8,false).timeout
	Transition.change_scene("res://scenes/end_scene.tscn")


func _on_player_took_damage() -> void:
	var tween = create_tween()
	tween.tween_property($UI/health_bar,"scale",Vector2.ONE,0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC).from(Vector2(1.6,0.3))
	tween.play()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Player:
		body.take_damage(Vector2.DOWN.angle())
