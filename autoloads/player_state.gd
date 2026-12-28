extends Node

@export var player_name: StringName = "cheeto"
@export var health: float = 100.0
@export var hunger: float = 100.0
@export var player_speed: int = 1 #USE WHEN THE PLAYER HAS A VEHICLE TO MOVE THE BG FASTER
signal stamina_changed(stamina: float)

'''func damage(amount: float):
	if amount >= health:
		health = 0
		return false
		
	health -= amount
	return true'''
func is_alive():
	return health > 0
	
func get_health():
	return health
	
func get_hunger():
	return hunger
	
func health_change(amount: float):
	health += amount
	if health > 100:
		health = 100
	if health <0:
		health = 0
		

func hunger_change(amount: float):
	hunger += amount
	if hunger > 100:
		hunger = 100
	if hunger <0:
		hunger = 0
		
