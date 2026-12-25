extends Node

# signals
signal invChange(inventory: Dictionary, total: int)

# export vars
@export var max_inventory_size: int = 8
@export var inventory: Dictionary[StringName, Dictionary] = {}

#inventory = {
#	"item_id": {
#		"amount": 0,
#		"itemData": ItemData (rn either stick.tres oor snow_ball.tres)
#	}
#}

# accumulate total items in inventory dict
func get_total_items() -> int:
	var total: int = 0
	for item: Dictionary in inventory.values():
		total += item.amount
	return total

# recieves direct ItemData payload
func add_item(item: ItemData, amount: int = 1): # amount defaults 1 because you can't add 0 (useless)
	if item == null or amount <= 0: # if payload is null or nonvalid amount
		return false
	if get_total_items() == max_inventory_size:
		return false
		
	# stringames are faster strings for unique names, ids should always be unique
	var item_name: StringName = item.name
	var remaining_space: int = max_inventory_size - get_total_items()
		
	# initialize item data in inventory if not exist already
	inventory[item_name] = inventory.get(item_name, {"amount": 0, "itemData": item})
	
	if not amount >= remaining_space:
		inventory[item_name]["amount"] += amount # increment amounts based on intake
	else:
		inventory[item_name]["amount"] += remaining_space
		invChange.emit(inventory, get_total_items())
		return amount - remaining_space
	
	# emits inventory change, see main.gd
	invChange.emit(inventory, get_total_items())
	return true
	
# takes item_ids instead of complete itemData payloads to have less ram usage (negligible)
func remove_item(item_name: StringName, amount: int = 1) -> bool:
	# rejects if given amount is invalid (less than or equal to 0)
	if amount <= 0 or inventory.get(item_name, {"amount": 0})["amount"] < amount:
		return false
		
	inventory[item_name]["amount"] -= amount # decrement amount
	
	# if the item has 0, remove from inventory dict (less ram usage)
	if inventory[item_name]["amount"] <= 0:
		inventory.erase(item_name)
		
	invChange.emit(inventory, get_total_items()) # emit inventory change, see main.gd
	return true
