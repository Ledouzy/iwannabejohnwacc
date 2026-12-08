extends CharacterBody2D
class_name player_topdown

# Movement Parameters
# Speed
@export_group("Movement")
@export var SPEED = 500 ## base speed value
@export var SPEED_CAP = 120
@export var WALK_CAP = 40
@export var RUN_CAP = 80
@export var RUN_MULT = 1.5 ## Sprint multiplier
# pushing blocks
@export var push_force = 10.0
# deadzone
@export var deadzone = 0.25 ## min value before input is registered
# stats
@export_group("HP")
@export var MAX_HEALTH = 6 ## max hp
@export var dead = false # indicates that the player is dead
# Jump
#@export var JUMP_VELOCITY = -200.0 ## How high you jump
#@export var MAX_FALL_VELOCITY = 300 ## How fast you fall
@export var MAX_JUMPS = 1 ## number of jumps        

@export var MAXCOYOTETIME = .14 # max time in air before we can't jump anymore

# Equipment/Items
var has_sword = false
var has_hookshot = false
var has_armor = false
var has_gloves = false

var speedMult = 1.0 ## mults the speed by this constant, changes if sprinting
var coyote_timer = 0
var can_jump = true

# direction
var dir = 1 # direction of the player (N-0,E-1,S-2,W-3)
var side_dir = 1 # act as the old dir did
var lock_direction = false
var cant_jump = false

var invulnerable = false

# pickup/throw objects
var pickedUp # stores the object that you picked up

# hookshot
var hookshot_cling = false
var hookshot_active = false

# animation flags
var jumpanim = false # play the animation once
var shruganim = false # play the animation once
var deathanim = false # play the animation once
var pickupanim = false # will change to pickup variants of animations
var pushanim = false # indicates that we are pushing a block right now
var waitforanimationend = false # stop other animations from playing until finished with current
var skipMoveProcess = false # stop the calculations for user input movement, letting only gravity affect player

# initialize at runtime
@onready var jumps = MAX_JUMPS # number of jumps left
@onready var health = MAX_HEALTH # number of hits before dying
# Component references
@onready var damage_timer: Timer = $PlayerBody/DamageTimer ## invulnerability frames basically
@onready var player_body: CharacterBody2D = $"."
@onready var animated_sprite: AnimatedSprite2D = $PlayerBody/AnimatedSprite2D
@onready var throw_raycast_down: RayCast2D = $PlayerBody/ThrowRaycastDown
@onready var throw_raycast_up: RayCast2D = $PlayerBody/ThrowRaycastUp
@onready var throw_raycast_side: RayCast2D = $PlayerBody/ThrowRaycastSide
@onready var death_timer: Timer = $PlayerBody/DeathTimer
@onready var animation_player: AnimationPlayer = $PlayerBody/AnimationPlayer
@onready var blink_animation_player: AnimationPlayer = $PlayerBody/BlinkAnimationPlayer
@onready var camera: Camera2D = $"../Camera2D"
@onready var player: Node2D = $PlayerBody


# ready just for camera lmao
func _ready() -> void:
	# Set up player using data in the save file
	MAX_HEALTH = save_system.current_data.get("MAX_HP")
	if save_system.current_data.get("jump_boots"):
		obtain_boots()
	if save_system.current_data.get("armor"):
		obtain_armor()
	if save_system.current_data.get("hookshot"):
		obtain_hookshot()
	if save_system.current_data.get("sword"):
		obtain_sword()
	if save_system.current_data.get("gloves"):
		obtain_gloves()
	if save_system.current_data.get("name") == "Hime":
		player.change_to_hime_sprite()
	elif save_system.current_data.get("name") == "Lance":
		player.change_to_lance_sprite()
	
	# disable camera smoothing and set the camera to the player's location
	camera.position_smoothing_enabled = false
	camera.position = self.position
	
	# make sure one frame occurs with the position not smoothed
	await get_tree().create_timer(0.1).timeout
	# re-enable camera smoothing
	camera.position_smoothing_enabled = true
	
	# I think this enable top down movement irc
	motion_mode = MOTION_MODE_FLOATING
	
	# check if sprint is being held
	if Input.is_action_pressed("run"):
		# updates the speed multiplier with run speed
		speedMult = RUN_MULT


## Getter: returns value of dead, i.e. is player dead or not
func is_dead() -> bool:
	return dead


