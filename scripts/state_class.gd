extends Node
class_name State

@export var wait_time : float = 6.0
var state_parent : Node2D
signal change_state(to : State)
func enter():
	pass


func update(_delta : float):
	pass


func exit():
	pass
