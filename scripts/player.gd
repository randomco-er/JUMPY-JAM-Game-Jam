extends CharacterBody2D

# signals
signal stamina_changed(stamina: float)

# constants
const MAX_STAMINA: float = 100.0
const STAMINA_DRAIN: float = 10.0

# export vars
@export var walk_speed: float = 400.0
@export var sprint_speed: float = 600.0
@export var jump_velocity: float = -400.0
@export var stamina: float = 100.0
@export var facing = 0

# variables
var ledge_jump = false
var ready_player = false

# godot built-ins
func _ready() -> void:
	# give the user 5 "foo" on start; debug reasons
	BackpackState.add_item(foo, 5)
	GameState.start_game.connect(start_player)
	
func start_player(toggle: bool):
	if toggle:
		ready_player = true
		print('recieved start game command')
	
	
var current_speed: float = 400.0
var display_stamina: float = 100.0

# godot built-ins
func _ready() -> void:
	BackpackState.itemTossed.connect(_on_item_tossed)

func _physics_process(delta: float) -> void:
	if ready_player:
		# local var declaraion
		# -1 for left, 1 for right
		var direction: float = 0.0
		
		# apply gravity if in air, otherwise gravity would build up
		if not is_on_floor():
			velocity += get_gravity() * delta
		
	if direction:
		facing = direction
		
	# validates if moving, holding sprint, and still have stamina left
	if Input.is_action_pressed("sprint") and direction != 0.0 and stamina > 0.0:
		# changing current speed; don't use walk_speed player attribute because we don't want that to change
		current_speed = sprint_speed # sprint speed; not constant because alias for player attribute
		
		# method of preventing stamina from going below 0
		stamina = max(0.0, stamina - STAMINA_DRAIN * delta)
		display_stamina = stamina
		stamina_changed.emit(display_stamina) # emit after stamina change
	else:
		if is_on_floor():
			current_speed = walk_speed # same as sprint_speed, just walk speed attribute
			
		# left and right input mapping, default is arrow keys
		if Input.is_action_pressed("left"):
			direction -= 1.0
		if Input.is_action_pressed("right"):
			direction += 1.0
			
		# validates if moving, holding sprint, and still have stamina left
		if Input.is_action_pressed("sprint") and direction != 0.0 and stamina > 0.0:
			# changing current speed; don't use walk_speed player attribute because we don't want that to change
			current_speed = sprint_speed # sprint speed; not constant because alias for player attribute
			
			# method of preventing stamina from going below 0
			stamina = max(0.0, stamina - STAMINA_DRAIN * delta)
			display_stamina = stamina
			stamina_changed.emit(display_stamina) # emit after stamina change
		else:
			if is_on_floor():
				current_speed = walk_speed # same as sprint_speed, just walk speed attribute
				
			stamina = max(0.0, stamina - STAMINA_DRAIN * 2 * delta)
			stamina_changed.emit(stamina)
		elif $PushbackTimer.is_stopped(): # user has control of the player
			if $LeftCheck.is_colliding():
				velocity.y = -150.0
				velocity.x = 500.0 # push right (away from left wall)
				$PushbackTimer.start() # temporarily givs the script control of the player's velocity
			elif $RightCheck.is_colliding():
				velocity.y = -150.0
				velocity.x = -500.0 # push left (away from right wall)
				$PushbackTimer.start() # temporarily givs the script control of the player's velocity

		# using is_action_pressed() instead of is_action_just_pressed() so you can hold space
		if Input.is_action_pressed("space") and can_jump() and ledge_jump == false:
			velocity.y = jump_velocity
			
		# if releasing prematurely, cut vertical velocity to allow for falling quicker
		if Input.is_action_just_released("space") and velocity.y < 0.0 and ledge_jump == false:
			velocity.y = 0.0
		if is_on_floor():
			ledge_jump = false
			
		# horizontal movement
		if $PushbackTimer.is_stopped() and $LedgeTimer.is_stopped(): # if the pushback is done, we hand back control to the user
			velocity.x = current_speed * direction
			
		move_and_slide()	 
		
		if was_on_floor and not is_on_floor():
			$CoyoteTimer.start()
		
	# horizontal movement
	if $PushbackTimer.is_stopped() and $LedgeTimer.is_stopped(): # if the pushback is done, we hand back control to the user
		velocity.x = current_speed * direction
		
	move_and_slide()	 
	
	if was_on_floor and not is_on_floor():
		$CoyoteTimer.start()
	
func _on_item_tossed(item_id: StringName):
	const base_item: PackedScene = preload("res://scenes/BaseItem.tscn")
	var resource = BackpackState.item_ref.get(item_id)
	var item = base_item.instantiate()
	item.item_data = resource
	item.quantity = 1
	item.position = Vector2(position.x + 75 * facing, position.y)
	item.linear_velocity = Vector2(300 * facing, -300)
	item.angular_velocity = 15.0
	get_parent().add_child(item)
			
func can_jump():
	if is_on_floor() or not $"CoyoteTimer".is_stopped():
		return true
	return false
