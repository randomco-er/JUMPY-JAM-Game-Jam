extends CharacterBody2D

@export var player = {
	"Player": "cheeto",
	"Health": 100,
	"Stamina": 100
}

var speed = 400.0
var gravity = 980.0
var jump_velocity = -600.0
var sprint = 2
var stamina = player["Stamina"]

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
		
	if Input.is_action_just_pressed("space") and is_on_floor():
		velocity.y = jump_velocity
	if Input.is_action_just_released("space") and velocity.y < 0:
		velocity.y = 0
		
	var direction = 0.0
	if Input.is_action_pressed("left"):
		direction -= 1.0
	if Input.is_action_pressed("right"):
		direction += 1.0
		
		
	if Input.is_action_pressed('sprint') and stamina > 30 and direction != 0.0:
		stamina -=1
		direction *= sprint
		print(stamina)
	else:
		if stamina < 100 and direction == 0.0:
			stamina +=1
			print(stamina)
	velocity.x = speed * direction 
	move_and_slide()
