extends Control

const BASE_ITEM = preload("res://game/baseitem/BaseItem.tscn")

@onready var player = get_tree().get_first_node_in_group("Player")
@onready var level = get_tree().get_first_node_in_group("Level")

func _can_drop_data(_at_position: Vector2, _data: Variant) -> bool:
	return true
	
func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var node = BASE_ITEM.instantiate()
	
	
	node.item_data = BackpackState.containers[data.from.container][data.from.index]
	var dir_x: float = sign(player.facing) if player.facing != 0.0 else 1.0

	node.position = player.position + Vector2(50, 0) * dir_x
	node.linear_velocity = Vector2(300 * dir_x, -100)
	node.angular_velocity = 15.0 * dir_x

	level.add_child(node)
	
	if data.from.container == &"hotbar":
		var item_data = BackpackState.containers.hotbar[data.from.index]
		if PlayerState.equipped_item.index <= 3 and item_data == BackpackState.containers.hotbar[PlayerState.equipped_item.index]:
			PlayerState.dequip()
	
	BackpackState.remove_item(data.from.container, data.from.index)
