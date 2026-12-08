extends Area2D

@export var camera: Camera2D
@export_group("Area Size")
@export var half_width: float = 80
@export var half_height: float = 72


func _on_body_entered(body: Node2D) -> void:
	camera.limit_bottom = position.y - half_height
	camera.limit_top = position.y + half_height
	camera.limit_left = position.x - half_width
	camera.limit_right = position.x + half_width
