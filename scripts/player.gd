extends CharacterBody2D

@export var player = {
	"Player": "cheeto",
	"Health": 100,
	"Stamina": 100
}
@onready var INVENTORY_UI = get_node("../User Interface/Inventory")
@onready var inventory_home = INVENTORY_UI.position

signal stamina_changed(stamina: float)

var sprint_speed = 800.0
var walk_speed = 400.0
var stamina_drain = 10
var max_stamina = 100
var speed = 400.0
var gravity = 980.0
var jump_velocity = -600.0
var sprint = 2
var stamina = player["Stamina"]
var temp_stamina = 0


var inventory_open = false
var inventory_tween: Tween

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

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
		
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
		speed = sprint_speed
		stamina = max(0.0, stamina - stamina_drain * delta)
		stamina_changed.emit(stamina)
	else:
		speed = walk_speed
		
		if not Input.is_action_pressed("sprint") and stamina < max_stamina:
			stamina = min(max_stamina, stamina + stamina_drain * delta)
			stamina_changed.emit(stamina)
			
	velocity.x = speed * direction 
	print(stamina)
	move_and_slide()
		
