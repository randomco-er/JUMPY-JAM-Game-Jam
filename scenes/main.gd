extends Node2D

# inventory
@onready var INVENTORY_UI = $"User Interface/Inventory"
@onready var inventory_home = INVENTORY_UI.position

var inventory_open = false
var inventory_tween: Tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
	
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
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("inventory_toggle"):
		toggle_inventory()
	
func _on_player_stamina_changed(stamina: int) -> void:
	$"User Interface/StaminaLabel".text = "Stamina: " + str(stamina)
