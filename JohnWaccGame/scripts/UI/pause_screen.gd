extends Control


# is the menu opened
var opened : bool = false

# reference to the options screen
@onready var options_screen: Control = $options_screen
# reference to the resume button
@onready var resume_button: Button = $UI_elements/VBoxContainer2/MarginContainer/HBoxContainer/VBoxContainer/ResumeButton
# reference to the player
@onready var player = $"../../../Player"
# Objects the player has
@onready var gloves: TextureRect = $UI_elements/VBoxContainer2/MarginContainer/HBoxContainer/VBoxContainer2/Gloves
@onready var sword: TextureRect = $UI_elements/VBoxContainer2/MarginContainer/HBoxContainer/VBoxContainer2/Sword
@onready var hookshot: TextureRect = $UI_elements/VBoxContainer2/MarginContainer/HBoxContainer/VBoxContainer2/Hookshot
@onready var boots: TextureRect = $UI_elements/VBoxContainer2/MarginContainer/HBoxContainer/VBoxContainer2/Boots
@onready var armor: TextureRect = $UI_elements/VBoxContainer2/MarginContainer/HBoxContainer/VBoxContainer2/Armor
@onready var player_portrait: TextureRect = $UI_elements/VBoxContainer2/MarginContainer/HBoxContainer/VBoxContainer3/PlayerPortrait
@onready var player_sprite: TextureRect = $UI_elements/VBoxContainer2/MarginContainer/HBoxContainer/VBoxContainer3/PlayerSprite
const PLAYERUPGRADED = preload("uid://b1olflgpx4gwv")
const HIME = preload("uid://b1i41bnk6ocjh")
const LANCE = preload("uid://d2r3vne2x8g14")

func _ready() -> void:
	if save_system.current_data.get("jump_boots"):
		boots.visible = true
	if save_system.current_data.get("armor"):
		player_sprite.texture.set_atlas(PLAYERUPGRADED)
		armor.visible = true
	if save_system.current_data.get("hookshot"):
		hookshot.visible = true
	if save_system.current_data.get("sword"):
		sword.visible = true
	if save_system.current_data.get("gloves"):
		gloves.visible = true
		
	if save_system.current_data.get("name") == "Hime":
		player_sprite.texture.set_atlas(HIME)
		player_portrait.texture.set_region(Rect2(0,32,32,32))
		boots.texture.set_atlas(HIME)
		armor.texture.set_atlas(HIME)
		hookshot.texture.set_atlas(HIME)
		sword.texture.set_atlas(HIME)
		gloves.texture.set_atlas(HIME)
	elif save_system.current_data.get("name") == "Lance":
		player_sprite.texture.set_atlas(LANCE)
		player_portrait.texture.set_region(Rect2(0,64,32,32))
		boots.texture.set_atlas(LANCE)
		armor.texture.set_atlas(LANCE)
		hookshot.texture.set_atlas(LANCE)
		sword.texture.set_atlas(LANCE)
		gloves.texture.set_atlas(LANCE)


func obtain_sword():
	sword.visible = true
	
	
func obtain_gloves():
	gloves.visible = true
	
	
func obtain_boots():
	boots.visible = true
	
	
func obtain_hookshot():
	hookshot.visible = true
	
	
func obtain_armor():
	armor.visible = true


func focused():
	resume_button.grab_focus()


func _on_resume_button_pressed() -> void:
	# unpause the game and hide the screen
	get_tree().paused = false
	self.visible = false


func _on_option_button_pressed() -> void:
	# show the options screen and focus it
	options_screen.visible = true
	options_screen.focused()


func _on_title_button_pressed() -> void:
	# TODO: probably have a confirmation popup
	# unpause the game
	#get_tree().paused = false
	# load the title screen
	scene_manager.go_to_title(get_tree())


func _process(delta: float) -> void:
	# check for pause input
	if Input.is_action_just_pressed("pause"):
		if !opened:
			# if not opened, open it and focus the screen
			opened = true
			focused()
		else:
			# close the screen
			opened = false
			_on_resume_button_pressed()


func _on_retry_button_pressed() -> void:
	# reload the scene at the checkpoint and unpause the game
	scene_manager.reload_scene()
	#get_tree().paused = false
