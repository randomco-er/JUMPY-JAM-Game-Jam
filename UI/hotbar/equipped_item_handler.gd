extends Control

func _unhandled_input(event: InputEvent) -> void:
	var ranged_slot = HotbarState.get_ranged_slot()
	var melee_slot = HotbarState.get_melee_slot()
	var throwable_slot = HotbarState.get_throwable_slot()
	
	if event.is_action_pressed("equip_ranged"):
		if PlayerState.equipped_item == ranged_slot or ranged_slot == null:
			PlayerState.equipped_item = null
		else:
			if not ranged_slot == null:
				PlayerState.equipped_item = HotbarState.get_ranged_slot()
				
	if event.is_action_pressed("equip_melee"):
		if PlayerState.equipped_item == melee_slot or melee_slot == null:
			PlayerState.equipped_item = null
		else:
			if not melee_slot == null:
				PlayerState.equipped_item = HotbarState.get_melee_slot()
				
	if event.is_action_pressed("equip_throwable"):
		if PlayerState.equipped_item == throwable_slot or throwable_slot == null:
			PlayerState.equipped_item = null
		else:
			if not throwable_slot == null:
				PlayerState.equipped_item = HotbarState.get_throwable_slot()
