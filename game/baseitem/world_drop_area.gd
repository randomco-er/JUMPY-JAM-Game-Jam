extends Control

const BASE_ITEM = preload("res://game/baseitem/BaseItem.tscn")

func _can_drop_data(_at_position: Vector2, _data: Variant) -> bool:
	return true
	
func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var node = BASE_ITEM.instantiate()
	var player = get_tree().current_scene.get_node("Player")
	
	node.item_data = BackpackState.containers[data.from.container][data.from.index]
	var dir_x: float = sign(player.facing) if player.facing != 0.0 else 1.0

	node.position = player.position + Vector2(50, 0) * dir_x
	node.linear_velocity = Vector2(300 * dir_x, -100)
	node.angular_velocity = 15.0 * dir_x

	get_tree().current_scene.add_child(node)
	
	if data.from.container == &"hotbar":
		var item_data = BackpackState.containers.hotbar[data.from.index]
		if item_data == PlayerState.equipped_item:
			PlayerState.dequip()
		if item_data is Throwable:
			var ranged_slot = BackpackState.containers.hotbar[0]
			if PlayerState.equipped_item == ranged_slot:
				PlayerState.equipped_item = null
			BackpackState.remove_item(&"hotbar", 0)
		elif item_data is MeleeWeapon:
			var melee_slot = BackpackState.containers.hotbar[1]
			if PlayerState.equipped_item == melee_slot:
				PlayerState.equipped_item = null
			BackpackState.remove_item(&"hotbar", 1)
		elif item_data is RangedWeapon:
			var throwable_slot = BackpackState.containers.hotbar[2]
			if PlayerState.equipped_item == throwable_slot:
				PlayerState.equipped_item = null
			BackpackState.remove_item(&"hotbar", 2)
	
	BackpackState.remove_item(data.from.container, data.from.index)
