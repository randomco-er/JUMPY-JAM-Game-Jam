extends Control

func _unhandled_input(event: InputEvent) -> void:
	var equipped_index = PlayerState.equipped_item.index
	var ranged_slot = {&"container": &"hotbar", &"index": 0}
	var melee_slot = {&"container": &"hotbar", &"index": 1}
	var throwable_slot = {&"container": &"hotbar", &"index": 2}
	
	if event.is_action_pressed("equip_ranged"):
		if equipped_index == 0:
			PlayerState.dequip()
		else:
			PlayerState.equipped_item = ranged_slot
		
	if event.is_action_pressed("equip_melee"):
		if equipped_index == 1:
			PlayerState.dequip()
		else:
			PlayerState.equipped_item = melee_slot
				
	if event.is_action_pressed("equip_throwable"):
		if equipped_index == 2:
			PlayerState.dequip()
		else:
			PlayerState.equipped_item = throwable_slot
