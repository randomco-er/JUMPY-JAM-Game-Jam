extends CharacterBody2D


var speed = 400
var direction = Vector2.ZERO


func _physics_process(delta: float) -> void:
	direction = Input.get_vector("left", "right", "up", "down")
	velocity= speed * direction 
	move_and_slide()
