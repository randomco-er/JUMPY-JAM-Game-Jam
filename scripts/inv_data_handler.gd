extends Node

signal invChange(inventory: Dictionary, total: int)

@export var MAX_INVENTORY_SIZE = 8
@export var inventory: Dictionary[StringName, Dictionary] = {}

func get_total_items() -> int:
	var total: int = 0
	for item in inventory.values():
		total += item.amount
	return total
	
func add_item(item: ItemData, amount: int = 1) -> bool:
	if item == null or amount <= 0:
		return false
		
	if get_total_items() + amount > MAX_INVENTORY_SIZE:
		return false
		
	var item_id: StringName = item.id
	inventory[item_id] = inventory.get(item_id, {"amount": 0, "itemData": item})
	inventory[item_id]["amount"] += amount
	
	invChange.emit(inventory, get_total_items())
	return true
	
func remove_item(item_id: StringName, amount: int = 1) -> bool:
	if amount == 0 or inventory.get(item_id, {"amount": 0})["amount"] < amount:
		return false
		
	inventory[item_id]["amount"] -= amount
	
	if inventory[item_id]["amount"] <= 0:
		inventory.erase(item_id)
		
	invChange.emit(inventory, get_total_items())
	return true
