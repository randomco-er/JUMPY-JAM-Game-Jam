extends Node

@export var player_name: StringName = "cheeto"
@export var health: float = 100.0
@export var hunger: float = 100.0

func damage(amount: float):
	if amount >= health:
		health = 0
		return false
		
	health -= amount
	return true
	
func is_alive():
	return health > 0
	
func get_health():
	return health
	
func get_hunger():
	return hunger
	
func heal(amount: float):
	health = max(100, health + amount)
	return true

func starve(amount: float):
	if amount >= hunger:
		hunger = 0
		return false
		
	hunger -= amount
	return true
	
func eat(amount: float):
	hunger = max(100, hunger + amount)
	return true
