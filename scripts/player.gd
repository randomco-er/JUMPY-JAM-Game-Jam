extends CharacterBody2D

# signals
signal stamina_changed(stamina: float)

# constants
const MAX_STAMINA: float = 100.0
const STAMINA_DRAIN: float = 10.0

# exported vars
@export var player: Dictionary = {
	"Player": "cheeto",
	"Health": 100,
	"Stamina": 100,
	"Walk Speed": 400.0,
	"Sprint Speed": 600.0,
	"Jump Speed": -400.0,
}
@export var foo: ItemData

# variables
var walk_speed: float = player["Walk Speed"]
var sprint_speed: float = player["Sprint Speed"]
var jump_velocity: float = player["Jump Speed"]
var stamina: float = player["Stamina"]
var current_speed: float = 400.0
var ledge_jump = false

# godot built-ins
func _ready() -> void:
	# give the user 5 "foo" on start; debug reasons
	$"InventoryData".add_item(foo, 5)
	get_node("../").toss_item.connect(_on_item_tossed)

func _on_item_tossed(item):
		const base_item: PackedScene = preload("res://scenes/BaseItem.tscn")
		var tossed_item = base_item.instantiate()
		tossed_item.item_data = preload("res://items/stick.tres")
		tossed_item.quantity = 1
		tossed_item.position = position
		get_parent().add_child(tossed_item)
	
func _physics_process(delta: float) -> void:
	# local var declaraion
	# -1 for left, 1 for right
	var direction: float = 0.0
	
	# apply gravity if in air, otherwise gravity would build up
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# using is_action_pressed() instead of is_action_just_pressed() so you can hold space
	if Input.is_action_pressed("space") and can_jump() and ledge_jump == false:
		velocity.y = jump_velocity
		
	# if releasing prematurely, cut vertical velocity to allow for falling quicker
	if Input.is_action_just_released("space") and velocity.y < 0.0 and ledge_jump == false:
		velocity.y = 0.0
		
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
		stamina_changed.emit(stamina) # emit after stamina change
	else:
		if is_on_floor():
			current_speed = walk_speed # same as sprint_speed, just walk speed attribute
			
			# stamina regain
			if not Input.is_action_pressed("sprint") and stamina < MAX_STAMINA:
				# clamping to max stamina if it goes over
				stamina = min(MAX_STAMINA, stamina + STAMINA_DRAIN * delta)
				stamina_changed.emit(stamina) # emit after stamina change
				
	# tracking if recently left floor
	var was_on_floor = is_on_floor()
			
	
	#ledge jump mechanic
	if $WallCheck.is_colliding() and not $FloorCheck.is_colliding():
		if stamina > 0:
			#print("hanging on ledge")
			ledge_jump = true
			ledge_jump_func()
			stamina = max(0.0, stamina - STAMINA_DRAIN * 3 * delta)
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
	
		#remove below if you want to control jump height via timing of space key
	if is_on_floor():
		ledge_jump = false
		

		
	# horizontal movement
	if $PushbackTimer.is_stopped() or $LedgeTimer.is_stopped(): # if the pushback is done, we hand back control to the user
		velocity.x = current_speed * direction
		
	move_and_slide()	 
	
	if was_on_floor and not is_on_floor():
		$CoyoteTimer.start()

func ledge_jump_func():
	print('called func')
	if Input.is_action_just_pressed("space") and $LedgeTimer.is_stopped() and stamina >0 :
			#print("jumpin")
			velocity.y = current_speed * -3
			$LedgeTimer.start()
	print('end func')
			
func can_jump():
	if is_on_floor() or not $"CoyoteTimer".is_stopped():
		return true
	return false
