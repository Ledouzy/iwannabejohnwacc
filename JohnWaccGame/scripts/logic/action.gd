class_name Action extends Node

var type: StringName # type of action being performed
var time_since_pressed: float = 0.0
var time_held: float = 0.0
var pressed: bool

func _init(_type: StringName, _pressed: bool) -> void:
	type = _type
	pressed = _pressed
	
