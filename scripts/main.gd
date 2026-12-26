extends Node2D

# constants
const item_template: PackedScene = preload("res://scenes/InventoryItem.tscn")

# godot built ins
func _ready() -> void:	
	
	GameState.scavenge.connect(start_game_scene)

	# instantiate items
	for i in range(5):
		const base_item: PackedScene = preload("res://scenes/BaseItem.tscn")
		var stick_item = base_item.instantiate()
		stick_item.item_data = preload("res://items/stick.tres")
		stick_item.quantity = i
		stick_item.position = Vector2(500 + i*300, 100)
		add_child(stick_item)
	
func _ready() -> void:
	BackpackState.add_item(preload("res://items/snow_ball.tres"), 2)
	BackpackState.add_item(preload("res://items/stick.tres"), 1)
	BackpackState.add_item(preload("res://items/consumable/steak.tres"), 1)
	
# links to stamina changed signal, see player.gd
func _on_player_stamina_changed(stamina: int) -> void:
	$"UserInterface/StaminaLabel".text = "Stamina: " + str(stamina)
	
func start_game_scene(toggle: bool):
	print("Main received the button press! emitting start_game command ")
	GameState.start_game.emit(toggle)
	
