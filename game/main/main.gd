extends Node2D

# constants
const UI: PackedScene = preload("res://UI/UI/UI.tscn")
const WorldDropArea: PackedScene = preload("res://game/baseitem/world_drop_area.tscn")
const Hotbar: PackedScene = preload("res://UI/hotbar/Hotbar.tscn")
const Inventory: PackedScene = preload("res://UI/inventory/Inventory.tscn")


const Player: PackedScene = preload("res://characters/player/Player.tscn")
const Level: PackedScene = preload("res://game/level/Level.tscn")
const Stamina: PackedScene = preload("res://UI/UI/stamina_label.tscn")



var ui_instance: Node = null
var worlddroparea_instance: Node = null
var hotbar_instance: Node = null
var inventory_instance: Node = null
var saved_scroll_offset: Vector2 = Vector2.ZERO


var level_instance: Node = null
var player_instance: Node = null
var stamina_instance: Node = null



# godot built ins
func _ready() -> void:	
	BackpackState.add_item(preload("res://items/feed/mre.tres"), 2)
	BackpackState.add_item(preload("res://items/weaponry/melee/stick.tres"), 2)
	BackpackState.add_item(preload("res://items/weaponry/throwable/snow_ball.tres"), 2)
	BackpackState.add_item(preload("res://items/heal/bandage.tres"), 1)
	BackpackState.add_item(preload("res://items/weaponry/ranged/gun.tres"), 1)
	
	ui_instance = UI.instantiate()
	$HUD.add_child(ui_instance)
	
	GameState.scavenge.connect(start_game_scene)
	GameState.end_game.connect(end_game_scene)
	PlayerState.stamina_changed.connect(_on_player_stamina_changed)

	# instantiate items
	
# links to stamina changed signal, see player.gd
func _on_player_stamina_changed(stamina: int) -> void:
	stamina_instance.get_node("Label").text = "Stamina: " + str(stamina)
	
func end_game_scene(toggle: bool):
	print("Main recieved the end game command! deleting game...")
	player_instance.queue_free()
	level_instance.queue_free()
	stamina_instance.queue_free()
	worlddroparea_instance.queue_free()
	hotbar_instance.queue_free()
	inventory_instance.queue_free()
	ui_instance = UI.instantiate()
	
	$HUD.add_child(ui_instance)
	
	
func start_game_scene(toggle: bool):
	print("Main received the button press! emitting start_game command ")
	ui_instance.queue_free()
	player_instance = Player.instantiate()
	level_instance = Level.instantiate()
	stamina_instance = Stamina.instantiate()
	worlddroparea_instance = WorldDropArea.instantiate()
	hotbar_instance = Hotbar.instantiate()
	inventory_instance = Inventory.instantiate()
	
	
	add_child(player_instance)
	add_child(level_instance)
	
	$HUD.add_child(worlddroparea_instance)
	$HUD.add_child(stamina_instance)
	$HUD.add_child(inventory_instance)
	$HUD.add_child(hotbar_instance)
