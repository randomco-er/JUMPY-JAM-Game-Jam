extends Node

# signals
signal changed(container: StringName, index: int)

var containers: Dictionary[StringName, Dictionary] = {
	&"inventory": {
		0: null,
		1: null,
		2: null,
		3: null,
		4: null,
		5: null,
		6: null,
		7: null
	},
	&"hotbar": {
		0: null,
		1: null,
		2: null,
	}
}

var inventory_full: bool:
	get:
		for item in containers.inventory.values():
			if not item:
				return false
		return true

func move_slot(start, target):
	if start == null:
		return
	if start[&"container"] == target[&"container"] and start[&"container"] == &"hotbar":
		return
		
	var from_c = start[&"container"]
	var from_i = start[&"index"]
	var to_c = target[&"container"]
	var to_i = target[&"index"]
		
	if from_c != to_c:
		# hotbar to inventory switch or vice versa
		if from_c == &"inventory":
			match to_i: # if moving to hotbar, validate and equip
				0:
					if not containers[from_c][from_i] is RangedWeapon:
						return
					PlayerState.equipped_item = {&"container": to_c, &"index": to_i}
				1:
					if not containers[from_c][from_i] is MeleeWeapon:
						return
					PlayerState.equipped_item = {&"container": to_c, &"index": to_i}
				2:
					if not containers[from_c][from_i] is Throwable:
						return
					PlayerState.equipped_item = {&"container": to_c, &"index": to_i}
		else:
			# dequip if moving from hotbar to inventory
			PlayerState.dequip()
	
	var tmp
	tmp = containers[from_c][from_i]
	containers[from_c][from_i] = containers[to_c][to_i]
	containers[to_c][to_i] = tmp
		
	changed.emit(from_c, from_i)
	changed.emit(to_c, to_i)

func add_item(item: ItemData, amount: int = 1) -> int:
	if item == null or amount <= 0:
		return amount
		
	var remaining := amount
	var edited_slot
	for slot in containers["inventory"].size():
		if remaining <= 0:
			break

		if containers["inventory"].get(slot) == null:
			containers["inventory"][slot] = item
			edited_slot = slot
			remaining -= 1

	changed.emit("inventory", edited_slot)

	return remaining
	
func remove_item(container: StringName, slot: int) -> bool:
	if containers[container][slot] == null:
		return false

	containers[container][slot] = null
	changed.emit(container, slot)
	return true

func clear() -> void:
	containers = {
		&"inventory": {
			0: null,
			1: null,
			2: null,
			3: null,
			4: null,
			5: null,
			6: null,
			7: null
		},
		&"hotbar": {
			0: null,
			1: null,
			2: null,
		}
	}
