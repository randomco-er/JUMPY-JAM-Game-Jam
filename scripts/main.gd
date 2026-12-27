extends Node2D

# constants
const Player: PackedScene = preload("res://scenes/Player.tscn")
const Level: PackedScene = preload("res://scenes/Level.tscn")
const UI: PackedScene = preload("res://scenes/InGameUI.tscn")


# godot built ins
func _ready() -> void:	
	UI.instantiate()
	'''
	GameState.scavenge.connect(start_game_scene)

	# instantiate items
	for i in range(5):
		const base_item: PackedScene = preload("res://scenes/BaseItem.tscn")
		var stick_item = base_item.instantiate()
		stick_item.item_data = preload("res://items/stick.tres")
		stick_item.quantity = i
		stick_item.position = Vector2(500 + i*300, 100)
		add_child(stick_item)'''
	
# links to stamina changed signal, see player.gd
func _on_player_stamina_changed(stamina: int) -> void:
	$"UserInterface/StaminaLabel".text = "Stamina: " + str(stamina)
	
func start_game_scene(toggle: bool):
	print("Main received the button press! emitting start_game command ")
	$UserInterface.queue_free()
	
	GameState.start_game.emit(toggle)
	
