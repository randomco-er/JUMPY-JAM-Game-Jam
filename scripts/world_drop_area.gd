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
	
	BackpackState.remove_item(data.index)
