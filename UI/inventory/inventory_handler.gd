extends Control

# onready vars
@onready var inventory_home: Vector2 = position

# variables	
var inventory_open: bool = true
var inventory_tween: Tween
		
func _ready() -> void:
	toggle_inventory()

func toggle_inventory() -> void:
	inventory_open = not inventory_open # toggle inventory_open setting
	
	# kill tween (animation) if toggled during movement to feel more responsive
	if inventory_tween and inventory_tween.is_running():
		inventory_tween.kill()
		
	# create animation
	inventory_tween = create_tween()
	inventory_tween.set_trans(Tween.TRANS_QUAD) # set movement function
	inventory_tween.set_ease(Tween.EASE_IN_OUT) # set easing biases

	if inventory_open:
		visible = true
		
		# tween into open position and assign visibility
		inventory_tween.tween_property(self, "position", inventory_home, 0.25)
	else:
		# tween into closed position (offscreen) and assign visibility
		var offscreen: Vector2 = inventory_home + Vector2(position.x, size.y)
		inventory_tween.tween_property(self, "position", offscreen, 0.25)
		inventory_tween.tween_callback(func(): visible = false)
		
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory_toggle"):
		toggle_inventory()
