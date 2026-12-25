extends CharacterBody2D

@export var player = {
	"Player": "cheeto",
	"Health": 100,
	"Stamina": 100
}
@onready var INVENTORY_UI = get_node("../User Interface/Inventory")
@export var thing: ItemData

var speed = 400.0
var gravity = 980.0
var jump_velocity = -600.0
var sprint = 2
var stamina = player["Stamina"]
var temp_stamina = 0

func _ready():
	$InvDAT.add_item(thing, 7)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
		
	if Input.is_action_just_pressed("space") and is_on_floor():
		velocity.y = jump_velocity
	if Input.is_action_just_pressed("inventory_toggle"):
		INVENTORY_UI.visible = not INVENTORY_UI.visible
			
	if Input.is_action_just_released("space") and velocity.y < 0:
		velocity.y = 0
		
	var direction = 0.0
	if Input.is_action_pressed("left"):
		direction -= 1.0
	if Input.is_action_pressed("right"):
		direction += 1.0
		
		
	if Input.is_action_pressed('sprint'):
		if stamina > 30 and direction != 0.0:
			if Input.is_action_pressed('space'):
				temp_stamina += 0.5
				direction *= sprint
				if temp_stamina > stamina:
					direction /=2
			else:
				stamina -= 0.5
				direction *= sprint
	else:
		if stamina < 100 and direction == 0.0 and is_on_floor():
			stamina -= temp_stamina
			temp_stamina = 0
			stamina +=0.25
			if stamina <0:
				stamina = 0
	velocity.x = speed * direction 
	#print(stamina)
	move_and_slide()
