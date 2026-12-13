extends Node

var auto_aim : bool = false
var time : float = 0.0
var player : Player
var boss : Boss
var death_counter : int = 0
var level_restarted : bool = true
signal player_died

func _process(delta: float) -> void:
	time += delta
