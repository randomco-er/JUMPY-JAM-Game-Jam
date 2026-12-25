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

# inventory
@onready var INVENTORY_UI = get_node("../User Interface/Inventory")
@onready var inventory_home = INVENTORY_UI.position

# constants
const MAX_STAMINA = 100
const STAMINA_DRAIN = 10

# variables
var walk_speed = player["Walk Speed"]
var sprint_speed = player["Sprint Speed"]
var jump_velocity = player["Jump Speed"]
var stamina = player["Stamina"]
var current_speed = 400.0

var inventory_open = false
var inventory_tween: Tween

# helper funcs
func toggle_inventory():
	inventory_open = not inventory_open
	
	if inventory_tween and inventory_tween.is_running():
		inventory_tween.kill()
		
	inventory_tween = create_tween()
	inventory_tween.set_trans(Tween.TRANS_QUAD)
	inventory_tween.set_ease(Tween.EASE_IN_OUT)

	if inventory_open:
		INVENTORY_UI.visible = true
		inventory_tween.tween_property(INVENTORY_UI, "position", inventory_home, 0.25)
	else:
		var offscreen = inventory_home + Vector2(INVENTORY_UI.size.x, 0)
		inventory_tween.tween_property(INVENTORY_UI, "position", offscreen, 0.25)
		inventory_tween.tween_callback(func(): INVENTORY_UI.visible = false)

# main funcs
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if Input.is_action_just_pressed("space") and is_on_floor():
		velocity.y = jump_velocity
	if Input.is_action_just_pressed("inventory_toggle"):
		toggle_inventory()
			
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
	print(stamina)
	move_and_slide()
		
