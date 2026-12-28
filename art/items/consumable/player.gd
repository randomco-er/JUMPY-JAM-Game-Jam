extends CharacterBody2D

# signals

# constants
const MAX_STAMINA: float = 100.0
const STAMINA_DRAIN: float = 10.0

# export vars
@export var walk_speed: float = 250.0
@export var sprint_speed: float = 450
@export var jump_velocity: float = -400.0
@export var stamina: float = 100.0
@export var facing = 0

# variables
var ledge_jump = false
var current_speed: float = 400.0
var display_stamina: float = 100.0

# godot built-ins
func _ready() -> void:
	print(BackpackState.inventory)
	
	
func start_player(toggle: bool):
	if toggle:
		print('recieved start game command')
	
	
func _physics_process(delta: float) -> void:
		# local var declaraion
		# -1 for left, 1 for right
		var direction: float = 0.0
		
		# apply gravity if in air, otherwise gravity would build up
		
		
		
			
		# left and right input mapping, default is arrow keys
		if Input.is_action_pressed("left"):
			direction -= 1.0
			facing = -1.0
			$Sprite.flip_h = true
			
		if Input.is_action_pressed("right"):
			direction += 1.0
			facing = 1.0
			$Sprite.flip_h = false
			
		if velocity.x == 0:
			$Sprite.play("idle")
		else:
			$Sprite.play("huss")
			
			
		# validates if moving, holding sprint, and still have stamina left
		if Input.is_action_pressed("sprint") and direction != 0.0 and stamina > 0.0:
			# changing current speed; don't use walk_speed player attribute because we don't want that to change
			current_speed = sprint_speed # sprint speed; not constant because alias for player attribute
			
			# method of preventing stamina from going below 0
			stamina = max(0.0, stamina - STAMINA_DRAIN * delta)
			display_stamina = stamina
			PlayerState.stamina_changed.emit(display_stamina) # emit after stamina change
			$Sprite.play("huss", 2.0)
		else:
			if is_on_floor():
				current_speed = walk_speed # same as sprint_speed, just walk speed attribute
				
				# stamina regain
				if not Input.is_action_pressed("sprint") and stamina < MAX_STAMINA:
					# clamping to max stamina if it goes over
					stamina = min(MAX_STAMINA, stamina + STAMINA_DRAIN * delta)
					
			display_stamina = min(MAX_STAMINA, stamina + STAMINA_DRAIN * delta)
			PlayerState.stamina_changed.emit(display_stamina) # emit after stamina change
					
		if not is_on_floor():
			velocity += get_gravity() * delta
			$Sprite.play('jump')
			
		# tracking if recently left floor
		var was_on_floor = is_on_floor()
				
		'''
			#ledge jump mechanic
		if $WallCheck.is_colliding() and not $FloorCheck.is_colliding():
			if stamina > 0:
				#print("hanging on ledge")
				ledge_jump = true
			
				if Input.is_action_just_pressed("space") and $LedgeTimer.is_stopped() and stamina >0 :
					if direction == 0.0:
						velocity.y = 0.0
						velocity.y = current_speed * -2
					else:
						velocity.y = current_speed * -1.4
					$LedgeTimer.start()
					
				stamina = max(0.0, stamina - STAMINA_DRAIN * 2 * delta)
				PlayerState.stamina_changed.emit(stamina)
			elif $PushbackTimer.is_stopped(): # user has control of the player
				if $LeftCheck.is_colliding():
					velocity.y = -150.0
					velocity.x = 500.0 # push right (away from left wall)
					$PushbackTimer.start() # temporarily givs the script control of the player's velocity
				elif $RightCheck.is_colliding():
					velocity.y = -150.0
					velocity.x = -500.0 # push left (away from right wall)
					$PushbackTimer.start() # temporarily givs the script control of the player's velocity
		
			#remove below if you want to control jump height via timing of space key
		'''

		# using is_action_pressed() instead of is_action_just_pressed() so you can hold space
		if Input.is_action_pressed("space") and can_jump() and ledge_jump == false:
			velocity.y = jump_velocity
			
		# if releasing prematurely, cut vertical velocity to allow for falling quicker
		if Input.is_action_just_released("space") and velocity.y < 0.0 and ledge_jump == false:
			velocity.y = 0.0
		if is_on_floor():
			ledge_jump = false
			
		# horizontal movement
		
		velocity.x = current_speed * direction
			
		move_and_slide()	 
		
		if was_on_floor and not is_on_floor():
			$CoyoteTimer.start()
		
			
func can_jump():
	if is_on_floor() or not $"CoyoteTimer".is_stopped():
		return true
	return false
	
