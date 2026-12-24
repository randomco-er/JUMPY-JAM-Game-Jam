extends CharacterBody2D

@export var test_item: ItemData

var speed = 400.0
var gravity = 980.0
var jump_velocity = -400.0

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
		
	if Input.is_action_just_pressed("space") and is_on_floor():
		velocity.y = jump_velocity
		
	var direction = 0.0
	if Input.is_action_pressed("left"):
		direction -= 1.0
	if Input.is_action_pressed("right"):
		direction += 1.0
	
	velocity.x = speed * direction 
	move_and_slide()
