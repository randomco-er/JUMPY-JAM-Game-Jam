extends Node

@export var player_name: StringName = "cheeto"
@export var health: float = 100.0
@export var hunger: float = 100.0
@export var player_speed: int = 1 #USE WHEN THE PLAYER HAS A VEHICLE TO MOVE THE BG FASTER
@export var equipped_item: ItemData

signal stamina_changed(stamina: float)
signal health_changed(health: float)
signal equipped(item: ItemData)
signal render_image(item: ItemData)

	
func equip(item: ItemData):
	equipped_item = item
	equipped.emit(item)
	
func dequip():
	equipped_item = null
	equipped.emit(null)
	
func is_alive():
	return health > 0
	
func get_health():
	return health
	
func get_hunger():
	return hunger
	
func health_change(amount: float):
	health += amount
	#if health > 100:
		#health = 100
	if health <0:
		health = 0
	print(health)
	PlayerState.health_changed.emit(health)
		

func hunger_change(amount: float):
	hunger += amount
	if hunger > 100:
		hunger = 100
	if hunger <0:
		hunger = 0
		