## Setter: Set the bools for true so that we can call from other scripts
func set_dead():
	play_sfx("Death")
	animation_player.play("death")
	# set health to 0 so it doesn't look weird
	health = 0
	# we are dead
	dead = true 
	
	# stop movement
	velocity = Vector2(0,0)
	
	# we play death animation
	
	deathanim = true 
	print("You died!") # debug message
	
	# start the (2) seconds timer before reload
	death_timer.start()


## get value of health
func get_health() -> int:
	return health
	
	
## change value of health
func set_health(i: int):
	health = min(i, MAX_HEALTH)


## get value of MAX_HEALTH
func get_max_health() -> int:
	return MAX_HEALTH


func obtain_sword():
	has_sword = true
	
	
func obtain_gloves():
	has_gloves = true
	

func obtain_boots():
	MAX_JUMPS = 2


func obtain_hookshot():
	has_hookshot = true
	
	
func obtain_armor():
	if save_system.current_data.get("name") != "Hime" and save_system.current_data.get("name") != "Lance":
		player.change_to_armor_sprite()
	has_armor = true
	

## when death timer runs out, reload current scene
func _on_death_timer_timeout() -> void:
	save_system.checkpoint_load(self)
	scene_manager.reload_scene()


## proccess taking damage
func take_damage(damage,direction) -> void:
	# check if we are still in invulnerability frames
	if !invulnerable:
		# set invulnerable
		invulnerable = true
		
		# make us not collide with enemies 
		player_body.collision_mask = 0b001
		player_body.collision_layer = 0b11001000
		
		# start invulnerability timer
		damage_timer.start()
		
		# apply knockback
		velocity = 60*direction
		
		# deal damage
		health -= damage
		health = max(health,0)
		
		# check if below 0
		if health <= 0:
			# death if below 0
			set_dead()
		else:
			# plays damage animation
			animated_sprite.play("TakeDamage")
			play_sfx("Damage")
			
			# stop movement and lock until animation end
			skipMoveProcess = true
			waitforanimationend = true
			await animated_sprite.animation_finished
			# resume normal movement
			skipMoveProcess = false
			waitforanimationend = false
			
			# make the player blink
			blink_animation_player.play("blink")
			
			# wait until blinking ends
			await blink_animation_player.animation_finished
			
		# set mask back to collide with enemies
		player_body.collision_mask = 0b101
		player_body.collision_layer = 0b11001010


# increase the health of the player by the amount specified
func heal_damage(heal_amount) -> void:
	play_sfx("Heal")
	health = min(health+heal_amount, MAX_HEALTH)
	

# set the player's health to max
func set_health_to_max():
	play_sfx("Heal")
	health = MAX_HEALTH


# when damage timer timeouts, removes invulnerability
func _on_damage_timer_timeout() -> void:
	invulnerable = false


## returns the direction, it's called dir since direction already existed
func get_direction() -> int:
	return dir


## handles picking up objects and enemies
func pickUp(pickDirection: int) -> bool:
	# get the enemy or object right below the player
	var object
	
	# get the object on the direction we are facing
	match pickDirection:
		0: # Up
			object = throw_raycast_up.get_collider()
		1: # right
			object = throw_raycast_side.get_collider()
		2: # down
			object = throw_raycast_down.get_collider()
		3: # left
			object = throw_raycast_side.get_collider()
		_:
			print("Error: Direction is not between 0 and 3.")
			# for safety
			object = throw_raycast_down.get_collider()
	
	# check if that object exists and that it can be pickedUp
	# TODO: change so it checks for class throwable when that class is added
	
	# check if we picked up something
	if object == null:
		# we didn't, return false
		return false
		
	# if it doesn't have method picked up, check it's parent
	if !object.has_method("pickedUp"):
		object = object.get_parent()
	# if it has the method, call it
	if object.has_method("pickedUp"):
		# call the pickedUp method on the object
		object.call("pickedUp", self)
		
		# set the pickedUp field to the object we picked up
		pickedUp = object
		return true
		
	return false


## Handles throwing objects and enemies
func throw() -> void:
	# check first if we do have an item that we picked up, and check if that method does have a thrown method
	# TODO: change so it checks for class throwable when that class is added
	if pickedUp == null:
		# if we don't have something picked up, just return
		return
	if pickedUp.has_method("thrown"):
		play_sfx("Throw")
		# call the thrown method on the object
		pickedUp.call("thrown")


