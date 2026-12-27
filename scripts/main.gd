extends Node2D

# constants
const UI: PackedScene = preload("res://scenes/InGameUI.tscn")
const WorldDropArea: PackedScene = preload("res://scenes/world_drop_area.tscn")
const Hotbar: PackedScene = preload("res://scenes/Hotbar.tscn")
const Inventory: PackedScene = preload("res://scenes/Inventory.tscn")



const Player: PackedScene = preload("res://scenes/Player.tscn")
const Level: PackedScene = preload("res://scenes/Level.tscn")
const Stamina: PackedScene = preload("res://scenes/stamina_label.tscn")



var ui_instance: Node = null
var worlddroparea_instance: Node = null
var hotbar_instance: Node = null
var inventory_instance: Node = null



var level_instance: Node = null
var player_instance: Node = null
var stamina_instance: Node = null



# godot built ins
func _ready() -> void:	
	BackpackState.add_item(preload("res://items/feed/mre.tres"), 2)
	BackpackState.add_item(preload("res://items/stick.tres"), 2)
	BackpackState.add_item(preload("res://items/weaponry/snow_ball.tres"), 2)
	BackpackState.add_item(preload("res://items/heal/bandage.tres"), 1)
	BackpackState.add_item(preload("res://items/heal/med_kit.tres"), 1)
	
	inventory_instance = Inventory.instantiate()
	ui_instance = UI.instantiate()
	$HUD.add_child(inventory_instance)
	$HUD.add_child(ui_instance)
	
	GameState.scavenge.connect(start_game_scene)
	PlayerState.stamina_changed.connect(_on_player_stamina_changed)

	# instantiate items
	'''for i in range(5):
		const base_item: PackedScene = preload("res://scenes/BaseItem.tscn")
		var stick_item = base_item.instantiate()
		stick_item.item_data = preload("res://items/stick.tres")
		stick_item.quantity = i
		stick_item.position = Vector2(500 + i*300, 100)
		add_child(stick_item)'''
	
# links to stamina changed signal, see player.gd
func _on_player_stamina_changed(stamina: int) -> void:
	stamina_instance.get_node("Label").text = "Stamina: " + str(stamina)
	
func start_game_scene(toggle: bool):
	print("Main received the button press! emitting start_game command ")
	ui_instance.queue_free()
	player_instance = Player.instantiate()
	level_instance = Level.instantiate()
	stamina_instance = Stamina.instantiate()
	worlddroparea_instance = WorldDropArea.instantiate()
	hotbar_instance = Hotbar.instantiate()
	
	
	
	add_child(player_instance)
	add_child(level_instance)
	
	$HUD.add_child(worlddroparea_instance)
	$HUD.add_child(inventory_instance)
	$HUD.add_child(hotbar_instance)
	
	$HUD.add_child(stamina_instance)
