extends Control

var original_modulate: Color

func _ready() -> void:
	original_modulate = modulate

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		modulate = original_modulate
		
func _get_drag_data(_at_position: Vector2) -> Variant:
	var preview = Control.new()
	preview.custom_minimum_size = size * 2
	preview.size = size * 2

	var preview_item = duplicate()
	preview_item.position = -size / 2
	preview_item.size = size
	preview.add_child(preview_item)

	modulate = Color(0.5, 0.5, 0.5, 0)
	set_drag_preview(preview)
	return self

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return data is Control and data.get_parent() == get_parent()

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	get_parent().move_child(data, get_index())