## TODO: Implement as xy spring, add other code for z spring
## Handles jumping on springs
func spring_jump(jump_height):
	# updates the velocity
	jumps -= 1
	velocity += jump_height
	
	# cap the velocity so that we don't go too far up
	velocity.y = max(jump_height.y*1.25, velocity.y)
	
	# if we don't have any jumps left
	if jumps == 0:
		# don't check if we're on the floor since we're on a spring
		#skipisonfloor = true
		# we are doing a spring jump so skip things that don't need to be used
		#springjump = true
		await get_tree().create_timer(0.01).timeout
		# reactive the check for on the floor after .01 seconds to not fuck things up
		#skipisonfloor = false


## Handles the playing of animations not specific to an action
func process_animation(direction_x, direction_y) -> void:
	# grounded animation
	# if we are not moving, play the idle animation
	if direction_x == 0 && direction_y == 0:
		if (pickupanim):
			shruganim = false
			match dir:
				# Down
				2:
					animated_sprite.play("PickupIdleFront")
				# Right
				1:
					animated_sprite.play("PickupIdleSide")
				# Up
				0:
					animated_sprite.play("PickupIdleBack")
				# Left
				3:
					animated_sprite.play("PickupIdleSide")
				# Error
				_:
					print("Error: Direction isn't between 0 and 3")
		elif !shruganim and !hookshot_cling and !hookshot_active:
			# if we are holding an object/enemy, play the variant
			match dir:
				# Down
				2:
					animated_sprite.play("IdleFront")
				# Right
				1:
					animated_sprite.play("IdleSide")
				# Up
				0:
					animated_sprite.play("IdleBack")
				# Left
				3:
					animated_sprite.play("IdleSide")
				# Error
				_:
					print("Error: Direction isn't between 0 and 3")
	# else, we are moving, play the walk animation
	else:
		shruganim = false
		# if we are holding an object/enemy, play the variant
		if (pickupanim):
			match dir:
				# Down
				2:
					animated_sprite.play("PickupWalkFront")
				# Right
				1:
					animated_sprite.play("PickupWalkSide")
				# Up
				0:
					animated_sprite.play("PickupWalkBack")
				# Left
				3:
					animated_sprite.play("PickupWalkSide")
				# Error
				_:
					print("Error: Direction isn't between 0 and 3")
		else:
			shruganim = false
			match dir:
				# Down
				2:
					if pushanim:
						animated_sprite.play("PushFront")
					else:
						animated_sprite.play("WalkFront")
				# Right
				1:
					if pushanim:
						animated_sprite.play("PushSide")
					else:
						animated_sprite.play("WalkSide")
				# Up
				0:
					if pushanim:
						animated_sprite.play("PushBack")
					else:
						animated_sprite.play("WalkBack")
				# Left
				3:
					if pushanim:
						animated_sprite.play("PushSide")
					else:
						animated_sprite.play("WalkSide")
				# Error
				_:
					print("Error: Direction isn't between 0 and 3")


## process pushing blocks
func collision_handler() -> bool:
	# initialise to fall pushing
	var pushing = false
	
	# https://forum.godotengine.org/t/need-an-easy-solution-to-top-down-block-pushing-being-buggy/104033
	# for every collision with the characterbody
	for i in get_slide_collision_count():
		# get the object colliding
		var c = get_slide_collision(i)
		
		# if it is a rigidbody
		if c.get_collider() is RigidBody2D:
			# the direction we're pushing is the normal between us and that object
			var collision_direction = -c.get_normal()
			# the impulse direction (?) is 0 (i'm guessing it's the force direction)
			var impulse_direction = Vector2.ZERO
			
			# Check whether collision is from the left/right or top/bottom
			if abs(collision_direction.x) > abs(collision_direction.y):
				# Collision direction is left/right
				if collision_direction.x < 0:
					impulse_direction = Vector2(-1, 0)
				else:
					impulse_direction = Vector2(1, 0)
			else:
				# Collision direction is up/down
				if collision_direction.y < 0:
					impulse_direction = Vector2(0,-1)
				else:
					impulse_direction = Vector2(0, 1)
			
			# apply the force to the object
			c.get_collider().apply_central_impulse(impulse_direction * push_force)
			
			# we are pushing the object
			pushing = true
			
	# returns whether we are pushing or not
	return pushing


## call at fixed interval for physics calculations
func _physics_process(delta: float) -> void:
	# When dead
	if (dead):
		# play the death animation once
		if (deathanim):
			animated_sprite.play("DeathTopdown")
			deathanim = false
			
		# lock movement and animation
		skipMoveProcess = true
		waitforanimationend = true
			
	#if is_on_floor():
	#	can_jump = true
	#	coyote_timer = 0
	#	jumps = MAX_JUMPS
		
	# Add the gravity.
	#if not is_on_floor():
		# coyote time aka jumping when leaving ground
	#	coyote_timer += delta
		
	#	if coyote_timer > MAXCOYOTETIME:
			# can't jump if we're in the air for too long
	#		if can_jump:
				# remove the jump since we're in the air
	#			jumps = min(jumps, MAX_JUMPS-1)
	#		can_jump = false
