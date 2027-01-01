extends Control

func _unhandled_input(event: InputEvent) -> void:
	var ranged_slot = BackpackState.containers.hotbar[0]
	var melee_slot = BackpackState.containers.hotbar[1]
	var throwable_slot = BackpackState.containers.hotbar[2]
	
	if event.is_action_pressed("equip_ranged"):
		if PlayerState.equipped_item == ranged_slot or ranged_slot == null:
			PlayerState.dequip()
		else:
			if not ranged_slot == null:
				PlayerState.equip(ranged_slot)
				PlayerState.render_image.emit(PlayerState.equipped_item)
		
	if event.is_action_pressed("equip_melee"):
		if PlayerState.equipped_item == melee_slot or melee_slot == null:
			PlayerState.dequip()
		else:
			if not melee_slot == null:
				PlayerState.equip(melee_slot)
				
	if event.is_action_pressed("equip_throwable"):
		if PlayerState.equipped_item == throwable_slot or throwable_slot == null:
			PlayerState.dequip()
		else:
			if not throwable_slot == null:
				PlayerState.equip(throwable_slot)
