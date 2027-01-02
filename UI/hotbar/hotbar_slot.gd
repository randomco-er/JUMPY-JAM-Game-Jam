extends ItemSlot

func update_ui(container: StringName, id: int) -> void:
	var cur_index = location[&"index"]
	if container != &"hotbar" or id != cur_index:
		return
	
	var equipped_item_index = PlayerState.equipped_item.index
	if equipped_item_index == cur_index:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#0d0d0d")
		add_theme_stylebox_override("panel", style)
	else:
		remove_theme_stylebox_override("panel")
		
	var item_data = BackpackState.containers[container][id]
	if item_data == null:
		icon.texture = null
		tooltip_text = ""
		return
		
	icon.texture = item_data.icon
	tooltip_text = item_data.name
