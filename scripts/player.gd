extends CharacterBody2D

# signals
signal stamina_changed(stamina: float)

# public attributes
@export var player = {
	"Player": "cheeto",
	"Health": 100,
	"Stamina": 100,
	"Walk Speed": 400.0,
	"Sprint Speed": 800.0,
	"Jump Speed": -600.0,
}

@export var foo: ItemData
func _ready():
	$"Inventory Data".add_item(foo, 5)

# constants
const MAX_STAMINA = 100
const STAMINA_DRAIN = 10

# variables
var walk_speed = player["Walk Speed"]
var sprint_speed = player["Sprint Speed"]
var jump_velocity = player["Jump Speed"]
var stamina = player["Stamina"]
var current_speed = 400.0

# main funcs
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if Input.is_action_just_pressed("space") and is_on_floor():
		velocity.y = jump_velocity
			
	if Input.is_action_just_released("space") and velocity.y < 0:
		velocity.y = 0
		
	var direction = 0.0
	if Input.is_action_pressed("left"):
		direction -= 1.0
	if Input.is_action_pressed("right"):
		direction += 1.0
		
	
	if Input.is_action_pressed("sprint") and direction != 0.0 and stamina > 0.0:
		current_speed = sprint_speed
		stamina = max(0.0, stamina - STAMINA_DRAIN * delta)
		stamina_changed.emit(stamina)
	else:
		current_speed = walk_speed
		
		if not Input.is_action_pressed("sprint") and stamina < MAX_STAMINA:
			stamina = min(MAX_STAMINA, stamina + STAMINA_DRAIN * delta)
			stamina_changed.emit(stamina)
			
	velocity.x = current_speed * direction 
	move_and_slide()
		
