extends Node

# signals
signal invChange(inventory)

# const
const item_ref = {
	"Stick": preload("res://items/stick.tres"),
	"Snow Ball": preload("res://items/snow_ball.tres"),
}

# export vars
@export var max_inventory_size: int = 8
@export var inventory: Dictionary[int, ItemData] = {
	0: null,
	1: null,
	2: null,
	3: null,
	4: null,
	5: null,
	6: null,
	7: null
}

func get_total_items() -> int:
	var total := 0
	for slot in range(1, max_inventory_size + 1):
		if inventory.get(slot) != null:
			total += 1
	return total

func move_slot(start_slot: int, target_slot: int):
	var tmp
	tmp = inventory[start_slot]
	inventory[start_slot] = inventory[target_slot]
	inventory[target_slot] = tmp

func add_item(item: ItemData, amount: int = 1, index = null) -> int:
	if item == null or amount <= 0:
		return amount

	var remaining := amount
	
	if not index or amount >= 1:
		for slot in range(max_inventory_size):
			if remaining <= 0:
				break

			if inventory.get(slot) == null:
				inventory[slot] = item
				remaining -= 1
	else:
		inventory[index] = item

	if remaining != amount:
		invChange.emit(inventory)

	return remaining
	
func remove_item(slot: int) -> bool:
	if not inventory.has(slot) or inventory[slot] == null:
		return false

	inventory[slot] = null
	invChange.emit(inventory)
	return true
