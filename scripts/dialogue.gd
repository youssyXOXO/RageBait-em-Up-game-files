extends CanvasLayer

@onready var panel: Panel = $Panel
@export var faces : Array[Texture2D]

@onready var text_panel: RichTextLabel = $Panel/text
@onready var speaker_face: TextureRect = $Panel/speaker/TextureRect

var current_lines : PackedStringArray
var talking : bool = false
var line_index : int = 0
var can_pass : bool = false
var speed : float = 0.04
func talk(lines : PackedStringArray,face_idx : int =0,char_speed : float=0.04):
	speed = char_speed
	speaker_face.texture = faces[face_idx]
	current_lines = lines
	say_line()
	show()
	get_tree().paused = true

func say_line():
	var tween = create_tween()
	tween.tween_property(panel,"scale",Vector2.ONE,0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC).from(Vector2.ONE * 0.35)
	tween.play()
	$pop.play()
	var line = current_lines[line_index]
	text_panel.text = line
	var tween2 = create_tween()
	tween2.tween_property(text_panel,"visible_ratio",1.0, line.split("").size() * speed).from(0.0)
	tween2.play()
	await tween2.finished
	can_pass = true

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("enter") and can_pass:
		if current_lines.size() > line_index + 1:
			line_index += 1
			say_line()
		else:
			shut_up()
		can_pass = false
		

func shut_up():
	current_lines = []
	line_index = 0
	var tween = create_tween()
	tween.tween_property(panel,"scale",Vector2.ZERO,0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.play()
	await tween.finished
	hide()
	get_tree().paused = false
