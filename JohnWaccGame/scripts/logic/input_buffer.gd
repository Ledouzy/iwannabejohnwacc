class_name input_buffer extends Node


@export var buffer_time: float = 0.1

var action_list: Array[Action] = []
const INPUT_NAMES: Array[StringName] = [
	&"jump",
	&"attack",
]

func _unhandled_input(event: InputEvent) -> void:
	for input_type: StringName in INPUT_NAMES:
		if event.is_action_pressed(input_type):
			push(Action.new(input_type, true))
		if event.is_action_released(input_type):
			push(Action.new(input_type, false))

func push(action: Action) -> void:
	for existing_action_index in range(action_list.size()):
		if action_list[existing_action_index].type == action.type:
			if not action.pressed:
				action_list[existing_action_index].time_held = action_list[existing_action_index].time_since_pressed
			else:
				action_list[existing_action_index].time_since_pressed = 0.0 # TODO: Verify as i have no idea what this does
				action_list[existing_action_index].time_held = 0.0 # TODO: Verify as i have no idea what this does
				pass
			return
	if action.pressed:
		action_list.append(action)
		
func try_consume(type: StringName) -> bool:
	for action_index in range(action_list.size()):
		if action_list[action_index].type == type and action_list[action_index].pressed:
			if action_list[action_index].pressed:
				action_list.remove_at(action_index)
			return true
	return false

func has_action(type: StringName) -> bool:
	for action_index in range(action_list.size()):
		if action_list[action_index].type == type:
			return true
	return false

func flush() -> void:
	action_list.clear()
	
func _process(delta: float) -> void:
	for action in action_list:
		action.time_since_pressed += delta
		
		if action.time_since_pressed - action.time_held >= buffer_time:
			action_list.erase(action) # should not work usually since itterable
