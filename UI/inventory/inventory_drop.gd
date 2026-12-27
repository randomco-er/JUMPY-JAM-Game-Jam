extends Control

var original_modulate: Color

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return data is Control and data != self

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var item_name = data.get_node("PanelContainer/MarginContainer/VBoxContainer/Name").text
	BackpackState.remove_item(item_name)
	BackpackState.itemTossed.emit(item_name)
	data.queue_free()
