extends Node

@export var MAX_INVENTORY_SIZE = 8
@export var inventory: Dictionary = {}

func get_total_items() -> int:
	var total: int = 0
	for amount in inventory.values():
		total += amount
	return total
	
func add_item(item: ItemData, amount: int = 1) -> bool:
	if item == null or amount <= 0:
		return false
		
	if get_total_items() + amount > MAX_INVENTORY_SIZE:
		return false
		
	var id: StringName = item.id
	inventory[id] = inventory.get(id, 0) + amount
	return true
	
func remove_item(item_id: StringName, amount: int = 1) -> bool:
	if amount == 0 or inventory.get(item_id, 0) < amount:
		return false
		
	inventory[item_id] -= amount
	
	if inventory[item_id] <= 0:
		inventory.erase(item_id)
		
	return true
