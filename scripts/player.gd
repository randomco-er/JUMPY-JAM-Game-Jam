extends CharacterBody2D

@export var player = {
	"Player": "cheeto",
	"Health": 100,
	"Stamina": 100
}
@onready var INVENTORY_UI = get_node("../CanvasLayer/Inventory")

var speed = 400.0
var gravity = 980.0
var jump_velocity = -600.0
var sprint = 2

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
		
	if Input.is_action_just_pressed("space") and is_on_floor():
		velocity.y = jump_velocity
	if Input.is_action_just_pressed("inventory_toggle"):
		INVENTORY_UI.visible = not INVENTORY_UI.visible
			
	var direction = 0.0
	if Input.is_action_pressed("left"):
		direction -= 1.0
	if Input.is_action_pressed("right"):
		direction += 1.0
	if Input.is_action_pressed('sprint'):
		direction *= sprint
		
	velocity.x = speed * direction 
	move_and_slide()
