extends Node2D

@onready var player: CharacterBody2D = $".."
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
const PLAYER_ARMOR_ANIMATION_FRAMES = preload("uid://yaighsqc05lm")
const PLAYER_ANIMATION_FRAMES = preload("uid://b7holg3kx2pg6")
const HIME_ANIMATION_FRAMES = preload("uid://cm8lo7booid3h")

func change_to_armor_sprite():
	animated_sprite.sprite_frames = PLAYER_ARMOR_ANIMATION_FRAMES
	
func change_to_default_sprite():
	animated_sprite.sprite_frames = PLAYER_ANIMATION_FRAMES
	
func change_to_hime_sprite():
	animated_sprite.sprite_frames = HIME_ANIMATION_FRAMES

# play a sound by calling the audio manager
func play_sfx(sfx_name):
	audio_manager.play_sfx(sfx_name, 0, player.position)
