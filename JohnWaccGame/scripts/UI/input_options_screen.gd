extends Control

#  are we remapping right now
var is_remapping = false
# the action we are remapping
var action_to_remap = null
# the button of the action that we're remapping
var remapping_button = null

# the scene for the input remapping button
@onready var input_button_scene = preload("res://scenes/UI/input_button.tscn")

# the place where we put our actions to remap
@onready var action_list = $UI_elements/VBoxContainer2/VBoxContainer/MarginContainer/ScrollContainer/ActionList
# the back button
@onready var back_button: Button = $UI_elements/VBoxContainer2/VBoxContainer/HBoxContainer/BackButton
@onready var reset_button: base_button = $UI_elements/VBoxContainer2/VBoxContainer/HBoxContainer/ResetButton
@onready var scroll_container: ScrollContainer = $UI_elements/VBoxContainer2/VBoxContainer/MarginContainer/ScrollContainer


# the dictionary for the inputs and what they correspond to
var input_actions = {
	"up": "Up",
	"down": "Down",
	"left": "Left",
	"right": "Right",
	"run": "Run",
	"jump": "Jump",
	"attack": "Attack",
	"pick": "Pick/Throw",
	"interact": "Interact",
	"hookshot": "Hookshot",
	"door": "Open Door",
}

var keys = {
	"Left Mouse Button": "Left Click",
	"Middle Mouse Button": "Middle Click",
	"Right Mouse Button": "Right Click",
	"Joypad Button 0 (Bottom Action, Sony Cross, Xbox A, Nintendo B)": "Pad Bottom",
	"Joypad Button 1 (Right Action, Sony Circle, Xbox B, Nintendo A)": "Pad Right",
	"Joypad Button 2 (Left Action, Sony Square, Xbox X, Nintendo Y)": "Pad Left",
	"Joypad Button 3 (Top Action, Sony Triangle, Xbox Y, Nintendo X)": "Pad Top",
	"Joypad Button 4 (Back, Sony Select, Xbox Back, Nintendo -)": "Pad Back",
	"Joypad Button 5 (Guide, Sony PS, Xbox Home)": "Pad Guide",
	"Joypad Button 6 (Start, Xbox Menu, Nintendo +)": "Pad Start",
	"Joypad Button 7 (Left Stick, Sony L3, Xbox L/LS)": "Pad LS",
	"Joypad Button 8 (Right Stick, Sony R3, Xbox R/RS)": "Pad RS",
	"Joypad Button 9 (Left Shoulder, Sony L1, Xbox LB)": "Pad LB",
	"Joypad Button 10 (Right Shoulder, Sony R1, Xbox RB)": "Pad RB",
	"Joypad Button 11 (D-pad Up)": "D-pad Up",
	"Joypad Button 12 (D-pad Down)": "D-pad Down",
	"Joypad Button 13 (D-pad Left)": "D-pad Left",
	"Joypad Button 14 (D-pad Right)": "D-pad Right",
	"Joypad Button 15 (Xbox Share, PS5 Microphone, Nintendo Capture)": "Pad 15",
	"Joypad Button 16 (Xbox Paddle 1)": "Pad 16",
	"Joypad Button 17 (Xbox Paddle 2)": "Pad 17",
	"Joypad Button 18 (Xbox Paddle 3)": "Pad 18",
	"Joypad Button 19 (Xbox Paddle 4)": "Pad 19",
	"Joypad Button 20 (PS4/5 Touchpad)": "Pad 20",
	"Joypad Motion on Axis 0 (Left Stick X-Axis, Joystick 0 X-Axis) -": "LS Left",
	"Joypad Motion on Axis 0 (Left Stick X-Axis, Joystick 0 X-Axis) ": "LS Right",
	"Joypad Motion on Axis 1 (Left Stick Y-Axis, Joystick 0 Y-Axis) -": "LS Up",
	"Joypad Motion on Axis 1 (Left Stick Y-Axis, Joystick 0 Y-Axis) ": "LS Down",
	"Joypad Motion on Axis 2 (Right Stick X-Axis, Joystick 1 X-Axis) -": "RS Left",
	"Joypad Motion on Axis 2 (Right Stick X-Axis, Joystick 1 X-Axis) ": "RS Right",
	"Joypad Motion on Axis 3 (Right Stick Y-Axis, Joystick 1 Y-Axis) -": "RS Up",
	"Joypad Motion on Axis 3 (Right Stick Y-Axis, Joystick 1 Y-Axis) ": "RS Down",
	"Joypad Motion on Axis 4 (Joystick 2 X-Axis, Left Trigger, Sony L2, Xbox LT) ": "Pad LT",
	"Joypad Motion on Axis 5 (Joystick 2 Y-Axis, Right Trigger, Sony R2, Xbox RT) ": "Pad RT",
}

