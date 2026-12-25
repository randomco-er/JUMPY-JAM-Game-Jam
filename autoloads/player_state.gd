extends Node

@export var player_data = {
	"player": "cheeto",
	"health": 100,
	"hunger": 100,
}

func damage(amount: float):
	if amount >= player_data.health:
		player_data.health = 0
		return false
		
	player_data.health -= amount
	return true
	
func is_alive():
	return player_data.health > 0
	
func get_health():
	return player_data.health
	
func get_hunger():
	return player_data.hunger
	
func heal(amount: float):
	player_data.health = max(100, player_data.health + amount)
	return true

func starve(amount: float):
	if amount >= player_data.hunger:
		player_data.hunger = 0
		return false
		
	player_data.hunger -= amount
	return true
	
func eat(amount: float):
	player_data.hunger = max(100, player_data.hunger + amount)
	return true
