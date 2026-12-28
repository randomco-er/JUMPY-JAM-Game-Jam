extends CharacterBody2D


const SPEED = 280.0
const JUMP_SPEED = -400

@onready var player := get_tree().get_first_node_in_group("Player") as CharacterBody2D
@onready var sprite: AnimatedSprite2D = $Sprite
@onready var detection: Area2D = $Detection
@onready var health = 100
var alerted = false

var within_range: bool = false
var facing = 1

func _physics_process(delta: float) -> void:
	$Control/ProgressBar.value = health
	if not is_on_floor():
		velocity += get_gravity() * delta
		sprite.play("falling")
	else:
		sprite.play("idle")
		
	var direction := (player.global_position - global_position).normalized() as Vector2
	if player_in_view(facing):
		facing = direction.x
	
	if direction and within_range and player_in_view(facing):
		pass # do the shooting when he gets there
		
	velocity.x = move_toward(velocity.x, 0, SPEED)
	sprite.flip_h = facing < 0

	move_and_slide()
	
	if health <=0:
		queue_free()
		
func _on_detection_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		within_range = true


func _on_detection_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		within_range = false

func player_in_view(facing):
	var forward := Vector2.RIGHT.rotated(global_rotation) * facing as Vector2
	var to_player := global_position.direction_to(player.global_position) as Vector2
	return forward.dot(to_player) > -0.3 as bool
