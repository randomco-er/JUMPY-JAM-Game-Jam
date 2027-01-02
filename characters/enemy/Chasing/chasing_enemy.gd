extends CharacterBody2D


const SPEED = 280.0
const JUMP_SPEED = -400

@onready var player := get_tree().get_first_node_in_group("Player") as CharacterBody2D
@onready var sprite: AnimatedSprite2D = $Sprite
@onready var detection: Area2D = $Detection
@onready var wall_check: RayCast2D = $WallCheck
@onready var health : int = 100

var within_range: bool = false
var within_rangeDAMAGE: bool = false
var alerted : bool = false

func _ready():
	$DamageTimer.start()
	$DamageTimer.paused = true

func _physics_process(delta: float) -> void:
	$Control/ProgressBar.value = health
	
	if not is_on_floor():
		velocity += get_gravity() * delta
		sprite.play("falling")
		
	var facing := -1 if sprite.flip_h else 1
	
	wall_check.target_position.x = 25 if facing == 1 else -25
	if wall_check.is_colliding() and is_on_floor():
		velocity.y = JUMP_SPEED

	var direction := (player.global_position - global_position).normalized() as Vector2
	
	if direction and (alerted or (within_range and player_in_view(facing))) :
		velocity.x = direction.x * SPEED
		sprite.play("huss", 1.5)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		sprite.play("idle")

	if velocity.x > 0:
		sprite.flip_h = false
		$Damage.scale.x = 1
	else:
		sprite.flip_h = true
		$Damage.scale.x = -1
		

	move_and_slide()
	
	if within_rangeDAMAGE:
		$DamageTimer.paused = false
	else:
		$DamageTimer.stop()
		
	if health <=0:
		queue_free()
		
	
	
func _on_detection_body_entered(body: Node2D) -> void:
		within_range = true
		print('detected')
func _on_detection_body_exited(body: Node2D) -> void:
		within_range = false

func player_in_view(facing):
	var forward := Vector2.RIGHT.rotated(global_rotation) * facing as Vector2
	var to_player := global_position.direction_to(player.global_position) as Vector2
	return forward.dot(to_player) > -0.3 as bool


func _on_damage_timer_timeout() -> void:
	if within_rangeDAMAGE:
		PlayerState.health_change(-10)


func _on_damage_body_entered(body: Node2D) -> void:
		PlayerState.health_change(-10)
		within_rangeDAMAGE = true
		$DamageTimer.start()

func _on_damage_body_exited(body: Node2D) -> void:
	within_rangeDAMAGE = false
	
