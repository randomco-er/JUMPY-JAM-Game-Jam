extends Control

const BASE_ITEM = preload("res://scenes/BaseItem.tscn")

func _can_drop_data(_at_position: Vector2, _data: Variant) -> bool:
	return true
	
func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var node = BASE_ITEM.instantiate()
	var player = get_tree().current_scene.get_node("Player")
	
	node.item_data = data.item
	node.get_node("Icon").texture = data.icon

	node.position = player.position + Vector2(50, 0) * player.facing
	node.linear_velocity = Vector2(300 * player.facing, -100)
	node.angular_velocity = 15.0 * player.facing

	get_tree().current_scene.add_child(node)
	
	if data.index == 8:
		if data.item is Throwable:
			HotbarState.set_throwable_slot(null)
		elif data.item is MeleeWeapon:
			HotbarState.set_melee_slot(null)
		elif data.item is RangedWeapon:
			HotbarState.set_ranged_slot(null)
		data.update_ui()
		return
	BackpackState.remove_item(data.index)
