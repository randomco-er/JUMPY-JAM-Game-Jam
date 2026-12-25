extends CharacterBody2D

@export var player = {
	"Player": "cheeto",
	"Health": 100,
	"Stamina": 100
}
@onready var INVENTORY_UI = get_node("../UserInterface/Inventory")

signal stamina_changed(stamina: float)

var sprint_speed = 800.0
var walk_speed = 400.0
var speed = 400.0
var gravity = 980.0
var jump_velocity = -600.0

var max_stamina = 100
var stamina = 100
var stamina_drain = 10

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
		
	
	if Input.is_action_pressed("sprint") and direction != 0.0 and stamina > 0.0:
		speed = sprint_speed
		stamina = max(0.0, stamina - stamina_drain * delta)
		stamina_changed.emit(stamina)
	else:
		speed = walk_speed
		
		if not Input.is_action_pressed("sprint") and stamina < max_stamina:
			stamina = min(max_stamina, stamina + stamina_drain * delta)
			stamina_changed.emit(stamina)
			
	velocity.x = speed * direction 
	move_and_slide()
		
