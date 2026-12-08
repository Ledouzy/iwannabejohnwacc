extends Area2D

@export var camera: Camera2D

var top_limit
var bottom_limit
var left_limit
var right_limit

func _ready():
	# Store initial value
	top_limit = camera.limit_top
	bottom_limit = camera.limit_bottom
	left_limit = camera.limit_left
	right_limit = camera.limit_right
	

func _on_body_entered(body: Node2D) -> void:
	# restore initial value
	camera.limit_top = top_limit
	camera.limit_bottom = bottom_limit
	camera.limit_left = left_limit
	camera.limit_right = right_limit
