extends Control

# onready vars
@onready var inventory_home: Vector2 = position
@onready var item_container: Container = $"BackdropContainer/MarginContainer/VBoxContainer/Inventory"
@onready var total_counter: Label = $"BackdropContainer/MarginContainer/VBoxContainer/HBoxContainer/MaximumCount"

# variables
var inventory_open: bool = false
var inventory_tween: Tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# connecting inventory data outside of current scene (no ui option?)
	BackpackState.invChange.connect(_on_inventory_changed)
	# initialize inventory on start, bypassing race conditions
	_on_inventory_changed(BackpackState.inventory)
	
func _on_inventory_changed(inventory: Dictionary) -> void:
	print("stuff")
	# redraw inventory every update; (could be optimized?)
	clear_inventory() # destroy all children in item_countainer
	
	# if inventory empty, ignore checks
	if not inventory:
		total_counter.text = "0/8"
		return
	
	# fetch all item_id's
	for item: Dictionary in inventory.values():
		InventoryItem.setup(item_container, item.itemData)

func clear_inventory() -> void:
	# get all children in the item_container and delete on next safe frame
	for child: Node in item_container.get_children():
		child.queue_free()
		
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
		# tween into open position and assign visibility
		visible = true
		inventory_tween.tween_property(self, "position", inventory_home, 0.25)
	else:
		# tween into closed position (offscreen) and assign visibility
		var offscreen: Vector2 = inventory_home + Vector2(size.x, 0)
		inventory_tween.tween_property(self, "position", offscreen, 0.25)
		
		# callback to only hide visibility when animation ends (so you can see it tween)
		inventory_tween.tween_callback(func() -> void: visible = false)
		
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory_toggle"):
		toggle_inventory()