# give focus to the screen
func focused():
	self.get_parent().release_focus()
	back_button.grab_focus()

func _ready() -> void:
	reset_button.focus_neighbor_top = reset_button.get_path()
	reset_button.focus_neighbor_bottom = reset_button.get_path()
	# create the action list for remapping
	_create_action_list()
	
# see above n'wah
func _create_action_list():
	# get the list of inputs
	#InputMap.load_from_project_settings()
	global_manager.control_data.controls
	
	for item in action_list.get_children():
		# flushes the current action list
		item.queue_free()
		
	var prev = null
	
	
	for action in input_actions:
		# create a button and get the labels
		var button = input_button_scene.instantiate()
		var action_label = button.find_child("LabelAction")
		var input_label = button.find_child("LabelInput")
		
		# change the text for the action
		action_label.text = input_actions[action]
		
		# gets the events
		var events = InputMap.action_get_events(action)
		# for the name of the events, only get the first one, remove the suffixes, else change it to nothing
		if events.size() > 0:
			input_label.text = events[0].as_text().trim_suffix(" - Physical")
			# Change to the actual name without - physical
			input_label.text = events[0].as_text().trim_suffix(" - Physical")
			# Try splitting at with for joystick
			var text = events[0].as_text().rsplit("with", true, 1)[0]
			# Add a - to tell the direction of the axis
			if events[0] is InputEventJoypadMotion and events[0].axis_value < 0:
				text += "-"
			# Get the new key from the dicitonary
			text = keys.get(text) # For keys that are way too long of a name
			# If we did get a name, change it
			if text != null:
				input_label.text = text
		else:
			input_label.text = ""
			
		# add that button to the list
		action_list.add_child(button)
		# connect it to the action of rebinding
		button.pressed.connect(_on_input_button_pressed.bind(button, action))
		
		if prev == null:
			back_button.focus_neighbor_top = button.get_path()
			back_button.focus_neighbor_bottom = button.get_path()
			button.focus_neighbor_top = back_button.get_path()
			button.focus_neighbor_right = scroll_container.get_path()
		else:
			button.focus_neighbor_top = prev.get_path()
			prev.focus_neighbor_bottom = button.get_path()
			button.focus_neighbor_right = scroll_container.get_path()
		prev = button

	if prev != null:
		prev.focus_neighbor_bottom = back_button.get_path()

# upon pressing the button
func _on_input_button_pressed(button, action):
	# if we are not already remapping
	if !is_remapping:
		# we are remapping
		is_remapping = true
		# this is the action to remap
		action_to_remap = action
		# this is the button we are remapping to
		remapping_button = button
		# change the text to ...
		button.find_child("LabelInput").text = "..."

# on any input
func _input(event):
	# if we are remapping
	if is_remapping:
		# if the event is an inputeventkey or a mouse button
		if (event is InputEventKey || (event is InputEventMouseButton && event.pressed)) || event is InputEventJoypadButton || (event is InputEventJoypadMotion and abs(event.axis_value) > 0.10):
			# Turn double click into single click
			if event is InputEventMouseButton && event.double_click:
				event.double_click = false
			
			# erase the events already mapped
			InputMap.action_erase_events(action_to_remap)
			# add the new keybind to the events list for the action
			InputMap.action_add_event(action_to_remap, event)
			# update the action list
			_update_action_list(remapping_button, event)
			# save the data to settings
			#global_manager.save_inputs()
			
			# we are not remapping anymore
			is_remapping = false
			# remove the action and button that we are remapping to be sure
			action_to_remap = null
			remapping_button = null
			
			# make sure the event doesn't get detected by something else
			accept_event()
			
# update the action list to reflect the new event linked to the action
func _update_action_list(button, event):
	# Change to the actual name without - physical
	button.find_child("LabelInput").text = event.as_text().trim_suffix(" - Physical")
	# Try splitting at with for joystick
	var text = event.as_text().rsplit("with", true, 1)[0]
	# Add a - to tell the direction of the axis
	if event is InputEventJoypadMotion and event.axis_value < 0:
		text += "-"
	# Get the new key from the dicitonary
	text = keys.get(text) # For keys that are way too long of a name
	# If we did get a name, change it
	if text != null:
		button.find_child("LabelInput").text = text
	global_manager.save_inputs()

func _on_back_button_pressed() -> void:
	# can't go out of menu until we've finished remapping
	if !is_remapping: 
		# give focus to the parent and hide screen
		self.visible = false
		self.get_parent().focused()
		global_manager.save_inputs()

# if we reset, just give back the original action list
func _on_reset_button_pressed() -> void:
	InputMap.load_from_project_settings()
	global_manager.save_inputs()
	_create_action_list()
