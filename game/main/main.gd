extends Node2D

# constants
const MainMenu: PackedScene = preload("res://UI/UI/main_menu/main_menu.tscn")
const UI: PackedScene = preload("res://UI/UI/UI.tscn")
const WorldDropArea: PackedScene = preload("res://game/baseitem/world_drop_area.tscn")
const Hotbar: PackedScene = preload("res://UI/hotbar/Hotbar.tscn")
const Inventory: PackedScene = preload("res://UI/inventory/Inventory.tscn")


const Player: PackedScene = preload("res://characters/player/Player.tscn")
const Stamina: PackedScene = preload("res://UI/UI/status/stamina/stamina_label.tscn")
const Health : PackedScene = preload("res://UI/UI/status/health/health_label.tscn")
const DEATH_MESSAGE: PackedScene = preload("uid://b8rp71r6vu5gv")


var mainmenu_instance: Node = null
var ui_instance: Node = null
var worlddroparea_instance: Node = null
var hotbar_instance: Node = null
var inventory_instance: Node = null
var saved_scroll_offset: Vector2 = Vector2.ZERO


var level_instance: Node = null
var player_instance: Node = null
var stamina_instance: Node = null
var health_instance: Node = null

var scene_dir = "res://game/level/levels/"
const LEVELS: Array[PackedScene] = [
	preload("res://game/level/levels/Level1.tscn"),
	preload("res://game/level/levels/Level2.tscn"),
	preload("res://game/level/levels/Level3.tscn")
]

# godot built ins
func _ready() -> void:	
	BackpackState.add_item(preload("res://items/feed/mre.tres"), 1)
	BackpackState.add_item(preload("res://items/heal/bandage.tres"), 1)
	BackpackState.add_item(preload("res://items/weaponry/throwable/snow_ball.tres"), 1)
	BackpackState.add_item(preload("res://items/weaponry/ranged/gun.tres"), 1)
	BackpackState.add_item(preload("res://items/weaponry/melee/stick.tres"), 1)
	
	mainmenu_instance = MainMenu.instantiate()
	
	$HUD.add_child(mainmenu_instance)
	
	
	GameState.scavenge.connect(start_game_scene)
	GameState.start_ui.connect(start_ui)
	GameState.main_menu.connect(start_main_menu)
	
	#PlayerState.health_changed.connect(DEATH.bind("YOU DIED"))
	
#func _process(delta: float) -> void:
#	if GameState.progress >= 101:
#		DEATH(100, "YOU WIN")
	
#func DEATH(_health, text):
#	if PlayerState.get_health() <= 0 or GameState.progress >= 101:
#		for child in get_children():
#			if child.name == "HUD":
#				for HUD_child in child.get_children():
#					HUD_child.queue_free()
#				continue
#			child.queue_free()
#		for i in range(8):
#			BackpackState.remove_item(i)
#		PlayerState.health = 100
#		PlayerState.hunger = 100
#		PlayerState.dequip()
#		HotbarState.set_melee_slot(null)
#		HotbarState.set_ranged_slot(null)
#		HotbarState.set_throwable_slot(null)
#		GameState.progress = 0
#		GameState.just_scavenged = false
		
		#var instance = DEATH_MESSAGE.instantiate()
		#instance.get_node("Label").text = text
		#$HUD.add_child(instance)
		#await get_tree().create_timer(3).timeout
		#instance.queue_free()
		#_ready()
	
# links to stamina changed signal, see player.gd
func _on_player_stamina_changed(stamina: int) -> void:
	stamina_instance.get_node("Label").text = "Stamina: " + str(stamina)
	
func _on_player_health_changed(health:int):
	if health_instance:
		health_instance.get_node("Label").text = "Health: " + str(health)	
	
func start_main_menu(toggle: bool):
	print('Main recieved the main menu command! starting main menu...')
	if ui_instance != null:
		ui_instance.queue_free()
	mainmenu_instance = MainMenu.instantiate()
	
	$HUD.add_child(mainmenu_instance)
	
func start_ui(toggle: bool):
	print("Main recieved the start ui command! starting ui...")
	if player_instance != null:
		PlayerState.stamina_changed.disconnect(_on_player_stamina_changed)
		PlayerState.health_changed.disconnect(_on_player_health_changed)
		player_instance.queue_free()
		level_instance.queue_free()
		stamina_instance.queue_free()
		health_instance.queue_free()
		worlddroparea_instance.queue_free()
		hotbar_instance.queue_free()
		inventory_instance.queue_free()
		
	if mainmenu_instance != null:
		mainmenu_instance.queue_free()
	ui_instance = UI.instantiate()
	
	$HUD.add_child(ui_instance)
	
	
func start_game_scene(toggle: bool):
	print("Main received the start game scene command! starting game.. ")
	PlayerState.stamina_changed.connect(_on_player_stamina_changed)
	PlayerState.health_changed.connect(_on_player_health_changed)
	ui_instance.queue_free()
	player_instance = Player.instantiate()
	GameState.level_scene = LEVELS.pick_random()
	level_instance = GameState.level_scene.instantiate()
	stamina_instance = Stamina.instantiate()
	health_instance = Health.instantiate()
	worlddroparea_instance = WorldDropArea.instantiate()
	hotbar_instance = Hotbar.instantiate()
	inventory_instance = Inventory.instantiate()
	
	
	add_child(player_instance)
	add_child(level_instance)
	
	$HUD.add_child(worlddroparea_instance)
	$HUD.add_child(stamina_instance)
	$HUD.add_child(health_instance)
	$HUD.add_child(inventory_instance)
	$HUD.add_child(hotbar_instance)
	
	health_instance.get_node("Label").text = "Health: " + str(int(PlayerState.health))	
