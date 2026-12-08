extends Area2D


@onready var game_manager: Control = %GameManager


func _on_body_entered(body: Node2D) -> void:
	save_system.current_data.set("hookshot", true)
	audio_manager.play_sfx("Sword", 0.0, position)
	if body.has_method("obtain_hookshot"):
		body.call_deferred("obtain_hookshot")
	game_manager.obtain_hookshot()
	queue_free()
