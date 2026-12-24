extends Node

@export var inventory: Dictionary = {

}

func add_item(item: ItemData, amount: int = 1) -> void:
	if item == null or amount <= 0:
		return
		
	var id: StringName = item.id
	inventory[id] = inventory.get(id, 0) + amount
	
func remove_item(item_id: StringName, amount: int = 1) -> bool:
	if amount == 0 or inventory.get(item_id, 0) < amount:
		return false
		
	inventory[item_id] -= amount
	
	if inventory[item_id] <= 0:
		inventory.erase(item_id)
		
	return true	
