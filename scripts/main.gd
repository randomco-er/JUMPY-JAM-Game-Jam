extends Node2D

# signal
signal toss_item(item: PanelContainer)

# constants
const item_template: PackedScene = preload("res://scenes/InventoryItem.tscn")

# onready vars
@onready var inventory_ui: Control = $"UserInterface/Inventory"
@onready var inventory_home: Vector2 = inventory_ui.position
@onready var item_container: Container = $"UserInterface/Inventory/BackdropContainer/MarginContainer/VBoxContainer/Inventory"
@onready var total_counter: Label = $"UserInterface/Inventory/BackdropContainer/MarginContainer/VBoxContainer/HBoxContainer/MaximumCount"
@onready var toss_button: BaseButton = $UserInterface/Inventory/BackdropContainer/MarginContainer/VBoxContainer/HBoxContainer/Toss

# variables
var inventory_open: bool = false
var inventory_tween: Tween

# godot built ins
func _ready() -> void:
	
	# connecting inventory data outside of current scene (no ui option?)
	$"Player/InventoryData".invChange.connect(_on_inventory_change)
	toss_button.pressed.connect(_on_toss_pressed)
	# initialize inventory on start, bypassing race conditions
	_on_inventory_change($"Player/InventoryData".inventory, $"Player/InventoryData".get_total_items())
	
	# instantiate items
	for i in range(5):
		const base_item: PackedScene = preload("res://scenes/BaseItem.tscn")
		var stick_item = base_item.instantiate()
		stick_item.item_data = preload("res://items/stick.tres")
		stick_item.quantity = i
		stick_item.position = Vector2(500 + i*300, 100)
		add_child(stick_item)
	
func _process(_delta: float) -> void:
	# inventory toggle mapping default set to tab
	if Input.is_action_just_pressed("inventory_toggle"):
		toggle_inventory()
	
func _on_inventory_change(inventory: Dictionary, total: int) -> void:
	# redraw inventory every update; (could be optimized?)
	
	var checked_items = clear_inventory() # destroy all children in item_countainer
	
	# if inventory empty, ignore checks
	if not inventory:
		total_counter.text = "0/8"
		return
	
	# fetch all item_id's
	for item: Dictionary in inventory.values():
		var item_data: ItemData = item.itemData # custom ItemData payload, held in item_data.gd
		var template: Variant = item_template.instantiate() # create from ui element template for itemData
		item_container.add_child(template) # parent instantiated template under item container
		template.setup(item_data, item.amount) # template setup, see inventory_item.gd
		if item_data.name in checked_items:
			template.get_node("MarginContainer/HBoxContainer/Selection").button_pressed = true
		total_counter.text = str(total) + "/8" # update full inventory text
	
# links to stamina changed signal, see player.gd
func _on_player_stamina_changed(stamina: int) -> void:
	$"UserInterface/StaminaLabel".text = "Stamina: " + str(stamina)
	
func _on_toss_pressed():
	for item in get_selected_items():
		toss_item.emit(item)
	
func get_selected_items():
	var selected_items: Array = []
	for child: Node in item_container.get_children():
		var selection_box: CheckBox = child.get_node("MarginContainer/HBoxContainer/Selection")
		if selection_box.button_pressed:
			selected_items.append(child)
	return selected_items
	
func clear_inventory() -> Array:
	# get all children in the item_container and delete on next safe frame
	var checked: Array
	for child: Node in item_container.get_children():
		if child.get_node("MarginContainer/HBoxContainer/Selection").button_pressed:
			checked.append(child.get_node("MarginContainer/HBoxContainer/Name").text)
		child.queue_free()
	return checked
	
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
		inventory_ui.visible = true
		inventory_tween.tween_property(inventory_ui, "position", inventory_home, 0.25)
	else:
		# tween into closed position (offscreen) and assign visibility
		var offscreen: Vector2 = inventory_home + Vector2(inventory_ui.size.x, 0)
		inventory_tween.tween_property(inventory_ui, "position", offscreen, 0.25)
		
		# callback to only hide visibility when animation ends (so you can see it tween)
		inventory_tween.tween_callback(func() -> void: inventory_ui.visible = false)
