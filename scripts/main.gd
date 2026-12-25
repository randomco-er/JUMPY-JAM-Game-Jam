extends Node2D

# constants
const item_template: PackedScene = preload("res://scenes/InventoryItem.tscn")

# godot built ins
func _ready() -> void:	
	# instantiate items
	for i in range(5):
		const base_item: PackedScene = preload("res://scenes/BaseItem.tscn")
		var stick_item = base_item.instantiate()
		stick_item.item_data = preload("res://items/stick.tres")
		stick_item.quantity = i
		stick_item.position = Vector2(500 + i*300, 100)
		add_child(stick_item)
	
# links to stamina changed signal, see player.gd
func _on_player_stamina_changed(stamina: int) -> void:
	$"UserInterface/StaminaLabel".text = "Stamina: " + str(stamina)
