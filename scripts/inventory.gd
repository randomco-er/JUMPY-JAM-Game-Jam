extends Control

const item_template: PackedScene = preload("res://scenes/InventoryItem.tscn")
@onready var container = $"Backdrop Container/MarginContainer/VBoxContainer/Inventory"
@onready var counter = $"Backdrop Container/MarginContainer/VBoxContainer/Maximum Count"

func _ready() ->  void:
	Events.invChange.connect(_on_inventory_change)

func clear_inventory() -> void:
	for child in container.get_children():
		child.queue_free()

func _on_inventory_change(inventory: Dictionary, total: int) -> void:
	clear_inventory()
	print(inventory)
	
	for item in inventory.values():
		var item_data: ItemData = item.itemData
		var template = item_template.instantiate()
		print(item_data)
		container.add_child(template)
		template.setup(item_data, item.amount)
		counter.text = str(total) + "/8"
