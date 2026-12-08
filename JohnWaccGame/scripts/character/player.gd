extends Node2D

@onready var player: CharacterBody2D = $".."
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var sword_sprite: AnimatedSprite2D = $SwordSprite

const PLAYER_ARMOR_ANIMATION_FRAMES = preload("uid://yaighsqc05lm")
const PLAYER_ANIMATION_FRAMES = preload("uid://b7holg3kx2pg6")
const HIME_ANIMATION_FRAMES = preload("uid://cm8lo7booid3h")
const PLAYER_SWORD_ANIMATION_FRAMES = preload("uid://cc3kgakv7ffql")
const HIME_SWORD_ANIMATION_FRAMES = preload("uid://sodefypoh6kn")
const PLAYER_ARMOR_SWORD_ANIMATION_FRAMES = preload("uid://bfikr5f7grpyk")
const LANCE_ANIMATION_FRAMES = preload("uid://b3vdq8bkudqo1")
const LANCE_SWORD_ANIMATION_FRAMES = preload("uid://s0c1ykf2ltg1")

func change_to_armor_sprite():
	animated_sprite.sprite_frames = PLAYER_ARMOR_ANIMATION_FRAMES
	sword_sprite.sprite_frames = PLAYER_SWORD_ANIMATION_FRAMES
	
func change_to_default_sprite():
	animated_sprite.sprite_frames = PLAYER_ANIMATION_FRAMES
	sword_sprite.sprite_frames = PLAYER_ARMOR_SWORD_ANIMATION_FRAMES
	
func change_to_hime_sprite():
	animated_sprite.sprite_frames = HIME_ANIMATION_FRAMES
	sword_sprite.sprite_frames = HIME_SWORD_ANIMATION_FRAMES
	
func change_to_lance_sprite():
	animated_sprite.sprite_frames = LANCE_ANIMATION_FRAMES
	sword_sprite.sprite_frames = LANCE_SWORD_ANIMATION_FRAMES

# play a sound by calling the audio manager
func play_sfx(sfx_name):
	audio_manager.play_sfx(sfx_name, 0, player.position)
