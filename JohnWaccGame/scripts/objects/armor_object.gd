extends Area2D


@onready var game_manager: Control = %GameManager


func _on_body_entered(body: Node2D) -> void:
	save_system.current_data.set("armor", true)
	audio_manager.play_sfx("Sword", 0.0, position)
	if body.has_method("obtain_armor"):
		body.call_deferred("obtain_armor")
	game_manager.obtain_armor()
	queue_free()
