extends Area2D


@onready var game_manager: Control = %GameManager


func _on_body_entered(body: Node2D) -> void:
	save_system.current_data.set("gloves", true)
	audio_manager.play_sfx("Sword", 0.0, position)
	if body.has_method("obtain_gloves"):
		body.call_deferred("obtain_gloves")
	game_manager.obtain_gloves()
	queue_free()
