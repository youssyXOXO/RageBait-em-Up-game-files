@tool
extends RichTextEffect
class_name custom_bbcode

var bbcode = "custom_bbcode"

var idx : int = 1
func _process_custom_fx(char_fx: CharFXTransform) -> bool:
	if char_fx.range.x % 3 == 0:
		char_fx.transform = char_fx.transform.scaled(Vector2.ONE * 1.4)
	return true
