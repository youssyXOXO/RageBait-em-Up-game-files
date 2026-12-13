extends Node
class_name StateManager

@export var parent : Node2D
var current_state : State
var states : Dictionary
func _ready() -> void:
	for state in get_children():
		if state is State:
			states[state.name.to_lower()] = state
			state.state_parent = parent
			state.connect("change_state",change_state_to)


func _process(delta: float) -> void:
	if Global.boss.lasers_mode:
		return
	if current_state:
		current_state.update(delta)

func change_state_to(state : State):
	var new_state : State = state
	if !new_state:
		return
	var new_state_name : String = new_state.name.to_lower()
	if current_state:
		await current_state.exit()
	current_state = states[new_state_name]
	if Global.boss.lasers_mode:
		return
	current_state.enter()
	await get_tree().create_timer(current_state.wait_time,false).timeout
	if Global.boss.lasers_mode:
		return
	current_state.exit()
	var all_states = get_children()
	all_states.erase(current_state)
	current_state.emit_signal("change_state",all_states.pick_random())
