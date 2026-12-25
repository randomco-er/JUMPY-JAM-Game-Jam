extends Node2D

# constants
const item_template: PackedScene = preload("res://scenes/InventoryItem.tscn")

@onready var inventory_ui = $"UserInterface/Inventory"
@onready var inventory_home = inventory_ui.position
@onready var container = $"UserInterface/Inventory/BackdropContainer/MarginContainer/VBoxContainer/Inventory"
@onready var counter = $"UserInterface/Inventory/BackdropContainer/MarginContainer/VBoxContainer/MaximumCount"

var inventory_open = false
var inventory_tween: Tween

func _ready() -> void:
	$"Player/InventoryData".invChange.connect(_on_inventory_change)
	_on_inventory_change($"Player/InventoryData".inventory, $"Player/InventoryData".get_total_items())
	
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("inventory_toggle"):
		toggle_inventory()
	
func _on_inventory_change(inventory: Dictionary, total: int) -> void:
	clear_inventory()
	
	if not inventory.values():
		counter.text = "0/8"
		return
	
	for item in inventory.values():
		var item_data: ItemData = item.itemData
		var template = item_template.instantiate()
		container.add_child(template)
		template.setup(item_data, item.amount)
		counter.text = str(total) + "/8"
		print(total)
	
func _on_player_stamina_changed(stamina: int) -> void:
	$"UserInterface/StaminaLabel".text = "Stamina: " + str(stamina)
	
func toggle_inventory():
	inventory_open = not inventory_open
	
	if inventory_tween and inventory_tween.is_running():
		inventory_tween.kill()
		
	inventory_tween = create_tween()
	inventory_tween.set_trans(Tween.TRANS_QUAD)
	inventory_tween.set_ease(Tween.EASE_IN_OUT)

	if inventory_open:
		inventory_ui.visible = true
		inventory_tween.tween_property(inventory_ui, "position", inventory_home, 0.25)
	else:
		var offscreen = inventory_home + Vector2(inventory_ui.size.x, 0)
		inventory_tween.tween_property(inventory_ui, "position", offscreen, 0.25)
		inventory_tween.tween_callback(func(): inventory_ui.visible = false)

func clear_inventory() -> void:
	for child in container.get_children():
		child.queue_free()
