extends Enemy



var time : float = 0.0

func update(delta):
	time += delta
	sprite.rotation = sin(time * 2) * 5
	
func _on_timer_timeout() -> void:
	if Global.player_is_alive:
		for marker : Marker2D in $markers.get_children():
			var bullet : enemy_bullet= preload("res://scenes/enemy_bullet.tscn").instantiate()
			get_parent().add_child(bullet)
			bullet.position = global_position + Vector2.from_angle(marker.position.angle() + sprite.rotation) * 32
			bullet.dir = Vector2.from_angle(global_position.angle_to_point(bullet.position))
	var tween = create_tween()
	var x = randf_range(0.4,1.2)
	tween.tween_property($sprite,"scale",Vector2.ONE * 1.25,0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC).from(Vector2(x,1-x))
	tween.play()
	tween.tween_property($sprite,"skew",0,0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC).from(randf_range(-1,1) * 1.5)
	tween.play()
