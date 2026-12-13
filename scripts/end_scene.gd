extends Control

var time : float
@onready var sprite: AnimatedSprite2D = $sleepy_hat
@onready var shadow: Sprite2D = $shadow

var can_touch : bool = false

func _ready() -> void:
	MusicManager.play(2)
	await get_tree().create_timer(1.0).timeout
	can_touch = true

func _input(event: InputEvent) -> void:
	if can_touch == false:
		return
	if event is InputEventKey or event is InputEventMouseButton:
		if event.is_pressed():
			Transition.change_scene("res://scenes/main_menu.tscn")


func _process(delta: float) -> void:
	time += delta
	sprite.position.y = 520 + sin(time * 2) * 8
	sprite.rotation_degrees = sin(time * 3) * 6
	shadow.position = sprite.position + Vector2(0,96)
	shadow.rotation_degrees = sin(time * 3) * 2
	shadow.scale = (Vector2(1.55,0.723) * sprite.scale) / Vector2(2,2)