#		if velocity.y < MAX_FALL_VELOCITY:
#			velocity += get_gravity() * delta * 0.5

	# Jump Handling
	# If light tap, we decrease our velocity
	#if Input.is_action_just_released("jump") and velocity.y < 0 and !waitforanimationend:
		# updates the velocity
#		velocity.y = JUMP_VELOCITY * 0.25
	#	pass
	
	# If held, or first tapped we give full height, also handles multiple jumps
	#if Input.is_action_just_pressed("jump") and (can_jump or (jumps > 0)) and !waitforanimationend :
	#	# removes 1 jump to number of jumps (jumps variable)
	#	jumps -= 1
	#	#print("jumps: ",jumps)
	#	
	#	# play the jump sfx
	#	play_sfx("Jump")
	#	
		# updates the velocity
#		velocity.y = JUMP_VELOCITY
		
	# Handles PickUp objects and enemies
	if Input.is_action_just_pressed("pick") and pickupanim == false and !waitforanimationend and has_gloves:
		# indicates that we use pickup variants of animations
		pickupanim = true
		# prevent from jumping during animation
		cant_jump = true
		
		# stop animations and stop player from moving
		waitforanimationend = true
		skipMoveProcess = true
		
		# Play the animation for picking up
		match dir:
			# Down
			2:
				animated_sprite.play("PickupFront")
			# Right
			1:
				animated_sprite.play("PickupSide")
			# Up
			0:
				animated_sprite.play("PickupBack")
			# Left
			3:
				animated_sprite.play("PickupSide")
			# Error
			_:
				print("Error: Direction isn't between 0 and 3")
		
		# TODO: Add sfx for pickup
		
		# freezes the player in place for the duration of the animation
		velocity = Vector2(0,0)
		
		# waits for a fixed amount for the animation to play
		await animated_sprite.animation_finished
		
		# tries to pickUp the item right below us
		if !pickUp(dir):
			# if we did not pick anything up, or the object wasn't pickable (same shit really)
			# stop the animation
			pickupanim = false
			shruganim = true
			cant_jump = false
			
			# allows animation to play and player to move again
			waitforanimationend = false
			skipMoveProcess = false
			
			# makes the player shrug to waste his time
			animated_sprite.play("Shrug")
			
			# wait for shrug animation end
			await animated_sprite.animation_finished
			
			shruganim = false
			
		# allows animation to play and player to move again
		waitforanimationend = false
		skipMoveProcess = false
		cant_jump = false

	# Handles throwing objects and enemies
	if Input.is_action_just_pressed("pick") and pickupanim == true and !waitforanimationend and has_gloves:
		# indicate that we aren't holding anything anymore and locks animations
		pickupanim = false
		waitforanimationend = true
		
		# Play the throw animation
		match dir:
			0:
				animated_sprite.play("ThrowBack")
			1:
				animated_sprite.play("ThrowSide")
			2:
				animated_sprite.play("ThrowFront")
			3:
				animated_sprite.play("ThrowSide")
			_:
				print("Error: Dir is not between 0 and 3")
		
		
		# Throw the held object/enemy
		throw()
		
		# wait for throw to finish and then allows animation to play again
		await animated_sprite.animation_finished
		waitforanimationend = false
		
	# Handles attacking
	if Input.is_action_just_pressed("attack") and !waitforanimationend and !pickupanim and has_sword:
		# print("attack") # debug message
		
		# check for if we changed direction while we are attacking
		var changed_dir = side_dir
		# lock our direction
		lock_direction = true
		
		# play the attack animation and locks animation for the length of the animation
		if dir == 2:
			# print("down")
			# change the direction so the animation plays properly
			changed_dir = side_dir * -1
			player_body.scale.x = -1
			# plays the front attack animation
			animation_player.play("attackFront")
		elif dir == 0:
			# print("up")
			# change the direction so the animation plays properly
			#changed_dir = side_dir * -1
			#player_body.scale.x = -1
			# plays the back attack animation
			animation_player.play("attackBack")
		else:
			# print("other")
			# plays the side attack animation
			animation_player.play("attackSide")
		
		# wait for the end of animations before renabling jump animations or other shit
		waitforanimationend = true
		
		await animation_player.animation_finished
		
		waitforanimationend = false
		jumpanim = false
		
		# change back our direction to what it's supposed to be
		if changed_dir != side_dir:
			if side_dir == 1 or side_dir == -1:
				player_body.scale.x = -1
		
		# unlock our direction
		lock_direction = false
	
	# Get the input direction and handle the movement/deceleration.
	var direction : Vector2  = Input.get_vector("left","right","up","down", deadzone)

	direction = direction.normalized()
	
	# check if running
	if Input.is_action_just_pressed("run"):
		#print("running!") # debug message
		
		# updates the speed multiplier with run speed
		speedMult = RUN_MULT
		
	elif Input.is_action_just_released("run"):
		# defaults back to 1 speed multiplier
		velocity = velocity/speedMult
		speedMult = 1.0
		
	# check for the direction facing, if moving more on the x axis
	if abs(direction.x) > abs(direction.y):
		if direction.x > 0:
			# flip sprite if we changed direction.x
			if side_dir != 1 && !lock_direction:
				player_body.scale.x = -1
					
			# updates our direction.x
			dir = 1
			side_dir = 1
		
		elif direction.x < 0:
			# flip sprite if we changed direction.x
			if side_dir != -1 && !lock_direction:
				player_body.scale.x = -1
					
			# updates our direction.x
			dir = 3
			side_dir = -1
		
	# if moving more on the y axis
	elif abs(direction.x) <= abs(direction.y):
		if direction.x > 0:
			# flip sprite if we changed direction.x
			if side_dir != 1 && !lock_direction:
				player_body.scale.x = -1
			side_dir = 1
			
		elif direction.x < 0:
			# flip sprite if we changed direction.x
			if side_dir != -1 && !lock_direction:
				player_body.scale.x = -1
			side_dir = -1
			
		if direction.y > 0:
			dir = 2
		elif direction.y < 0:
			dir = 0
		
	# handles pushing blocks
	pushanim = collision_handler()
	
	# animation handling
	if !waitforanimationend:
		process_animation(direction.x, direction.y)
			
	if !skipMoveProcess:
		# if moving in x axis
		if direction.x:
			# if if we are moving or if we are below the walk cap and walking or below the run cap and running
			if (velocity.x * direction.x < 0) or (abs(velocity.x) < WALK_CAP * abs(direction.x)
			and speedMult == 1.0) or (abs(velocity.x) < RUN_CAP * abs(direction.x) and speedMult != 1.0):
				# add velocity each frame
				velocity.x += direction.x * SPEED * speedMult * delta
			
			# if velocity greater than 0, cap it to the speed cap
			if direction.x > 0:
				velocity.x = min(velocity.x, SPEED_CAP * speedMult * abs(direction.x))
			
			# if we are below 0, cap it to the speed cap in the other direction
			else:
				velocity.x = max(velocity.x, -SPEED_CAP * speedMult * abs(direction.x))
				
			# if over the speed cap, slow down until under
			if abs(velocity.x) > RUN_CAP * abs(direction.x):
				velocity.x -= direction.x * 1000 * delta
		# if not moving
		else:
			# apply friction
			velocity.x = move_toward(velocity.x, 0, SPEED*delta)
		
		# if moving in y axis
		if direction.y:
			# if if we are moving or if we are below the walk cap and walking or below the run cap and running
			if (velocity.y * direction.y < 0) or (abs(velocity.y) < WALK_CAP * abs(direction.y)
			 and speedMult == 1.0) or (abs(velocity.y) < RUN_CAP * abs(direction.y) and speedMult != 1.0):
				# add velocity each frame
				velocity.y += direction.y * SPEED * speedMult * delta
			
			# if velocity greater than 0, cap it to the speed cap
			if direction.y > 0:
				velocity.y = min(velocity.y, SPEED_CAP * speedMult * abs(direction.y))
			
			# if we are below 0, cap it to the speed cap in the other direction
			else:
				velocity.y = max(velocity.y, -SPEED_CAP * speedMult * abs(direction.y))
				
			# if over the speed cap, slow down until under
			if abs(velocity.y) > RUN_CAP * abs(direction.y):
				velocity.y -= direction.y * 1000 * delta
		# if not moving
		else:
			# apply friction
			velocity.y = move_toward(velocity.y, 0, SPEED*delta)
	
	# apply movement
	move_and_slide()

# play a sound by calling the audio manager
func play_sfx(sfx_name):
	audio_manager.play_sfx(sfx_name, 0, self.position)
