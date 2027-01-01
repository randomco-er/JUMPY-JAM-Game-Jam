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
	
	#if data.index == 8:
	#	if data.item is Throwable:
	#		if PlayerState.equipped_item == HotbarState.get_throwable_slot():
	#			PlayerState.equipped_item = null
	#		HotbarState.set_throwable_slot(null)
	#	elif data.item is MeleeWeapon:
	#		if PlayerState.equipped_item == HotbarState.get_melee_slot():
	#			PlayerState.equipped_item = null
	#		HotbarState.set_melee_slot(null)
	#	elif data.item is RangedWeapon:
	#		if PlayerState.equipped_item == HotbarState.get_ranged_slot():
	#			PlayerState.equipped_item = null
	#		HotbarState.set_ranged_slot(null)
	#	data.update_ui()
	#	return
	BackpackState.remove_item(data.from.container, data.from.index)
